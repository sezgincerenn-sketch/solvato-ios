// Google ile giriş, cihazda (docs/ozellikler/veri-kullanici-hesabinda.md): kod → belirteç değişimi (PKCE), erişim
// belirtecinin yenilenmesi ve iznin geri alınması. Hiçbiri kendi sunucumuza gitmez. Yenileme belirteci yalnız Anahtar
// Zinciri'nde (`save`); erişim belirteci yalnız bellekte. Kimlik belgesinden yalnız ilk ad okunur ("Adın" önerisi).
import Foundation

public struct GoogleTokens: Equatable, Sendable {
    public var access: String
    public var refresh: String
    /// Erişim belirtecinin ömrü (sn)
    public var expiresIn: Int
    /// Kullanıcı Drive satırını işaretli bıraktı mı
    public var drive: Bool
    public var givenName: String?
}

@MainActor
public final class GoogleSession: AccessTokens {
    static let tokenURL = "https://oauth2.googleapis.com/token"
    static let revokeURL = "https://oauth2.googleapis.com/revoke"

    private let clientId: String
    private let refresh: String
    private let http: CloudHTTP
    private let now: () -> Date
    private var access: String?
    private var until = Date.distantPast

    public init(clientId: String, refresh: String, http: @escaping CloudHTTP, now: @escaping () -> Date = Date.init) {
        self.clientId = clientId
        self.refresh = refresh
        self.http = http
        self.now = now
    }

    public convenience init(clientId: String, tokens: GoogleTokens, http: @escaping CloudHTTP, now: @escaping () -> Date = Date.init) {
        self.init(clientId: clientId, refresh: tokens.refresh, http: http, now: now)
        access = tokens.access
        until = now().addingTimeInterval(Double(tokens.expiresIn - 60))
    }

    /// Google'ın dönüşündeki kod belirteçlere çevrilir
    public static func exchange(clientId: String, code: String, verifier: String, redirectUri: String, http: CloudHTTP) async throws -> GoogleTokens {
        let r = try await http(
            form(tokenURL, [("client_id", clientId), ("code", code), ("code_verifier", verifier), ("grant_type", "authorization_code"), ("redirect_uri", redirectUri)]))
        if r.status >= 500 || r.status == 429 { throw CloudError.offline }
        guard r.status == 200, let a = r.json["access_token"]?.string, let f = r.json["refresh_token"]?.string else { throw CloudError.failed }
        let scopes = (r.json["scope"]?.string ?? "").split(separator: " ").map(String.init)
        return GoogleTokens(
            access: a, refresh: f, expiresIn: r.json["expires_in"]?.int ?? 0, drive: scopes.contains(DriveStore.scope),
            givenName: r.json["id_token"]?.string.flatMap(givenName(idToken:)))
    }

    public func accessToken(fresh: Bool) async throws -> String {
        if !fresh, let access, now() < until { return access }
        let r = try await http(Self.form(Self.tokenURL, [("client_id", clientId), ("grant_type", "refresh_token"), ("refresh_token", refresh)]))
        if r.status == 200, let a = r.json["access_token"]?.string {
            access = a
            until = now().addingTimeInterval(Double((r.json["expires_in"]?.int ?? 0) - 60))
            return a
        }
        // Kullanıcı Google hesabından erişimi kaldırmış (ya da belirteç eskimiş)
        if r.json["error"]?.string == "invalid_grant" { throw CloudError.denied }
        throw r.status >= 500 || r.status == 429 ? CloudError.offline : CloudError.failed
    }

    /// Erişim izni geri alınır (hesap silme). Zaten geri alınmışsa da başarılı sayılır.
    public func revoke() async throws {
        let r = try await http(Self.form(Self.revokeURL, [("token", refresh)]))
        guard r.status == 200 || r.status == 400 else { throw CloudError.offline }
    }

    private static func form(_ url: String, _ fields: [(String, String)]) -> CloudRequest {
        var ok = CharacterSet.alphanumerics.intersection(CharacterSet(charactersIn: Unicode.Scalar(0)..<Unicode.Scalar(128)))
        ok.insert(charactersIn: "-._~")
        let body = fields.map { $0 + "=" + ($1.addingPercentEncoding(withAllowedCharacters: ok) ?? "") }.joined(separator: "&")
        return CloudRequest("POST", url, headers: ["Content-Type": "application/x-www-form-urlencoded"], body: Data(body.utf8))
    }

    /// Kimlik belgesindeki ilk ad (belge doğrudan Google'dan geldiği için imzası ayrıca denetlenmez)
    static func givenName(idToken: String) -> String? {
        let parts = idToken.split(separator: ".")
        guard parts.count == 3 else { return nil }
        var s = parts[1].replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while s.count % 4 != 0 { s += "=" }
        return Data(base64Encoded: s).flatMap { try? JSON.parse($0) }.flatMap { AccountName.suggestion($0["given_name"]?.string) }
    }
}
