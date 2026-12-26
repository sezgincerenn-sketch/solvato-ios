// "Bize yaz" (veri-kullanici-hesabinda.md): telefonun e-posta uygulamasını hazır alıcı, konu ve sürüm satırıyla açar
// (SolvatoCore SupportContent). Uygulama hiçbir şey göndermez. Yardım ve destek ekranı kullanır; dışarıyı açan tek dosya
// (scripts/native-guvenlik.py denetler).
import SolvatoCore
import UIKit

enum MailOpener {
    /// false: e-posta uygulaması yok
    @MainActor
    static func open() async -> Bool {
        let info = Bundle.main.infoDictionary, device = UIDevice.current
        let line = SupportContent.versionLine(
            app: "\(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))",
            os: "\(device.systemName) \(device.systemVersion)", form: device.userInterfaceIdiom == .pad ? .tablet : .phone)
        guard let url = SupportContent.mailURL(versionLine: line) else { return false }
        return await UIApplication.shared.open(url)
    }
}
