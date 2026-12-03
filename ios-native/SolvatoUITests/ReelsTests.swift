// Instagram Reels için ekran kaydı senaryoları: uygulamayı koyu temada açıp bir akışı insan hızında oynatır; video
// kaydını simülatör alır (scripts/native-reels.sh, .github/workflows/reels.yml). Olay anları günlüğe
// "REELS|<olay>|<unix zamanı>" diye yazılır; kurgu betiği (scripts/reels-kurgu.py) videoyu bu anlara göre keser.
// Normal ekran görüntüsü koşularında atlanır: yalnız SOLVATO_REELS=1 ile (xcodebuild'e TEST_RUNNER_SOLVATO_REELS=1) koşar.
import XCTest

final class ReelsTests: XCTestCase {
    override func setUpWithError() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["SOLVATO_REELS"] == "1", "Yalnız Reels kaydında koşar")
        continueAfterFailure = true
        executionTimeAllowance = 600
    }

    private func mark(_ event: String) {
        print(String(format: "REELS|%@|%.3f", event, Date().timeIntervalSince1970))
    }

    /// Pratik'teki konu kartından soru turunu açar
    @MainActor
    private func openQuiz(_ app: XCUIApplication, topic: String) throws {
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 15))
        Thread.sleep(forTimeInterval: 1.0)
        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", topic)).firstMatch
        for _ in 0..<6 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
        mark("kart")
        card.tap()
        try must(app, app.buttons["dogru-cevap"].firstMatch, "doğru cevap yok", shot: "reels-hata", timeout: 8)
    }

    /// "Bu nota hangisi?": her soruda bekleme (izleyici düşünsün), sonra doğru cevap ve "Doğru!" mesajı
    @MainActor
    private func guessNotes(scenario: String, topic: String, count: Int) throws {
        let app = try launch(theme: "dark", scenario: scenario, answers: true)
        try openQuiz(app, topic: topic)
        for i in 1...count {
            Thread.sleep(forTimeInterval: 0.8)
            mark("soru\(i)")
            Thread.sleep(forTimeInterval: 3.2)
            let right = app.buttons["dogru-cevap"].firstMatch
            guard right.waitForExistence(timeout: 3) else { break }
            mark("cevap\(i)")
            right.tap()
            // Doğru cevaptan 0,7 sn sonra sıradaki soru gelir
            Thread.sleep(forTimeInterval: 1.0)
        }
        mark("son")
        Thread.sleep(forTimeInterval: 1.0)
        app.terminate()
    }

    /// Sol anahtarı, klavyeyle cevap (Pazarlama Planı 2. hafta)
    @MainActor
    func testReelsSolAnahtari() throws { try guessNotes(scenario: "soru-nota", topic: "Sol Anahtarı", count: 4) }

    /// Fa anahtarı, şıklarla cevap (4. hafta)
    @MainActor
    func testReelsFaAnahtari() throws { try guessNotes(scenario: "soru-nota-siklar", topic: "Fa Anahtarı", count: 4) }

    /// Ritmi Tut (5. hafta): ekran açılır, Dinle ile ritim çalınır (oynatma çizgisi ve vuruş ışıkları)
    @MainActor
    func testReelsRitmiTut() throws {
        let app = try launch(theme: "dark", scenario: "ritmi-tut")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 15))
        Thread.sleep(forTimeInterval: 1.0)
        let link = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ritmi Tut'")).firstMatch
        for _ in 0..<6 where !(link.exists && link.isHittable) { app.swipeUp(velocity: .slow) }
        mark("kart")
        link.tap()
        try must(app, app.buttons["Dinle"].firstMatch, "Dinle yok", shot: "reels-hata", timeout: 8)
        Thread.sleep(forTimeInterval: 2.0)
        for i in 1...2 {
            mark("dinle\(i)")
            app.buttons["Dinle"].firstMatch.tap()
            Thread.sleep(forTimeInterval: 8.0)
        }
        mark("son")
        app.terminate()
    }
}
