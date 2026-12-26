# Hesap ve cihazlar arası ilerleme

> **Güncel düzen `veri-kullanici-hesabinda.md` (26 Aralık 2026):** ilerleme sunucumuzda değil, kullanıcının kendi Google
> Drive'ında ya da iCloud'unda. Bu dokümandan ekranlar, 13 yaş kuralı, birleştirme ve Misafir kuralları geçerli; sunucu,
> oturum ve gizlilik beyanı bölümleri eski sürümü anlatır.

Durum: **uygulama tarafı yazıldı, kapalı (29 Kasım 2026)**; sunucu ve Ceren'in hesap işleri bekliyor (aşağıda
"Açmadan önce"). Sürüm **1.0** (Ceren, 25 Kasım: "çekilsin").
Yalnız native iOS (`ios-native/`); sunucu `solvato-admin` reposunda (Cloudflare). Bitince `inceleyici` ajanının
karşılaştıracağı ölçüttür. 22 Kasım taslağındaki e-posta ile giriş, şifre, şifre sıfırlama ve veli e-posta onayı
kalktı.

## Amaç

Öğrenci telefonda çalışıp iPad'e ya da yeni telefona geçtiğinde ilerlemesine kaldığı yerden devam edebilsin. Hesap
**isteğe bağlı**: Misafir uygulamayı bugünkü gibi tam kullanır, ilerlemesi yalnız o cihazda saklanır. İleride öğretmen
paneli ve Android aynı hesabı kullanır.

## Değişen ürün kararları (`docs/URUN.md` güncellenecek)

- "Sunucu ve hesap yok, veri toplanmıyor" → **yalnız hesap açan kullanıcı için** Apple ya da Google kimliği, ilerleme ve
  ayarlar kendi sunucumuzda (Cloudflare) saklanır. Misafirden hiçbir şey gönderilmez.
- Giriş yalnız **Apple** ve **Google** ile; e-posta ve şifre yok. Bu yüzden e-posta gönderen bir hizmet ve alan adı
  gerekmez (sunucu `*.workers.dev` adresinde çalışabilir).
- **13 yaşından küçükler hesap açamaz**; Misafir devam eder. Çocuk verisi sunucuya hiç gitmez, veli onayı akışı yok.
- Mağaza gizlilik beyanı "Data Not Collected"tan çıkar: **Identifiers › User ID** (Apple/Google kimliği) ve **User
  Content › Other** (ilerleme, ayarlar); "Linked to you", amaç "App Functionality". İzleme (tracking) ve reklam yok.
  Apple "e-postamı gizle" seçilmediyse gelen e-posta adresi **saklanmaz** (Contact Info beyanı gerekmez).
- "Üçüncü taraf kod yok" korunur: Apple ile giriş Apple'ın kendi çerçevesiyle (AuthenticationServices); Google ile giriş
  Google kütüphanesi olmadan, sistemin güvenli tarayıcı penceresiyle (ASWebAuthenticationSession, OAuth + PKCE).
- `scripts/native-guvenlik.py`'deki "ağ isteği yok" kuralı değişir: ağ isteği yalnız hesap kodunda ve yalnız kendi
  sunucu adresimize; tarama bunu denetler.

## Revize 1: karşılama ekranı (Ceren, 29 Kasım 2026 akşam; uygulama tarafı yazıldı)

Bu bölüm aşağıdaki 1, 2 ve 4. maddelerin yerini alır; diğerleri geçerli. Görünüm Solfado tasarım sistemiyle (örnek
ekran görüntüsündeki uygulamanın görünümü kopyalanmaz; yalnız düzen fikri: ortada logo, başlık, alt alta üç seçenek).

### Karşılama (uygulamanın ilk ekranı)

- Açılış animasyonundan sonra, tanıtımdan önce. Hesap açıkken (`AccountConfig.enabled`) gösterilir; kapalıyken yok
  (tanıtım bugünkü gibi giriş ekranıyla başlar).
- Ortada Solfado logosu, başlık **"Solfado'ya hoş geldin"**, metin: "Hemen başla. İstediğin zaman hesap açarak
  ilerlemeni diğer cihazlarına taşıyabilirsin."
- Düğmeler (yukarıdan aşağı):
  1. **"Misafir olarak devam et"** (ana mor düğme), altında küçük not: "Girişsiz başlarsın; ilerlemen bu cihazda
     tutulur."
  2. **"Google ile devam et"** (çerçeveli, solunda Google'ın renkli "G" logosu; Google'ın giriş düğmesi kuralına göre).
  3. **"Apple ile devam et"** (Apple'ın standart düğmesi; açık temada siyah, koyu temada beyaz).
  - Altında küçük not: "Yeni hesap açarsan bu cihazdaki ilerlemen hesaba taşınır. Var olan hesabına girersen
    hesabındaki ilerleme gelir."
- En altta tek bağlantı: **"Gizlilik Politikası"** (Gizlilik metnini açar). Kullanım şartları yok.
- Hesap duyurusu (gizlilik metninin "uygulamada duyurulur" sözü) bu ekranın metniyle karşılanır; bugünkü duyuru kutusu
  Ayarlar › Hesap › Hesap aç sayfasında kalır.
- Akış:
  - **Misafir** → tanıtım (giriş ve ad, Do, Sol, öğretmen, Ayarların, Hazırsın). Tanıtımın sonundaki hesap adımı ve ilk
    ekrandaki "Hesabın var mı? Giriş yap" **kalkar**.
  - **Var olan hesap** → ilerleme ve ayarlar gelir, tanıtım atlanır, Ana sayfa açılır.
  - **Yeni hesap** → yaş sorusu (bugünkü kural); 13+ ise hesap açılır ve tanıtım başlar; 13 altıysa "Hesap açmak için 13
    yaşında olmalısın…" + Tamam → Misafir olarak tanıtım.
  - Giriş iptal edilirse aynı ekranda kalınır; ağ yoksa bugünkü mesaj.
- Bu ekran bir kez görünür (Misafir seçildikten sonra tekrar çıkmaz; Ayarlar › Tanıtımı tekrar göster de göstermez).
  Çıkış yapınca telefon boşalır ve karşılama yeniden görünür.
- iPad'de 680 pt sütunda ortalı; büyük yazıda kayar; VoiceOver: düğmeler adlarıyla, logo gizli.

### Ad (yalnız telefonda)

- Apple (yalnız ilk yetkilendirmede ad verir; istek "ad" kapsamıyla) ya da Google (kapsam `openid profile`) ile **yeni
  hesap** açılınca gelen **ilk ad**, tanıtımdaki "Adın" kutusuna öneri olarak yazılır; kullanıcı değiştirebilir ya da
  silebilir. Var olan hesaba girişte ad hesaptan gelir (eşitlenen ayar), Apple/Google adı kullanılmaz.
- Ad **sunucuda saklanmaz**: Apple'da doğrudan telefona gelir; Google'da sunucu kimlik belgesindeki adı yalnız yanıtta
  uygulamaya iletir, kaydetmez ve günlüğe yazmaz. Soyad ve fotoğraf hiç alınmaz (Apple fotoğraf vermiyor).
- Gizlilik metnine (Hesap bölümü) eklenecek cümle: "Hesap açarken Apple ya da Google'ın verdiği adın, yalnız cihazında
  ad kutusuna öneri olarak yazılır; sunucumuzda saklanmaz." Kullanıcının kabul ettiği ad, bugünkü gibi profil adı olarak
  eşitlenir.

### Hesap Profil'de değil, Ayarlar'da

- Profil'deki "Hesap aç" / "Apple ile giriş yapıldı" kartı **kalkar**.
- Ayarlar › Hesap kartı: Misafire "Hesap aç"; hesaplıya giriş türü ve eşitleme durumu satırı ("Apple ile giriş yapıldı ·
  Az önce eşitlendi"), Çıkış yap, Hesabı sil.

### Kabul ölçütleri (revize)

- [ ] Hesap açıkken uygulama ilk açılışta karşılama ekranıyla açılıyor; Misafir → tanıtım; tanıtımda hesap adımı ve
      "Hesabın var mı?" bağlantısı yok.
- [ ] Google düğmesinde Google "G" logosu, Apple düğmesi Apple'ın standart düğmesi; koyu ve açık temada okunuyor.
- [ ] Var olan hesapla girilince tanıtım atlanıyor; yeni hesapta yaş sorusundan sonra tanıtım başlıyor ve "Adın" kutusu
      Apple/Google adıyla dolu geliyor; ad hiçbir sunucu kaydında yok (sunucu testi).
- [ ] Profil'de hesap kartı yok; Ayarlar › Hesap'ta giriş türü ve eşitleme durumu görünüyor.

### Revize 1 uygulama notları (29 Kasım 2026)

- Karşılama kuralı `AccountWelcome.shows` (hesap açık, girişsiz, tanıtım bitmemiş, `welcomeDone` yok). `welcomeDone`
  yeni ayar alanı (`pianote_settings_v1` içinde, eşitlenmez); Misafir, 13 yaş altı "Tamam" ya da yeni hesap açılınca
  yazılır. Güncellemeyle gelen (tanıtımı bitmiş) kullanıcı karşılamayı görmez.
- Tanıtım yine 6 adım (`OnboardingStep.account` kalktı; kullanım verisinde `account` adımı artık yok).
- Hesap aç sayfasında (Ayarlar) düğme sırası değişmedi: Apple, Google, "‹ Geri"; Google düğmesinde de "G" logosu.
- Ad: Apple'da istek `fullName` kapsamıyla, ad telefona doğrudan gelir. Google'da uygulama `openid profile` ister; adı
  sunucu yeni kimliğin yanıtında `name` olarak döndürmeli (`hesap-api.md`). **Sunucu (`solvato-admin`) bu değişikliği
  henüz almadı**: o gelene kadar Google'la açılan yeni hesapta "Adın" kutusu boş gelir; başka bir şey bozulmaz.
- 13 yaş altında ad önerilmez (öneri yalnız hesap açılınca kullanılır).
- Ekran görüntüleri: `testKarsilama` (karşılama, Gizlilik, Misafir → tanıtım); tanıtım senaryosu karşılamayı geçmiş
  kayıtla açılır.

## Kullanıcı ne görür

Görünüm Solfado tasarım sistemiyle (koyu/açık tema, Outfit, mevcut düğmeler). Apple düğmesi Apple'ın standart siyah
(açık temada) / beyaz (koyu temada) "Apple ile devam et" düğmesi.

### 1. Tanıtımın sonunda: "İlerlemen kaybolmasın"

Tanıtımda "Ayarların" adımından sonra, "Hazırsın"dan önce yeni bir adım (adım noktaları 6 → 7):

- Başlık: **"İlerlemen kaybolmasın"**
- Metin: "Hesap açarsan iPad'inde ya da yeni telefonunda kaldığın yerden devam edersin."
- Düğmeler (yukarıdan aşağı): **"Apple ile devam et"**, **"Google ile devam et"**, **"Misafir olarak devam et"**.
- Misafir düğmesinin altında küçük not: "Misafir olarak ilerlemen yalnız bu telefonda saklanır."
- Misafir → "Hazırsın". Bu adım bir daha kendiliğinden çıkmaz.
- Öğretmen yolunda ("Ben öğretmenim") bu adım gösterilmez (tanıtım 4. adımda biter, bugünkü gibi).
- "Atla" bu adımı da atlar (Misafir gibi).

### 2. Tanıtımın ilk ekranı: hesabı olan kullanıcı

- "Başla" düğmesinin altında metin düğmesi: **"Hesabın var mı? Giriş yap"**.
- Dokununca 1'deki Apple / Google düğmeleri ayrı bir sayfada açılır (Misafir düğmesi yerine "‹ Geri").
- Giriş yapılınca hesaptaki ilerleme ve ayarlar gelir, tanıtım atlanır, Ana sayfa açılır.
- Hesap bulunamazsa (bu Apple/Google kimliğiyle daha önce hesap açılmamışsa) yeni hesap açılır ve tanıtım kaldığı
  yerden sürer.

### 3. Yaş sorusu (yalnız ilk kez hesap açılırken)

- Apple / Google penceresinden dönünce, hesap yeni açılıyorsa: **"Doğum yılın"** (yıl seçici) + **"Devam"**.
- 13 yaşından küçükse: "Hesap açmak için 13 yaşında olmalısın. İlerlemen bu telefonda saklanır." + **"Tamam"** →
  Misafir devam eder, hesap açılmaz, sunucuya hiçbir şey gitmez.
- Doğum yılı yalnız telefonda kontrol edilir; **sunucuya gönderilmez**.
- Var olan hesaba giriş yapılırken yaş sorulmaz.

### 4. Profil

- Misafirse Profil kartının altında kart: **"Hesap aç"** + "İlerlemeni diğer cihazlarına taşı." → 1'deki Apple / Google
  düğmeleri ayrı sayfada. Kendiliğinden açılan pencere ya da Ana sayfa hatırlatması yok.
- Hesaplıysa aynı yerde: "Apple ile giriş yapıldı" ya da "Google ile giriş yapıldı" ve eşitleme durumu: "Az önce
  eşitlendi" / "Çevrimdışı · bağlanınca eşitlenecek".

### 5. Hesaba ilk bağlanma (telefondaki ilerleme)

- Misafirken hesap açılınca telefondaki ilerleme hesaba taşınır.
- ~~Var olan hesaba giriş yapılırken telefonda da ilerleme varsa birleştirilir.~~ **Değişti (Ceren, 29 Kasım akşam):**
  var olan hesaba girince cihazdaki Misafir ilerlemesi (istatistikler, meydan okuma kayıtları) **silinir**, yalnız
  hesaptaki gelir; soru sorulmaz, bildirim yok. Ayarlar hesaptakiyle değişir. Yeni hesap açarken cihazdaki ilerleme
  hesaba taşınır (değişmedi). Sebep: ortak cihazda başkasının ya da deneme turları hesaba karışmasın.

### 6. Ayarlar › Hesap

Ayarlar'da yeni kart **Hesap** (en üstte, Çalışma'nın üstünde; Ceren, 29 Kasım akşam):

- Misafirse: tek satır **"Hesap aç"** (Profil'deki kartla aynı sayfa).
- Hesaplıysa:
  - **Çıkış yap**: onay "Çıkış yapılsın mı? Bu telefondaki ilerleme silinir; hesabındaki ilerleme korunur." →
    **Çıkış yap** / **Vazgeç**. Çıkıştan sonra uygulama ilk kurulum gibi boş açılır ve tanıtım baştan başlar.
  - **Hesabı sil** (Apple zorunlu tutuyor): "Hesabın ve sunucudaki bütün ilerlemen kalıcı olarak silinir. Bu telefondaki
    ilerleme kalır ve Misafir olarak devam edersin." → **Hesabı sil** (kırmızı) / **Vazgeç**. Apple ile açılmış hesapta
    Apple'daki bağlantı da kaldırılır (Apple'ın kimlik iptal isteği).

## Kurallar ve sınır durumları

- **Ne eşitlenir:** istatistikler (`notausta_stats_v1`: XP, ünvan, seri, yıldızlar, konu doğrulukları, son turlar,
  toplam çalışma süresi), ayarlar (`pianote_settings_v1`: ad, seviye ve seviye ilerlemesi, günlük hedef, anahtar,
  notalar, cevap yöntemi, ses, titreşim, tuş isimleri, zaman yarışı, öğretmen kodu ve konular), tema, günün meydan
  okuması kayıtları (`notalik-daily`).
- **Ne eşitlenmez:** günlük hatırlatma ve saati (bildirim izni cihaza özgü), "yan çevir" ipucu sayacı, Öğren'deki son
  ders, ana sayfa ipuçlarının ve tanıtımın görülmesi, kaydırma konumları.
- **Birleştirme** (iki cihaz çevrimdışı çalıştıysa ya da Misafir ilerlemesi hesaba ekleniyorsa): her tur benzersiz
  kimlikle bir kez sayılır (aynı tur iki kez eklenmez); günlük soru ve doğru sayıları turlardan yeniden hesaplanır; XP ve
  ünvan turlardan; seri ve yıldızlarda en iyisi; son turlar tarih sırasıyla birleşir (en çok 100); toplam çalışma süresi
  iki cihazın süreleri toplanır (her cihaz kendi eklediği süreyi ayrı tutar); günün meydan okumasında her gün için ilk
  oynanan kalır; ayarlarda en son değiştirilen kazanır. Kurallar `SolvatoCore`'da, örneklerle testli.
- **Çevrimdışı:** uygulama her zaman telefondaki veriyle çalışır; değişiklikler sıraya alınır, bağlanınca gönderilir.
  Hata kullanıcıyı durdurmaz; Profil'de "Çevrimdışı · bağlanınca eşitlenecek".
- **Ne zaman eşitlenir:** uygulama açılınca, tur ya da ders bitince, ayar değişince, arka plana geçerken.
- **Giriş iptal edilirse** (Apple / Google penceresi kapatılırsa): aynı sayfada kalınır, mesaj yok. Ağ yoksa: "İnternet
  bağlantısı yok. Misafir olarak devam edip sonra Profil'den hesap açabilirsin."
- **İlerlemeyi sıfırla** (Ayarlar): hesaplıysa uyarı metnine "Hesabındaki ilerleme de sıfırlanır." eklenir.
- **Apple'da kimlik iptali:** kullanıcı Apple ayarlarından Solfado'nun Apple ile girişini kaldırırsa uygulama bir sonraki
  açılışta çıkış yapar (telefondaki ilerleme kalır, Misafir olur).
- **Ad:** Apple / Google'ın verdiği ad kullanılmaz ve saklanmaz; Profil'deki ad tanıtımda yazılan addır.
- **Telefon/tablet:** yeni sayfalar iPad'de 680 pt sütunda; koyu ve açık temada okunur; büyük yazıda (xxxLarge) kayar.
- **VoiceOver:** Apple / Google düğmeleri adlarıyla okunur; yaş seçici "Doğum yılın, 2012" gibi.
- **Güvenlik:** oturum anahtarı Keychain'de (yalnız bu cihaz, yedeğe girmez); sunucu Apple / Google kimlik belgesini
  kendisi doğrular; bütün istekler HTTPS; sunucuda istek sınırı.

## Kabul ölçütleri

- [ ] Misafir olarak uygulamanın her ekranı bugünkü gibi çalışıyor ve hiçbir ağ isteği gönderilmiyor (güvenlik taraması
      ağ kodunu yalnız hesap dosyalarında ve yalnız kendi sunucu adresimizle kabul ediyor).
- [ ] Tanıtımda "Ayarların"dan sonra "İlerlemen kaybolmasın" adımı var; "Misafir olarak devam et" "Hazırsın"a götürüyor;
      öğretmen yolunda bu adım yok.
- [ ] Tanıtımın ilk ekranındaki "Hesabın var mı? Giriş yap" ile var olan hesaba girilince tanıtım atlanıyor ve ilerleme
      geliyor.
- [ ] Apple ve Google ile hesap açılıyor ve giriş yapılıyor; Google girişi Google kütüphanesi olmadan çalışıyor.
- [ ] 13 yaşından küçük doğum yılı seçilince hesap açılmıyor ve sunucuya hiçbir istek gitmiyor; doğum yılı hiçbir istekte
      yok.
- [ ] Telefonda bir tur çözülüp iPad'de aynı hesapla giriş yapılınca XP, seri, yıldızlar, toplam süre, ad ve ayarlar aynı
      görünüyor.
- [ ] İki cihazda çevrimdışı çözülen turlar bağlanınca kaybolmadan ve iki kez sayılmadan birleşiyor (çekirdek testleri).
- [ ] Profil'de Misafire "Hesap aç" kartı, hesaplıya giriş türü ve eşitleme durumu görünüyor.
- [ ] Çıkış yapınca telefon boş açılıyor ve tanıtım başlıyor; tekrar giriş yapınca ilerleme geri geliyor.
- [ ] Hesabı sil sunucudaki bütün kayıtları siliyor; telefondaki ilerleme Misafir olarak kalıyor; aynı Apple/Google
      kimliğiyle yeniden giriş temiz bir hesap açıyor.
- [ ] Uygulamadaki Gizlilik metni ve site (`hukuk.json`), mağaza gizlilik beyanı ve `PrivacyInfo.xcprivacy` yeni duruma
      göre güncel.

## Kapsam dışı

- E-postayla giriş (bkz. "Sonra: e-postayla giriş"); şifre, şifre sıfırlama ve e-posta doğrulama hiç yok.
- 13 yaş altı için veli onayı (13 altı hesap açamaz).
- Öğretmen paneli ve öğretmen hesabı (Solfado Plus ile, ayrı doküman).
- Android'de giriş (Android başlayınca; aynı sunucu).
- Arkadaş ekleme, sıralama tablosu, sosyal özellikler.
- Anonim analitik (Paket 4, ayrı; hesapla birleştirilmez).

## Sonra: e-postayla giriş (alan adı alınınca)

Ceren, 29 Kasım: e-postayla da kayıt olunabilsin, **şifresiz, e-postaya gelen kodla**. Kod e-postası için uygulamanın
kendi alan adı (ör. `solfado.app`) gerekiyor; alan adı alınmadığı için 1.0'da yok, alan adı alınınca eklenir.

- Giriş sayfalarında üçüncü düğme **"E-posta ile devam et"** → e-posta kutusu → **"Kod gönder"** → "E-postana gelen 6 haneli
  kodu yaz" + kod kutusu + **"Giriş yap"** · "Kodu yeniden gönder" (60 sn sonra).
- Kod 10 dakika geçerli, 5 yanlış denemeden sonra yeni kod gerekir. Yaş sorusu Apple/Google'daki gibi.
- Sunucuya e-posta adresi gider: mağaza beyanına **Contact Info › Email** eklenir; gizlilik metni güncellenir.
- Yapılınca bu bölüm "Kullanıcı ne görür"e taşınır.

## Etkilenen dosyalar (tahmini)

- `solvato-admin`: Cloudflare Worker API (`/auth/apple`, `/auth/google`, `/account` (silme), `/sync`), D1 tabloları
  (kullanıcı, kimlik, ilerleme belgesi, turlar), Apple ve Google kimlik belgesi doğrulaması, istek sınırı.
- `ios-native/SolvatoCore`: `Account` (oturum durumu, yaş kontrolü), `Sync` (birleştirme kuralları, değişiklik sırası,
  tur kimlikleri) + testler; `OnboardingFlow` (yeni adım), metinler.
- `ios-native/Solvato`: hesap sayfaları (giriş, yaş), tanıtımın yeni adımı ve ilk ekrandaki bağlantı, Profil kartı,
  Ayarlar › Hesap; Keychain; ağ istemcisi; `Solvato.entitlements` (Sign in with Apple); `project.yml`.
- `scripts/native-guvenlik.py` (ağ kuralı), `PrivacyInfo.xcprivacy`, `hukuk.json` (gizlilik metni, KVKK aydınlatma),
  `docs/URUN.md`, `docs/APP-STORE-KONTROL.md`, README.

## Gizlilik etkisi

Uygulama ilk kez dışarıya veri gönderir: yalnız hesap açan kullanıcı (13 yaş ve üstü) için ve yalnız kendi sunucumuza.
Gönderilenler: Apple ya da Google kullanıcı kimliği, ilerleme ve ayarlar (ad dahil). Gönderilmeyenler: doğum yılı,
Apple/Google'ın verdiği ad ve e-posta, cihaz bilgisi. Reklam, izleme ve üçüncü taraf analitik yok. Yayından önce
gerekenler: gizlilik politikasının yeniden yazılması (KVKK aydınlatma metni dahil, "Çocuklar" bölümü 13 yaş kuralına göre),
mağaza beyanının güncellenmesi.

## Uygulama notları (29 Kasım 2026)

- **Kapalı anahtar:** `AccountConfig` (`SolvatoCore/App/Account.swift`) sunucu adresi ve Google istemci kimliği girilene
  kadar hesabı kapalı tutar. Kapalıyken hiçbir hesap ekranı ya da tanıtım adımı görünmez, ağ kodu çağrılmaz; uygulama
  bugünkü gibi. TestFlight'ta görünmesi için aşağıdaki adımlar gerekir.
- **Birleştirme cihaz paylarıyla:** belgede her cihazın kendi eklediği istatistik ayrı durur (yalnız o cihaz yazar);
  hesaptaki toplam payların birleşimi. "Turlardan yeniden hesaplama" ile aynı sonucu verir: bir tur yalnız onu çözen
  cihazın payında, bir kez sayılır; toplam süre, XP, günlük soru/doğru sayıları payların toplamı. Seri: en son oynanan
  cihazınki (aynı günse uzunu); yıldız konu konu en yükseği. Kurallar `SolvatoCore/Logic/Sync.swift`, örnekler
  `SyncTests` (iki cihaz, çevrimdışı turlar, Misafir birleştirme, ayarlar, sıfırlama, meydan okuma).
- **Var olan hesaba girişte** hesaptaki ayarlar telefondakilerin önüne geçer (telefondaki ilerleme toplanır).
- **Yaş:** yalnız yıl sorulduğu için temkinli: bu yıl doğum günü gelmemiş olsa da 13 olmalı (2026'da 2012 ve öncesi). Ceren, 29 Kasım: böyle kalsın.
- **Hesap var mı sorusu:** yaş, hesabın yeni olduğu anlaşılınca sorulur; bunun için Apple/Google kimliği bir kez
  sunucuya gider, sunucu doğrular ama **hiçbir şey saklamaz** (hesap açma bileti döner). 13 yaş altında bilet atılır,
  başka istek gitmez. Doğum yılı hiçbir istekte yok (test: `SyncTests.testJSONRoundTrip`). Sözleşme `hesap-api.md`.
- **Eşitlenmeyen ayar alanları:** hatırlatma ve saati, tanıtım ve ipuçlarının görülmesi, "Serini koru" teklifi,
  İlerleme'deki başlangıç listesi (`Sync.settingsKeys`).
- **Eşitleme güvenliği** (inceleme sonrası): aynı anda tek eşitleme; gönderilirken telefonda değişiklik olursa sonuç
  yazılmaz, yeniden birleştirilir. Çevrimdışıyken gönderilmemiş ilerleme varsa **Çıkış yap** yapılmaz ("Çıkış
  yapılamadı…" mesajı). Kimlik iptali ya da 401'den sonra aynı hesaba dönülünce cihaz payı korunur (iki kez sayılmaz).
  Açılıştaki Apple kontrolünde yalnız kesin iptal çıkış yaptırır. Tanınmayan yeni belge biçimi üzerine yazılmaz.
- Bilinen sınır: her girişte belgeye yeni cihaz payı eklenir, eskiler silinmez (belge 512 KB'ye yaklaşırsa ele alınacak).
- Google düğmesinde Google logosu yok (yalnız yazı); açmadan önce Google'ın düğme kuralına bakılacak.

## Açılış durumu (29 Kasım 2026)

Sunucu kuruldu (`https://solvato.solfado.workers.dev`, D1 Doğu Avrupa), Google iOS istemcisi ve Apple anahtar kimlikleri
girildi. Çalışma dalında: `Solvato.entitlements` (Apple ile giriş), `AccountConfig.serverBase` dolu (hesap açık),
`PrivacyInfo.xcprivacy` toplanan veri türleri (User ID, Other User Content) ve güvenlik taramasındaki beklenen liste,
`hukuk.json` gizlilik metni taslağı (yeni "Hesap" bölümü, Çocuklar, KVKK). App Store Connect gizlilik beyanı güncellendi (Ceren, 29 Kasım: User ID, Other User Content; bağlı, App Functionality, takip yok). Gizlilik metni onaylandı, KVKK veri sorumlusu eklendi, Apple .p8 yüklendi (`/health`: apple ok). **Önceden kalan not:** Ceren'in gizlilik
metni onayı ve Apple .p8 anahtarının Cloudflare'e yüklenmesi; App Store Connect gizlilik beyanının güncellenmesi.

## Açmadan önce (ilk plan)

1. ~~Sunucu~~ yazıldı ve kuruldu: `https://solvato.solfado.workers.dev` (29 Kasım). Google istemci kimliği girildi.
2. Ceren: Cloudflare hesabı; Apple Developer'da App ID'ye "Sign in with Apple"; Google Cloud Console'da iOS OAuth
   istemcisi.
3. `ios-native/Solvato/Solvato.entitlements` (`com.apple.developer.applesignin: [Default]`) ve `project.yml`'de
   `CODE_SIGN_ENTITLEMENTS`. Apple'da yetenek açılmadan eklenirse TestFlight imzası bozulur; o yüzden henüz yok.
4. `AccountConfig.serverBase` ve `googleClientId` doldurulur (güvenlik taraması yalnız `https://…workers.dev` kabul eder).
5. Gizlilik: `PrivacyInfo.xcprivacy` `NSPrivacyCollectedDataTypes` (User ID, Other User Content; bağlı, App
   Functionality, izleme yok) ve `scripts/native-guvenlik.py`'deki beklenen liste; `hukuk.json` `privacy` (KVKK
   aydınlatma, "Çocuklar" bölümü 13 yaş kuralı); App Store Connect gizlilik beyanı; `docs/URUN.md`,
   `docs/APP-STORE-KONTROL.md`.
6. `ui-testleri.txt`: tanıtım, Profil ve Ayarlar görüntüleri (hesap açıkken); TestFlight'ta iki cihazla kabul ölçütleri.

## Ceren'in yapacakları (uygulama oturumundan önce)

- **Cloudflare hesabı** (ücretsiz): sunucu ve veritabanı burada çalışır. Hesap varsa oturumda adım adım bağlarız.
- **Apple Developer**: App ID'ye "Sign in with Apple" yeteneği (adımlar uygulama oturumunda).
- **Google Cloud Console**: proje ve iOS OAuth istemcisi (adımlar uygulama oturumunda).
- Uygulama birden çok oturum sürer: önce sunucu (`solvato-admin`), sonra uygulama tarafı. İlk oturum sunucuyla başlar.
