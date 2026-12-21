// Puan ver penceresi (puan-ver.md): tur sonucu ekranında mağaza puanı ne zaman istenir, kayıt (`solvato_reviewAsk`)
// ve Android penceresinin metinleri. iOS'ta pencere Apple'ın (ResultScreen `requestReview`); Android'de kendi penceremiz.
// Kayıt cihaza özel: eşitlemeye ve yedeklenen hesap verisine girmez, çıkışta silinmez.
import Foundation

/// Son soruş: gün (YYYY-MM-DD), o günkü uygulama sürümü, Android'de "Puan ver"e basıldı mı
public struct ReviewAskState: Equatable, Sendable {
    public static let storageKey = "solvato_reviewAsk"

    public var day: String
    public var version: String
    /// Android "Puan ver": bir daha hiç sorulmaz (iOS'ta Apple sonucu bildirmez, hep false)
    public var rated: Bool

    public init(day: String, version: String, rated: Bool = false) {
        self.day = day
        self.version = version
        self.rated = rated
    }

    public init?(json: JSON) {
        guard let d = json["day"]?.string, let v = json["version"]?.string else { return nil }
        self.init(day: d, version: v, rated: json["rated"]?.bool ?? false)
    }

    public var json: JSON {
        .object(OrderedMap([("day", .string(day)), ("version", .string(version)), ("rated", .bool(rated))]))
    }
}

public enum ReviewAsk {
    /// Tur oynanan en az gün sayısı
    public static let minDays = 5
    /// Tekrar sormadan önce en az geçen gün (sürüm de değişmiş olmalı)
    public static let gapDays = 120
    /// Pencere tur sonucu ekranı açıldıktan bu kadar sonra çıkar (sn; sonuç önce görünsün)
    public static let delay = 1.0

    // Android penceresi (iOS'ta Apple'ın metni)
    public static let title = "Solfado'yu beğendin mi?"
    public static let text = "Bir puan vermen başka öğrencilerin de bizi bulmasına yardım eder."
    public static let rate = "Puan ver"
    public static let later = "Sonra"

    /// Tur oynanan farklı gün sayısı (istatistiklerdeki günlük tur kaydı)
    public static func playedDays(_ stats: AppStats) -> Int { stats.dailyLog.entries.filter { $0.value > 0 }.count }

    /// Bu tur sonucunda puan istensin mi
    /// - Parameters:
    ///   - stars: bu turun yıldızı (yalnız 3)
    ///   - celebrating: ekranda kutlama penceresi var (sonraki uygun tura kalır)
    ///   - version: uygulama sürümü (CFBundleShortVersionString / versionName)
    ///   - today: bugünün gün anahtarı
    public static func shouldAsk(
        _ state: ReviewAskState?, playedDays: Int, stars: Int, celebrating: Bool, version: String, today: String,
        clock: DayClock = DayClock()
    ) -> Bool {
        guard playedDays >= minDays, stars == 3, !celebrating else { return false }
        guard let state else { return true }
        if state.rated { return false }
        guard state.version != version, let gap = daysBetween(state.day, today, clock: clock) else { return false }
        return gap >= gapDays
    }

    /// İki gün anahtarı arasındaki gün farkı (bozuk anahtarda nil)
    static func daysBetween(_ a: String, _ b: String, clock: DayClock) -> Int? {
        func date(_ k: String) -> Date? {
            let p = k.split(separator: "-").compactMap { Int($0) }
            guard p.count == 3 else { return nil }
            return clock.date(year: p[0], month: p[1], day: p[2])
        }
        guard let da = date(a), let db = date(b) else { return nil }
        return clock.calendar.dateComponents([.day], from: da, to: db).day
    }
}

extension Persistence {
    // MARK: Puan ver (solvato_reviewAsk; puan-ver.md). Cihaza özel: eşitlemeye girmez, çıkışta silinmez
    public func reviewAsk() -> ReviewAskState? {
        store.read(ReviewAskState.storageKey).flatMap { try? JSON.parse($0) }.flatMap(ReviewAskState.init(json:))
    }
    public func save(_ r: ReviewAskState) { store.write(ReviewAskState.storageKey, r.json.serialized) }
}
