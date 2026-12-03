// Widget görünümleri (docs/ozellikler/widget.md): Küçük (hedef halkası, alev ve seri satırı, sağ altta Solfie) ve Orta
// (solda aynısı, sağda "Bu hafta" yedi gün ve "3 gün çalıştın"). Renkler tasarım sisteminden (ThemeColor / PaletteColor;
// telefonun açık/koyu moduna uyar), halka ve alev iOS'un renkli/şeffaf görünümünde vurgu rengini alır.
// Hafta dairelerinin görünümü İlerleme'deki "Bu hafta" şeridiyle aynı (Screens/ProgressScreen).
import SolvatoCore
import SwiftUI
import WidgetKit

enum WidgetTheme {
    static func background(_ mode: WidgetContent.Mode) -> some View {
        ZStack {
            ThemeColor.surface.color
            if case .lastCall = mode {
                PaletteColor.red500.opacity(0.08)
                ContainerRelativeShape().strokeBorder(PaletteColor.red500.color, lineWidth: 3)
            }
        }
    }

    static func ring(_ mode: WidgetContent.Mode) -> Color {
        mode == .done ? PaletteColor.green500.color : PaletteColor.violet500.color
    }

    static func flame(_ c: WidgetContent) -> Color {
        switch c.mode {
        case .lastCall: PaletteColor.red500.color
        case .evening: PaletteColor.orange500.color
        default: c.streak > 0 ? ThemeColor.orangeText.color : ThemeColor.textFaint.color
        }
    }

    static func line(_ c: WidgetContent) -> Color {
        switch c.mode {
        case .lastCall: ThemeColor.redText.color
        case .evening: ThemeColor.orangeText.color
        default: ThemeColor.textMuted.color
        }
    }
}

struct TodayWidgetView: View {
    let content: WidgetContent
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        Group {
            if family == .systemMedium {
                HStack(spacing: Space.s3) {
                    today
                    Rectangle().fill(ThemeColor.border.color).frame(width: 1).padding(.vertical, Space.s1)
                    WeekColumn(content: content)
                }
            } else {
                today
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    /// Halka, seri satırı ve Solfie
    private var today: some View {
        VStack(alignment: .leading, spacing: Space.s2) {
            GoalRing(content: content).frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
            HStack(alignment: .center, spacing: Space.s1) {
                Icon(.flame, size: 16, fill: true)
                    .foregroundStyle(WidgetTheme.flame(content))
                    .shadow(color: content.mode == .evening ? PaletteColor.orange500.opacity(0.7) : .clear, radius: 4)
                    .widgetAccentable()
                Text(content.streakLine)
                    .font(.uiFixed(FontSize.xs, .bold))
                    .foregroundStyle(WidgetTheme.line(content))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .bottomTrailing) {
            // Renkli görünümde tam renk; Şeffaf (cam) ve renkli tonlu görünümde parlak tek renk siluet
            Group {
                if renderingMode == .fullColor {
                    Solfie(size: 38, pose: solfiePose, animate: false)
                } else {
                    SolfieSilhouette(pose: content.pose, size: 38)
                }
            }
            .offset(x: 4, y: 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.accessibilityLabel)
    }

    private var solfiePose: SolfiePose {
        switch content.pose {
        case .idle: .idle
        case .wave: .wave
        case .cheer: .cheer
        }
    }
}

/// Hedef halkası: içinde "12/20" ve "soru" / "Hedef tamam"
private struct GoalRing: View {
    let content: WidgetContent

    var body: some View {
        ZStack {
            Circle().stroke(ThemeColor.fillStrong.color, lineWidth: 8)
            Circle()
                .trim(from: 0, to: content.progress)
                .stroke(WidgetTheme.ring(content.mode), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .widgetAccentable()
            VStack(spacing: 0) {
                Text(content.ringText)
                    .font(.uiFixed(FontSize.lg, .heavy))
                    .foregroundStyle(ThemeColor.text.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(content.ringSub)
                    .font(.uiFixed(10, .semibold))
                    .foregroundStyle((content.mode == .done ? ThemeColor.greenText : ThemeColor.textMuted).color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 10)
        }
        .frame(width: 84, height: 84)
    }
}

/// Orta boyun sağ yarısı: "Bu hafta", yedi gün, "3 gün çalıştın"
private struct WeekColumn: View {
    let content: WidgetContent

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s2) {
            Text(WidgetContent.weekTitle).font(.uiFixed(FontSize.sm, .bold)).foregroundStyle(ThemeColor.text.color)
            Spacer(minLength: 0)
            HStack(spacing: 4) {
                ForEach(Array(content.week.enumerated()), id: \.offset) { _, d in
                    VStack(spacing: 3) {
                        Text(d.label)
                            .font(.uiFixed(9, d.isToday ? .bold : .regular))
                            .foregroundStyle((d.isToday ? ThemeColor.text : ThemeColor.textSubtle).color)
                            .lineLimit(1)
                        DayDot(day: d)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            Spacer(minLength: 0)
            Text(content.weekText).font(.uiFixed(FontSize.xs, .semibold)).foregroundStyle(ThemeColor.textMuted.color).lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.weekAccessibilityLabel)
    }
}

/// İlerleme'deki şeritle aynı: hedef tuttu dolu yeşil ✓, çalışıldı yarım (açık yeşil, yeşil kenar), bugün kesikli,
/// boş gün gri, gelecek silik
private struct DayDot: View {
    let day: WidgetContent.Day

    var body: some View {
        ZStack {
            switch day.fill {
            case .full:
                Circle().fill(PaletteColor.green500.color)
                Icon(.check, size: 10, strokeWidth: 3).foregroundStyle(PaletteColor.white.color)
            case .half:
                Circle().fill(PaletteColor.green500.opacity(0.15))
                Circle().strokeBorder(PaletteColor.green500.color, lineWidth: 1.5)
            case .empty:
                Circle().fill(ThemeColor.fillStrong.color)
                if day.isToday {
                    Circle().strokeBorder(PaletteColor.green500.color, style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                } else {
                    Circle().strokeBorder(ThemeColor.border.color, style: StrokeStyle(lineWidth: 1, dash: day.future ? [2, 2] : []))
                }
            }
        }
        .frame(width: 18, height: 18)
        .opacity(day.future ? 0.5 : 1)
        .widgetAccentable(day.fill != .empty)
    }
}

// MARK: Kilit ekranı (docs/ozellikler/kilit-ekrani-widget.md)
// iOS kilit ekranı widget'ını saatin rengine boyar: renk verilmez, parlaklık farkıyla çizilir. Halka, alev ve Solfie
// tam parlak (`.primary`, `widgetAccentable`), yazılar bir ton yumuşak (`.secondary`). Yuvarlak ve dikdörtgen iOS'un cam
// baloncuğunda (`AccessoryWidgetBackground`). Rakam değişince yukarı kayar (`numericText`; Hareketi azalt'ta iOS yalnız
// değiştirir).

struct AccessoryWidgetView: View {
    let content: WidgetContent
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular: LockCircular(content: content)
            case .accessoryInline: LockInline(content: content)
            default: LockRectangular(content: content)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.accessibilityLabel)
    }
}

/// Yuvarlak: hedef halkası, ortada "12" / "/20"; hedef tamamsa ✓
private struct LockCircular: View {
    let content: WidgetContent

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Gauge(value: content.progress) {
                EmptyView()
            } currentValueLabel: {
                if content.lockDone {
                    Icon(.check, size: 18, strokeWidth: 3).foregroundStyle(.primary)
                } else {
                    VStack(spacing: -2) {
                        Text(content.lockCount)
                            .font(.uiFixed(FontSize.lg, .heavy))
                            .contentTransition(.numericText(value: Double(content.count)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text(content.lockGoal)
                            .font(.uiFixed(10, .semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.horizontal, Space.s1)
                }
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .widgetAccentable()
        }
        .animation(.smooth, value: content.progress)
    }
}

/// Dikdörtgen: solda alev + "5 gün" (hedef tamamsa yıldız), hedef çubuğu, "Bugün 12/20 soru"; sağ üstte Solfie
private struct LockRectangular: View {
    let content: WidgetContent

    var body: some View {
        ZStack {
            AccessoryWidgetBackground().clipShape(RoundedRectangle(cornerRadius: Radius.md))
            HStack(alignment: .top, spacing: Space.s1) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: Space.s1) {
                        if content.rectShowsFlame {
                            Icon(.flame, size: 15, fill: content.flameFilled, strokeWidth: content.flameBold ? 3 : IconMetrics.strokeWidth)
                                .foregroundStyle(.primary)
                                .widgetAccentable()
                        }
                        Text(content.rectTitle)
                            .font(.ui(FontSize.md, .heavy))
                            .contentTransition(.numericText(value: Double(content.streak)))
                            .lineLimit(1)
                        if content.lockDone {
                            Icon(.star, size: 11, fill: true).foregroundStyle(.primary).widgetAccentable()
                        }
                    }
                    if content.rectShowsBar {
                        GoalBarLine(progress: content.progress)
                    }
                    Text(content.rectDetail)
                        .font(.ui(FontSize.xs, content.flameBold ? .bold : .semibold))
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText(value: Double(content.count)))
                        .lineLimit(2)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SolfieSilhouette(pose: content.pose, size: 34).padding(.top, 2)
            }
            .padding(.horizontal, Space.s2)
            .padding(.vertical, Space.s1)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .animation(.smooth, value: content.progress)
    }
}

/// İnce hedef çubuğu: boş kısım soluk, dolu kısım parlak
private struct GoalBarLine: View {
    let progress: Double

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(.tertiary)
                Capsule().fill(.primary).frame(width: max(4, g.size.width * progress)).widgetAccentable()
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}

/// Solfie'nin tek renk silueti (çizim uygulamadakiyle aynı): kilit ekranında saatin rengini, Şeffaf görünümde camın
/// vurgu rengini alır
private struct SolfieSilhouette: View {
    let pose: WidgetContent.Pose
    let size: Double

    var body: some View {
        Rectangle()
            .fill(.primary)
            .mask(Solfie(size: size, pose: solfiePose, animate: false))
            .frame(width: size, height: size)
            .widgetAccentable()
            .accessibilityHidden(true)
    }

    private var solfiePose: SolfiePose {
        switch pose {
        case .idle: .idle
        case .wave: .wave
        case .cheer: .cheer
        }
    }
}

/// Tek satır (saatin üstü): iOS yalnız yazı ve tek resim gösterir; alev SF Symbol
private struct LockInline: View {
    let content: WidgetContent

    var body: some View {
        if content.inlineShowsFlame {
            Label {
                Text(content.inlineText)
            } icon: {
                Image(systemName: "flame.fill")
            }
        } else {
            Text(content.inlineText)
        }
    }
}
