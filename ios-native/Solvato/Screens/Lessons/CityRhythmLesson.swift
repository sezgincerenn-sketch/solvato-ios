// Öğren › Ritim › "Kelimelerle ritim": sekiz satır (nota grubu, vuruş dairesi, heceli şehir adı). Satıra dokununca bir
// ölçü tık, sonra kalıp dört kez çalar; çalan hece ve dairenin dilimi yanar. "Birlikte vur" Ritmi Tut'taki gibi dokunma
// alanı açar, sonuçta "8/12 vuruş yerinde". XP ve istatistik vermez. Veri ve akış SolvatoCore CityRhythm /
// CityRhythmSession (testli); zaman ses saatiyle (RhythmTapScreen gibi).
import SolvatoCore
import SwiftUI

struct CityRhythmLesson: View {
    let model: AppModel
    @State private var session = CityRhythmSession()
    @State private var loop: Task<Void, Never>?

    private let accent = CategoryColor.rhythm.base

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            MemoSub(CityRhythm.intro)
            VStack(spacing: Space.s2) {
                ForEach(Array(CityRhythm.patterns.enumerated()), id: \.offset) { i, p in row(i, p) }
            }
            bottom.padding(.top, Space.s2)
        }
        .onDisappear {
            loop?.cancel()
            if session.busy { Sound.stopAll() }
            session.stop()
        }
    }

    // MARK: Satır
    private func row(_ i: Int, _ p: CityPattern) -> some View {
        let selected = session.selected == i
        let active = selected && session.busy ? session.activeNote : nil
        return Button {
            guard !session.tapping else { return }
            start(.listen, index: i)
        } label: {
            HStack(spacing: Space.s3) {
                DrawingView(drawing: NotationLayout.rhythmFigure(p.beat))
                    // Nota grubu sütunu: en geniş grup (dört onaltılık) sığar (ölçekten değil)
                    .frame(width: 64, alignment: .center)
                BeatCircle(durations: p.durations, lit: active, color: accent)
                    .frame(width: 30, height: 30)
                syllables(p, active: active)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, Space.s2_5)
            .padding(.horizontal, Space.s3_5)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(selected ? accent.opacity(0.1) : ThemeColor.surface.color))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(selected ? accent.opacity(0.5) : ThemeColor.border.color, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AccessibilityText.cityRhythm(p))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    /// "An·ka·ra": vuruşa düşen hece kalın, çalan hece ritim renginde
    private func syllables(_ p: CityPattern, active: Int?) -> Text {
        var t = Text("")
        for (i, s) in p.syllables.enumerated() {
            if i > 0 { t = t + Text("·").foregroundColor(ThemeColor.textMuted.color) }
            let color = active == i ? CategoryColor.rhythm.text.color : ThemeColor.text.color
            t = t + Text(s).font(.ui(FontSize.lg, i == p.stressed ? .heavy : .regular)).foregroundColor(color)
        }
        return t.font(.ui(FontSize.lg))
    }

    // MARK: Alt kısım
    @ViewBuilder private var bottom: some View {
        VStack(spacing: Space.s2) {
            if !model.settings.soundKeys {
                Text(CityRhythmSession.soundOff)
                    .font(.ui(FontSize.sm))
                    .foregroundStyle(ThemeColor.textMuted.color)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                AppButton("Sesi aç", block: true) { model.settings.soundKeys = true }
            }
            if session.phase == .result, let s = session.summary {
                Text(s)
                    .font(.ui(FontSize.md, .bold))
                    .foregroundStyle(ThemeColor.text.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: Space.s2) {
                    AppButton(CityRhythmSession.again, variant: .secondary, block: true) { start(.tap) }
                    AppButton(CityRhythmSession.done, block: true) { finish() }
                }
            } else if session.tapping {
                BeatCountLights(count: session.count, accent: accent)
                tapArea
            } else {
                AppButton(CityRhythmSession.tapButton, block: true) { start(.tap) }
            }
        }
    }

    private var tapArea: some View {
        Text(session.tapLabel)
            .font(.ui(FontSize.xl, .heavy))
            .multilineTextAlignment(.center)
            .padding(.horizontal, Space.s4)
            .foregroundStyle(CategoryColor.rhythm.text.color)
            .frame(maxWidth: .infinity)
            .frame(height: 150)
            .background(RoundedRectangle(cornerRadius: Radius.lg).fill(accent.opacity(0.16 + Double(session.pulse % 2) * 0.12)))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(accent.color, lineWidth: 2))
            .animation(.linear(duration: 0.06), value: session.pulse)
            .contentShape(Rectangle())
            // Parmak değdiği an sayılır (Ritmi Tut gibi)
            .overlay(TouchDownPad { tap() })
            .accessibilityElement()
            .accessibilityLabel(AccessibilityText.cityTapArea)
            .accessibilityAddTraits([.isButton, .allowsDirectInteraction])
            .accessibilityAction { tap() }
    }

    // MARK: Akış
    private func start(_ mode: CityRhythmSession.Mode, index: Int? = nil) {
        loop?.cancel()
        Sound.stopAll()
        let plan = session.start(mode, index: index, now: Sound.now)
        for c in plan.clicks { Sound.play(Sounds.click(strong: c.accent), at: c.at) }
        for b in plan.beats { Sound.play(Sounds.beat, at: b) }
        let lat = Sound.latency
        loop = Task { @MainActor in
            while !Task.isCancelled {
                if session.tick(now: Sound.now - lat) { break }
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
    }

    private func tap() {
        guard session.busy else { return }
        session.tap(now: Sound.now - Sound.latency)
        Haptics.beat()
    }

    private func finish() {
        loop?.cancel()
        if session.busy { Sound.stopAll() }
        session.stop()
    }
}

/// Vuruş dairesi: bir vuruşun nasıl bölündüğü (dilimler notaların süresi kadar); çalan dilim dolu
private struct BeatCircle: View {
    let durations: [Double]
    let lit: Int?
    let color: PaletteColor

    var body: some View {
        Canvas { ctx, size in
            let r = min(size.width, size.height) / 2 - 1
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            var start = 0.0
            for (i, d) in durations.enumerated() {
                let a0 = Angle.degrees(-90 + start * 360)
                let a1 = Angle.degrees(-90 + (start + d) * 360)
                var p = Path()
                if durations.count == 1 {
                    p.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
                } else {
                    p.move(to: c)
                    p.addArc(center: c, radius: r, startAngle: a0, endAngle: a1, clockwise: false)
                    p.closeSubpath()
                }
                ctx.fill(p, with: .color(lit == i ? color.color : color.opacity(0.18)))
                ctx.stroke(p, with: .color(ThemeColor.surface.color), lineWidth: 1.5)
                start += d
            }
            let ring = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            ctx.stroke(ring, with: .color(color.opacity(0.6)), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}
