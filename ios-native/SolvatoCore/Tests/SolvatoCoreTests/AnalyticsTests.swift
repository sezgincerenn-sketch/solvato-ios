// Kimliksiz kullanım sayımları (analitik.md): olayların alanları listedekilerden ibaret (cihaz numarası, saat, ad, öğretmen
// kodu hiçbir olayda yok), günde bir / haftada bir / bir kez kuralları, güncellemeyle gelen kurulumlar, sıra ve parti
// sınırları, kapatınca silinme, kullanıcı görmeden gönderilmemesi, AppModel'in tetiklediği olaylar.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class AnalyticsTests: XCTestCase {
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)
    private let profile = AnalyticsProfile(xp: 1200, app: "1.1", os: "ios-18.2", theme: .dark, largeText: true, voiceOver: false, turkish: true)

    private func names(_ s: AnalyticsState) -> [String] { s.queue.compactMap { $0["name"]?.string } }
    /// 18 Kasım 2026 Çarşamba + `d` gün
    private func at(_ d: Int, hour: Double = 10) -> Now {
        Now(clock.date(year: 2026, month: 11, day: 18 + d).addingTimeInterval(hour * 3600), clock: clock)
    }
    private func fresh() -> AnalyticsState { .start(saved: nil, onboarded: false, done: []) }

    // MARK: Alanlar
    func testEveryEventHasOnlyListedFields() {
        let all: [AnalyticsEvent] = [
            .activeDay, .activeWeek, .install, .returned(day: 7, cohortWeek: "2026-11-16"), .first(.account), .weekProfile(field: "rank", value: "5"),
            .onboardingStep(.setup), .onboardingEnd(.skipped, level: 2, clef: .bass, goal: 20),
            .roundEnd(kind: .topic, topic: "treble", level: 1, questions: 10, correct: 7, seconds: 31, wrongNotes: ["treble:70"]),
            .roundExit(kind: .chord, topic: "chords", answered: 3), .lessonOpen("notes-treble"), .studyTime(seconds: 60),
            .teacherCode(applied: true), .reminder(on: false), .account(.signin), .analyticsOff,
        ]
        XCTAssertEqual(Set(all.map(\.name)), Set(AnalyticsEvent.schema.keys), "her olayın şeması var")
        for e in all {
            XCTAssertEqual(e.props.keys, AnalyticsEvent.schema[e.name], e.name)
            let j = AnalyticsState.eventJSON(e, day: "2026-11-18")
            XCTAssertEqual(j.object?.keys, ["name", "day", "props"], "kimlik, numara, saat yok")
        }
        let body = AnalyticsState.body([], form: .tablet)
        XCTAssertEqual(body.serialized, #"{"platform":"ios","form":"tablet","counts":[]}"#)
        XCTAssertEqual(AnalyticsConfig.path, "/v1/counts")
    }

    func testProfileCarriesRankNotXP() {
        func f(_ xp: Int) -> [String: String] {
            var p = profile
            p.xp = xp
            return Dictionary(uniqueKeysWithValues: p.fields.map { ($0.field, $0.value) })
        }
        XCTAssertEqual(
            f(1200), ["rank": "5", "nearLast": "false", "app": "1.1", "os": "ios-18.2", "theme": "dark", "largeText": "true", "voiceOver": "false", "lang": "tr"])
        XCTAssertEqual(f(-5)["rank"], "1")
        XCTAssertEqual(f(19_999)["nearLast"], "false")
        XCTAssertEqual(f(20_000)["nearLast"], "true")
        XCTAssertEqual(f(22_000)["nearLast"], "false", "son ünvanda")
        XCTAssertEqual(f(22_000)["rank"], "15")
        XCTAssertEqual(Ranks.all.count, 15, "panel listesi (solvato-admin stats.ts RANKS) de 15")
    }

    func testNoPersonalDataInEvents() async {
        // Adı, öğretmen kodu ve hesabı olan bir öğrencinin bütün olayları: hiçbirinde ad ya da kod geçmez
        let (m, events) = model()
        m.settings.name = "Zeynep Öztürk"
        m.settings.teacherCode = "AB12-CD34"
        m.finishOnboarding(.done)
        m.startQuiz(.treble)
        m.completeQuiz(m.sessionQuestions.map { SessionResult(question: $0, correct: false, timeMs: 1500) })
        m.openLesson("notes-treble")
        m.settings.removeTeacherCode()
        m.track(.account(.created))
        var s = fresh()
        for e in events() { s.record(e, day: "2026-11-18") }
        let text = AnalyticsState.body(s.queue, form: .phone).serialized
        for secret in ["Zeynep", "Öztürk", "AB12", "CD34", "apple", "google", "device", "seq", "time\""] {
            XCTAssertFalse(text.contains(secret), secret)
        }
        XCTAssertEqual(
            events().map(\.name), ["teacher_code", "onboarding_end", "round_end", "lesson_open", "teacher_code", "account"])
    }

    // MARK: Bir kez, günde bir, haftada bir
    func testOpenedCounts() {
        var s = fresh()
        s.opened(at(0), profile: profile)
        XCTAssertEqual(names(s), ["install", "active_day", "active_week"] + Array(repeating: "week_profile", count: 8))
        let first = s.queue.count
        s.opened(at(0, hour: 22), profile: profile)
        XCTAssertEqual(s.queue.count, first, "aynı gün ikinci açılış sayılmaz")

        // Kaydedilip okununca da bir kez
        s = AnalyticsState(json: s.json)
        var after: [Int: [String]] = [:]
        for d in 1...40 {
            let n = s.queue.count
            s.opened(at(d), profile: profile)
            after[d] = Array(names(s).dropFirst(n).filter { $0 != "week_profile" })
        }
        XCTAssertEqual(after[1], ["active_day", "return"])
        XCTAssertEqual(after[2], ["active_day"])
        XCTAssertEqual(after[5], ["active_day", "active_week"], "pazartesi")
        XCTAssertEqual(after[7], ["active_day", "return"])
        XCTAssertEqual(after[30], ["active_day", "return"])
        XCTAssertEqual(names(s).filter { $0 == "return" }.count, 3)
        XCTAssertEqual(names(s).filter { $0 == "install" }.count, 1)
        XCTAssertEqual(names(s).filter { $0 == "active_day" }.count, 41)
        XCTAssertEqual(names(s).filter { $0 == "active_week" }.count, 7, "7 pazartesi haftası")
        XCTAssertEqual(names(s).filter { $0 == "week_profile" }.count, 56)
        let r = s.queue.filter { $0["name"]?.string == "return" }
        XCTAssertEqual(r.compactMap { $0["props"]?["day"]?.int }, [1, 7, 30])
        XCTAssertTrue(r.allSatisfy { $0["props"]?["cohortWeek"]?.string == "2026-11-16" })
        XCTAssertEqual(r.last?["day"]?.string, "2026-12-18")
    }

    func testReturnOnlyOnExactDay() {
        var s = fresh()
        s.opened(at(0), profile: profile)
        s.opened(at(3), profile: profile)
        s.opened(at(8), profile: profile)
        XCTAssertFalse(names(s).contains("return"))
    }

    func testFirstsOncePerKind() {
        var s = fresh()
        let round = AnalyticsEvent.roundEnd(kind: .topic, topic: "treble", level: 1, questions: 10, correct: 7, seconds: 31, wrongNotes: [])
        for e in [
            .roundExit(kind: .topic, topic: "bass", answered: 2), round, round, .account(.signout), .account(.signin), .account(.created),
            .teacherCode(applied: false), .teacherCode(applied: true), .teacherCode(applied: true), .reminder(on: false), .reminder(on: true),
        ] as [AnalyticsEvent] { s.record(e, day: "2026-11-18") }
        XCTAssertEqual(
            s.queue.filter { $0["name"]?.string == "first" }.compactMap { $0["props"]?["what"]?.string },
            ["round_started", "round_finished", "account", "teacher_code", "reminder"])
    }

    /// Eski sürümden güncellenen kurulum: cihaz numarası ve bekleyen eski olaylar atılır; kurulum, geri gelme ve daha önce
    /// yapılmış ilkler sayılmaz
    func testUpgrade() async throws {
        let store = MemoryStore()
        let p = Persistence(store: store)
        store.write(
            AnalyticsState.storageKey,
            #"{"enabled":true,"device":"cihaz-1","seq":9,"queue":[{"device":"cihaz-1","seq":9,"name":"open"}],"noticed":true,"needsNotice":false}"#)
        let now = at(0), m = AppModel(persistence: p, random: seededRandom(3), clock: { now })
        m.stats.totalSessions = 4
        m.settings.reminder = true
        var s = m.startAnalytics()
        XCTAssertTrue(s.noticed)
        XCTAssertTrue(s.queue.isEmpty)
        XCTAssertFalse(s.json.serialized.contains("cihaz-1"), "numara silinir")
        for d in [0, 1, 7, 30] { s.opened(at(d), profile: profile) }
        s.record(.roundExit(kind: .topic, topic: "bass", answered: 2), day: "2026-12-18")
        s.record(.reminder(on: true), day: "2026-12-18")
        s.record(.teacherCode(applied: true), day: "2026-12-18")
        XCTAssertFalse(names(s).contains("install"))
        XCTAssertFalse(names(s).contains("return"))
        XCTAssertEqual(s.queue.filter { $0["name"]?.string == "first" }.compactMap { $0["props"]?["what"]?.string }, ["teacher_code"])
        p.save(s)
        XCTAssertEqual(m.startAnalytics(), s)
    }

    func testDisabledKeepsRemembering() {
        // Kapalıyken ilk kez yapılan şey, açıldıktan sonra "ilk" sayılmaz
        var s = fresh()
        _ = s.setEnabled(false, day: "2026-11-18")
        s.record(.reminder(on: true), day: "2026-11-18")
        XCTAssertTrue(s.queue.isEmpty)
        _ = s.setEnabled(true, day: "2026-11-18")
        s.record(.reminder(on: true), day: "2026-11-18")
        XCTAssertEqual(names(s), ["reminder"])
    }

    // MARK: Sıra
    func testQueueLimitsAndBatches() {
        var s = AnalyticsState()
        s.noticed = true
        func lesson(_ i: Int) -> String? { s.queue[i]["props"]?["lesson"]?.string }
        for i in 1...1005 { s.record(.lessonOpen("l\(i)"), day: "2026-11-18") }
        XCTAssertEqual(s.queue.count, AnalyticsConfig.queueLimit, "dolunca en eskiler atılır")
        XCTAssertEqual(lesson(0), "l6")
        let b = s.batch!
        XCTAssertEqual(b.events.count, 200)
        // Gönderilirken yeni olay geldi (dolu sıradan bir eski düştü): yalnız gönderilenler çıkar
        s.record(.lessonOpen("yeni"), day: "2026-11-18")
        s.acknowledge(b)
        XCTAssertEqual(s.queue.count, 801)
        XCTAssertEqual(lesson(0), "l206")
        s.acknowledge(b)
        XCTAssertEqual(s.queue.count, 801)
        // Gönderilirken kapatılıp açıldı: eski yanıt yeni sırayı silmez
        let old = s.batch!
        _ = s.setEnabled(false, day: "2026-11-18")
        _ = s.setEnabled(true, day: "2026-11-18")
        s.record(.lessonOpen("x"), day: "2026-11-18")
        s.acknowledge(old)
        XCTAssertEqual(s.queue.count, 1)
    }

    func testNothingSentBeforeUserSawToggle() {
        // Yeni kurulum: tanıtım adımları sıraya girer, tanıtım bitene kadar gönderilmez
        var s = fresh()
        XCTAssertFalse(s.needsNotice)
        s.record(.onboardingStep(.intro), day: "2026-11-18")
        XCTAssertNil(s.batch)
        s.onboardingFinished(.skipped)
        XCTAssertNotNil(s.batch)

        // Güncellemeyle gelen kullanıcı: Ana sayfa bildirimi görünene kadar gönderilmez; tanıtımı atlaması yetmez
        var u = AnalyticsState.start(saved: nil, onboarded: true, done: [])
        XCTAssertTrue(u.needsNotice)
        u.record(.lessonOpen("x"), day: "2026-11-18")
        u.onboardingFinished(.skipped)
        XCTAssertNil(u.batch)
        u.noticeShown()
        XCTAssertFalse(u.needsNotice)
        XCTAssertNotNil(u.batch)
    }

    func testTurnOffDeletesQueue() {
        var s = AnalyticsState()
        s.noticed = true
        s.record(.lessonOpen("x"), day: "2026-11-18")
        s.record(.studyTime(seconds: 30), day: "2026-11-18")
        let last = s.setEnabled(false, day: "2026-11-18")
        XCTAssertEqual(last?.map(\.serialized), [#"{"name":"analytics_off","day":"2026-11-18","props":{}}"#], "yalnız son olay")
        XCTAssertTrue(s.queue.isEmpty)
        XCTAssertEqual(s.studySeconds, 0)
        // Kapalıyken hiçbir şey kaydedilmez
        s.record(.lessonOpen("y"), day: "2026-11-18")
        s.opened(at(0), profile: profile)
        XCTAssertTrue(s.queue.isEmpty)
        XCTAssertNil(s.batch)
        XCTAssertNil(s.setEnabled(true, day: "2026-11-18"))
        s.record(.lessonOpen("z"), day: "2026-11-18")
        XCTAssertEqual(s.queue.count, 1)
    }

    func testTurnOffInOnboardingSendsNothing() {
        var s = fresh()
        s.record(.onboardingStep(.intro), day: "2026-11-18")
        XCTAssertNil(s.setEnabled(false, day: "2026-11-18"), "kullanıcı henüz izin vermedi: kapatma olayı da gitmez")
        s.onboardingFinished(.done)
        XCTAssertNil(s.batch)
    }

    func testStudyTimeOncePerDay() {
        var s = AnalyticsState()
        s.record(.studyTime(seconds: 100), day: "2026-11-18")
        s.record(.studyTime(seconds: 50), day: "2026-11-18")
        XCTAssertTrue(s.queue.isEmpty, "gün bitmeden gönderilmez")
        s.opened(at(1), profile: profile)
        XCTAssertEqual(names(s).prefix(2), ["study_time", "active_day"])
        XCTAssertEqual(s.queue[0]["props"]?["seconds"]?.int, 150)
        XCTAssertEqual(s.queue[0]["day"]?.string, "2026-11-18", "o günün tarihiyle")
        let n = s.queue.count
        s.rollStudy(day: "2026-11-20")
        XCTAssertEqual(s.queue.count, n, "çalışılmayan gün için olay yok")
    }

    func testStateRoundTrip() {
        var s = fresh()
        s.opened(at(0), profile: profile)
        s.record(.reminder(on: true), day: "2026-11-18")
        s.record(.studyTime(seconds: 9), day: "2026-11-18")
        XCTAssertEqual(AnalyticsState(json: try! JSON.parse(s.json.serialized)), s)
        // Kayıt çıkışta silinmez
        let p = Persistence(store: MemoryStore())
        p.save(s)
        p.wipeAll()
        XCTAssertEqual(p.loadAnalytics(), s.json)
    }

    // MARK: AppModel
    private func model() -> (AppModel, () -> [AnalyticsEvent]) {
        let wed = clock.date(year: 2026, month: 11, day: 18).addingTimeInterval(10 * 3600)
        let c = clock
        let m = AppModel(persistence: Persistence(store: MemoryStore()), random: seededRandom(7), clock: { Now(wed, clock: c) })
        var out: [AnalyticsEvent] = []
        m.onTrack = { out.append($0) }
        return (m, { out })
    }

    func testRoundEndFields() {
        let (m, events) = model()
        m.finishOnboarding()
        m.startQuiz(.treble)
        let qs = m.sessionQuestions
        m.completeQuiz(qs.enumerated().map { SessionResult(question: $1, correct: $0 >= 3, timeMs: 2000) })
        guard case let .roundEnd(kind, topic, level, q, c, sec, wrong)? = events().last else { return XCTFail() }
        XCTAssertEqual(kind, .topic)
        XCTAssertEqual(topic, "treble")
        XCTAssertEqual(level, 1)
        XCTAssertEqual(q, 10)
        XCTAssertEqual(c, 7)
        XCTAssertEqual(sec, 20)
        var expected: [String] = []
        for q in qs.prefix(3) where q.category == .noteIdentification {
            let k = "treble:\(q.noteY!)"
            if !expected.contains(k) { expected.append(k) }
        }
        XCTAssertFalse(expected.isEmpty)
        XCTAssertEqual(wrong, expected)

        m.go(.chordquiz)
        m.completeSpecial(.chords, answers: (0..<10).map { RoundAnswer(questionId: $0, correct: $0 < 9, timeMs: 1000) })
        XCTAssertEqual(events().last, .roundEnd(kind: .chord, topic: "chords", level: 1, questions: 10, correct: 9, seconds: 10, wrongNotes: []))
    }

    func testDailyGameRoundEnd() {
        let (m, events) = model()
        let d = m.todayGame
        m.startGame(.daily(date: m.now.todayKey, category: d.category, seed: d.seed, number: d.number))
        m.completeQuiz(m.sessionQuestions.map { SessionResult(question: $0, correct: true, timeMs: 1000) })
        guard case let .roundEnd(kind, topic, level, _, _, _, _)? = events().last else { return XCTFail() }
        XCTAssertEqual(kind, .daily)
        XCTAssertEqual(topic, d.category.rawValue)
        XCTAssertEqual(level, 2)
    }

    func testRoundExit() {
        let (m, events) = model()
        m.startQuiz(.bass)
        m.roundHasAnswers = true
        m.roundAnswered = 4
        m.back()
        XCTAssertEqual(events().last, .roundExit(kind: .topic, topic: "bass", answered: 4))
        // Tur bitince geri dönmek çıkış değil
        m.startQuiz(.bass)
        m.completeQuiz([])
        let n = events().count
        m.back()
        XCTAssertEqual(events().count, n)
        // Düello kurulumundan geri dönmek çıkış değil
        m.go(.duel)
        m.back()
        XCTAssertEqual(events().count, n)
    }

    func testOnboardingEndAndSettings() {
        let (m, events) = model()
        m.settings.level = 3
        m.finishOnboarding(.teacher)
        XCTAssertEqual(events().last, .onboardingEnd(.teacher, level: 3, clef: .both, goal: 10))
        XCTAssertEqual(m.nav.current, .teacher)
        m.settings.reminder = true
        XCTAssertEqual(events().last, .reminder(on: true))
        let n = events().count
        m.settings.dailyGoal = 30
        XCTAssertEqual(events().count, n, "başka ayar olay değil")
        // Eşitlemeden ya da çıkıştan gelen değişiklik olay değil
        m.wipeForSignOut()
        XCTAssertEqual(events().count, n)
    }

    func testStudyTimeEvent() {
        let (m, events) = model()
        m.startQuiz(.all)
        m.updateStudyClock(active: true, now: 1000)
        m.updateStudyClock(active: false, now: 1090)
        XCTAssertEqual(events().last, .studyTime(seconds: 90))
    }
}
