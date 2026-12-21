// Öğretmen kodu (7 karakter, K7M-2QXA; eski 6 karakterli K7M-2QX de okunur) ve meydan okuma kodu (8 karakter,
// ABCD-EFGH). Sunucu yok: ayarlar ve oyun bilgisi kodun içinde. Web karşılıkları src/utils/teacherCode.ts ve src/utils/games.ts; iki sürüm birbirinin
// kodunu okur. Dışarıdan gelen her kod doğrulanır (uzunluk, harf, kontrol, işaret, alan sınırları).

/// 0/O ve 1/I karışmasın diye 32 harflik alfabe
let codeAlphabet = Array("23456789ABCDEFGHJKLMNPQRSTUVWXYZ")

/// Girişi düzeltir: büyük harf, harf/rakam dışını at, O→0, I→1
func normalizeCode(_ code: String) -> [Character] {
    code.uppercased().filter { ("0"..."9").contains($0) || ("A"..."Z").contains($0) && $0.isASCII }
        .map { $0 == "O" ? "0" : $0 == "I" ? "1" : $0 }
}

/// Kod kutusunda yazılırken (R31): büyük harf, harf/rakam dışı atılır, en çok `length` karakter; `split` karakterden
/// sonra tire kendiliğinden eklenir ("k7m2" → "K7M-2"). Sondaki tire eklenmez, silerken takılmasın.
public func formatCodeInput(_ input: String, length: Int, split: Int) -> String {
    let chars = Array(input.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }.prefix(length))
    guard chars.count > split else { return String(chars) }
    return String(chars[..<split]) + "-" + String(chars[split...])
}

/// Yapıştırılan metinden kod (R30): mesajın tamamı yapıştırılsa da (eski "Kod: K7M-2QX" satırı dahil) kod
/// uzunluğundaki ilk sözcük bulunur; yoksa metnin başı kullanılır
public func codeFromPaste(_ text: String, length: Int, split: Int) -> String {
    codeFromPaste(text, lengths: [length], split: split)
}

/// Birden çok kod uzunluğu (öğretmen kodu 7 ve eski 6): uzunluklardan birine uyan ilk sözcük; en çok en uzunu kadar
public func codeFromPaste(_ text: String, lengths: [Int], split: Int) -> String {
    let words = text.split(whereSeparator: { $0.isWhitespace })
    let hit = words.first { w in
        w.allSatisfy { $0 == "-" || $0.isASCII && ($0.isLetter || $0.isNumber) } && lengths.contains(w.filter { $0 != "-" }.count)
    }
    return formatCodeInput(String(hit ?? Substring(text)), length: lengths.max() ?? 0, split: split)
}

func readCode(_ s: [Character], length: Int) -> Int? {
    guard s.count == length else { return nil }
    var n = 0
    for ch in s {
        guard let v = codeAlphabet.firstIndex(of: ch) else { return nil }
        n = n * 32 + v
    }
    return n
}

func writeCode(_ value: Int, length: Int, split: Int) -> String {
    var n = value
    var out: [Character] = []
    for _ in 0..<length {
        out.insert(codeAlphabet[n % 32], at: 0)
        n /= 32
    }
    return String(out[..<split]) + "-" + String(out[split...])
}

// MARK: - Öğretmen kodu
public struct TeacherSetup: Equatable, Sendable {
    /// Sol anahtarı notaları
    public var notes: [String]
    /// Fa anahtarı notaları (ogretmen-kodu-2.md); 6 haneli eski kodda sol listesiyle aynı
    public var notesBass: [String]
    public var clef: ClefChoice
    public var level: Int
    public var dailyGoal: Int
    public var keyLabels: Bool
    /// Boş = tüm konular
    public var topics: [String]

    /// `notesBass` verilmezse sol anahtarı listesi iki anahtara da geçer
    public init(
        notes: [String], notesBass: [String]? = nil, clef: ClefChoice, level: Int, dailyGoal: Int, keyLabels: Bool,
        topics: [String]
    ) {
        self.notes = notes
        self.notesBass = notesBass ?? notes
        self.clef = clef
        self.level = level
        self.dailyGoal = dailyGoal
        self.keyLabels = keyLabels
        self.topics = topics
    }

    /// Öğretmen ekranında görünen nota listeleri: anahtar seçimine göre sol, fa ya da ikisi
    public var showsTrebleNotes: Bool { clef != .bass }
    public var showsBassNotes: Bool { clef != .treble }
}

/// Öğretmen kodu. Yeni kod 7 karakter (K7M-2QXA), eski 6 karakterli kodlar (K7M-2QX) da okunur; uzunluk hangisi
/// olduğunu söyler.
///
/// 7 karakter = 35 bit, yüksek bitten alçağa:
///   işaret 2 (0b10) · sol notaları 7 · fa notaları 7 · anahtar 2 · seviye 2 · hedef 2 · harf etiketi 1 · konular 7
///   = 30 bitlik gövde, karıştırılır (`scramble30`) · sağlama 5.
/// 6 karakter = 30 bit (eski biçim): işaret 4 (0b1011) · notalar 7 · anahtar 2 · seviye 2 · hedef 2 · harf etiketi 1 ·
///   konular 7 = 25 bitlik gövde, karıştırılır (`scramble`) · sağlama 5. Notalar iki anahtara da yazılır.
/// Nota maskesinde bit i = allNotes[i]; konu maskesinde bit i = topics[i], 0 = tüm konular.
public enum TeacherCode {
    static let mark = 0b1011
    static let mark7 = 0b10
    static let clefs: [ClefChoice] = [.treble, .bass, .both]
    public static let goals = [10, 20, 30, 50]
    public static let minNotes = 3
    /// Yeni kodun uzunluğu; eski kod bir eksik
    public static let length = 7
    public static let legacyLength = 6
    /// Öğretmenin seçebildiği konular, koddaki bit sırasıyla (sıra değişmez!)
    public static let topics: [(key: String, label: String)] = [
        ("treble", "Sol anahtarı"), ("bass", "Fa anahtarı"), ("rhythm", "Ritim"), ("terms", "Müzik terimleri"),
        ("writing", "Nota yazımı"), ("ear", "Kulak"), ("chords", "Akorlar"),
    ]
    public static func allTopics(_ t: [String]) -> Bool { t.isEmpty || t.count >= topics.count }

    // Eski kod: 25 bitlik gövde karıştırılır: tek sayıyla çarpım + xorshift (ikisi de geri alınabilir)
    static let mod = 1 << 25
    static let mul = 30_647_735
    static let mulInv = 4_016_135
    static let add = 0x0ABCDE
    static func scramble(_ v: Int) -> Int {
        let x = (v * mul + add) % mod
        return x ^ (x >> 12)
    }
    static func unscramble(_ y: Int) -> Int {
        let x = y ^ (y >> 12) ^ (y >> 24)
        return (((x - add + mod) % mod) * mulInv) % mod
    }

    // Yeni kod: 30 bitlik gövde, aynı yöntem (çarpım mod 2^30 + xorshift 15)
    static let mod30 = 1 << 30
    static let mul30 = 748_582_069
    static let mulInv30 = 376_560_029
    static let add30 = 0x1A2B3C4
    static func scramble30(_ v: Int) -> Int {
        let x = (v * mul30 + add30) % mod30
        return x ^ (x >> 15)
    }
    static func unscramble30(_ y: Int) -> Int {
        let x = y ^ (y >> 15)
        return (((x - add30 + mod30) % mod30) * mulInv30) % mod30
    }

    static func checksum(_ v: Int) -> Int {
        var s = 13
        var x = v
        while x > 0 {
            s = (s * 29 + x % 32) % 32
            x /= 32
        }
        return s
    }

    static func noteMask(_ notes: [String]) -> Int {
        allNotes.enumerated().reduce(0) { m, e in notes.contains(e.element) ? m | (1 << e.offset) : m }
    }
    static func notes(_ mask: Int) -> [String] {
        allNotes.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element)
    }
    static func topicMask(_ t: [String]) -> Int {
        allTopics(t) ? 0 : topics.enumerated().reduce(0) { m, e in t.contains(e.element.key) ? m | (1 << e.offset) : m }
    }
    static func topicList(_ mask: Int) -> [String] {
        mask == 0 ? [] : topics.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element.key)
    }

    /// Her zaman 7 karakterli yeni kod
    public static func encode(_ t: TeacherSetup) -> String {
        var n = mark7
        n = n * 128 + noteMask(t.notes)
        n = n * 128 + noteMask(t.notesBass)
        n = n * 4 + (clefs.firstIndex(of: t.clef) ?? 0)
        n = n * 4 + (t.level - 1)
        n = n * 4 + (goals.firstIndex(of: t.dailyGoal) ?? 0)
        n = n * 2 + (t.keyLabels ? 1 : 0)
        n = n * 128 + topicMask(t.topics)
        n = scramble30(n)
        n = n * 32 + checksum(n)
        return writeCode(n, length: length, split: 3)
    }

    /// 6 haneli eski biçim (yalnız testler ve eski kodları üretmek için)
    static func encodeLegacy(_ t: TeacherSetup) -> String {
        var n = mark
        n = n * 128 + noteMask(t.notes)
        n = n * 4 + (clefs.firstIndex(of: t.clef) ?? 0)
        n = n * 4 + (t.level - 1)
        n = n * 4 + (goals.firstIndex(of: t.dailyGoal) ?? 0)
        n = n * 2 + (t.keyLabels ? 1 : 0)
        n = n * 128 + topicMask(t.topics)
        n = scramble(n)
        n = n * 32 + checksum(n)
        return writeCode(n, length: legacyLength, split: 3)
    }

    /// 6 ya da 7 karakterli kodu çözer; bozuksa nil
    public static func decode(_ code: String) -> TeacherSetup? {
        let chars = normalizeCode(code)
        let isNew = chars.count == length
        guard var n = readCode(chars, length: isNew ? length : legacyLength) else { return nil }
        let ck = n % 32
        n /= 32
        guard checksum(n) == ck else { return nil }
        n = isNew ? unscramble30(n) : unscramble(n)
        let topicsMask = n % 128
        n /= 128
        let keyLabels = n % 2 == 1
        n /= 2
        let goal = n % 4
        n /= 4
        let level = n % 4 + 1
        n /= 4
        let clef = n % 4
        n /= 4
        let bass: [String]?
        if isNew {
            bass = notes(n % 128)
            n /= 128
        } else {
            bass = nil
        }
        let treble = notes(n % 128)
        let m = n / 128
        guard m == (isNew ? mark7 : mark), level <= 3, clef <= 2, treble.count >= minNotes, (bass?.count ?? minNotes) >= minNotes
        else { return nil }
        return TeacherSetup(
            notes: treble, notesBass: bass, clef: clefs[clef], level: level, dailyGoal: goals[goal], keyLabels: keyLabels,
            topics: topicList(topicsMask))
    }

    static func notesText(_ n: [String]) -> String { n.count >= allNotes.count ? "Tüm notalar" : n.joined(separator: " ") }

    /// Nota satırları: iki anahtar seçili ve listeler farklıysa iki satır, yoksa görünen anahtarın listesi tek satır
    static func noteLines(_ t: TeacherSetup) -> [String] {
        if t.clef == .both && t.notes != t.notesBass {
            return ["Sol anahtarı: " + notesText(t.notes), "Fa anahtarı: " + notesText(t.notesBass)]
        }
        let n = t.clef == .bass ? t.notesBass : t.notes
        return [n.count >= allNotes.count ? "Tüm notalar" : "Notalar: " + n.joined(separator: " ")]
    }

    /// Kodun içeriği okunur satırlar (öğrenciye gösterilir, paylaşım metnine girer)
    public static func describe(_ t: TeacherSetup) -> [String] {
        let clefLabel: [ClefChoice: String] = [.treble: "Sol anahtarı", .bass: "Fa anahtarı", .both: "Sol ve fa anahtarı"]
        return [
            allTopics(t.topics)
                ? "Tüm konular" : "Konular: " + topics.filter { t.topics.contains($0.key) }.map(\.label).joined(separator: ", "),
            clefLabel[t.clef]!,
            "\(QuestionLevel.label(t.level)) seviye",
        ] + noteLines(t) + [
            "Günde \(t.dailyGoal) soru",
            t.keyLabels ? "Tuşlarda nota adları görünür" : "Tuşlarda nota adları gizli",
        ]
    }

    /// Paylaşım mesajı: kod en üstte, tek başına (R30); öğretmen kodu Profil'de (gezinme.md)
    public static func shareText(code: String, _ t: TeacherSetup) -> String {
        ([code, "", "🎹 Solfado · Öğretmen kodu", ""] + describe(t).map { "• \($0)" }
            + ["", "Solfado'da Profil › Öğretmen kodu bölümüne bu kodu yapıştır."]).joined(separator: "\n")
    }
}

// MARK: - Meydan okuma kodu
public struct Challenge: Equatable, Sendable {
    public var category: GameCategory
    public var level: Int
    public var seed: Int
    public var correct: Int
    public var sec: Int
    public init(category: GameCategory, level: Int, seed: Int, correct: Int, sec: Int) {
        self.category = category
        self.level = level
        self.seed = seed
        self.correct = correct
        self.sec = sec
    }
}

public enum ChallengeCode {
    static func checksum(_ v: Int) -> Int {
        var s = 7
        var x = v
        while x > 0 {
            s = (s * 31 + x % 32) % 32
            x /= 32
        }
        return s
    }

    /// 40 bit: kategori 3 · seviye 2 · tohum 16 · doğru 4 · süre(sn) 10 · kontrol 5
    public static func encode(_ c: Challenge) -> String {
        var n = GameCategory.allCases.firstIndex(of: c.category)!
        n = n * 4 + (c.level - 1)
        n = n * 65536 + (c.seed & 0xFFFF)
        n = n * 16 + min(15, c.correct)
        n = n * 1024 + min(1023, c.sec)
        n = n * 32 + checksum(n)
        return writeCode(n, length: 8, split: 4)
    }

    public static func decode(_ code: String) -> Challenge? {
        guard var n = readCode(normalizeCode(code), length: 8) else { return nil }
        let ck = n % 32
        n /= 32
        guard checksum(n) == ck else { return nil }
        let sec = n % 1024
        n /= 1024
        let correct = n % 16
        n /= 16
        let seed = n % 65536
        n /= 65536
        let level = n % 4 + 1
        let ci = n / 4
        guard ci < GameCategory.allCases.count, level <= 3, correct <= Games.length else { return nil }
        return Challenge(category: GameCategory.allCases[ci], level: level, seed: seed, correct: correct, sec: sec)
    }
}
