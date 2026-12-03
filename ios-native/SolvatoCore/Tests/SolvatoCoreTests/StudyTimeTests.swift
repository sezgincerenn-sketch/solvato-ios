// Toplam çalışma süresi (kullanici-testi-revize.md madde 8): hangi ekranlar sayılır, arka planda sayılmaz, eski kayıtta
// son turların süreleriyle başlar, sıfırlamada sıfırlanır, gün gün de kaydedilir; İlerleme'deki "35 dk" / "2 sa 15 dk" biçimi.
import XCTest

@testable import SolvatoCore

@MainActor
final class StudyTimeTests: XCTestCase {
    func testFormat() async {
        XCTAssertEqual(ProgressContent.studyTime(0), "0 dk")
        XCTAssertEqual(ProgressContent.studyTime(59), "0 dk")
        XCTAssertEqual(ProgressContent.studyTime(35 * 60 + 20), "35 dk")
        XCTAssertEqual(ProgressContent.studyTime(59 * 60 + 59), "59 dk")
        XCTAssertEqual(ProgressContent.studyTime(3600), "1 sa")
        XCTAssertEqual(ProgressContent.studyTime(2 * 3600 + 15 * 60), "2 sa 15 dk")
    }

    /// İlerleme'deki dönem kartı: Süre · Tur · Soru ve Konular, Bu hafta / Bu ay / Tümü (Ceren, 3 Aralık)
    func testPeriodTotalsAndTopics() async {
        let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)
        // 18 Kasım 2026 Çarşamba 10:00; hafta 16–22 Kasım
        let now = Now(clock.date(year: 2026, month: 11, day: 18).addingTimeInterval(36000), clock: clock)
        var s = AppStats()
        s.studySeconds = 9000
        s.totalSessions = 11
        s.dailyQuestions = OrderedMap([("2026-10-01", 50), ("2026-11-03", 30), ("2026-11-16", 20), ("2026-11-18", 12)])
        s.dailyLog = OrderedMap([("2026-10-01", 5), ("2026-11-03", 3), ("2026-11-16", 2), ("2026-11-18", 1)])
        s.dailyStudy = OrderedMap([("2026-11-03", 1200), ("2026-11-16", 600), ("2026-11-18", 300)])
        s.dailyTopics = OrderedMap([
            ("2026-11-03", OrderedMap([("treble", Tally(correct: 1, total: 10)), ("rhythm", Tally(correct: 3, total: 4))])),
            ("2026-11-16", OrderedMap([("treble", Tally(correct: 8, total: 10))])),
        ])
        s.categoryAccuracy.treble = Tally(correct: 30, total: 40)
        s.categoryAccuracy.trebleLedger = Tally(correct: 4, total: 5)
        let c = ProgressContent(stats: s, settings: Settings(), now: now)
        XCTAssertEqual(c.totals(.week).map(\.label), ["Süre", "Tur", "Soru"])
        XCTAssertEqual(c.totals(.week).map(\.value), ["15 dk", "3", "32"])
        XCTAssertEqual(c.totals(.month).map(\.value), ["35 dk", "6", "62"])
        XCTAssertEqual(c.totals(.all).map(\.value), ["2 sa 30 dk", "11", "112"])

        func topic(_ p: AccuracyPeriod, _ k: String) -> ProgressContent.Topic { c.topics(p).first { $0.key == k }! }
        XCTAssertEqual(c.topics(.week).map(\.key), c.topics.map(\.key), "sıra hep aynı")
        XCTAssertEqual(topic(.week, "treble").pct, 80)
        XCTAssertNil(topic(.week, "treble").note, "ek çizgi notu yalnız Tümü'de")
        XCTAssertNil(topic(.week, "rhythm").pct)
        XCTAssertEqual(topic(.week, "rhythm").accessibility, "Ritim: henüz çözülmedi. Bu konuda tur başlat")
        XCTAssertEqual(topic(.month, "treble").pct, 45)
        XCTAssertEqual(topic(.month, "rhythm").pct, 75)
        XCTAssertEqual(topic(.all, "treble").pct, 75)
        XCTAssertEqual(topic(.all, "treble").note, "Ek çizgiler %80")
    }

    /// Günlük süre kaydı: saklanır, eski kayıtta yok, cihaz payları toplanır
    func testDailyStudyStorageAndSync() async throws {
        var s = AppStats()
        XCTAssertNil(s.json["dailyStudy"], "boşken yazılmaz")
        s.dailyStudy = OrderedMap([("2026-11-18", 300)])
        XCTAssertEqual(AppStats(json: try JSON.parse(s.json.serialized)).dailyStudy, s.dailyStudy)
        var base = AppStats()
        base.dailyStudy = OrderedMap([("2026-11-18", 100)])
        XCTAssertEqual(Sync.subtract(s, base).dailyStudy, OrderedMap([("2026-11-18", 200)]))
        var other = AppStats()
        other.dailyStudy = OrderedMap([("2026-11-18", 50), ("2026-11-19", 70)])
        XCTAssertEqual(Sync.combine([s, other]).dailyStudy, OrderedMap([("2026-11-18", 350), ("2026-11-19", 70)]))
    }

    func testCountedScreens() async {
        let counted = AppView.allCases.filter(\.countsStudyTime)
        XCTAssertEqual(Set(counted), [.quiz, .chordquiz, .rhythmtap, .duel, .lesson])
    }

    /// Eski kayıtta alan yok: son turların süreleri; yazılınca aynı adla saklanır
    func testSeedAndStorage() async throws {
        let old = AppStats(json: try JSON.parse(#"{"history":[{"label":"A","correct":5,"total":10,"sec":40,"at":1},{"label":"Akorlar","correct":3,"total":5,"at":2},{"label":"B","correct":9,"total":10,"sec":65,"at":3}]}"#))
        XCTAssertEqual(old.studySeconds, 105)
        var s = old
        s.studySeconds = 500
        let back = AppStats(json: try JSON.parse(s.json.serialized))
        XCTAssertEqual(back.studySeconds, 500)
        XCTAssertEqual(AppStats().studySeconds, 0)
    }

    func testClock() async {
        let m = AppModel(persistence: Persistence(store: MemoryStore()), random: seededRandom(7))
        // Ana sayfada sayılmaz
        m.updateStudyClock(active: true, now: 0)
        m.updateStudyClock(active: true, now: 100)
        XCTAssertEqual(m.stats.studySeconds, 0)
        // Derste 90 sn
        m.go(.study)
        m.go(.lesson)
        m.updateStudyClock(active: true, now: 100)
        m.updateStudyClock(active: true, now: 190)
        XCTAssertEqual(m.stats.studySeconds, 90)
        XCTAssertEqual(m.stats.dailyStudy?[m.now.todayKey], 90, "bugünün süresine de yazılır")
        // Arka planda geçen süre sayılmaz
        m.updateStudyClock(active: false, now: 200)
        XCTAssertEqual(m.stats.studySeconds, 100)
        m.updateStudyClock(active: true, now: 5000)
        XCTAssertEqual(m.stats.studySeconds, 100)
        // Dersten çıkınca durur
        m.back()
        m.updateStudyClock(active: true, now: 5030)
        XCTAssertEqual(m.stats.studySeconds, 130)
        m.updateStudyClock(active: true, now: 9000)
        XCTAssertEqual(m.stats.studySeconds, 130)
        // Unutulan ekran: tek parça en çok 30 dk
        m.go(.lesson)
        m.updateStudyClock(active: true, now: 10000)
        m.updateStudyClock(active: true, now: 20000)
        XCTAssertEqual(m.stats.studySeconds, 130 + 1800)
        // Sıfırlama
        m.resetProgress()
        XCTAssertEqual(m.stats.studySeconds, 0)
    }
}
