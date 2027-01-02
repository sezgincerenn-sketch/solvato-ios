// Uygulamanın durumu ve akışı (web App.tsx): gezinme, ayarlar, istatistikler, tema, turun soruları, tur sonu ve
// kutlama. Ekranlar bunu okur ve buradaki işlemleri çağırır; kurallar Logic/ altında, kayıt Persistence'ta.
// SwiftUI'den bağımsız: Linux'ta da derlenir ve testlenir (AppModelTests).
import Foundation
import Observation

/// Oyun turu: günün meydan okuması ya da kodla meydan okuma (web GameCtx)
public enum GameContext: Equatable, Sendable {
    case daily(date: String, category: GameCategory, seed: Int, number: Int)
    case challenge(category: GameCategory, level: Int, seed: Int, opponent: Challenge?)

    public var category: GameCategory {
        switch self {
        case let .daily(_, c, _, _), let .challenge(c, _, _, _): c
        }
    }
}

/// Sonuç ekranının bir cevaptan ihtiyacı olan kadarı (web RoundAnswer)
public struct RoundAnswer: Equatable, Sendable {
    public var questionId: Int
    public var correct: Bool
    public var timeMs: Int
    public init(questionId: Int, correct: Bool, timeMs: Int) {
        self.questionId = questionId
        self.correct = correct
        self.timeMs = timeMs
    }
}

@MainActor @Observable
public final class AppModel {
    /// Soru başına süre (zaman yarışı açıkken, web TIMER_SECONDS)
    public static let timerSeconds = 5

    @ObservationIgnored public let persistence: Persistence
    @ObservationIgnored private let random: RandomSource
    @ObservationIgnored private let clock: () -> Now
    /// Sayılan ekranın açıldığı an (sn); nil ise süre sayılmıyor
    @ObservationIgnored private var studyStart: Double?
    /// Tek parçada en çok sayılan süre (sn): ekran açık bırakılıp unutulursa toplam şişmesin
    public static let studySegmentCap = 30.0 * 60

    public private(set) var nav = ScreenStack()
    public var stats: AppStats {
        didSet {
            persistence.save(stats)
            changed(.stats)
        }
    }
    public var settings: Settings {
        didSet {
            persistence.save(settings)
            changed(.settings)
            if !applyingSync { trackSettings(from: oldValue) }
        }
    }
    public var themeMode: ThemeMode {
        didSet {
            persistence.save(themeMode)
            changed(.theme)
        }
    }

    /// Eşitlenen bir veri değişti (hesap.md: değişiklik sıraya alınır). Hesap servisi dinler; Misafirde nil.
    public enum Change: Sendable { case stats, settings, theme, reset }
    @ObservationIgnored public var onChange: ((Change) -> Void)?
    /// Eşitlemeden gelen veri yazılırken değişiklik bildirilmez
    @ObservationIgnored private var applyingSync = false
    private func changed(_ c: Change) { if !applyingSync { onChange?(c) } }

    /// Kullanım olayı (analitik.md). Analitik servisi dinler; kapalıyken ya da UI testlerinde nil.
    @ObservationIgnored public var onTrack: ((AnalyticsEvent) -> Void)?
    public func track(_ e: AnalyticsEvent) { onTrack?(e) }

    /// Öğretmen kodu ve hatırlatma değişti
    private func trackSettings(from old: Settings) {
        if old.teacherCode != settings.teacherCode { track(.teacherCode(applied: !settings.teacherCode.isEmpty)) }
        if old.reminder != settings.reminder { track(.reminder(on: settings.reminder)) }
    }

    /// Yalnız UI test senaryosunda (TestScenario.answersKey): doğru tuş/şık test kimliğiyle işaretlenir
    @ObservationIgnored public var revealAnswers = false

    public var celebrate: Celebration?
    public var showSplash = true
    public var showOnboarding: Bool
    /// Öğren'de açık ders
    public var lessonId = "notes-treble"

    // Tur
    public private(set) var currentCategory: FilterCategory = .all
    /// Son turlar listesindeki özel ad ("Zayıf notalar", "Hataların tekrarı"); nil ise konu adı
    public private(set) var sessionLabel: String?
    public private(set) var sessionQuestions: [Question] = []
    public private(set) var game: GameContext?
    public private(set) var lastResults: [RoundAnswer] = []
    /// Son tur akor turu ya da Ritmi Tut muydu (sonuç başlığı ve "Yeni tur")
    public private(set) var lastSpecial: SpecialRound?
    public private(set) var lastPoints = 0
    public private(set) var lastStars: (stars: Int, best: Int?) = (0, nil)
    /// Her yeni turda artar: soru ekranı sıfırdan kurulsun (aynı ekrandan yeni tura geçişte de)
    public private(set) var quizToken = 0
    /// Her tur bitişinde artar: kutlama yoksa tur sonu sesi çalınır (web `if (!cel) playSessionDone()`)
    public private(set) var roundsCompleted = 0

    public init(
        persistence: Persistence = Persistence(), random: @escaping RandomSource = systemRandom,
        clock: @escaping () -> Now = { Now() }
    ) {
        self.persistence = persistence
        self.random = random
        self.clock = clock
        stats = persistence.loadStats()
        var s = persistence.loadSettings()
        // Profildeki "…'den beri" tarihi: ilk açılışta bir kez
        if s.joinedAt.isEmpty {
            s.joinedAt = clock().todayKey
            persistence.save(s)
        }
        settings = s
        themeMode = persistence.loadTheme()
        showOnboarding = !s.onboarded
        sessionQuestions = Session.questions(.all, settings: s, random: random)
        // Yenilikler yalnız güncelleyene: yeni kuran (tanıtımı bitmemiş) için bu baskı görülmüş sayılır
        if !s.onboarded { persistence.markWhatsNewSeen() }
        whatsNewPending = WhatsNew.pending(
            seen: persistence.whatsNewSeen(), account: persistence.loadAccount(),
            nowMs: Int(clock().date.timeIntervalSince1970 * 1000))
    }

    /// Kuralların "şimdi"si (testlerde ve UI test senaryolarında sabit)
    public var now: Now { clock() }
    /// Bugünün meydan okuması oynandıysa ilk denemenin kaydı
    public var todayDaily: DailyRecord? { persistence.loadDaily()[clock().todayKey] }
    /// Bugünün meydan okuması (konu, tohum, numara)
    public var todayGame: DailyInfo { Games.dailyInfo(clock().todayKey) }
    /// Oyun serisi: art arda oynanan gün
    public var gameStreak: Int { persistence.dailyStreak(now: clock()) }
    /// Yeni meydan okumanın tohumu (web newSeed: Math.random ile; testte tohumlu kaynak)
    public func newGameSeed() -> Int { Int(random() * 65536) }

    /// Ritmi Tut turu: öğrencinin seviyesi, 6 ritim (web pickPatterns: Math.random ile; testte tohumlu kaynak)
    public func newRhythmRound() -> RhythmTapRound { RhythmTapRound(level: settings.level, random: random) }

    /// Akor düellosunun soruları (web buildDuel: Math.random ile; testte tohumlu kaynak)
    public func newDuel(level: Int) -> DuelGame { DuelGame(questions: DuelGame.build(level: level, random: random)) }

    /// Yeni meydan okuma: seçilen konu, öğrencinin seviyesi
    public func startNewChallenge(_ category: GameCategory) {
        startGame(.challenge(category: category, level: settings.level, seed: newGameSeed(), opponent: nil))
    }

    /// Oyun sonucu ekranının içeriği (son oyun turu)
    public var gameResult: GameResultContent? {
        game.map { GameResultContent(ctx: $0, results: lastResults, name: settings.name, dailyStreak: gameStreak) }
    }

    /// Gösterilen seri (bugün ya da dün hedef tamamlanmadıysa 0)
    public var streak: Int { Progress.currentStreak(stats, now: clock()) }
    public var dailySolved: Int { stats.dailyQuestions[clock().todayKey] ?? 0 }

    // MARK: Gezinme
    /// Turlarda kenardan kaydırma: ekranın kendi çıkış onayını açması istenir (sayaç her istekte artar)
    public private(set) var exitRequest = 0
    public func requestExit() {
        // Yeni bir çıkış isteği (✕, kaydırma) bekleyen bağlantıyı düşürür: onay penceresi kapanırsa açılmasın
        linkAfterExit = nil
        exitRequest += 1
    }

    /// Açık turda en az bir cevap verildi mi; tur ekranı bildirir (tur-ekranlari.md). Yeni ekranda sıfırlanır.
    public var roundHasAnswers = false
    /// Açık turda cevaplanan soru (yarıda çıkış olayı için); tur ekranı bildirir
    @ObservationIgnored public var roundAnswered = 0

    /// Turdan çıkış (✕ ya da kenardan kaydırma bırakıldı): cevap verildiyse ekranın onayı istenir (true), yoksa sormadan
    /// önceki ekrana dönülür (false)
    @discardableResult
    public func exitRound() -> Bool {
        if roundHasAnswers {
            requestExit()
            return true
        }
        back()
        return false
    }

    /// Turdan yarıda çıkıldı (✕, kenardan kaydırma, çıkış onayı). Düelloda yalnız oyun başlamışsa (kurulumdan geri değil).
    private func trackExit() {
        let v = nav.current
        guard v.confirmsExit, v != .duel || roundHasAnswers else { return }
        let kind: RoundKind
        let topic: String
        switch v {
        case .chordquiz: (kind, topic) = (.chord, "chords")
        case .rhythmtap: (kind, topic) = (.rhythm, "rhythm")
        case .duel: (kind, topic) = (.duel, "chords")
        default:
            switch game {
            case let .daily(_, c, _, _)?: (kind, topic) = (.daily, c.rawValue)
            case let .challenge(c, _, _, _)?: (kind, topic) = (.challenge, c.rawValue)
            case nil: (kind, topic) = (.topic, RoundAnalytics.topic(currentCategory, label: sessionLabel))
            }
        }
        track(.roundExit(kind: kind, topic: topic, answered: roundAnswered))
    }

    /// Kaydırma hafızası: geri dönülen ekran kalınan yerden açılır (gözlenmez; kaydırırken ekran yeniden çizilmez)
    @ObservationIgnored public let scroll = ScrollMemory()

    public func go(_ v: AppView) {
        roundHasAnswers = false
        roundAnswered = 0
        scroll.willGo(from: nav.current, to: v)
        nav.go(v)
    }
    public func back() {
        trackExit()
        roundHasAnswers = false
        roundAnswered = 0
        scroll.didBack(to: nav.back())
        // Tur açıkken gelen meydan okuma bağlantısı: çıkış onaylandı, bağlantı şimdi açılır
        if let link = linkAfterExit {
            linkAfterExit = nil
            openLink(link)
        }
    }

    /// Açık sekmeye alt menüden tekrar dokunuldu: her istekte artar, o sekmenin sayfası en üste kayar
    public private(set) var scrollTopRequest = 0
    /// Alt menüden sekme seçildi: başka sekmeyse oraya gidilir (yığın sıfırlanır), açık sekmeyse sayfa en üste kayar
    public func selectTab(_ v: AppView) {
        if nav.current == v {
            scrollTopRequest += 1
        } else {
            go(v)
        }
    }

    /// Çalışma'dan bir ders açar; son açılan ders "Kaldığın yer" için bu cihazda hatırlanır (yedeğe girmez)
    public func openLesson(_ id: String) {
        track(.lessonOpen(id))
        persistence.setLastLesson(id)
        lessonId = id
        go(.lesson)
    }

    /// Widget'tan açılışın sonucu
    public enum WidgetOpen: Equatable, Sendable {
        /// Bugünün turu başladı (Bugün kartının turu)
        case startedRound
        /// Açık bir tur vardı: yerinde kalındı
        case stayedInRound
        /// Tanıtım bitmemiş: tanıtım kaldığı yerden açık
        case onboarding
        /// Eski `solfado://home`: Ana sayfa
        case home
    }

    /// Widget'a dokunuldu (kilit-ekrani-widget.md). `.today`: Ana sayfanın üstünde bugünün turu başlar (Bugün kartıyla
    /// aynı `startQuiz(.all)`; hedef tamamsa da), turdan çıkınca Ana sayfa. Açık bir tur varsa yerinde kalınır (yarım tur
    /// kaybolmaz); tanıtım bitmemişse tanıtım açık kalır. `.home` (eski bağlantı): Ana sayfa.
    @discardableResult
    public func openFromWidget(_ link: WidgetLink = .today) -> WidgetOpen {
        if nav.current.confirmsExit { return .stayedInRound }
        if showOnboarding { return .onboarding }
        if nav.current != .home || !nav.stack.isEmpty { go(.home) }
        guard link == .today else { return .home }
        startQuiz(.all)
        return .startedRound
    }

    // MARK: Meydan okuma bağlantısı
    /// Bağlantıdan açılışın sonucu (meydan-okuma-baglantisi.md)
    public enum LinkOpen: Equatable, Sendable {
        /// Geçerli kod: meydan okumanın turu başladı ("Kabul et"e basmakla aynı)
        case startedChallenge
        /// Kod bozuk: Arkadaşına meydan oku ekranı, kutuda kod ve "Kod geçersiz"
        case invalidCode, alreadyPlayed
        /// Bağlantıda kod yok: Arkadaşına meydan oku ekranı boş
        case challengeScreen
        /// Günün meydan okuması ekranı
        case daily
        /// Tanıtım bitmemiş: bağlantı bekletildi, tanıtım bitince açılır
        case afterOnboarding
        /// Cevaplanmış bir tur açık: turun çıkış onayı soruldu; "Çık" denirse bağlantı açılır, "Devam et" denirse açılmaz
        case confirmingExit
    }

    /// Bağlantıdan gelen geçersiz kod: Arkadaşına meydan oku ekranı kutuya yazar, uyarıyı gösterir ve boşaltır
    public struct ChallengePrefill: Equatable, Sendable {
        public let code: String
        public let error: String
    }
    public var challengePrefill: ChallengePrefill?
    @ObservationIgnored private var linkAfterOnboarding: ChallengeLink?
    @ObservationIgnored private var linkAfterExit: ChallengeLink?

    /// Paylaşılan meydan okuma bağlantısına dokunuldu (`…/m/KOD`, `…/g`). Tanıtım bitmemişse bekletilir; cevaplanmış
    /// bir tur açıksa önce turun çıkış onayı sorulur (cevap verilmemişse sormadan çıkılır). Sonra Ana sayfa › Oyunlar
    /// üstünde ilgili ekran açılır; geçerli kodda tur doğrudan başlar.
    @discardableResult
    public func openChallengeLink(_ link: ChallengeLink) -> LinkOpen {
        if showOnboarding {
            linkAfterOnboarding = link
            return .afterOnboarding
        }
        if nav.current.confirmsExit {
            if roundHasAnswers {
                requestExit()
                linkAfterExit = link
                return .confirmingExit
            }
            back()
        }
        return openLink(link)
    }

    /// Turun çıkış onayında "Devam et": bekleyen bağlantı açılmaz
    public func stayInRound() { linkAfterExit = nil }

    @discardableResult
    private func openLink(_ link: ChallengeLink) -> LinkOpen {
        if nav.current != .home || !nav.stack.isEmpty { go(.home) }
        go(.games)
        switch link {
        case .daily:
            go(.gameDaily)
            return .daily
        case let .challenge(code):
            go(.gameChallenge)
            guard !code.isEmpty else { return .challengeScreen }
            if let error = acceptChallenge(code) {
                challengePrefill = ChallengePrefill(code: GameScreens.sanitizeCode(code), error: error)
                return error == GameScreens.alreadyPlayed ? .alreadyPlayed : .invalidCode
            }
            return .startedChallenge
        }
    }

    /// Arkadaşın kodu ("Kabul et" ya da bağlantı): tur başlar. Başlamazsa kutunun altındaki uyarı döner: kod geçersiz ya
    /// da bu telefonda oynanmış (kendi hazırladığı kod dahil; yarıda bırakılan tur sayılmaz)
    public func acceptChallenge(_ code: String) -> String? {
        guard let ch = ChallengeCode.decode(code) else { return GameScreens.invalidCode }
        guard !persistence.hasPlayedChallenge(ch.category, level: ch.level, seed: ch.seed) else { return GameScreens.alreadyPlayed }
        startGame(.challenge(category: ch.category, level: ch.level, seed: ch.seed, opponent: ch))
        return nil
    }

    /// Ana sayfadaki seviye kartı: Ayarlar açılır, seviye seçim penceresi açık gelir (kullanici-testi-revize-2.md §3).
    /// Ayarlar ekranı pencereyi açınca `levelPickerRequested` false yapılır.
    public var levelPickerRequested = false
    public func openLevelSettings() {
        levelPickerRequested = true
        go(.settings)
    }

    /// Tur sonucunda "Öğren'de çalış": Öğren sekmesi açılır, üstünde ders; dersten geri gelince Öğren
    public func studyFromResult(_ id: String) {
        go(.study)
        openLesson(id)
    }

    /// Çalışma › Kaldığın yer: son açılan ders (bilinmeyen kimlik yok sayılır)
    public var lastLesson: Lesson? { persistence.lastLesson().flatMap(Lessons.byId) }
    /// Bir kaplama (açılış, tanıtım, kutlama) açık mı: kenardan kaydırma çalışmaz
    public var overlayOpen: Bool { celebrate != nil || showOnboarding || showSplash }

    // MARK: Tur başlatma
    public func startQuiz(_ cat: FilterCategory) {
        quizToken += 1
        sessionLabel = nil
        game = nil
        currentCategory = cat
        sessionQuestions = Session.questions(cat, settings: settings, random: random)
        go(.quiz)
    }

    public func startGame(_ ctx: GameContext) {
        quizToken += 1
        let level: Int
        let seed: Int
        switch ctx {
        case let .daily(_, _, s, _):
            level = 2
            seed = s
        case let .challenge(_, l, s, _):
            level = l
            seed = s
        }
        game = ctx
        sessionQuestions = Games.questions(ctx.category, level: level, seed: seed)
        go(.quiz)
    }

    public func startWeakPractice(_ keys: [String]) {
        quizToken += 1
        let qs = Session.weakQuestions(keys, random: random)
        guard !qs.isEmpty else { return }
        sessionLabel = "Zayıf notalar"
        game = nil
        currentCategory = .all
        sessionQuestions = qs
        go(.quiz)
    }

    /// Sonuçta "Yeni tur" / "Tekrar"
    public func retry() {
        quizToken += 1
        roundHasAnswers = false
        if let s = lastSpecial { nav.replace(s == .chords ? .chordquiz : .rhythmtap) } else { startQuiz(currentCategory) }
    }

    /// Sonuçta "Hataları tekrar et": son turda yanlış yapılan sorular, aynı sırayla
    public func retryWrong() {
        quizToken += 1
        let wrong = Set(lastResults.filter { !$0.correct }.map(\.questionId))
        let qs = sessionQuestions.filter { wrong.contains($0.id) }
        guard !qs.isEmpty else { return }
        sessionLabel = "Hataların tekrarı"
        sessionQuestions = qs
        go(.quiz)
    }

    // MARK: Tur sonu
    /// Soru turu bitti (web handleComplete)
    public func completeQuiz(_ results: [SessionResult]) {
        lastResults = results.map { RoundAnswer(questionId: $0.questionId, correct: $0.correct, timeMs: $0.timeMs) }
        lastSpecial = nil
        let now = clock()
        let kind: RoundKind
        switch game {
        case .daily?: kind = .daily
        case .challenge?: kind = .challenge
        case nil: kind = .topic
        }
        trackRoundEnd(
            kind: kind, topic: game.map { $0.category.rawValue } ?? RoundAnalytics.topic(currentCategory, label: sessionLabel),
            correct: results.filter(\.correct).count, total: results.count, ms: results.map(\.timeMs),
            wrong: RoundAnalytics.wrongNotes(results))
        var s = settings
        let out = Progress.completeQuiz(
            stats, settings: &s, results: results, category: currentCategory, label: sessionLabel, game: game?.category, now: now)
        if s != settings { settings = s }
        lastPoints = out.points
        lastStars = (out.stars, out.previousBest)
        celebrate = out.celebration
        stats = out.stats
        roundsCompleted += 1
        if let game {
            switch game {
            case let .daily(date, _, _, _):
                let sum = Games.summarize(results.map { ($0.correct, $0.timeMs) })
                persistence.saveDaily(DailyRecord(date: date, correct: sum.correct, sec: sum.sec, marks: sum.marks))
            case let .challenge(category, level, seed, _):
                persistence.markChallengePlayed(category, level: level, seed: seed)
            }
            nav.replace(.gameresult)
        } else {
            nav.replace(.result)
        }
        roundHasAnswers = false
    }

    /// Akor turu ya da Ritmi Tut bitti (web handleSpecialComplete)
    public func completeSpecial(_ kind: SpecialRound, answers: [RoundAnswer]) {
        trackRoundEnd(
            kind: kind == .chords ? .chord : .rhythm, topic: kind == .chords ? "chords" : "rhythm",
            correct: answers.filter(\.correct).count, total: answers.count, ms: answers.map(\.timeMs), wrong: [])
        let out = Progress.completeSpecial(stats, settings: settings, kind: kind, answers: answers.map(\.correct), now: clock())
        lastStars = (out.stars, out.previousBest)
        lastResults = answers
        lastPoints = out.points
        lastSpecial = kind
        sessionQuestions = []  // bu turların "hataları tekrar et"i yok
        celebrate = out.celebration
        stats = out.stats
        roundsCompleted += 1
        nav.replace(.result)
        roundHasAnswers = false
    }

    /// Tur bitti olayı (seviye turdan önceki; tur sonunda seviye atlanabilir)
    private func trackRoundEnd(kind: RoundKind, topic: String, correct: Int, total: Int, ms: [Int], wrong: [String]) {
        var level = kind == .chord ? settings.effectiveChordLevel : settings.level
        switch (kind, game) {
        case (.daily, _): level = 2
        case let (.challenge, .challenge(_, l, _, _)?): level = l
        default: break
        }
        track(.roundEnd(kind: kind, topic: topic, level: level, questions: total, correct: correct, seconds: RoundAnalytics.seconds(ms), wrongNotes: wrong))
    }

    /// Akor düellosu bitti (iki oyuncu; doğru sayısı ikisinin toplamı)
    public func trackDuelEnd(level: Int, questions: Int, correct: Int) {
        track(.roundEnd(kind: .duel, topic: "chords", level: level, questions: questions, correct: correct, seconds: 0, wrongNotes: []))
    }

    // MARK: Puan ver (puan-ver.md)
    /// Test senaryosunda kapalı (pencere testlerde ve ekran görüntüsü alımında çıkmaz)
    @ObservationIgnored public var reviewAskEnabled = true

    /// Son tur sonucunda mağaza puanı istensin mi (kutlama açıksa hayır; sonraki uygun tura kalır)
    public func reviewAskDue(version: String) -> Bool {
        guard reviewAskEnabled else { return false }
        return ReviewAsk.shouldAsk(
            persistence.reviewAsk(), playedDays: ReviewAsk.playedDays(stats), stars: lastStars.stars, celebrating: celebrate != nil,
            version: version, today: now.todayKey, clock: now.clock)
    }

    /// Puan istendi: gün ve sürüm saklanır; rated: Android'de "Puan ver"e basıldı (bir daha sorulmaz)
    public func markReviewAsked(version: String, rated: Bool = false) {
        persistence.save(ReviewAskState(day: now.todayKey, version: version, rated: rated))
    }

    // MARK: Yenilikler (yenilikler.md)
    /// Bu açılışta "Solfado'da yenilikler" gösterilecek (test senaryosunda yalnız istenirse)
    public var whatsNewPending = false

    /// Pencere şu an açık mı: Ana sayfada; açılış, tanıtım, kutlama ve ipuçları kapalıyken
    public var whatsNewVisible: Bool { whatsNewPending && nav.current == .home && !overlayOpen && settings.coachDone }

    /// "Kapat": bir daha çıkmaz
    public func closeWhatsNew() {
        whatsNewPending = false
        persistence.markWhatsNewSeen()
    }

    /// "Dene": o sayfadaki özellik açılır; geri dönülünce bulunduğu yer (Öğren ya da Oyunlar)
    public func tryWhatsNew(_ item: WhatsNewItem) {
        closeWhatsNew()
        switch item.target {
        case .rhythm: studyFromResult("rhythm-cities")
        case .fifths: studyFromResult("chords-fifths")
        case .challenge:
            go(.games)
            go(.gameChallenge)
        }
    }

    // MARK: Gizlilik onayı
    /// Tanıtımın girişinde "Gizlilik politikasını okudum, onaylıyorum" işaretli mi (bu kurulumda bir kez)
    public var privacyAccepted: Bool { persistence.privacyConsent() != nil }

    /// Onay işaretlendi ya da kaldırıldı: işaretlendiği gün saklanır
    public func setPrivacyAccepted(_ on: Bool) { persistence.setPrivacyConsent(on ? now.todayKey : nil) }

    // MARK: Çalışma süresi
    /// Ekran ya da uygulamanın ön planda olup olmadığı değişti: o ana kadarki süre eklenir; şimdiki ekran sayılıyorsa
    /// ve uygulama öndeyse saat yeniden başlar. AppRoot ekran değişiminde ve uygulama arka plana geçince çağırır.
    public func updateStudyClock(active: Bool, now: Double) {
        if let s = studyStart { addStudyTime(now - s) }
        studyStart = active && nav.current.countsStudyTime ? now : nil
    }

    func addStudyTime(_ seconds: Double) {
        let s = Int(min(max(0, seconds), Self.studySegmentCap).rounded())
        guard s > 0 else { return }
        stats.studySeconds += s
        let day = now.todayKey
        var daily = stats.dailyStudy ?? OrderedMap()
        daily[day] = (daily[day] ?? 0) + s
        stats.dailyStudy = daily
        track(.studyTime(seconds: s))
    }

    // MARK: Ayarlar
    /// Ayarlar › İlerlemeyi sıfırla (hesaplıysa hesaptaki ilerleme de: hesap servisi `.reset`i dinler)
    public func resetProgress() {
        applyingSync = true
        stats = Sync.emptyStats
        applyingSync = false
        changed(.reset)
        go(.home)
    }

    // MARK: Hesap
    /// Eşitlemenin sonucu telefona yazılır (değişiklik bildirilmez)
    public func applySynced(_ l: SyncLocal) {
        applyingSync = true
        defer { applyingSync = false }
        if l.stats != stats { stats = l.stats }
        if l.settings != settings { settings = l.settings }
        if l.theme != themeMode { themeMode = l.theme }
        persistence.saveAllDaily(l.daily)
    }

    /// Var olan hesaba girildi: telefondaki Misafir ilerlemesi (istatistikler, meydan okuma kayıtları) silinir; hesaptaki
    /// eşitlemeyle gelir. Ayarlar kalır (hesaptakiler eşitlemede öne geçer). Değişiklik bildirilmez.
    public func discardGuestProgress() {
        applyingSync = true
        defer { applyingSync = false }
        stats = Sync.emptyStats
        persistence.saveAllDaily([:])
    }

    /// Eşitlenecek veriler (telefondaki)
    public var syncLocal: SyncLocal {
        SyncLocal(stats: stats, settings: settings, theme: themeMode, daily: persistence.loadDaily())
    }

    /// Çıkış yapıldı: bütün kayıtlar silinir, uygulama ilk kurulum gibi açılır ve tanıtım baştan başlar
    public func wipeForSignOut() {
        persistence.wipeAll()
        applyingSync = true
        defer { applyingSync = false }
        stats = AppStats()
        var s = Settings()
        s.joinedAt = clock().todayKey
        settings = s
        themeMode = .system
        lessonId = "notes-treble"
        nav = ScreenStack()
        showOnboarding = true
    }

    /// Ayarlar › Tanıtımı yeniden göster
    public func showTutorial() {
        settings.coachDone = false
        go(.home)
        showOnboarding = true
    }

    /// Tanıtım bitti ya da atlandı: Ana sayfa en üstten açılır (R12). Öğretmen yolunda ("Ben öğretmenim") öğretmen
    /// kodu ekranı açılır; oradan geri dönülünce Profil. Tanıtım sırasında meydan okuma bağlantısı geldiyse onun yerine
    /// bağlantı açılır. Nasıl bittiği kullanım olayına girer.
    public func finishOnboarding(_ end: OnboardingEnd = .done) {
        let openTeacher = end == .teacher
        settings.onboarded = true
        track(.onboardingEnd(end, level: settings.level, clef: settings.clef, goal: settings.dailyGoal))
        showOnboarding = false
        go(.home)
        scrollTopRequest += 1
        // Tanıtım sırasında gelen meydan okuma bağlantısı şimdi açılır (öğretmen yolunda da bağlantı önce gelir)
        if let link = linkAfterOnboarding {
            linkAfterOnboarding = nil
            openLink(link)
            return
        }
        if openTeacher {
            go(.profile)
            go(.teacher)
        }
    }
}
