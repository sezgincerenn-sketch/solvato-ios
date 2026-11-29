// Soru ekranlarında kartın hemen altındaki sabit "mesaj alanı"nın içeriği (kullanici-testi-revize-2.md §2): cevaptan
// önce ipucu (açıksa), doğruda yeşil satır, yanlışta kırmızı kutu ("Senin cevabın · Doğru cevap" ve açıklama), süre
// dolunca "Süre doldu · Doğru cevap". QuizRound ve ChordRound üretir; SwiftUI'de UI/QuizMessageArea çizer.

public enum QuizMessage: Hashable, Sendable {
    /// Alan boş (yüksekliği yine ayrılır)
    case none
    /// İpucu metni (amber)
    case hint(String)
    /// "Doğru! Bu nota Sol"
    case correct(String)
    /// Kırmızı kutu. `yourAnswer` yoksa yalnız "Doğru cevap: …"; `octave` amber satır; `detail` kısa açıklama.
    case wrong(yourAnswer: String?, correctAnswer: String, octave: String?, detail: String)
    /// Süre doldu: "Süre doldu · Doğru cevap: Sol"
    case timeout(correctAnswer: String, detail: String)

    /// Kırmızı kutunun ilk satırının önü: "Senin cevabın: " / "Süre doldu · " (ardından "Doğru cevap: ")
    public static let yourAnswerPrefix = "Senin cevabın: "
    public static let timeoutPrefix = "Süre doldu"
    public static let correctPrefix = "Doğru cevap: "

    /// Kırmızı kutunun ilk satırı düz yazı olarak (test ve VoiceOver)
    public var headline: String? {
        switch self {
        case let .wrong(y, c, _, _): (y.map { "\(Self.yourAnswerPrefix)\($0) · " } ?? "") + Self.correctPrefix + c
        case let .timeout(c, _): "\(Self.timeoutPrefix) · \(Self.correctPrefix)\(c)"
        case let .correct(t): t
        case let .hint(t): t
        case .none: nil
        }
    }

    /// Sonuç mu (ipucu ya da boş değil)
    public var isResult: Bool {
        switch self {
        case .correct, .wrong, .timeout: true
        case .none, .hint: false
        }
    }

    /// Sonuç değişince VoiceOver'ın duyurduğu metin ("Doğru! Bu nota Sol", "Senin cevabın: Fa · Doğru cevap: Sol")
    public var announcement: String? { isResult ? headline : nil }
}

extension QuizRound {
    /// Doğru satırı: nota sorusunda "Doğru! Bu nota Sol", yazımda yalnız "Doğru!" (şıklar harf), diğerlerinde
    /// "Doğru! Hafif/sessiz"
    public var correctLine: String {
        let q = question
        switch q.category {
        case .noteIdentification: return "Doğru! Bu nota \(q.correctAnswer.replacingOccurrences(of: "#", with: "♯"))"
        case .writing: return "Doğru!"
        default: return "Doğru! \(q.correctAnswer)"
        }
    }

    /// Doğru cevabın gösterilen adı: çok oktavlı klavyede oktavıyla ("Sol4")
    public var correctAnswerShown: String {
        if usesPiano, window.octaveMode, let t = target { return t.key.replacingOccurrences(of: "#", with: "♯") }
        return question.correctAnswer
    }

    /// Mesaj alanının içeriği
    public var message: QuizMessage {
        switch answerState {
        case .pending:
            return showHint && hintAvailable ? .hint(hintText) : .none
        case .correct:
            return .correct(correctLine)
        case .wrong:
            if selected == "__timeout__" { return .timeout(correctAnswer: correctAnswerShown, detail: question.explanation) }
            return .wrong(yourAnswer: yourAnswer, correctAnswer: correctAnswerShown, octave: wrongOctaveText, detail: question.explanation)
        }
    }
}

extension ChordRound {
    /// İpucu: akorun formülü (soru beklerken; cevaptan sonra mesaj alanında sonuç)
    public var hintAvailable: Bool { pending }
    public var hintText: String { question.chord.formula }

    /// Seçilen şıkkın akor adı ("Akoru bas" sorusunda yok)
    public var chosenLabel: String? {
        guard let id = choice else { return nil }
        return question.options.first { $0.id == id }?.label
    }

    /// Mesaj alanının içeriği: doğruda "Doğru! Do majör · +10 XP", yanlışta seçilen ve doğru akor, notalar ve formül
    public var message: QuizMessage {
        let c = question.chord
        let detail = "\(notesLine) · \(c.formula)"
        switch state {
        case .pending: return showFormula ? .hint(hintText) : .none
        case .correct: return .correct("Doğru! \(c.label) · +\(Self.pointsPerCorrect) XP")
        case .wrong: return .wrong(yourAnswer: usesPiano ? nil : chosenLabel, correctAnswer: c.label, octave: nil, detail: detail)
        case .timeout: return .timeout(correctAnswer: c.label, detail: detail)
        }
    }
}
