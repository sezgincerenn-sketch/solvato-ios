// İlerlemenin kullanıcının bulutuyla eşitlenmesi (veri-kullanici-hesabinda.md): iki cihaz aynı anda yazar, hiçbir tur
// kaybolmaz ve iki kez sayılmaz; Drive ve Google istekleri (sahte Google ile), Drive dolu, izin geri alınmış; iCloud
// deposu; eski sunucu hesabından geçişin sınır durumları.
import Foundation
import XCTest

@testable import SolvatoCore

@MainActor
final class CloudSyncTests: XCTestCase {
    private let clock = DayClock(timeZone: TimeZone(identifier: "Europe/Istanbul")!)
    private let nowMs = { 1_800_000_000_000 }

    private func device(_ id: String, xp: Int = 0) -> AppModel {
        let t = clock.date(year: 2026, month: 12, day: 26).addingTimeInterval(36000)
        let c = clock
        let m = AppModel(persistence: Persistence(store: MemoryStore()), random: seededRandom(3), clock: { Now(t, clock: c) })
        m.persistence.save(SyncState(deviceId: id))
        play(m, xp)
        return m
    }
    private func play(_ m: AppModel, _ xp: Int) { m.stats.totalPoints += xp }
    private func xp(_ m: AppModel) -> Int { m.stats.totalPoints }

    /// Bellekte bulut; `beforeWrite` ile okuma ve yazma arasına başka cihaz girer
    private final class Cloud: CloudStore {
        var doc: SyncDocument?
        var rev = 0
        var missingMeansDeleted = true
        var error: CloudError?
        var writes = 0
        var lose = false
        var beforeWrite: (() async -> Void)?
        func read() async throws -> CloudFile {
            CloudFile(doc: doc, id: doc == nil ? nil : "f", revision: doc == nil ? nil : "\(rev)")
        }
        func write(_ d: SyncDocument, over: CloudFile) async throws {
            if let f = beforeWrite {
                beforeWrite = nil
                await f()
            }
            if let error { throw error }
            guard over.revision == (doc == nil ? nil : "\(rev)") else { throw CloudError.conflict }
            writes += 1
            if lose { return }
            doc = d
            rev += 1
        }
        func delete() async throws { doc = nil }
    }

    // MARK: Çakışma
    func testTwoDevicesWriteAtOnce() async throws {
        let cloud = Cloud(), a = device("a", xp: 100), b = device("b", xp: 40)
        cloud.beforeWrite = { try? await CloudSync.sync(cloud, b, now: self.nowMs) }
        try await CloudSync.sync(cloud, a, now: nowMs)
        XCTAssertEqual(xp(a), 140)
        try await CloudSync.sync(cloud, b, now: nowMs)
        XCTAssertEqual(xp(b), 140, "hiçbir tur kaybolmadı")
        let n = cloud.writes
        for m in [a, b, a] { try await CloudSync.sync(cloud, m, now: nowMs) }
        XCTAssertEqual([xp(a), xp(b)], [140, 140], "hiçbiri iki kez sayılmadı")
        XCTAssertEqual(cloud.writes, n, "değişiklik yokken yazılmaz")
    }

    func testGivesUpAfterThreeConflicts() async throws {
        let cloud = Cloud(), a = device("a", xp: 10)
        cloud.error = .conflict
        await assertThrows(.offline) { try await CloudSync.sync(cloud, a, now: self.nowMs) }
        XCTAssertEqual(xp(a), 10)
        XCTAssertNil(cloud.doc)
    }

    /// Yazılırken telefonda biten tur kaybolmaz
    func testRoundFinishedWhileWriting() async throws {
        let cloud = Cloud(), a = device("a", xp: 10)
        cloud.beforeWrite = { self.play(a, 5) }
        try await CloudSync.sync(cloud, a, now: nowMs)
        XCTAssertEqual(xp(a), 15)
        XCTAssertEqual(cloud.doc?.devices["a"]?.totalPoints, 15)
    }

    func testMissingFile() async throws {
        let drive = Cloud(), a = device("a", xp: 10)
        try await CloudSync.sync(drive, a, now: nowMs)
        drive.doc = nil
        await assertThrows(.gone) { try await CloudSync.sync(drive, a, now: self.nowMs) }
        XCTAssertNil(drive.doc, "silinen ilerleme geri yazılmaz")

        // iCloud henüz inmediyse öteki cihazların payı düşmez
        let cloud = Cloud(), b = device("b", xp: 7), c = device("c", xp: 3)
        cloud.missingMeansDeleted = false
        for m in [b, c, b] { try await CloudSync.sync(cloud, m, now: nowMs) }
        cloud.doc = nil
        try await CloudSync.sync(cloud, b, now: nowMs)
        XCTAssertEqual(xp(b), 10)
        XCTAssertEqual(cloud.doc?.devices.count, 2)
    }

    // MARK: iCloud
    private final class Box: KeyValueBox {
        var values: [String: String] = [:]
        func string(_ key: String) -> String? { values[key] }
        func set(_ key: String, _ value: String?) { values[key] = value }
    }

    func testICloudStore() async throws {
        let box = Box(), phone = device("phone", xp: 50), pad = device("pad", xp: 20)
        let store = ICloudStore(box)
        try await CloudSync.sync(store, phone, now: nowMs)
        XCTAssertEqual(Array(box.values.keys), ["solvato_syncDoc"])
        try await CloudSync.sync(store, pad, now: nowMs)
        try await CloudSync.sync(store, phone, now: nowMs)
        XCTAssertEqual([xp(phone), xp(pad)], [70, 70])

        let old = try await store.read()
        try await CloudSync.sync(store, phone, now: nowMs)
        play(phone, 1)
        try await CloudSync.sync(store, phone, now: nowMs)
        await assertThrows(.conflict) { try await store.write(SyncDocument(), over: old) }

        // Silinince öteki cihaz geri yazmaz; aynı kişi yeniden hesap açabilir
        try await store.delete()
        XCTAssertFalse(box.values.values.contains { $0.contains("devices") })
        await assertThrows(.gone) { try await CloudSync.sync(store, pad, now: self.nowMs) }
        let fresh = device("yeni", xp: 5)
        try await CloudSync.sync(store, fresh, now: nowMs)
        XCTAssertEqual(xp(fresh), 5)
    }

    func testNewerFormatNotOverwritten() async throws {
        let box = Box(), a = device("a", xp: 5)
        box.values[ICloudStore.key] = #"{"format":2,"devices":{}}"#
        await assertThrows(.failed) { try await CloudSync.sync(ICloudStore(box), a, now: self.nowMs) }
        XCTAssertEqual(box.values[ICloudStore.key], #"{"format":2,"devices":{}}"#)
    }

    // MARK: Geçiş
    /// Eski sunucuda iki cihazın belgesi: telefon 100 + iPad 40; ikisi de eşitlenmiş
    private func oldAccount() -> (phone: AppModel, pad: AppModel, doc: SyncDocument) {
        let phone = device("phone", xp: 100), pad = device("pad", xp: 40)
        var doc: SyncDocument?
        for m in [phone, pad, phone] {
            let r = Sync.merge(local: m.syncLocal, state: m.syncState!, remote: doc, now: 1)
            m.applySynced(r.local)
            m.persistence.save(r.state)
            doc = r.upload
        }
        return (phone, pad, doc!)
    }

    func testMigrationBothDevices() async throws {
        let (phone, pad, doc) = oldAccount(), cloud = Cloud()
        play(phone, 5)
        play(pad, 3)
        try await CloudSync.migrate(cloud, phone, server: .document(doc), settled: true, now: nowMs)
        XCTAssertEqual(xp(phone), 145)
        // İkinci cihaz: sunucuda hesap kalmamış, gönderilmemiş 3 XP'si var
        try await CloudSync.migrate(cloud, pad, server: .gone, settled: true, now: nowMs)
        XCTAssertEqual(xp(pad), 148)
        try await CloudSync.sync(cloud, phone, now: nowMs)
        XCTAssertEqual(xp(phone), 148)
        // Yarıda kalıp yeniden koşarsa iki kez saymaz
        try await CloudSync.migrate(cloud, phone, server: .document(doc), settled: true, now: nowMs)
        XCTAssertEqual(xp(phone), 148)
    }

    func testMigrationAfterSixtyDays() async throws {
        // Sunucu silinmiş: her iki cihaz da yalnız telefondakiyle geçer
        for first in 0...1 {
            let (phone, pad, _) = oldAccount(), cloud = Cloud()
            play(phone, 5)
            play(pad, 3)
            let order = first == 0 ? [phone, pad] : [pad, phone]
            for m in order { try await CloudSync.migrate(cloud, m, server: .gone, settled: true, now: nowMs) }
            for m in order { try await CloudSync.sync(cloud, m, now: nowMs) }
            XCTAssertEqual([xp(phone), xp(pad)], [148, 148])
        }
    }

    func testMigrationFailures() async throws {
        let (phone, _, doc) = oldAccount(), cloud = Cloud()
        for e in [CloudError.full, .offline, .denied] {
            cloud.error = e
            await assertThrows(e) { try await CloudSync.migrate(cloud, phone, server: .document(doc), settled: true, now: self.nowMs) }
            XCTAssertEqual(xp(phone), 140)
        }
        // Yazıldı sanılıp geri okunamayan belge: başarı sayılmaz, sunucudaki silinmez
        cloud.error = nil
        cloud.lose = true
        await assertThrows(.offline) { try await CloudSync.migrate(cloud, phone, server: .document(doc), settled: true, now: self.nowMs) }
        // iCloud'un inip inmediği belli değilse beklenir
        cloud.lose = false
        await assertThrows(.offline) { try await CloudSync.migrate(cloud, phone, server: .gone, settled: false, now: self.nowMs) }
        XCTAssertNil(cloud.doc)
    }

    func testMigrationSettled() {
        let day = 24 * 3600 * 1000
        XCTAssertTrue(AccountAPI.settled(downloaded: true, movingSince: 0, now: 5))
        XCTAssertFalse(AccountAPI.settled(downloaded: false, movingSince: 0, now: day * 9))
        XCTAssertFalse(AccountAPI.settled(downloaded: false, movingSince: 1000, now: day))
        XCTAssertTrue(AccountAPI.settled(downloaded: false, movingSince: 1000, now: day + 1000))
        XCTAssertEqual(AccountAPI.Path.moved, "/account/moved")
    }

    /// Eski sürümün hesap kaydı "geçiş bekliyor" diye okunur
    func testOldRecordNeedsMove() throws {
        let r = try XCTUnwrap(AccountRecord(json: try JSON.parse(#"{"provider":"apple","appleUser":"001"}"#)))
        XCTAssertFalse(r.cloud)
        XCTAssertTrue(AccountRecord(provider: .google).cloud)
    }

    /// "Şimdi değil" diyene üç gün sonra yeniden sorulur; taşınmış hesaba hiç sorulmaz
    func testAsksMoveAgain() throws {
        let day = 24 * 3600 * 1000
        var r = AccountRecord(provider: .google, cloud: false)
        XCTAssertTrue(r.asksMove(now: day))
        r.moveAskedAt = day
        XCTAssertFalse(r.asksMove(now: day * 4 - 1))
        XCTAssertTrue(r.asksMove(now: day * 4))
        XCTAssertEqual(AccountRecord(json: try JSON.parse(r.json.serialized)), r)
        r.cloud = true
        XCTAssertFalse(r.asksMove(now: day * 9))
    }

    // MARK: Drive (sahte Google)
    private final class FakeGoogle {
        struct File { var id: String, body: Data, created: Int }
        var files: [File] = []
        var log: [CloudRequest] = []
        var valid = "A1"
        var fail: CloudResponse?
        var afterCreate: (() -> Void)?
        private var n = 0
        func add(_ body: Data, created: Int? = nil) -> String {
            n += 1
            files.append(File(id: "dosya\(n)", body: body, created: created ?? n))
            return "dosya\(n)"
        }
        func handle(_ r: CloudRequest) -> CloudResponse {
            log.append(r)
            guard r.headers["Authorization"] == "Bearer " + valid else { return CloudResponse(status: 401) }
            if let fail, r.method != "GET" { return fail }
            let u = URLComponents(string: r.url)!
            let id = u.path.split(separator: "/").last.map(String.init) ?? ""
            let i = files.firstIndex { $0.id == id }
            switch r.method {
            case "GET" where id == "files":
                let a = files.map { f in
                    #"{"id":"\#(f.id)","name":"solfado-ilerleme.json","md5Checksum":"\#(f.body.hashValue)","createdTime":"2026-12-\#(10 + f.created)"}"#
                }
                return CloudResponse(status: 200, body: Data(#"{"files":[\#(a.joined(separator: ","))]}"#.utf8))
            case "GET": return i.map { CloudResponse(status: 200, body: files[$0].body) } ?? CloudResponse(status: 404)
            case "PATCH":
                guard let i else { return CloudResponse(status: 404) }
                files[i].body = r.body!
                return CloudResponse(status: 200, body: Data("{}".utf8))
            case "POST":
                let parts = String(decoding: r.body!, as: UTF8.self).components(separatedBy: "\r\n")
                let new = add(Data(parts[7].utf8))
                afterCreate?()
                afterCreate = nil
                return CloudResponse(status: 200, body: Data(#"{"id":"\#(new)"}"#.utf8))
            case "DELETE":
                guard let i else { return CloudResponse(status: 404) }
                files.remove(at: i)
                return CloudResponse(status: 204)
            default: return CloudResponse(status: 400)
            }
        }
    }
    private final class Tokens: AccessTokens {
        var fresh = 0
        func accessToken(fresh f: Bool) async throws -> String {
            if f { fresh += 1 }
            return f ? "A1" : "eski"
        }
    }
    private func drive(_ g: FakeGoogle) -> (DriveStore, Tokens) {
        let t = Tokens()
        return (DriveStore(http: { g.handle($0) }, tokens: t), t)
    }

    func testDriveRoundTrip() async throws {
        let g = FakeGoogle(), (store, tokens) = drive(g), a = device("a", xp: 10), b = device("b", xp: 4)
        for m in [a, b, a] { try await CloudSync.sync(store, m, now: nowMs) }
        XCTAssertEqual([xp(a), xp(b)], [14, 14])
        XCTAssertEqual(g.files.count, 1)
        XCTAssertGreaterThan(tokens.fresh, 0, "eskiyen belirteç yenilenir")
        XCTAssertTrue(g.log.allSatisfy { $0.url.hasPrefix("https://www.googleapis.com/") })
        let post = try XCTUnwrap(g.log.first { $0.method == "POST" && $0.headers["Authorization"] == "Bearer A1" })
        XCTAssertTrue(String(decoding: post.body!, as: UTF8.self).contains(#"{"name":"solfado-ilerleme.json","parents":["appDataFolder"]}"#))

        // Okuduktan sonra değişen dosyanın üzerine yazılmaz
        let old = try await store.read()
        play(a, 1)
        try await CloudSync.sync(store, a, now: nowMs)
        await assertThrows(.conflict) { try await store.write(SyncDocument(), over: old) }

        try await store.delete()
        XCTAssertTrue(g.files.isEmpty)
        try await store.delete()
    }

    /// İki cihaz aynı anda ilk dosyayı açarsa tek dosyada birleşirler
    func testDriveTwoFirstFiles() async throws {
        let g = FakeGoogle(), (store, _) = drive(g), a = device("a", xp: 10), b = device("b", xp: 4)
        let other = Sync.merge(local: b.syncLocal, state: b.syncState!, remote: nil, now: 1).upload
        g.afterCreate = { _ = g.add(Data(other.json.serialized.utf8), created: 0) }
        try await CloudSync.sync(store, a, now: nowMs)
        XCTAssertEqual(g.files.count, 1)
        XCTAssertEqual(xp(a), 14)
    }

    func testDriveErrors() async throws {
        let g = FakeGoogle(), (store, _) = drive(g), a = device("a", xp: 10)
        func body(_ reason: String) -> CloudResponse {
            CloudResponse(status: 403, body: Data(#"{"error":{"code":403,"errors":[{"reason":"\#(reason)"}]}}"#.utf8))
        }
        for (r, e) in [
            (body("storageQuotaExceeded"), CloudError.full), (body("insufficientPermissions"), .denied), (body("userRateLimitExceeded"), .offline),
            (body("accessNotConfigured"), .failed), (CloudResponse(status: 503), .offline), (CloudResponse(status: 401), .denied),
        ] {
            g.fail = r
            await assertThrows(e) { try await CloudSync.sync(store, a, now: self.nowMs) }
            XCTAssertEqual(xp(a), 10, "ilerleme telefonda kalır")
        }
        // Yer açılınca kendiliğinden sürer
        g.fail = nil
        try await CloudSync.sync(store, a, now: nowMs)
        XCTAssertEqual(g.files.count, 1)
    }

    // MARK: Google oturumu
    private func jwt(_ json: String) -> String {
        let p = Data(json.utf8).base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return "e30.\(p).imza"
    }

    func testGoogleExchange() async throws {
        var sent: CloudRequest?
        var scope = "openid \(DriveStore.scope)"
        let http: CloudHTTP = { [jwt] r in
            sent = r
            return CloudResponse(
                status: 200,
                body: Data(#"{"access_token":"A","refresh_token":"R","expires_in":3600,"scope":"\#(scope)","id_token":"\#(jwt(#"{"given_name":" Ayşe "}"#))"}"#.utf8))
        }
        let t = try await GoogleSession.exchange(clientId: "id", code: "4/a b", verifier: "V", redirectUri: "x:/y", http: http)
        XCTAssertEqual(t, GoogleTokens(access: "A", refresh: "R", expiresIn: 3600, drive: true, givenName: "Ayşe"))
        XCTAssertEqual(sent?.url, "https://oauth2.googleapis.com/token")
        XCTAssertEqual(
            String(decoding: sent!.body!, as: UTF8.self),
            "client_id=id&code=4%2Fa%20b&code_verifier=V&grant_type=authorization_code&redirect_uri=x%3A%2Fy")
        // Kullanıcı Drive satırının işaretini kaldırdı
        scope = "openid"
        let denied = try await GoogleSession.exchange(clientId: "id", code: "c", verifier: "V", redirectUri: "x:/y", http: http)
        XCTAssertFalse(denied.drive)
    }

    func testGoogleRefreshAndRevoke() async throws {
        var log: [String] = []
        var reply = CloudResponse(status: 200, body: Data(#"{"access_token":"A2","expires_in":3600}"#.utf8))
        var now = Date(timeIntervalSince1970: 0)
        let s = GoogleSession(
            clientId: "id", tokens: GoogleTokens(access: "A1", refresh: "R", expiresIn: 3600, drive: true),
            http: { r in
                log.append(r.url)
                return reply
            }, now: { now })
        var t = try await s.accessToken(fresh: false)
        XCTAssertEqual(t, "A1")
        now += 3590
        t = try await s.accessToken(fresh: false)
        XCTAssertEqual(t, "A2", "süresi dolmadan yenilenir")
        t = try await s.accessToken(fresh: false)
        XCTAssertEqual(log.count, 1)
        try await s.revoke()
        XCTAssertEqual(log.last, "https://oauth2.googleapis.com/revoke")
        reply = CloudResponse(status: 400, body: Data(#"{"error":"invalid_grant"}"#.utf8))
        await assertThrows(.denied) { _ = try await s.accessToken(fresh: true) }
        reply = CloudResponse(status: 503)
        await assertThrows(.offline) { _ = try await s.accessToken(fresh: true) }
        await assertThrows(.offline) { try await s.revoke() }
    }

    private func assertThrows(_ e: CloudError, line: UInt = #line, _ f: () async throws -> Void) async {
        do {
            try await f()
            XCTFail("hata beklenirdi: \(e)", line: line)
        } catch { XCTAssertEqual(error as? CloudError, e, line: line) }
    }
}
