// Anonim kullanım analitiği (docs/ozellikler/analitik.md): gönderilen olayların listesi ve alanları (tek yer), telefondaki
// sıra (`solvato_analytics_v1`: anahtar, rastgele cihaz kimliği, bekleyen olaylar), toplu gönderim kuralları ve
// metinler. Ağ Solvato/Analytics/AnalyticsNetwork.swift'te, akış AnalyticsService'te; olaylar AppModel.track'ten gelir.
// Ad, hesap kimliği, e-posta, öğretmen kodu, IP, konum, cihaz adı ya da modeli hiçbir olaya girmez (AnalyticsTests).
import Foundation

public enum AnalyticsConfig {
    /// Kendi sunucumuz (hesapla aynı Worker, solvato-admin). nil yapılırsa hiçbir şey gönderilmez.
    public static let serverBase: String? = "https://solvato.solfado.workers.dev"
    public static let path = "/v1/events"
    /// Bir istekte en çok olay
    public static let batchLimit = 200
    /// Telefonda bekleyen en çok olay (dolarsa en eskiler atılır)
    public static let queueLimit = 1000
    /// Yanlış nota konumları: turda en çok
    public static let wrongNotesLimit = 10
}

/// Cihaz türü
public enum DeviceForm: String, Sendable {
    case phone, tablet
}

/// Olaylara eklenen sabit bilgiler: uygulama sürümü ve cihaz türü (platform hep `ios`)
public struct AnalyticsContext: Equatable, Sendable {
    public var version: String
    public var form: DeviceForm
    public init(version: String, form: DeviceForm) {
        self.version = version
        self.form = form
    }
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
    /// Açılış. `xp`: telefondaki toplam XP; ünvan (1–15) bundan `Ranks` ile hesaplanır (docs/ozellikler/panel-unvan.md)
    case open(ios: String, theme: ThemeMode, largeText: Bool, voiceOver: Bool, turkish: Bool, xp: Int)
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
        case .open: "open"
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
        "open": ["ios", "theme", "largeText", "voiceOver", "lang", "rank", "xp"],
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
        case let .open(ios, theme, large, vo, tr, xp):
            let xp = max(0, xp)
            return OrderedMap([
                ("ios", .string(ios)), ("theme", .string(theme.rawValue)), ("largeText", .bool(large)), ("voiceOver", .bool(vo)),
                ("lang", .string(tr ? "tr" : "other")), ("rank", n(Ranks.from(xp: xp).rank)), ("xp", n(xp)),
            ])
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
        case .analyticsOff:
            return OrderedMap()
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

/// Telefondaki analitik kaydı: anahtar, cihaz kimliği, sıra numarası, bekleyen olaylar, bugünkü çalışma süresi.
/// Ayarlar'da değil ayrı kayıtta: hesapla eşitlenmez ve çıkışta (telefon boşalınca) silinmez.
public struct AnalyticsState: Equatable, Sendable {
    public static let storageKey = "solvato_analytics_v1"

    /// "Kullanım verisi paylaş"
    public var enabled = true
    /// Rastgele cihaz kimliği; ilk olayda oluşur, kapatınca silinir
    public var device: String?
    /// Son verilen sıra numarası (sunucu aynı olayı iki kez saymaz: cihaz + numara)
    public var seq = 0
    /// Gönderilmeyi bekleyen olaylar (en eski önde)
    public var queue: [JSON] = []
    /// Kullanıcı anahtarı gördü (tanıtım ya da Ana sayfa bildirimi): ancak bundan sonra gönderilir
    public var noticed = false
    /// Güncellemeyle gelen kullanıcı: Ana sayfada bir kez bildirim gösterilecek
    public var needsNotice = false
    /// Çalışma süresi: gün, o günün toplamı (sn), son sayıldığı an (sn)
    public var studyDay = ""
    public var studySeconds = 0
    public var studyAt = 0

    public init() {}

    /// İlk kez açılış (kayıt yok): tanıtımı daha önce bitirmiş kullanıcı güncellemeyle geldi, bildirim görecek
    public static func initial(onboarded: Bool) -> AnalyticsState {
        var s = AnalyticsState()
        s.needsNotice = onboarded
        return s
    }

    /// Dakikaya yuvarlanmış zaman (sn)
    public static func minute(_ d: Date) -> Int { Int(d.timeIntervalSince1970 / 60) * 60 }

    /// Olay sıraya girer (kapalıysa hiçbir şey olmaz). Çalışma süresi gün gün toplanır; gün değişince önceki günün
    /// toplamı tek `study_time` olayı olur. Kimlik yoksa `newId` ile oluşur.
    public mutating func record(
        _ e: AnalyticsEvent, at date: Date, day: String, context: AnalyticsContext, newId: () -> String = { UUID().uuidString }
    ) {
        guard enabled else { return }
        if device == nil { device = newId() }
        rollStudy(day: day, context: context)
        if case let .studyTime(s) = e {
            guard s > 0 else { return }
            studyDay = day
            studySeconds += s
            studyAt = Self.minute(date)
            return
        }
        append(e, time: Self.minute(date), context: context)
    }

    /// Gün değiştiyse önceki günün çalışma süresi sıraya girer (zamanı o gün son sayılan an)
    public mutating func rollStudy(day: String, context: AnalyticsContext) {
        guard enabled, !studyDay.isEmpty, studyDay != day else { return }
        if studySeconds > 0 { append(.studyTime(seconds: studySeconds), time: studyAt, context: context) }
        studyDay = ""
        studySeconds = 0
        studyAt = 0
    }

    private mutating func append(_ e: AnalyticsEvent, time: Int, context: AnalyticsContext) {
        guard let device else { return }
        seq += 1
        queue.append(Self.eventJSON(e, device: device, seq: seq, time: time, context: context))
        if queue.count > AnalyticsConfig.queueLimit { queue.removeFirst(queue.count - AnalyticsConfig.queueLimit) }
    }

    /// Bir olayın gönderilen hâli: kimlik, numara, ad, zaman, sürüm, platform, cihaz türü, alanlar
    public static func eventJSON(_ e: AnalyticsEvent, device: String, seq: Int, time: Int, context: AnalyticsContext) -> JSON {
        .object(
            OrderedMap([
                ("device", .string(device)), ("seq", .number(Double(seq))), ("name", .string(e.name)), ("time", .number(Double(time))),
                ("version", .string(context.version)), ("platform", .string("ios")), ("form", .string(context.form.rawValue)),
                ("props", .object(e.props)),
            ]))
    }

    /// Gönderilecek parti (en çok 200 olay); kapalıyken, kullanıcı henüz görmeden ya da sıra boşken nil
    public var batch: [JSON]? {
        guard enabled, noticed, !queue.isEmpty else { return nil }
        return Array(queue.prefix(AnalyticsConfig.batchLimit))
    }

    /// İstek gövdesi
    public static func body(_ events: [JSON]) -> JSON { .object(OrderedMap([("events", .array(events))])) }

    /// Sunucu aldı: bu numaraya kadar olanlar sıradan çıkar (gönderilirken yeni gelenler kalır)
    public mutating func acknowledge(through last: Int, device d: String) {
        guard d == device else { return }
        queue.removeAll { ($0["seq"]?.int ?? 0) <= last }
    }

    /// Kullanıcı gördü (tanıtım bitti ya da Ana sayfa bildirimi gösterildi). Güncellemeyle gelen kullanıcıda bildirim
    /// gösterilmeden tanıtımın atlanması yetmez (yalnız "Başlayalım"la biten tanıtım Ayarların kartını göstermiştir).
    public mutating func onboardingFinished(_ end: OnboardingEnd) {
        if needsNotice && end != .done { return }
        noticed = true
        needsNotice = false
    }

    public mutating func noticeShown() {
        noticed = true
        needsNotice = false
    }

    /// Anahtar açıldı ya da kapandı. Kapanınca bekleyen olaylar, kimlik ve süre silinir; kullanıcı daha önce gönderime
    /// izin vermişse son olay (`analytics_off`) döner, yalnız o gönderilir. Açılınca yeni kimlik ilk olayda oluşur.
    public mutating func setEnabled(_ on: Bool, at date: Date, context: AnalyticsContext) -> [JSON]? {
        guard on != enabled else { return nil }
        if on {
            enabled = true
            device = nil
            return nil
        }
        var last: [JSON]?
        if noticed, let device {
            last = [Self.eventJSON(.analyticsOff, device: device, seq: seq + 1, time: Self.minute(date), context: context)]
        }
        enabled = false
        device = nil
        queue = []
        studyDay = ""
        studySeconds = 0
        studyAt = 0
        return last
    }

    // MARK: Kayıt
    public var json: JSON {
        var o = OrderedMap<JSON>()
        o["enabled"] = .bool(enabled)
        if let device { o["device"] = .string(device) }
        o["seq"] = .number(Double(seq))
        o["queue"] = .array(queue)
        o["noticed"] = .bool(noticed)
        o["needsNotice"] = .bool(needsNotice)
        o["studyDay"] = .string(studyDay)
        o["studySeconds"] = .number(Double(studySeconds))
        o["studyAt"] = .number(Double(studyAt))
        return .object(o)
    }

    public init(json j: JSON) {
        enabled = j["enabled"]?.bool ?? true
        device = j["device"]?.string
        seq = j["seq"]?.int ?? 0
        queue = j["queue"]?.array ?? []
        noticed = j["noticed"]?.bool ?? false
        needsNotice = j["needsNotice"]?.bool ?? false
        studyDay = j["studyDay"]?.string ?? ""
        studySeconds = j["studySeconds"]?.int ?? 0
        studyAt = j["studyAt"]?.int ?? 0
    }
}

/// Analitik metinleri (tanıtım kartı, Ayarlar satırı, Ana sayfa bildirimi)
public enum AnalyticsText {
    public static let cardTitle = "Gizlilik"
    public static let toggle = "Uygulamayı geliştirmemize yardım et"
    public static let toggleSub = "Hangi ekranların kullanıldığını adsız olarak paylaşır. Adın ve ilerlemen kimseyle eşleştirilmez."
    public static let settingsRow = "Kullanım verisi paylaş"
    public static let settingsSub = "Adsız; ayrıntı Gizlilik'te"
    public static let notice = "Yeni: adsız kullanım verisi. Ayarlar'dan kapatabilirsin."
}
