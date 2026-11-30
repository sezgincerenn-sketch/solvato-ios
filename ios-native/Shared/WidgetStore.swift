// Uygulama ile ana ekran widget'ı arasındaki küçük özet (docs/ozellikler/widget.md): anahtar zincirinde ortak bir grupta
// (`SolvatoKeychainGroup`, Info.plist; ör. "TAKIM.com.solvato.shared") tek kayıt. İçinde yalnız sayılar var
// (SolvatoCore WidgetSnapshot). Telefon açıldıktan sonra kilitliyken de okunur. Hem uygulamada hem widget'ta derlenir.
// App Group yerine anahtar zinciri: Apple'ın varsayılan imza profilleri takımın gruplarına zaten izin veriyor, Apple
// Developer sitesinde elle ayar gerekmez. Uygulamanın hesap kayıtları kendi grubunda kalır (Solvato.entitlements'ta
// uygulama grubu ilk sırada), widget onları göremez.
import Foundation
import Security
import SolvatoCore

enum WidgetStore {
    private static var group: String? {
        guard let g = Bundle.main.object(forInfoDictionaryKey: "SolvatoKeychainGroup") as? String, g.contains(".") else { return nil }
        // İmzasız derlemede (simülatör) takım öneki boş kalır: grup belirtilmez
        return g.hasPrefix(".") || g.hasPrefix("com.") ? nil : g
    }

    private static var query: [String: Any] {
        var q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: WidgetSnapshot.storageKey,
            kSecAttrAccount as String: "snapshot",
        ]
        if let group { q[kSecAttrAccessGroup as String] = group }
        return q
    }

    static func read() -> WidgetSnapshot? {
        var q = query
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data,
            let json = try? JSON.parse(data)
        else { return nil }
        return WidgetSnapshot(json: json)
    }

    /// Yazıldıysa true
    @discardableResult
    static func write(_ s: WidgetSnapshot) -> Bool {
        let data = Data(s.json.serialized.utf8)
        let attrs: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        let status = SecItemUpdate(query as CFDictionary, attrs as CFDictionary)
        if status == errSecSuccess { return true }
        guard status == errSecItemNotFound else { return false }
        var add = query
        add.merge(attrs) { $1 }
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }
}
