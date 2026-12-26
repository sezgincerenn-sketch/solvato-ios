// İlerleme belgesinin kullanıcının kendi bulutuyla (Google Drive ya da iCloud) eşitlenmesi ve eski sunucu hesabından
// geçiş (docs/ozellikler/veri-kullanici-hesabinda.md). Birleştirme kuralları `Sync`'te; burası sırayı yürütür: oku,
// birleştir, değişmediyse yaz, değiştiyse baştan. Depolar: DriveStore.swift, ICloudStore.swift. Uygulamada
// Solvato/Account/AccountService kullanır; senaryolar CloudSyncTests'te.
import Foundation

public enum CloudError: Error, Equatable, Sendable {
    /// İnternet yok ya da servis meşgul: sonra yeniden denenir
    case offline
    /// İzin verilmedi ya da geri alındı
    case denied
    /// Google Drive'da yer yok
    case full
    /// Okuduktan sonra başka cihaz yazdı: yeniden oku ve birleştir
    case conflict
    /// Buluttaki ilerleme silinmiş (öteki cihazda "Hesabı sil" ya da Google/Apple ayarlarından)
    case gone
    /// Beklenmeyen yanıt, ya da belgeyi daha yeni bir Solfado yazmış (üzerine yazılmaz)
    case failed
    case cancelled
}

/// Buluttan okunan belge. `doc` nil: dosya yok. `revision`: yazarken "arada değişti mi" karşılaştırması için.
public struct CloudFile: Equatable, Sendable {
    public var doc: SyncDocument?
    public var id: String?
    public var revision: String?
    /// Kullanıcı ilerlemesini bir cihazda sildi (iCloud'daki işaret)
    public var deleted: Bool
    public init(doc: SyncDocument? = nil, id: String? = nil, revision: String? = nil, deleted: Bool = false) {
        self.doc = doc
        self.id = id
        self.revision = revision
        self.deleted = deleted
    }
}

@MainActor
public protocol CloudStore: AnyObject {
    func read() async throws -> CloudFile
    /// `over` okunduğundan beri değişmediyse yazar; değiştiyse `CloudError.conflict`
    func write(_ doc: SyncDocument, over: CloudFile) async throws
    func delete() async throws
    /// Dosya yoksa kesin olarak silinmiş demek mi (Drive: evet; iCloud: hayır, henüz inmemiş olabilir)
    var missingMeansDeleted: Bool { get }
}

/// Telefondaki taraf (uygulamada `AppModel`)
@MainActor
public protocol SyncHost: AnyObject {
    var syncLocal: SyncLocal { get }
    var syncState: SyncState? { get }
    /// Son eşitlenen belgenin telefondaki kopyası
    var syncedDocument: SyncDocument? { get }
    func commit(_ local: SyncLocal, _ state: SyncState, _ doc: SyncDocument)
}

/// Eski sunucudaki hesabın durumu (geçiş)
public enum ServerCopy: Equatable, Sendable {
    /// Hesap duruyor; belge hiç yazılmadıysa nil
    case document(SyncDocument?)
    /// Hesap yok: önce öteki cihaz geçti ya da 60 gün doldu
    case gone
}

@MainActor
public enum CloudSync {
    /// Çakışmada en çok deneme
    public static let attempts = 3
    /// Eski sunucudan geçişte, öteki cihazların bilinen toplamının buluttaki payı (ayrı ayrı payları artık bilinmiyorsa)
    public static let legacyDevice = "onceki"

    /// Olağan eşitleme
    public static func sync(_ store: CloudStore, _ host: SyncHost, now: () -> Int) async throws {
        try await run(store, host, now: now) { file, _, _ in
            if let doc = file.doc { return doc }
            guard let last = host.syncedDocument else { return nil }
            if store.missingMeansDeleted || file.deleted { throw CloudError.gone }
            // iCloud henüz inmemiş ya da yeni açılmış: son bilinen belge temel alınır, öteki cihazların payı düşmez
            return last
        }
    }

    /// Eski sunucu hesabından geçiş: sunucudaki ve buluttaki belge birleşir, telefondakiyle eşitlenir, buluta yazılır ve
    /// geri okunup doğrulanır. Hata verirse hiçbir şey silinmez, sonra yeniden denenir. `settled`: buluttaki "dosya yok"
    /// kesin mi (iCloud ilk açılışta geç inebilir); kesin değilken öteki cihazların toplamı buluta yazılmaz, yoksa belge
    /// sonradan inince aynı turlar iki kez sayılırdı.
    public static func migrate(_ store: CloudStore, _ host: SyncHost, server: ServerCopy, settled: Bool, now: () -> Int) async throws {
        let written = try await run(store, host, now: now) { file, state, local in
            if file.deleted, server == .gone { throw CloudError.gone }
            var copy: SyncDocument?
            if case let .document(d) = server { copy = d }
            guard var known = joined(file.doc, copy) else {
                guard state.baseline != Sync.emptyStats else { return nil }
                guard settled else { throw CloudError.offline }
                var d = SyncDocument()
                d.epoch = state.epoch
                d.devices[legacyDevice] = state.baseline
                return d
            }
            // Bu cihazın payı "önceki"nin içinde de sayılmış: oradan düşülür
            if known.devices[state.deviceId] == nil, known.epoch == state.epoch, let old = known.devices[legacyDevice],
                state.baseline != Sync.emptyStats
            {
                known.devices[legacyDevice] = Sync.subtract(old, Sync.subtract(local.stats, state.baseline))
            }
            return known
        }
        let back = try await store.read()
        guard let doc = back.doc, doc.epoch >= written.epoch,
            doc.epoch > written.epoch || written.devices.keys.allSatisfy({ doc.devices[$0] != nil })
        else { throw CloudError.offline }
    }

    /// İki belgenin birleşimi: aynı cihazın payında buluttaki, ayarlarda en son değiştirilen
    static func joined(_ cloud: SyncDocument?, _ server: SyncDocument?) -> SyncDocument? {
        guard let server else { return cloud }
        guard var out = cloud else { return server }
        if server.epoch > out.epoch {
            out.epoch = server.epoch
            out.devices = server.devices
        } else if server.epoch == out.epoch {
            // Sunucuda cihazların gerçek payları var: "önceki" toplamına gerek kalmaz
            out.devices[legacyDevice] = nil
            for (k, v) in server.devices.entries where out.devices[k] == nil { out.devices[k] = v }
        }
        for (k, v) in server.settings.entries {
            guard let mine = out.settings[k] else {
                out.settings[k] = v
                continue
            }
            if k == "joinedAt" {
                let a = mine.value.string ?? "", b = v.value.string ?? ""
                if !b.isEmpty, a.isEmpty || b < a { out.settings[k] = v }
            } else if v.at > mine.at {
                out.settings[k] = v
            }
        }
        if let t = server.theme, out.theme.map({ t.at > $0.at }) ?? true { out.theme = t }
        for (k, v) in server.daily.entries where out.daily[k] == nil { out.daily[k] = v }
        return out
    }

    @discardableResult
    private static func run(
        _ store: CloudStore, _ host: SyncHost, now: () -> Int, base: (CloudFile, SyncState, SyncLocal) throws -> SyncDocument?
    ) async throws -> SyncDocument {
        var conflicts = 0
        for _ in 0..<8 {
            let file = try await store.read()
            // Oturum bu arada kapandıysa durulur
            guard let state = host.syncState else { throw CloudError.cancelled }
            let local = host.syncLocal
            let out = Sync.merge(local: local, state: state, remote: try base(file, state, local), now: now())
            // Belge aynıysa yazılmaz (iCloud'da iki cihaz birbirini sürekli uyandırmasın)
            if !(file.doc.map { $0.json.sameValue(out.upload.json) } ?? false) {
                do {
                    try await store.write(out.upload, over: file)
                } catch CloudError.conflict {
                    conflicts += 1
                    if conflicts >= attempts { throw CloudError.offline }
                    continue
                }
            }
            // Yazarken telefonda tur bittiyse ya da ayar değiştiyse sonuç telefona yazılmaz, yeni hâliyle yeniden
            guard host.syncState == state, host.syncLocal == local else { continue }
            host.commit(out.local, out.state, out.upload)
            return out.upload
        }
        throw CloudError.offline
    }
}

extension AppModel: SyncHost {
    public var syncState: SyncState? { persistence.loadSyncState() }
    public var syncedDocument: SyncDocument? { persistence.loadSyncDocument() }
    public func commit(_ local: SyncLocal, _ state: SyncState, _ doc: SyncDocument) {
        applySynced(local)
        persistence.save(state)
        persistence.save(doc)
    }
}
