// Hesap servisi (docs/ozellikler/hesap.md, veri-kullanici-hesabinda.md): giriş, çıkış, silme, eşitleme ve eski sunucu
// hesabından geçiş. İlerleme kullanıcının kendi Google Drive'ında ya da iCloud'unda. Kurallar SolvatoCore'da (Sync,
// CloudSync, AccountText); burası yalnız akışı yürütür. AppRoot kurar, ekranlar ortamdan okur. Eşitleme: açılışta, tur ya da
// ders bitince, ayar değişince (kısa beklemeyle), arka plana geçerken ve iCloud'da başka cihaz yazınca. Hata kullanıcıyı
// durdurmaz; Ayarlar › Hesap'ta küçük not görünür.
import Foundation
import Observation
import SolvatoCore

@MainActor @Observable
final class AccountService {
    /// Giriş akışının sonucu (giriş sayfası buna göre ilerler)
    enum Outcome: Equatable {
        /// Var olan hesaba girildi (bulutta Solfado ilerlemesi var)
        case signedIn
        /// Yeni hesap açıldı
        case created
        /// Bulutta ilerleme yok: yaş sorulur, sonra `create`
        case needsAge(Pending)
        /// Google'da Drive izni verilmedi
        case driveDenied
        case cancelled
        case offline
        case failed
    }

    /// Yaş sorusu beklerken: giriş bilgisi (yalnız bellekte) ve Apple/Google'ın verdiği ilk ad (öneri)
    struct Pending: Equatable {
        let record: AccountRecord
        let google: GoogleTokens?
        let name: String?
    }

    private(set) var record: AccountRecord?
    private(set) var status = SyncStatus.synced
    /// Giriş sırasında Apple / Google penceresi ya da bulut bekleniyor
    private(set) var busy = false
    /// Eski sürümden gelen Google hesabı: ilerlemenin taşınması için izin sorulacak (AppRoot gösterir)
    var askMove = false
    /// Kısa bildirim ("İlerlemen hesabına eklendi.")
    let toast = ToastModel()
    /// Yeni hesap açılınca Apple/Google'dan gelen ilk ad: tanıtımdaki "Adın" kutusuna bir kez önerilir (yalnız bellekte)
    @ObservationIgnored private var suggestedName: String?

    /// Öneriyi al ve unut
    func takeSuggestedName() -> String? {
        defer { suggestedName = nil }
        return suggestedName
    }

    var isSignedIn: Bool { record != nil }
    var enabled: Bool { AccountConfig.enabled }
    /// Ayarlar › Hesap'taki küçük not (eşitleme sürmüyorsa)
    var problem: String? {
        AccountText.problem(status, lastSyncAt: persistence?.loadSyncState()?.lastSyncAt ?? 0, clock: model?.now.clock ?? DayClock())
    }

    @ObservationIgnored private var model: AppModel?
    /// Hesap sayfasındaki Gizlilik penceresi için
    var appModel: AppModel? { model }
    @ObservationIgnored private var debounce: Task<Void, Never>?
    /// Eşitleme koşuyor / koşarken yeni istek geldi
    @ObservationIgnored private var syncing = false
    @ObservationIgnored private var again = false
    @ObservationIgnored private let apple = AppleSignIn()
    @ObservationIgnored private let google = GoogleSignIn()
    @ObservationIgnored private let iCloud = ICloudBox()
    @ObservationIgnored private var googleSession: GoogleSession?
    @ObservationIgnored private var triedFinish = false

    private var persistence: Persistence? { model?.persistence }

    /// Uygulama açıldı: kayıt okunur; hesaplıysa Apple kimliği iptal edilmiş mi bakılır, sonra eşitlenir
    func attach(_ m: AppModel) {
        guard model == nil, enabled else { return }
        model = m
        record = m.persistence.loadAccount()
        m.onChange = { [weak self] c in self?.changed(c) }
        iCloud.onChange = { [weak self] in
            guard self?.record?.provider == .apple else { return }
            Task { await self?.sync() }
        }
        guard let r = record else { return }
        Task {
            if r.provider == .apple, !r.appleUser.isEmpty, await AppleSignIn.isRevoked(user: r.appleUser) {
                endSession(wipe: false, keepSync: true)
                return
            }
            await sync()
        }
    }

    // MARK: Bulut
    /// Girişli hesabın deposu; Google'da belirteç yoksa nil
    private func store() -> CloudStore? {
        guard let record else { return nil }
        if record.provider == .apple {
            iCloud.start()
            return ICloudStore(iCloud)
        }
        if googleSession == nil, let id = AccountConfig.googleClientId, let refresh = SessionKeychain.google.read() {
            googleSession = GoogleSession(clientId: id, refresh: refresh, http: CloudNetwork.send)
        }
        return googleSession.map { DriveStore(http: CloudNetwork.send, tokens: $0) }
    }

    /// Google penceresi ve kodun belirtece çevrilmesi (cihazdan doğrudan Google'a)
    private func googleTokens() async throws -> GoogleTokens {
        guard let id = AccountConfig.googleClientId else { throw CloudError.failed }
        let c = try await google.run(clientId: id)
        return try await GoogleSession.exchange(
            clientId: id, code: c.code, verifier: c.verifier, redirectUri: c.redirectUri, http: CloudNetwork.send)
    }

    private func keep(_ t: GoogleTokens) {
        guard let id = AccountConfig.googleClientId else { return }
        SessionKeychain.google.write(t.refresh)
        googleSession = GoogleSession(clientId: id, tokens: t, http: CloudNetwork.send)
    }

    // MARK: Giriş
    func signIn(_ p: AccountProvider) async -> Outcome {
        guard model != nil, !busy else { return .failed }
        busy = true
        defer { busy = false }
        do {
            let pending: Pending
            let cloud: CloudStore
            switch p {
            case .apple:
                let c = try await apple.run()
                await iCloud.arrive()
                cloud = ICloudStore(iCloud)
                pending = Pending(
                    record: AccountRecord(provider: .apple, appleUser: c.user), google: nil, name: AccountName.suggestion(c.givenName))
            case .google:
                let t = try await googleTokens()
                guard t.drive, let id = AccountConfig.googleClientId else { return .driveDenied }
                cloud = DriveStore(http: CloudNetwork.send, tokens: GoogleSession(clientId: id, tokens: t, http: CloudNetwork.send))
                pending = Pending(record: AccountRecord(provider: .google), google: t, name: t.givenName)
            }
            guard try await cloud.read().doc != nil else { return .needsAge(pending) }
            await begin(pending, existing: true)
            return .signedIn
        } catch {
            return Self.outcome(error)
        }
    }

    /// Yaş sorusu geçti: hesap açılır (doğum yılı hiçbir yere yazılmaz)
    func create(_ pending: Pending) async -> Outcome {
        guard model != nil, !busy else { return .failed }
        busy = true
        defer { busy = false }
        suggestedName = pending.name
        await begin(pending, existing: false)
        return .created
    }

    private static func outcome(_ e: Error) -> Outcome {
        switch e {
        case AccountError.cancelled, CloudError.cancelled: .cancelled
        case AccountError.offline, CloudError.offline: .offline
        case CloudError.denied: .driveDenied
        default: .failed
        }
    }

    /// Hesaba girildi. Yeni hesap: telefondaki ilerleme hesaba taşınır. Var olan hesap: telefondaki Misafir ilerlemesi
    /// silinir, hesaptaki gelir (Ceren, 29 Kasım: birleştirilmez; ortak cihazda başkasının turları karışmasın).
    private func begin(_ p: Pending, existing: Bool) async {
        guard let model else { return }
        if let t = p.google { keep(t) }
        model.track(.account(existing ? .signin : .created))
        record = p.record
        model.persistence.save(p.record)
        // Oturum kendiliğinden kapanmıştı (izin iptali) ve aynı hesaba dönülüyor: cihaz kimliği ve taban korunur, yoksa
        // telefondaki toplam yeni bir cihaz payı sayılıp ikinci kez eklenirdi
        if !existing || model.persistence.loadSyncState() == nil {
            var st = SyncState(deviceId: UUID().uuidString)
            Sync.noteChanges(&st, settings: model.settings, theme: model.themeMode, now: Self.nowMs)
            // Telefondaki ayarlar hesaptakinden eski sayılır (var olan hesabın ayarları gelir)
            if existing {
                for k in st.settingsAt.keys { st.settingsAt[k] = 0 }
                model.discardGuestProgress()
            }
            model.persistence.save(st)
            model.persistence.save(SyncDocument?.none)
        }
        await sync()
    }

    // MARK: Çıkış ve silme
    /// Ayarlar › Çıkış yap: önce son değişiklikler gönderilir, sonra telefon boşalır ve tanıtım baştan başlar.
    /// Gönderilemeyen ilerleme varsa çıkış yapılmaz ve nedeni döner: "hesabındaki ilerleme korunur" sözü tutulsun.
    func signOut() async -> String? {
        await sync()
        guard isSignedIn else { return nil }
        guard status == .synced, record?.cloud == true, !(persistence?.loadSyncState()?.pending ?? false) else {
            return AccountText.signOutBlocked(status)
        }
        model?.track(.account(.signout))
        endSession(wipe: true)
        return nil
    }

    /// Ayarlar › Hesabı sil: buluttaki ilerleme (varsa eski sunucudaki de) silinir, Google izni geri alınır, telefon boşalır
    /// ve karşılamaya döner. Olmadıysa nedeni döner.
    func deleteAccount() async -> String? {
        guard let record, !busy else { return AccountText.deleteFailed }
        busy = true
        defer { busy = false }
        // Süren eşitleme biter: silinen belge geri yazılmasın
        while syncing { try? await Task.sleep(for: .milliseconds(100)) }
        syncing = true
        defer { syncing = false }
        debounce?.cancel()
        let synced = record.cloud && (persistence?.loadSyncState()?.lastSyncAt ?? 0) > 0
        if record.provider == .apple, iCloud.isOff, synced { return AccountText.deleteICloudOff }
        do {
            try await deleteServerCopy(AccountAPI.Path.account)
            if let store = store() {
                do {
                    try await store.delete()
                    try await googleSession?.revoke()
                } catch CloudError.denied {
                    // İzin zaten kaldırılmış: Google ilerlemeyi de sildi
                }
            }
        } catch {
            return AccountText.deleteFailed
        }
        model?.track(.account(.deleted))
        endSession(wipe: true)
        return nil
    }

    /// Oturum biter. `wipe`: telefondaki bütün kayıtlar silinir (çıkış, silme); değilse ilerleme Misafir olarak kalır.
    /// `keepSync`: eşitleme kaydı (cihaz kimliği, taban) aynı hesaba dönüş için saklanır.
    private func endSession(wipe: Bool, keepSync: Bool = false) {
        debounce?.cancel()
        SessionKeychain.server.write(nil)
        SessionKeychain.google.write(nil)
        googleSession = nil
        record = nil
        status = .synced
        askMove = false
        if wipe {
            model?.wipeForSignOut()
        } else {
            if !keepSync {
                persistence?.save(SyncState?.none)
                persistence?.save(SyncDocument?.none)
            }
            persistence?.save(AccountRecord?.none)
        }
    }

    // MARK: Eşitleme
    private static var nowMs: Int { epochMs(Date()) }

    /// Telefondaki veri değişti: değişiklik damgalanır, kısa bir beklemeden sonra eşitlenir
    private func changed(_ c: AppModel.Change) {
        guard isSignedIn, let model, var st = persistence?.loadSyncState() else { return }
        switch c {
        case .settings: Sync.noteChanges(&st, settings: model.settings, theme: model.themeMode, now: Self.nowMs)
        case .theme: Sync.noteThemeChange(&st, now: Self.nowMs)
        case .stats: st.pending = true
        case .reset:
            // İlerlemeyi sıfırla: hesaptaki ilerleme de (yeni dönem)
            st.epoch += 1
            st.baseline = Sync.emptyStats
            st.pending = true
        }
        persistence?.save(st)
        debounce?.cancel()
        let wait: Duration = c == .stats || c == .reset ? .milliseconds(300) : .seconds(2)
        debounce = Task { [weak self] in
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled else { return }
            await self?.sync()
        }
    }

    /// Arka plana geçerken bekleyen değişiklik hemen gönderilir
    func flush() {
        guard isSignedIn, persistence?.loadSyncState()?.pending ?? false else { return }
        debounce?.cancel()
        Task { await sync() }
    }

    /// Buluttaki belgeyi al, birleştir, telefona yaz, gönder. Aynı anda tek eşitleme koşar; koşarken yeni istek gelirse
    /// bittiğinde bir tur daha yapılır.
    func sync() async {
        if syncing {
            again = true
            while syncing { try? await Task.sleep(for: .milliseconds(100)) }
            return
        }
        syncing = true
        defer { syncing = false }
        repeat {
            again = false
            await runSync()
        } while again && isSignedIn
    }

    private func runSync() async {
        guard let model, let record else { return }
        do {
            if record.cloud {
                guard let store = store() else { throw CloudError.denied }
                try await CloudSync.sync(store, model) { Self.nowMs }
                status = record.provider == .apple && iCloud.isOff ? .iCloudOff : .synced
                // Geçişten kalan sunucu kaydı (varsa) silinir; olmazsa sonraki açılışta yeniden denenir
                await finishMove()
            } else {
                try await move(record, model)
            }
        } catch CloudError.gone {
            // İlerleme başka cihazdan silinmiş: telefon Misafir olarak kalır, geri yazılmaz
            endSession(wipe: false)
        } catch CloudError.denied {
            // Google izni geri alınmış: aynı hesaba dönülürse cihaz payı korunur
            endSession(wipe: false, keepSync: true)
        } catch CloudError.full {
            status = .full
        } catch CloudError.cancelled {
            // Oturum bu arada kapandı
        } catch {
            status = .offline
        }
    }

    // MARK: Eski sunucu hesabından geçiş (60 gün)
    /// Sunucudaki belge bir kez okunur, buluta yazılıp doğrulanır, sonra sunucudaki hesap silinir. Yarıda kalırsa sonraki
    /// açılışta yeniden denenir; hiçbir adımda telefondaki ilerleme silinmez.
    private func move(_ old: AccountRecord, _ model: AppModel) async throws {
        var r = old
        if r.movingSince == 0 {
            r.movingSince = Self.nowMs
            record = r
            model.persistence.save(r)
        }
        // iCloud kapalıysa sunucudaki hesap silinmez, ilerleme telefonda kalır
        if r.provider == .apple, iCloud.isOff {
            status = .iCloudOff
            return
        }
        guard let store = store() else {
            // Google: Drive izni sorulur (turun ortasında ve "Şimdi değil"den sonraki günlerde değil)
            status = .needsMove
            if !model.nav.current.isFullScreen, r.asksMove(now: Self.nowMs) { askMove = true }
            return
        }
        let copy = try await serverCopy()
        let settled = r.provider == .google || AccountAPI.settled(downloaded: iCloud.downloaded, movingSince: r.movingSince, now: Self.nowMs)
        try await CloudSync.migrate(store, model, server: copy, settled: settled) { Self.nowMs }
        r.cloud = true
        record = r
        model.persistence.save(r)
        status = .synced
        if copy == .gone { SessionKeychain.server.write(nil) }
        await finishMove()
    }

    /// İlerleme buluta geçti: sunucudaki eski kayıt silinir (açılış başına bir deneme)
    private func finishMove() async {
        guard !triedFinish else { return }
        triedFinish = true
        try? await deleteServerCopy(AccountAPI.Path.moved)
    }

    /// "Devam et" → Google penceresi. İzin verilmezse "Şimdi değil" gibi: hesap açık, ilerleme telefonda kalır.
    func allowMove() async {
        askMove = false
        guard !busy, record?.cloud == false else { return }
        busy = true
        defer { busy = false }
        do {
            let t = try await googleTokens()
            guard t.drive else { throw CloudError.denied }
            keep(t)
            await sync()
        } catch AccountError.cancelled {
            postponeMove()
        } catch CloudError.denied {
            postponeMove()
        } catch {
            // Bağlantı sorunu: sonraki açılışta yeniden sorulur
        }
    }

    /// "Şimdi değil": hesap açık kalır, ilerleme telefonda durur, birkaç gün sonra yeniden sorulur (AccountRecord.asksMove)
    func postponeMove() {
        askMove = false
        guard var r = record, !r.cloud else { return }
        r.moveAskedAt = Self.nowMs
        record = r
        persistence?.save(r)
    }

    private func serverCopy() async throws -> ServerCopy {
        guard let base = AccountConfig.serverBase, let token = SessionKeychain.server.read() else { return .gone }
        do {
            guard let r = AccountAPI.syncResponse(try await AccountServer(base: base).send("GET", AccountAPI.Path.sync, token: token)) else {
                throw CloudError.failed
            }
            return .document(r.doc)
        } catch AccountError.unauthorized, AccountError.missing {
            return .gone
        }
    }

    /// Sunucudaki eski kayıt silinir (yoksa bir şey yapmaz)
    private func deleteServerCopy(_ path: String) async throws {
        guard let base = AccountConfig.serverBase, let token = SessionKeychain.server.read() else { return }
        let server = AccountServer(base: base)
        do {
            _ = try await server.send("DELETE", path, token: token)
        } catch AccountError.unauthorized {
            // Zaten yok
        } catch AccountError.missing {
            // Yol yok: sunucu ya henüz güncellenmedi (kayıt duruyor, sonra yeniden denenir) ya da 60 gün doldu (her şey silindi)
            guard (try await serverCopy()) == .gone else { throw AccountError.missing }
        }
        SessionKeychain.server.write(nil)
    }
}
