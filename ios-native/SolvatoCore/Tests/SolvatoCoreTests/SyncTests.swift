// Hesap ve eşitleme (docs/ozellikler/hesap.md): birleştirme kuralları iki cihazla (telefon, iPad), Misafir ilerlemesinin
// hesaba eklenmesi, çevrimdışı turların kaybolmadan ve iki kez sayılmadan birleşmesi, ayarlarda son değiştirilen, sıfırlama,
// günün meydan okuması; yaş kontrolü, Google adresi, eski sunucunun yanıtı ve kayıtların JSON'u.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class SyncTests: XCTestCase {
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)

    /// Bir cihaz: kendi deposu ve saati (dakika ilerletilebilir)
    @MainActor private final class Device {
        let model: AppModel
        var state: SyncState
        init(_ id: String, clock: DayClock, day: Int = 18) {
            let box = Box()
            // Cihazların saatleri birkaç saniye farklı (aynı dakikada biten turlar ayrı turlar)
            let base = clock.date(year: 2026, month: 11, day: day).addingTimeInterval(10 * 3600 + Double(id.count))
            model = AppModel(
                persistence: Persistence(store: MemoryStore()), random: seededRandom(UInt32(id.count)),
                clock: { Now(base.addingTimeInterval(Double(box.minutes) * 60), clock: clock) })
            state = SyncState(deviceId: id)
            self.box = box
        }
        let box: Box
        final class Box: @unchecked Sendable { var minutes = 0 }
        var nowMs: Int { epochMs(model.now.date) }
        func tick(_ m: Int = 1) { box.minutes += m }

        /// Bir soru turu: `correct` tanesi doğru
        func playRound(correct: Int) {
            tick()
            model.startQuiz(.all)
            let qs = model.sessionQuestions
            model.completeQuiz(qs.enumerated().map { SessionResult(question: $1, correct: $0 < correct, timeMs: 2000) })
            model.back()
        }

        func change(_ f: (inout Settings) -> Void) {
            tick()
            var s = model.settings
            f(&s)
            model.settings = s
            Sync.noteChanges(&state, settings: model.settings, theme: model.themeMode, now: nowMs)
        }

        func sync(_ server: inout SyncDocument?) {
            tick()
            let r = Sync.merge(local: model.syncLocal, state: state, remote: server, now: nowMs)
            model.applySynced(r.local)
            state = r.state
            server = r.upload
        }
    }

    /// İki cihazda aynı değerler (sözlüklerin anahtar sırası cihaza göre farklı olabilir)
    private func assertSame(_ a: AppStats, _ b: AppStats, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(a.json.sameValue(b.json), "\(a.json.serialized)\n≠\n\(b.json.serialized)", file: file, line: line)
    }

    /// Misafir ilerlemesi boş hesaba taşınır; iPad'de aynı hesapla giriş yapınca XP, seri, yıldızlar, süre, ad ve ayarlar aynı
    func testGuestProgressMovesToAccountAndOtherDevice() async {
        let phone = Device("phone", clock: clock)
        phone.change { $0.name = "Ada"; $0.dailyGoal = 20; $0.level = 2 }
        phone.playRound(correct: 8)
        phone.playRound(correct: 10)
        phone.model.stats.studySeconds += 300
        let before = phone.model.stats
        XCTAssertGreaterThan(before.totalPoints, 0)

        var server: SyncDocument?
        phone.sync(&server)
        XCTAssertEqual(phone.model.stats, before, "ilk bağlanmada telefondaki ilerleme değişmez")
        XCTAssertEqual(server?.devices["phone"]?.totalPoints, before.totalPoints)

        let pad = Device("pad", clock: clock)
        pad.sync(&server)
        let s = pad.model.stats
        XCTAssertEqual(s.totalPoints, before.totalPoints)
        XCTAssertEqual(Ranks.from(xp: s.totalPoints).label, Ranks.from(xp: before.totalPoints).label)
        XCTAssertEqual(s.streak, before.streak)
        XCTAssertEqual(s.lastPlayDate, before.lastPlayDate)
        XCTAssertEqual(s.bestStars, before.bestStars)
        XCTAssertEqual(s.studySeconds, before.studySeconds)
        XCTAssertEqual(s.history, before.history)
        XCTAssertEqual(s.dailyQuestions, before.dailyQuestions)
        XCTAssertEqual(s.categoryAccuracy, before.categoryAccuracy)
        XCTAssertEqual(pad.model.settings.name, "Ada")
        XCTAssertEqual(pad.model.settings.dailyGoal, 20)
        XCTAssertEqual(pad.model.settings.level, 2)
    }

    /// İki cihaz çevrimdışı tur çözer: bağlanınca hiçbir tur kaybolmaz, hiçbiri iki kez sayılmaz; tekrar eşitlemek bir şey
    /// değiştirmez
    func testOfflineRoundsMergeOnce() async {
        let phone = Device("phone", clock: clock)
        let pad = Device("pad", clock: clock)
        var server: SyncDocument?
        phone.playRound(correct: 10)
        phone.sync(&server)
        pad.sync(&server)
        let shared = pad.model.stats.totalPoints

        // Çevrimdışı: telefonda 2, iPad'de 1 tur
        phone.playRound(correct: 5)
        phone.playRound(correct: 7)
        phone.model.stats.studySeconds += 120
        pad.tick(5)
        pad.playRound(correct: 9)
        pad.model.stats.studySeconds += 60
        let phoneAdded = phone.model.stats.totalPoints - shared
        let padAdded = pad.model.stats.totalPoints - shared
        let phoneSec = phone.model.stats.studySeconds
        let padSec = pad.model.stats.studySeconds

        pad.sync(&server)
        phone.sync(&server)
        pad.sync(&server)
        for _ in 0..<3 {
            phone.sync(&server)
            pad.sync(&server)
        }

        let a = phone.model.stats
        let b = pad.model.stats
        assertSame(a, b)
        XCTAssertEqual(a.totalPoints, shared + phoneAdded + padAdded)
        XCTAssertEqual(a.totalSessions, 4)
        XCTAssertEqual(a.history?.count, 4)
        XCTAssertEqual(Set(a.history!.map(\.at)).count, 4)
        XCTAssertEqual(a.history!.map(\.at), a.history!.map(\.at).sorted(by: >), "son turlar tarih sırasıyla")
        // Toplam çalışma süresi: iki cihazın eklediği süreler toplanır
        XCTAssertEqual(a.studySeconds, phoneSec + padSec - 0)
        // Günlük soru ve doğru sayıları turlardan: 4 tur × 10 soru
        XCTAssertEqual(a.dailyQuestions.values.reduce(0, +), 40)
        XCTAssertEqual(a.dailyAccuracy?.values.reduce(0) { $0 + $1.correct }, 10 + 5 + 7 + 9)
    }

    /// Var olan hesaba, ilerlemesi olan bir Misafir telefonla giriş: telefondaki silinir, yalnız hesaptaki gelir
    /// (Ceren, 29 Kasım: birleştirilmez)
    func testGuestProgressDiscardedOnExistingAccountSignIn() async {
        let pad = Device("pad", clock: clock)
        var server: SyncDocument?
        pad.playRound(correct: 10)
        pad.sync(&server)
        let phone = Device("phone", clock: clock)
        phone.playRound(correct: 6)
        phone.model.persistence.saveDaily(DailyRecord(date: "2026-11-18", correct: 1, sec: 9, marks: "🟥"))
        phone.model.discardGuestProgress()
        phone.sync(&server)
        assertSame(phone.model.stats, pad.model.stats)
        XCTAssertEqual(phone.model.stats.history?.count, 1)
        XCTAssertNil(phone.model.persistence.loadDaily()["2026-11-18"])
        pad.sync(&server)
        XCTAssertEqual(pad.model.stats.totalSessions, 1)
    }

    /// Ayarlar alan alan: en son değiştirilen kazanır; farklı alanlardaki değişiklikler birlikte kalır
    func testSettingsLastWriteWins() async {
        let phone = Device("phone", clock: clock)
        let pad = Device("pad", clock: clock)
        var server: SyncDocument?
        phone.sync(&server)
        pad.sync(&server)

        phone.change { $0.name = "Telefon" }
        pad.tick(3)
        pad.change { $0.name = "iPad"; $0.dailyGoal = 30 }
        phone.change { $0.clef = .bass }
        // Hatırlatma cihaza özgü: eşitlenmez
        pad.change { $0.reminder = true; $0.reminderHour = 7 }

        phone.sync(&server)
        pad.sync(&server)
        phone.sync(&server)
        for d in [phone, pad] {
            XCTAssertEqual(d.model.settings.name, "iPad", "sonra değiştirilen")
            XCTAssertEqual(d.model.settings.dailyGoal, 30)
            XCTAssertEqual(d.model.settings.clef, .bass)
        }
        XCTAssertFalse(phone.model.settings.reminder)
        XCTAssertTrue(pad.model.settings.reminder)
        XCTAssertFalse(Sync.settingsKeys.contains("reminder"))
        XCTAssertFalse(Sync.settingsKeys.contains("onboarded"))
        XCTAssertFalse(Sync.settingsKeys.contains("coachDone"))
    }

    /// İkinci cihaz var olan hesaba girer, ayarları damgasız (0): hesaptakiler gelir, iPad'in varsayılanları hesabı ezmez
    func testSignInDeviceTakesAccountSettings() async {
        let phone = Device("phone", clock: clock)
        phone.model.settings.name = "Ada"
        phone.model.settings.dailyGoal = 30
        phone.model.themeMode = .light
        var server: SyncDocument?
        phone.sync(&server)  // damgalar 0 (tanıtımda seçilen ayarlar)
        let pad = Device("pad", clock: clock)
        Sync.noteChanges(&pad.state, settings: pad.model.settings, theme: pad.model.themeMode, now: 0)
        pad.sync(&server)
        phone.sync(&server)
        for d in [phone, pad] {
            XCTAssertEqual(d.model.settings.name, "Ada")
            XCTAssertEqual(d.model.settings.dailyGoal, 30)
            XCTAssertEqual(d.model.themeMode, .light)
        }
    }

    /// Tanınmayan yeni belge biçimi okunmaz (üzerine yazılmaz)
    func testUnknownFormatNotOverwritten() async throws {
        XCTAssertNil(AccountAPI.syncResponse(try JSON.parse(#"{"version":3,"doc":{"format":2}}"#)))
        XCTAssertNotNil(AccountAPI.syncResponse(try JSON.parse(#"{"version":3,"doc":{"format":1}}"#)))
    }

    /// Tema: son değiştirilen
    func testTheme() async {
        let phone = Device("phone", clock: clock)
        let pad = Device("pad", clock: clock)
        var server: SyncDocument?
        phone.sync(&server)
        pad.sync(&server)
        pad.tick()
        pad.model.themeMode = .light
        Sync.noteThemeChange(&pad.state, now: pad.nowMs)
        pad.sync(&server)
        phone.sync(&server)
        XCTAssertEqual(phone.model.themeMode, .light)
    }

    /// İlk açılış tarihi: en eskisi
    func testJoinedAtKeepsEarliest() async {
        let phone = Device("phone", clock: clock, day: 10)
        let pad = Device("pad", clock: clock, day: 18)
        var server: SyncDocument?
        pad.sync(&server)
        phone.sync(&server)
        pad.sync(&server)
        XCTAssertEqual(pad.model.settings.joinedAt, "2026-11-10")
        XCTAssertEqual(phone.model.settings.joinedAt, "2026-11-10")
    }

    /// Seri ve yıldızlarda en iyisi: seri en son oynanan cihazınki (aynı günse uzunu), yıldız konu konu en yükseği
    func testStreakAndStarsBest() async {
        var a = Sync.emptyStats
        a.streak = 9
        a.lastPlayDate = "Mon Nov 16 2026"
        a.bestStars = OrderedMap([("treble", 3), ("bass", 1)])
        var b = Sync.emptyStats
        b.streak = 2
        b.lastPlayDate = "Wed Nov 18 2026"
        b.bestStars = OrderedMap([("bass", 2), ("rhythm", 1)])
        let c = Sync.combine([a, b])
        XCTAssertEqual(c.streak, 2)
        XCTAssertEqual(c.lastPlayDate, "Wed Nov 18 2026")
        XCTAssertEqual(c.bestStars, OrderedMap([("treble", 3), ("bass", 2), ("rhythm", 1)]))
        var d = b
        d.streak = 5
        XCTAssertEqual(Sync.combine([b, d]).streak, 5)
    }

    /// Son turlar en çok 100
    func testHistoryCap() async {
        var a = Sync.emptyStats
        a.history = (0..<80).map { RoundRecord(at: $0 * 2, label: "A", correct: 1, total: 1, sec: 1) }
        var b = Sync.emptyStats
        b.history = (0..<80).map { RoundRecord(at: $0 * 2 + 1, label: "B", correct: 1, total: 1, sec: 1) }
        let c = Sync.combine([a, b])
        XCTAssertEqual(c.history?.count, 100)
        XCTAssertEqual(c.history?.first?.at, 159)
    }

    /// İlerlemeyi sıfırla (hesaplı): hesaptaki ilerleme de sıfırlanır, diğer cihaz bir sonraki eşitlemede sıfırlanır
    func testResetPropagates() async {
        let phone = Device("phone", clock: clock)
        let pad = Device("pad", clock: clock)
        var server: SyncDocument?
        phone.playRound(correct: 10)
        phone.sync(&server)
        pad.playRound(correct: 4)
        pad.sync(&server)
        phone.sync(&server)
        XCTAssertGreaterThan(phone.model.stats.totalPoints, 0)

        phone.model.resetProgress()
        phone.state.epoch += 1
        phone.state.baseline = Sync.emptyStats
        phone.sync(&server)
        XCTAssertEqual(server?.epoch, 1)
        XCTAssertEqual(phone.model.stats.totalPoints, 0)

        pad.sync(&server)
        XCTAssertEqual(pad.model.stats.totalPoints, 0)
        XCTAssertEqual(pad.model.stats.history, [])
        pad.playRound(correct: 3)
        pad.sync(&server)
        phone.sync(&server)
        XCTAssertEqual(phone.model.stats.totalPoints, 30)
    }

    /// Günün meydan okuması: her gün için ilk oynanan (hesaptaki) kalır
    func testDailyFirstPlayedKept() async {
        let phone = Device("phone", clock: clock)
        let pad = Device("pad", clock: clock)
        phone.model.persistence.saveDaily(DailyRecord(date: "2026-11-18", correct: 7, sec: 40, marks: "🟩"))
        pad.model.persistence.saveDaily(DailyRecord(date: "2026-11-18", correct: 10, sec: 30, marks: "🟥"))
        pad.model.persistence.saveDaily(DailyRecord(date: "2026-11-17", correct: 5, sec: 50, marks: "🟦"))
        var server: SyncDocument?
        phone.sync(&server)
        pad.sync(&server)
        phone.sync(&server)
        for d in [phone, pad] {
            let daily = d.model.persistence.loadDaily()
            XCTAssertEqual(daily["2026-11-18"]?.correct, 7)
            XCTAssertEqual(daily["2026-11-17"]?.correct, 5)
        }
    }

    /// Eşitlenen veri yazılırken değişiklik bildirilmez; kullanıcı değiştirince bildirilir
    func testChangeNotifications() async {
        let d = Device("phone", clock: clock)
        var got: [AppModel.Change] = []
        d.model.onChange = { got.append($0) }
        d.model.settings.name = "X"
        d.model.themeMode = .dark
        XCTAssertEqual(got.count, 2)
        var server: SyncDocument?
        d.sync(&server)
        XCTAssertEqual(got.count, 2)
        d.model.resetProgress()
        XCTAssertEqual(got.last.map { "\($0)" }, "reset")
    }

    /// Çıkış: bütün kayıtlar silinir, tanıtım baştan
    func testWipeForSignOut() async {
        let d = Device("phone", clock: clock)
        d.playRound(correct: 10)
        d.model.settings.onboarded = true
        d.model.persistence.save(d.state)
        d.model.persistence.save(AccountRecord(provider: .apple, appleUser: "001"))
        d.model.wipeForSignOut()
        XCTAssertEqual(d.model.stats.totalPoints, 0)
        XCTAssertTrue(d.model.showOnboarding)
        XCTAssertFalse(d.model.settings.onboarded)
        XCTAssertNil(d.model.persistence.loadSyncState())
        XCTAssertNil(d.model.persistence.loadAccount())
        XCTAssertEqual(d.model.persistence.loadStats().totalPoints, 0)
    }

    /// Belge ve kayıtlar JSON'a yazılıp aynen okunur
    func testJSONRoundTrip() async throws {
        let phone = Device("phone", clock: clock)
        phone.change { $0.name = "Ada" }
        phone.playRound(correct: 9)
        phone.model.persistence.saveDaily(DailyRecord(date: "2026-11-18", correct: 7, sec: 40, marks: "🟩"))
        var server: SyncDocument?
        phone.sync(&server)
        let doc = try XCTUnwrap(server)
        XCTAssertEqual(SyncDocument(json: try JSON.parse(doc.json.serialized)), doc)
        XCTAssertEqual(SyncState(json: try JSON.parse(phone.state.json.serialized)), phone.state)
        let acc = AccountRecord(provider: .google)
        XCTAssertEqual(AccountRecord(json: try JSON.parse(acc.json.serialized)), acc)
        // Buluta giden belgede doğum yılı, e-posta, Apple/Google adı yok
        let text = doc.json.serialized
        for word in ["birth", "email", "year", "givenName"] { XCTAssertFalse(text.contains(word), word) }
    }

    /// Yaş: yalnız yıl; 13 yaşında olduğu kesin değilse hesap açılmaz
    func testAge() async {
        XCTAssertFalse(AccountAge.isOldEnough(birthYear: 2014, currentYear: 2026))
        XCTAssertFalse(AccountAge.isOldEnough(birthYear: 2013, currentYear: 2026), "12 ya da 13: temkinli")
        XCTAssertTrue(AccountAge.isOldEnough(birthYear: 2012, currentYear: 2026))
        XCTAssertTrue(AccountAge.isOldEnough(birthYear: 1980, currentYear: 2026))
        let years = AccountAge.years(currentYear: 2026)
        XCTAssertEqual(years.first, 2026)
        XCTAssertEqual(years.last, 1926)
        XCTAssertEqual(AccountText.yearLabel(2012), "Doğum yılın, 2012")
    }

    /// Google: istemci kimliğinden dönüş adresi, giriş adresi (openid profile ve Drive'ın gizli klasörü, PKCE; e-posta yok), dönüşte kod ve state kontrolü
    func testGoogleURLs() async throws {
        let id = "123-abc.apps.googleusercontent.com"
        let r = AccountConfig.googleRedirect(clientId: id)
        XCTAssertEqual(r.scheme, "com.googleusercontent.apps.123-abc")
        XCTAssertEqual(r.uri, "com.googleusercontent.apps.123-abc:/oauth2redirect")
        let url = try XCTUnwrap(AccountConfig.googleAuthURL(clientId: id, challenge: "CH", state: "ST"))
        let q = Dictionary(uniqueKeysWithValues: URLComponents(url: url, resolvingAgainstBaseURL: false)!.queryItems!.map { ($0.name, $0.value!) })
        XCTAssertEqual(url.host, "accounts.google.com")
        XCTAssertEqual(q["scope"], "openid profile https://www.googleapis.com/auth/drive.appdata")
        XCTAssertEqual(q["code_challenge"], "CH")
        XCTAssertEqual(q["code_challenge_method"], "S256")
        XCTAssertEqual(q["redirect_uri"], r.uri)
        let back = URL(string: r.uri + "?state=ST&code=4%2Fabc")!
        XCTAssertEqual(AccountConfig.googleCode(from: back, state: "ST"), "4/abc")
        XCTAssertNil(AccountConfig.googleCode(from: back, state: "OTHER"))
    }

    /// Eski sunucunun yanıtı (geçiş)
    func testAPIResponses() async throws {
        let empty = try XCTUnwrap(AccountAPI.syncResponse(try JSON.parse(#"{"version":0,"doc":null}"#)))
        XCTAssertEqual(empty.version, 0)
        XCTAssertNil(empty.doc)
        XCTAssertTrue(AccountConfig.enabled)
        XCTAssertEqual(AccountConfig.serverBase, "https://solvato.solfado.workers.dev")
    }

    /// Apple/Google adından öneri: ilk ad, kırpılmış, en çok 24 harf
    func testNameSuggestion() async {
        XCTAssertEqual(AccountName.suggestion(" Ada \n"), "Ada")
        XCTAssertNil(AccountName.suggestion(nil))
        XCTAssertNil(AccountName.suggestion("   "))
        XCTAssertEqual(AccountName.suggestion(String(repeating: "a", count: 30))?.count, 24)
    }

    func testTexts() async {
        XCTAssertEqual(AccountText.signedIn(.apple), "Apple ile giriş yapıldı")
        XCTAssertEqual(AccountText.statusLine(.google, .synced), "Google ile giriş yapıldı · Az önce eşitlendi")
        XCTAssertEqual(AccountText.welcomeTitle, "Solfado'ya hoş geldin")
        XCTAssertEqual(AccountText.guestNote, "Girişsiz başlarsın; ilerlemen bu cihazda tutulur.")
        XCTAssertTrue(AccountText.offline.contains("Ayarlar'dan"))
        XCTAssertTrue(AccountText.privacyNote.contains("E-posta adresin ve doğum yılın saklanmaz"))
        XCTAssertEqual(AccountText.storage(.google), "İlerlemen Google hesabında saklanır.")
        XCTAssertEqual(AccountText.storage(.apple), "İlerlemen iCloud'unda saklanır.")
        XCTAssertEqual(AccountText.statusLine(.google, .full), "Google ile giriş yapıldı")
        let t = epochMs(clock.date(year: 2026, month: 12, day: 26).addingTimeInterval(9 * 3600 + 300))
        XCTAssertEqual(AccountText.problem(.offline, lastSyncAt: t, clock: clock), "Son eşitleme: 26 Aralık 09.05")
        XCTAssertNil(AccountText.problem(.offline, lastSyncAt: 0, clock: clock))
        // Google izni bekleyen eski hesap: "saklanır" ve "Çevrimdışı" denmez
        XCTAssertNil(AccountText.storage(.google, .needsMove))
        XCTAssertEqual(AccountText.statusLine(.google, .needsMove), "Google ile giriş yapıldı")
        XCTAssertTrue(AccountText.problem(.needsMove, lastSyncAt: t, clock: clock)!.contains("izin ver"))
        XCTAssertTrue(AccountText.signOutBlocked(.needsMove).contains("izin ver"))
        XCTAssertNil(AccountText.problem(.synced, lastSyncAt: t, clock: clock))
        XCTAssertEqual(
            AccountText.problem(.full, lastSyncAt: t, clock: clock), "Google Drive'ında yer yok, ilerlemen yalnız bu cihazda.")
        XCTAssertTrue(AccountText.problem(.iCloudOff, lastSyncAt: 0, clock: clock)!.hasPrefix("iCloud kapalı: ilerlemen yalnız bu cihazda."))
        XCTAssertTrue(AccountText.problem(.iCloudOff, lastSyncAt: 0, clock: clock)!.contains("cihazının Ayarlar uygulamasında"), "Solfado'nun Ayarlar'ı sanılmasın")
        XCTAssertTrue(AccountText.driveAskBody.contains("Google Drive kutusu çıkarsa işaretle"), "kutu boş gelir")
        XCTAssertTrue(AccountText.deleteConfirm(.google).hasPrefix("Google hesabındaki Solfado ilerlemen kalıcı olarak silinir."))
        XCTAssertTrue(AccountText.deleteConfirm(.apple).hasPrefix("iCloud'undaki Solfado ilerlemen kalıcı olarak silinir."))
        XCTAssertEqual(AccountText.status(.offline), "Çevrimdışı · bağlanınca eşitlenecek")
        XCTAssertEqual(
            AccountText.resetWarning(signedIn: true),
            "XP, seri ve tüm istatistiklerin silinecek. Bu geri alınamaz. Hesabındaki ilerleme de sıfırlanır.")
        XCTAssertEqual(AccountText.resetWarning(signedIn: false), "XP, seri ve tüm istatistiklerin silinecek. Bu geri alınamaz.")
    }
}
