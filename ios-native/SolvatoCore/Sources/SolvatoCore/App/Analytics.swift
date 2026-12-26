// Kimliksiz kullanım sayımları (docs/ozellikler/analitik.md, veri-kullanici-hesabinda.md): gönderilen olayların listesi
// ve alanları (tek yer), telefondaki sıra (`solvato_analytics_v1`), bir kez / günde bir / haftada bir kuralları, toplu
// gönderim ve metinler. Olaylarda cihazı ya da kişiyi ayırt eden hiçbir alan yok (numara, sıra, saat yok; zaman yalnız gün).
// Ağ Solvato/Analytics/AnalyticsNetwork.swift'te, akış AnalyticsService'te; olaylar AppModel.track'ten gelir (AnalyticsTests).
import Foundation

public enum AnalyticsConfig {
    /// Kendi sunucumuz (Cloudflare Worker, solvato-admin). nil yapılırsa hiçbir şey gönderilmez.
    public static let serverBase: String? = "https://solvato.solfado.workers.dev"
    public static let path = "/v1/counts"
    /// Bir istekte en çok olay
    public static let batchLimit = 200
    /// Telefonda bekleyen en çok olay (dolarsa en eskiler atılır)
    public static let queueLimit = 1000
    /// Yanlış nota konumları: turda en çok
    public static let wrongNotesLimit = 10
    /// Son ünvana bu kadar XP kalınca "yaklaştı" sayılır (panelin eşiği)
    public static let nearXP = 2000
    /// Kurulumdan kaç gün sonraki açılış sayılır
    public static let returnDays = [1, 7, 30]
}

/// Cihaz türü
public enum DeviceForm: String, Sendable {
    case phone, tablet
}

/// Haftalık dağılım sayımları için telefonun o anki durumu. Her alan ayrı bir sayım olarak gider, birlikte görünmez.
public struct AnalyticsProfile: Equatable, Sendable {
    public var xp: Int
    /// Uygulama sürümü ("1.1") ve işletim sistemi ("ios-18.2")
    public var app: String
    public var os: String
    public var theme: ThemeMode
    public var largeText: Bool
    public var voiceOver: Bool
    public var turkish: Bool
    public init(xp: Int, app: String, os: String, theme: ThemeMode, largeText: Bool, voiceOver: Bool, turkish: Bool) {
        self.xp = xp
        self.app = app
        self.os = os
        self.theme = theme
        self.largeText = largeText
        self.voiceOver = voiceOver
        self.turkish = turkish
    }

    /// XP gönderilmez: yalnız ünvanın sırası (1–15) ve son ünvana yaklaşıp yaklaşmadığı
    public var fields: [(field: String, value: String)] {
        let xp = max(0, xp), rank = Ranks.from(xp: xp).rank, last = Ranks.all.last!.min
        return [
            ("rank", "\(rank)"), ("nearLast", "\(xp < last && xp >= last - AnalyticsConfig.nearXP)"), ("app", app), ("os", os),
            ("theme", theme.rawValue), ("largeText", "\(largeText)"), ("voiceOver", "\(voiceOver)"), ("lang", turkish ? "tr" : "other"),
        ]
    }
}

/// Cihazda ilk kez olunca bir kez sayılanlar (`first`)
public enum FirstTime: String, Sendable, CaseIterable {
    case roundStarted = "round_started"
    case roundFinished = "round_finished"
    case account
    case teacherCode = "teacher_code"
    case reminder
}

/// Turun türü (round_end, round_exit)
public enum RoundKind: String, Sendable, CaseIterable {
    /// Konu turu (Karışık, Sol Anahtarı… ya da zayıf notalar / hataların tekrarı)
    case topic
    /// Akor turu
    case chord
    /// Ritmi Tut
    case rhythm
    /// Günün meydan okuması
    case daily
    /// Kodla meydan okuma
    case challenge
    /// Akor düellosu (oyun)
    case duel
}

/// Tanıtım nasıl bitti
public enum OnboardingEnd: String, Sendable {
    /// "Başlayalım" (ya da tanıtımda var olan hesaba girildi)
    case done
    /// "Atla"
    case skipped
    /// "Ben öğretmenim"
    case teacher
}

/// Hesap olayı (sağlayıcı ve hesap kimliği gönderilmez)
public enum AccountAction: String, Sendable {
    case created, signin, signout, deleted
}

/// Gönderilen olaylar. Alanlar `props`'ta; başka hiçbir şey eklenmez.
public enum AnalyticsEvent: Equatable, Sendable {
    /// O gün / o takvim haftası ilk açılış
    case activeDay, activeWeek
    /// İlk kurulum (bir kez)
    case install
    /// Kurulumdan tam 1, 7 ya da 30 gün sonra açıldı; `cohortWeek`: kurulum haftasının pazartesisi
    case returned(day: Int, cohortWeek: String)
    case first(FirstTime)
    /// Haftalık dağılımın tek alanı
    case weekProfile(field: String, value: String)
    case onboardingStep(OnboardingStep)
    case onboardingEnd(OnboardingEnd, level: Int, clef: ClefChoice, goal: Int)
    case roundEnd(kind: RoundKind, topic: String, level: Int, questions: Int, correct: Int, seconds: Int, wrongNotes: [String])
    case roundExit(kind: RoundKind, topic: String, answered: Int)
    case lessonOpen(String)
    /// Çalışma süresi. Telefonda gün gün toplanır, gün bitince bir kez gönderilir (sıraya doğrudan girmez).
    case studyTime(seconds: Int)
    case teacherCode(applied: Bool)
    case reminder(on: Bool)
    case account(AccountAction)
    /// Kullanım verisi kapatıldı (son olay)
    case analyticsOff

    public var name: String {
        switch self {
        case .activeDay: "active_day"
        case .activeWeek: "active_week"
        case .install: "install"
        case .returned: "return"
        case .first: "first"
        case .weekProfile: "week_profile"
        case .onboardingStep: "onboarding_step"
        case .onboardingEnd: "onboarding_end"
        case .roundEnd: "round_end"
        case .roundExit: "round_exit"
        case .lessonOpen: "lesson_open"
        case .studyTime: "study_time"
        case .teacherCode: "teacher_code"
        case .reminder: "reminder"
        case .account: "account"
        case .analyticsOff: "analytics_off"
        }
    }

    /// Olay adı → izin verilen alanlar (sunucu da yalnız bunları kabul eder: solvato-admin worker/src/analytics.ts)
    public static let schema: [String: [String]] = [
        "active_day": [],
        "active_week": [],
        "install": [],
        "return": ["day", "cohortWeek"],
        "first": ["what"],
        "week_profile": ["field", "value"],
        "onboarding_step": ["step"],
        "onboarding_end": ["result", "level", "clef", "goal"],
        "round_end": ["kind", "topic", "level", "questions", "correct", "seconds", "wrong"],
        "round_exit": ["kind", "topic", "answered"],
        "lesson_open": ["lesson"],
        "study_time": ["seconds"],
        "teacher_code": ["action"],
        "reminder": ["action"],
        "account": ["action"],
        "analytics_off": [],
    ]

    public var props: OrderedMap<JSON> {
        func n(_ i: Int) -> JSON { .number(Double(i)) }
        switch self {
        case .activeDay, .activeWeek, .install, .analyticsOff:
            return OrderedMap()
        case let .returned(day, week):
            return OrderedMap([("day", n(day)), ("cohortWeek", .string(week))])
        case let .first(f):
            return OrderedMap([("what", .string(f.rawValue))])
        case let .weekProfile(field, value):
            return OrderedMap([("field", .string(field)), ("value", .string(value))])
        case let .onboardingStep(s):
            return OrderedMap([("step", .string(s.analyticsName))])
        case let .onboardingEnd(r, level, clef, goal):
            return OrderedMap([("result", .string(r.rawValue)), ("level", n(level)), ("clef", .string(clef.rawValue)), ("goal", n(goal))])
        case let .roundEnd(kind, topic, level, q, c, sec, wrong):
            return OrderedMap([
                ("kind", .string(kind.rawValue)), ("topic", .string(topic)), ("level", n(level)), ("questions", n(q)), ("correct", n(c)),
                ("seconds", n(sec)), ("wrong", .array(wrong.prefix(AnalyticsConfig.wrongNotesLimit).map(JSON.string))),
            ])
        case let .roundExit(kind, topic, answered):
            return OrderedMap([("kind", .string(kind.rawValue)), ("topic", .string(topic)), ("answered", n(answered))])
        case let .lessonOpen(id):
            return OrderedMap([("lesson", .string(id))])
        case let .studyTime(s):
            return OrderedMap([("seconds", n(s))])
        case let .teacherCode(applied):
            return OrderedMap([("action", .string(applied ? "applied" : "removed"))])
        case let .reminder(on):
            return OrderedMap([("action", .string(on ? "on" : "off"))])
        case let .account(a):
            return OrderedMap([("action", .string(a.rawValue))])
        }
    }
}

extension OnboardingStep {
    /// Huni adımının adı (panelde sırasıyla)
    public var analyticsName: String {
        switch self {
        case .intro: "intro"
        case .try1: "do"
        case .try2: "sol"
        case .teacher: "teacher"
        case .setup: "setup"
        case .done: "done"
        }
    }
}

extension AnalyticsEvent {
    /// Bu olay hangi "ilk kez" sayımlarını getirir
    var firsts: [FirstTime] {
        switch self {
        case .roundEnd: [.roundStarted, .roundFinished]
        case .roundExit: [.roundStarted]
        case .account(.created), .account(.signin): [.account]
        case .teacherCode(applied: true): [.teacherCode]
        case .reminder(on: true): [.reminder]
        default: []
        }
    }
}

/// Tur olaylarının yardımcıları
public enum RoundAnalytics {
    /// Yanlış cevaplanan nota sorularının porte konumları ("treble:70"), sırasıyla, tekrarsız, en çok 10
    public static func wrongNotes(_ results: [SessionResult]) -> [String] {
        var out: [String] = []
        for r in results where !r.correct && r.category == .noteIdentification {
            guard let c = r.clef, let y = r.noteY else { continue }
            let k = "\(c.rawValue):\(y)"
            if !out.contains(k) { out.append(k) }
            if out.count == AnalyticsConfig.wrongNotesLimit { break }
        }
        return out
    }

    /// Konu turunun adı: konu (`treble`…), zayıf notalar `weak`, hataların tekrarı `retry`
    public static func topic(_ cat: FilterCategory, label: String?) -> String {
        switch label {
        case "Zayıf notalar": "weak"
        case "Hataların tekrarı": "retry"
        default: cat.rawValue
        }
    }

    /// Cevapların toplam süresi (sn)
    public static func seconds(_ ms: [Int]) -> Int { Int((Double(ms.reduce(0, +)) / 1000).rounded()) }
}

/// Telefondaki kayıt: anahtar, bekleyen olaylar, bugünkü çalışma süresi ve "bir kez" sayımlarının işaretleri. İşaretler
/// ve kurulum günü yalnız telefonda durur. Ayarlar'da değil ayrı kayıtta: eşitlenmez ve çıkışta silinmez.
public struct AnalyticsState: Equatable, Sendable {
    public static let storageKey = "solvato_analytics_v1"
    /// Kaydın biçimi: 2 = kimliksiz. Daha eskisi cihaz numarası taşırdı; okunurken numara ve bekleyenler atılır.
    static let format = 2

    /// "Kullanım verisi paylaş"
    public var enabled = true
    /// Gönderilmeyi bekleyen olaylar (en eski önde)
    public private(set) var queue: [JSON] = []
    /// Şimdiye kadar sıradan çıkan olay sayısı (yalnız bellekte; gönderilirken sıra değişirse yanlış olay silinmesin)
    private var removed = 0
    /// Kullanıcı anahtarı gördü (tanıtım ya da Ana sayfa bildirimi): ancak bundan sonra gönderilir
    public var noticed = false
    /// Güncellemeyle gelen kullanıcı: Ana sayfada bir kez bildirim gösterilecek
    public var needsNotice = false
    /// Çalışma süresi: gün ve o günün toplamı (sn)
    public private(set) var studyDay = ""
    public private(set) var studySeconds = 0
    /// Kurulum günü; güncellemeyle gelen kurulumda boş (kurulum ve geri gelme sayılmaz)
    public private(set) var installDay = ""
    /// Kurulum henüz sayılmadı (yalnız yeni kurulumda true başlar)
    public private(set) var isNew = false
    /// En son sayılan gün ve hafta (pazartesi)
    public private(set) var activeDay = ""
    public private(set) var activeWeek = ""
    /// Daha önce olmuş "ilk"ler
    public private(set) var done: Set<FirstTime> = []

    public init() {}

    /// Uygulama açılırken kayıt. `saved` yoksa yeni kurulum ya da analitik öncesi sürümden güncelleme (tanıtım bitmiş);
    /// eski biçimdeyse güncelleme. Güncellemede kurulum, geri gelme ve daha önce yapılmış ilkler (`done`) sayılmaz.
    public static func start(saved: JSON?, onboarded: Bool, done: Set<FirstTime>) -> AnalyticsState {
        if let saved, saved["format"]?.int ?? 0 >= format { return AnalyticsState(json: saved) }
        var s = AnalyticsState()
        if let saved {
            s.enabled = saved["enabled"]?.bool ?? true
            s.noticed = saved["noticed"]?.bool ?? false
            s.needsNotice = saved["needsNotice"]?.bool ?? false
            s.done = done
        } else if onboarded {
            s.needsNotice = true
            s.done = done
        } else {
            s.isNew = true
        }
        return s
    }

    /// Uygulama açıldı ya da öne geldi: gün, hafta, kurulum, geri gelme ve haftalık dağılım gerekiyorsa bir kez sayılır
    public mutating func opened(_ now: Now, profile: AnalyticsProfile) {
        let day = now.clock.dayKey(now.date)
        rollStudy(day: day)
        guard enabled else { return }
        if isNew {
            isNew = false
            installDay = day
            append(.install, day: day)
        }
        guard day != activeDay else { return }
        activeDay = day
        append(.activeDay, day: day)
        if let install = Self.date(installDay, now.clock) {
            let passed = now.clock.calendar.dateComponents([.day], from: install, to: now.clock.startOfDay(now.date)).day ?? 0
            if AnalyticsConfig.returnDays.contains(passed) {
                append(.returned(day: passed, cohortWeek: Self.monday(install, now.clock)), day: day)
            }
        }
        let week = Self.monday(now.date, now.clock)
        guard week != activeWeek else { return }
        activeWeek = week
        append(.activeWeek, day: day)
        for f in profile.fields { append(.weekProfile(field: f.field, value: f.value), day: day) }
    }

    /// Olay sıraya girer (kapalıysa yalnız "ilk kez" işaretlenir). Çalışma süresi gün gün toplanır; gün değişince önceki
    /// günün toplamı tek `study_time` olayı olur.
    public mutating func record(_ e: AnalyticsEvent, day: String) {
        let new = e.firsts.filter { !done.contains($0) }
        done.formUnion(new)
        guard enabled else { return }
        rollStudy(day: day)
        if case let .studyTime(s) = e {
            guard s > 0 else { return }
            studyDay = day
            studySeconds += s
            return
        }
        append(e, day: day)
        for f in new { append(.first(f), day: day) }
    }

    /// Gün değiştiyse önceki günün çalışma süresi o günün tarihiyle sıraya girer
    public mutating func rollStudy(day: String) {
        guard enabled, !studyDay.isEmpty, studyDay != day else { return }
        if studySeconds > 0 { append(.studyTime(seconds: studySeconds), day: studyDay) }
        studyDay = ""
        studySeconds = 0
    }

    private mutating func append(_ e: AnalyticsEvent, day: String) {
        queue.append(Self.eventJSON(e, day: day))
        drop(queue.count - AnalyticsConfig.queueLimit)
    }

    private mutating func drop(_ n: Int) {
        guard n > 0 else { return }
        queue.removeFirst(n)
        removed += n
    }

    private static func monday(_ d: Date, _ clock: DayClock) -> String { clock.dayKey(clock.periodRange(.week, now: d).from) }
    private static func date(_ day: String, _ clock: DayClock) -> Date? {
        let p = day.split(separator: "-").compactMap { Int($0) }
        return p.count == 3 ? clock.date(year: p[0], month: p[1], day: p[2]) : nil
    }

    /// Bir olayın gönderilen hâli: ad, gün, alanlar. Başka hiçbir şey yok.
    public static func eventJSON(_ e: AnalyticsEvent, day: String) -> JSON {
        .object(OrderedMap([("name", .string(e.name)), ("day", .string(day)), ("props", .object(e.props))]))
    }

    /// Gönderilecek parti: olaylar ve gönderilince sıradan nereye kadar çıkılacağı
    public struct Batch: Equatable, Sendable {
        public let events: [JSON]
        let end: Int
    }

    /// En çok 200 olay; kapalıyken, kullanıcı henüz görmeden ya da sıra boşken nil
    public var batch: Batch? {
        guard enabled, noticed, !queue.isEmpty else { return nil }
        let e = Array(queue.prefix(AnalyticsConfig.batchLimit))
        return Batch(events: e, end: removed + e.count)
    }

    /// İstek gövdesi: platform, cihaz türü (telefon / tablet) ve sayımlar
    public static func body(_ events: [JSON], platform: String = "ios", form: DeviceForm) -> JSON {
        .object(OrderedMap([("platform", .string(platform)), ("form", .string(form.rawValue)), ("counts", .array(events))]))
    }

    /// Sunucu aldı: partidekiler sıradan çıkar (gönderilirken yeni gelenler kalır)
    public mutating func acknowledge(_ b: Batch) { drop(min(b.end - removed, queue.count)) }

    /// Kullanıcı gördü (tanıtım bitti ya da Ana sayfa bildirimi gösterildi). Güncellemeyle gelen kullanıcıda bildirim
    /// gösterilmeden tanıtımın atlanması yetmez (yalnız "Başlayalım"la biten tanıtım Ayarların kartını göstermiştir).
    public mutating func onboardingFinished(_ end: OnboardingEnd) {
        if needsNotice && end != .done { return }
        noticeShown()
    }

    public mutating func noticeShown() {
        noticed = true
        needsNotice = false
    }

    /// Anahtar açıldı ya da kapandı. Kapanınca bekleyen olaylar ve süre silinir; kullanıcı daha önce gönderime izin
    /// vermişse son olay (`analytics_off`) döner, yalnız o gönderilir.
    public mutating func setEnabled(_ on: Bool, day: String) -> [JSON]? {
        guard on != enabled else { return nil }
        enabled = on
        guard !on else { return nil }
        drop(queue.count)
        studyDay = ""
        studySeconds = 0
        return noticed ? [Self.eventJSON(.analyticsOff, day: day)] : nil
    }

    // MARK: Kayıt
    public var json: JSON {
        var o = OrderedMap<JSON>()
        o["format"] = .number(Double(Self.format))
        o["enabled"] = .bool(enabled)
        o["queue"] = .array(queue)
        o["noticed"] = .bool(noticed)
        o["needsNotice"] = .bool(needsNotice)
        o["studyDay"] = .string(studyDay)
        o["studySeconds"] = .number(Double(studySeconds))
        o["installDay"] = .string(installDay)
        o["isNew"] = .bool(isNew)
        o["activeDay"] = .string(activeDay)
        o["activeWeek"] = .string(activeWeek)
        o["done"] = .array(FirstTime.allCases.filter(done.contains).map { .string($0.rawValue) })
        return .object(o)
    }

    init(json j: JSON) {
        enabled = j["enabled"]?.bool ?? true
        queue = j["queue"]?.array ?? []
        noticed = j["noticed"]?.bool ?? false
        needsNotice = j["needsNotice"]?.bool ?? false
        studyDay = j["studyDay"]?.string ?? ""
        studySeconds = j["studySeconds"]?.int ?? 0
        installDay = j["installDay"]?.string ?? ""
        isNew = j["isNew"]?.bool ?? false
        activeDay = j["activeDay"]?.string ?? ""
        activeWeek = j["activeWeek"]?.string ?? ""
        done = Set((j["done"]?.array ?? []).compactMap { $0.string.flatMap(FirstTime.init(rawValue:)) })
    }
}

extension AppModel {
    /// Kullanım sayımlarının kaydı (uygulama açılırken bir kez)
    public func startAnalytics() -> AnalyticsState {
        var done: Set<FirstTime> = []
        if stats.totalSessions > 0 { done.formUnion([.roundStarted, .roundFinished]) }
        if persistence.loadAccount() != nil || persistence.loadSyncState() != nil { done.insert(.account) }
        if !settings.teacherCode.isEmpty { done.insert(.teacherCode) }
        if settings.reminder { done.insert(.reminder) }
        return .start(saved: persistence.loadAnalytics(), onboarded: settings.onboarded, done: done)
    }
}

/// Analitik metinleri (tanıtım kartı, Ayarlar satırı, Ana sayfa bildirimi)
public enum AnalyticsText {
    public static let cardTitle = "Gizlilik"
    public static let toggle = "Uygulamayı geliştirmemize yardım et"
    public static let toggleSub =
        "Solfado'yu geliştirebilmemiz için hangi ekranların ne kadar kullanıldığını kimliksiz sayılar olarak gönderir. Seni ya da cihazını tanıtan hiçbir şey gitmez."
    public static let settingsRow = "Kullanım verisi paylaş"
    public static let settingsSub = "Kimliksiz sayılar; ayrıntı Gizlilik'te"
    public static let notice = "Yeni: adsız kullanım verisi. Ayarlar'dan kapatabilirsin."
}
