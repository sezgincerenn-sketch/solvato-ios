# Kişisel veri sunucumuzda kalmasın: ilerleme kullanıcının kendi hesabında, kullanım verisi kimliksiz

Durum: **kodu yazıldı (26 Aralık 2026), telefonda denenmedi**; sunucu yayına alınmadı, eski veriler silinmedi. Ceren
onayladı 22 Aralık. Yayın sırası ve denemeler `docs/ACIK-ISLER.md` 6. Sunucu `solvato-admin`. Bitince `inceleyici` ajanının karşılaştıracağı ölçüttür.

## Amaç

KVKK 9. madde (2024): kişisel verinin yurt dışına düzenli aktarımı için yeterlilik kararı ya da Kurul'un standart
sözleşmesi gerekir. Sunucumuz Cloudflare'in ücretsiz planında, AB'de; bu planda standart sözleşme imzalanamıyor, açık
rıza da düzenli aktarıma dayanak olamıyor. Bugün sunucuda üç tür kişisel veri var: hesap (Apple/Google kimliği,
ilerleme, ad), kullanım verisi (kalıcı cihaz numarasıyla) ve Bize yaz (mesaj, e-posta).

Bu değişiklikle **sunucumuza hiçbir kişisel veri gelmez**, Google ve Apple ile giriş kalır, para ödenmez, kullanım
paneli büyük ölçüde kalır (Ceren, 21 Aralık).

## Değişen ürün kararları (`docs/URUN.md` ve CLAUDE.md'ler güncellenir)

- **Hesap = kullanıcının kendi bulutu.** Google ile girişte ilerleme kullanıcının kendi Google Drive'ında, yalnız
  uygulamanın görebildiği gizli klasörde (`appDataFolder`, izin `drive.appdata`). Apple ile girişte kullanıcının kendi
  iCloud'unda (iCloud anahtar-değer deposu). Sunucuda kimlik, ilerleme, ad tutulmaz.
- **Kullanım verisi kimliksiz:** kalıcı cihaz numarası kalkar; olaylar kimseye bağlanamayan sayımlar olarak gider.
  Anonim veri KVKK kapsamında değil.
- **Bize yaz e-postaya döner:** uygulama içi form ve paneldeki mesajlar kalkar.
- **Sunucu yalnız:** kimliksiz sayımlar + admin paneli, meydan okuma bağlantı sayfaları, 60 günlük geçiş.
- Uygulamanın bağlandığı yerler: Google (giriş ve Drive), Apple (iCloud), kendi sunucumuz (yalnız kimliksiz sayımlar ve
  geçiş). `scripts/native-guvenlik.py` beklenen listesi buna göre.
- Android'de Apple ile giriş yok (bugünkü gibi). Google hesabı iPhone ve Android'de aynı Drive klasörünü kullanır, yani
  **iPhone ↔ Android eşitlemesi Google ile sürer**. Apple ile girenler yalnız Apple cihazları arasında eşitlenir.

## Kullanıcı ne görür

### Değişmeyenler

Karşılama ekranı (Misafir / Google / Apple; Android'de Misafir / Google), 13 yaş kontrolü, Ayarlar'da en üstte Hesap
bölümü, "Çıkış yap", "Hesabı sil", profildeki ad, bütün ders, oyun ve öğretmen kodu ekranları, Misafir kullanım.

### Google ile giriş

- Google'ın izin penceresinde bugünkü satırlara ek olarak Drive satırı çıkar (metni Google'ın: kabaca "Google
  Drive'ınızdaki kendi yapılandırma verilerini görme, oluşturma ve silme"). İzin verilmezse: "Solfado ilerlemeni Google
  hesabına kaydedemedi. Giriş için Drive iznini vermen gerekiyor." + "Tekrar dene" / "Vazgeç" (Misafir devam eder).
- Google'ın sayfasında Drive kutusu **boş** gelir (Ceren'in telefonu, 27 Aralık). Bu yüzden "Google ile devam et"e basınca önce şu pencere çıkar (Ceren, 27 Aralık): "Google senden izin isteyecek" / "İlerlemen kendi Google hesabında saklanacak. Google'ın sayfasında Google Drive kutusu çıkarsa işaretle. Bu izin yalnız Solfado'nun kendi kaydı için: Drive'ındaki dosyalarını, fotoğraflarını ve e-postalarını göremeyiz." + "Vazgeç" (solda) / "Devam et" (sağda). Apple'da çıkmaz.
- Bugünkü kural sürer: yeni hesapta (Drive'da Solfado dosyası yoksa) telefondaki ilerleme hesaba taşınır; dosya varsa
  telefondaki Misafir ilerlemesi silinir, hesaptaki gelir ve tanıtım atlanır (`hesap.md`).

### Apple ile giriş (iPhone/iPad)

- Apple penceresi bugünkü gibi. Giriş cihazda biter; sunucuya bir şey gitmez.
- Cihazda iCloud kapalıysa (ya da Solfado için iCloud kapalıysa) giriş yine olur, Hesap bölümünde not: "iCloud kapalı:
  ilerlemen yalnız bu cihazda. Diğer cihazlarına taşımak istersen cihazının Ayarlar uygulamasında en üstteki adına dokun, "iCloud"dan Solfado'yu aç."

### Ayarlar › Hesap

- Bugünkü satırlara ek, küçük yazı: Google'da "İlerlemen Google hesabında saklanır.", Apple'da "İlerlemen iCloud'unda
  saklanır."
- "Hesabı sil" onayı metni: "Google hesabındaki (iCloud'undaki) Solfado ilerlemen kalıcı olarak silinir. Bu cihazdaki
  ilerleme de silinir." Silme: Drive dosyası / iCloud kaydı silinir, Google'da erişim izni geri alınır (`revoke`).

### Kullanım verisi

- Ayarlar › Diğer › "Kullanım verisi paylaş" anahtarı **kalır** (kimliksiz olsa da kapatma hakkı kalsın). Tanıtımdaki
  "Gizlilik" kartı kalır; metni: "Solfado'yu geliştirebilmemiz için hangi ekranların ne kadar kullanıldığını kimliksiz
  sayılar olarak gönderir. Seni ya da cihazını tanıtan hiçbir şey gitmez."

### Bize yaz

- Ayarlar › Yardım ve destek › "Bize yaz" e-posta uygulamasını açar: alıcı solfado.destek@gmail.com, konu "Solfado
  destek", gövdenin altında "Uygulama 1.x (20xx) · iOS 18.2 · telefon" satırı (kullanıcı silebilir).
- E-posta uygulaması yoksa ekran: "E-posta uygulaması bulunamadı. Bize şu adresten yazabilirsin:" + adres + "Kopyala".

## Kurallar ve sınır durumları

### Eşitleme

- Birleştirme kuralları **değişmez**: `Sync` (`SyncDocument`, cihaz payları, damgalı ayarlar, `epoch`) olduğu gibi
  kullanılır; yalnız belgenin okunup yazıldığı yer değişir (`Logic/Sync.swift`, `SyncTests` aynı).
- **Drive:** tek dosya `solfado-ilerleme.json`, `appDataFolder` içinde. Yazarken çakışma: oku → `Sync.merge` → yaz;
  yazmadan önce dosyanın değişip değişmediği sürümüne bakılır, değiştiyse yeniden oku–birleştir (en çok 3 deneme).
- **iCloud:** `NSUbiquitousKeyValueStore`, tek anahtar `solvato_syncDoc` (en büyük belge bugün ~15 KB; sınır 1 MB).
  Dışarıdan değişiklik bildirimi gelince birleştir.
- **Belirteçler:** Google yenileme belirteci yalnız cihazda (iOS Anahtar Zinciri, Android şifreli depolama); hiçbir
  yere gönderilmez. iOS'ta Google OAuth bugünkü gibi sistem tarayıcı penceresiyle + PKCE; kod Google'da cihazdan
  belirtece çevrilir. Android'de Credential Manager ile giriş, Drive izni Google'ın yetkilendirme istemcisiyle
  (`AuthorizationClient`, Google kimlik kitaplığı; yeni üçüncü taraf kod yok, bağımlılık kuralı içinde).
- Çevrimdışı: bugünkü gibi; değişiklik bekler, bağlantı gelince eşitlenir. Drive/iCloud hatası kullanıcıya yalnız Hesap
  bölümünde küçük notla gösterilir ("Son eşitleme: …").
- **Google Drive dolu:** ilerleme telefonda kalır, uygulama çalışmaya devam eder; Hesap bölümünde "Google Drive'ında yer
  yok, ilerlemen yalnız bu cihazda." Yer açılınca eşitleme kendiliğinden sürer ve not kalkar. **Uygulayıcı doğrular:**
  iCloud anahtar-değer deposu kullanıcının iCloud alanından sayılmıyor mu (beklenen: sayılmıyor).
- Çıkış: bugünkü gibi cihazdaki ilerleme silinir; buluttaki kalır. Google'da yerel belirteç silinir.
- Apple ile girişte Apple belirteci alınmaz (yetki kodu sunucuya gönderilmez, belirtece çevrilmez); hesap silmede
  iptal edilecek belirteç olmaz. **Uygulayıcı doğrular:** App Store kuralı 5.1.1(v) bunu kabul ediyor mu; kabul
  etmiyorsa sunucuda hiçbir şey saklamayan tek bir "Apple belirtecini iptal et" geçişi eklenir ve Ceren'e sorulur.
- **Uygulayıcı doğrular:** iOS ve Android Google istemcileri aynı Google Cloud projesinde olduğundan aynı
  `appDataFolder`'ı görüyor mu (beklenen: evet). Görmüyorsa iPhone ↔ Android eşitlemesi gider; Ceren'e sorulur.

### Kullanım verisi (kimliksiz)

- Kalıcı cihaz numarası (`solvato_analytics_v1` içindeki kimlik) silinir ve bir daha üretilmez. Olaylarda kimlik,
  sıra numarası ya da cihazı ayırt eden bir alan olmaz; zaman yalnız **gün**.
- Sayımlar cihazda hesaplanır, bir kez gider:
  - `active_day` (günde bir kez), `active_week` (takvim haftasında bir kez), `install` (ilk açılışta bir kez).
  - `return`: kurulumdan tam 1, 7 ve 30 gün sonraki günde açılırsa, her biri bir kez (panelin bugünkü tanımı; alanlar:
    `day: 1|7|30`, `cohortWeek`). Kurulum tarihi yalnız cihazda.
  - `first`: cihazda ilk kez olunca bir kez; alan `what: round_started|round_finished|account|teacher_code|reminder`.
    Hunideki "Sonrası" sayıları bundan gelir.
  - `week_profile`: takvim haftasında bir kez, haftanın ilk açılışında. Ünvan, uygulama sürümü, işletim sistemi sürümü,
    tema, büyük yazı, VoiceOver/TalkBack, dil **ayrı ayrı** sayımlar olarak gider (tek kayıtta birleşmez; birleşimi az
    kullanıcıda bir cihazı ayırt edebilir). Ünvan ve "Cihaz ve sürüm" tabloları bundan okunur.
  - Yeni sürüme güncellenen eski kurulumlar `install`, `return` ve daha önce yaptıkları için `first` göndermez.
  - Bugünkü olaylar (tanıtım adımları ve sonu, tur sonu/çıkışı, ders açma, çalışma süresi, öğretmen kodu,
    hatırlatma, hesap olayları) kimliksiz ve gün hassasiyetinde. `open` kalkar (yerine
    `active_day` ve `week_profile`); XP gönderilmez, yalnız ünvan ve son ünvana yaklaşıp yaklaşmadığı (evet/hayır, eşik panelin bugünkü `NEAR_XP`'si; telefonda hesaplanır, `week_profile` içinde ayrı sayım).
- Sunucu: IP yalnız Cloudflare'in istek sınırı sayacında, saklanmaz ve günlüğe yazılmaz (bugünkü gibi). Kimlik
  olmadığından istek sınırı cihaz başına değil IP başına (sayaç saklanmaz).
- Panel: günlük/haftalık aktif = `active_day`/`active_week` sayısı; kurulum = `install`; geri gelme = `return` /
  o haftanın `install`; ortalama çalışma süresi = toplam / günlük aktif. Tanıtım hunisi, konu, ders, yanlış nota
  tabloları olay sayısıyla. Ünvan ve cihaz dağılımı haftalık: seçilen aralığın **son tam haftası** gösterilir, haftalar toplanmaz (aynı cihaz her hafta yeniden sayılırdı). **Gider:** tek cihazın yolculuğu, konu başına farklı cihaz sayısı, seviye
  dağılımında "son seviye" (yerine tanıtım sonundaki seviye sayımı).
- `scripts/aylik-durum.py` ve büyüme panosu yeni tablolardan okur; geçmiş aylar için eski rakamlar panoda kalır.

### Sunucu ve geçiş (60 gün)

- Yeni sürüm ilk açılışta, oturum varsa: sunucudan belgeyi **bir kez** okur (`GET /sync`), Drive'a/iCloud'a yazar
  (oradaki varsa `Sync.merge`), sonra sunucudaki hesabı siler (`DELETE /account/moved`; `DELETE /account` Apple iznini de kaldırırdı). Google kullanıcısı Drive iznini
  vermek için önce şu pencereyi görür (Ceren, 27 Aralık): "İlerlemen artık senin hesabında" / "İlerlemen bundan sonra bizim sunucumuzda değil, kendi Google hesabında saklanacak; biz göremeyeceğiz. Şimdi Google senden ek izin isteyecek. Bu izin yalnız Solfado'nun kendi kaydı için: Drive'ındaki dosyalarını, fotoğraflarını ve e-postalarını göremeyiz." + "Şimdi değil" (solda) / "Devam et" (sağda). "Şimdi değil" diyen ya da Google penceresinde iptal eden **Misafir olmaz**: hesabı açık, ilerlemesi telefonda kalır; 3 gün sonra yeniden sorulur, Ayarlar › Hesap'taki "Google izni ver" satırından da açılır. Pencere açılış animasyonundan sonra çıkar. Apple kullanıcısı bir şey görmez.
- **Önce yaz, sonra sil:** sunucudaki hesap ancak Drive'a yazılan belge geri okunup doğrulanınca silinir. iCloud'da
  yükleme doğrulanamaz: iCloud kapalıysa sunucudaki hesap silinmez, 60 günün sonunda silinir. Yarıda kalan geçiş
  sonraki açılışta yeniden denenir.
- **İkinci cihaz:** ilk cihaz geçince sunucudaki hesap gider, öteki cihazın oturumu 401 alır. Eski sürümde cihaz bugünkü
  gibi Misafir'e döner, ilerleme telefonda kalır (`endSession(wipe: false, keepSync: true)`). Yeni sürümde 401 geçişi
  durdurmaz: telefondaki ilerleme saklanan eşitleme kaydıyla (cihaz kimliği, taban) buluttaki belgeyle birleşir. "Dosya
  varsa Misafir ilerlemesi silinir" kuralı, saklanan eşitleme kaydı olan cihazda **uygulanmaz** (bugünkü `begin` gibi).
- **60 günden sonra güncelleyen:** sunucuda hesap yoktur; telefondaki ilerleme aynı adımla Drive'a/iCloud'a yazılır.
  Yalnız sunucuda kalmış ilerleme (telefon değişmiş, uygulama silinmiş) geri gelmez.
- Sunucu, yeni sürüm yayınlanınca: `POST /auth/*` ve `POST /account` yeni hesap açmaz (eski sürüme "bağlanamadı"
  döner); `PUT /sync` kaydetmez ve **hata döner** (başarı dönerse eski sürüm değişikliği gönderilmiş sayar, ilerleme kaybolur); `GET /sync` ve `DELETE /account` geçiş için 60 gün çalışır. `POST /v1/events`
  (eski sürümün kimlikli olayları) kaydetmeden 204 döner. `POST /v1/messages` kaydetmeden döner.
- Hemen silinir: eski kullanım tabloları (`an_devices`, `an_events`, `an_days`), `messages` (Ceren son mesajları
  okuduktan sonra). 60 gün sonra: `users`, `identities`, `sessions`, `docs` tabloları ve hesap yolları silinir.
- Apple'ın sunucudan sunucuya bildirim adresi (`/apple/notifications`) 60 gün sonra kaldırılır.

### Metinler ve beyanlar

- `hukuk.json` `privacy` yeniden yazılır: "Sunucumuz seni tanıtan hiçbir veri almaz. Hesap açarsan ilerlemen kendi
  Google hesabında ya da iCloud'unda saklanır; biz göremeyiz. Kullanım verisi kimliksiz sayılardır." KVKK bölümü: hesap
  verisinin bizde olmadığı, kullanım sayılarının anonim olduğu, Bize yaz yerine e-posta (Gmail) ve saklama süresi.
- Site: "Hesap silme" sayfası: "Uygulamada Ayarlar › Hesap › Hesabı sil; ya da Google hesabında Güvenlik › Üçüncü
  taraf erişimi › Solfado › Erişimi kaldır (Drive'daki Solfado verisi silinir); Apple'da Ayarlar › [adın] › Apple ile
  giriş › Solfado." Sunucuya bağlı web silme formu kalkar.
- App Store gizlilik beyanı: bağlı veri yok; "Usage Data", bağlı olmayan, amaç Analytics. Google Play veri güvenliği
  formu buna göre. (Ceren girer; adımlar uygulamada yazılır.)

## Uygularken doğrulananlar (26 Aralık 2026)

- **Apple izni:** hesap silinince Apple'daki giriş izni sunucusuz geri alınamaz; Apple'ın kuralı bu durumda kullanıcıyı
  elle kaldırmaya yönlendirmeyi kabul ediyor. Bu yüzden Apple'ın silme onayında bir cümle daha var (dokümanda yoktu).
- **iCloud yeri:** anahtar-değer deposu kullanıcının iCloud kotasından düşmez (uygulama başına 1 MB sınırı var).
- **Doğrulanamayan, telefonda denenecek:** iPhone ile Android'in aynı Drive klasörünü görmesi (beklenen, Google açıkça
  yazmıyor); "iCloud kapalı" algısı; telefonda iki Google hesabı varken Android'in doğru hesabı sessizce kullanması.

## Ceren'in yapacakları (uygulama sırasında adım adım yazılır)

1. Google Cloud Console: Drive API'yi açmak ve izin ekranına `drive.appdata` iznini eklemek (Google'a göre "önerilen,
   hassas olmayan" izin; ağır inceleme yok).
2. Apple Developer: uygulamaya iCloud (anahtar-değer deposu) yeteneği (proje dosyasından yapılır; gerekirse portalda
   onay).
3. Panelde son Bize yaz mesajlarını okumak (sonra silinir).
4. App Store Connect gizlilik beyanı ve Play veri güvenliği formu.
5. İki cihazda deneme: Google ile giriş + eşitleme (iPhone ↔ Android dahil), Apple ile giriş + iCloud, hesap silme,
   eski hesapla güncelleme (geçiş).

## Kabul ölçütleri

- [ ] Sunucu kodunda kişisel veri yazan hiçbir yol kalmadı: yeni sürümde hiçbir istek kimlik, ad, e-posta, belirteç ya da
      ilerleme taşımıyor (sunucu testleri + uygulama ağ katmanı testleri).
- [ ] Google ile giriş: Drive izni isteniyor; ilerleme `appDataFolder/solfado-ilerleme.json`'da; ikinci cihazda (iPhone
      ve Android) aynı hesapla girince ilerleme geliyor.
- [ ] Apple ile giriş: ilerleme iCloud'da; iPad'de aynı Apple kimliğiyle geliyor; iCloud kapalıyken not görünüyor.
- [ ] Drive izni verilmezse uyarı ve "Tekrar dene"; Misafir devam ediyor.
- [ ] Drive "yer yok" hatası verince ilerleme telefonda kalıyor, Hesap bölümünde uyarı görünüyor; yer açılınca eşitleme
      sürüyor (test).
- [ ] `SyncTests` değişmeden geçiyor; yeni depolama katmanı için çakışma testi (iki cihaz aynı anda yazar, hiçbir tur
      kaybolmaz).
- [ ] Hesabı sil: Drive dosyası / iCloud kaydı siliniyor, Google izni geri alınıyor, cihaz Misafir'e dönüyor.
- [ ] Geçiş: eski sunucu hesabıyla güncellenen uygulama ilerlemeyi kaybetmeden buluta taşıyor ve sunucudaki hesap
      siliniyor (sunucuda `users` satırı yok).
- [ ] Geçiş sınırları (test): bulut yazımı başarısızsa sunucudaki hesap silinmiyor; ikinci cihazın gönderilmemiş turları
      kaybolmuyor ve iki kez sayılmıyor; 60 günden sonra güncelleyenin telefondaki ilerlemesi buluta yazılıyor.
- [ ] Kullanım olaylarında kimlik yok, zaman gün; `active_day` günde bir, `install` bir, `return` 1/7/30. günde bir kez, `first` her tür için bir kez, `week_profile` haftada bir
      gidiyor (çekirdek testleri). Panel bu sayılardan aynı başlıkları gösteriyor.
- [ ] Eski sürümün (2045) olayları ve mesajları sunucuya kaydedilmiyor (sunucu testi).
- [ ] Bize yaz e-posta uygulamasını hazır alıcı/konu/sürüm satırıyla açıyor; e-posta uygulaması yoksa adres ve
      "Kopyala".
- [ ] Gizlilik metni, site (gizlilik + hesap silme) ve `native-guvenlik.py` beklenen listesi güncel.
- [ ] Android aynı ölçütler (Apple hariç).

## Kapsam dışı

- Sunucuyu Türkiye'ye taşımak, ücretli plan, standart sözleşme.
- Solvato Plus ve öğretmen paneli: sunucu gerektirir; o gün yeniden hukuki değerlendirme yapılır.
- Apple ile girişin Android'e gelmesi.
- Kullanıcının buluttaki verisini uygulama dışında görüntüleme.

## Etkilenen dosyalar (tahmini)

- iOS: `Solvato/Account/*` (sunucu yerine Drive/iCloud deposu, Google belirteç değişimi, geçiş),
  `Solvato/Analytics/*`, `Solvato/Support/SupportNetwork.swift` (kalkar), `Screens/ContactScreen.swift`,
  `Solvato.entitlements` (iCloud KVS), `project.yml`, `PrivacyInfo.xcprivacy`.
- `SolvatoCore`: `App/Account.swift` (metinler, akış), `App/Analytics.swift` (kimliksiz olaylar, 7/30 gün hesabı),
  `App/Support.swift`, `Resources/hukuk.json`, `App/AccessibilityText.swift`, testleri.
- Android: `account/*`, `AnalyticsService.kt`, `screens/ContactScreen.kt`, `core` karşılıkları, manifest.
- Sunucu (`solvato-admin`): `worker/src/index.ts`, `analytics.ts`, `stats.ts`, `messages.ts`, `panel*.ts`, yeni
  migrasyon (yeni sayım tabloları; eski tabloların silinmesi), testler.
- `scripts/native-guvenlik.py`, `scripts/site.mjs` (hesap silme sayfası), `scripts/aylik-durum.py`, `docs/URUN.md`,
  `docs/ozellikler/hesap.md`, `analitik.md`, `android.md`, üç repodaki CLAUDE.md.

## Gizlilik etkisi

Azalır: sunucumuz kişisel veri almaz ve saklamaz. Uygulama Google Drive ve iCloud'a, yalnız kullanıcının kendi hesabına
yazar. Kalan küçük belirsizlikler (Ceren biliyor, 21 Aralık): kullanıcının kendi bulutundaki verinin bizim işlememiz
sayılıp sayılmadığı, kimliksiz sayımın hukuken anonim sayılması, destek e-postalarının Gmail'de durması, web
sayfalarının yurt dışında barındırılması. Gelir başlayınca bir KVKK avukatından tek seferlik görüş alınabilir.
