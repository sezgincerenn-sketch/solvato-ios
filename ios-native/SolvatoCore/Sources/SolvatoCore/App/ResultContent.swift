// Tur sonucu ve kutlama penceresinin içeriği. Web karşılıkları src/screens/ResultScreen.tsx, screens/profile/RankCard.tsx
// (kısa hali) ve components/Celebration.tsx. SwiftUI ekranları (Screens/ResultScreen, UI/CelebrationView) bunu çizer.
import Foundation

/// Sayıyı Türkçe yazar (web toLocaleString("tr-TR")): 2,4 · 1.234,5
public func trNumber(_ x: Double, maxFraction: Int = 3) -> String {
    let neg = x < 0
    var v = abs(x)
    let scale = pow(10, Double(maxFraction))
    v = (v * scale).rounded() / scale
    let int = Int(v.rounded(.down))
    var frac = String(format: "%.\(maxFraction)f", v - Double(int)).dropFirst(2)
    while frac.last == "0" { frac.removeLast() }
    var digits = String(int)
    var grouped = ""
    while digits.count > 3 {
        grouped = "." + digits.suffix(3) + grouped
        digits.removeLast(3)
    }
    grouped = digits + grouped
    return (neg ? "-" : "") + grouped + (frac.isEmpty ? "" : "," + frac)
}

/// Tur sonucunda tek seferlik hatırlatma teklifi (R8): hatırlatma kapalıyken seri ilk kez 1 olunca. "Hatırlat" bildirim
/// izni ister ve hatırlatmayı şimdiki saate kurar; izin verilmezse hatırlatma kapalı kalır. Bir kez gösterilir.
public enum ReminderOffer {
    public static let title = "Serini koru"
    public static let text = "Yarın bu saatte hatırlatayım mı?"
    public static let accept = "Hatırlat"
    public static let decline = "Şimdi değil"

    public static func shouldOffer(_ s: Settings, streak: Int) -> Bool { !s.reminder && !s.reminderOffered && streak == 1 }
}

/// Sorunun konusu, ders önerisi için (kullanici-testi-revize-2.md §1)
public enum LessonTopic: String, Sendable, CaseIterable {
    case treble, bass, accidentals, rhythm, terms, writing, ear, chords

    public init(_ q: Question) {
        switch q.category {
        case .noteIdentification: self = q.accidental != nil ? .accidentals : q.clef == .bass ? .bass : .treble
        case .rhythm: self = .rhythm
        case .musicalTerms: self = .terms
        case .writing: self = .writing
        case .ear: self = .ear
        }
    }

    /// Konu → Öğren'deki ders: tek tablo. Nota yazımı (sap yönü, ölçü doldurma) → Nota değerleri; kulak (nota ve
    /// majör/minör akor) → Majör ve minör nasıl kurulur; terimler → ilk terim grubu (Dinamikler). nil: dersi yok.
    public var lessonId: String? {
        switch self {
        case .treble: "notes-treble"
        case .bass: "notes-bass"
        case .accidentals: "accidentals"
        case .rhythm, .writing: "rhythm-values"
        case .terms: Terms.groups.first.map { "terms-\($0.group)" }
        case .ear, .chords: "chords-build"
        }
    }

    /// Turun anahtarından konu (karma turda nil: yanlışlardan bulunur)
    init?(key: String) {
        switch key {
        case "treble": self = .treble
        case "bass": self = .bass
        case "accidentals": self = .accidentals
        case "rhythm": self = .rhythm
        case "terms": self = .terms
        case "writing": self = .writing
        case "ear": self = .ear
        case "chords": self = .chords
        default: return nil
        }
    }
}

/// Tur sonucunda "Öğren'de çalış: <ders>" (kullanici-testi-revize-2.md §1): doğruluk %60'ın altındaysa. Konu turunda o
/// konunun dersi; karma turda en çok yanlış yapılan konunun dersi (eşitse turdaki ilk konu). Ritmi Tut'ta yok.
public enum StudySuggestion {
    public static let threshold = 60

    public static func lesson(key: String, pct: Int, answers: [RoundAnswer], questions: [Question]) -> Lesson? {
        guard pct < threshold, key != "rhythmtap" else { return nil }
        let topic: LessonTopic?
        if let t = LessonTopic(key: key) {
            topic = t
        } else {
            let byId = Dictionary(questions.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
            var counts: [LessonTopic: Int] = [:]
            var order: [LessonTopic] = []
            for a in answers {
                guard let q = byId[a.questionId] else { continue }
                let t = LessonTopic(q)
                if !order.contains(t) { order.append(t) }
                if !a.correct { counts[t, default: 0] += 1 }
            }
            let most = counts.values.max() ?? 0
            topic = most > 0 ? order.first { counts[$0] == most } : nil
        }
        return topic?.lessonId.flatMap(Lessons.byId)
    }

    /// Düğmenin yazısı: "Öğren'de çalış: Fa anahtarı notaları"
    public static func title(_ l: Lesson) -> String { "Öğren'de çalış: \(l.title)" }
}

/// Tur sonucunda tek seferlik widget önerisi (widget.md "Widget önerisi"): öğrenci en az ikinci seri gününde günlük
/// hedefini tamamlamışsa (seri ≥ 2, bugünkü hedef tamam), widget ekli değilse ve aynı anda "Serini koru" teklifi yoksa.
/// iOS widget'ı uygulamanın yerine ekleyemediği için "Nasıl eklenir?" üç adımı gösterir. Bir kez gösterilir.
public enum WidgetOffer {
    public static let title = "Serini ana ekranda gör"
    public static let text = "Telefonunun ana ekranına Solfado'yu ekle; bugünkü hedefini ve serini uygulamayı açmadan görürsün."
    public static let howTo = "Nasıl eklenir?"
    public static let decline = "Şimdi değil"
    public static let sheetTitle = "Ana ekrana widget ekle"
    public static let steps = [
        "Ana ekranda boş bir yere basılı tut.",
        "Sol üstteki \"Düzenle\"ye, sonra \"Widget ekle\"ye dokun.",
        "Listeden \"Solfado\"yu seç, boyutu seç ve \"Widget ekle\"ye dokun.",
    ]
    public static let done = "Tamam"

    public static func shouldOffer(_ s: Settings, streak: Int, solvedToday: Int, widgetInstalled: Bool, reminderOffer: Bool) -> Bool {
        !s.widgetOffered && !widgetInstalled && !reminderOffer && streak >= 2 && solvedToday >= s.dailyGoal
    }
}

public struct ResultContent: Equatable, Sendable {
    public static let categoryLabels: [String: String] = [
        "all": "Karma Pratik", "treble": "Sol Anahtarı Pratiği", "bass": "Fa Anahtarı Pratiği", "rhythm": "Ritim Pratiği",
        "terms": "Müzik Terimleri Pratiği", "accidentals": "Diyez & Bemol Pratiği", "writing": "Nota Yazımı Pratiği",
        "ear": "Kulak Pratiği", "chords": "Akor Pratiği", "rhythmtap": "Ritmi Tut",
    ]

    public var stars: Int
    public var newBest: Bool
    /// "Tur bitti · Harika iş!"
    public var title: String
    public var categoryLabel: String
    /// Solfie'nin balonu: rekor ya da sonraki yıldız ipucu
    public var solfieText: String
    public var correct: Int
    public var total: Int
    public var pct: Int
    public var points: Int
    /// "2,4 sn" ya da Ritmi Tut'ta "38 ms"
    public var timeValue: String
    public var timeLabel: String
    /// Hatalar varsa "Hatalarını tekrar et · 3 soru", yoksa "Yeni tur"
    public var primaryTitle: String
    public var hasWrong: Bool
    // Ünvan kartı
    public var rank: RankInfo
    public var totalXp: Int
    public var rankNote: String
    /// Zayıf turda önerilen ders (%60 altı); yoksa düğme görünmez
    public var studyLesson: Lesson?
    public var studyTitle: String? { studyLesson.map(StudySuggestion.title) }

    /// key: FilterCategory ya da "chords" / "rhythmtap"
    public init(answers: [RoundAnswer], key: String, points: Int, stars: Int, previousBest: Int?, totalXp: Int, questions: [Question]) {
        self.stars = stars
        newBest = previousBest.map { stars > $0 } ?? false
        correct = answers.filter(\.correct).count
        total = answers.count
        pct = total > 0 ? jsRound(Double(correct) / Double(total) * 100) : 0
        let headline = pct >= 90 ? "Harika iş!" : pct >= 70 ? "Çok iyi!" : pct >= 50 ? "Güzel gidiyorsun" : "Tekrarla, oturacak"
        title = "Tur bitti · \(headline)"
        categoryLabel = Self.categoryLabels[key] ?? ""
        solfieText = newBest ? "Bu konuda yeni rekor!" : (Stars.nextHint(stars) ?? "Tam puan: 3 yıldız")
        self.points = points
        let sum = answers.reduce(0) { $0 + $1.timeMs }
        if key == "rhythmtap" {
            timeValue = "\(answers.isEmpty ? 0 : jsRound(Double(sum) / Double(answers.count))) ms"
            timeLabel = "Ort. Sapma"
        } else {
            let avg = answers.isEmpty ? 0 : Double(jsRound(Double(sum) / Double(answers.count) / 100)) / 10
            timeValue = "\(trNumber(avg)) sn"
            timeLabel = "Ort. Süre"
        }
        studyLesson = StudySuggestion.lesson(key: key, pct: pct, answers: answers, questions: questions)
        let ids = Set(questions.map(\.id))
        let wrong = answers.filter { !$0.correct && ids.contains($0.questionId) }.count
        hasWrong = wrong > 0
        primaryTitle = wrong > 0 ? "Hatalarını tekrar et · \(wrong) soru" : "Yeni tur"
        let r = Ranks.from(xp: totalXp)
        rank = r
        self.totalXp = totalXp
        rankNote =
            (points > 0 ? "Bu turda +\(points) XP. " : "")
            + (r.nextLabel.map { "\($0) ünvanına \(r.toNext) XP kaldı." } ?? "En üst ünvandasın.")
    }
}

/// Kutlama penceresinin satırları (web Celebration): sırayla ünvan, seviye, hedef, seri
public struct CelebrationRow: Equatable, Sendable {
    public var icon: IconName
    public var title: String
    public var sub: String
    public var color: ThemeColor
    /// Dolu ikon (hedef ikonu hariç)
    public var filled: Bool { icon != .target }
}

extension Celebration {
    public var rows: [CelebrationRow] {
        var out: [CelebrationRow] = []
        if let r = rankUp {
            out.append(
                CelebrationRow(
                    icon: .star, title: "Yeni ünvan: \(r.label)",
                    sub: r.nextLabel.map { "\(r.rank). ünvan · sırada \($0)" } ?? "En üst ünvana ulaştın", color: .amberText))
        }
        if let u = unlocked {
            out.append(CelebrationRow(icon: .sparkles, title: "Yeni seviye: \(u)", sub: "Turlarda artık yeni sorular da var", color: .violetText))
        }
        if goalDone {
            out.append(CelebrationRow(icon: .target, title: "Günlük hedef tamam", sub: "Bugünkü çalışmanı bitirdin", color: .greenText))
        }
        if let s = streak, s != 0 {
            out.append(
                CelebrationRow(icon: .flame, title: "\(s) günlük seri", sub: s == 1 ? "Yeni bir seri başladı" : "Devam, bozma!", color: .orangeText))
        }
        return out
    }

    /// Pencere kendiliğinden kapanır (sn)
    public static let autoClose = 6.5
}
