// "Solfado'da yenilikler" penceresi (yenilikler.md): güncellemeden sonra Ana sayfanın ortasında bir kez. Kullanan: AppRoot.
// Metinler SolvatoCore WhatsNew; çerçeve ve düğmeler turdan çıkış onayıyla aynı (Shell DialogCard, DialogButton).
import SolvatoCore
import SwiftUI

struct WhatsNewDialog: View {
    let onClose: () -> Void
    let onTry: () -> Void

    var body: some View {
        DialogCard(label: WhatsNew.title) {
            Text(WhatsNew.title)
                .font(.ui(FontSize.md, .bold))
                .foregroundStyle(ThemeColor.text.color)
                .padding(.bottom, Space.s3)
                .accessibilityAddTraits(.isHeader)
            // Büyük yazıda sığmazsa liste kayar, düğmeler ekranda kalır
            ViewThatFits(in: .vertical) {
                list
                ScrollView { list }
            }
            .padding(.bottom, Space.s4)
            HStack(spacing: Space.s2_5) {
                DialogButton(title: WhatsNew.close, primary: false, action: onClose)
                DialogButton(title: WhatsNew.tryIt, primary: true, action: onTry)
            }
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            ForEach(WhatsNew.items, id: \.title) { item in
                HStack(alignment: .firstTextBaseline, spacing: Space.s2_5) {
                    Text(item.emoji).font(.ui(FontSize.md)).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Space.s0_5) {
                        Text(item.title).font(.ui(FontSize.sm, .bold)).foregroundStyle(ThemeColor.text.color)
                        Text(item.text).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.textMuted.color)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
