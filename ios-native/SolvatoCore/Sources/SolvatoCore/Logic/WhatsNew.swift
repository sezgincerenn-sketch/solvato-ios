// "Solfado'da yenilikler" (yenilikler.md): güncellemeden sonra Ana sayfada bir kez, alttan açılır; sayfaları, metinleri ve
// "görüldü" kaydı (`solvato_whatsNew`). Ne zaman görüneceği AppModel.whatsNewVisible'da, çizim UI/WhatsNewSheet'da.
// Kayıt cihaza özel: eşitlemeye girmez, çıkışta silinmez.
import Foundation

/// Yeniliğin açtığı yer; sayfadaki çizim de buna göre
public enum WhatsNewTarget: Sendable {
    /// Öğren › Kelimelerle ritim
    case rhythm
    /// Öğren › Beşliler çemberi
    case fifths
    /// Oyunlar › Arkadaşına meydan oku
    case challenge
}

public struct WhatsNewItem: Equatable, Sendable {
    public let target: WhatsNewTarget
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
        WhatsNewItem(target: .rhythm, title: "Kelimelerle ritim", text: "Ritimleri Ankara, Tatvan, Terazi diye heceleyerek öğren."),
        WhatsNewItem(target: .fifths, title: "Beşliler çemberi", text: "Tonları çember üzerinde gör."),
        WhatsNewItem(target: .challenge, title: "Bağlantıyla meydan oku", text: "Arkadaşın dokunsun, aynı soruları çözsün."),
    ]
    public static let next = "Sıradaki"
    public static let close = "Kapat"
    public static let tryIt = "Dene"

    public static func isLast(_ page: Int) -> Bool { page >= items.count - 1 }
    /// Soldaki düğme: sonraki sayfa, son sayfada "Kapat"
    public static func leftTitle(page: Int) -> String { isLast(page) ? close : next }
    /// VoiceOver: noktalar ve "Dene"
    public static func position(_ page: Int) -> String { "\(items.count) yenilikten \(page + 1)." }
    public static func tryLabel(_ item: WhatsNewItem) -> String { "\(tryIt): \(item.title)" }

    // Çizimlerin örnekleri
    /// Kelimelerle ritim: cümlede geçen üç kelime
    public static let samplePatterns = ["Ankara", "Tatvan", "Terazi"].compactMap { c in CityRhythm.patterns.first { $0.city == c } }
    /// Meydan okuma: paylaşılan mesajın kalıbı (bağlantısız)
    public static let sampleMessage = GameScreens.shareText(
        title: "Meydan okuma", category: .all, correct: 8, sec: 42, marks: "🟩🟩🟥🟩🟩🟩🟩🟥🟩🟩")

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
