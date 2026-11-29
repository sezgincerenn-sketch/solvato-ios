// Hesabın ağ ve kimlik katmanı (docs/ozellikler/hesap.md, sunucu sözleşmesi hesap-api.md): oturum anahtarı Keychain'de
// (yalnız bu cihaz, yedeğe girmez), kendi sunucumuza HTTPS istekleri, Apple ile giriş (AuthenticationServices) ve Google
// ile giriş (sistemin güvenli tarayıcı penceresi, OAuth + PKCE; Google kütüphanesi yok). Uygulamada ağ isteği yalnız bu
// dosyada ve yalnız AccountConfig.serverBase adresine gider (scripts/native-guvenlik.py denetler). Misafirde hiç çağrılmaz.
import AuthenticationServices
import CryptoKit
import Foundation
import SolvatoCore
import UIKit

// MARK: - Keychain
enum SessionKeychain {
    private static let service = "com.solvato.app.session"

    private static var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: "session"]
    }

    static func read() -> String? {
        var q = query
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data else { return nil }
        return String(data: d, encoding: .utf8)
    }

    static func write(_ token: String?) {
        SecItemDelete(query as CFDictionary)
        guard let token else { return }
        var q = query
        q[kSecValueData as String] = Data(token.utf8)
        // Yalnız bu cihaz, telefon açıkken; iCloud Anahtar Zinciri'ne ve yedeğe girmez
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(q as CFDictionary, nil)
    }
}

// MARK: - Sunucu
enum AccountError: Error, Equatable {
    /// İnternet yok ya da sunucuya ulaşılamadı
    case offline
    /// Oturum geçersiz (hesap silinmiş, Apple kimliği iptal edilmiş)
    case unauthorized
    /// Eşitlemede belge değişmiş (409)
    case conflict(JSON)
    case failed
    case cancelled
}

/// Kendi sunucumuza JSON istekleri
struct AccountServer {
    let base: String

    func send(_ method: String, _ path: String, body: JSON? = nil, token: String? = nil) async throws(AccountError) -> JSON {
        guard let url = URL(string: base + path) else { throw .failed }
        var r = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        r.httpMethod = method
        if let body {
            r.httpBody = Data(body.serialized.utf8)
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token { r.setValue("Bearer " + token, forHTTPHeaderField: "Authorization") }
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await Self.session.data(for: r)
        } catch {
            throw .offline
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        let json = (try? JSON.parse(data)) ?? .null
        switch status {
        case 200..<300: return json
        case 401, 403: throw .unauthorized
        case 409: throw .conflict(json)
        case 500...: throw .offline
        default: throw .failed
        }
    }

    /// Çerez ve önbellek tutmayan oturum
    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.httpCookieStorage = nil
        c.urlCache = nil
        c.waitsForConnectivity = false
        return URLSession(configuration: c)
    }()
}

// MARK: - Apple ile giriş
struct AppleCredential {
    let identityToken: String
    let authorizationCode: String
    let nonce: String
    let user: String
    /// İlk ad: Apple yalnız ilk yetkilendirmede verir; yalnız telefonda öneri olarak kullanılır, sunucuya gönderilmez
    let givenName: String?
}

@MainActor
final class AppleSignIn: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var continuation: CheckedContinuation<AppleCredential, Error>?
    private var nonce = ""

    /// Apple penceresi; yalnız ad istenir (yeni hesapta "Adın" kutusuna öneri), e-posta istenmez
    func run() async throws -> AppleCredential {
        nonce = Pkce.random()
        let req = ASAuthorizationAppleIDProvider().createRequest()
        req.requestedScopes = [.fullName]
        req.nonce = Pkce.sha256(nonce)
        let c = ASAuthorizationController(authorizationRequests: [req])
        c.delegate = self
        c.presentationContextProvider = self
        return try await withCheckedThrowingContinuation { cont in
            continuation = cont
            c.performRequests()
        }
    }

    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization auth: ASAuthorization) {
        let cred = auth.credential as? ASAuthorizationAppleIDCredential
        let token = cred?.identityToken.flatMap { String(data: $0, encoding: .utf8) }
        let code = cred?.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
        let user = cred?.user
        let given = cred?.fullName?.givenName
        MainActor.assumeIsolated {
            if let token, let code, let user {
                continuation?.resume(
                    returning: AppleCredential(identityToken: token, authorizationCode: code, nonce: nonce, user: user, givenName: given))
            } else {
                continuation?.resume(throwing: AccountError.failed)
            }
            continuation = nil
        }
    }

    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        let cancelled = (error as? ASAuthorizationError)?.code == .canceled
        MainActor.assumeIsolated {
            continuation?.resume(throwing: cancelled ? AccountError.cancelled : AccountError.failed)
            continuation = nil
        }
    }

    nonisolated func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        MainActor.assumeIsolated { keyWindow() }
    }

    /// Kullanıcı Apple ayarlarından Solfado'nun Apple ile girişini kaldırdı mı (açılışta). Yalnız kesin iptal sayılır;
    /// hata (ör. çevrimdışı) ya da belirsiz durum oturumu kapatmaz.
    nonisolated static func isRevoked(user: String) async -> Bool {
        (try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: user)) == .revoked
    }
}

// MARK: - Google ile giriş
struct GoogleCredential {
    let code: String
    let verifier: String
    let redirectUri: String
}

@MainActor
final class GoogleSignIn: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var session: ASWebAuthenticationSession?

    /// Google'ın giriş sayfası sistemin güvenli penceresinde; dönüşte kod (sunucu kimlik belgesiyle değiştirir)
    func run(clientId: String) async throws -> GoogleCredential {
        let verifier = Pkce.random()
        let state = Pkce.random()
        let redirect = AccountConfig.googleRedirect(clientId: clientId)
        guard let url = AccountConfig.googleAuthURL(clientId: clientId, challenge: Pkce.challenge(verifier), state: state) else {
            throw AccountError.failed
        }
        let callback: URL = try await withCheckedThrowingContinuation { cont in
            let s = ASWebAuthenticationSession(url: url, callbackURLScheme: redirect.scheme) { u, err in
                if let u {
                    cont.resume(returning: u)
                } else {
                    let cancelled = (err as? ASWebAuthenticationSessionError)?.code == .canceledLogin
                    cont.resume(throwing: cancelled ? AccountError.cancelled : AccountError.failed)
                }
            }
            s.presentationContextProvider = self
            s.prefersEphemeralWebBrowserSession = true
            session = s
            if !s.start() { cont.resume(throwing: AccountError.failed) }
        }
        session = nil
        guard let code = AccountConfig.googleCode(from: callback, state: state) else { throw AccountError.cancelled }
        return GoogleCredential(code: code, verifier: verifier, redirectUri: redirect.uri)
    }

    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated { keyWindow() }
    }
}

// MARK: - Yardımcılar
/// PKCE doğrulayıcısı ve Apple nonce'u
enum Pkce {
    /// 32 rastgele bayt, base64url
    static func random() -> String {
        var b = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, b.count, &b)
        return base64url(Data(b))
    }
    static func challenge(_ verifier: String) -> String { base64url(Data(SHA256.hash(data: Data(verifier.utf8)))) }
    static func sha256(_ s: String) -> String { SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined() }
    static func base64url(_ d: Data) -> String {
        d.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

@MainActor
private func keyWindow() -> UIWindow {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    return scene?.keyWindow ?? UIWindow()
}
