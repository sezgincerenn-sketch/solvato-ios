// App Store indirme bağlantısı (R32): paylaşım mesajlarının sonuna eklenir; alan kişi uygulamayı oradan indirir.
// Kullanıldığı yerler: oyun sonucu ve meydan okuma kodu, öğretmen kodu, haftalık rapor (AppButton, ProgressScreen, ProfileScreen).
import Foundation

public enum AppStoreLink {
    public static let appID = "6837820383"
    public static let url = "https://apps.apple.com/app/id\(appID)"
    public static let line = "Solfado'yu App Store'dan indir: \(url)"

    /// Paylaşılacak metin + boş satır + indirme bağlantısı. Meydan okumada onun yerine yalnız uygulamayı açan bağlantı
    /// (`ChallengeLink`, meydan-okuma-baglantisi.md): yüklü değilse aynı bağlantı mağazaya götürür (Ceren, 27 Aralık)
    public static func appended(to text: String, link: String? = nil) -> String {
        "\(text)\n\n\(link ?? line)"
    }

    /// WhatsApp'a giden metin: bağlantı "https://" olmadan. WhatsApp'ın paylaşım eklentisi metinde tam adres görünce
    /// yalnız bağlantıyı gönderiyordu (kullanici-testi-revize.md madde 12); adres sohbette yine dokunulabilir olur.
    /// Meydan okuma bağlantısı olduğu gibi gider: WhatsApp `.dev` adresini "https://" olmadan bağlantı yapmıyor.
    public static func forWhatsApp(_ text: String) -> String {
        text.contains(ChallengeLink.base) ? text : text.replacingOccurrences(of: "https://", with: "")
    }

    /// Paylaşım menüsünde seçilen uygulama WhatsApp mı (ör. "net.whatsapp.WhatsApp.ShareExtension")
    public static func isWhatsApp(_ activityType: String?) -> Bool { activityType?.lowercased().contains("whatsapp") == true }
}
