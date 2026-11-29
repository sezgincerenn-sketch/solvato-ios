// Ayarlar › Yardım ve destek › Bize yaz (kullanici-testi-revize-2.md §4): uygulama içindeki mesaj formunun metinleri,
// denetimi ve sunucuya giden gövde. Adresimiz hiçbir yerde görünmez. Mesajla yalnız uygulama sürümü, iOS sürümü ve
// cihaz türü gider; hesap kimliği, cihaz kimliği, ad gitmez (SupportTests). Ağ Solvato/Support/SupportNetwork.swift'te,
// ekran Screens/ContactScreen.swift'te. Sunucu: solvato-admin `POST /v1/messages`.
import Foundation

public enum SupportConfig {
    /// Kendi sunucumuz (hesap ve kullanım verisiyle aynı Worker). nil ise gönderilemez.
    public static var serverBase: String? { AnalyticsConfig.serverBase }
    public static let path = "/v1/messages"
}

/// Gönderimin sonucu (ekrandaki yazıyı seçer)
public enum SupportSendResult: Equatable, Sendable {
    case sent
    /// İnternet yok: metin silinmez
    case offline
    /// Dakikada 3 mesajı aştı (sunucu 429)
    case tooMany
    /// Sunucu hatası ya da geçersiz istek
    case failed
}

public enum SupportContent {
    public static let title = "Bize yaz"
    public static let intro = "Bir sorun ya da önerin mi var? Yaz, okuyalım."
    public static let messageLabel = "Mesaj"
    public static let messagePlaceholder = "Mesajını buraya yaz"
    public static let emailLabel = "Cevap istersen e-postan (isteğe bağlı)"
    public static let emailPlaceholder = "ornek@eposta.com"
    public static let emailNote = "13 yaşından küçüksen e-posta yazma; mesajını yine okuruz."
    public static let emailInvalid = "E-posta adresini kontrol et."
    public static let send = "Gönder"
    public static let sending = "Gönderiliyor…"

    /// Mesajın en çok uzunluğu (karakter)
    public static let maxLength = 1000
    /// E-postanın en çok uzunluğu
    public static let emailMaxLength = 254

    /// Sayaç: "120/1000"
    public static func counter(_ text: String) -> String { "\(text.count)/\(maxLength)" }

    /// Kutuya yazılan metin sınırı aşarsa kesilir
    public static func limited(_ text: String) -> String { String(text.prefix(maxLength)) }

    /// E-posta basit denetim: boş ya da `@`'nın iki yanında yazı olan, boşluksuz
    public static func isValidEmail(_ email: String) -> Bool {
        let e = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if e.isEmpty { return true }
        guard e.count <= emailMaxLength, !e.contains(where: \.isWhitespace) else { return false }
        let parts = e.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && !parts[1].isEmpty
    }

    /// "Gönder" etkin mi: mesaj boş değil, en çok 1000 karakter, e-posta geçerli
    public static func canSend(message: String, email: String) -> Bool {
        let m = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return !m.isEmpty && message.count <= maxLength && isValidEmail(email)
    }

    /// Gönderimden sonra ekranda görünen yazı
    public static func resultText(_ r: SupportSendResult) -> String {
        switch r {
        case .sent: "Mesajın bize ulaştı. Teşekkürler!"
        case .offline: "İnternet bağlantısı yok. Mesajın burada duruyor; bağlanınca yeniden gönder."
        case .tooMany: "Kısa sürede çok mesaj gönderdin. Bir dakika sonra yeniden dene; mesajın burada duruyor."
        case .failed: "Mesaj şu an gönderilemedi. Biraz sonra yeniden dene; mesajın burada duruyor."
        }
    }

    /// Gönderildiyse form temizlenir; diğer durumlarda metin kalır
    public static func clearsForm(_ r: SupportSendResult) -> Bool { r == .sent }

    /// Sunucuya giden gövde: mesaj, (varsa) e-posta, uygulama sürümü, iOS sürümü, cihaz türü. Başka bir şey yok.
    public static func body(message: String, email: String, appVersion: String, iosVersion: String, form: DeviceForm) -> JSON {
        var pairs: [(String, JSON)] = [("message", .string(limited(message.trimmingCharacters(in: .whitespacesAndNewlines))))]
        let e = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !e.isEmpty { pairs.append(("email", .string(e))) }
        pairs += [("app", .string(appVersion)), ("ios", .string(iosVersion)), ("form", .string(form.rawValue))]
        return .object(OrderedMap(pairs))
    }

    /// HTTP durum kodundan sonuç (bağlantı kurulamadıysa `.offline` çağıran tarafından)
    public static func result(status: Int) -> SupportSendResult {
        switch status {
        case 200..<300: .sent
        case 429: .tooMany
        default: .failed
        }
    }
}
