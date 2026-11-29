// Hesap (docs/ozellikler/hesap.md): ayarlar (sunucu adresi), oturum durumu, yaş kontrolü, sunucu isteklerinin gövdeleri
// ve yanıtları, karşılama ekranının kuralı, Apple/Google adından öneri, kullanıcıya görünen metinler. Ağ ve Apple/Google
// pencereleri Solvato/Account/ altında; ekranlar Solvato/Account/AccountViews.swift (karşılama, Hesap aç, Ayarlar ›
// Hesap). Sunucunun sözleşmesi docs/ozellikler/hesap-api.md.
import Foundation

/// Hesap özelliğinin ayarları. Sunucu adresi ve Google istemci kimliği girilene kadar hesap kapalı: hiçbir hesap ekranı
/// görünmez, uygulama bugünkü gibi (Misafir) çalışır, ağ kodu çağrılmaz.
public enum AccountConfig {
    /// Kendi sunucumuz (Cloudflare Worker, solvato-admin). Güvenlik taraması yalnız `*.workers.dev` adresine izin
    /// verir. nil yapılırsa hesap kapanır.
    public static let serverBase: String? = "https://solvato.solfado.workers.dev"
    /// Google Cloud Console'daki iOS OAuth istemcisinin kimliği ("…apps.googleusercontent.com")
    public static let googleClientId: String? = "874226265896-9s7gfduaiv1bo0kbo25q0pd30hq1aqoe.apps.googleusercontent.com"

    public static var enabled: Bool { serverBase != nil && googleClientId != nil }

    /// Google'ın giriş sayfası (sistemin güvenli tarayıcı penceresinde açılır; uygulama Google'a istek göndermez)
    public static let googleAuthorize = "https://accounts.google.com/o/oauth2/v2/auth"

    /// iOS istemcisinin dönüş adresi: kimliğin ters yazımı ("com.googleusercontent.apps.123-abc:/oauth2redirect")
    public static func googleRedirect(clientId: String) -> (scheme: String, uri: String) {
        let scheme = clientId.split(separator: ".").reversed().joined(separator: ".")
        return (scheme, scheme + ":/oauth2redirect")
    }

    /// Google giriş sayfasının adresi (OAuth + PKCE). Kimlik ve ad istenir (openid profile; ad yalnız yeni hesapta
    /// telefona öneri olarak gelir, sunucuda saklanmaz); e-posta istenmez.
    public static func googleAuthURL(clientId: String, challenge: String, state: String) -> URL? {
        var c = URLComponents(string: googleAuthorize)
        c?.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: googleRedirect(clientId: clientId).uri),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid profile"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "prompt", value: "select_account"),
        ]
        return c?.url
    }

    /// Google'ın dönüş adresinden kod (state tutmazsa ya da hata varsa nil)
    public static func googleCode(from url: URL, state: String) -> String? {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        guard items.first(where: { $0.name == "state" })?.value == state else { return nil }
        return items.first { $0.name == "code" }?.value
    }
}

public enum AccountProvider: String, Sendable, CaseIterable {
    case apple, google
}

/// Telefondaki hesap kaydı (`solvato_account_v1`). Oturum anahtarı burada değil, Keychain'de.
public struct AccountRecord: Equatable, Sendable {
    public static let storageKey = "solvato_account_v1"
    public var provider: AccountProvider
    /// Apple kimliği (kimlik iptalini açılışta sormak için; Google'da boş)
    public var appleUser: String

    public init(provider: AccountProvider, appleUser: String = "") {
        self.provider = provider
        self.appleUser = appleUser
    }

    public var json: JSON {
        .object(OrderedMap([("provider", .string(provider.rawValue)), ("appleUser", .string(appleUser))]))
    }

    public init?(json: JSON) {
        guard let p = json["provider"]?.string.flatMap(AccountProvider.init(rawValue:)) else { return nil }
        self.init(provider: p, appleUser: json["appleUser"]?.string ?? "")
    }
}

/// Karşılama ekranı (hesap.md Revize 1): uygulamanın ilk ekranı, tanıtımdan önce. Hesap açıkken, giriş yapılmamışken,
/// tanıtım bitmemişken ve Misafir henüz seçilmemişken. "Tanıtımı tekrar göster"de çıkmaz (tanıtım bitmiş); çıkış yapınca
/// telefon boşalır, yeniden çıkar.
public enum AccountWelcome {
    public static func shows(enabled: Bool, signedIn: Bool, settings s: Settings) -> Bool {
        enabled && !signedIn && !s.onboarded && !s.welcomeDone
    }
}

/// Apple / Google'ın verdiği addan tanıtımdaki "Adın" kutusuna öneri: yalnız ilk ad, boşluklar kırpılır, kutunun
/// sınırı kadar (24). Yalnız yeni hesapta; sunucuya gönderilmez, saklanmaz.
public enum AccountName {
    public static let limit = 24

    public static func suggestion(_ given: String?) -> String? {
        guard let t = given?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        return String(t.prefix(limit))
    }
}

/// Yaş sorusu: yalnız doğum yılı, yalnız telefonda (sunucuya gönderilmez)
public enum AccountAge {
    public static let minimum = 13

    /// Yalnız yıl bilindiği için temkinli: bu yıl doğum günü henüz gelmemiş olsa da 13 yaşında olmalı
    public static func isOldEnough(birthYear: Int, currentYear: Int) -> Bool { currentYear - birthYear - 1 >= minimum }

    /// Seçicideki yıllar, yeniden eskiye (bu yıl → 100 yıl önce)
    public static func years(currentYear: Int) -> [Int] { Array(stride(from: currentYear, through: currentYear - 100, by: -1)) }
}

/// Sunucu istekleri ve yanıtları (hesap-api.md)
public enum AccountAPI {
    public enum Path {
        public static let apple = "/auth/apple"
        public static let google = "/auth/google"
        public static let account = "/account"
        public static let sync = "/sync"
    }

    /// Apple: kimlik belgesi, tek kullanımlık kod (sunucu Apple'dan yenileme anahtarı alır; hesap silinince iptal eder)
    public static func appleBody(identityToken: String, authorizationCode: String, nonce: String) -> JSON {
        .object(
            OrderedMap([
                ("identityToken", .string(identityToken)), ("authorizationCode", .string(authorizationCode)),
                ("nonce", .string(nonce)),
            ]))
    }

    /// Google: kod ve PKCE doğrulayıcısı (kodu sunucu Google'da kimlik belgesiyle değiştirir)
    public static func googleBody(code: String, codeVerifier: String, redirectUri: String) -> JSON {
        .object(
            OrderedMap([("code", .string(code)), ("codeVerifier", .string(codeVerifier)), ("redirectUri", .string(redirectUri))]))
    }

    public static func createBody(ticket: String) -> JSON { .object(OrderedMap([("ticket", .string(ticket))])) }

    /// Giriş yanıtı: var olan hesap → oturum; yeni kimlik → hesap açmak için bilet (sunucu henüz hiçbir şey saklamadı).
    /// Google'da yeni kimliğin yanıtında ilk ad da gelebilir (`name`; sunucu kimlik belgesinden okur, saklamaz).
    public enum AuthResult: Equatable, Sendable {
        case session(String)
        case newAccount(ticket: String, name: String?)
    }

    public static func authResult(_ j: JSON) -> AuthResult? {
        if let s = j["session"]?.string { return .session(s) }
        if let t = j["ticket"]?.string { return .newAccount(ticket: t, name: AccountName.suggestion(j["name"]?.string)) }
        return nil
    }

    /// `GET /sync` ve 409 yanıtı: sürüm ve belge (hesap boşsa belge yok)
    /// Belge uygulamanın tanımadığı yeni bir biçimdeyse nil (üzerine yazılmaz; uygulama güncellenince eşitlenir)
    public static func syncResponse(_ j: JSON) -> (version: Int, doc: SyncDocument?)? {
        guard let v = j["version"]?.int else { return nil }
        if let f = j["doc"]?["format"]?.int, f > SyncDocument.format { return nil }
        let doc = j["doc"].flatMap { $0 == .null ? nil : SyncDocument(json: $0) }
        return (v, doc)
    }

    /// `PUT /sync`: bilinen sürüm ve yeni belge; sürüm değiştiyse sunucu 409 ile güncelini döner
    public static func syncBody(version: Int, doc: SyncDocument) -> JSON {
        .object(OrderedMap([("version", .number(Double(version))), ("doc", doc.json)]))
    }
}

/// Eşitleme durumu (Ayarlar › Hesap'taki satır)
public enum SyncStatus: Equatable, Sendable {
    case synced
    case offline
}

/// Hesap ekranlarının yazıları
public enum AccountText {
    // Karşılama (uygulamanın ilk ekranı, Revize 1)
    public static let welcomeTitle = "Solfado'ya hoş geldin"
    public static let welcomeBody = "Hemen başla. İstediğin zaman hesap açarak ilerlemeni diğer cihazlarına taşıyabilirsin."
    public static let guest = "Misafir olarak devam et"
    public static let guestNote = "Girişsiz başlarsın; ilerlemen bu cihazda tutulur."
    public static let mergeNote = "Google ya da Apple ile girersen bu cihazdaki ilerlemen hesabına eklenir."
    public static let privacyPolicy = "Gizlilik Politikası"

    // Hesap aç sayfası (Ayarlar › Hesap)
    public static let title = "İlerlemen kaybolmasın"
    public static let body = "Hesap açarsan iPad'inde ya da yeni telefonunda kaldığın yerden devam edersin."
    public static let apple = "Apple ile devam et"
    public static let google = "Google ile devam et"
    public static let offline = "İnternet bağlantısı yok. Misafir olarak devam edip sonra Ayarlar'dan hesap açabilirsin."
    public static let failed = "Giriş yapılamadı. Biraz sonra yeniden dene."
    /// Gizlilik duyurusu (hesap sayfasında; gizlilik metni "Değişiklikler": veri toplayan özellik uygulamada duyurulur)
    public static let privacyNote =
        "Yeni: isteğe bağlı hesap. Hesap açarsan ilerlemen ve ayarların sunucumuzda saklanır; e-posta adresin ve doğum yılın saklanmaz. Misafirken hiçbir şey gönderilmez."
    public static let privacyLink = "Gizlilik politikası"
    public static let close = "Kapat"

    // Yaş
    public static let ageTitle = "Doğum yılın"
    public static let ageBody = "Hesap açmak için doğum yılını seç. Yalnız bu telefonda kontrol edilir, kaydedilmez."
    public static let ageContinue = "Devam"
    public static let tooYoung = "Hesap açmak için 13 yaşında olmalısın. İlerlemen bu telefonda saklanır."
    public static let tooYoungOk = "Tamam"
    public static func yearLabel(_ y: Int) -> String { "Doğum yılın, \(y)" }

    public static let merged = "İlerlemen hesabına eklendi."

    // Ayarlar › Hesap
    public static let settingsGroup = "Hesap"
    public static let openTitle = "Hesap aç"
    public static func signedIn(_ p: AccountProvider) -> String {
        p == .apple ? "Apple ile giriş yapıldı" : "Google ile giriş yapıldı"
    }
    public static func status(_ s: SyncStatus) -> String {
        s == .synced ? "Az önce eşitlendi" : "Çevrimdışı · bağlanınca eşitlenecek"
    }
    /// Giriş türü ve eşitleme durumu tek satır: "Apple ile giriş yapıldı · Az önce eşitlendi"
    public static func statusLine(_ p: AccountProvider, _ s: SyncStatus) -> String { signedIn(p) + " · " + status(s) }
    public static let signOut = "Çıkış yap"
    public static let signOutConfirm = "Çıkış yapılsın mı? Bu telefondaki ilerleme silinir; hesabındaki ilerleme korunur."
    public static let delete = "Hesabı sil"
    public static let deleteConfirm =
        "Hesabın ve sunucudaki bütün ilerlemen kalıcı olarak silinir. Bu telefondaki ilerleme kalır ve Misafir olarak devam edersin."
    public static let cancel = "Vazgeç"
    public static let signOutOffline =
        "Çıkış yapılamadı: bu telefonda henüz hesabına gönderilmemiş ilerleme var. İnternete bağlanıp yeniden dene."
    public static let deleteFailed = "Hesap silinemedi. İnternet bağlantını kontrol edip yeniden dene."

    /// İlerlemeyi sıfırla uyarısı (hesaplıysa ek cümleyle)
    public static func resetWarning(signedIn: Bool) -> String {
        "XP, seri ve tüm istatistiklerin silinecek. Bu geri alınamaz." + (signedIn ? " Hesabındaki ilerleme de sıfırlanır." : "")
    }
}
