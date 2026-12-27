// Meydan okuma bağlantısı (meydan-okuma-baglantisi.md): bağlantıdan kod okuma, paylaşım metninin son satırı ve
// uygulamada açma (geçerli kod turu başlatır, bozuk kod ekranı uyarıyla açar, `/g` günün meydan okuması; tanıtımda
// bekletilir, açık turda önce çıkış onayı). Android karşılığı ChallengeLinkTest.kt.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class ChallengeLinkTests: XCTestCase {
    private var dir: URL!
    private var p: Persistence!
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)
    private let sample = Challenge(category: .treble, level: 2, seed: 1234, correct: 7, sec: 95)

    override func setUp() async throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("solvato-link-\(UUID().uuidString)")
        p = Persistence(store: FileStore(directory: dir))
    }

    override func tearDown() async throws { try? FileManager.default.removeItem(at: dir) }

    private func model(onboarded: Bool = true) -> AppModel {
        let wed = clock.date(year: 2026, month: 11, day: 18).addingTimeInterval(10 * 3600)
        let c = clock
        let m = AppModel(persistence: p, random: seededRandom(7), clock: { Now(wed, clock: c) })
        if onboarded { m.finishOnboarding() }
        return m
    }

    private func link(_ s: String) -> ChallengeLink? { ChallengeLink(url: URL(string: s)!) }

    // MARK: Bağlantıdan kod okuma
    func testParse() async {
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m/ABCD-EFGH"), .challenge(code: "ABCDEFGH"))
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m/abcd-efgh"), .challenge(code: "ABCDEFGH"), "küçük harf")
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m/abcdefgh"), .challenge(code: "ABCDEFGH"), "tiresiz")
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m/ABCD-EFGH/"), .challenge(code: "ABCDEFGH"), "sonda /")
        XCTAssertEqual(link("https://solvato.solfado.workers.dev//m//ABCD-EFGH"), .challenge(code: "ABCDEFGH"), "fazladan /")
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/M/ABCD-EFGH?x=1"), .challenge(code: "ABCDEFGH"), "sorgu")
        XCTAssertEqual(link("https://SOLVATO.solfado.workers.dev/m/ABCD-EFGH"), .challenge(code: "ABCDEFGH"), "adres büyük harf")
        XCTAssertEqual(link("http://solvato.solfado.workers.dev/m/ABCD-EFGH"), .challenge(code: "ABCDEFGH"))
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m/AB%20CD-EF%3CGH"), .challenge(code: "ABCDEFGH"))
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/m"), .challenge(code: ""), "kodsuz")
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/g"), .daily)
        XCTAssertEqual(link("https://solvato.solfado.workers.dev/g/"), .daily)
        XCTAssertNil(link("https://solvato.solfado.workers.dev/"))
        XCTAssertNil(link("https://solvato.solfado.workers.dev/health"))
        XCTAssertNil(link("https://baska.workers.dev/m/ABCD-EFGH"), "başka adres")
        XCTAssertNil(link("solfado://today"))
        XCTAssertNil(link("ftp://solvato.solfado.workers.dev/g"))
    }

    func testURLs() async {
        XCTAssertEqual(ChallengeLink.url(code: "ABCD-EFGH"), "https://solvato.solfado.workers.dev/m/ABCD-EFGH")
        XCTAssertEqual(ChallengeLink.dailyURL, "https://solvato.solfado.workers.dev/g")
        XCTAssertEqual(ChallengeLink.base, AccountConfig.serverBase, "bağlantı kendi sunucumuzda")
        XCTAssertEqual(ChallengeLink.base, "https://" + ChallengeLink.host)
        // Paylaşılan kod bağlantıdan geri okunur
        let code = ChallengeCode.encode(sample)
        guard case let .challenge(c)? = link(ChallengeLink.url(code: code)) else { return XCTFail("bağlantı okunmadı") }
        XCTAssertEqual(ChallengeCode.decode(c), sample)
    }

    // MARK: Paylaşım metni
    func testShareText() async {
        let code = ChallengeCode.encode(sample)
        let ctx = GameContext.challenge(category: .treble, level: 2, seed: 1234, opponent: nil)
        let answers = (0..<Games.length).map { RoundAnswer(questionId: $0, correct: true, timeMs: 1000) }
        let c = GameResultContent(ctx: ctx, results: answers, name: "Ayşe", dailyStreak: 0)
        guard case let .newChallenge(shared) = c.kind else { return XCTFail() }
        XCTAssertEqual(c.shareLink, "https://solvato.solfado.workers.dev/m/\(shared)")
        let msg = AppStoreLink.appended(to: c.shareText, link: c.shareLink)
        XCTAssertTrue(msg.hasPrefix(shared + "\n"), "kod metinde kalır, en üstte")
        XCTAssertTrue(msg.hasSuffix("\n\nhttps://solvato.solfado.workers.dev/m/\(shared)"), "bağlantı son satır")
        XCTAssertFalse(msg.contains("apps.apple.com"), "tek bağlantı: mağaza satırı yok")
        XCTAssertEqual(c.shareCopy, shared, "Kopyala yalnız kodu alır")
        XCTAssertEqual(GameScreens.pastedCode(msg), shared, "bütün mesaj yapıştırılsa da kod bulunur")
        XCTAssertNotEqual(code, "")

        let daily = GameResultContent(
            ctx: .daily(date: "2026-11-18", category: .treble, seed: 5, number: 3), results: answers, name: "", dailyStreak: 1)
        XCTAssertEqual(daily.shareLink, "https://solvato.solfado.workers.dev/g")
        XCTAssertTrue(AppStoreLink.appended(to: daily.shareText, link: daily.shareLink).hasSuffix("\nhttps://solvato.solfado.workers.dev/g"))

        let compare = GameResultContent(
            ctx: .challenge(category: .treble, level: 2, seed: 1234, opponent: sample), results: answers, name: "", dailyStreak: 0)
        XCTAssertNil(daily.shareCopy)
        XCTAssertNil(compare.shareCopy)
        XCTAssertEqual(compare.shareLink, "https://solvato.solfado.workers.dev/m/", "Sonucu gönder: rövanş bağlantısı")
        XCTAssertEqual(link(compare.shareLink!), .challenge(code: ""), "Arkadaşına meydan oku ekranı boş açılır")
        XCTAssertEqual(AppStoreLink.appended(to: "A", link: nil), AppStoreLink.appended(to: "A"))
        // WhatsApp: "https://" kalır, yoksa adres dokunulabilir olmuyor
        XCTAssertEqual(AppStoreLink.forWhatsApp(msg), msg)
    }

    // MARK: Uygulamada açma
    func testValidCodeStartsRound() async {
        let m = model()
        m.go(.profile)
        m.go(.settings)
        XCTAssertEqual(m.openChallengeLink(.challenge(code: ChallengeCode.encode(sample).replacingOccurrences(of: "-", with: ""))), .startedChallenge)
        XCTAssertEqual(m.nav.current, .quiz)
        XCTAssertEqual(m.nav.stack, [.home, .games, .gameChallenge], "turdan çıkınca Arkadaşına meydan oku")
        XCTAssertEqual(m.game, .challenge(category: .treble, level: 2, seed: 1234, opponent: sample), "Kabul et ile aynı")
        XCTAssertEqual(m.sessionQuestions, Games.questions(.treble, level: 2, seed: 1234))
        XCTAssertNil(m.challengePrefill)
        m.back()
        XCTAssertEqual(m.nav.current, .gameChallenge)
    }

    /// Aynı kod bir kez oynanır: bağlantıyla da elle de; yarıda bırakılan tur sayılmaz
    func testChallengePlayedOnce() async {
        let m = model()
        let code = ChallengeCode.encode(sample)
        let results = { m.sessionQuestions.map { SessionResult(question: $0, correct: true, timeMs: 1000) } }
        XCTAssertNil(m.acceptChallenge(code))
        m.back()
        XCTAssertEqual(m.openChallengeLink(.challenge(code: code)), .startedChallenge, "yarıda bırakılan sayılmaz")
        m.completeQuiz(results())
        XCTAssertEqual(m.nav.current, .gameresult)
        XCTAssertEqual(m.openChallengeLink(.challenge(code: code)), .alreadyPlayed)
        XCTAssertEqual(m.nav.current, .gameChallenge)
        XCTAssertEqual(m.challengePrefill, .init(code: code, error: "Bu meydan okumayı zaten oynadın."))
        XCTAssertEqual(m.acceptChallenge(code), GameScreens.alreadyPlayed)
        // Aynı sorular, başka sonuçla gelen kod da
        var other = sample
        other.correct = sample.correct == 0 ? 1 : 0
        XCTAssertEqual(m.acceptChallenge(ChallengeCode.encode(other)), GameScreens.alreadyPlayed)
        // Kendi hazırladığı kod
        m.startNewChallenge(.treble)
        m.completeQuiz(results())
        guard case let .newChallenge(own)? = m.gameResult?.kind else { return XCTFail() }
        XCTAssertEqual(m.acceptChallenge(own), GameScreens.alreadyPlayed)
        // Yeni açılışta da hatırlanır; çıkışta silinir
        XCTAssertEqual(AppModel(persistence: m.persistence).acceptChallenge(code), GameScreens.alreadyPlayed)
        m.persistence.wipeAll()
        XCTAssertNil(m.acceptChallenge(code))
    }

    func testInvalidCodeOpensScreenWithWarning() async {
        let m = model()
        XCTAssertEqual(m.openChallengeLink(.challenge(code: "ABCDEFGX")), .invalidCode)
        XCTAssertEqual(m.nav.current, .gameChallenge)
        XCTAssertEqual(m.nav.stack, [.home, .games])
        XCTAssertEqual(m.challengePrefill, .init(code: "ABCD-EFGX", error: "Kod geçersiz. 8 karakteri kontrol et."))
        XCTAssertNil(m.game)
        // Kısa kod da kutuya olduğu gibi yazılır
        m.challengePrefill = nil
        XCTAssertEqual(m.openChallengeLink(.challenge(code: "ABC")), .invalidCode)
        XCTAssertEqual(m.challengePrefill?.code, "ABC")
        // Kodsuz bağlantı: ekran boş
        m.challengePrefill = nil
        XCTAssertEqual(m.openChallengeLink(.challenge(code: "")), .challengeScreen)
        XCTAssertEqual(m.nav.current, .gameChallenge)
        XCTAssertNil(m.challengePrefill)
    }

    func testDailyLink() async {
        let m = model()
        m.go(.study)
        XCTAssertEqual(m.openChallengeLink(.daily), .daily)
        XCTAssertEqual(m.nav.current, .gameDaily)
        XCTAssertEqual(m.nav.stack, [.home, .games])
        XCTAssertNil(m.game, "tur kendiliğinden başlamaz")
        // Sonuç ekranından da
        m.go(.result)
        XCTAssertEqual(m.openChallengeLink(.daily), .daily)
        XCTAssertEqual(m.nav.current, .gameDaily)
    }

    func testWaitsForOnboarding() async {
        let m = model(onboarded: false)
        XCTAssertTrue(m.showOnboarding)
        XCTAssertEqual(m.openChallengeLink(.challenge(code: ChallengeCode.encode(sample))), .afterOnboarding)
        XCTAssertEqual(m.nav.current, .home)
        XCTAssertTrue(m.showOnboarding)
        m.finishOnboarding()
        XCTAssertEqual(m.nav.current, .quiz, "tanıtım bitince açılır")
        XCTAssertEqual(m.game?.category, .treble)
        // Bir kez açılır
        m.back()
        m.showTutorial()
        m.finishOnboarding()
        XCTAssertEqual(m.nav.current, .home)
        // Öğretmen yolunda da bağlantı açılır
        m.showTutorial()
        m.openChallengeLink(.daily)
        m.finishOnboarding(.teacher)
        XCTAssertEqual(m.nav.current, .gameDaily)
    }

    func testRoundWithoutAnswersExitsSilently() async {
        let m = model()
        m.startQuiz(.all)
        XCTAssertEqual(m.openChallengeLink(.daily), .daily)
        XCTAssertEqual(m.nav.current, .gameDaily)
    }

    func testRoundWithAnswersAsksFirst() async {
        let m = model()
        m.startQuiz(.all)
        m.roundHasAnswers = true
        let before = m.exitRequest
        XCTAssertEqual(m.openChallengeLink(.challenge(code: ChallengeCode.encode(sample))), .confirmingExit)
        XCTAssertEqual(m.exitRequest, before + 1, "turun çıkış onayı açılır")
        XCTAssertEqual(m.nav.current, .quiz, "onaydan önce tur yerinde")
        // "Çık": tur kapanır, bağlantı açılır
        m.back()
        XCTAssertEqual(m.nav.current, .quiz)
        XCTAssertEqual(m.game?.category, .treble, "meydan okumanın turu")
        XCTAssertEqual(m.nav.stack, [.home, .games, .gameChallenge])
    }

    func testStayInRoundDropsLink() async {
        let m = model()
        m.startQuiz(.all)
        m.roundHasAnswers = true
        m.openChallengeLink(.daily)
        m.stayInRound()
        m.back()
        XCTAssertEqual(m.nav.current, .home, "Devam et denince bağlantı açılmaz")
        // Onay penceresi yeni bir çıkış isteğiyle kapanırsa da (kaydırma)
        m.startQuiz(.all)
        m.roundHasAnswers = true
        m.openChallengeLink(.daily)
        m.requestExit()
        m.back()
        XCTAssertEqual(m.nav.current, .home)
    }
}
