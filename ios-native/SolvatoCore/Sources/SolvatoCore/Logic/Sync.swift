// Cihazlar arası eşitleme: hesaptaki ilerleme belgesi ve birleştirme kuralları (docs/ozellikler/hesap.md "Kurallar").
// Ağdan bağımsız: Solvato/Account/AccountService belgeyi sunucudan alır, `Sync.merge` ile telefondakiyle birleştirir,
// sonucu hem telefona yazar hem sunucuya gönderir. Kurallar burada, örnekleri SyncTests'te.
//
// İstatistikler cihaz payıyla tutulur: belgede her cihazın kendi eklediği istatistik ayrı durur (yalnız o cihaz yazar).
// Hesaptaki toplam = cihaz paylarının birleşimi. Böylece bir tur yalnız onu çözen cihazın payında bir kez sayılır, iki
// cihaz çevrimdışı çalışsa da hiçbir şey kaybolmaz ya da iki kez eklenmez. Telefondaki istatistik = diğer cihazların payı
// (taban) + bu cihazın payı; bu cihazın payı her eşitlemede "telefondaki − taban" ile bulunur.
import Foundation

/// Ayar ya da tema değeri ve son değiştirildiği an (ms). Ayarlarda en son değiştirilen kazanır.
public struct Stamped: Equatable, Sendable {
    public var value: JSON
    public var at: Int
    public init(_ value: JSON, at: Int) {
        self.value = value
        self.at = at
    }
}

/// Hesaptaki ilerleme belgesi (sunucuda tek JSON olarak saklanır; `GET/PUT /sync`)
public struct SyncDocument: Equatable, Sendable {
    /// İlerlemeyi sıfırla her seferinde bir artırır; daha eski dönemin payları geçersiz
    public var epoch = 0
    /// Cihaz kimliği → o cihazın eklediği istatistik
    public var devices = OrderedMap<AppStats>()
    /// Eşitlenen ayar alanı → değer
    public var settings = OrderedMap<Stamped>()
    public var theme: Stamped?
    /// Günün meydan okuması: gün → ilk oynanan
    public var daily = OrderedMap<DailyRecord>()

    public init() {}
}

/// Telefondaki eşitleme kaydı (`solvato_sync_v1`; hesap yoksa yok)
public struct SyncState: Equatable, Sendable {
    public static let storageKey = "solvato_sync_v1"
    /// Bu kurulumun kimliği (giriş yapınca yeni; çıkışta silinir)
    public var deviceId: String
    /// Bilinen sıfırlama dönemi
    public var epoch = 0
    /// Diğer cihazların payı (son eşitlemede telefona eklenen)
    public var baseline = Sync.emptyStats
    /// Ayar alanlarının son değiştirildiği an (ms)
    public var settingsAt = OrderedMap<Int>()
    /// Değişikliği fark etmek için ayarların son bilinen hali
    public var settingsSnapshot = OrderedMap<JSON>()
    public var themeAt = 0
    /// Son başarılı eşitleme (ms); 0 = hiç
    public var lastSyncAt = 0
    /// Gönderilmemiş değişiklik var
    public var pending = true

    public init(deviceId: String) { self.deviceId = deviceId }
}

/// Telefondaki eşitlenen veriler
public struct SyncLocal: Equatable, Sendable {
    public var stats: AppStats
    public var settings: Settings
    public var theme: ThemeMode
    public var daily: [String: DailyRecord]
    public init(stats: AppStats, settings: Settings, theme: ThemeMode, daily: [String: DailyRecord]) {
        self.stats = stats
        self.settings = settings
        self.theme = theme
        self.daily = daily
    }
}

public enum Sync {
    /// Eşitlenen ayar alanları. Eşitlenmeyenler (cihaza özgü): hatırlatma ve saati, tanıtım ve ipuçlarının görülmesi,
    /// "Serini koru" teklifi, İlerleme'deki başlangıç listesi.
    public static let settingsKeys = [
        "soundKeys", "notes", "timer", "haptics", "inputMode", "keyLabels", "dailyGoal", "level", "clef", "levelProgress",
        "name", "avatarColor", "joinedAt", "teacherCode", "topics", "showRestTopics", "teacherRole", "solvato_notesBass",
    ]

    /// Boş istatistik (sıfırlanmış kayıtla aynı biçim)
    public static var emptyStats: AppStats {
        var s = AppStats()
        s.history = []
        s.dailyAccuracy = OrderedMap()
        return s
    }

    // MARK: Ayar değişikliklerini damgalama
    /// Ayarların eşitlenen alanları JSON olarak
    public static func settingsFields(_ s: Settings) -> OrderedMap<JSON> {
        guard let data = try? JSONEncoder().encode(s), let o = (try? JSON.parse(data))?.object else { return OrderedMap() }
        return OrderedMap(settingsKeys.compactMap { k in o[k].map { (k, $0) } })
    }

    /// Ayar ya da tema değişti: değişen alanlar şimdiki anla damgalanır, gönderilecek değişiklik işaretlenir
    public static func noteChanges(_ state: inout SyncState, settings: Settings, theme: ThemeMode, now: Int) {
        let fields = settingsFields(settings)
        for (k, v) in fields.entries where state.settingsSnapshot[k].map({ !$0.sameValue(v) }) ?? true {
            state.settingsAt[k] = now
        }
        state.settingsSnapshot = fields
        state.pending = true
    }

    public static func noteThemeChange(_ state: inout SyncState, now: Int) {
        state.themeAt = now
        state.pending = true
    }

    // MARK: Birleştirme
    /// Telefondaki veriyi hesaptaki belgeyle birleştirir. Dönüş: telefona yazılacak veri, yeni eşitleme kaydı ve sunucuya
    /// gönderilecek belge. `remote` nil ise hesap boş (ilk bağlanma). `now` ms.
    public static func merge(local: SyncLocal, state: SyncState, remote: SyncDocument?, now: Int)
        -> (local: SyncLocal, state: SyncState, upload: SyncDocument)
    {
        var doc = remote ?? SyncDocument()
        var st = state
        var stats = local.stats

        // Başka cihazda ilerleme sıfırlandı: bu telefondaki istatistik de sıfırlanır
        if doc.epoch > st.epoch {
            stats = emptyStats
            st.baseline = emptyStats
            st.epoch = doc.epoch
        } else if doc.epoch < st.epoch {
            // Bu telefonda sıfırlandı, sunucu henüz bilmiyor: eski dönemin payları silinir
            doc.epoch = st.epoch
            doc.devices = OrderedMap()
        }

        // İstatistik: bu cihazın payı güncellenir; telefon = diğerleri + bu cihaz
        let own = subtract(stats, st.baseline)
        doc.devices[st.deviceId] = own
        let others = combine(doc.devices.entries.filter { $0.key != st.deviceId }.map(\.value))
        stats = combine([others, own])
        st.baseline = others

        // Ayarlar: alan alan, en son değiştirilen kazanır; ilk açılış tarihinde en eskisi
        var fields = settingsFields(local.settings)
        for k in settingsKeys {
            let mine = fields[k].map { Stamped($0, at: st.settingsAt[k] ?? 0) }
            let theirs = doc.settings[k]
            let win: Stamped?
            if k == "joinedAt" {
                let dates = [mine, theirs].compactMap { $0 }.filter { ($0.value.string ?? "") != "" }
                win = dates.min { ($0.value.string ?? "") < ($1.value.string ?? "") } ?? mine ?? theirs
            } else if let mine, let theirs {
                // Eşitlikte hesaptaki kazanır (giriş yapan cihazın damgasız ayarları hesabı ezmesin)
                win = theirs.at >= mine.at ? theirs : mine
            } else {
                win = mine ?? theirs
            }
            guard let win else { continue }
            fields[k] = win.value
            doc.settings[k] = win
            st.settingsAt[k] = win.at
        }
        let settings = applying(fields, to: local.settings)
        st.settingsSnapshot = settingsFields(settings)

        // Tema
        var theme = local.theme
        if let t = doc.theme, t.at >= st.themeAt, let raw = t.value.string {
            theme = ThemeMode(stored: raw)
            st.themeAt = t.at
        } else {
            doc.theme = Stamped(.string(local.theme.rawValue), at: st.themeAt)
        }

        // Günün meydan okuması: her gün için ilk oynanan (hesapta olan) kalır
        var daily = local.daily
        for day in Set(local.daily.keys).union(doc.daily.keys).sorted() {
            if let r = doc.daily[day] { daily[day] = r } else if let r = local.daily[day] { doc.daily[day] = r }
        }

        st.lastSyncAt = now
        st.pending = false
        return (SyncLocal(stats: stats, settings: settings, theme: theme, daily: daily), st, doc)
    }

    /// Ayarların eşitlenen alanlarını JSON'dan uygular (diğer alanlar olduğu gibi)
    static func applying(_ fields: OrderedMap<JSON>, to s: Settings) -> Settings {
        guard let data = try? JSONEncoder().encode(s), var o = (try? JSON.parse(data))?.object else { return s }
        for (k, v) in fields.entries { o[k] = v }
        return (try? JSONDecoder().decode(Settings.self, from: Data(JSON.object(o).serialized.utf8))) ?? s
    }

    // MARK: İstatistik aritmetiği
    /// Cihaz paylarının birleşimi: sayılar toplanır; seri en son oynanan cihazınki (eşitse en uzunu); yıldızlarda en
    /// iyisi; son turlar tarih sırasıyla (en çok 100); konu doğrulukları son 60 gün. Sözlüklerin anahtar sırası korunur
    /// (önce ilk payınki, sonra yeni anahtarlar; ör. eşit yüzdeli zorlandığın notaların sırası).
    public static func combine(_ parts: [AppStats]) -> AppStats {
        var out = emptyStats
        var history: [RoundRecord] = []
        var stars = OrderedMap<Int>()
        var topics = OrderedMap<OrderedMap<Tally>>()
        var anyTopics = false
        var lastDay: Date?
        for p in parts {
            out.totalPoints += p.totalPoints
            out.totalSessions += p.totalSessions
            out.studySeconds += p.studySeconds
            if let d = p.dailyStudy { out.dailyStudy = add(out.dailyStudy ?? OrderedMap(), d, +) }
            out.dailyLog = add(out.dailyLog, p.dailyLog, +)
            out.dailyQuestions = add(out.dailyQuestions, p.dailyQuestions, +)
            out.noteStats = add(out.noteStats, p.noteStats, addTally)
            for k in CategoryAccuracy.keys { out.categoryAccuracy[k] = addTally(out.categoryAccuracy[k], p.categoryAccuracy[k]) }
            out.dailyAccuracy = add(out.dailyAccuracy ?? OrderedMap(), p.dailyAccuracy ?? OrderedMap(), addTally)
            // Paylar ayrık: bir tur yalnız onu çözen cihazın payında
            history += p.history ?? []
            if let b = p.bestStars { stars = add(stars, b, max) }
            if let t = p.dailyTopics {
                anyTopics = true
                topics = add(topics, t) { add($0, $1, addTally) }
            }
            // Seri: en son oynanan günün serisi
            if let d = playDate(p.lastPlayDate) {
                if lastDay.map({ d > $0 }) ?? true {
                    lastDay = d
                    out.lastPlayDate = p.lastPlayDate
                    out.streak = p.streak
                } else if d == lastDay {
                    out.streak = max(out.streak, p.streak)
                }
            }
        }
        out.history = Array(history.sorted { $0.at > $1.at }.prefix(AppStats.historyMax))
        out.bestStars = stars.isEmpty ? nil : stars
        if anyTopics {
            let keep = Set(topics.keys.sorted().suffix(AppStats.topicDays))
            out.dailyTopics = OrderedMap(topics.entries.filter { keep.contains($0.key) }.map { ($0.key, $0.value) })
        }
        return out
    }

    /// Bu cihazın payı: telefondaki − taban (sayılar; eksiye düşmez). Seri, yıldızlar ve son oynama telefondaki gibi;
    /// son turlardan tabanda olmayanlar.
    public static func subtract(_ a: AppStats, _ base: AppStats) -> AppStats {
        var out = emptyStats
        out.totalPoints = max(0, a.totalPoints - base.totalPoints)
        out.totalSessions = max(0, a.totalSessions - base.totalSessions)
        out.studySeconds = max(0, a.studySeconds - base.studySeconds)
        if let d = a.dailyStudy { out.dailyStudy = minus(d, base.dailyStudy ?? OrderedMap()) { max(0, $0 - $1) } }
        out.dailyLog = minus(a.dailyLog, base.dailyLog) { max(0, $0 - $1) }
        out.dailyQuestions = minus(a.dailyQuestions, base.dailyQuestions) { max(0, $0 - $1) }
        out.noteStats = minus(a.noteStats, base.noteStats, subTally)
        for k in CategoryAccuracy.keys { out.categoryAccuracy[k] = subTally(a.categoryAccuracy[k], base.categoryAccuracy[k]) }
        out.dailyAccuracy = minus(a.dailyAccuracy ?? OrderedMap(), base.dailyAccuracy ?? OrderedMap(), subTally)
        if let t = a.dailyTopics {
            out.dailyTopics = minus(t, base.dailyTopics ?? OrderedMap()) { minus($0, $1, subTally) }
        }
        let baseRounds = Set((base.history ?? []).map(roundKey))
        out.history = (a.history ?? []).filter { !baseRounds.contains(roundKey($0)) }
        out.bestStars = a.bestStars
        out.streak = a.streak
        out.lastPlayDate = a.lastPlayDate
        return out
    }

    /// Bir turun kimliği: bitiş anı (ms), adı ve sonucu. Aynı milisaniyede aynı sonuçla iki tur bitmez.
    static func roundKey(_ r: RoundRecord) -> String { "\(r.at)|\(r.label)|\(r.correct)/\(r.total)|\(r.sec ?? -1)" }

    static func addTally(_ a: Tally, _ b: Tally) -> Tally { Tally(correct: a.correct + b.correct, total: a.total + b.total) }
    static func subTally(_ a: Tally, _ b: Tally) -> Tally {
        Tally(correct: max(0, a.correct - b.correct), total: max(0, a.total - b.total))
    }

    /// İki sözlüğün birleşimi; ortak anahtarda `f`. Sıra: `a`nınki, sonra `b`deki yeni anahtarlar.
    static func add<V>(_ a: OrderedMap<V>, _ b: OrderedMap<V>, _ f: (V, V) -> V) -> OrderedMap<V> {
        var out = a
        for (k, y) in b.entries { out[k] = a[k].map { f($0, y) } ?? y }
        return out
    }

    /// `a`nın anahtarlarında `a − b`; sonucu boş/sıfır olanlar atılır
    static func minus<V: Equatable>(_ a: OrderedMap<V>, _ b: OrderedMap<V>, _ f: (V, V) -> V) -> OrderedMap<V> {
        var out = OrderedMap<V>()
        for (k, v) in a.entries {
            let r = b[k].map { f(v, $0) } ?? v
            if !isZero(r) { out[k] = r }
        }
        return out
    }

    private static func isZero(_ v: some Equatable) -> Bool {
        switch v {
        case let i as Int: i == 0
        case let t as Tally: t == .zero
        case let m as OrderedMap<Tally>: m.isEmpty
        default: false
        }
    }

    /// "Wed Nov 18 2026" (JS toDateString) → gün
    static func playDate(_ s: String) -> Date? {
        guard !s.isEmpty else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "EEE MMM dd yyyy"
        return f.date(from: s)
    }
}

// MARK: - JSON (sunucuya giden belge ve telefondaki kayıt)
extension Stamped {
    var json: JSON { .object(OrderedMap([("v", value), ("t", .number(Double(at)))])) }
    init?(json: JSON?) {
        guard let v = json?["v"], let t = json?["t"]?.int else { return nil }
        self.init(v, at: t)
    }
}

extension DailyRecord {
    var json: JSON {
        .object(
            OrderedMap([
                ("date", .string(date)), ("correct", .number(Double(correct))), ("sec", .number(Double(sec))),
                ("marks", .string(marks)),
            ]))
    }
    init?(json: JSON?) {
        guard let j = json, let d = j["date"]?.string, let c = j["correct"]?.int, let s = j["sec"]?.int else { return nil }
        self.init(date: d, correct: c, sec: s, marks: j["marks"]?.string ?? "")
    }
}

extension SyncDocument {
    /// Biçim sürümü: sunucu belgeyi okumaz, yalnız saklar; uygulama tanımadığı sürümü değiştirmez
    public static let format = 1

    public var json: JSON {
        var o = OrderedMap<JSON>()
        o["format"] = .number(Double(Self.format))
        o["epoch"] = .number(Double(epoch))
        o["devices"] = .object(devices.mapValues(\.json))
        o["settings"] = .object(settings.mapValues(\.json))
        if let theme { o["theme"] = theme.json }
        o["daily"] = .object(daily.mapValues(\.json))
        return .object(o)
    }

    public init(json: JSON) {
        self.init()
        epoch = json["epoch"]?.int ?? 0
        devices = json["devices"]?.object?.mapValues { AppStats(json: $0) } ?? OrderedMap()
        settings = OrderedMap((json["settings"]?.object?.entries ?? []).compactMap { e in Stamped(json: e.value).map { (e.key, $0) } })
        theme = Stamped(json: json["theme"])
        daily = OrderedMap((json["daily"]?.object?.entries ?? []).compactMap { e in DailyRecord(json: e.value).map { (e.key, $0) } })
    }
}

extension SyncState {
    public var json: JSON {
        var o = OrderedMap<JSON>()
        o["deviceId"] = .string(deviceId)
        o["epoch"] = .number(Double(epoch))
        o["baseline"] = baseline.json
        o["settingsAt"] = .object(settingsAt.mapValues { .number(Double($0)) })
        o["settingsSnapshot"] = .object(settingsSnapshot)
        o["themeAt"] = .number(Double(themeAt))
        o["lastSyncAt"] = .number(Double(lastSyncAt))
        o["pending"] = .bool(pending)
        return .object(o)
    }

    public init?(json: JSON) {
        guard let id = json["deviceId"]?.string else { return nil }
        self.init(deviceId: id)
        epoch = json["epoch"]?.int ?? 0
        baseline = json["baseline"].map { AppStats(json: $0) } ?? Sync.emptyStats
        settingsAt = OrderedMap((json["settingsAt"]?.object?.entries ?? []).compactMap { e in e.value.int.map { (e.key, $0) } })
        settingsSnapshot = json["settingsSnapshot"]?.object ?? OrderedMap()
        themeAt = json["themeAt"]?.int ?? 0
        lastSyncAt = json["lastSyncAt"]?.int ?? 0
        pending = json["pending"]?.bool ?? true
    }
}
