// Öğren › Akorlar › "Beşliler çemberi" dersinin verisi: 12 dilim (majör ve eş minör), donanımlar ve diziler
// (docs/ozellikler/ogren-ritim-besliler.md). Diziler harf sırasıyla ve yarım ses kalıbıyla hesaplanır, böylece
// adlar doğru yazılır (Fa♯ majörde Mi♯, Sol♭ majörde Do♭). Ekran Solvato/Screens/Lessons/CircleOfFifthsLesson.swift,
// porte çizimi Staves.keyScale.
import Foundation

/// Harfi ve işaretiyle yazılmış nota: harf 0 = Do … 6 = Si; alter −1 bemol, +1 diyez
public struct SpelledNote: Equatable, Hashable, Sendable {
    public let letter: Int
    public let alter: Int
    public let octave: Int

    public init(letter: Int, alter: Int, octave: Int) {
        self.letter = letter
        self.alter = alter
        self.octave = octave
    }

    static let letters = ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"]
    static let naturalSemis = [0, 2, 4, 5, 7, 9, 11]
    static let synthNames = ["Do", "Do#", "Re", "Re#", "Mi", "Fa", "Fa#", "Sol", "Sol#", "La", "La#", "Si"]

    /// "Fa♯", "Si♭", "Do"
    public var name: String { Self.letters[letter] + (alter > 0 ? "♯" : alter < 0 ? "♭" : "") }
    /// Ekran okuyucu: "Fa diyez", "Si bemol"
    public var spoken: String { Self.letters[letter] + (alter > 0 ? " diyez" : alter < 0 ? " bemol" : "") }
    /// MIDI numarası (Do4 = 60)
    public var midi: Int { 12 * (octave + 1) + Self.naturalSemis[letter] + alter }
    /// Sentezleyicinin çaldığı ses (eş sesli diyez adıyla: Si♭ → La#)
    public var pitch: Pitch { Pitch(name: Self.synthNames[midi % 12], octave: midi / 12 - 1) }
    /// Sol anahtarı portesindeki y (Do4 = 90, her basamak 5)
    public var trebleY: Double { 90 - 5 * Double(letter + 7 * (octave - 4)) }
}

/// Bir tonun yazımı: majör ve eş minör, donanım, diziler
public struct KeySpelling: Equatable, Sendable {
    public let major: SpelledNote
    /// + diyez sayısı, − bemol sayısı
    public let signature: Int

    static let majorSteps = [0, 2, 4, 5, 7, 9, 11, 12]
    static let minorSteps = [0, 2, 3, 5, 7, 8, 10, 12]
    /// Diyezlerin ve bemollerin sırası (harf)
    static let sharpOrder = [3, 0, 4, 1, 5, 2, 6]
    static let flatOrder = [6, 2, 5, 1, 4, 0, 3]

    /// Eş minör: majörün altıncı basamağı, aynı oktavda (La m, Mi m…)
    public var minor: SpelledNote {
        let six = Self.scale(from: major, steps: Self.majorSteps)[5]
        return SpelledNote(letter: six.letter, alter: six.alter, octave: 4)
    }

    /// Majör dizi, 8 nota yukarı (tonik 4. oktavda)
    public var majorScale: [SpelledNote] { Self.scale(from: major, steps: Self.majorSteps) }
    /// Doğal minör dizi, 8 nota yukarı
    public var minorScale: [SpelledNote] { Self.scale(from: minor, steps: Self.minorSteps) }

    /// Donanımdaki işaretler sırasıyla (harf)
    public var accidentalLetters: [Int] {
        signature >= 0 ? Array(Self.sharpOrder.prefix(signature)) : Array(Self.flatOrder.prefix(-signature))
    }

    /// Donanımdaki işaretlerin adları: ["Si♭", "Mi♭", "La♭"]
    public var accidentalNames: [String] {
        accidentalLetters.map { SpelledNote(letter: $0, alter: signature > 0 ? 1 : -1, octave: 4).name }
    }

    /// "Sol majör"
    public var majorName: String { "\(major.name) majör" }
    /// "Mi minör"
    public var minorName: String { "\(minor.name) minör" }
    /// Kart başlığı: "Sol majör · Mi minör"
    public var title: String { "\(majorName) · \(minorName)" }

    /// "1 diyez: Fa♯", "3 bemol: Si♭ Mi♭ La♭", "Diyez ya da bemol yok"
    public var signatureText: String {
        if signature == 0 { return "Diyez ya da bemol yok" }
        return "\(abs(signature)) \(signature > 0 ? "diyez" : "bemol"): " + accidentalNames.joined(separator: " ")
    }

    /// Ekran okuyucu: "Sol majör, Mi minör, 1 diyez"
    public var spoken: String {
        let sig = signature == 0 ? "diyez ya da bemol yok" : "\(abs(signature)) \(signature > 0 ? "diyez" : "bemol")"
        return "\(major.spoken) majör, \(minor.spoken) minör, \(sig)"
    }

    static func scale(from tonic: SpelledNote, steps: [Int]) -> [SpelledNote] {
        steps.enumerated().map { k, semis in
            let raw = tonic.letter + k
            let letter = raw % 7
            let octave = tonic.octave + raw / 7
            let natural = SpelledNote(letter: letter, alter: 0, octave: octave).midi
            return SpelledNote(letter: letter, alter: tonic.midi + semis - natural, octave: octave)
        }
    }
}

/// Çemberdeki bir dilim; Fa♯/Sol♭ diliminde iki yazım
public struct FifthsSlot: Equatable, Sendable {
    public let index: Int
    public let keys: [KeySpelling]

    /// Dış halka: "Sol", "Fa♯/Sol♭"
    public var outer: String { keys.map(\.major.name).joined(separator: "/") }
    /// İç halka: "Mi m", "Re♯/Mi♭ m"
    public var inner: String { keys.map(\.minor.name).joined(separator: "/") + " m" }
    /// Dilimin ortasının açısı (derece, saat 12'den saat yönünde)
    public var angle: Double { Double(index) * 30 }

    /// Diyezli taraf mavi, bemollü taraf pembe, Do/La m nötr, Fa♯/Sol♭ ikisinin arası (mor)
    public var color: PaletteColor {
        switch index {
        case 0: .slate400
        case 1...5: .blue500
        case 6: .violet500
        default: .pink500
        }
    }

    /// Dilimin dolgu saydamlığı: işaret sayısıyla koyulaşır
    public var fillOpacity: Double {
        let n = keys.map { abs($0.signature) }.max() ?? 0
        return 0.10 + 0.03 * Double(n)
    }

    /// Ekran okuyucu: "Sol majör, Mi minör, 1 diyez" (iki yazımda "; " ile)
    public var spoken: String { keys.map(\.spoken).joined(separator: "; ") }
}

public enum CircleOfFifths {
    public static let intro = "Saat yönünde her adım bir beşli yukarı; her adımda bir diyez eklenir. Ters yönde bir bemol."
    public static let listenMajor = "Dinle"
    public static let listenMinor = "Minörü dinle"
    /// Dizideki iki nota arası (sn)
    public static let noteGap = 0.45

    private static func key(_ letter: Int, _ alter: Int, _ sig: Int) -> KeySpelling {
        KeySpelling(major: SpelledNote(letter: letter, alter: alter, octave: 4), signature: sig)
    }

    /// Saat 12'deki Do'dan saat yönünde: Do Sol Re La Mi Si Fa♯/Sol♭ Re♭ La♭ Mi♭ Si♭ Fa
    public static let slots: [FifthsSlot] = [
        [key(0, 0, 0)], [key(4, 0, 1)], [key(1, 0, 2)], [key(5, 0, 3)], [key(2, 0, 4)], [key(6, 0, 5)],
        [key(3, 1, 6), key(4, -1, -6)],
        [key(1, -1, -5)], [key(5, -1, -4)], [key(2, -1, -3)], [key(6, -1, -2)], [key(3, 0, -1)],
    ].enumerated().map { FifthsSlot(index: $0.offset, keys: $0.element) }

    /// Ders Do majör seçili açılır
    public static let initialSlot = 0
}
