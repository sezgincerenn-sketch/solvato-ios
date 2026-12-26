// Kimliksiz kullanım sayımlarının gönderimi (docs/ozellikler/analitik.md): kendi sunucumuza (AnalyticsConfig.serverBase) tek HTTPS
// isteği, çerez ve önbellek yok. Uygulamada analitik ağ isteği yalnız bu dosyada (scripts/native-guvenlik.py denetler);
// kullanım verisi kapalıyken hiç çağrılmaz. Hata kullanıcıya gösterilmez.
import Foundation
import SolvatoCore

enum AnalyticsSendResult {
    /// Sunucu aldı (ya da geçersiz buldu: yeniden denenmez)
    case done
    /// İnternet yok, sunucu meşgul: sıra bekler
    case retry
}

enum AnalyticsNetwork {
    static func send(_ body: JSON) async -> AnalyticsSendResult {
        guard let base = AnalyticsConfig.serverBase, let url = URL(string: base + AnalyticsConfig.path) else { return .retry }
        var r = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        r.httpMethod = "POST"
        r.httpBody = Data(body.serialized.utf8)
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        guard let (_, response) = try? await session.data(for: r) else { return .retry }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200..<300, 400, 413, 422: return .done
        default: return .retry
        }
    }

    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.httpCookieStorage = nil
        c.urlCache = nil
        c.waitsForConnectivity = false
        return URLSession(configuration: c)
    }()
}
