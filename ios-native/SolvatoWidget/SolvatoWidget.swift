// Ana ekran widget'ı "Solfado · Bugün" (docs/ozellikler/widget.md): Küçük (hedef halkası, seri, Solfie) ve Orta (yanında
// bu haftanın yedi günü). Uygulamanın yazdığı özeti (Shared/WidgetStore) okur, ne gösterileceğini SolvatoCore
// WidgetContent hesaplar (testli). Zaman çizelgesi 18:00, 22:00, 23:00 ve gece yarısında kendiliğinden yenilenir; ağ
// isteği yok. Dokununca uygulama Ana sayfada açılır (`solfado://home`).
import SolvatoCore
import SwiftUI
import WidgetKit

struct TodayEntry: TimelineEntry {
    let date: Date
    let content: WidgetContent
}

struct TodayProvider: TimelineProvider {
    /// Galeri ve yer tutucu: 12/20, seri 5
    private static var sample: WidgetSnapshot {
        let now = Now()
        return WidgetSnapshot(goal: 20, streak: 5, lastPlayDate: now.clock.dateString(now.date), days: [now.clock.dayKey(now.date): 12], started: true)
    }

    private static func entry(_ s: WidgetSnapshot, _ d: Date) -> TodayEntry { TodayEntry(date: d, content: WidgetContent(s, now: Now(d))) }

    func placeholder(in context: Context) -> TodayEntry { Self.entry(Self.sample, Date()) }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(Self.entry(context.isPreview ? Self.sample : (WidgetStore.read() ?? Self.empty), Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let s = WidgetStore.read() ?? Self.empty
        let now = Date()
        let dates = [now] + WidgetContent.refreshDates(after: now, clock: DayClock())
        completion(Timeline(entries: dates.map { Self.entry(s, $0) }, policy: .atEnd))
    }

    /// Özet yoksa (uygulama hiç açılmadı): ilk kullanım, hedef 10
    private static var empty: WidgetSnapshot { WidgetSnapshot(goal: 10, streak: 0, lastPlayDate: "", days: [:], started: false) }
}

@main
struct SolvatoTodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetContent.kind, provider: TodayProvider()) { entry in
            TodayWidgetView(content: entry.content)
                .containerBackground(for: .widget) { WidgetTheme.background(entry.content.mode) }
                .widgetURL(URL(string: "solfado://home"))
        }
        .configurationDisplayName(WidgetContent.title)
        .description(WidgetContent.galleryText)
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
