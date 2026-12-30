# Açık işler

Yarım kalan ve tarihi gelince yapılacak işler; yeni oturum buradan devam eder. Biten maddeyi silip ilgili dokümana
taşı. Son güncelleme: 29 Aralık 2026.

## 1. Android üretim başvurusu (31 Aralık civarı)

- **Durum:** kapalı test (Alpha, Türkiye, liste "Android test") 17 Aralık'tan beri 12 testçide. 15 kişiye kapalı testin
  bağlantısı gönderildi: `https://play.google.com/apps/testing/com.solvato.app`. Dahili testin bağlantısı sayılmıyor
  (sayı 11 → 9 düştü); testçilere yalnız bu bağlantı gönderilir.
- **Kural:** en az 12 testçinin her biri kesintisiz 14 gün kayıtlı olmalı. Sayı düşerse yeni katılanın 14 günü
  katıldığı günden sayılır; tarih kayar.
- **31 Aralık'ta:** Play Console › Kontrol paneli › Üretime erişim'de üçüncü madde işaretlenince **Üretime başvur**.
  Google kapalı testle ilgili sorular sorar (kaç kişi, ne geri bildirim, ne düzeldi). Claude cevap taslağı hazırlar;
  örnekler: Google girişi (imza anahtarı kaydı eksikti, 16 Aralık), telefonu yan çevirince kesilen ipucu, Android'de
  sayılmayan çalışma süresi (15 Aralık).
- **Ceren'in kararı (22 Aralık; 21 Aralık'taki "önce şu anki sürümle yayın" kararının yerine):** üretime 31 Aralık
  civarında başvurulur, ama onay gelince Android **hemen herkese açılmaz**. Herkese açılış, kişisel veri değişikliği
  (madde 6, `veri-kullanici-hesabinda.md`) bitene kadar bekler; böylece Android kullanıcılarının kişisel verisi
  sunucumuza hiç girmez. Yayına Ocak güncellemesini ve bu değişikliği içeren sürüm çıkar.
- Üretim onayı gelene kadar 2012 ve sonrası Play'e yüklenmez; kapalı test durdurulmaz.
- **Onaydan sonra:** onayın bir süresi var mı Play Console'da bakılır (doğrulanmadı). Yeni sürüm önce aynı testçilere
  gider (giriş ve kayıt değişiyor), sonra **Üretim**'e "Kitaplıktan ekle" ile → yayın. Sonra `CLAUDE.md`'ye Android
  için "yayındaki derleme" satırı eklenir (iOS'taki 2045 satırı gibi).
- **Sürümler:** Android sürüm kodu = 2000 + "Dahili test" iş akışı koşu numarası. Dahili testte 2008 yayında (16
  Aralık). 2009 (teşhis için gösterilen imza parmak izleri kaldırılmış temiz sürüm) GitHub'da derlendi, Play'e
  yüklenmedi; Ceren'in kararı: bir sonraki düzeltmeyle birlikte yüklenecek. Kapalı testte inceleme görmüş son sürüm
  2004 civarı; üretimde kapalı testteki sürüm şart değil.
- Ayrıntılar: `docs/PLAY-REHBERI.md` 8–9.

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

- **Ekran:** "Solfado gelişim ekranı", Claude yapıtı (düz sayfa, veritabanlı), slug
  `16229d2f-1e5b-465d-b45c-77d0968cb4a1`, https://claude.ai/artifact/3jXzRmN9xzSCHMxnFvZad6. **Ceren'in kararı (29
  Aralık):** aylık değerlendirme yalnız burada yapılır. Eski pano ("Solfado büyüme hedefleri ve aylık durum",
  `24553ff0-8e35-4e20-91c7-c5541b32937e`) artık güncellenmez, silinmez.
- **Ekrandaki veriler** (yapıtın veritabanı; sayfa kendiliğinden çizer):
  - `olcum/{ay}` (ör. `olcum/2027-01`): `haftalik`, `kurulum`, `ios`, `android` (üçü de baştan beri toplam), `g7`, `g30`,
    `kod`, `tarih` (güncelleme günü, `2027-01-02` biçiminde).
  - `cikti/son`: betiğin son çıktısının tamamı (`json` alanında metin olarak). Yeni sunucu düzenindeki betiğin istediği
    `onceki.json` budur; `olcum` belgelerinden kurulmaz, yoksa kurulumlar iki kez sayılır.
  - `not/{ay}`: `satirlar`, o ayın notu (kısa cümleler listesi).
  - `is/{id}`: strateji işleri; tikleri Ceren atar, sormadan değiştirme.
  - Aylık hedefler sayfanın içinde (`HEDEF` listesi); Ceren onaylı (13 Aralık), sormadan değişmez.
  - `durum/{paylaşım}`: paylaşım takviminin tikleri (`paylasildi`, Ceren atar) ve `hazir` (içerik üretilip gönderilince
    Claude yazar; belgenin öteki alanlarını koru).
- **Paylaşım takvimi de bu ekranda** (Ceren, 29 Aralık: "Ana dosyam burası olsun"). Eski "Solfado paylaşım takvimi"
  yapıtı (`79949c30-c7f5-42fc-a29a-5e9eb6a0ee69`) kullanılmaz: ona "hazır" yazılmaz, yeni içerik eklenmez. İçerik
  listeleri sayfanın kodunda (`OGRETICI`, `MINI`, `POST`, `REELS`…).
- **Sayfanın kaynağı** `reels/takvim/gelisim-ekrani.html`; değişince önce yayındakiyle karşılaştır, sonra yapıta da
  yükle. Paylaşım kimliklerini değiştirme, tikler onlara bağlı.
- **Adımlar:**
  1. `python3 scripts/aylik-durum.py > aylik-durum.json` (D1'den ay ay kurulum, haftalık aktif, 7/30. gün geri gelme,
     öğretmen kodu). Betik `onceki.json` isterse `cikti/son`dan alınır; yeni çıktı sonra
     `cikti/son`a yazılır.
  2. Biten ayın ve başlayan ayın `olcum` belgesini `db_write` ile yaz (`haftalik` = `haftalik_aktif`, `kurulum` =
     `toplam_kurulum`, `g7` = `gun7_yuzde`, `g30` = `gun30_yuzde`, `kod` = `ogretmen_kodu`; `ios` ve `android` =
     `yeni_ios` ve `yeni_android`in o aya kadar toplamı).
  3. `not/{ay}`'a biten ayın notunu yaz (hedefe göre durum, öne çıkan şey). Önce var olanı oku.
  4. Ceren'le birlikte hedefleri ve sıradaki işleri gözden geçir.
- Tanımlar: haftalık aktif = ay sonundaki (ay sürüyorsa bugünkü) son 7 gün; geri gelme panelle aynı (tam o gün).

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
- Yapıldı: puan ver penceresi (`puan-ver.md`, iOS + Android, 21 Aralık).
- Yapıldı: meydan okuma kodu tur sonrası kutuda kalıyordu, düzeltildi (17 Aralık).
- Alınmadı: metronom ("şimdilik koymayalım"). Seviye atlama bildirimi zaten tur sonucunda var.

## 6. Kişisel veri sunucumuzda kalmasın (Ceren, 21 Aralık)

- Sebep: KVKK yurt dışına aktarım; Cloudflare ücretsiz planda standart sözleşme imzalanamıyor. Ceren girişi korumak,
  ücret ödememek istiyor; panel kimliksiz sayımlarla kalabilir.
- Doküman: `docs/ozellikler/veri-kullanici-hesabinda.md` (Ceren onayladı, 22 Aralık; uygulanmadı). Uygulama: Ocak
  güncellemesi TestFlight'ta denenip bitince.
- Avukat yok; gelir başlayınca (Solvato Plus'tan önce) KVKK avukatından tek seferlik görüş.

## 4. Küçük açık konular

- **Testçi sayısı:** 15–20'ye çıkmak yedek olur; sayı Kontrol paneli › Üretime erişim'de.
- **Otomatik Play yüklemesi:** GitHub sırrı `PLAY_HIZMET_HESABI` yok; her sürüm elle yükleniyor
  (`docs/PLAY-REHBERI.md` 5b).
- **Google girişi:** Play imza anahtarı bir gün yine değişirse yeni SHA-1 için de Cloud'da Android istemcisi aç
  (`docs/PLAY-REHBERI.md` 5a).
- **Web'den hesap silme sayfasında Apple ile giriş:** Apple Services ID kurulmadı.
- Ceren'in daha önce sorduğu, cevabı bekleyen iki konu: "responsive" sorusu (büyük ihtimalle tablet düzeni) ve bir
  meydan okuma ekran görüntüsünde görünen "0 sn" satırı.
