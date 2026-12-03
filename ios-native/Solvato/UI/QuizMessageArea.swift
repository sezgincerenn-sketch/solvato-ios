// Soru kartının hemen altındaki sabit mesaj alanı ve kartın sağ üstündeki "İpucu" düğmesi (kullanici-testi-revize-2.md
// §2). Alanın yüksekliği hep ayrılır, içi değişir: ipucu (amber), "Doğru! …" (yeşil), yanlış ya da süre doldu (kırmızı
// kutu ve açıklama). Uzun yazı alanın içinde kayar; kart ve cevap alanı yer değiştirmez. İçerik SolvatoCore QuizMessage.
// Kullananlar: QuizScreen, ChordQuizScreen.
import SolvatoCore
import SwiftUI

struct QuizMessageArea: View {
    let message: QuizMessage
    /// Telefon yan çevrilmiş klavyeli soruda: kalan yükseklik kadar (en az 44 pt), içi kayar
    var flexible = false
    /// Ayrılan yükseklik (büyük yazıda büyür)
    @ScaledMetric(relativeTo: .body) private var height: Double = 92

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(message)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.automatic)
        .frame(minHeight: flexible ? 44 : height, maxHeight: flexible ? .infinity : height)
        .animation(.easeOut(duration: 0.18), value: message)
    }

    @ViewBuilder
    private var content: some View {
        switch message {
        case .none:
            Color.clear.frame(height: 1).accessibilityHidden(true)
        case let .hint(t):
            Text(t)
                .font(.ui(FontSize.sm, .medium))
                .foregroundStyle(ThemeColor.amberText.color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, Space.s2)
                .padding(.horizontal, Space.s3_5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: Radius.md).fill(PaletteColor.amber500.opacity(0.1)))
                .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(PaletteColor.amber500.opacity(0.25), lineWidth: 1))
                .slideUpOnAppear()
        case let .correct(t):
            HStack(spacing: Space.s2) {
                Icon(.check, size: 18, strokeWidth: 2.4)
                Text(t).font(.ui(FontSize.md, .bold)).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(ThemeColor.greenText.color)
            .padding(.vertical, Space.s2_5)
            .padding(.horizontal, Space.s3_5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(PaletteColor.green500.opacity(0.12)))
            .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(PaletteColor.green500.opacity(0.35), lineWidth: 1))
            .accessibilityElement(children: .combine)
            .popInOnAppear()
        case let .wrong(your, correct, octave, detail):
            redBox(head: headline(your: your, timeout: false, correct: correct), octave: octave, detail: detail)
        case let .timeout(correct, detail):
            redBox(head: headline(your: nil, timeout: true, correct: correct), octave: nil, detail: detail)
        }
    }

    /// "Senin cevabın: Fa · Doğru cevap: Sol" / "Süre doldu · Doğru cevap: Sol"
    private func headline(your: String?, timeout: Bool, correct: String) -> Text {
        let size = FontSize.md
        var t = Text(verbatim: "")
        if timeout {
            t = Text(QuizMessage.timeoutPrefix).foregroundStyle(ThemeColor.redText.color).font(.ui(size, .bold))
                + Text(verbatim: " · ").foregroundStyle(ThemeColor.textMuted.color).font(.ui(size))
        } else if let y = your {
            t = Text(QuizMessage.yourAnswerPrefix).foregroundStyle(ThemeColor.textMuted.color).font(.ui(size, .semibold))
                + Text(y).foregroundStyle(ThemeColor.redText.color).font(.ui(size, .bold))
                + Text(verbatim: " · ").foregroundStyle(ThemeColor.textMuted.color).font(.ui(size))
        }
        // Etiketler gri, yanlış cevap kırmızı, doğru cevap yeşil (Ceren, 2 Aralık: kırmızı "Doğru cevap" kafa karıştırıyordu)
        return t + Text(QuizMessage.correctPrefix).foregroundStyle(ThemeColor.textMuted.color).font(.ui(size, .semibold))
            + Text(correct).foregroundStyle(ThemeColor.greenText.color).font(.ui(size, .bold))
    }

    private func redBox(head: Text, octave: String?, detail: String) -> some View {
        VStack(alignment: .leading, spacing: Space.s0_5) {
            head
            if let o = octave {
                Text(o).font(.ui(FontSize.sm, .semibold)).foregroundStyle(ThemeColor.amberText.color)
            }
            Text(detail).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.textMuted.color)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, Space.s2_5)
        .padding(.horizontal, Space.s3_5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.md).fill(PaletteColor.red500.opacity(0.08)))
        .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(PaletteColor.red500.opacity(0.22), lineWidth: 1))
        .accessibilityElement(children: .combine)
        .slideUpOnAppear()
    }
}

/// Soru kartının sağ üst köşesindeki "💡 İpucu" düğmesi; açıkken amber. VoiceOver: "İpucu, kapalı/açık".
struct HintButton: View {
    let on: Bool
    let action: () -> Void

    var body: some View {
        Button { withAnimation(.easeOut(duration: 0.18)) { action() } } label: {
            HStack(spacing: Space.s1) {
                Icon(.bulb, size: 14)
                Text("İpucu")
            }
            .font(.ui(FontSize.sm, .semibold))
            .foregroundStyle((on ? ThemeColor.amberText : ThemeColor.textMuted).color)
            .padding(.vertical, Space.s1_5)
            .padding(.horizontal, Space.s3)
            .background(Capsule().fill(on ? PaletteColor.amber500.opacity(0.2) : ThemeColor.fillStrong.color))
            .overlay(Capsule().strokeBorder(on ? PaletteColor.amber500.opacity(0.45) : ThemeColor.border.color, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("İpucu")
        .accessibilityValue(AccessibilityText.hintState(on))
    }
}
