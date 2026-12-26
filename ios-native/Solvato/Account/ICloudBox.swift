// Kullanıcının iCloud'undaki anahtar-değer deposu (veri-kullanici-hesabinda.md "iCloud"): `ICloudStore`un kutusu. Başka
// cihaz yazınca ya da iCloud açılıp kapanınca `onChange` çağrılır. Yalnız Apple ile girişte kullanılır (AccountService).
import Foundation
import SolvatoCore

@MainActor
final class ICloudBox: KeyValueBox {
    var onChange: (() -> Void)?
    /// iCloud'dan bu açılışta bir şey indi: "belge yok" artık kesin
    private(set) var downloaded = false
    private let store = NSUbiquitousKeyValueStore.default
    private var observer: NSObjectProtocol?

    /// Cihazda ya da Solfado için iCloud kapalı mı
    var isOff: Bool { FileManager.default.ubiquityIdentityToken == nil }

    func start() {
        guard observer == nil else { return }
        observer = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: store, queue: .main
        ) { [weak self] n in
            let reason = n.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int
            MainActor.assumeIsolated {
                if reason == NSUbiquitousKeyValueStoreServerChange || reason == NSUbiquitousKeyValueStoreInitialSyncChange {
                    self?.downloaded = true
                }
                self?.onChange?()
            }
        }
        store.synchronize()
    }

    /// Girişte: belge iCloud'dan inene kadar en çok 5 sn beklenir (yeni cihazda ilk açılışta geç iner)
    func arrive() async {
        start()
        for _ in 0..<25 {
            if isOff || downloaded || string(ICloudStore.key) != nil { return }
            try? await Task.sleep(for: .milliseconds(200))
        }
    }

    func string(_ key: String) -> String? { store.string(forKey: key) }
    func set(_ key: String, _ value: String?) {
        if let value { store.set(value, forKey: key) } else { store.removeObject(forKey: key) }
        store.synchronize()
    }
}
