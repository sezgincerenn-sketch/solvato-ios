// Hesap ekranları (docs/ozellikler/hesap.md): "İlerlemen kaybolmasın" sayfası (tanıtım adımı, tanıtımın ilk ekranındaki
// "Giriş yap" ve Profil / Ayarlar'daki "Hesap aç" aynı görünümü kullanır), yaş sorusu, Profil'deki hesap kartı ve
// Ayarlar › Hesap. Yazılar SolvatoCore AccountText'te; akış AccountService'te. Hesap kapalıyken hiçbiri görünmez.
import AuthenticationServices
import SolvatoCore
import SwiftUI

/// Apple / Google düğmeleri, Misafir ya da Geri, yaş sorusu
struct AccountChoice: View {
    enum Mode {
        /// Tanıtımın adımı: altta "Misafir olarak devam et"
        case onboarding
        /// Tanıtımın ilk ekranından ya da Profil / Ayarlar'dan: altta "‹ Geri"
        case page
    }

    let mode: Mode
    /// Misafir devam eder (Misafir düğmesi ya da 13 yaş altı "Tamam")
    let onGuest: () -> Void
    /// Hesaba girildi ya da hesap açıldı
    let onDone: (AccountService.Outcome) -> Void

    @Environment(AccountService.self) private var account
    @State private var pending: AccountService.Pending?
    @State private var tooYoung = false
    @State private var message: String?
    @State private var year = AccountChoice.thisYear
    @State private var showPrivacy = false

    private static var thisYear: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }
    private var currentYear: Int { Self.thisYear }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if tooYoung {
                tooYoungView
            } else if pending != nil {
                ageView
            } else {
                chooseView
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(account.busy)
    }

    // MARK: Apple / Google
    private var chooseView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s3) {
                    heading(AccountText.title)
                    paragraph(AccountText.body)
                    privacyNotice
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Space.s2)
                .padding(.bottom, Space.s5)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: Space.s3) {
                if let message {
                    Text(message)
                        .font(.ui(FontSize.sm))
                        .foregroundStyle(ThemeColor.redText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                AppleButton { run(.apple) }
                    .frame(height: 52)
                AppButton(AccountText.google, variant: .secondary, size: .lg, block: true) { run(.google) }
                switch mode {
                case .onboarding:
                    AppButton(AccountText.guest, variant: .ghost, size: .lg, block: true, action: onGuest)
                    Text(AccountText.guestNote)
                        .font(.ui(FontSize.sm))
                        .foregroundStyle(ThemeColor.textMuted.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                case .page:
                    AppButton("‹ Geri", variant: .ghost, size: .lg, block: true, action: onGuest)
                        .accessibilityLabel("Geri")
                }
            }
            .overlay { if account.busy { ProgressView().controlSize(.large) } }
        }
    }

    /// Gizlilik duyurusu: ne saklandığı ve gizlilik politikasına bağlantı
    private var privacyNotice: some View {
        VStack(alignment: .leading, spacing: Space.s2) {
            Text(AccountText.privacyNote)
                .font(.ui(FontSize.sm))
                .foregroundStyle(ThemeColor.textMuted.color)
                .lineHeight(1.45, size: FontSize.sm)
                .fixedSize(horizontal: false, vertical: true)
            Button(AccountText.privacyLink + " ›") { showPrivacy = true }
                .font(.ui(FontSize.sm, .semibold))
                .foregroundStyle(ThemeColor.violetText.color)
                .frame(minHeight: Touch.min)
                .accessibilityLabel(AccountText.privacyLink)
        }
        .padding(Space.s3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fill.color))
        .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(ThemeColor.border.color, lineWidth: 1))
        .padding(.top, Space.s2)
        .sheet(isPresented: $showPrivacy) {
            NavigationStack {
                Group {
                    if let m = account.appModel { LegalScreen(model: m, page: .privacy) }
                }
                .navigationTitle("Gizlilik")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Button(AccountText.close) { showPrivacy = false } }
                }
            }
        }
    }

    private func run(_ p: AccountProvider) {
        message = nil
        Task {
            let out = await account.signIn(p)
            switch out {
            case .signedIn, .created: onDone(out)
            case let .needsAge(pend): pending = pend
            case .cancelled: break  // aynı sayfada kalınır, mesaj yok
            case .offline: message = AccountText.offline
            case .failed: message = AccountText.failed
            }
        }
    }

    // MARK: Yaş
    private var ageView: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            heading(AccountText.ageTitle)
            paragraph(AccountText.ageBody)
            Picker(AccountText.ageTitle, selection: $year) {
                ForEach(AccountAge.years(currentYear: currentYear), id: \.self) { y in
                    Text(verbatim: String(y)).font(.ui(FontSize.lg, .semibold)).tag(y)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(AccountText.yearLabel(year))
            if let message {
                Text(message).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.redText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            AppButton(AccountText.ageContinue, size: .lg, block: true) { confirmAge() }
                .overlay { if account.busy { ProgressView() } }
        }
    }

    private func confirmAge() {
        guard let p = pending else { return }
        // Doğum yılı yalnız burada kontrol edilir; 13 yaş altında sunucuya hiçbir şey gitmez
        guard AccountAge.isOldEnough(birthYear: year, currentYear: currentYear) else {
            tooYoung = true
            return
        }
        message = nil
        Task {
            let out = await account.create(p)
            switch out {
            case .created, .signedIn: onDone(out)
            case .offline: message = AccountText.offline
            default: message = AccountText.failed
            }
        }
    }

    private var tooYoungView: some View {
        VStack(alignment: .leading, spacing: Space.s4) {
            Spacer(minLength: 0)
            paragraph(AccountText.tooYoung)
            Spacer(minLength: 0)
            AppButton(AccountText.tooYoungOk, size: .lg, block: true, action: onGuest)
        }
    }

    private func heading(_ s: String) -> some View {
        Text(s).font(.ui(FontSize.xl, .heavy)).tracking(em: -0.03, size: FontSize.xl).foregroundStyle(ThemeColor.text.color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func paragraph(_ s: String) -> some View {
        Text(s).font(.ui(FontSize.md)).foregroundStyle(ThemeColor.textMuted.color).lineHeight(1.5, size: FontSize.md)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Apple'ın standart "Apple ile devam et" düğmesi: açık temada siyah, koyu temada beyaz
private struct AppleButton: View {
    let action: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        AppleButtonRepresentable(style: scheme == .dark ? .white : .black, action: action)
            .id(scheme)
            .accessibilityLabel(AccountText.apple)
    }
}

private struct AppleButtonRepresentable: UIViewRepresentable {
    let style: ASAuthorizationAppleIDButton.Style
    let action: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(action: action) }

    func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
        let b = ASAuthorizationAppleIDButton(authorizationButtonType: .continue, authorizationButtonStyle: style)
        b.cornerRadius = Radius.lg
        b.addTarget(context.coordinator, action: #selector(Coordinator.tap), for: .touchUpInside)
        return b
    }

    func updateUIView(_ v: ASAuthorizationAppleIDButton, context: Context) { context.coordinator.action = action }

    @MainActor final class Coordinator: NSObject {
        var action: () -> Void
        init(action: @escaping () -> Void) { self.action = action }
        @objc func tap() { action() }
    }
}

/// Profil ve Ayarlar'dan açılan "Hesap aç" sayfası (tam ekran; iPad'de 680 pt sütun)
struct AccountPage: View {
    let onClose: () -> Void

    var body: some View {
        AccountChoice(mode: .page, onGuest: onClose) { _ in onClose() }
            .padding(.top, Space.s6)
            .padding(.horizontal, 20)
            .padding(.bottom, Space.s6)
            .frame(maxWidth: Metrics.tabletColumn)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ThemeColor.bg.color.ignoresSafeArea())
    }
}

/// Profil kartının altındaki hesap kartı: Misafire "Hesap aç", hesaplıya giriş türü ve eşitleme durumu
struct ProfileAccountCard: View {
    @Environment(AccountService.self) private var account
    @State private var open = false

    var body: some View {
        if account.enabled {
            let shape = RoundedRectangle(cornerRadius: Radius.lg)
            Group {
                if let r = account.record {
                    row(title: AccountText.signedIn(r.provider), sub: AccountText.status(account.status), chevron: false)
                        .accessibilityElement(children: .combine)
                } else {
                    Button { open = true } label: { row(title: AccountText.openTitle, sub: AccountText.openSub, chevron: true) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                }
            }
            .padding(Space.s4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ThemeColor.fill.color, in: shape)
            .overlay(shape.strokeBorder(ThemeColor.border.color, lineWidth: 1))
            .fullScreenCover(isPresented: $open) { AccountPage { open = false } }
        }
    }

    private func row(title: String, sub: String, chevron: Bool) -> some View {
        HStack(spacing: Space.s3) {
            Icon(.users, size: 18)
                .foregroundStyle(ThemeColor.violetText.color)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fillStrong.color))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.ui(FontSize.md, .bold)).foregroundStyle(ThemeColor.text.color)
                Text(sub).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.textMuted.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if chevron { Text("›").foregroundStyle(ThemeColor.textMuted.color).accessibilityHidden(true) }
        }
        .contentShape(Rectangle())
    }
}

/// Ayarlar › Hesap (Diğer'in üstünde): Misafire "Hesap aç"; hesaplıya Çıkış yap ve Hesabı sil (onaylı)
struct SettingsAccountGroup: View {
    @Environment(AccountService.self) private var account
    @State private var open = false
    @State private var confirmSignOut = false
    @State private var confirmDelete = false
    @State private var error: String?

    var body: some View {
        if account.enabled {
            VStack(alignment: .leading, spacing: 0) { group }
                .fullScreenCover(isPresented: $open) { AccountPage { open = false } }
                .alert(AccountText.signOutConfirm, isPresented: $confirmSignOut) {
                    Button(AccountText.signOut, role: .destructive) {
                        Task { error = await account.signOut() ? nil : AccountText.signOutOffline }
                    }
                    Button(AccountText.cancel, role: .cancel) {}
                }
                .alert(AccountText.deleteConfirm, isPresented: $confirmDelete) {
                    Button(AccountText.delete, role: .destructive) {
                        Task { error = await account.deleteAccount() ? nil : AccountText.deleteFailed }
                    }
                    Button(AccountText.cancel, role: .cancel) {}
                }
        }
    }

    @ViewBuilder
    private var group: some View {
            SettingsGroup(title: AccountText.settingsGroup) {
                if account.isSignedIn {
                    LinkRow(title: AccountText.signOut) { confirmSignOut = true }
                    SettingsDivider()
                    Button { confirmDelete = true } label: {
                        Text(AccountText.delete)
                            .font(.ui(FontSize.md, .semibold))
                            .foregroundStyle(ThemeColor.redText.color)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 50)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    LinkRow(title: AccountText.openTitle) { open = true }
                }
            }
            if let error {
                Text(error).font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.redText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
                    .padding(.top, 8)
            }
    }
}
