// "Solfado'da yenilikler" (yenilikler.md): güncellemeden sonra Ana sayfada alttan açılan sayfa. Her yenilik kendi
// sayfasında (yana kaydırılır): çizim, ad, bir cümle; "Dene" o özelliği açar. Kullanan: AppRoot. Metinler ve hedefler
// SolvatoCore WhatsNew; aşağı çekip kapatmak "Kapat" gibi.
import SolvatoCore
import SwiftUI

struct WhatsNewSheet: View {
    let onClose: () -> Void
    let onTry: (WhatsNewItem) -> Void
    @State private var page = 0
    /// İçeriğin yüksekliği: sayfa o kadar açılır, sığmazsa içerik kayar
    @State private var height = 460.0

    private let items = WhatsNew.items

    var body: some View {
        ScrollView {
            content.background(
                GeometryReader { g in
                    Color.clear.onChange(of: g.size.height, initial: true) { _, h in height = h }
                })
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(ThemeColor.bg.color.ignoresSafeArea())
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(ThemeColor.bg.color)
    }

    private var content: some View {
        VStack(spacing: Space.s4) {
            Text(WhatsNew.title)
                .font(.ui(FontSize.sm, .bold))
                .foregroundStyle(ThemeColor.violetText.color)
                .accessibilityAddTraits(.isHeader)
            // Yüksekliği en uzun sayfa belirler; sayfa çevrilince pencere oynamaz
            ZStack { ForEach(items, id: \.title) { pageView($0) } }
                .hidden()
                .frame(maxWidth: .infinity)
                .overlay {
                    TabView(selection: $page) {
                        ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                            pageView(item).frame(maxHeight: .infinity, alignment: .top).tag(i)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            dots
            HStack(spacing: Space.s2_5) {
                AppButton(WhatsNew.leftTitle(page: page), variant: .secondary, block: true) {
                    if WhatsNew.isLast(page) { onClose() } else { withAnimation { page += 1 } }
                }
                AppButton(WhatsNew.tryIt, block: true) { onTry(items[page]) }
                    .accessibilityLabel(WhatsNew.tryLabel(items[page]))
            }
            .padding(.horizontal, Space.s5)
        }
        .padding(.top, Space.s6)
        .padding(.bottom, Space.s4)
    }

    private func pageView(_ item: WhatsNewItem) -> some View {
        VStack(spacing: Space.s2) {
            WhatsNewArt(target: item.target).padding(.bottom, Space.s2)
            Text(item.title).font(.ui(FontSize.xl, .heavy)).foregroundStyle(ThemeColor.text.color)
            Text(item.text)
                .font(.ui(FontSize.md))
                .foregroundStyle(ThemeColor.textMuted.color)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Space.s5)
        .accessibilityElement(children: .combine)
    }

    private var dots: some View {
        HStack(spacing: Space.s1_5) {
            ForEach(items.indices, id: \.self) { i in
                Capsule()
                    .fill(i == page ? PaletteColor.violet500.color : ThemeColor.fillStronger.color)
                    // Nokta ölçüsü (ölçekten değil): açık sayfa 18, ötekiler 6
                    .frame(width: i == page ? 18 : 6, height: 6)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: page)
        .accessibilityElement()
        .accessibilityLabel(WhatsNew.position(page))
    }
}

/// Yeniliğin çizimi: uygulamadaki gerçek parçalardan (nota grupları, çember, paylaşılan mesaj); süs, okunmaz
private struct WhatsNewArt: View {
    let target: WhatsNewTarget

    var body: some View {
        Group {
            switch target {
            case .rhythm: rhythm
            case .fifths: fifths
            case .challenge: message
            }
        }
        // Çizim alanı (ölçekten değil): üç sayfada aynı
        .frame(maxWidth: .infinity)
        .frame(height: 190)
        .background(RoundedRectangle(cornerRadius: Radius.lg).fill(tint.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(tint.opacity(0.25), lineWidth: 1))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var tint: PaletteColor {
        switch target {
        case .rhythm: CategoryColor.rhythm.base
        case .fifths: PaletteColor.violet500
        case .challenge: PaletteColor.green500
        }
    }

    private var rhythm: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            ForEach(WhatsNew.samplePatterns, id: \.city) { p in
                HStack(spacing: Space.s3) {
                    DrawingView(drawing: NotationLayout.rhythmFigure(p.beat)).frame(width: 64)
                    Text(p.syllables.joined(separator: "·"))
                        .font(.uiFixed(FontSize.lg, .bold))
                        .foregroundStyle(ThemeColor.text.color)
                }
            }
        }
    }

    /// Dersteki çember, küçültülmüş (yazıları orantılı kalsın)
    private var fifths: some View {
        FifthsCircle(selected: CircleOfFifths.initialSlot) { _ in }
            .frame(width: 300, height: 300)
            .scaleEffect(0.57)
            .frame(width: 171, height: 171)
    }

    private var message: some View {
        Text(WhatsNew.sampleMessage)
            .font(.uiFixed(FontSize.sm, .semibold))
            .lineSpacing(Space.s1_5)
            .foregroundStyle(ThemeColor.text.color)
            .multilineTextAlignment(.leading)
            .fixedSize()
            .padding(Space.s4)
            .background(RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.surface.color))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(ThemeColor.border.color, lineWidth: 1))
    }
}
