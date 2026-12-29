// Öğren › Ritim › "Kelimelerle ritim" dersinin verisi: yedi şehir ve Terazi (Ceren, 27 Aralık), heceleri ve tek vuruşluk ritim kalıpları
// (docs/ozellikler/ogren-ritim-besliler.md). Kalıplar Notation/RhythmTap dilinde; ders ekranı
// Solvato/Screens/Lessons/CityRhythmLesson.swift, akış App/CityRhythmSession.swift.
import Foundation

public struct CityPattern: Equatable, Sendable {
    public let city: String
    /// Hecelere ayrılmış ad; vuruşa düşen (ilk) hece kalın yazılır
    public let syllables: [String]
    /// Tek vuruşluk ritim (Notation dili): q, ee, ess, sse, ssss, e.s, se., ses
    public let beat: String
    /// Ritmin okunuşu (VoiceOver): "sekizlik ve iki onaltılık"
    public let reading: String

    /// Vurgulu hece: vuruşun başına düşen hece
    public var stressed: Int { 0 }
    /// Notaların süreleri (vuruş): her hece bir nota
    public var durations: [Double] { RhythmTap.parse(beat).map(\.dur) }
    /// Notaların vuruş içindeki başlangıçları (0–1)
    public var starts: [Double] { RhythmTap.parse(beat).map(\.at) }
    /// "Tat·van"
    public var hyphenated: String { syllables.joined(separator: "·") }
}

public enum CityRhythm {
    /// Ders tempo (dörtlük / dakika) ve kalıbın kaç kez çalındığı
    public static let bpm = 60
    public static let repeats = 4

    public static let intro = "Her kelime bir vuruşa sığar. Heceleri söyleyerek çal."

    public static let patterns: [CityPattern] = [
        CityPattern(city: "Van", syllables: ["Van"], beat: "q", reading: "dörtlük"),
        CityPattern(city: "Tatvan", syllables: ["Tat", "van"], beat: "ee", reading: "iki sekizlik"),
        CityPattern(city: "Ankara", syllables: ["An", "ka", "ra"], beat: "ess", reading: "sekizlik ve iki onaltılık"),
        CityPattern(city: "Karaman", syllables: ["Ka", "ra", "man"], beat: "sse", reading: "iki onaltılık ve sekizlik"),
        CityPattern(city: "Gelibolu", syllables: ["Ge", "li", "bo", "lu"], beat: "ssss", reading: "dört onaltılık"),
        CityPattern(city: "Bursa", syllables: ["Bur", "sa"], beat: "e.s", reading: "noktalı sekizlik ve onaltılık"),
        CityPattern(city: "Sinop", syllables: ["Si", "nop"], beat: "se.", reading: "onaltılık ve noktalı sekizlik"),
        // Şehir değil; öğretmenlerin bilinen dizisi (Ankara, Karaman, Gelibolu, Terazi). Senkop: ortadaki hece uzun
        CityPattern(city: "Terazi", syllables: ["Te", "ra", "zi"], beat: "ses", reading: "onaltılık, sekizlik ve onaltılık"),
    ]

    /// Kalıbın dört kez arka arkaya yazımı (bir ölçü): "ess ess ess ess"
    public static func score(_ p: CityPattern) -> String { Array(repeating: p.beat, count: repeats).joined(separator: " ") }
}
