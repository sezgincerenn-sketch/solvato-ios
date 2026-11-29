// Hesap servisi (docs/ozellikler/hesap.md): oturum durumu, giriş / hesap açma / çıkış / silme ve eşitleme. Kurallar
// SolvatoCore'da (Sync, AccountAPI, AccountText); burası yalnız akışı yürütür. AppRoot kurar, ekranlar ortamdan okur.
// Hesap kapalıyken (AccountConfig.enabled false) hiçbir şey yapmaz. Eşitleme: açılışta, tur ya da ders bitince, ayar
// değişince (kısa beklemeyle) ve arka plana geçerken. Hata kullanıcıyı durdurmaz; durum "Çevrimdışı" olur.
import Foundation
import Observation
import SolvatoCore

@MainActor @Observable
final class AccountService {
    /// Giriş akışının sonucu (giriş sayfası buna göre ilerler)
    enum Outcome: Equatable {
        /// Var olan hesaba girildi
        case signedIn
        /// Yeni hesap açıldı
        case created
        /// Bu kimlikle hesap yok: yaş sorulur, sonra `create`
        case needsAge(Pending)
        case cancelled
        case offline
        case failed
    }

    /// Hesap açmak için bekleyen bilet (sunucu henüz hiçbir şey saklamadı) ve Apple/Google'ın verdiği ilk ad (öneri)
    struct Pending: Equatable {
        let ticket: String
        let provider: AccountProvider
        let appleUser: String
        let name: String?
    }

    private(set) var record: AccountRecord?
    private(set) var status = SyncStatus.synced
    /// Giriş sırasında Apple / Google penceresi ya da sunucu bekleniyor
    private(set) var busy = false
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

    @ObservationIgnored private var model: AppModel?
    /// Hesap sayfasındaki Gizlilik penceresi için
    var appModel: AppModel? { model }
    @ObservationIgnored private var debounce: Task<Void, Never>?
    /// Eşitleme koşuyor / koşarken yeni istek geldi / gönderilirken telefonda değişiklik oldu
    @ObservationIgnored private var syncing = false
    @ObservationIgnored private var again = false
    @ObservationIgnored private var dirty = false
    @ObservationIgnored private let apple = AppleSignIn()
    @ObservationIgnored private let google = GoogleSignIn()

    private var server: AccountServer? { AccountConfig.serverBase.map(AccountServer.init(base:)) }
    private var persistence: Persistence? { model?.persistence }

    /// Uygulama açıldı: kayıt okunur; hesaplıysa Apple kimliği iptal edilmiş mi bakılır, sonra eşitlenir
    func attach(_ m: AppModel) {
        guard model == nil, enabled else { return }
        model = m
        record = m.persistence.loadAccount()
        m.onChange = { [weak self] c in self?.changed(c) }
        guard let r = record else { return }
        Task {
            if r.provider == .apple, !r.appleUser.isEmpty, await AppleSignIn.isRevoked(user: r.appleUser) {
                endSession(wipe: false, keepSync: true)
                return
            }
            await sync()
        }
    }

    // MARK: Giriş
    func signIn(_ p: AccountProvider) async -> Outcome {
        guard let server, !busy else { return .failed }
        busy = true
        defer { busy = false }
        do {
            let body: JSON
            let path: String
            var appleUser = ""
            var given: String?
            switch p {
            case .apple:
                let c = try await apple.run()
                body = AccountAPI.appleBody(identityToken: c.identityToken, authorizationCode: c.authorizationCode, nonce: c.nonce)
                path = AccountAPI.Path.apple
                appleUser = c.user
                given = AccountName.suggestion(c.givenName)
            case .google:
                guard let id = AccountConfig.googleClientId else { return .failed }
                let c = try await google.run(clientId: id)
                body = AccountAPI.googleBody(code: c.code, codeVerifier: c.verifier, redirectUri: c.redirectUri)
                path = AccountAPI.Path.google
            }
            let res = try await server.send("POST", path, body: body)
            switch AccountAPI.authResult(res) {
            case let .session(token)?:
                await begin(token: token, record: AccountRecord(provider: p, appleUser: appleUser), existing: true)
                return .signedIn
            case let .newAccount(ticket, name)?:
                // Apple adı telefona doğrudan gelir; Google adı sunucunun yanıtında (saklanmadan)
                return .needsAge(Pending(ticket: ticket, provider: p, appleUser: appleUser, name: given ?? name))
            case nil:
                return .failed
            }
        } catch let e as AccountError {
            return Self.outcome(e)
        } catch {
            return .failed
        }
    }

    /// Yaş sorusu geçti: hesap açılır (doğum yılı gönderilmez)
    func create(_ pending: Pending) async -> Outcome {
        guard let server, !busy else { return .failed }
        busy = true
        defer { busy = false }
        do {
            let res = try await server.send("POST", AccountAPI.Path.account, body: AccountAPI.createBody(ticket: pending.ticket))
            guard case let .session(token)? = AccountAPI.authResult(res) else { return .failed }
            suggestedName = pending.name
            await begin(token: token, record: AccountRecord(provider: pending.provider, appleUser: pending.appleUser), existing: false)
            return .created
        } catch let e as AccountError {
            return Self.outcome(e)
        } catch {
            return .failed
        }
    }

    private static func outcome(_ e: AccountError) -> Outcome {
        switch e {
        case .cancelled: .cancelled
        case .offline: .offline
        default: .failed
        }
    }

    /// Oturum açıldı: telefondaki ilerleme hesaba eklenir (yeni cihaz kimliğiyle), hesaptaki gelir. Var olan hesaba
    /// girilirken telefonda da ilerleme varsa birleştirilir ve kısa bildirim çıkar.
    private func begin(token: String, record r: AccountRecord, existing: Bool) async {
        guard let model else { return }
        SessionKeychain.write(token)
        model.track(.account(existing ? .signin : .created))
        record = r
        model.persistence.save(r)
        // Oturum kendiliğinden kapanmıştı (iptal, 401) ve aynı hesaba dönülüyor: cihaz kimliği ve taban korunur, yoksa
        // telefondaki toplam yeni bir cihaz payı sayılıp ikinci kez eklenirdi
        if !existing || model.persistence.loadSyncState() == nil {
            var st = SyncState(deviceId: UUID().uuidString)
            Sync.noteChanges(&st, settings: model.settings, theme: model.themeMode, now: Self.nowMs)
            // Telefondaki ayarlar hesaptakinden eski sayılır (var olan hesabın ayarları gelir)
            if existing { for k in st.settingsAt.keys { st.settingsAt[k] = 0 } }
            model.persistence.save(st)
        }
        let hadProgress = model.stats.totalSessions > 0 || model.stats.studySeconds > 0
        await sync()
        if existing && hadProgress && status == .synced { toast.show(AccountText.merged) }
    }

    // MARK: Çıkış ve silme
    /// Ayarlar › Çıkış yap: önce son değişiklikler gönderilir, sonra telefon boşalır ve tanıtım baştan başlar.
    /// Gönderilemeyen ilerleme varsa çıkış yapılmaz (false): "hesabındaki ilerleme korunur" sözü tutulsun.
    func signOut() async -> Bool {
        await sync()
        guard status == .synced, !(persistence?.loadSyncState()?.pending ?? false) else { return false }
        model?.track(.account(.signout))
        endSession(wipe: true)
        return true
    }

    /// Ayarlar › Hesabı sil: sunucudaki her şey silinir (Apple bağlantısı da kaldırılır); telefon Misafir olarak kalır
    func deleteAccount() async -> Bool {
        guard let server, let token = SessionKeychain.read() else { return false }
        busy = true
        defer { busy = false }
        do {
            _ = try await server.send("DELETE", AccountAPI.Path.account, token: token)
        } catch AccountError.unauthorized {
            // Hesap zaten yok
        } catch {
            return false
        }
        // Yeni hesap açılırsa telefondaki her şey o hesaba taşınır (eşitleme kaydı silinir)
        model?.track(.account(.deleted))
        endSession(wipe: false, keepSync: false)
        return true
    }

    /// Oturum biter. `wipe`: telefondaki bütün kayıtlar silinir (çıkış); değilse ilerleme Misafir olarak kalır.
    /// `keepSync`: eşitleme kaydı (cihaz kimliği, taban) aynı hesaba dönüş için saklanır.
    private func endSession(wipe: Bool, keepSync: Bool = false) {
        debounce?.cancel()
        SessionKeychain.write(nil)
        record = nil
        status = .synced
        if wipe {
            model?.wipeForSignOut()
        } else {
            if !keepSync { persistence?.save(SyncState?.none) }
            persistence?.save(AccountRecord?.none)
        }
    }

    // MARK: Eşitleme
    private static var nowMs: Int { epochMs(Date()) }

    /// Telefondaki veri değişti: değişiklik damgalanır, kısa bir beklemeden sonra eşitlenir
    private func changed(_ c: AppModel.Change) {
        guard isSignedIn, let model, var st = persistence?.loadSyncState() else { return }
        dirty = true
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

    /// Hesaptaki belgeyi al, birleştir, telefona yaz, gönder. Aynı anda tek eşitleme koşar; koşarken yeni istek gelirse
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
        guard let server, let model, let token = SessionKeychain.read() else { return }
        do {
            var remote = try await AccountAPI.syncResponse(server.send("GET", AccountAPI.Path.sync, token: token))
            for _ in 0..<5 {
                guard let r = remote, var st = persistence?.loadSyncState() else { throw AccountError.failed }
                dirty = false
                let local = model.syncLocal
                let out = Sync.merge(local: local, state: st, remote: r.doc, now: Self.nowMs)
                do {
                    _ = try await server.send("PUT", AccountAPI.Path.sync, body: AccountAPI.syncBody(version: r.version, doc: out.upload), token: token)
                } catch let AccountError.conflict(j) {
                    // Başka cihaz araya girdi: güncel belgeyle yeniden
                    remote = AccountAPI.syncResponse(j)
                    continue
                }
                // Gönderilirken telefonda bir şey değiştiyse (tur, süre, ayar) sonuç yazılmaz: yeni belgeyle yeniden
                // birleştirilir (telefondaki kayıt ve taban birbirine uygun kalır)
                guard !dirty, model.syncLocal == local else {
                    remote = (r.version + 1, out.upload)
                    continue
                }
                model.applySynced(out.local)
                st = out.state
                persistence?.save(st)
                status = .synced
                return
            }
            status = .offline
        } catch AccountError.unauthorized {
            // Oturum geçersiz (kimlik iptali): telefon Misafir olarak kalır; aynı hesaba dönülürse cihaz payı korunur
            endSession(wipe: false, keepSync: true)
        } catch {
            status = .offline
        }
    }
}
