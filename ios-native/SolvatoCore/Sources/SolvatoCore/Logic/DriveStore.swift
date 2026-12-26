// Google ile girişte ilerleme belgesi: kullanıcının Google Drive'ında, yalnız Solfado'nun gördüğü gizli klasörde
// (`appDataFolder`) tek dosya (docs/ozellikler/veri-kullanici-hesabinda.md "Drive"). İstekler ve yanıtların anlamı burada
// (testli, DriveStoreTests); isteği uygulamanın ağ katmanı gönderir (`CloudHTTP`), erişim belirtecini `AccessTokens` verir.
import Foundation

public struct CloudRequest: Equatable, Sendable {
    public var method: String
    public var url: String
    public var headers: [String: String]
    public var body: Data?
    public init(_ method: String, _ url: String, headers: [String: String] = [:], body: Data? = nil) {
        self.method = method
        self.url = url
        self.headers = headers
        self.body = body
    }
}

public struct CloudResponse: Equatable, Sendable {
    public var status: Int
    public var body: Data
    public init(status: Int, body: Data = Data()) {
        self.status = status
        self.body = body
    }
    var json: JSON { (try? JSON.parse(body)) ?? .null }
}

/// Tek HTTPS isteği; bağlantı kurulamazsa `CloudError.offline`
public typealias CloudHTTP = @MainActor (CloudRequest) async throws -> CloudResponse

@MainActor
public protocol AccessTokens: AnyObject {
    /// Erişim belirteci. `fresh`: eldeki reddedildi, yenisi alınır. İzin geri alınmışsa `CloudError.denied`.
    func accessToken(fresh: Bool) async throws -> String
}

@MainActor
public final class DriveStore: CloudStore {
    public static let fileName = "solfado-ilerleme.json"
    public nonisolated static let scope = "https://www.googleapis.com/auth/drive.appdata"
    static let files = "https://www.googleapis.com/drive/v3/files"
    static let upload = "https://www.googleapis.com/upload/drive/v3/files"

    public let missingMeansDeleted = true
    private let http: CloudHTTP
    private let tokens: AccessTokens
    public init(http: @escaping CloudHTTP, tokens: AccessTokens) {
        self.http = http
        self.tokens = tokens
    }

    public func read() async throws -> CloudFile {
        guard let f = try await list().first else { return CloudFile() }
        let r = try await send(CloudRequest("GET", "\(Self.files)/\(f.id)?alt=media"))
        return CloudFile(doc: try SyncDocument.cloud(r.body), id: f.id, revision: f.hash)
    }

    public func write(_ doc: SyncDocument, over: CloudFile) async throws {
        let body = Data(doc.json.serialized.utf8)
        // Yazmadan hemen önce bakılır. Drive "değişmediyse yaz" isteği sunmaz; aradaki çok kısa boşlukta başka cihaz
        // yazarsa onun payı kaybolmaz: her cihaz kendi payını kendi eşitlemesinde yeniden yazar.
        let now = try await list().first
        guard now?.id == over.id, now?.hash == over.revision else { throw CloudError.conflict }
        if let id = over.id {
            _ = try await send(
                CloudRequest("PATCH", "\(Self.upload)/\(id)?uploadType=media&fields=id", headers: ["Content-Type": "application/json"], body: body))
            return
        }
        let mine = try await create(body)
        // İki cihaz aynı anda ilk kez yazdıysa iki dosya olur: eskisi kalır, yenisini yazan silip birleştirir
        if let first = try await list().first, first.id != mine {
            _ = try await send(CloudRequest("DELETE", "\(Self.files)/\(mine)"), missingOK: true)
            throw CloudError.conflict
        }
    }

    public func delete() async throws {
        for f in try await list() { _ = try await send(CloudRequest("DELETE", "\(Self.files)/\(f.id)"), missingOK: true) }
    }

    // MARK: İstekler
    private struct Entry { let id: String, hash: String?, created: String }

    /// Solfado'nun dosyaları, en eski önde (birden çoksa hep aynısı seçilir)
    private func list() async throws -> [Entry] {
        let url = "\(Self.files)?spaces=appDataFolder&pageSize=100&fields=files(id,name,md5Checksum,createdTime)"
        let r = try await send(CloudRequest("GET", url))
        guard let a = r.json["files"]?.array else { throw CloudError.failed }
        return a.compactMap { f in
            guard f["name"]?.string == Self.fileName, let id = f["id"]?.string else { return nil }
            return Entry(id: id, hash: f["md5Checksum"]?.string, created: f["createdTime"]?.string ?? "")
        }.sorted { ($0.created, $0.id) < ($1.created, $1.id) }
    }

    private func create(_ body: Data) async throws -> String {
        let mark = "solfado-parca"
        let meta = JSON.object(OrderedMap([("name", .string(Self.fileName)), ("parents", .array([.string("appDataFolder")]))])).serialized
        var data = Data("--\(mark)\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n\(meta)\r\n--\(mark)\r\nContent-Type: application/json\r\n\r\n".utf8)
        data.append(body)
        data.append(Data("\r\n--\(mark)--\r\n".utf8))
        let r = try await send(
            CloudRequest("POST", "\(Self.upload)?uploadType=multipart&fields=id", headers: ["Content-Type": "multipart/related; boundary=\(mark)"], body: data))
        guard let id = r.json["id"]?.string else { throw CloudError.failed }
        return id
    }

    private func send(_ request: CloudRequest, missingOK: Bool = false) async throws -> CloudResponse {
        for fresh in [false, true] {
            var r = request
            r.headers["Authorization"] = "Bearer " + (try await tokens.accessToken(fresh: fresh))
            let res = try await http(r)
            switch res.status {
            case 200..<300: return res
            case 401: continue
            case 404 where missingOK: return res
            // Okuma ile yazma arasında dosya silinmiş
            case 404, 409, 412: throw CloudError.conflict
            case 403: throw Self.forbidden(res.json)
            case 408, 429, 500...: throw CloudError.offline
            default: throw CloudError.failed
            }
        }
        throw CloudError.denied
    }

    /// 403'ün nedeni: yer yok, izin yok, istek sınırı ya da Drive API kapalı
    static func forbidden(_ j: JSON) -> CloudError {
        switch j["error"]?["errors"]?.array?.first?["reason"]?.string {
        case "storageQuotaExceeded", "quotaExceeded": .full
        case "insufficientPermissions", "insufficientFilePermissions", "appNotAuthorizedToFile", "authError": .denied
        case "rateLimitExceeded", "userRateLimitExceeded", "dailyLimitExceeded", "sharingRateLimitExceeded": .offline
        default: .failed
        }
    }
}
