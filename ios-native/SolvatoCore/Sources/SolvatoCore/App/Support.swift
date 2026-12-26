// Ayarlar › Yardım ve destek › Bize yaz (veri-kullanici-hesabinda.md "Bize yaz"): telefonun e-posta uygulaması hazır
// alıcı, konu ve en altta sürüm satırıyla açılır; mesaj sunucumuza gelmez. E-posta uygulaması yoksa Screens/ContactScreen
// adresi gösterir. Açma isteği Solvato/Support/MailOpener.swift'te.
import Foundation

public enum SupportContent {
    public static let title = "Bize yaz"
    public static let intro = "Bir sorun ya da önerin mi var? Yaz, okuyalım."
    public static let address = "solfado.destek@gmail.com"
    public static let subject = "Solfado destek"

    // E-posta uygulaması yoksa
    public static let noMail = "E-posta uygulaması bulunamadı. Bize şu adresten yazabilirsin:"
    public static let copy = "Kopyala"
    public static let copied = "Kopyalandı"

    /// "Uygulama 1.1 (2050) · iOS 18.2 · telefon"
    public static func versionLine(app: String, os: String, form: DeviceForm) -> String {
        "Uygulama \(app) · \(os) · \(form == .tablet ? "tablet" : "telefon")"
    }

    /// E-posta uygulamasını açan adres; sürüm satırı en altta, kullanıcı silebilir
    public static func mailURL(versionLine: String) -> URL? {
        var ok = CharacterSet.alphanumerics
        ok.insert(charactersIn: "-._~")
        func enc(_ s: String) -> String { s.addingPercentEncoding(withAllowedCharacters: ok) ?? "" }
        return URL(string: "mailto:\(address)?subject=\(enc(subject))&body=\(enc("\r\n\r\n\r\n" + versionLine))")
    }
}
