# Google Play rehberi (Android, A7)

Solfado'nun Android sürümünü Google Play'e koymak için Ceren'in yapacakları, sırayla. Her adım telefondan yapılabilir
(Play Console ve GitHub tarayıcıda açılır; bazı sayfalar telefonda "masaüstü sitesi" ile daha rahat). Bir adımı
bitirince Claude'a "X tamam" demen yeterli; sıradakini birlikte yaparız. Teknik ayrıntı: `docs/ozellikler/android.md`.

**Önce bil:** 2023'ten sonra açılan kişisel geliştirici hesaplarında Google, uygulamayı herkese açmadan önce **kapalı
test** ister: en az **12 kişi**, **14 gün** boyunca uygulamayı yüklü tutmalı. Kapalı test, uygulama tamamen bitince
başlar (Ceren, 6 Aralık); o zamana kadar sen ve yakın çevren **dahili test** kanalından dener (TestFlight gibi, inceleme
beklemez).

## 1. Geliştirici hesabı

1. play.google.com/console → Google hesabınla gir → **Kişisel** hesap → 25 dolar öde.
2. Kimlik doğrulaması (kimlik fotoğrafı) ve telefon numarası doğrulaması. Onay birkaç gün sürebilir.
3. "Geliştirici adı" mağazada görünür: App Store'daki satıcı adınla aynı yaz.

## 2. Uygulamayı oluştur

Play Console → **Uygulama oluştur**:

| Alan                   | Yaz                 |
| ---------------------- | ------------------- |
| Uygulama adı           | Solfado: Nota Okuma |
| Varsayılan dil         | Türkçe – tr-TR      |
| Uygulama mı oyun mu    | Uygulama            |
| Ücretsiz mi ücretli mi | Ücretsiz            |
| Beyanlar (iki kutucuk) | İşaretle            |

## 3. Yükleme anahtarı (bir kez)

Play'e gönderilen her paket bu anahtarla imzalanır. Bilgisayar gerekmez; GitHub'ın makinesi üretir:

1. GitHub → `solvato-android` → **Actions** → solda **Yükleme anahtarı üret** → **Run workflow** → yeşil düğme.
2. Bir dakikada biter. İşin sayfasında en altta **yukleme-anahtari** çıktısını indir (zip).
3. Zip'in içindeki üç metni GitHub'a sır olarak gir: `solvato-android` → **Settings** → **Secrets and variables** →
   **Actions** → **New repository secret**. Ad ve değer:
   - `IMZA_ANAHTARI` → `IMZA_ANAHTARI.txt` dosyasının bütün içeriği (uzun bir metin)
   - `IMZA_ADI` → `solfado`
   - `IMZA_SIFRESI` → `IMZA_SIFRESI.txt` dosyasının içeriği
4. Zip'i (içindeki `yukleme.jks` ile) **Google Drive'da** bir klasöre yedekle. Kaybolursa Play desteğinden yeni anahtar
   istenir; uygulama silinmez ama birkaç gün sürer.
5. GitHub'da işin sayfasından çıktıyı sil (çöp kutusu simgesi). Bu sırları Claude'a ya da sohbete yazma.

## 4. İlk paket (dahili test)

1. GitHub → `solvato-android` → Actions → **Dahili test** → Run workflow. (Ya da Claude'a "dahili testi başlat" de.)
2. Bitince işin sayfasından **solfado-aab** çıktısını indir; içinde `app-release.aab` var.
3. Play Console → Solfado → **Test et ve yayınla › Test › Dahili test** → **Yeni sürüm oluştur**.
   - "Play Uygulama İmzalama" sorulursa **Google tarafından yönetilsin** (önerilen) seç.
   - `app-release.aab` dosyasını yükle, sürüm notuna "İlk deneme" yaz → **Kaydet** → **Sürümü incele** → **Yayınla**.
4. **Testçiler** sekmesi → e-posta listesi oluştur (kendi Gmail'in ve yakınların) → **Bağlantıyı kopyala**. Bağlantıyı
   telefonunda açıp "Test kullanıcısı ol" de, sonra Play Store'dan yükle.

İlk yükleme elle yapılır; sonrakileri GitHub kendisi gönderir (5. adım).

## 5. Google ile giriş ve otomatik yükleme

**a) Google ile giriş** (Android'deki "Google ile devam et" ve hesap silme sayfası için). **Tamam, 11 Aralık:** web
istemcisi uygulamaya, sunucuya ve siteye girildi.

1. Play Console → **Test et ve yayınla › Kurulum › Uygulama imzalama** → "Uygulama imzalama anahtarı sertifikası"
   altındaki **SHA-1** satırını kopyala (gizli değil).
2. console.cloud.google.com → iOS için kullandığın proje → **API'ler ve Hizmetler › Kimlik bilgileri** →
   **Kimlik bilgisi oluştur › OAuth istemci kimliği**:
   - Tür **Android**, paket adı `com.solvato.app`, SHA-1: az önce kopyaladığın.
   - Bir tane daha: tür **Web uygulaması**, ad "Solfado web". **Yetkilendirilmiş JavaScript kaynakları**na
     `https://sezgincerenn-sketch.github.io` ekle.
   - **Play birden çok imzalama anahtarı gösteriyorsa** (Google Play ile korunanlar › Google Play Uygulama
     İmzalama'yı yönetin: klasik, kuantum uyumlu ve "Önceki uygulama imzalama anahtarları"), **her birinin SHA-1'i
     için ayrı bir Android istemcisi** aç. Telefon imza zincirinin tamamını görür; biri eksikse giriş "eski-10" ya da
     "user_canceled-16" ile düşer. **16 Aralık'ta Tamam:** Solfado Android Play (5D:D9…), Play 2 (DA:2E…, kuantum),
     Play 3 (C8:69…, ilk anahtar), Yükleme (84:C0…). Anahtar bir daha değişirse yenisini de ekle.
3. Web istemcisinin **İstemci kimliği**ni (`….apps.googleusercontent.com` ile biter, gizli değil) Claude'a yaz. Claude
   uygulamaya, sunucuya ve hesap silme sayfasına girer; Android'de hesap bölümü o zaman görünür.

**b) Otomatik yükleme** (her "Dahili test" koşusu paketi Play'e kendisi göndersin):

1. Google Cloud aynı proje → **IAM ve Yönetici › Hizmet hesapları** → **Hizmet hesabı oluştur**, ad "play-yukleme" →
   Bitti. Hesaba gir → **Anahtarlar › Anahtar ekle › Yeni anahtar › JSON** → bir dosya iner.
2. Google Cloud'da **Google Play Android Developer API**'yi etkinleştir (üstteki aramaya yaz → Etkinleştir).
3. Play Console → **Kullanıcılar ve izinler** → **Yeni kullanıcı davet et** → hizmet hesabının e-postası
   (`play-yukleme@….iam.gserviceaccount.com`) → **Uygulama izinleri**: Solfado → "Test kanallarına sürüm yayınla" ve
   "Uygulama bilgilerini görüntüle" → Davet et.
4. GitHub `solvato-android` → Secrets → `PLAY_HIZMET_HESABI` → JSON dosyasının bütün içeriği. Sonra dosyayı telefondan
   sil.

## 6. Mağaza kaydı

Play Console → **Büyüme › Mağazada görünme › Ana mağaza girişi**:

| Alan                            | Yaz / yükle                                                                                                       |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Uygulama adı                    | Solfado: Nota Okuma                                                                                               |
| Kısa açıklama                   | Nota okuma, ritim, kulak ve akor pratiği; her gün birkaç dakikalık turlarla. (76/80, App Store tanıtım metninden) |
| Tam açıklama                    | Aşağıdaki "Tam açıklama" metni (App Store açıklamasının Android karşılığı; anahtar kelimeler içinde)              |
| Uygulama simgesi                | `solvato-android` › `magaza/play-simge.png` (512×512)                                                             |
| Öne çıkan görsel                | `magaza/one-cikan.png` (1024×500)                                                                                 |
| Telefon ekran görüntüleri       | `magaza/telefon/` içindeki 9 dosya, sırayla (1–9)                                                                 |
| 10 inç tablet ekran görüntüleri | `magaza/tablet/` içindeki 9 dosya. 7 inç tablet için de aynıları yüklenebilir                                     |

### Tam açıklama

Play'de anahtar kelime kutusu yok; App Store'daki kelimeler (nota, okuma, piyano, solfej, ritim, müzik, teori, porte,
sol anahtarı, fa anahtarı, kulak, akor, deşifre, ders) metnin içinde. Ceren, 9 Aralık. Yalnız uygulamada olan
özellikler yazılır; "çocuklar için" denmez.

```text
Solfado, piyano öğrencileri için nota okuma, ritim, kulak ve akor pratiği. Her gün birkaç dakikalık, 10 soruluk turlarla porteyi okumayı alışkanlık hâline getir: öğretmeninle birlikte çalış, zorlandığın notaları tekrar et, serini koru. Dersin yerini almaz, derse hazırlanmanı kolaylaştırır.

NE ÇALIŞIRSIN
• Sol anahtarı ve fa anahtarı notaları: porteye bak, piyanoda tuşu bul
• Diyez ve bemol, ek çizgiler
• Ritim ve ölçü: nota değerleri, sus işaretleri, noktalı notalar
• Ritmi Tut: metronomla dinle, ritmi dokunarak çal
• Akorlar: majör ve minör akorları tanı, tuşlarını bas
• Kulak: duyduğun notayı ve akoru bul
• Müzik terimleri: dinamikler, tempo, artikülasyon
• Nota yazımı

ADIM ADIM ÖĞREN
Öğren sekmesinde notalardan akorlara kısa dersler var. Başlangıç, Orta ve İleri seviyeler; seviyen yükseldikçe yeni sorular açılır. Deşifre becerin her turla biraz daha hızlanır.

İLERLEMENİ GÖR
Günlük hedef, seri, XP ve 15 ünvan. İlerleme sayfasında doğruluk oranın, zorlandığın notalar ve haftalık özetin var.

OYUNLAR
• Günün meydan okuması: herkese aynı 10 soru
• Arkadaşına meydan oku: kodu gönder, aynı soruları o da çözsün
• Akor düellosu: iki kişi tek telefonda, akoru ilk bulan kazanır

ÖĞRETMENİNLE BİRLİKTE
Öğretmenin hangi notaları ve hangi seviyede çalışacağını bir kodla gönderir; kodu girince uygulama o ayarlarla kurulur. Haftalık raporunu tek dokunuşla öğretmenine gönderebilirsin.

VE DAHA FAZLASI
• Günlük hatırlatıcı ve ana ekran widget'ı
• Telefon ve tablette çalışır; koyu ve açık tema
• İnternet olmadan çalışır
• Hesap gerekmez; istersen Google ile hesap açıp ilerlemeni cihazların arasında taşırsın
• Reklam yok, ücretsiz

Solfado ile müzik teorisi ve solfej pratiği her gün birkaç dakika.
```

Dosyaları GitHub'da açıp **Download raw** ile telefona indirebilirsin.

**Kategori** (Mağaza ayarları): Eğitim. **İletişim e-postası**: App Store'daki destek e-postası. **Web sitesi**:
`https://sezgincerenn-sketch.github.io/solvato-ios/destek/`.

## 7. Uygulama içeriği

Play Console → **Politika › Uygulama içeriği**. Her bölüm için cevaplar. **Tamam, 12 Aralık:** 10 beyanın hepsi
tamamlandı (reklam kimliği Hayır, sağlık/finans/resmi kurum yok, kategori Eğitim, etiketler Eğitim · Müzik aleti · Müzik
ve ses).

- **Gizlilik politikası:** `https://sezgincerenn-sketch.github.io/solvato-ios/gizlilik/`
- **Uygulama erişimi:** "Tüm işlevler özel erişim gerektirmez" (Misafir olarak her şey açık).
- **Reklamlar:** Hayır, reklam içermiyor.
- **İçerik derecelendirmesi:** anketi doldur; e-posta, kategori **Referans, Haber veya Eğitim**. Şiddet, cinsellik,
  küfür, uyuşturucu, kumar sorularının hepsine **Hayır**. "Kullanıcılar birbiriyle etkileşebilir ya da içerik
  paylaşabilir mi?" → **Hayır** (paylaşım telefonun kendi menüsüyle, uygulama içinde sohbet yok). "Konum paylaşılır mı"
  → Hayır. "Dijital satın alma" → Hayır. Beklenen sonuç: **3+ / Herkes**.
- **Hedef kitle ve içerik:** yalnız **13–15, 16–17, 18+** (Ceren, 11 Aralık; App Store'da Kids seçilmediği gibi).
  Aileler programına girilmez; uygulama yine herkese açık, "çocuklar için" diye tanıtılmaz.
- **Oturum açma bilgileri (eski adı Uygulama erişimi):** Hayır, kısıtlanmış bölüm yok.
- **Haber uygulaması:** Hayır. **Devlet uygulaması:** Hayır. **Finans, sağlık:** Hiçbiri.
- **Veri güvenliği:** aşağıdaki tablo.

### Veri güvenliği cevapları

Genel sorular:

| Soru                                                    | Cevap                                                                                          |
| ------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Uygulama kullanıcı verisi topluyor ya da paylaşıyor mu? | **Evet**                                                                                       |
| Toplanan veriler aktarım sırasında şifreleniyor mu?     | **Evet** (HTTPS)                                                                               |
| Hesap oluşturma yöntemi                                 | **OAuth** (Google ile giriş)                                                                   |
| Kullanıcı verilerinin silinmesini isteyebilir mi?       | **Evet**. Hesap silme adresi: `https://sezgincerenn-sketch.github.io/solvato-ios/hesap-silme/` |
| Üçüncü taraflarla paylaşılıyor mu?                      | **Hayır** (Cloudflare yalnız barındırıyor; bu "paylaşım" sayılmaz)                             |

Toplanan veri türleri (hepsi **paylaşılmıyor**, **geçici değil**):

| Play'deki tür                                | Ne                                                | İsteğe bağlı mı            | Amaç                               |
| -------------------------------------------- | ------------------------------------------------- | -------------------------- | ---------------------------------- |
| Kişisel bilgiler › Kullanıcı kimlikleri      | Google'ın verdiği hesap numarası (hesap açılırsa) | Evet                       | Uygulama işlevleri, Hesap yönetimi |
| Kişisel bilgiler › Ad                        | Profilde yazılan ad (hesap açılırsa eşitlenir)    | Evet                       | Uygulama işlevleri                 |
| Kişisel bilgiler › E-posta adresi            | Bize yaz'da yazılırsa                             | Evet                       | Uygulama işlevleri (cevap vermek)  |
| Mesajlar › Diğer uygulama içi mesajlar       | Bize yaz mesajı                                   | Evet                       | Uygulama işlevleri                 |
| Uygulama etkinliği › Uygulama etkileşimleri  | Kullanım verisi (tur, ders, ekran olayları)       | Evet (Ayarlar'dan kapanır) | Analiz                             |
| Uygulama etkinliği › Diğer kullanıcı içeriği | İlerleme ve ayarlar (hesap açılırsa)              | Evet                       | Uygulama işlevleri                 |
| Cihaz veya diğer kimlikler                   | Kullanım verisindeki rastgele kurulum numarası    | Evet (Ayarlar'dan kapanır) | Analiz                             |

Toplanmayanlar: konum, fotoğraf, kişiler, takvim, finans, sağlık, ses kaydı, reklam kimliği, cihaz modeli.

Bu tablo iOS gizlilik beyanının ve `hukuk.json` gizlilik metninin karşılığıdır; uygulamaya veri gönderen yeni bir şey
eklenirse ikisiyle birlikte güncellenir.

## 8. Kapalı test (uygulama bitince)

**Durum, 12 Aralık:** Alpha kanalı açıldı (Türkiye, liste "Android test", sürüm 2002). Mağaza bilgileri ve beyanlarla
birlikte ilk incelemeye gönderildi; aynı gün onaylandı ve kapalı test yayında (geçici ad kalktı). Taslak uygulamalarda ilk inceleme kapalı test sürümüyle yapılıyor; dahili test
incelenmez. Onaydan sonra katılma bağlantısı (Alpha › Test kullanıcıları) testçilere gönderilir; 14 gün, 12. testçi
katıldığı günden sayılır.

1. Play Console → **Test › Kapalı test** → yeni kanal → dahili testteki sürümü buraya da yükle (Claude GitHub'dan
   gönderir).
2. Testçiler: en az **12 kişi**, Google hesaplarıyla (Gmail). Bir e-posta listesi ya da Google Grubu kullan. Tally'deki
   Android kullanan öğrenciler ve öğretmenler iyi aday.
3. Katılım bağlantısını testçilere gönder; her biri bağlantıdan "Test kullanıcısı ol" deyip Play Store'dan yükler.
   **Yalnız kapalı testin bağlantısını gönder** (`https://play.google.com/apps/testing/com.solvato.app`). Dahili testin
   bağlantısıyla katılanlar başta sayıldı (14 Aralık, 7), sonra sayı her gün düştü (17 Aralık: 11 → 9); herkese kapalı
   testin bağlantısı gönderildi. Sayı Kontrol paneli › Üretime erişim'de.
4. **14 gün** boyunca uygulama yüklü kalmalı ve kullanılmalı. Google bu sürede geri bildirim ve kullanım arar; Bize yaz
   mesajları ve kullanım verisi panelde görünür.

## 9. Üretim başvurusu ve yayın

**Durum, 17 Aralık:** kapalı testte 12 testçi (15 kişiye kapalı testin bağlantısı gönderildi). 14 gün en erken
**31 Aralık**ta dolar; Kontrol paneli › Üretime erişim'deki üçüncü madde işaretlenince **Üretime başvur** açılır.

1. 14 gün dolunca Play Console → **Kontrol paneli** → **Üretim erişimi için başvur**. Sorulara (test nasıl geçti, ne
   düzelttin) kısa cevap; Claude taslak hazırlar.
2. Onay gelince (birkaç gün) → **Üretim** → yeni sürüm → yayınla. İlk inceleme birkaç gün sürebilir.
3. Yayınlanınca Claude'a sürüm kodunu söyle; "yayındaki derleme" notu Android için de tutulur.
4. Yayın günü Claude panelden Google'ın test robotlarını siler (Ceren'in kararı, 15 Aralık: kapalı test boyunca
   silinmez, canlıya çıkarken bir kerede). 15 Aralık'ta 18 Android cihazın 9'u robot görünüyordu: Android 11, 2–17 dk,
   yeni sürüm yüklendikten sonra gece gelen; ve yalnız `analytics_off` gönderen cihaz. Silmeden önce liste Ceren'e
   gösterilir.
