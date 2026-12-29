// "Kelimelerle ritim" dersinin akışı: satıra dokununca dinleme (kalıp hemen, tıklarla dört kez; sayma yok, Ceren 27 Aralık);
// "Birlikte vur" ile aynı sayma ve dokunma, sonuçta "8/12 vuruş yerinde" (Ritmi Tut kuralı, RhythmTap.grade).
// Ders ekranıdır: XP, yıldız, günlük hedef ve istatistik vermez (cevap üretmez). Zaman dışarıdan verilir (uygulamada
// ses saati), böylece akış testlenir. Ekran Solvato/Screens/Lessons/CityRhythmLesson.swift.
import Foundation

public struct CityRhythmSession: Sendable {
    public enum Phase: Sendable, Equatable { case idle, countin, playing, result }
    public enum Mode: Sendable, Equatable { case listen, tap }

    public let bpm = CityRhythm.bpm
    /// Seçili satır (dinlenen ya da birlikte vurulan şehir)
    public private(set) var selected = 0
    public private(set) var phase: Phase = .idle
    public private(set) var mode: Mode = .listen
    public private(set) var result: TapResult?
    /// Sayma ve çalarken yanan vuruş (1–4)
    public private(set) var count: Int?
    /// Çalan hece (seçili kalıpta); dairenin aynı dilimi yanar
    public private(set) var activeNote: Int?
    /// Her dokunuşta artar (dokunma alanının yanıp sönmesi)
    public private(set) var pulse = 0
    private var t0 = 0.0
    private var m0 = 0.0
    private var taps: [Double] = []

    public init() {}

    public var beat: Double { 60 / Double(bpm) }
    public var pattern: CityPattern { CityRhythm.patterns[selected] }
    public var score: String { CityRhythm.score(pattern) }
    public var busy: Bool { phase == .countin || phase == .playing }
    /// "Birlikte vur" açık mı (dokunma alanı ya da sonucu görünür)
    public var tapping: Bool { mode == .tap && phase != .idle }

    /// Satıra dokunma (dinle) ya da "Birlikte vur"/"Tekrar". `now` ses saati (sn); ses `now + 0.15`te başlar; önce sayma
    /// yalnız "Birlikte vur"da (dinlerken kalıp hemen çalar; Ceren, 27 Aralık).
    /// Dönen değer: tıkların ve (dinlerken) kalıbın notalarının çalınacağı anlar
    public mutating func start(_ m: Mode, index: Int? = nil, now: Double) -> (clicks: [(at: Double, accent: Bool)], beats: [Double]) {
        if let index, CityRhythm.patterns.indices.contains(index) { selected = index }
        mode = m
        result = nil
        taps = []
        activeNote = nil
        count = nil
        t0 = now + 0.15
        // Dinlerken sayma ölçüsü yok: kalıp dokunur dokunmaz başlar. "Birlikte vur"da bir ölçü sayılır
        m0 = m == .listen ? t0 : t0 + 4 * beat
        phase = m == .listen ? .playing : .countin
        var clicks: [(at: Double, accent: Bool)] = []
        for start in m == .listen ? [m0] : [t0, m0] {
            for i in 0..<4 { clicks.append((at: start + Double(i) * beat, accent: i == 0)) }
        }
        let beats = m == .listen ? RhythmTap.onsets(score).map { m0 + $0 * beat } : []
        return (clicks, beats)
    }

    /// Ekran karesi: `now` duyulan an (ses saati − gecikme). Bitti mi döner
    @discardableResult
    public mutating func tick(now: Double) -> Bool {
        guard busy else { return true }
        let end = m0 + 4 * beat
        if now < m0 {
            count = now < t0 ? nil : min(4, Int(((now - t0) / beat).rounded(.down)) + 1)
            activeNote = nil
        } else if now < end {
            if phase == .countin { phase = .playing }
            let b = (now - m0) / beat
            count = Int(b.rounded(.down)) + 1
            let inBeat = b - b.rounded(.down)
            activeNote = pattern.starts.lastIndex { $0 <= inBeat + 1e-9 }
        } else {
            count = nil
            activeNote = nil
        }
        if now < end + 0.35 { return false }
        if mode == .listen {
            phase = .idle
        } else {
            result = RhythmTap.grade(score, taps: taps, bpm: bpm, level: 1)
            phase = .result
        }
        return true
    }

    /// Dokunuş (`now`: duyulan an); yalnız "Birlikte vur" sayma ve çalma sırasında
    public mutating func tap(now: Double) {
        guard mode == .tap, busy else { return }
        pulse += 1
        let t = now - m0
        if t > -0.3 { taps.append(t) }
    }

    /// Dersten çıkınca ya da "Bitti": çalma durur, dokunma alanı kapanır
    public mutating func stop() {
        phase = .idle
        mode = .listen
        result = nil
        count = nil
        activeNote = nil
    }

    // MARK: Yazılar
    /// Ses kapalıyken düğmelerin üstündeki uyarı (Ritmi Tut'taki gibi)
    public static let soundOff = "Bu ders metronomla çalışır; ses kapalı."
    public static let tapButton = "Birlikte vur"
    public static let again = "Tekrar"
    public static let done = "Bitti"

    public var tapLabel: String {
        switch phase {
        case .countin: "Hazır…"
        case .playing: "Buraya dokun"
        default: ""
        }
    }

    /// "8/12 vuruş yerinde"
    public var summary: String? {
        guard let r = result else { return nil }
        let hits = r.notes.filter { $0.grade != .miss }.count
        return "\(hits)/\(r.notes.count) vuruş yerinde"
    }
}
