# Android sürümü (Kotlin, native)

6 Aralık 2026. Karar: Ceren, 6 Aralık ("Kotlin ile başlayalım"). Kod `solvato-android` reposunda yazılır; bu doküman
ölçüttür, bitince `inceleyici` ajanı buna göre karşılaştırır.

## Amaç

Android telefon ve tablet kullanan öğrenci ve öğretmenler için Solfado'nun **iOS sürümüyle birebir aynı** native
sürümü: aynı ekranlar, metinler, renkler, ölçüler, animasyonlar, sesler ve kurallar. Anketteki öğrencilerin bir kısmı
Android kullanıyor ve iOS yayınından sonraki ilk iş olarak kararlaştırıldı (`docs/URUN.md`).

## Başvuru kaynağı

- **Referans iOS uygulamasıdır** (`solvato-ios` `main`, Build 2045 ve sonrası): `ios-native/` kodu, `ekranlar`
  dalındaki görüntüler ve `docs/ozellikler/` altındaki bütün özellik dokümanları (native-ios, tanitim, hesap, analitik,
  widget, tur-ekranlari, erisilebilirlik-ipad, revizeler…). Bu doküman yalnız **Android'e özel** olanı ve farkları yazar;
  geri kalan her kural o dokümanlardaki haliyle geçerlidir.
- Metinler `SolvatoCore`'dan **harfi harfine** alınır. Aşağıdaki "Bilinçli farklar" dışında bir fark gerekiyorsa önce
  Ceren'e sorulur ve o bölüme yazılır.
- iOS'a sonradan gelen bir değişiklik Android'e de yapılır (iki uygulama ayrışmaz). Ortak veri dosyaları (aşağıda)
  ikisinde aynı tutulur.

## Kullanıcı ne görür

iPhone'daki uygulamanın aynısı. Sırasıyla: karşılama ekranı (Misafir / Google), tanıtım (gizlilik onayı Başla'nın
üstünde), Ana sayfa · İlerleme · Öğren · Profil sekmeleri, bütün soru turları (nota, ritim, akor, kulak, müzik
terimleri), tur sonucu ve kutlamalar, Öğren dersleri, İlerleme (dönem kartı, zorlandığın notalar, seri, konular, son
turlar), Profil ve ünvanlar, Ayarlar (hesap, öğretmen kodu, hatırlatıcı, tema, ses, titreşim, kullanım verisi, Bize yaz,
gizlilik, lisanslar), oyunlar (Günün meydan okuması, Arkadaşına meydan oku, Akor düellosu), Ritmi Tut, haftalık rapor
paylaşımı ve ana ekran widget'ı.

### Android'e özel davranışlar

- **Geri tuşu / geri hareketi** (sistem): uygulamadaki geri düğmesiyle aynı işi yapar.
  - Soru turunda, Ritmi Tut'ta ve düelloda: çıkış onayı açılır (`ExitConfirm`); onay açıkken geri onayı kapatır.
  - Alt sayfa ya da pencere açıksa önce o kapanır.
  - Ana sayfa dışındaki bir sekmenin kökünde: Ana sayfa sekmesine döner. Ana sayfada: uygulamadan çıkar.
  - Tanıtımda: bir önceki adıma döner; ilk adımda karşılama ekranına.
  - Android 13+ "geri önizleme" hareketi bu kurallarla çalışır.
- **Tablet** (en kısa kenar ≥ 600 dp): iPad düzeni (üstte sekme kapsülü, iki sütunlu İlerleme ve Profil, soru
  ekranında yatayda iki sütun, iPad ölçüleri). Telefon dikey kilitli; yalnız soru turu ve akor turu yan çevrilebilir
  (iPhone kuralı). Tablet her yönde.
- **Kenardan kenara ekran**: durum ve gezinme çubuğu arkasına çizilir, içerik sistem çubuklarına göre içeri alınır;
  çubuk simgeleri temaya göre açık/koyu.
- **Yazı boyutu**: Android'in yazı boyutu ayarı iOS Dinamik Yazı gibi uygulanır; aynı alt ve üst sınırlar (`AppTypeSize`),
  büyümemesi gereken yerler (klavye, halka, rozet, porte) sabit.
- **Bildirim izni** (Android 13+): yalnız hatırlatıcı açılırken sorulur. Reddedilirse anahtar kapalı kalır ve altında
  "Bildirim izni kapalı. Ayarlar'dan açabilirsin." yazar, dokununca uygulamanın sistem bildirim ayarı açılır.
  Hatırlatma telefon yeniden başlayınca da kurulur.
- **Paylaşım**: Android paylaşım penceresi; metinler aynı, mağaza satırı "Solfado'yu Google Play'den indir: <Play
  bağlantısı>".
- **Karşılama ekranı**: Apple düğmesi yok. Google düğmesinin altında küçük not: "Apple ile açılan hesaplar şimdilik
  yalnız iPhone ve iPad'de." Hesap metnindeki "iPad'inde" → "tabletinde".
- **Widget** (ana ekran; kilit ekranı Android telefonlarda yok): küçük ve orta boy, iOS ana ekran widget'ıyla aynı
  bilgiler (seri, bugünkü hedef, akşam uyarısı) ve aynı görünüm; dokununca bugünün turu başlar, iOS'taki istisnalarla
  (`kilit-ekrani-widget.md` "Dokununca").
- **Ses**: telefon sessiz moddayken de ses gelir (medya sesi; iOS kuralı). Ritmi Tut gecikmesi cihaza göre ölçülür,
  iOS'taki `audioLatency` düzeltmesi aynı mantıkla.
- **Titreşim**: doğru/yanlış için iOS'taki kısa titreşimlerin Android karşılığı; Ayarlar'daki anahtar aynı.

## Kurallar ve sınır durumları

- **Hesap**: yalnız Misafir ve Google. Aynı Google hesabı iPhone'da ve Android'de **aynı Solfado hesabıdır** (Android
  OAuth istemcisi iOS'unkiyle aynı Google Cloud projesinde açılır, böylece kullanıcı kimliği aynı kalır). Eşitleme,
  hesap silme, 13 yaş kuralı, var olan hesaba girince Misafir ilerlemesinin silinmesi: `hesap.md` ile aynı.
- **Çevrimdışı**: her şey çalışır; kullanım verisi sıraya alınır (en çok 1000), eşitleme sonra denenir. Kullanıcıya hata
  gösterilmez (iOS ile aynı).
- **Koyu/açık tema**: uygulama ayarı ve "Sistem"; bütün renkler token'lardan.
- **Uygulama kapatılıp açılınca**: açık tur, sekme ve kaydırma yeri iOS'taki kurallarla korunur; Android'in arka planda
  uygulamayı kapatması (işlem ölümü) durumunda da.
- **Ekran döndürme ve tablet bölünmüş ekran**: veri kaybolmaz, açık tur sürer.
- **En düşük sürüm**: Android 8.0 (API 26); hedef sürüm Google Play'in o günkü zorunlu hedefi.

## Teknik çerçeve (uygulama oturumu için)

- **Dil ve arayüz**: Kotlin + Jetpack Compose. Yalnız Android platformu ve Google'ın AndroidX/Jetpack kütüphaneleri
  (Compose, Glance, Credential Manager ve Google kimlik kütüphanesi, gerekirse WorkManager). Başka üçüncü taraf kod,
  analitik ya da reklam SDK'sı **yok**. Ağ isteği yalnız kendi sunucumuza (`HttpURLConnection`), iOS'taki üç yerden
  (hesap, kullanım verisi, Bize yaz).
- **Kullanım verisi olayları** iOS'takiyle aynı adlar ve alanlarla gider; `open` olayında ünvan (`rank`, 1–15) ve toplam
  XP (`xp`) de var (`panel-unvan.md`).
- **Modüller**:
  - `core`: saf Kotlin/JVM; `SolvatoCore`'un karşılığı (mantık, metinler, VoiceOver/TalkBack metinleri, nota çizim
    verisi, ses sentezi, kalıcılık biçimi). Linux'ta testli. `SolvatoCore` testlerinin hepsi aynı girdi ve beklentilerle
    taşınır.
  - `app`: Compose ekranları, yalnız çizer (iOS kuralı: mantık ve metin `core`'da).
  - `widget`: Glance.
- **Ortak veri dosyaları** iOS'tan kopyalanır ve bir betikle eşit tutulur: altın tablolar (`Fixtures/altin/`),
  `soru-bankasi.json`, `smufl.json`, `senaryolar.json`, `tokens.json`, `icons.json`, `ses.json`, `hukuk.json`, yazı
  tipleri (Bravura, Outfit, JetBrains Mono). CI, kopyaların `solvato-ios` `main` ile aynı olduğunu denetler.
- **Müzik terimi yazı tipi**: iOS'taki Times New Roman Android'de yok; yerine onun açık lisanslı, aynı ölçülü karşılığı
  Liberation Serif italik (yalnız Android'de; lisansı `solvato-android` `hukuk-android.json`, Lisanslar sayfasında
  listenin sonunda). Karar: Ceren, 6 Aralık ("hangisi uygunsa").
- **Depolama**: anahtar adları ve JSON biçimi iOS ile aynı (adlar yeniden adlandırılmaz; yeni anahtar `solvato_`
  önekiyle).
- **Ekran görüntüleri**: Robolectric + Roborazzi ile Linux'ta (emülatörsüz), iOS'taki test senaryolarıyla aynı adlar;
  telefon ve tablet, koyu ve açık. `main`e her gönderimde GitHub Actions görüntüleri `solvato-android` `ekranlar` dalına
  koyar; iOS görüntüleriyle yan yana karşılaştırılır.
- **Dağıtım**: GitHub Actions imzalı AAB üretir ve Google Play **dahili test** kanalına yükler (iOS'taki TestFlight
  karşılığı; inceleme beklemeden, en çok 100 kişi). Sürüm kodu 2000 + koşu numarası (iOS'la aynı düzen).
- **Repo**: `solvato-android`'deki dondurulmuş React kopyası `react-arsiv` dalına alınır; `main` Kotlin projesiyle
  yeniden başlar. `solvato-ios` `CLAUDE.md`'deki "solvato-android: kod yazma" kuralı güncellenir; `solvato-android`'e
  aynı çalışma kurallarıyla bir `CLAUDE.md` yazılır.

## Sunucu ve site (solvato-admin, site)

- **Google girişi**: Android'in Credential Manager'dan aldığı kimlik belgesi (web istemci kimliği hedefli) sunucuda
  doğrulanır; iOS'un mevcut akışı değişmez. Yeni ayar `GOOGLE_WEB_CLIENT_ID` (gizli değil). Credential Manager "[16] Account
  reauth failed" verirse (iki testçide, 14 Aralık) Google Play hizmetlerinin eski hesap penceresiyle bir kez daha
  denenir (`play-services-auth`, aynı web istemci kimliği); o da olmazsa hata kodu `eski-<durum>` (10 = imza/istemci ayarı). Kök sebep (16 Aralık) Cloud'da Play'in imza
  zincirindeki ilk anahtarın (C8:69…) Android istemcisinin olmamasıydı; üç Play anahtarı da eklenince giriş çalıştı
  (`PLAY-REHBERI.md` 5a).
- **Admin paneli**: üstte platform süzgeci (Hepsi / iOS / Android); "Cihaz" bölümünde iOS sürümü yerine Android için
  Android sürümü. Kullanım verisi zaten `platform: android` kabul ediyor.
- **Hesap silme sayfası** (Google Play şartı: hesap açılabilen uygulamada web'den silme isteği bağlantısı): sitede
  `/hesap-silme/` sayfası; uygulamadaki Hesabı sil adımlarını anlatır ve sayfada Google ya da Apple ile giriş yapılarak
  hesap silinir (Ceren'in kararı, 7 Aralık: sunucu e-posta saklamadığı için e-postayla gelen istek bir hesaba
  bağlanamaz). Tarayıcıdaki kimlik belgesi sunucunun `POST /web/delete` yoluna gider. Metin `scripts/site.mjs`'te;
  düğmeler `site/ayarlar.json`'daki `googleWebClientId` / `appleServicesId` doluysa görünür.

## Bilinçli farklar (iOS'a göre)

| Konu              | Android                                                                                                                                           |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Giriş             | Apple ile giriş yok; karşılama ekranında not (Ceren, 6 Aralık)                                                                                    |
| Widget            | Yalnız ana ekran; kilit ekranı widget'ı yok                                                                                                       |
| Geri              | Sistem geri tuşu ve hareketi (yukarıdaki kurallar)                                                                                                |
| Mağaza bağlantısı | Paylaşım metinlerinde Google Play                                                                                                                 |
| Bildirim          | Android 13+ izin akışı ve kapalı izin notu                                                                                                        |
| Platform metni    | "iPad'inde" → "tabletinde"; Ayarlar'daki sürüm satırı aynı ("Sürüm 1.0")                                                                          |
| Saat seçici       | Hatırlatma saati Android'in kendi saat seçicisiyle (24 saat), iOS'taki çark değil (Ceren, 7 Aralık)                                               |
| Widget önerisi    | "Nasıl eklenir?" penceresi Android adımlarıyla (ana ekrana basılı tut → Widget'lar) (Ceren, 7 Aralık)                                             |
| Giriş hatası      | "Giriş yapılamadı…" mesajının sonunda kısa hata kodu, ör. "(kod: no_credential-10)" (14 Aralık; testte Google girişi sessizce başarısız oluyordu) |
| Yan düzen         | Telefon yan çevrilince durum çubuğu gizli (iPhone'da yan düzende zaten görünmez) (14 Aralık)                                                      |
| Puan ver          | Google'ın puanlama penceresi yerine kendi penceremiz: "Puan ver" Play'deki sayfayı açar, "Sonra" (puan-ver.md; Ceren, 17 Aralık)                  |

## Google Play hazırlığı

- **Ceren'in yapacakları** (adım adım rehber: `docs/PLAY-REHBERI.md`; görseller `solvato-android/magaza/`):
  1. Google Play Console geliştirici hesabı (25 dolar, kimlik doğrulaması).
  2. Google Cloud'da (iOS'taki projede) iki OAuth istemcisi: **Web uygulaması** (kimliği uygulamaya ve sunucuya
     `GOOGLE_WEB_CLIENT_ID` olarak girer) ve **Android** (paket adı `com.solvato.app`, Play Console'daki imza SHA-1
     parmak izi).
  3. Play Console'da API erişimi için hizmet hesabı; anahtarı GitHub sırrı olarak (CI dahili teste yükleyebilsin).
  4. Mağaza kaydı: ad "Solfado: Nota Okuma", kısa açıklama, uzun açıklama, simge, öne çıkan görsel (1024×500), telefon
     ve tablet ekran görüntüleri (hazırlarım).
  5. **Veri güvenliği** formu (iOS gizlilik beyanının karşılığı; hazır cevap listesi veririm), içerik derecelendirmesi
     anketi, hedef kitle ve içerik. Hedef kitlede 13 yaş altı seçilirse Google'ın Aileler politikası geçerli olur;
     uygulama reklamsız ve kimlik toplamadığı için uyumlu, ama seçim o gün birlikte yapılır.
  6. **Kapalı test**: uygulama **tamamen bitince** başlar (Ceren, 6 Aralık); en az 12 kişi, 14 gün boyunca. Test
     edecek Android kullanıcılarının listesi şimdiden toplanabilir (Tally'deki Android'li öğrenciler, öğretmenler).
     Geliştirme sırasında Ceren ve yakın çevresi **dahili test** kanalından dener.
  7. 14 gün dolunca üretim erişimi başvurusu, sonra yayın.

## Aşamalar

| #   | İş                                                                                                      |
| --- | ------------------------------------------------------------------------------------------------------- |
| A0  | Repo, Gradle, CI (testler, görüntüler, imzalı AAB, dahili test yüklemesi), ortak dosya eşitleme betiği  |
| A1  | `core`: SolvatoCore'un Kotlin'e taşınması, bütün testleri ve altın tablolar                             |
| A2  | Tasarım sistemi (token, yazı tipi, ortak parçalar), sekmeler ve gezinme, geri tuşu                      |
| A3  | Karşılama, tanıtım, Ana sayfa, soru turları, tur sonucu, kutlamalar, ses ve titreşim                    |
| A4  | Öğren, İlerleme, Profil, Ayarlar, oyunlar, Ritmi Tut, öğretmen kodu, paylaşım ve haftalık rapor         |
| A5  | Hesap (Google) ve eşitleme, kullanım verisi, Bize yaz, hatırlatıcı, widget; sunucu ve panel değişikliği |
| A6  | Tablet düzeni, TalkBack ve yazı boyutu denetimi, performans, iOS görüntüleriyle karşılaştırma           |
| A7  | Play kaydı, görseller, veri güvenliği, kapalı test (12 kişi × 14 gün), yayın                            |

Kaba tahmin: A0–A6 birkaç hafta; ardından 14 günlük kapalı test ve Google'ın incelemesi.

## Kabul ölçütleri

- [ ] `core` testleri Linux'ta geçer; `SolvatoCore`'daki her test dosyasının Kotlin karşılığı var ve altın tablolar
      aynı çıktıyı verir.
- [ ] Ortak veri dosyaları `solvato-ios` `main` ile bayt bayt aynı (CI denetimi).
- [ ] Her ekranın telefon ve tablet, koyu ve açık görüntüsü iOS görüntüsüyle yan yana aynı düzende; farklar yalnız
      "Bilinçli farklar" tablosundakiler.
- [ ] Kullanıcıya görünen bütün metinler iOS'takiyle aynı (yalnız tablodaki farklar).
- [ ] Soru turunda sistem geri hareketi çıkış onayını açar; onay açıkken geri onayı kapatır.
- [ ] İlerleme sekmesindeyken geri Ana sayfaya döner; Ana sayfada geri uygulamadan çıkar.
- [ ] Telefon dikey kilitli; soru turu ve akor turu yana çevrilince iki sütun olur. Tablet her yönde çalışır.
- [ ] Açık bir tur, uygulama arka planda sistem tarafından kapatılıp yeniden açılınca kaldığı yerden sürer.
- [ ] Karşılama ekranında Misafir ve Google var, Apple yok ve altında not yazar.
- [ ] iPhone'da Google ile açılmış bir hesapla Android'de giriş yapılınca aynı ilerleme gelir; Android'de yapılan tur
      iPhone'da görünür.
- [ ] Hesabı sil hesabı ve sunucudaki ilerlemeyi siler (iOS ile aynı); sitede `/hesap-silme/` sayfası açılır.
- [ ] Hatırlatıcı açılırken Android 13+'ta bildirim izni istenir; reddedilince not görünür; telefon yeniden başlayınca
      hatırlatma yine gelir.
- [ ] Kullanım verisi `platform: android` ile gelir; panelde platform süzgeci Android sayılarını ayırır; Ayarlar'dan
      kapatınca hiçbir istek gitmez.
- [ ] Bize yaz mesajı panele düşer.
- [ ] Ana ekran widget'ı (küçük, orta) seri ve hedefi gösterir; dokununca bugünün turu başlar; açık tur ve tanıtım
      korunur.
- [ ] Sessiz modda ses gelir; Ritmi Tut dokunuşları gecikme düzeltmesiyle doğru değerlendirilir (gerçek cihazda
      denenir).
- [ ] TalkBack bütün düğmeleri ve piyano tuşlarını iOS'taki VoiceOver metinleriyle okur; en büyük yazı boyutunda taşma
      yok.
- [ ] Ağ taraması: yalnız kendi sunucumuza giden üç dosya; başka adres, analitik ya da reklam kütüphanesi yok.
- [ ] Uygulama boyutu (AAB'den indirilen) 25 MB'ı aşmaz; soğuk açılış orta segment telefonda 1,5 sn'nin altında.
- [ ] Dahili test kanalına CI'dan imzalı sürüm yüklenir.

## Kapsam dışı

- Apple ile giriş (sonraki sürüm; tarayıcı akışı ve sunucu işi gerekir).
- Kilit ekranı widget'ları, Wear OS, Android Auto, Chromebook'a özel düzen.
- iOS ve Android'i tek bağlantıda birleştiren "indir" sayfası (paylaşılan meydan okumada karşı tarafın platformuna göre
  mağaza açan sayfa); ileride düşünülebilir.
- Yeni özellik: Android sürümü iOS'ta olanı yapar, fazlasını değil.
- E-postayla kodlu giriş, Solvato Plus, öğretmen paneli.

## Etkilenen dosyalar (tahmini)

- `solvato-android`: yeni Kotlin projesi (`core`, `app`, `widget`), `.github/workflows/`, `CLAUDE.md`, `README.md`,
  eşitleme betiği; React kopyası `react-arsiv` dalına.
- `solvato-admin`: `worker/src/providers.ts` (Android Google belgesi), `worker/src/stats.ts` ve `panel-html.ts`
  (platform süzgeci), `wrangler.toml` (`GOOGLE_WEB_CLIENT_ID`), testleri.
- `solvato-ios`: `CLAUDE.md` (Android kuralı), `docs/URUN.md`, `hukuk.json` (platformdan bağımsız gizlilik metni, hesap
  silme sayfası metni), `scripts/site.mjs` (yeni sayfa), gerekirse `SolvatoCore` metinlerinde platform ayrımı (iOS
  davranışı değişmez).

## Gizlilik etkisi

- **Yeni veri türü yok.** Android'de toplanan veri iOS'takinin aynısı: hesap (Google kimliği, ilerleme, ayarlar),
  anonim kullanım verisi (rastgele cihaz numarası, `platform: android`, Android sürümü), Bize yaz.
- **Gizlilik metni** (`hukuk.json`) iki platformu da kapsayacak şekilde güncellenir: "iOS sürümü" → "işletim sistemi
  sürümü (iOS ya da Android)", "Apple ya da Google" ifadeleri Android'de yalnız Google için geçerli olacak şekilde.
  Anlam değişmiyor ama metin avukatın okuduğu metin olduğu için **değişiklik yayından önce Ceren'e gösterilir**; uygulama
  ve site aynı metni gösterir.
- Google Play **Veri güvenliği** formu iOS beyanıyla aynı içerikte doldurulur; hesap silme web sayfası eklenir.
- Android reklam kimliği (AAID) kullanılmaz; manifestte reklam kimliği izni bildirilmez.
