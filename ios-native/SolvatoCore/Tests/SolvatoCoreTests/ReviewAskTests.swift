// Puan ver penceresi (puan-ver.md): 5 gün, 3 yıldız, kutlama yok; 120 gün ve yeni sürüm; Android "Puan ver" sonrası hiç;
// `solvato_reviewAsk` kaydı ve tur sonundaki AppModel bağlantısı.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class ReviewAskTests: XCTestCase {
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)

    private func ask(_ s: ReviewAskState?, days: Int = 5, stars: Int = 3, celebrating: Bool = false, version: String = "1.1", today: String = "2027-01-10")
        -> Bool
    {
        ReviewAsk.shouldAsk(s, playedDays: days, stars: stars, celebrating: celebrating, version: version, today: today, clock: clock)
    }

    func testFirstAskRules() async {
        XCTAssertFalse(ask(nil, days: 4), "4 gün → sorulmaz")
        XCTAssertTrue(ask(nil, days: 5), "5. gün 3 yıldız → sorulur")
        XCTAssertFalse(ask(nil, stars: 2), "2 yıldız → sorulmaz")
        XCTAssertFalse(ask(nil, celebrating: true), "kutlama varken → sorulmaz")
    }

    func testRepeatNeedsGapAndNewVersion() async {
        let s = ReviewAskState(day: "2027-01-01", version: "1.1")
        // 2027-01-01 + 119 = 2027-04-30, + 121 = 2027-05-02
        XCTAssertFalse(ask(s, version: "1.2", today: "2027-04-30"), "119. gün → sorulmaz")
        XCTAssertFalse(ask(s, version: "1.1", today: "2027-05-02"), "121. gün aynı sürüm → sorulmaz")
        XCTAssertTrue(ask(s, version: "1.2", today: "2027-05-02"), "121. gün yeni sürüm → sorulur")
        XCTAssertTrue(ask(s, version: "1.2", today: "2027-05-01"), "tam 120. gün → sorulur")
        XCTAssertFalse(ask(ReviewAskState(day: "2027-01-01", version: "1.1", rated: true), version: "2.0", today: "2028-01-01"), "Puan ver sonrası → hiç")
        XCTAssertFalse(ask(ReviewAskState(day: "bozuk", version: "1.1"), version: "1.2"), "bozuk gün → sorulmaz")
    }

    func testPlayedDaysCountsDaysWithRounds() async {
        var st = AppStats()
        for (i, d) in ["2026-12-01", "2026-12-02", "2026-12-05"].enumerated() { st.dailyLog[d] = i + 1 }
        st.dailyLog["2026-12-06"] = 0
        XCTAssertEqual(ReviewAsk.playedDays(st), 3)
    }

    func testStorageRoundTrip() async throws {
        let p = Persistence(store: MemoryStore())
        XCTAssertNil(p.reviewAsk())
        p.save(ReviewAskState(day: "2027-01-01", version: "1.1", rated: true))
        XCTAssertEqual(p.store.read("solvato_reviewAsk"), #"{"day":"2027-01-01","version":"1.1","rated":true}"#)
        XCTAssertEqual(p.reviewAsk(), ReviewAskState(day: "2027-01-01", version: "1.1", rated: true))
        // Cihaza özel: çıkışta silinmez, eşitleme anahtarlarında yok
        p.wipeAll()
        XCTAssertNotNil(p.reviewAsk())
        XCTAssertFalse(Persistence.allKeys.contains(ReviewAskState.storageKey))
    }

    /// Tur sonu: 5. günde 3 yıldızlı tur → istenir; soruştan sonra aynı sürümde bir daha istenmez
    func testAppModelAfterRound() async {
        let p = Persistence(store: MemoryStore())
        var st = AppStats()
        for d in ["2026-11-14", "2026-11-15", "2026-11-16", "2026-11-17"] { st.dailyLog[d] = 1 }
        p.save(st)
        let wed = clock.date(year: 2026, month: 11, day: 18).addingTimeInterval(10 * 3600)
        let c = clock
        let m = AppModel(persistence: p, random: seededRandom(7), clock: { Now(wed, clock: c) })
        XCTAssertFalse(m.reviewAskDue(version: "1.1"), "tur yokken yıldız 0")
        m.startQuiz(.treble)
        m.completeQuiz(m.sessionQuestions.map { SessionResult(question: $0, correct: true, timeMs: 1500) })
        XCTAssertEqual(m.lastStars.stars, 3)
        m.celebrate = nil
        XCTAssertTrue(m.reviewAskDue(version: "1.1"))
        m.markReviewAsked(version: "1.1")
        XCTAssertEqual(p.reviewAsk(), ReviewAskState(day: "2026-11-18", version: "1.1"))
        XCTAssertFalse(m.reviewAskDue(version: "1.1"))
        // Test senaryosu: hiç istenmez
        XCTAssertFalse(TestScenario(environment: [TestScenario.storeKey: "{}"])!.makeModel().reviewAskEnabled)
    }

    func testAndroidTexts() async {
        XCTAssertEqual(ReviewAsk.title, "Solfado'yu beğendin mi?")
        XCTAssertEqual(ReviewAsk.text, "Bir puan vermen başka öğrencilerin de bizi bulmasına yardım eder.")
        XCTAssertEqual([ReviewAsk.rate, ReviewAsk.later], ["Puan ver", "Sonra"])
    }
}
