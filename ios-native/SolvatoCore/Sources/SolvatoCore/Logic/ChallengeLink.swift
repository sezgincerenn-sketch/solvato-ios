// Meydan okuma bağlantısı (docs/ozellikler/meydan-okuma-baglantisi.md): paylaşım metninin son satırına giren sunucu
// adresi (`…/m/KOD`, `…/g`) ve uygulamaya gelen evrensel bağlantının çözülmesi. Kod bağlantının içinde; uygulama
// bağlantıyı açarken ağ isteği yapmaz. Açma kuralları AppModel.openChallengeLink'te. Android karşılığı
// logic/ChallengeLink.kt.
import Foundation

public enum ChallengeLink: Equatable, Sendable {
    /// `/m/KOD`: arkadaşın meydan okuması. Kod büyük harf, harf/rakam dışı atılmış (tiresiz yazılsa da okunur); boşsa
    /// Arkadaşına meydan oku ekranı boş açılır.
    case challenge(code: String)
    /// `/g`: günün meydan okuması
    case daily

    /// Bağlantının adresi: kendi sunucumuz (alan adı alınırsa yalnız burası değişir; Android ve sunucu da)
    public static let host = "solvato.solfado.workers.dev"
    public static let base = "https://solvato.solfado.workers.dev"
    /// "Kodu gönder" metninin son satırı
    public static func url(code: String) -> String { "\(base)/m/\(code)" }
    /// "Sonucu gönder" (rövanş) metninin son satırı: kodsuz, Arkadaşına meydan oku ekranını açar
    public static let rematchURL = "\(base)/m/"
    /// "Sonucu paylaş" (günün meydan okuması) metninin son satırı
    public static let dailyURL = "\(base)/g"

    /// Gelen bağlantı: yalnız bizim adresimiz ve `/m/…`, `/g`; büyük/küçük harf, fazladan `/` ve sorgu önemsenmez
    public init?(url: URL) {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
              url.host?.lowercased() == Self.host
        else { return nil }
        let parts = url.path.split(separator: "/").map(String.init)
        guard let first = parts.first?.lowercased() else { return nil }
        switch first {
        case "g": self = .daily
        case "m":
            let code = parts.dropFirst().joined().uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
            self = .challenge(code: code)
        default: return nil
        }
    }
}
