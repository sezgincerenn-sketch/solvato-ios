// Hesap ekranları (docs/ozellikler/hesap.md, Revize 1): uygulamanın ilk ekranı olan karşılama (Misafir / Google / Apple),
// Ayarlar › Hesap › "Hesap aç" sayfası ("İlerlemen kaybolmasın"), ikisinin ortak yaş sorusu ve Ayarlar › Hesap kartı.
// Yazılar SolvatoCore AccountText'te; akış AccountService'te. Hesap kapalıyken hiçbiri görünmez.
import SolvatoCore
import SwiftUI

/// Apple / Google düğmeleri, Misafir ya da Geri, yaş sorusu
struct AccountChoice: View {
    enum Mode {
        /// Karşılama (ilk ekran): ortada logo, "Misafir olarak devam et" ana düğme, sonra Google ve Apple
        case welcome
        /// Ayarlar › Hesap aç: duyuru kutusu, Apple ve Google, altta "‹ Geri"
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
    /// Google'ın sayfasından önceki açıklama (Drive kutusu)
    @State private var askDrive = false
    @State private var driveDenied = false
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
            } else if mode == .welcome {
                welcomeView
            } else {
                chooseView
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(account.busy)
        .sheet(isPresented: $showPrivacy) { privacySheet }
        .alert(AccountText.driveAskTitle, isPresented: $askDrive) {
            Button(AccountText.driveAskContinue) { run(.google) }
            Button(AccountText.cancel, role: .cancel) {}
        } message: {
            Text(AccountText.driveAskBody)
        }
        .alert(AccountText.driveDenied, isPresented: $driveDenied) {
            Button(AccountText.retry) { run(.google) }
            Button(AccountText.cancel, role: .cancel) {}
        }
    }

    // MARK: Karşılama
    /// Kısa ekranda ve büyük yazıda kayar; yer varsa içerik ekranı doldurur (logo ortada, bağlantı en altta)
    private var welcomeView: some View {
        GeometryReader { g in
            ScrollView {
                VStack(spacing: Space.s3) {
                    Spacer(minLength: Space.s5)
                    LogoMark(size: 72)
                        .accessibilityHidden(true)
                        .padding(.bottom, Space.s2)
                    Text(AccountText.welcomeTitle)
                        .font(.ui(FontSize.xxl, .heavy))
                        .tracking(em: -0.03, size: FontSize.xxl)
                        .foregroundStyle(ThemeColor.text.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(AccountText.welcomeBody)
                        .font(.ui(FontSize.md))
                        .foregroundStyle(ThemeColor.textMuted.color)
                        .lineHeight(1.5, size: FontSize.md)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: Space.s6)
                    AppButton(AccountText.guest, size: .lg, block: true, action: onGuest)
                    note(AccountText.guestNote).padding(.bottom, Space.s3)
                    errorText
                    GoogleButton { askDrive = true }
                    AppleButton { run(.apple) }
                    note(AccountText.mergeNote)
                    Spacer(minLength: Space.s4)
                    Button(AccountText.privacyPolicy) { showPrivacy = true }
                        .font(.ui(FontSize.sm, .semibold))
                        .foregroundStyle(ThemeColor.violetText.color)
                        .frame(minHeight: Touch.min)
                }
                .frame(maxWidth: .infinity, minHeight: g.size.height)
                .overlay { if account.busy { ProgressView().controlSize(.large) } }
            }
            .scrollBounceBehavior(.basedOnSize)
            // Mor düğmenin parıltısı kaydırma alanının kenarında düz kesilmesin
            .scrollClipDisabled()
        }
    }

    private func note(_ s: String) -> some View {
        Text(s)
            .font(.ui(FontSize.sm))
            .foregroundStyle(ThemeColor.textMuted.color)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var errorText: some View {
        if let message {
            Text(message)
                .font(.ui(FontSize.sm))
                .foregroundStyle(ThemeColor.redText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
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
                errorText
                AppleButton { run(.apple) }
                GoogleButton { askDrive = true }
                AppButton("‹ Geri", variant: .ghost, size: .lg, block: true, action: onGuest)
                    .accessibilityLabel("Geri")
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
    }

    /// Gizlilik metni (karşılamadaki bağlantı ve Hesap aç sayfasındaki duyuru)
    private var privacySheet: some View {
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

    private func run(_ p: AccountProvider) {
        message = nil
        Task {
            let out = await account.signIn(p)
            switch out {
            case .signedIn, .created: onDone(out)
            case let .needsAge(pend): pending = pend
            case .driveDenied: driveDenied = true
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
        // Doğum yılı yalnız burada kontrol edilir; 13 yaş altında buluta hiçbir şey yazılmaz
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

/// "Google ile devam et": çerçeveli düğme, solunda Google'ın renkli "G" logosu (Assets GoogleG; Google'ın giriş düğmesi
/// kuralı: logo değiştirilmez, yalnız beyaz/koyu zeminde)
private struct GoogleButton: View {
    let action: () -> Void

    var body: some View {
        AppButton(AccountText.google, variant: .secondary, size: .lg, block: true, action: action) {
            Image("GoogleG")
                .resizable()
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
        }
        .accessibilityLabel(AccountText.google)
    }
}

/// "Apple ile devam et": diğer giriş düğmeleriyle aynı yükseklik, köşe ve yazı (AppButton .lg ölçüleri). Apple'ın giriş
/// düğmesi kuralına uygun özel düğme: Apple logosu (SF Symbols) + metin; açık temada siyah, koyu temada beyaz.
private struct AppleButton: View {
    let action: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            HStack(spacing: Space.s2) {
                Image(systemName: "apple.logo").accessibilityHidden(true)
                Text(AccountText.apple)
            }
            .font(.ui(FontSize.md, .bold))
            .foregroundStyle(dark ? PaletteColor.black.color : PaletteColor.white.color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Space.s4)
            .padding(.horizontal, Space.s5)
            .background(RoundedRectangle(cornerRadius: Radius.lg).fill(dark ? PaletteColor.white.color : PaletteColor.black.color))
            .contentShape(RoundedRectangle(cornerRadius: Radius.lg))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AccountText.apple)
    }
}

/// Ayarlar › Hesap'tan açılan "Hesap aç" sayfası (tam ekran; iPad'de 680 pt sütun)
struct AccountPage: View {
    let onClose: () -> Void

    var body: some View {
        AccountChoice(mode: .page, onGuest: onClose) { _ in onClose() }
            .padding(.top, Space.s6)
            .padding(.horizontal, Space.s5)
            .padding(.bottom, Space.s6)
            .frame(maxWidth: Metrics.tabletColumn)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ThemeColor.bg.color.ignoresSafeArea())
    }
}

/// Ayarlar › Hesap (Diğer'in üstünde): Misafire "Hesap aç"; hesaplıya giriş türü, eşitleme durumu ve ilerlemenin nerede saklandığı, Çıkış yap ve
/// Hesabı sil (onaylı)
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
                        Task { error = await account.signOut() }
                    }
                    Button(AccountText.cancel, role: .cancel) {}
                }
                .alert(AccountText.deleteConfirm(account.record?.provider ?? .google), isPresented: $confirmDelete) {
                    Button(AccountText.delete, role: .destructive) {
                        Task { error = await account.deleteAccount() }
                    }
                    Button(AccountText.cancel, role: .cancel) {}
                }
        }
    }

    @ViewBuilder
    private var group: some View {
            SettingsGroup(title: AccountText.settingsGroup) {
                if let r = account.record {
                    InfoRow(
                        title: AccountText.statusLine(r.provider, account.status),
                        sub: [AccountText.storage(r.provider, account.status), account.problem].compactMap { $0 }.joined(separator: "\n"))
                    if account.status == .needsMove {
                        SettingsDivider()
                        LinkRow(title: AccountText.moveRow) { account.askMove = true }
                    }
                    SettingsDivider()
                    LinkRow(title: AccountText.signOut) { confirmSignOut = true }
                    SettingsDivider()
                    Button { confirmDelete = true } label: {
                        Text(AccountText.delete)
                            .font(.ui(FontSize.md, .semibold))
                            .foregroundStyle(ThemeColor.redText.color)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, Space.s3)
                            .padding(.horizontal, Space.s3_5)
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
                    .padding(.horizontal, Space.s1)
                    .padding(.top, Space.s2)
            }
    }
}
