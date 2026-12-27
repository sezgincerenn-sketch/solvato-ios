// Destek adresi ve "Kopyala": Yardım ve destek'te "Bize yaz"ın altında her zaman (Mail çalışmıyorsa da ulaşılsın), e-posta
// uygulaması yokken açılan ContactScreen'de. Metinler SolvatoCore SupportContent'te.
import SolvatoCore
import SwiftUI
import UIKit

struct SupportAddress: View {
    var variant: ButtonVariant = .primary
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            Text(SupportContent.address)
                .font(.ui(FontSize.md, .semibold))
                .foregroundStyle(ThemeColor.text.color)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            AppButton(copied ? SupportContent.copied : SupportContent.copy, variant: variant, block: true) {
                UIPasteboard.general.string = SupportContent.address
                copied = true
                Announce.post(SupportContent.copied)
            }
        }
    }
}
