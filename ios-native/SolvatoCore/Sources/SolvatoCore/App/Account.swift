// Hesap (docs/ozellikler/hesap.md, veri-kullanici-hesabinda.md): ilerleme kullanıcının kendi bulutunda (Google Drive ya
// da iCloud), sunucumuzda değil. Burada: Google giriş adresi, oturum kaydı, yaş kontrolü, karşılama ekranının kuralı, eski
// sunucu hesabından geçişin istekleri (60 gün), kullanıcıya görünen metinler. Buluta erişim CloudSync, DriveStore,
// ICloudStore, GoogleSession; ekranlar Solvato/Account/AccountViews.swift.
import Foundation

/// Hesap özelliğinin ayarları. Google istemci kimliği nil yapılırsa hesap kapanır: hiçbir hesap ekranı görünmez, uygulama
/// Misafir olarak çalışır.
public enum AccountConfig {
    /// Kendi sunucumuz (Cloudflare Worker, solvato-admin): hesapta yalnız eski sürümden geçiş için. Güvenlik taraması
    /// yalnız `*.workers.dev` adresine izin verir.
    public static let serverBase: String? = "https://solvato.solfado.workers.dev"
    /// Google Cloud Console'daki iOS OAuth istemcisinin kimliği ("…apps.googleusercontent.com")
    public static let googleClientId: String? = "874226265896-9s7gfduaiv1bo0kbo25q0pd30hq1aqoe.apps.googleusercontent.com"

    public static var enabled: Bool { googleClientId != nil }

    /// Google'ın giriş sayfası (sistemin güvenli tarayıcı penceresinde açılır)
    public static let googleAuthorize = "https://accounts.google.com/o/oauth2/v2/auth"

    /// iOS istemcisinin dönüş adresi: kimliğin ters yazımı ("com.googleusercontent.apps.123-abc:/oauth2redirect")
    public static func googleRedirect(clientId: String) -> (scheme: String, uri: String) {
        let scheme = clientId.split(separator: ".").reversed().joined(separator: ".")
        return (scheme, scheme + ":/oauth2redirect")
    }

    /// Google giriş sayfasının adresi (OAuth + PKCE). Kimlik ve ad (openid profile; ad yalnız yeni
    /// hesapta telefona öneri olarak gelir) ve Drive'ın yalnız Solfado'ya ait gizli klasörü istenir; e-posta istenmez.
    public static func googleAuthURL(clientId: String, challenge: String, state: String) -> URL? {
        var c = URLComponents(string: googleAuthorize)
        c?.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: googleRedirect(clientId: clientId).uri),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid profile " + DriveStore.scope),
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

/// Telefondaki hesap kaydı (`solvato_account_v1`). Belirteçler burada değil, Anahtar Zinciri'nde.
public struct AccountRecord: Equatable, Sendable {
    public static let storageKey = "solvato_account_v1"
    public var provider: AccountProvider
    /// Apple kimliği (kimlik iptalini açılışta sormak için; Google'da boş)
    public var appleUser: String
    /// İlerleme kullanıcının bulutunda. false: eski sürümün sunucu hesabı, geçiş bekliyor.
    public var cloud: Bool
    /// Geçişin ilk denendiği an (ms; 0 = denenmedi)
    public var movingSince: Int
    /// Google izni sorusuna "Şimdi değil" denen an (ms; 0 = denmedi)
    public var moveAskedAt: Int

    /// "Şimdi değil" diyene kaç gün sonra yeniden sorulur (Ceren, 27 Aralık)
    public static let askAgainDays = 3
    /// Eski sürümün hesabı: Google izni şimdi sorulsun mu
    public func asksMove(now: Int) -> Bool {
        !cloud && (moveAskedAt == 0 || now - moveAskedAt >= Self.askAgainDays * 24 * 3600 * 1000)
    }

    public init(provider: AccountProvider, appleUser: String = "", cloud: Bool = true, movingSince: Int = 0, moveAskedAt: Int = 0) {
        self.provider = provider
        self.appleUser = appleUser
        self.cloud = cloud
        self.movingSince = movingSince
        self.moveAskedAt = moveAskedAt
    }

    public var json: JSON {
        .object(
            OrderedMap([
                ("provider", .string(provider.rawValue)), ("appleUser", .string(appleUser)), ("cloud", .bool(cloud)),
                ("movingSince", .number(Double(movingSince))), ("moveAskedAt", .number(Double(moveAskedAt))),
            ]))
    }

    public init?(json: JSON) {
        guard let p = json["provider"]?.string.flatMap(AccountProvider.init(rawValue:)) else { return nil }
        self.init(
            provider: p, appleUser: json["appleUser"]?.string ?? "", cloud: json["cloud"]?.bool ?? false,
            movingSince: json["movingSince"]?.int ?? 0, moveAskedAt: json["moveAskedAt"]?.int ?? 0)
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

/// Eski sunucu hesabından geçiş (60 gün; hesap-api.md). Yeni hesap açılmaz, belge gönderilmez: yalnız okunur ve silinir.
public enum AccountAPI {
    public enum Path {
        public static let sync = "/sync"
        /// Kullanıcı hesabını sildi: Apple'daki izin de kaldırılır
        public static let account = "/account"
        /// İlerleme buluta taşındı: sunucudaki kayıt silinir, Apple izni kalır (uygulama girişli kalsın)
        public static let moved = "/account/moved"
    }

    /// iCloud'da "belge yok" ne zaman kesin sayılır: ilk indirme bitti ya da geçiş ilk denendiğinden beri bir gün geçti
    public static func settled(downloaded: Bool, movingSince: Int, now: Int) -> Bool {
        downloaded || (movingSince > 0 && now - movingSince >= 24 * 3600 * 1000)
    }

    /// `GET /sync` yanıtı: sürüm ve belge (hesap boşsa belge yok)
    /// Belge uygulamanın tanımadığı yeni bir biçimdeyse nil (üzerine yazılmaz; uygulama güncellenince eşitlenir)
    public static func syncResponse(_ j: JSON) -> (version: Int, doc: SyncDocument?)? {
        guard let v = j["version"]?.int else { return nil }
        if let f = j["doc"]?["format"]?.int, f > SyncDocument.format { return nil }
        let doc = j["doc"].flatMap { $0 == .null ? nil : SyncDocument(json: $0) }
        return (v, doc)
    }
}

/// Eşitleme durumu (Ayarlar › Hesap'taki satır)
public enum SyncStatus: Equatable, Sendable {
    case synced
    case offline
    /// Google Drive'da yer yok
    case full
    /// Cihazda (ya da Solfado için) iCloud kapalı
    case iCloudOff
    /// Eski sürümün hesabı: ilerlemenin Google hesabına taşınması için izin bekleniyor
    case needsMove
}

/// Hesap ekranlarının yazıları
public enum AccountText {
    // Karşılama (uygulamanın ilk ekranı, Revize 1)
    public static let welcomeTitle = "Solfado'ya hoş geldin"
    public static let welcomeBody = "Hemen başla. İstediğin zaman hesap açarak ilerlemeni diğer cihazlarına taşıyabilirsin."
    public static let guest = "Misafir olarak devam et"
    public static let guestNote = "Girişsiz başlarsın; ilerlemen bu cihazda tutulur."
    public static let mergeNote =
        "Yeni hesap açarsan bu cihazdaki ilerlemen hesaba taşınır. Var olan hesabına girersen hesabındaki ilerleme gelir."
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
        "Hesap isteğe bağlı. İlerlemen ve ayarların kendi Google hesabında ya da iCloud'unda saklanır; bize gelmez, biz göremeyiz. E-posta adresin ve doğum yılın saklanmaz."
    public static let privacyLink = "Gizlilik politikası"
    public static let close = "Kapat"

    // Yaş
    public static let ageTitle = "Doğum yılın"
    public static let ageBody = "Hesap açmak için doğum yılını seç. Yalnız bu telefonda kontrol edilir, kaydedilmez."
    public static let ageContinue = "Devam"
    public static let tooYoung = "Hesap açmak için 13 yaşında olmalısın. İlerlemen bu telefonda saklanır."
    public static let tooYoungOk = "Tamam"
    public static func yearLabel(_ y: Int) -> String { "Doğum yılın, \(y)" }

    // Ayarlar › Hesap
    public static let settingsGroup = "Hesap"
    public static let openTitle = "Hesap aç"
    public static func signedIn(_ p: AccountProvider) -> String {
        p == .apple ? "Apple ile giriş yapıldı" : "Google ile giriş yapıldı"
    }
    public static func status(_ s: SyncStatus) -> String {
        s == .synced ? "Az önce eşitlendi" : "Çevrimdışı · bağlanınca eşitlenecek"
    }
    /// Giriş türü ve eşitleme durumu tek satır: "Apple ile giriş yapıldı · Az önce eşitlendi". Yer yokken, iCloud
    /// kapalıyken ve izin beklerken yalnız giriş türü (nedeni `problem` yazar).
    public static func statusLine(_ p: AccountProvider, _ s: SyncStatus) -> String {
        s == .synced || s == .offline ? signedIn(p) + " · " + status(s) : signedIn(p)
    }
    /// İlerlemenin yeri; Google izni verilene kadar yazılmaz (nedeni `problem` yazar)
    public static func storage(_ p: AccountProvider, _ s: SyncStatus = .synced) -> String? {
        if s == .needsMove { return nil }
        return p == .apple ? "İlerlemen iCloud'unda saklanır." : "İlerlemen Google hesabında saklanır."
    }
    /// Eşitleme sürmüyorsa küçük not. `lastSyncAt` ms, 0 = hiç eşitlenmedi.
    public static func problem(_ s: SyncStatus, lastSyncAt: Int, clock: DayClock) -> String? {
        switch s {
        case .synced: return nil
        case .needsMove: return "İlerlemen şimdilik yalnız bu cihazda. Google hesabında saklanması için izin ver."
        case .full: return "Google Drive'ında yer yok, ilerlemen yalnız bu cihazda."
        case .iCloudOff:
            return "iCloud kapalı: ilerlemen yalnız bu cihazda. Diğer cihazlarına taşımak istersen cihazının Ayarlar uygulamasında en üstteki adına dokun, \"iCloud\"dan Solfado'yu aç."
        case .offline:
            guard lastSyncAt > 0 else { return nil }
            let c = clock.calendar.dateComponents([.month, .day, .hour, .minute], from: dateFromMs(lastSyncAt))
            return "Son eşitleme: \(c.day!) \(ProfileText.months[c.month! - 1]) " + String(format: "%02d.%02d", c.hour!, c.minute!)
        }
    }

    // Drive izni
    /// "Google ile devam et"e basınca, Google'ın sayfasından önce (Ceren, 27 Aralık: boş Drive kutusu ürkütebilir)
    public static let driveAskTitle = "Google senden izin isteyecek"
    public static let driveAskBody =
        "İlerlemen kendi Google hesabında saklanacak. Google'ın sayfasında Google Drive kutusu çıkarsa işaretle.\n\nBu izin yalnız Solfado'nun kendi kaydı için: Drive'ındaki dosyalarını, fotoğraflarını ve e-postalarını göremeyiz."
    public static let driveAskContinue = "Devam et"
    public static let driveDenied =
        "Solfado ilerlemeni Google hesabına kaydedemedi. Giriş için Drive iznini vermen gerekiyor."
    public static let retry = "Tekrar dene"
    // Eski sürümden geçiş (Google)
    public static let moveTitle = "İlerlemen artık senin hesabında"
    public static let moveBody =
        "İlerlemen bundan sonra bizim sunucumuzda değil, kendi Google hesabında saklanacak; biz göremeyeceğiz.\n\nŞimdi Google senden ek izin isteyecek. Bu izin yalnız Solfado'nun kendi kaydı için: Drive'ındaki dosyalarını, fotoğraflarını ve e-postalarını göremeyiz."
    public static let moveContinue = "Devam et"
    public static let moveLater = "Şimdi değil"
    /// "Şimdi değil" diyenin Ayarlar › Hesap'taki satırı: pencereyi yeniden açar
    public static let moveRow = "Google izni ver"
    public static let signOut = "Çıkış yap"
    public static let signOutConfirm = "Çıkış yapılsın mı? Bu telefondaki ilerleme silinir; hesabındaki ilerleme korunur."
    public static let delete = "Hesabı sil"
    /// Apple bizden belirteç istemeden giriş yaptırdığı için iznini yalnız kullanıcı kaldırabilir (Apple TN3194)
    public static func deleteConfirm(_ p: AccountProvider) -> String {
        p == .apple
            ? "iCloud'undaki Solfado ilerlemen kalıcı olarak silinir. Bu cihazdaki ilerleme de silinir.\n\nApple ile giriş iznini de kaldırmak istersen iPhone'un Ayarlar uygulamasında en üstteki adına dokun, \"Apple ile Giriş\"ten Solfado'yu sil."
            : "Google hesabındaki Solfado ilerlemen kalıcı olarak silinir. Bu cihazdaki ilerleme de silinir."
    }
    public static let cancel = "Vazgeç"
    /// Gönderilmemiş ilerleme varken çıkış yapılmaz: cihazdaki silinir, buluttaki eksik kalırdı
    public static func signOutBlocked(_ s: SyncStatus) -> String {
        switch s {
        case .needsMove: "Çıkış yapılamadı: ilerlemen yalnız bu telefonda. Önce Google hesabında saklanması için izin ver."
        case .full: "Çıkış yapılamadı: Google Drive'ında yer yok, ilerlemen yalnız bu telefonda. Yer açıp yeniden dene."
        case .iCloudOff: "Çıkış yapılamadı: iCloud kapalı, ilerlemen yalnız bu telefonda. iCloud'dan Solfado'yu açıp yeniden dene."
        case .synced, .offline:
            "Çıkış yapılamadı: bu telefonda henüz hesabına gönderilmemiş ilerleme var. İnternete bağlanıp yeniden dene."
        }
    }
    public static let deleteFailed = "Hesap silinemedi. İnternet bağlantını kontrol edip yeniden dene."
    public static let deleteICloudOff = "Hesap silinemedi: iCloud kapalı. iCloud'dan Solfado'yu açıp yeniden dene."

    /// İlerlemeyi sıfırla uyarısı (hesaplıysa ek cümleyle)
    public static func resetWarning(signedIn: Bool) -> String {
        "XP, seri ve tüm istatistiklerin silinecek. Bu geri alınamaz." + (signedIn ? " Hesabındaki ilerleme de sıfırlanır." : "")
    }
}
