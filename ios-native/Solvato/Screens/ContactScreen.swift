// Ayarlar › Yardım ve destek › Bize yaz (kullanici-testi-revize-2.md §4): uygulama içinde mesaj formu; adresimiz hiçbir
// yerde görünmez. Mesaj kutusu (en çok 1000 karakter, sayaç), isteğe bağlı e-posta ve 13 yaş notu, "Gönder" (mesaj boşken
// pasif). Gönderilince teşekkür ve form temizlenir; internet yoksa metin kalır. Metinler ve denetim SolvatoCore
// SupportContent'te (testli); gönderim Support/SupportNetwork.
import SolvatoCore
import SwiftUI

struct ContactScreen: View {
    let model: AppModel
    @State private var message = ""
    @State private var email = ""
    @State private var sending = false
    @State private var result: SupportSendResult?
    @FocusState private var focus: Field?

    private enum Field { case message, email }

    var body: some View {
        let emailOK = SupportContent.isValidEmail(email)
        let canSend = SupportContent.canSend(message: message, email: email) && !sending
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s4) {
                Text(SupportContent.intro)
                    .font(.ui(FontSize.md))
                    .foregroundStyle(ThemeColor.textSecondary.color)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Space.s2) {
                    label(SupportContent.messageLabel)
                    TextField(
                        "", text: $message,
                        prompt: Text(SupportContent.messagePlaceholder).foregroundStyle(ThemeColor.textFaint.color), axis: .vertical
                    )
                    .lineLimit(6...12)
                    .font(.ui(FontSize.md))
                    .foregroundStyle(ThemeColor.text.color)
                    .focused($focus, equals: .message)
                    .onChange(of: message) { _, v in
                        let l = SupportContent.limited(v)
                        if l != v { message = l }
                        if result != nil && !(result == .sent && v.isEmpty) { result = nil }
                    }
                    .accessibilityLabel(SupportContent.messageLabel)
                    .modifier(FieldBox(error: false))
                    Text(SupportContent.counter(message))
                        .font(.mono(FontSize.xs))
                        .foregroundStyle(ThemeColor.textSubtle.color)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .accessibilityLabel("\(message.count) karakter, en çok \(SupportContent.maxLength)")
                }

                VStack(alignment: .leading, spacing: Space.s2) {
                    label(SupportContent.emailLabel)
                    TextField("", text: $email, prompt: Text(SupportContent.emailPlaceholder).foregroundStyle(ThemeColor.textFaint.color))
                        .font(.ui(FontSize.md))
                        .foregroundStyle(ThemeColor.text.color)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($focus, equals: .email)
                        .onChange(of: email) { _, v in
                            if v.count > SupportContent.emailMaxLength { email = String(v.prefix(SupportContent.emailMaxLength)) }
                        }
                        .accessibilityLabel(SupportContent.emailLabel)
                        .modifier(FieldBox(error: !emailOK))
                    if !emailOK {
                        Text(SupportContent.emailInvalid).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.redText.color)
                    }
                    Text(SupportContent.emailNote)
                        .font(.ui(FontSize.sm))
                        .foregroundStyle(ThemeColor.textMuted.color)
                        .fixedSize(horizontal: false, vertical: true)
                }

                AppButton(sending ? SupportContent.sending : SupportContent.send, block: true, disabled: !canSend, action: send)

                if let r = result {
                    Text(SupportContent.resultText(r))
                        .font(.ui(FontSize.sm, .semibold))
                        .foregroundStyle((r == .sent ? ThemeColor.greenText : ThemeColor.redText).color)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, Space.s2_5)
                        .padding(.horizontal, Space.s3_5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.md).fill((r == .sent ? PaletteColor.green500 : PaletteColor.red500).opacity(0.1)))
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Space.s5)
            .padding(.top, Space.s2)
            .padding(.bottom, Space.s8)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollIndicators(.hidden)
        .background(ThemeColor.bg.color)
    }

    private func label(_ t: String) -> some View {
        Text(t).font(.ui(FontSize.sm, .semibold)).foregroundStyle(ThemeColor.textSecondary.color)
    }

    private func send() {
        guard SupportContent.canSend(message: message, email: email), !sending else { return }
        focus = nil
        sending = true
        result = nil
        Task { @MainActor in
            let r = await SupportNetwork.send(message: message, email: email)
            sending = false
            withAnimation(.easeOut(duration: 0.2)) { result = r }
            if SupportContent.clearsForm(r) {
                message = ""
                email = ""
            }
            Announce.post(SupportContent.resultText(r))
        }
    }
}

/// Form kutusu: dolgu, köşe ve çerçeve (hatalıysa kırmızı)
private struct FieldBox: ViewModifier {
    let error: Bool

    func body(content: Content) -> some View {
        content
            .padding(.vertical, Space.s3)
            .padding(.horizontal, Space.s3_5)
            .frame(minHeight: 44)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fillStrong.color))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(error ? PaletteColor.red500.color : ThemeColor.borderStrong.color, lineWidth: 1.5))
    }
}
