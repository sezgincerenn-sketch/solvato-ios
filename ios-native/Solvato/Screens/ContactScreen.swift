// Yardım ve destek › Bize yaz, telefonda e-posta uygulaması yoksa (veri-kullanici-hesabinda.md): adres ve "Kopyala".
// Uygulama varsa bu ekran açılmaz (Support/MailOpener). Metinler SolvatoCore SupportContent'te.
import SolvatoCore
import SwiftUI

struct ContactScreen: View {
    let model: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s4) {
                Text(SupportContent.noMail)
                    .font(.ui(FontSize.md))
                    .foregroundStyle(ThemeColor.textSecondary.color)
                    .fixedSize(horizontal: false, vertical: true)
                SupportAddress()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.s5)
            .padding(.top, Space.s2)
            .padding(.bottom, Space.s8)
        }
        .scrollIndicators(.hidden)
        .background(ThemeColor.bg.color)
    }
}
