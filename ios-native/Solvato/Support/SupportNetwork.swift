// "Bize yaz" mesajının gönderimi (kullanici-testi-revize-2.md §4): kendi sunucumuza (SupportConfig.serverBase) tek
// HTTPS isteği, çerez ve önbellek yok. Yalnız kullanıcı "Gönder"e basınca çağrılır; gövde SolvatoCore
// SupportContent.body (mesaj, isteğe bağlı e-posta, sürümler, cihaz türü). scripts/native-guvenlik.py denetler.
import Foundation
import SolvatoCore
import UIKit

enum SupportNetwork {
    @MainActor
    static func send(message: String, email: String) async -> SupportSendResult {
        guard let base = SupportConfig.serverBase, let url = URL(string: base + SupportConfig.path) else { return .failed }
        let info = Bundle.main.infoDictionary
        let version = "\(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))"
        let body = SupportContent.body(
            message: message, email: email, appVersion: version, iosVersion: UIDevice.current.systemVersion,
            form: UIDevice.current.userInterfaceIdiom == .pad ? .tablet : .phone)
        var r = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        r.httpMethod = "POST"
        r.httpBody = Data(body.serialized.utf8)
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        do {
            let (_, response) = try await session.data(for: r)
            return SupportContent.result(status: (response as? HTTPURLResponse)?.statusCode ?? 0)
        } catch let e as URLError where offlineCodes.contains(e.code) {
            return .offline
        } catch {
            return .failed
        }
    }

    /// Bağlantı yok sayılan hatalar: metin kalır, "bağlanınca yeniden gönder"
    private static let offlineCodes: Set<URLError.Code> = [
        .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost,
        .dnsLookupFailed, .dataNotAllowed, .internationalRoamingOff,
    ]

    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.httpCookieStorage = nil
        c.urlCache = nil
        c.waitsForConnectivity = false
        return URLSession(configuration: c)
    }()
}
