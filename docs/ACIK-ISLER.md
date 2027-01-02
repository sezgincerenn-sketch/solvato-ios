# Açık işler

Yarım kalan ve tarihi gelince yapılacak işler; yeni oturum buradan devam eder. Biten maddeyi silip ilgili dokümana
taşı. Son güncelleme: 2 Ocak 2027.

## 1. Android yayını (üretim erişimi onaylandı, 2 Ocak 2027)

- **Onay geldi** (Ceren, 2 Ocak). Sürüm **2015** derlendi (dal `claude/confident-franklin-38fpln`, `e5e6fc0`; iOS karşılığı TestFlight 2067): Ocak
  yenilikleri ve ilerlemenin kullanıcının Drive'ında saklanması. Sıra: kapalı teste (Alpha) elle yükleme → arkadaşların
  denemesi (Google girişi, geçiş, iPhone ile eşitleme) → yayın günü üretim. Üretimde henüz sürüm yok. **2015 kapalı teste yüklendi, Google incelemesinde**
  (Ceren, 2 Ocak).
- **Başvuruldu: 31 Aralık 2026, 14:19.** Google genelde 7 gün içinde hesap sahibine e-postayla cevap verir, uzayabilir.
  Cevaplarda yazılanlar: testçiler Ceren'in arkadaşları (ücretli sağlayıcı yok, 15 kişiye bağlantı), 100'den fazla tur,
  Google girişi / yan çevirme ipucu / çalışma süresi düzeltmeleri, 13 yaş ve üzeri; "herkese açmadan önce son sürümü aynı
  test kullanıcılarıyla bir kez daha deneyeceğim".
- **Durum:** kapalı test (Alpha, Türkiye, liste "Android test") 17 Aralık'tan beri 12 testçide. 15 kişiye kapalı testin
  bağlantısı gönderildi: `https://play.google.com/apps/testing/com.solvato.app`. Dahili testin bağlantısı sayılmıyor
  (sayı 11 → 9 düştü); testçilere yalnız bu bağlantı gönderilir.
- **Kural:** en az 12 testçinin her biri kesintisiz 14 gün kayıtlı olmalı. Sayı düşerse yeni katılanın 14 günü
  katıldığı günden sayılır; tarih kayar.
- **Ceren'in kararı (22 Aralık; 21 Aralık'taki "önce şu anki sürümle yayın" kararının yerine):** üretime 31 Aralık
  civarında başvurulur, ama onay gelince Android **hemen herkese açılmaz**. Herkese açılış, kişisel veri değişikliği
  (madde 6, `veri-kullanici-hesabinda.md`) bitene kadar bekler; böylece Android kullanıcılarının kişisel verisi
  sunucumuza hiç girmez. Yayına Ocak güncellemesini ve bu değişikliği içeren sürüm çıkar.
- Kapalı test durdurulmaz. Play'e yüklemeyi Ceren elle yapar.
- **Onaydan sonra:** onayın bir süresi var mı Play Console'da bakılır (doğrulanmadı). Yeni sürüm önce aynı testçilere
  gider (giriş ve kayıt değişiyor), sonra **Üretim**'e "Kitaplıktan ekle" ile → yayın. Sonra `CLAUDE.md`'ye Android
  için "yayındaki derleme" satırı eklenir (iOS'taki 2045 satırı gibi).
- **Sürümler:** Android sürüm kodu = 2000 + "Dahili test" iş akışı koşu numarası. Dahili testte 2008 yayında (16
  Aralık). 2009 (teşhis için gösterilen imza parmak izleri kaldırılmış temiz sürüm) GitHub'da derlendi, Play'e
  yüklenmedi; Ceren'in kararı: bir sonraki düzeltmeyle birlikte yüklenecek. Kapalı testte inceleme görmüş son sürüm
  2004 civarı; üretimde kapalı testteki sürüm şart değil.
- Ayrıntılar: `docs/PLAY-REHBERI.md` 8–9.

- **Android'de meydan okuma bağlantısı (2 Ocak):** iPhone'dan gönderilen bağlantı bazı Android telefonlarda uygulama yerine
  mağazayı açıyordu. Play'in üç imza anahtarından yalnız birinin SHA-256'sı sunucudaydı; canlıda yalnız
  `ANDROID_CERT_SHA256` ayarı değiştirildi (Ceren'in onayıyla; kod ve veri aynı). Çalışmayan telefonda yeniden denenecek.
  `solvato-admin` `main`inde hâlâ tek anahtar var: dal birleşmeden `main`den `deploy` yapılırsa sorun geri gelir.

- **App Store 1.0.1 (derleme 2067) incelemeye gönderildi (2 Ocak):** "Manually release" seçili. Onay gelince **Release'e
  basılmaz**; yayın günü (madde 6) Android ve sunucuyla birlikte yapılır.
- **Android 2015 üretim için onaylandı (2 Ocak), yayınlanmadı:** iPhone 1.0.1 onayı bekleniyor. Yayından hemen sonra Android de
  tüm ülkelere açılacak (App Store tüm dünyada açık; öneri, Ceren henüz "olur" demedi). Şimdilik yalnız Türkiye, "Yönetilen yayınlama" açık; Yayın
  özeti › "Yayınlanmaya hazır olan değişiklikler"de bekler, yayın gününe kadar **yayınlanmaz**. Yanlışlıkla oluşan
  "Açık test 2015" sürümü gönderilmedi, gönderilmeyecek. Yönetilen yayınlama açıkken kapalı test güncellemeleri de elle
  yayınlanır. Bağlantı iki Android telefonda uygulamayı açtı; üçüncüsünde mağaza açılmıştı (sunucu düzeltmesinden
  hemen sonra, Google'ın ön belleği eskiyken; yeniden denenmedi).

## 2. Panelden Google test robotlarını silmek (Android yayın günü)

- **Ceren'in kararı (15 Aralık):** kapalı test boyunca silinmez; canlıya çıkarken bir kerede, **liste Ceren'e
  gösterilip onayıyla**. Kalıcı silme olduğu için onaysız yapılmaz.
- **Robot işaretleri:** Android 11 (`open` olayında `"ios":"11"`), 2–17 dakika kalıp bir daha gelmeyen, yeni sürüm
  yüklendikten sonra gece gelen, çoğu `lang` "other"; bir de yalnız `analytics_off` gönderen cihaz. 15 Aralık'ta 18
  Android cihazın 9'u böyle görünüyordu. 13 Aralık'tan beri birkaç gün gelen ve tur bitirenler gerçek testçi.
- **Nasıl:** D1 "solvato" (`0d689b88-49b1-4c12-bed4-cbe67b5c1616`), Cloudflare API `…/d1/database/<id>/query`
  (kimlik bilgisini vekil ekler). Bir cihaz için `an_events`, `an_days`, `an_devices` satırları silinir (12 Aralık'ta 4
  cihaz böyle silindi).
- Robot tespitini koda eklemek önerildi; Ceren onaylamadı, yapılmadı.

## 3. Aylık değerlendirme (her ayın başı; ilki Ocak başında "Aralık")

- **Pano:** "Solfado büyüme hedefleri ve aylık durum", Claude yapıtı (Data türü), slug
  `24553ff0-8e35-4e20-91c7-c5541b32937e`, https://claude.ai/artifact/5VDme394bioUTS9dZWKwnM. Hedefler Ceren onaylı (13
  Aralık; `docs/URUN.md` büyüme hedefleri paragrafı).
- **Pano içindeki dosyalar:**
  - `datasets/gerceklesen`: kaynak, yüklenmiş bir JSON dosyası (`source.url` = `/_blob/…`).
  - `datasets/hedefler`: aylık hedefler, CSV. Değişmez.
  - `files/index.html`: sayfa. `#degerlendirme` bölümünde her ay için kısa bir not var.
- **Adımlar:**
  1. Yeni sunucu yayına alınana kadar `python3 scripts/aylik-durum-eski.py > aylik-durum.json`. Sonra
     `python3 scripts/aylik-durum.py onceki.json > aylik-durum.json`; `onceki.json` panodaki son dosya (geçmiş ayların
     rakamları oradan taşınır).
  2. JSON'u pano yapıtına `upload_asset` ile yükle.
  3. `datasets/gerceklesen` belgesinde `source.url`'i yeni adrese ve `updated.at`'i bugüne çevir.
  4. `files/index.html`'deki `#degerlendirme` bölümüne biten ayın notunu ekle (hedefe göre durum, öne çıkan şey).
     Önce panodaki dosyayı oku, sonra yaz.
- Tanımlar: haftalık aktif = eski düzende ay sonundaki son 7 gün, yeni düzende ay içinde biten son tam hafta; geri gelme
  panelle aynı (tam o gün). Yeni düzende aylık aktif bilinemez (boş kalır).

## 5. Ocak güncellemesi (Ceren, 17 Aralık)

Özellik dokümanları yazıldı, Ceren'in onayını bekliyor; her biri ayrı oturumda uygulanır (iOS + Android):

- **TestFlight / dahili test (Ceren, 21 Aralık):** Ocak revizelerinin hepsi bitince tek seferde gönderilir; bitenler
  `main`e gider ama derleme o zamana kadar başlatılmaz.

- `docs/ozellikler/ogretmen-kodu-2.md`: **uygulandı** (iOS + Android, 21 Aralık); ekran görüntüleri ve TestFlight /
  dahili testte deneme bekliyor.
- `docs/ozellikler/meydan-okuma-baglantisi.md`: **uygulandı 21 Aralık** (iOS 2054, Android 2012, sunucu). Play imza
  parmak izi sunucuda (`ANDROID_CERT_SHA256`; Google'ın Digital Asset Links servisi doğruladı). Kalan: Android 2012 ilk
  yayından sonra yüklenecek (Ceren, 21 Aralık; o zamana dek Android'de bağlantı Google Play'i açar) ve spec'teki kabul
  ölçütlerinin cihazda denenmesi.
- `docs/ozellikler/ogren-ritim-besliler.md`: Öğren'e Kelimelerle ritim ve Beşliler çemberi. **Uygulandı** (21 Aralık,
  iOS + Android); TestFlight'ta ses ve hece zamanlaması elle denenecek.
- **Uygulandı** (2 Ocak, iOS + Android): "Solfado'da yenilikler" penceresi (`yenilikler.md`; mağaza notu da orada).
  TestFlight ve kapalı testte telefonda görülecek.
- Yapıldı: puan ver penceresi (`puan-ver.md`, iOS + Android, 21 Aralık).
- Yapıldı: meydan okuma kodu tur sonrası kutuda kalıyordu, düzeltildi (17 Aralık).
- Alınmadı: metronom ("şimdilik koymayalım"). Seviye atlama bildirimi zaten tur sonucunda var.

## 6. Kişisel veri sunucumuzda kalmasın (Ceren, 21 Aralık)

Kod yazıldı (26 Aralık; iOS, Android, sunucu, site; `docs/ozellikler/veri-kullanici-hesabinda.md`). **iPhone'da
denendi (27 Aralık), Android'de denenmedi; sunucu yayına alınmadı, hiçbir veri silinmedi.** Çalışma dalı `claude/confident-franklin-38fpln`; site
`main`e gidince kendiliğinden yayınlanır, yani `main`e geçiş yeni sürümün yayınına yakın yapılır (Ceren'in kararı).

**Durum (27 Aralık):** Ceren Ocak yenilikleriyle birlikte tek seferde denemeye karar verdi. Derleme **2056** bu daldan (`main`
birleştirilmiş, `ee1bc3e`) TestFlight'a yüklendi, ardından düzeltmelerle **2057**; iCloud yeteneği açıldı. Aşağıdaki Google Cloud adımlarını Ceren yaptı
(27 Aralık). Hesap kısmında ciddi sorun çıkarsa Ocak yenilikleri `main`den tek başına yayınlanabilir. Android paketi hazırlanmadı;
Play'e yükleme madde 1'deki kurala bağlı, yüklemeden önce Ceren'e sorulur. O zamana kadar aynı Google hesabıyla iPhone
(Drive) ile Android (eski sunucu) eşitlenmez. Sunucu hâlâ eski olduğu için eski hesabın sunucudan silinmesi ve kullanım
sayıları bu denemede görülemez; yayın gününden sonra bakılır.

**Denemeden önce (Ceren):**

1. console.cloud.google.com → Solfado projesi → **API'ler ve Hizmetler › Kitaplık** → "Google Drive API" → **Etkinleştir**.
2. Aynı projede **Google Auth Platform › Veri erişimi** (Data Access) → **Kapsam ekle** → `…/auth/drive.appdata` → Kaydet.
3. **Google Auth Platform › Kitle** (Audience) → yayın durumu **Üretimde** (In production) olmalı; "Test" ise izin 7 günde
   bir düşer.
4. iCloud yeteneğini `testflight.yml` açar. Derleme imza hatası verirse: developer.apple.com → **Identifiers** →
   `com.solvato.app` → **iCloud** işaretle → Save.

**Telefonda denenecekler:**

**2056'da geçti (Ceren, 27 Aralık):** Google hesabının taşınması (XP aynı), Ayarlar › Hesap satırı, iki cihazda eşitleme,
Bize yaz (Mail'deki hata telefondaki gönderen hesabındandı), öğretmen kodu, Beşliler çemberi, Kelimelerle ritim. **2057'de geçti
(Ceren, 27 Aralık: "Her şey doğru"; WhatsApp mesajları, oynanmış kod uyarısı, Hesabı sil penceresi ve karşılama ekranı görüntüyle):**
kod, sonuç ve günün mesajları WhatsApp'a yazı, kareler ve bağlantıyla gidiyor (Kasım'daki sorun geri gelmedi). **2057'de olmayan:**
"iCloud kapalı" notunun yeni cümlesi (`a10d4b0`). **2061 ve 2064 `main`den gönderildi** (27 Aralık, Kelimelerle ritim ve Terazi); bu daldaki hiçbir değişiklik onlarda yok (29 Aralık'ta Ceren eski meydan okuma mesajını gördü). `main` 29 Aralık'ta bu dala birleştirildi; ikisini birden taşıyan derleme 2065. **2059 ve 2065'te bakılacak:** "Google ile devam et"e basınca çıkan "Google senden izin isteyecek" penceresi (2058'de yok). **Denenemeyen:** açıklayıcı taşıma penceresi ve "Google izni ver" satırı; 1.0'da
Google ile girilmiş, güncellenmemiş bir telefon ister.

Aşağıdakilerden iPhone/iPad'le ilgili olanlar yukarıdakilerle denendi; Android'dekiler Android paketini bekler.

- Google: iPhone'da gir, tur çöz; Android'de aynı hesapla gir, ilerleme gelmeli; ters yönde de. (İki uygulamanın aynı
  Drive klasörünü görmesi bekleniyor ama Google bunu açıkça yazmıyor.)
- Google penceresinde Drive kutusu işaretlenmezse "Tekrar dene / Vazgeç".
- Apple: iPhone'da gir, iPad'de ilerleme gelmeli. iCloud **açıkken** "iCloud kapalı" notu çıkmamalı; kapatınca çıkmalı.
- Android'de telefonda iki Google hesabı varken giriş; uygulamayı kapatıp aç, eşitleme doğru hesapla sürmeli.
- Hesabı sil (iki platform); öteki cihaz Misafir olmalı, ilerlemesi kalmalı.
- **Geçiş:** 1.0'da hesap açılmış telefonu güncelle; ilerleme kaybolmamalı.
- Bize yaz: e-posta uygulaması olan ve olmayan telefonda.

**Yeni sürümün yayınlandığı gün** (daha önce yapılırsa mağazadaki sürümde giriş durur; ayrıntı `solvato-admin` `README.md`
"Yayın sırası"):

1. Ceren panelde son Bize yaz mesajlarını okur.
2. Sunucu yayına alınır (`db:migrate`, `deploy`, `deploy:panel`).
3. `python3 scripts/aylik-durum-eski.py > eski.json`; çıktı panoya yüklenir (madde 3). Tablolar silinince bir daha
   çıkarılamaz.
4. Ceren'in o anki açık onayıyla eski kullanım tabloları ve mesajlar silinir (**geri alınamaz**); sonra
   `scripts/aylik-durum-eski.py` repodan silinir. Madde 2'deki robot temizliğine de gerek kalmaz.
5. App Store Connect gizlilik beyanı (`APP-STORE-KONTROL.md` 10.3) ve Play veri güvenliği (`PLAY-REHBERI.md`) yeni hâliyle.
6. `site/ayarlar.json` "guncelleme" tarihi yayın gününe çekilir.

**Yayından 60 gün sonra:** Ceren'in onayıyla sunucudaki eski hesaplar silinir; sunucudaki geçiş yolları, uygulamalardaki geçiş
kodu (`CloudSync.migrate`, eski oturum anahtarı) ve `hukuk.json`'daki geçiş cümleleri kaldırılır.

**Sürekli:** gizlilik metni destek e-postalarının 12 ay sonra silineceğini söylüyor; Ceren Gmail'de eskileri elle siler
(aylık değerlendirmede hatırlat).

Avukat yok; gelir başlayınca (Solvato Plus'tan önce) KVKK avukatından tek seferlik görüş.

## 4. Küçük açık konular

- **Testçi sayısı:** 15–20'ye çıkmak yedek olur; sayı Kontrol paneli › Üretime erişim'de.
- **Otomatik Play yüklemesi:** GitHub sırrı `PLAY_HIZMET_HESABI` yok; her sürüm elle yükleniyor
  (`docs/PLAY-REHBERI.md` 5b).
- **Google girişi:** Play imza anahtarı bir gün yine değişirse yeni SHA-1 için de Cloud'da Android istemcisi aç
  (`docs/PLAY-REHBERI.md` 5a).
- Ceren'in daha önce sorduğu, cevabı bekleyen iki konu: "responsive" sorusu (büyük ihtimalle tablet düzeni) ve bir
  meydan okuma ekran görüntüsünde görünen "0 sn" satırı.

## Depoların gizliye alınması (yayından sonra konuşulacak)

Üç depo da (`solvato-ios`, `solvato-android`, `solvato-admin`) bilerek herkese açık: açık depoda GitHub'ın Mac sunucusu
ücretsiz (`IOS-TEST-REHBERI.md`). Kod `LICENSE` ile korunuyor (tüm hakları saklı). Ceren'le "sonra bakarız" dendi (2 Ocak'ta
hatırlattı); yayına kadar dokunulmaz. Gizliye almadan önce güncel dakika sınırı ve ücret GitHub'dan doğrulanır.
