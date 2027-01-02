// Öğren › Akorlar › "Beşliler çemberi": 12 dilimli çember (dışta majör, içte eş minör) ve seçili tonun kartı (başlık,
// sol anahtarlı portede donanım ve dizi, "1 diyez: Fa♯", Dinle / Minörü dinle). iPad'de ve yatayda çember ile kart yan
// yana. Veri SolvatoCore CircleOfFifths (testli), porte Staves.keyScale.
import SolvatoCore
import SwiftUI

struct CircleOfFifthsLesson: View {
    @State private var selected = CircleOfFifths.initialSlot
    /// Portede gösterilen dizi: majör ya da (Minörü dinle'den sonra) doğal minör
    @State private var minor = false
    /// Çalan notanın sırası (portede mor)
    @State private var playing: Int?
    @State private var loop: Task<Void, Never>?
    @Environment(\.horizontalSizeClass) private var hClass
    @Environment(\.verticalSizeClass) private var vClass

    var body: some View {
        let wide = hClass == .regular || vClass == .compact
        VStack(alignment: .leading, spacing: Space.s4) {
            MemoSub(CircleOfFifths.intro)
            if wide {
                HStack(alignment: .top, spacing: Space.s4) {
                    circle.frame(maxWidth: .infinity)
                    card.frame(maxWidth: .infinity)
                }
            } else {
                circle.frame(maxWidth: .infinity)
                card
            }
        }
        .onDisappear {
            loop?.cancel()
            if playing != nil { Sound.stopAll() }
        }
    }

    // MARK: Çember
    private var circle: some View { FifthsCircle(selected: selected, onSelect: select) }

    // MARK: Kart
    private var card: some View {
        let slot = CircleOfFifths.slots[selected]
        return VStack(alignment: .leading, spacing: Space.s3) {
            ForEach(Array(slot.keys.enumerated()), id: \.offset) { _, k in
                VStack(alignment: .leading, spacing: Space.s1_5) {
                    Text(k.title).font(.ui(FontSize.lg, .bold)).foregroundStyle(ThemeColor.text.color)
                    DrawingView(drawing: Staves.keyScale(k, notes: minor ? k.minorScale : k.majorScale, highlight: playing))
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(AccessibilityText.keyStaff(k))
                        .accessibilityAddTraits(.isImage)
                    Text(k.signatureText).font(.ui(FontSize.md, .semibold)).foregroundStyle(ThemeColor.textSecondary.color)
                }
            }
            HStack(spacing: Space.s2) {
                AppButton(CircleOfFifths.listenMajor, variant: .secondary, block: true) { play(minor: false) }
                AppButton(CircleOfFifths.listenMinor, variant: .secondary, block: true) { play(minor: true) }
            }
        }
        .padding(Space.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.surface.color))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(ThemeColor.border.color, lineWidth: 1))
    }

    // MARK: Akış
    private func select(_ i: Int) {
        stop()
        selected = i
        minor = false
    }

    private func stop() {
        loop?.cancel()
        if playing != nil { Sound.stopAll() }
        playing = nil
    }

    /// Diziyi 8 nota yukarı çalar; çalan nota portede renklenir
    private func play(minor m: Bool) {
        stop()
        minor = m
        let k = CircleOfFifths.slots[selected].keys[0]
        let notes = m ? k.minorScale : k.majorScale
        let gap = CircleOfFifths.noteGap
        let t0 = Sound.now + 0.05
        for (i, n) in notes.enumerated() {
            Sound.play(Sounds.pianoNote(n.pitch.name, octave: n.pitch.octave), at: t0 + Double(i) * gap)
        }
        playing = 0
        let lat = Sound.latency
        loop = Task { @MainActor in
            while !Task.isCancelled {
                let t = Sound.now - lat - t0
                let i = Int((t / gap).rounded(.down))
                if i >= notes.count + 1 { break }
                playing = i < notes.count ? max(0, i) : nil
                try? await Task.sleep(for: .milliseconds(30))
            }
            if !Task.isCancelled { playing = nil }
        }
    }
}

/// 12 dilimli çember: dışta majör, içte eş minör. Ders ve yenilikler sayfası (WhatsNewSheet, süs olarak)
struct FifthsCircle: View {
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        GeometryReader { g in
            let d = min(g.size.width, g.size.height)
            ZStack {
                ForEach(CircleOfFifths.slots, id: \.index) { slot in
                    sliceButton(slot, diameter: d)
                        .zIndex(slot.index == selected ? 1 : 0)
                }
            }
            .frame(width: d, height: d)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        // Çember ekran genişliğine göre ölçeklenir; iPad'de çok büyümesin (ölçekten değil)
        .frame(maxWidth: 440)
    }

    private func sliceButton(_ slot: FifthsSlot, diameter d: Double) -> some View {
        let on = slot.index == selected
        let outerShape = RingSector(center: slot.angle, inner: 0.62, outer: 1)
        let innerShape = RingSector(center: slot.angle, inner: 0.30, outer: 0.62)
        let small = d < 330
        let outerFont: Font = .uiFixed(small ? FontSize.sm : FontSize.md, .bold)
        // İç halka adları her boyda küçük: alttaki Re♯/Mi♭ m komşularına değmesin
        let innerFont: Font = .uiFixed(FontSize.xs, .semibold)
        // Yazı dilimin genişliğine sığar (30°'lik yay); sığmazsa küçülür
        let outerW = 2 * Double.pi * 0.81 * d / 2 / 12
        let innerW = 2 * Double.pi * 0.46 * d / 2 / 12
        return Button { onSelect(slot.index) } label: {
            ZStack {
                outerShape.fill(slot.color.opacity(on ? 0.55 : slot.fillOpacity + 0.08))
                innerShape.fill(slot.color.opacity(on ? 0.35 : slot.fillOpacity))
                outerShape.stroke(ThemeColor.bg.color, lineWidth: 2)
                innerShape.stroke(ThemeColor.bg.color, lineWidth: 2)
                if on {
                    RingSector(center: slot.angle, inner: 0.30, outer: 1).stroke(slot.color.color, lineWidth: 2)
                }
                label(slot.keys.map(\.major.name), font: outerFont, width: outerW, on: on)
                    .position(point(slot.angle, radius: 0.81 * d / 2, d: d))
                label(slot.keys.map { $0.minor.name + " m" }, font: innerFont, width: innerW, on: on)
                    .position(point(slot.angle, radius: 0.46 * d / 2, d: d))
            }
            .frame(width: d, height: d)
            .contentShape(RingSector(center: slot.angle, inner: 0.30, outer: 1))
        }
        .buttonStyle(.plain)
        .scaleEffect(on ? 1.05 : 1)
        .animation(.easeOut(duration: 0.15), value: on)
        .accessibilityLabel(AccessibilityText.fifthsSlot(slot))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    /// Ton adı; Fa♯/Sol♭ diliminde iki ad alt alta
    private func label(_ names: [String], font: Font, width: Double, on: Bool) -> some View {
        VStack(spacing: 0) {
            ForEach(names, id: \.self) { Text($0).lineLimit(1).minimumScaleFactor(0.6) }
        }
        .font(font)
        .foregroundStyle(on ? ThemeColor.text.color : ThemeColor.textSecondary.color)
        .frame(width: width)
        .accessibilityHidden(true)
    }

    private func point(_ angle: Double, radius r: Double, d: Double) -> CGPoint {
        let a = (angle - 90) * .pi / 180
        return CGPoint(x: d / 2 + r * cos(a), y: d / 2 + r * sin(a))
    }
}

/// Halka dilimi: saat 12'den saat yönünde `center` derece ortalı, 30° genişlikte; yarıçaplar çerçevenin yarısına oranla
private struct RingSector: Shape {
    let center: Double
    let inner: Double
    let outer: Double

    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        let a0 = Angle.degrees(center - 15 - 90)
        let a1 = Angle.degrees(center + 15 - 90)
        var p = Path()
        p.addArc(center: c, radius: r * outer, startAngle: a0, endAngle: a1, clockwise: false)
        p.addArc(center: c, radius: r * inner, startAngle: a1, endAngle: a0, clockwise: true)
        p.closeSubpath()
        return p
    }
}
