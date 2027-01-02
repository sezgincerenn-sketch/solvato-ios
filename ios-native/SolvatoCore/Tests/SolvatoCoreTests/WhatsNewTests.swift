// Yenilikler penceresi (yenilikler.md): yalnız güncelleyene, bir kez; hesap taşıma penceresiyle aynı açılışta değil;
// "Dene" dersi açar; metinler.
import XCTest
@testable import SolvatoCore

@MainActor
final class WhatsNewTests: XCTestCase {
    /// Tanıtımı ve ipuçlarını bitirmiş kullanıcının telefonu
    private func updated(_ account: AccountRecord? = nil) -> Persistence {
        let p = Persistence(store: MemoryStore())
        var s = Settings()
        s.onboarded = true
        s.coachDone = true
        p.save(s)
        p.save(account)
        return p
    }

    private func open(_ p: Persistence) -> AppModel {
        let m = AppModel(persistence: p)
        m.showSplash = false
        return m
    }

    func testUpdatedUserSeesOnce() async {
        let p = updated()
        let m = AppModel(persistence: p)
        XCTAssertFalse(m.whatsNewVisible, "açılış animasyonu sürerken çıkmaz")
        m.showSplash = false
        XCTAssertTrue(m.whatsNewVisible)
        m.go(.profile)
        XCTAssertFalse(m.whatsNewVisible, "yalnız Ana sayfada")
        m.go(.home)
        XCTAssertTrue(open(p).whatsNewVisible, "kapatılmadan uygulama kapanırsa yine çıkar")
        m.closeWhatsNew()
        XCTAssertFalse(m.whatsNewVisible)
        XCTAssertEqual(m.nav.current, .home)
        XCTAssertFalse(open(p).whatsNewVisible, "bir kez")
    }

    func testNewInstallNeverSees() async {
        let p = Persistence(store: MemoryStore())
        let m = open(p)
        m.finishOnboarding()
        m.settings.coachDone = true
        XCTAssertFalse(m.whatsNewVisible)
        XCTAssertFalse(open(p).whatsNewVisible, "sonraki açılışta da çıkmaz")
    }

    func testWaitsForCoachAndCelebration() async {
        let m = open(updated())
        m.settings.coachDone = false
        XCTAssertFalse(m.whatsNewVisible)
        m.settings.coachDone = true
        XCTAssertTrue(m.whatsNewVisible)
        m.showTutorial()
        XCTAssertFalse(m.whatsNewVisible)
    }

    func testTryOpensLesson() async {
        let p = updated()
        let m = open(p)
        m.tryWhatsNew()
        XCTAssertEqual(m.nav.current, .lesson)
        XCTAssertEqual(Lessons.byId(m.lessonId)?.title, "Kelimelerle ritim")
        m.back()
        XCTAssertEqual(m.nav.current, .study, "geri: Öğren")
        XCTAssertFalse(open(p).whatsNewVisible)
    }

    /// Önce hesap taşıma, yenilikler sonraki açılışta
    func testAccountMoveFirst() async {
        let p = updated(AccountRecord(provider: .google, cloud: false))
        XCTAssertFalse(open(p).whatsNewVisible, "bu açılışta taşıma sorulacak")
        let now = Int(Date().timeIntervalSince1970 * 1000)
        p.save(AccountRecord(provider: .google, cloud: false, moveAskedAt: now))
        XCTAssertTrue(open(p).whatsNewVisible, "Şimdi değil dendi: sonraki açılış")
        XCTAssertTrue(open(updated(AccountRecord(provider: .google))).whatsNewVisible, "taşınmış hesap")
        XCTAssertTrue(open(updated(AccountRecord(provider: .apple, cloud: false))).whatsNewVisible, "Apple'da taşıma sorulmaz")
    }

    func testStorage() async {
        let p = updated()
        p.store.write(WhatsNew.storageKey, "2026-12")
        XCTAssertTrue(open(p).whatsNewVisible, "önceki baskıyı görmüş: yenisi çıkar")
        p.markWhatsNewSeen()
        XCTAssertEqual(p.store.read("solvato_whatsNew"), "2027-01")
        // Çıkışta silinmez
        p.wipeAll()
        XCTAssertEqual(p.whatsNewSeen(), "2027-01")
        // Test senaryosunda yalnız istenirse
        let store = #"{"solvato_settings_v1":"{\"onboarded\":true}"}"#
        XCTAssertFalse(TestScenario(environment: [TestScenario.storeKey: store])!.makeModel().whatsNewPending)
        XCTAssertTrue(TestScenario(environment: [TestScenario.storeKey: store, TestScenario.whatsNewKey: "1"])!.makeModel().whatsNewPending)
    }

    func testTexts() async {
        XCTAssertEqual(WhatsNew.title, "Solfado'da yenilikler")
        XCTAssertEqual(WhatsNew.items.map { "\($0.emoji) \($0.title): \($0.text)" }, [
            "🎵 Kelimelerle ritim: Ritimleri Ankara, Tatvan, Terazi diye heceleyerek öğren.",
            "⭕ Beşliler çemberi: Tonları çember üzerinde gör.",
            "🔗 Bağlantıyla meydan oku: Arkadaşın dokunsun, aynı soruları çözsün.",
        ])
        XCTAssertEqual([WhatsNew.close, WhatsNew.tryIt], ["Kapat", "Dene"])
    }
}
