// Apple ile girişte ilerleme belgesi: kullanıcının iCloud'undaki anahtar-değer deposunda tek anahtar
// (docs/ozellikler/veri-kullanici-hesabinda.md "iCloud"). Bu depo kullanıcının iCloud alanından sayılmaz, sınırı 1 MB
// (belge ~15 KB). Uygulamada kutu `NSUbiquitousKeyValueStore` (Solvato/Account/CloudAccess.swift), testte bellekte.
import Foundation

@MainActor
public protocol KeyValueBox: AnyObject {
    func string(_ key: String) -> String?
    func set(_ key: String, _ value: String?)
}

@MainActor
public final class ICloudStore: CloudStore {
    public static let key = "solvato_syncDoc"
    static let deletedMark = "silindi"
    public let missingMeansDeleted = false
    private let box: KeyValueBox
    public init(_ box: KeyValueBox) { self.box = box }

    public func read() async throws -> CloudFile {
        guard let text = box.string(Self.key) else { return CloudFile() }
        if text == Self.deletedMark { return CloudFile(revision: text, deleted: true) }
        return CloudFile(doc: try SyncDocument.cloud(Data(text.utf8)), revision: text)
    }

    public func write(_ doc: SyncDocument, over: CloudFile) async throws {
        guard box.string(Self.key) == over.revision else { throw CloudError.conflict }
        box.set(Self.key, doc.json.serialized)
    }

    /// İlerleme silinir, yerinde yalnız "silindi" işareti kalır: yoksa öteki cihaz "henüz inmedi" sanıp geri yazardı
    public func delete() async throws { box.set(Self.key, Self.deletedMark) }
}

extension SyncDocument {
    /// Buluttaki dosyanın içi. Bozuksa ya da daha yeni bir biçimdeyse hata: üzerine yazılmaz.
    static func cloud(_ data: Data) throws -> SyncDocument {
        guard let j = try? JSON.parse(data), let f = j["format"]?.int, f <= format else { throw CloudError.failed }
        return SyncDocument(json: j)
    }
}
