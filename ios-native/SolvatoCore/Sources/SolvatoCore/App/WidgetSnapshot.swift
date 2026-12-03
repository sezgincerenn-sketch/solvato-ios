// Ana ekran ve kilit ekranı widget'ları (docs/ozellikler/widget.md, kilit-ekrani-widget.md): uygulamanın widget için yazdığı küçük özet ve "şu tarih ve saatte
// widget ne gösterir" hesabı. Özette yalnız sayılar var (hedef, seri, son seri günü, son 14 günün soru sayıları, ilk
// kullanım mı); isim, öğretmen kodu, cevap yok. Sayılar uygulamadaki kurallardan: seri K-07 `Progress.currentStreak`,
// hafta şeridi K-13 `WeeklyReport` ile aynı gün durumları. Widget (SolvatoWidget/) bunu çizer, uygulama
// (Solvato/Widget/WidgetBridge.swift) yazar.
import Foundation

public struct WidgetSnapshot: Equatable, Sendable {
    /// Paylaşılan anahtar zinciri kaydının adı (yeni anahtar, `solvato_` önekli)
    public static let storageKey = "solvato_widget_v1"
    /// Özete giren gün sayısı (hafta şeridi ve gece yarısından sonrası için yeter)
    public static let dayWindow = 14

    public var goal: Int
    public var streak: Int
    /// Seri sayılan son gün ("Wed Nov 18 2026", AppStats.lastPlayDate)
    public var lastPlayDate: String
    /// Gün (YYYY-MM-DD) → çözülen soru, son 14 gün
    public var days: [String: Int]
    /// Tanıtım bitti ve en az bir soru çözüldü
    public var started: Bool

    public init(goal: Int, streak: Int, lastPlayDate: String, days: [String: Int], started: Bool) {
        self.goal = goal
        self.streak = streak
        self.lastPlayDate = lastPlayDate
        self.days = days
        self.started = started
    }

    public init(stats: AppStats, settings: Settings, now: Now) {
        let clock = now.clock
        let today = clock.startOfDay(now.date)
        var d: [String: Int] = [:]
        for i in 0..<Self.dayWindow {
            let c = clock.calendar.dateComponents([.year, .month, .day], from: today)
            let key = clock.dayKey(clock.date(year: c.year!, month: c.month!, day: c.day! - i))
            if let q = stats.dailyQuestions[key], q > 0 { d[key] = q }
        }
        let answered = !stats.dailyQuestions.keys.isEmpty || stats.totalSessions > 0
        self.init(
            goal: settings.dailyGoal, streak: stats.streak, lastPlayDate: stats.lastPlayDate, days: d,
            started: settings.onboarded && answered)
    }

    // MARK: Kayıt (JSON)
    public var json: JSON {
        var days = OrderedMap<JSON>()
        for k in self.days.keys.sorted() { days[k] = .number(Double(self.days[k]!)) }
        return .object(
            OrderedMap([
                ("goal", .number(Double(goal))), ("streak", .number(Double(streak))), ("lastPlayDate", .string(lastPlayDate)),
                ("days", .object(days)), ("started", .bool(started)),
            ]))
    }

    public init?(json: JSON) {
        guard let goal = json["goal"]?.int, let streak = json["streak"]?.int else { return nil }
        var d: [String: Int] = [:]
        if let o = json["days"]?.object { for k in o.keys { if let v = o[k]?.int { d[k] = v } } }
        self.init(
            goal: goal, streak: streak, lastPlayDate: json["lastPlayDate"]?.string ?? "", days: d,
            started: json["started"]?.bool ?? false)
    }
}

/// Widget'ın bir andaki içeriği
public struct WidgetContent: Equatable, Sendable {
    public enum Mode: Equatable, Sendable {
        /// Tanıtım bitmemiş ya da hiç soru çözülmemiş
        case firstUse
        case normal
        /// Hedef tamam: halka yeşil
        case done
        /// 18:00'den sonra, seri ≥ 1, hedef tamam değil: alev turuncu
        case evening
        /// 22:00'den sonra aynı koşul: kırmızı
        case lastCall(hoursLeft: Int)
    }

    public enum Pose: Equatable, Sendable { case idle, wave, cheer }

    public enum DayFill: Equatable, Sendable { case full, half, empty }

    public struct Day: Equatable, Sendable {
        /// Pt Sa Ça Pe Cu Ct Pz
        public var label: String
        public var fill: DayFill
        public var isToday: Bool
        public var future: Bool
    }

    /// Widget'ın kimliği (uygulama ekli widget'ları bununla tanır)
    public static let kind = "solfado.today"
    public static let title = "Solfado · Bugün"
    public static let galleryText = "Günlük hedefin ve serin."
    public static let weekTitle = "Bu hafta"
    static let weekLabels = ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"]

    public var mode: Mode
    public var count: Int
    public var goal: Int
    public var streak: Int
    /// Halkanın doluluğu 0…1
    public var progress: Double
    /// "12/20"
    public var ringText: String
    /// "soru" / "Hedef tamam"
    public var ringSub: String
    /// "5 gün" / "Seri yok" / "5 gün · Serin bugün bitmesin" / "Serini kaybedeceksin · 2 saat kaldı" / "İlk turunu çöz"
    public var streakLine: String
    public var pose: Pose
    public var week: [Day]
    /// "3 gün çalıştın"
    public var weekText: String
    /// VoiceOver
    public var accessibilityLabel: String

    // MARK: Kilit ekranı (kilit-ekrani-widget.md)
    /// Yuvarlak: ortada "12", altında "/20"
    public var lockCount: String
    public var lockGoal: String
    /// Hedef tamam: yuvarlakta ✓, dikdörtgende yıldız
    public var lockDone: Bool
    /// Dikdörtgenin ilk satırı: "5 gün" / "Seri yok" / ilk kullanımda "Solfado"
    public var rectTitle: String
    /// Dikdörtgenin son satırı: "Bugün 12/20 soru" / "Hedef tamam" / "Serin bugün bitmesin" / "2 saat kaldı · Serin
    /// bitmesin" / "İlk turunu çöz"
    public var rectDetail: String
    /// Tek satır: "5 gün · 12/20" / "Seri yok · 3/20" / "5 gün · Hedef tamam" / uyarılar / "Solfado · İlk turunu çöz"
    public var inlineText: String
    /// Alev simgesi (dikdörtgen: ilk kullanım dışında; tek satır: seri varsa)
    public var rectShowsFlame: Bool { mode != .firstUse }
    public var inlineShowsFlame: Bool { mode != .firstUse && streak > 0 }
    /// Alev dolu (seri ≥ 1); uyarıda dolu ve kalın
    public var flameFilled: Bool { streak > 0 }
    public var flameBold: Bool {
        switch mode {
        case .evening, .lastCall: true
        default: false
        }
    }
    /// Dikdörtgendeki hedef çubuğu (ilk kullanımda yok)
    public var rectShowsBar: Bool { mode != .firstUse }

    /// "2 saat kaldı" / "1 saatten az kaldı"
    static func hoursLeftText(_ h: Int) -> String { h <= 1 ? "1 saatten az kaldı" : "\(h) saat kaldı" }
    static let lockWarning = "Serin bitmesin"

    public init(_ s: WidgetSnapshot, now: Now) {
        let clock = now.clock
        let todayKey = now.todayKey
        goal = max(1, s.goal)
        count = s.days[todayKey] ?? 0
        var st = AppStats()
        st.streak = s.streak
        st.lastPlayDate = s.lastPlayDate
        streak = Progress.currentStreak(st, now: now)
        let hour = clock.calendar.component(.hour, from: now.date)
        let done = count >= goal
        if !s.started {
            mode = .firstUse
        } else if done {
            mode = .done
        } else if streak >= 1 && hour >= 22 {
            mode = .lastCall(hoursLeft: 24 - hour)
        } else if streak >= 1 && hour >= 18 {
            mode = .evening
        } else {
            mode = .normal
        }
        progress = min(1, Double(count) / Double(goal))
        ringText = "\(count)/\(goal)"
        ringSub = done && s.started ? "Hedef tamam" : "soru"
        let streakText = streak > 0 ? "\(streak) gün" : "Seri yok"
        switch mode {
        case .firstUse: streakLine = "İlk turunu çöz"
        case .evening: streakLine = "\(streakText) · Serin bugün bitmesin"
        case let .lastCall(h): streakLine = "Serini kaybedeceksin · " + Self.hoursLeftText(h)
        case .normal, .done: streakLine = streakText
        }
        switch mode {
        case .done: pose = .cheer
        case .firstUse, .evening, .lastCall: pose = .wave
        case .normal: pose = .idle
        }

        // Hafta şeridi: Pazartesi–Pazar (WeeklyReport ile aynı gün durumları)
        let (from, to) = clock.periodRange(.week, now: now.date)
        let dates = clock.eachDay(from: from, to: to)
        let g = goal
        week = dates.enumerated().map { i, d in
            let key = clock.dayKey(d)
            let q = s.started ? (s.days[key] ?? 0) : 0
            return Day(
                label: Self.weekLabels[i], fill: q >= g ? .full : q > 0 ? .half : .empty, isToday: key == todayKey,
                future: clock.isFuture(d, now: now.date))
        }
        let active = week.filter { $0.fill != .empty }.count
        weekText = active > 0 ? "\(active) gün çalıştın" : "Henüz çalışmadın"

        var a = "Bugün \(count)/\(goal) soru."
        if mode == .done { a += " Hedef tamam." }
        a += streak > 0 ? " Seri \(streak) gün." : " Seri yok."
        switch mode {
        case .firstUse: a = "Bugün 0/\(goal) soru. İlk turunu çöz."
        case .evening: a += " Serin bugün bitmesin."
        case let .lastCall(h): a += " Serini kaybedeceksin, " + Self.hoursLeftText(h) + "."
        case .normal, .done: break
        }
        accessibilityLabel = a

        lockCount = "\(count)"
        lockGoal = "/\(goal)"
        lockDone = mode == .done
        rectTitle = mode == .firstUse ? "Solfado" : streakText
        switch mode {
        case .firstUse:
            rectDetail = "İlk turunu çöz"
            inlineText = "Solfado · İlk turunu çöz"
        case .done:
            rectDetail = "Hedef tamam"
            inlineText = "\(streakText) · Hedef tamam"
        case .evening:
            rectDetail = "Serin bugün bitmesin"
            inlineText = rectDetail
        case let .lastCall(h):
            rectDetail = Self.hoursLeftText(h) + " · " + Self.lockWarning
            inlineText = rectDetail
        case .normal:
            rectDetail = "Bugün \(count)/\(goal) soru"
            inlineText = "\(streakText) · \(count)/\(goal)"
        }
    }

    /// Widget'a dokununca açılan bağlantı: bugünün turu (kilit-ekrani-widget.md)
    public static let tapURL = "solfado://today"

    /// Hafta şeridinin VoiceOver metni (orta boy)
    public var weekAccessibilityLabel: String { "Bu hafta " + (weekText == "Henüz çalışmadın" ? "henüz çalışmadın." : "\(weekText).") }

    /// Widget'ın kendiliğinden yenilenmesi gereken anlar: sonraki 18:00, 22:00, 23:00 ve gece yarısı (ve ertesi günün
    /// aynı saatleri), sıralı. Uygulama açılmasa da uyarılar ve yeni gün zamanında gelir.
    public static func refreshDates(after date: Date, clock: DayClock) -> [Date] {
        let start = clock.startOfDay(date)
        var out: [Date] = []
        for dayOffset in 0...1 {
            let c = clock.calendar.dateComponents([.year, .month, .day], from: start)
            let day = clock.date(year: c.year!, month: c.month!, day: c.day! + dayOffset)
            let next = clock.date(year: c.year!, month: c.month!, day: c.day! + dayOffset + 1)
            let times = [18, 22, 23].compactMap { clock.calendar.date(bySettingHour: $0, minute: 0, second: 0, of: day) } + [next]
            for t in times where t > date && !out.contains(t) { out.append(t) }
        }
        return out.sorted()
    }
}

/// Widget bağlantıları: `solfado://today` bugünün turunu başlatır (kilit-ekrani-widget.md); eski `solfado://home` Ana
/// sayfayı açar (daha önce eklenmiş widget'lar ve eski sürümler için korunur)
public enum WidgetLink: Equatable, Sendable {
    case today, home

    public init?(url: URL) {
        guard url.scheme == "solfado" else { return nil }
        switch url.host {
        case "today": self = .today
        case "home": self = .home
        default: return nil
        }
    }
}
