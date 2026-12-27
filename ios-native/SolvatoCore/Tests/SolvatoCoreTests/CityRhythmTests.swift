// "Kelimelerle ritim" dersi: yedi şehir tablodaki sırayla, kalıpların süreleri, dinleme ve "Birlikte vur" akışı,
// Ritmi Tut kuralıyla puanlama ve dersin cevap (XP, istatistik) üretmemesi.
import XCTest

@testable import SolvatoCore

final class CityRhythmTests: XCTestCase {
    func testPatternsInOrder() {
        let p = CityRhythm.patterns
        XCTAssertEqual(p.map(\.city), ["Van", "Tatvan", "Ankara", "Karaman", "Gelibolu", "Bursa", "Sinop", "Terazi"])
        XCTAssertEqual(p[1].city, "Tatvan")
        XCTAssertEqual(p.map(\.hyphenated), ["Van", "Tat·van", "An·ka·ra", "Ka·ra·man", "Ge·li·bo·lu", "Bur·sa", "Si·nop", "Te·ra·zi"])
        XCTAssertEqual(p[2].durations, [0.5, 0.25, 0.25])
        XCTAssertEqual(p[3].durations, [0.25, 0.25, 0.5])
        XCTAssertEqual(p[5].durations, [0.75, 0.25])
        XCTAssertEqual(p[6].durations, [0.25, 0.75])
        XCTAssertEqual(p[6].starts, [0, 0.25])
        XCTAssertEqual(p[7].durations, [0.25, 0.5, 0.25])
        XCTAssertEqual(p[7].starts, [0, 0.25, 0.75])
        for c in p {
            // Her hece bir nota, toplam bir vuruş
            XCTAssertEqual(c.durations.count, c.syllables.count, c.city)
            XCTAssertEqual(c.durations.reduce(0, +), 1, accuracy: 1e-9, c.city)
            XCTAssertEqual(RhythmTap.onsets(CityRhythm.score(c)).count, c.syllables.count * 4, c.city)
        }
        XCTAssertEqual(CityRhythm.score(p[2]), "ess ess ess ess")
        XCTAssertEqual(CityRhythm.intro, "Her kelime bir vuruşa sığar. Heceleri söyleyerek çal.")
    }

    func testAccessibility() {
        XCTAssertEqual(AccessibilityText.cityRhythm(CityRhythm.patterns[2]), "Ankara, An ka ra, sekizlik ve iki onaltılık")
        XCTAssertEqual(AccessibilityText.cityRhythm(CityRhythm.patterns[0]), "Van, Van, dörtlük")
    }

    func testFigureDrawsWithoutStaff() {
        for c in CityRhythm.patterns {
            let d = NotationLayout.rhythmFigure(c.beat)
            XCTAssertFalse(d.items.isEmpty, c.city)
            // Porte çizgisi yok (yatay uzun çizgiler)
            for item in d.items {
                if case let .line(x1, y1, x2, y2, _, _, _) = item { XCTAssertFalse(y1 == y2 && abs(x2 - x1) > 30, c.city) }
            }
            XCTAssertEqual(d.viewBox.h, 52)
        }
    }

    func testListenFlow() {
        var s = CityRhythmSession()
        let plan = s.start(.listen, index: 2, now: 10)
        XCTAssertEqual(s.selected, 2)
        XCTAssertEqual(s.phase, .countin)
        // Bir ölçü tık + kalıp boyunca tık (60 BPM)
        XCTAssertEqual(plan.clicks.count, 8)
        XCTAssertEqual(plan.clicks[0].at, 10.15, accuracy: 1e-9)
        XCTAssertTrue(plan.clicks[0].accent)
        XCTAssertEqual(plan.clicks[4].at, 14.15, accuracy: 1e-9)
        // Ankara dört kez: 12 nota, ilk vuruşta 0 / 0,5 / 0,75
        XCTAssertEqual(plan.beats.count, 12)
        XCTAssertEqual(plan.beats[0], 14.15, accuracy: 1e-9)
        XCTAssertEqual(plan.beats[1], 14.65, accuracy: 1e-9)
        XCTAssertEqual(plan.beats[2], 14.90, accuracy: 1e-9)
        s.tick(now: 11.2)
        XCTAssertEqual(s.count, 2)
        XCTAssertNil(s.activeNote)
        s.tick(now: 14.2)
        XCTAssertEqual(s.phase, .playing)
        XCTAssertEqual(s.activeNote, 0)
        s.tick(now: 15.7)  // ikinci vuruşun ortası: "ka"
        XCTAssertEqual(s.count, 2)
        XCTAssertEqual(s.activeNote, 1)
        s.tick(now: 15.95)
        XCTAssertEqual(s.activeNote, 2)
        // Dinlerken dokunuş sayılmaz
        s.tap(now: 15.0)
        XCTAssertEqual(s.pulse, 0)
        XCTAssertFalse(s.tick(now: 18.3))
        XCTAssertTrue(s.tick(now: 18.6))
        XCTAssertEqual(s.phase, .idle)
        XCTAssertNil(s.result)
        XCTAssertFalse(s.tapping)
    }

    func testTapTogetherGradesWithRhythmTapRule() {
        var s = CityRhythmSession()
        let plan = s.start(.tap, index: 1, now: 0)
        XCTAssertTrue(plan.beats.isEmpty, "Birlikte vurda kalıp çalınmaz, yalnız tık")
        XCTAssertTrue(s.tapping)
        XCTAssertEqual(s.tapLabel, "Hazır…")
        let m0 = 4.15
        // Tatvan: 8 notanın 6'sı yerinde, ikisi ıska
        let onsets = RhythmTap.onsets(s.score)
        for b in onsets.prefix(6) { s.tap(now: m0 + b + 0.02) }
        s.tick(now: m0 + 0.1)
        XCTAssertEqual(s.tapLabel, "Buraya dokun")
        s.tick(now: m0 + 4.4)
        XCTAssertEqual(s.phase, .result)
        let expected = RhythmTap.grade(s.score, taps: onsets.prefix(6).map { $0 + 0.02 }, bpm: 60, level: 1)
        XCTAssertEqual(s.result, expected)
        XCTAssertEqual(s.summary, "6/8 vuruş yerinde")
        XCTAssertTrue(s.tapping)
        // Tekrar: sonuç silinir, sayma yeniden
        _ = s.start(.tap, now: 20)
        XCTAssertNil(s.result)
        XCTAssertEqual(s.selected, 1)
        // Bitti
        s.stop()
        XCTAssertFalse(s.tapping)
        XCTAssertEqual(s.phase, .idle)
    }

    @MainActor
    func testLessonGivesNoXPOrStats() {
        // Ders ekranı cevap üretmez: oturum modele hiçbir şey yazmaz (XP, yıldız, hedef, istatistik aynı kalır)
        let m = AppModel(persistence: Persistence(store: MemoryStore()), random: seededRandom(7))
        let before = m.stats
        var s = CityRhythmSession()
        _ = s.start(.tap, index: 0, now: 0)
        for i in 0..<4 { s.tap(now: 4.15 + Double(i)) }
        s.tick(now: 9)
        XCTAssertEqual(s.summary, "4/4 vuruş yerinde")
        XCTAssertEqual(m.stats, before)
    }
}
