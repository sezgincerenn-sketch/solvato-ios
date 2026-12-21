// Kullanıcı ayarları. Web karşılığı src/utils/settings.ts: aynı alan adları, aynı varsayılanlar, aynı JSON biçimi
// (depolama anahtarı `pianote_settings_v1`). Kayıtta eksik alan varsa varsayılan kullanılır.
import Foundation

public let allNotes = ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"]

public struct LevelProgress: Codable, Equatable, Sendable {
    public var n: Int
    public var c: Int
    public init(n: Int, c: Int) {
        self.n = n
        self.c = c
    }
}

public enum ClefChoice: String, Codable, Sendable, CaseIterable {
    case treble, bass, both
}

public enum InputMode: String, Codable, Sendable {
    case piano, choice
}

/// Tanıtımdaki öğretmen sorusunun cevabı (web teacherRole: "" | "student" | "self" | "teacher")
public enum TeacherRole: String, Codable, Sendable, CaseIterable {
    /// Sorulmadı ya da tanıtım atlandı
    case unset = ""
    /// Öğretmenim var
    case student
    /// Kendi kendime
    case solo = "self"
    /// Ben öğretmenim
    case teacher
}

public struct Settings: Codable, Equatable, Sendable {
    public static let storageKey = "pianote_settings_v1"

    /// Tüm sesler (tuş, doğru/yanlış, kutlama)
    public var soundKeys = true
    /// Nota sorularında çıkacak notalar (öğretmen önerisi); varsayılan hepsi. Sol anahtarı listesi (anahtar adı
    /// `notes` eskisinden kalma, yeniden adlandırılmaz; ogretmen-kodu-2.md)
    public var notes = allNotes
    /// Fa anahtarı soruları için ayrı liste (`solvato_notesBass`); eski kayıtta yoksa sol listesiyle aynı
    public var notesBass = allNotes
    /// Zaman yarışı: soru başına süre
    public var timer = false
    public var haptics = true
    public var reminder = false
    public var reminderHour = 20
    /// Hatırlatma dakikası (0–59; saat seçici, tanitim.md R9)
    public var reminderMinute = 0
    public var onboarded = false
    public var inputMode = InputMode.piano
    /// Piyano tuşlarında nota adları
    public var keyLabels = false
    /// Günde çözülecek soru
    public var dailyGoal = 10
    /// Soru seviyesi: 1 Başlangıç, 2 Orta, 3 İleri
    public var level = 1
    /// Karışık turlarda hangi anahtar
    public var clef = ClefChoice.both
    /// Mevcut seviyede çözülen ve doğru bilinen soru sayısı (seviye atlamak için)
    public var levelProgress = LevelProgress(n: 0, c: 0)
    public var name = ""
    /// Profil rengi (palet adı)
    public var avatarColor = "violet"
    /// İlk açılış (YYYY-MM-DD)
    public var joinedAt = ""
    /// Ana sayfa tanıtımı gösterildi
    public var coachDone = false
    /// Son uygulanan öğretmen kodu, yoksa ""
    public var teacherCode = ""
    /// Öğretmenin seçtiği konular (TeacherCode.topics); boş = hepsi
    public var topics: [String] = []
    /// Öğretmen kodu varken diğer konular da Ana sayfada açık gelir (Profil › Öğretmen kodu)
    public var showRestTopics = false
    /// Tanıtımdaki öğretmen sorusu; Profil'deki öğretmen kodu kartının başlığını belirler
    public var teacherRole = TeacherRole.unset
    /// Tur sonucundaki "Serini koru" teklifi gösterildi (R8; bir kez)
    public var reminderOffered = false
    /// Tur sonucundaki "Serini ana ekranda gör" widget önerisi gösterildi (widget.md; bir kez). Cihaza özel, eşitlenmez.
    public var widgetOffered = false
    /// Karşılama ekranında Misafir seçildi ya da hesap açıldı (hesap.md Revize 1); bir daha gösterilmez. Eşitlenmez.
    public var welcomeDone = false

    public init() {}

    // Sentezlenen encode(to:) de bu anahtarları kullanır
    private enum CodingKeys: String, CodingKey {
        case soundKeys, notes
        case notesBass = "solvato_notesBass"
        case timer, haptics, reminder, reminderHour, reminderMinute, onboarded, inputMode, keyLabels, dailyGoal
        case level, clef, levelProgress, name, avatarColor, joinedAt, coachDone, teacherCode, topics, showRestTopics, teacherRole
        case reminderOffered
        case widgetOffered
        case welcomeDone
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func get<T: Decodable>(_ k: CodingKeys, _ def: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? def }
        let d = Settings()
        soundKeys = get(.soundKeys, d.soundKeys)
        notes = get(.notes, d.notes)
        notesBass = get(.notesBass, notes)
        timer = get(.timer, d.timer)
        haptics = get(.haptics, d.haptics)
        reminder = get(.reminder, d.reminder)
        reminderHour = get(.reminderHour, d.reminderHour)
        reminderMinute = get(.reminderMinute, d.reminderMinute)
        onboarded = get(.onboarded, d.onboarded)
        inputMode = get(.inputMode, d.inputMode)
        keyLabels = get(.keyLabels, d.keyLabels)
        dailyGoal = get(.dailyGoal, d.dailyGoal)
        level = get(.level, d.level)
        clef = get(.clef, d.clef)
        levelProgress = get(.levelProgress, d.levelProgress)
        name = get(.name, d.name)
        avatarColor = get(.avatarColor, d.avatarColor)
        joinedAt = get(.joinedAt, d.joinedAt)
        coachDone = get(.coachDone, d.coachDone)
        teacherCode = get(.teacherCode, d.teacherCode)
        topics = get(.topics, d.topics)
        showRestTopics = get(.showRestTopics, d.showRestTopics)
        teacherRole = get(.teacherRole, d.teacherRole)
        reminderOffered = get(.reminderOffered, d.reminderOffered)
        widgetOffered = get(.widgetOffered, d.widgetOffered)
        welcomeDone = get(.welcomeDone, d.welcomeDone)
    }

    /// Profil › Öğretmen kodu › "Kodu kaldır": yalnız öğretmenin konu seçimi kalkar; kodun ayarladığı seviye, hedef,
    /// notalar ve anahtar olduğu gibi kalır
    public mutating func removeTeacherCode() {
        teacherCode = ""
        topics = []
        showRestTopics = false
    }

    /// Anahtarın nota listesi: fa anahtarı soruları `notesBass`'tan, diğerleri `notes`'tan
    public func notes(for clef: Clef?) -> [String] { clef == .bass ? notesBass : notes }

    /// Akor turunun seviyesi (Uzman yalnız Çalışma'da)
    public var effectiveChordLevel: Int { min(level, 3) }
}
