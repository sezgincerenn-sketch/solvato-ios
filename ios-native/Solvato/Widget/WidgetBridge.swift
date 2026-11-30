// Uygulama tarafı: widget özetini (WidgetSnapshot) ortak kayda yazar ve widget'ı yeniler (docs/ozellikler/widget.md).
// Çağıran AppRoot: istatistik ya da günlük hedef değişince (tur bitti, sıfırlama, eşitleme) ve uygulama arka plana
// geçince. Özet değişmediyse bir şey yapmaz.
import SolvatoCore
import WidgetKit

@MainActor
enum WidgetBridge {
    private static var last: WidgetSnapshot?

    static func update(_ model: AppModel, force: Bool = false) {
        let s = WidgetSnapshot(stats: model.stats, settings: model.settings, now: model.now)
        guard force || s != last else { return }
        guard WidgetStore.write(s) else { return }
        last = s
        WidgetCenter.shared.reloadAllTimelines()
    }
}
