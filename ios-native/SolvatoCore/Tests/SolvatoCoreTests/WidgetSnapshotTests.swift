// Ana ekran widget'ı (docs/ozellikler/widget.md): halka, seri, akşam ve son uyarı, gece yarısı, hafta şeridi, ilk
// kullanım, VoiceOver metni ve kendiliğinden yenilenme saatleri.
import Foundation
import XCTest

@testable import SolvatoCore

final class WidgetSnapshotTests: XCTestCase {
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)

    /// 18 Kasım 2026 Çarşamba, saat h:m
    private func at(_ h: Int, _ m: Int = 0, day: Int = 18) -> Now {
        Now(clock.date(year: 2026, month: 11, day: day).addingTimeInterval(Double(h * 3600 + m * 60)), clock: clock)
    }

    /// Bugün 12 soru (hedef 20), seri 5 (dün seri günü), Pazartesi 20 soru, Salı 25
    private func stats() -> AppStats {
        var s = AppStats()
        s.streak = 5
        s.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 17))
        s.dailyQuestions = OrderedMap([("2026-11-16", 20), ("2026-11-17", 25), ("2026-11-18", 12), ("2026-10-01", 30)])
        s.totalSessions = 9
        return s
    }

    private func settings(goal: Int = 20, onboarded: Bool = true) -> Settings {
        var s = Settings()
        s.dailyGoal = goal
        s.onboarded = onboarded
        return s
    }

    private func content(_ st: AppStats, _ se: Settings, writtenAt: Now? = nil, now: Now) -> WidgetContent {
        WidgetContent(WidgetSnapshot(stats: st, settings: se, now: writtenAt ?? now), now: now)
    }

    func testSnapshotHasOnlyNumbersAndRoundTrips() {
        let snap = WidgetSnapshot(stats: stats(), settings: settings(), now: at(10))
        XCTAssertEqual(snap.days, ["2026-11-16": 20, "2026-11-17": 25, "2026-11-18": 12], "yalnız son 14 gün")
        XCTAssertEqual(WidgetSnapshot(json: snap.json), snap)
        XCTAssertEqual(snap.json.object?.keys, ["goal", "streak", "lastPlayDate", "days", "started"])
        XCTAssertNil(WidgetSnapshot(json: .object(OrderedMap())))
    }

    func testGalleryTexts() {
        XCTAssertEqual(WidgetContent.title, "Solfado · Bugün")
        XCTAssertEqual(WidgetContent.galleryText, "Günlük hedefin ve serin.")
    }

    func testRingAndStreak() {
        let c = content(stats(), settings(), now: at(10))
        XCTAssertEqual(c.mode, .normal)
        XCTAssertEqual(c.ringText, "12/20")
        XCTAssertEqual(c.ringSub, "soru")
        XCTAssertEqual(c.progress, 0.6, accuracy: 0.0001)
        XCTAssertEqual(c.streakLine, "5 gün")
        XCTAssertEqual(c.pose, .idle)
        XCTAssertEqual(c.accessibilityLabel, "Bugün 12/20 soru. Seri 5 gün.")
    }

    func testGoalDone() {
        var s = stats()
        s.dailyQuestions["2026-11-18"] = 22
        s.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 18))
        s.streak = 6
        let c = content(s, settings(), now: at(22, 30))
        XCTAssertEqual(c.mode, .done, "hedef tamamsa uyarı yok")
        XCTAssertEqual(c.ringText, "22/20")
        XCTAssertEqual(c.progress, 1)
        XCTAssertEqual(c.ringSub, "Hedef tamam")
        XCTAssertEqual(c.streakLine, "6 gün")
        XCTAssertEqual(c.pose, .cheer)
    }

    func testEveningAndLastCall() {
        XCTAssertEqual(content(stats(), settings(), now: at(17, 59)).mode, .normal)
        let e = content(stats(), settings(), now: at(18))
        XCTAssertEqual(e.mode, .evening)
        XCTAssertEqual(e.streakLine, "5 gün · Serin bugün bitmesin")
        XCTAssertEqual(e.pose, .wave)
        XCTAssertEqual(e.accessibilityLabel, "Bugün 12/20 soru. Seri 5 gün. Serin bugün bitmesin.")
        XCTAssertEqual(content(stats(), settings(), now: at(21, 59)).mode, .evening)
        let l = content(stats(), settings(), now: at(22))
        XCTAssertEqual(l.mode, .lastCall(hoursLeft: 2))
        XCTAssertEqual(l.streakLine, "Serini kaybedeceksin · 2 saat kaldı")
        XCTAssertEqual(l.accessibilityLabel, "Bugün 12/20 soru. Seri 5 gün. Serini kaybedeceksin, 2 saat kaldı.")
        XCTAssertEqual(content(stats(), settings(), now: at(22, 59)).streakLine, "Serini kaybedeceksin · 2 saat kaldı")
        XCTAssertEqual(content(stats(), settings(), now: at(23)).streakLine, "Serini kaybedeceksin · 1 saatten az kaldı")
        // Seri 0 iken uyarı yok
        var zero = stats()
        zero.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 10))
        let z = content(zero, settings(), now: at(22))
        XCTAssertEqual(z.mode, .normal)
        XCTAssertEqual(z.streakLine, "Seri yok")
        XCTAssertEqual(z.pose, .idle)
        XCTAssertEqual(z.accessibilityLabel, "Bugün 12/20 soru. Seri yok.")
    }

    /// Uygulama açılmadan gece yarısı geçer: halka 0, seri K-07'ye göre
    func testMidnightWithoutApp() {
        let written = at(23, 30)
        let next = content(stats(), settings(), writtenAt: written, now: at(0, 5, day: 19))
        XCTAssertEqual(next.ringText, "0/20")
        XCTAssertEqual(next.streak, 0, "son seri günü 17'si: 19'unda seri bitti")
        var today = stats()
        today.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 18))
        today.streak = 6
        let kept = content(today, settings(), writtenAt: written, now: at(0, 5, day: 19))
        XCTAssertEqual(kept.streak, 6, "dün seri günüyse seri sürer")
        XCTAssertEqual(kept.streakLine, "6 gün")
    }

    func testWeekStrip() {
        let c = content(stats(), settings(), now: at(10))
        XCTAssertEqual(c.week.map(\.label), ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"])
        XCTAssertEqual(c.week.map(\.fill), [.full, .full, .half, .empty, .empty, .empty, .empty])
        XCTAssertEqual(c.week.map(\.isToday), [false, false, true, false, false, false, false])
        XCTAssertEqual(c.week.map(\.future), [false, false, false, true, true, true, true])
        XCTAssertEqual(c.weekText, "3 gün çalıştın")
        XCTAssertEqual(c.weekAccessibilityLabel, "Bu hafta 3 gün çalıştın.")
        // İlerleme'deki şeritle aynı gün durumları
        let r = WeeklyReport(stats: stats(), settings: settings(), now: at(10))
        XCTAssertEqual(r.days.map(\.goalMet), c.week.map { $0.fill == .full })
        XCTAssertEqual(r.days.map { $0.questions > 0 }, c.week.map { $0.fill != .empty })
    }

    func testFirstUse() {
        let c = content(AppStats(), settings(goal: 10, onboarded: false), now: at(19))
        XCTAssertEqual(c.mode, .firstUse)
        XCTAssertEqual(c.ringText, "0/10")
        XCTAssertEqual(c.streakLine, "İlk turunu çöz")
        XCTAssertEqual(c.pose, .wave)
        XCTAssertTrue(c.week.allSatisfy { $0.fill == .empty })
        XCTAssertEqual(c.weekText, "Henüz çalışmadın")
        XCTAssertEqual(c.accessibilityLabel, "Bugün 0/10 soru. İlk turunu çöz.")
        // Tanıtım bitti ama hiç soru yok: yine ilk kullanım
        XCTAssertEqual(content(AppStats(), settings(), now: at(10)).mode, .firstUse)
    }

    // MARK: Kilit ekranı (kilit-ekrani-widget.md)

    func testLockScreenNormal() {
        let c = content(stats(), settings(), now: at(10))
        XCTAssertEqual(c.lockCount, "12")
        XCTAssertEqual(c.lockGoal, "/20")
        XCTAssertFalse(c.lockDone)
        XCTAssertEqual(c.rectTitle, "5 gün")
        XCTAssertEqual(c.rectDetail, "Bugün 12/20 soru")
        XCTAssertEqual(c.inlineText, "5 gün · 12/20")
        XCTAssertTrue(c.rectShowsFlame && c.inlineShowsFlame && c.flameFilled && c.rectShowsBar)
        XCTAssertFalse(c.flameBold)
        XCTAssertEqual(WidgetContent.tapURL, "solfado://today")
        XCTAssertEqual(AccessibilityText.widgetTapHint, "Bugünün turunu başlatır.")
    }

    func testLockScreenStreakZero() {
        var zero = stats()
        zero.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 10))
        zero.dailyQuestions["2026-11-18"] = 3
        let c = content(zero, settings(), now: at(22))
        XCTAssertEqual(c.rectTitle, "Seri yok")
        XCTAssertEqual(c.rectDetail, "Bugün 3/20 soru")
        XCTAssertEqual(c.inlineText, "Seri yok · 3/20")
        XCTAssertTrue(c.rectShowsFlame, "boş alev")
        XCTAssertFalse(c.flameFilled)
        XCTAssertFalse(c.inlineShowsFlame)
    }

    func testLockScreenGoalDone() {
        var s = stats()
        s.dailyQuestions["2026-11-18"] = 22
        s.lastPlayDate = clock.dateString(clock.date(year: 2026, month: 11, day: 18))
        let c = content(s, settings(), now: at(22, 30))
        XCTAssertTrue(c.lockDone)
        XCTAssertEqual(c.progress, 1)
        XCTAssertEqual(c.rectTitle, "5 gün")
        XCTAssertEqual(c.rectDetail, "Hedef tamam")
        XCTAssertEqual(c.inlineText, "5 gün · Hedef tamam")
        XCTAssertFalse(c.flameBold, "hedef tamamlanınca uyarı kalkar")
    }

    func testLockScreenWarnings() {
        XCTAssertEqual(content(stats(), settings(), now: at(17, 59)).rectDetail, "Bugün 12/20 soru")
        XCTAssertEqual(content(stats(), settings(), now: at(17, 59)).inlineText, "5 gün · 12/20")
        let e = content(stats(), settings(), now: at(18))
        XCTAssertEqual(e.rectDetail, "Serin bugün bitmesin")
        XCTAssertEqual(e.inlineText, "Serin bugün bitmesin")
        XCTAssertTrue(e.flameBold)
        XCTAssertEqual(content(stats(), settings(), now: at(21, 59)).inlineText, "Serin bugün bitmesin")
        let l = content(stats(), settings(), now: at(22))
        XCTAssertEqual(l.rectTitle, "5 gün")
        XCTAssertEqual(l.rectDetail, "2 saat kaldı · Serin bitmesin")
        XCTAssertEqual(l.inlineText, "2 saat kaldı · Serin bitmesin")
        XCTAssertTrue(l.flameBold && l.flameFilled)
        let last = content(stats(), settings(), now: at(23))
        XCTAssertEqual(last.rectDetail, "1 saatten az kaldı · Serin bitmesin")
        XCTAssertEqual(last.inlineText, "1 saatten az kaldı · Serin bitmesin")
    }

    func testLockScreenFirstUse() {
        let c = content(AppStats(), settings(goal: 10, onboarded: false), now: at(19))
        XCTAssertEqual(c.lockCount, "0")
        XCTAssertEqual(c.lockGoal, "/10")
        XCTAssertEqual(c.progress, 0)
        XCTAssertEqual(c.rectTitle, "Solfado")
        XCTAssertEqual(c.rectDetail, "İlk turunu çöz")
        XCTAssertEqual(c.inlineText, "Solfado · İlk turunu çöz")
        XCTAssertFalse(c.rectShowsFlame || c.inlineShowsFlame || c.rectShowsBar)
    }

    func testRefreshDates() {
        let f = DateFormatter()
        f.timeZone = clock.calendar.timeZone
        f.dateFormat = "dd HH:mm"
        func names(_ n: Now) -> [String] { WidgetContent.refreshDates(after: n.date, clock: clock).map { f.string(from: $0) } }
        XCTAssertEqual(names(at(10)), ["18 18:00", "18 22:00", "18 23:00", "19 00:00", "19 18:00", "19 22:00", "19 23:00", "20 00:00"])
        XCTAssertEqual(names(at(22, 30)).first, "18 23:00")
        XCTAssertEqual(names(at(23, 30)).first, "19 00:00")
    }
}
