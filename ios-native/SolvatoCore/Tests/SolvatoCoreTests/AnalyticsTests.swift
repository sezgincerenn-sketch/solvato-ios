// Anonim kullanım analitiği (analitik.md): olayların alanları listedekilerden ibaret (ad, hesap kimliği, öğretmen kodu
// hiçbir olayda yok), sıra ve parti sınırları, kapatınca silinme ve yeni kimlik, kullanıcı görmeden gönderilmemesi,
// çalışma süresinin günde bir kez gönderilmesi, AppModel'in tetiklediği olaylar.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class AnalyticsTests: XCTestCase {
    private let ctx = AnalyticsContext(version: "1.1", form: .phone)
    private let t0 = Date(timeIntervalSince1970: 1_795_000_000)
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)

    private func ids() -> () -> String {
        var n = 0
        return {
            n += 1
            return "cihaz-\(n)"
        }
    }

    private func names(_ s: AnalyticsState) -> [String] { s.queue.compactMap { $0["name"]?.string } }

    // MARK: Alanlar
    func testEveryEventHasOnlyListedFields() {
        let all: [AnalyticsEvent] = [
            .open(ios: "18.2", theme: .dark, largeText: true, voiceOver: false, turkish: true, xp: 1200),
            .onboardingStep(.setup), .onboardingEnd(.skipped, level: 2, clef: .bass, goal: 20),
            .roundEnd(kind: .topic, topic: "treble", level: 1, questions: 10, correct: 7, seconds: 31, wrongNotes: ["treble:70"]),
            .roundExit(kind: .chord, topic: "chords", answered: 3), .lessonOpen("notes-treble"), .studyTime(seconds: 60),
            .teacherCode(applied: true), .reminder(on: false), .account(.signin), .analyticsOff,
        ]
        XCTAssertEqual(Set(all.map(\.name)), Set(AnalyticsEvent.schema.keys), "her olayın şeması var")
        for e in all {
            XCTAssertEqual(e.props.keys, AnalyticsEvent.schema[e.name], e.name)
            let j = AnalyticsState.eventJSON(e, device: "d", seq: 1, time: 60, context: ctx)
            XCTAssertEqual(j.object?.keys, ["device", "seq", "name", "time", "version", "platform", "form", "props"])
            XCTAssertEqual(j["platform"]?.string, "ios")
        }
    }

    func testOpenCarriesRankAndXP() {
        // Açılışta ünvan (1–15, Ranks ile) ve toplam XP gider (panel-unvan.md)
        func props(_ xp: Int) -> JSON? {
            AnalyticsState.eventJSON(
                .open(ios: "18.2", theme: .dark, largeText: false, voiceOver: false, turkish: true, xp: xp), device: "d", seq: 1, time: 60,
                context: ctx)["props"]
        }
        XCTAssertEqual(props(0)?["rank"]?.int, 1)
        XCTAssertEqual(props(0)?["xp"]?.int, 0)
        XCTAssertEqual(props(1200)?["rank"]?.int, 5)
        XCTAssertEqual(props(1200)?["xp"]?.int, 1200)
        XCTAssertEqual(props(21_990)?["rank"]?.int, 14)
        XCTAssertEqual(props(22_000)?["rank"]?.int, 15)
        XCTAssertEqual(props(250_000)?["rank"]?.int, 15)
        XCTAssertEqual(props(-5)?["xp"]?.int, 0, "eksi XP gönderilmez")
        XCTAssertEqual(Ranks.all.count, 15, "panel listesi (solvato-admin stats.ts RANKS) de 15")
    }

    func testNoPersonalDataInEvents() async {
        // Adı, öğretmen kodu ve hesap olan bir öğrencinin bütün olayları: hiçbirinde ad ya da kod geçmez
        let store = MemoryStore()
        let p = Persistence(store: store)
        let wed = clock.date(year: 2026, month: 11, day: 18).addingTimeInterval(10 * 3600)
        let c = clock
        let m = AppModel(persistence: p, random: seededRandom(3), clock: { Now(wed, clock: c) })
        var events: [AnalyticsEvent] = []
        m.onTrack = { events.append($0) }
        m.settings.name = "Zeynep Öztürk"
        m.settings.teacherCode = "AB12-CD34"
        m.finishOnboarding(.done)
        m.startQuiz(.treble)
        m.completeQuiz(m.sessionQuestions.map { SessionResult(question: $0, correct: false, timeMs: 1500) })
        m.openLesson("notes-treble")
        m.settings.removeTeacherCode()
        m.track(.account(.created))
        var s = AnalyticsState()
        for e in events { s.record(e, at: t0, day: "2026-11-18", context: ctx) }
        let text = AnalyticsState.body(s.queue).serialized
        for secret in ["Zeynep", "Öztürk", "AB12", "CD34", "apple", "google"] {
            XCTAssertFalse(text.contains(secret), secret)
        }
        XCTAssertEqual(
            events.map(\.name), ["teacher_code", "onboarding_end", "round_end", "lesson_open", "teacher_code", "account"])
    }

    // MARK: Sıra
    func testQueueLimitsAndBatches() {
        var s = AnalyticsState()
        s.noticed = true
        for i in 0..<1005 { s.record(.lessonOpen("l\(i)"), at: t0, day: "2026-11-18", context: ctx, newId: ids()) }
        XCTAssertEqual(s.queue.count, AnalyticsConfig.queueLimit, "dolunca en eskiler atılır")
        XCTAssertEqual(s.queue.first?["seq"]?.int, 6)
        XCTAssertEqual(s.device, "cihaz-1", "kimlik bir kez oluşur")
        let b = s.batch!
        XCTAssertEqual(b.count, 200)
        // Gönderilirken yeni olay geldi: yalnız gönderilenler çıkar
        s.record(.lessonOpen("yeni"), at: t0, day: "2026-11-18", context: ctx)
        s.acknowledge(through: b.last!["seq"]!.int!, device: "cihaz-1")
        XCTAssertEqual(s.queue.count, 801)
        XCTAssertEqual(s.queue.first?["seq"]?.int, 206)
        // Kimlik değiştiyse (kapatılıp açıldı) eski yanıt sırayı silmez
        s.acknowledge(through: 10_000, device: "eski")
        XCTAssertEqual(s.queue.count, 801)
    }

    func testTimeRoundedToMinute() {
        var s = AnalyticsState()
        s.record(.lessonOpen("x"), at: Date(timeIntervalSince1970: 125), day: "d", context: ctx)
        XCTAssertEqual(s.queue[0]["time"]?.int, 120)
    }

    func testNothingSentBeforeUserSawToggle() {
        // Yeni kurulum: tanıtım adımları sıraya girer, tanıtım bitene kadar gönderilmez
        var s = AnalyticsState.initial(onboarded: false)
        XCTAssertFalse(s.needsNotice)
        s.record(.onboardingStep(.intro), at: t0, day: "d", context: ctx)
        XCTAssertNil(s.batch)
        s.onboardingFinished(.skipped)
        XCTAssertNotNil(s.batch)

        // Güncellemeyle gelen kullanıcı: Ana sayfa bildirimi görünene kadar gönderilmez; tanıtımı atlaması yetmez
        var u = AnalyticsState.initial(onboarded: true)
        XCTAssertTrue(u.needsNotice)
        u.record(.lessonOpen("x"), at: t0, day: "d", context: ctx)
        u.onboardingFinished(.skipped)
        XCTAssertNil(u.batch)
        u.noticeShown()
        XCTAssertFalse(u.needsNotice)
        XCTAssertNotNil(u.batch)
    }

    func testTurnOffDeletesQueueAndIdentity() {
        var s = AnalyticsState()
        s.noticed = true
        s.record(.lessonOpen("x"), at: t0, day: "d", context: ctx, newId: { "eski" })
        s.record(.studyTime(seconds: 30), at: t0, day: "d", context: ctx)
        let last = s.setEnabled(false, at: t0, context: ctx)
        XCTAssertEqual(last?.count, 1, "yalnız son olay")
        XCTAssertEqual(last?[0]["name"]?.string, "analytics_off")
        XCTAssertEqual(last?[0]["device"]?.string, "eski")
        XCTAssertNil(s.device)
        XCTAssertTrue(s.queue.isEmpty)
        XCTAssertEqual(s.studySeconds, 0)
        // Kapalıyken hiçbir şey kaydedilmez
        s.record(.lessonOpen("y"), at: t0, day: "d", context: ctx)
        XCTAssertTrue(s.queue.isEmpty)
        XCTAssertNil(s.batch)
        // Yeniden açılınca yeni kimlik
        XCTAssertNil(s.setEnabled(true, at: t0, context: ctx))
        s.record(.lessonOpen("z"), at: t0, day: "d", context: ctx, newId: { "yeni" })
        XCTAssertEqual(s.queue.first?["device"]?.string, "yeni")
    }

    func testTurnOffInOnboardingSendsNothing() {
        var s = AnalyticsState.initial(onboarded: false)
        s.record(.onboardingStep(.intro), at: t0, day: "d", context: ctx)
        XCTAssertNil(s.setEnabled(false, at: t0, context: ctx), "kullanıcı henüz izin vermedi: kapatma olayı da gitmez")
        s.onboardingFinished(.done)
        XCTAssertNil(s.batch)
    }

    func testStudyTimeOncePerDay() {
        var s = AnalyticsState()
        s.record(.studyTime(seconds: 100), at: t0, day: "2026-11-18", context: ctx)
        s.record(.studyTime(seconds: 50), at: t0.addingTimeInterval(3600), day: "2026-11-18", context: ctx)
        XCTAssertTrue(s.queue.isEmpty, "gün bitmeden gönderilmez")
        s.record(.open(ios: "18", theme: .system, largeText: false, voiceOver: false, turkish: true, xp: 0), at: t0.addingTimeInterval(86400), day: "2026-11-19", context: ctx)
        XCTAssertEqual(names(s), ["study_time", "open"])
        XCTAssertEqual(s.queue[0]["props"]?["seconds"]?.int, 150)
        XCTAssertEqual(s.queue[0]["time"]?.int, AnalyticsState.minute(t0.addingTimeInterval(3600)), "o günün zamanıyla")
        s.rollStudy(day: "2026-11-20", context: ctx)
        XCTAssertEqual(s.queue.count, 2, "çalışılmayan gün için olay yok")
    }

    func testStateRoundTrip() {
        var s = AnalyticsState.initial(onboarded: true)
        s.record(.lessonOpen("x"), at: t0, day: "d", context: ctx)
        s.record(.studyTime(seconds: 9), at: t0, day: "d", context: ctx)
        XCTAssertEqual(AnalyticsState(json: try! JSON.parse(s.json.serialized)), s)
        // Kayıt çıkışta silinmez
        let p = Persistence(store: MemoryStore())
        p.save(s)
        p.wipeAll()
        XCTAssertEqual(p.loadAnalytics(), s)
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
