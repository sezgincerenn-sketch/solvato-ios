// "Solfado'da yenilikler" penceresi (yenilikler.md): güncellemeden sonra Ana sayfada bir kez; içeriği, metinleri ve
// "görüldü" kaydı (`solvato_whatsNew`). Ne zaman görüneceği AppModel.whatsNewVisible'da, çizim UI/WhatsNewDialog'da.
// Kayıt cihaza özel: eşitlemeye girmez, çıkışta silinmez.
import Foundation

public struct WhatsNewItem: Equatable, Sendable {
    public let emoji: String
    public let title: String
    public let text: String
}

public enum WhatsNew {
    public static let storageKey = "solvato_whatsNew"
    /// Yeniliklerin sayısı (baskısı). Yalnız gerçekten yeni bir şey gelince değişir (hata düzeltmesinde değişmez);
    /// değişince pencere herkese bir kez daha çıkar.
    public static let edition = "2027-01"

    public static let title = "Solfado'da yenilikler"
    /// En fazla üç yenilik
    public static let items = [
        WhatsNewItem(emoji: "🎵", title: "Kelimelerle ritim", text: "Ritimleri Ankara, Tatvan, Terazi diye heceleyerek öğren."),
        WhatsNewItem(emoji: "⭕", title: "Beşliler çemberi", text: "Tonları çember üzerinde gör."),
        WhatsNewItem(emoji: "🔗", title: "Bağlantıyla meydan oku", text: "Arkadaşın dokunsun, aynı soruları çözsün."),
    ]
    public static let close = "Kapat"
    public static let tryIt = "Dene"
    /// "Dene"nin açtığı ders (Öğren'deki kimliği)
    public static let lessonId = "rhythm-cities"

    /// Açılışta pencere beklesin mi: bu baskı görülmemişse. Google hesabının taşınması bu açılışta sorulacaksa iki
    /// pencere üst üste gelmesin diye sonraki açılışa kalır.
    public static func pending(seen: String?, account: AccountRecord?, nowMs: Int) -> Bool {
        guard seen != edition else { return false }
        if let account, account.provider == .google, account.asksMove(now: nowMs) { return false }
        return true
    }
}

extension Persistence {
    // MARK: Yenilikler (solvato_whatsNew; yenilikler.md): görülen son baskı
    public func whatsNewSeen() -> String? { store.read(WhatsNew.storageKey) }
    public func markWhatsNewSeen() { store.write(WhatsNew.storageKey, WhatsNew.edition) }
}
