# Solfado: ürün kararları ve yol haritası

Son güncelleme: 29 Kasım 2026. Bu dosya alınan kararları ve sıradaki işleri tutar; kod ayrıntısı `README.md`'de.

## Ne

Piyano öğrencileri için günde birkaç dakikalık nota okuma, ritim, akor, kulak ve müzik terimleri pratiği.
iOS ve Android, Türkçe. Öğretmenle birlikte kullanılan bir araç: öğretmen 7 haneli kodla çalışılacak konuları
ayarlar, öğrenci haftalık raporunu paylaşım menüsüyle öğretmenine gönderir.

## Alınmış kararlar

| Konu          | Karar                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Ad            | **Solfado** (28 Kasım; önceki adlar Solvato ve Notalık). Kod, depo ve klasör adları `Solvato` kalır; uygulama kimliği `com.solvato.app`.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| Logo          | Piyano tuşları, sarı tuşta anahtar deliği (delik büyütülmeyecek). Yazıda "Solf" beyaz, "ado" mor.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Maskot        | **Solfie**, sekizlik nota; pozlar idle / wave / cheer. Az görünür.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| Gelir         | Yayında **reklamsız ve ücretsiz**. Sonra Solvato Plus, ardından ücretli öğretmen paneli. Ankette reklamdan bahseden herkes bırakma sebebi olarak yazdı.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Veri          | **Sunucumuza kişisel veri gelmez** (Ceren, 22 Aralık; `docs/ozellikler/veri-kullanici-hesabinda.md`, yeni sürümle). Hesap açanın (13+) ilerlemesi kendi Google Drive'ında ya da iCloud'unda. Kullanım verisi kimliksiz günlük sayılar (Ayarlar'dan kapatılabilir). Bize yaz e-posta uygulamasını açar. Mağaza beyanı: yalnız Product Interaction, bağlı olmayan, Analytics; takip yok.                                                                                                                                                                                                                                                                                                                                                 |
| Dil           | Arayüzde "öğretmen" (hoca değil), yüzde "%40", süre "0,4 sn".                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| Tasarım       | Mevcut koyu mor tasarım korunuyor. 3 alternatif (Klavye, Porte Defteri, Oyun Yolu) denendi; şu parçalar alındı: porte üzerinde günlük hedef, mini portelerde zorlanılan notalar, seri kartında hafta, Çalışma'da arama ve "Kaldığın yer". Öğrenme yolu haritası **alınmadı** (öğretmenin konu seçmesiyle çelişir).                                                                                                                                                                                                                                                                                                                                                                                                                     |
| Kaldırılanlar | İki Porte (iki notayı birlikte okuma) denendi, kaldırıldı. Ritmi Tut Oyunlar listesinden çıkarıldı (ana sayfada Ritim kartının altında). ~~Ritim heceleri eklenmeyecek~~ → Öğren'de "Şehirlerle ritim" dersi olarak eklenir (17 Aralık, `ogren-ritim-besliler.md`). Telefonda oktav kontrolü yapılmayacak (29 Kasım).                                                                                                                                                                                                                                                                                                                                                                                                                  |
| Seri          | Kutlama 1. günden başlar.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| Analitik      | **1.0'la birlikte çıktı**. Kimliksiz sayımlar: isim, hesap, cihaz numarası yok (yeni sürümle; öncesinde rastgele cihaz kimliği vardı); tanıtımda bir kez sorulur, Ayarlar › Diğer'den kapatılır; 13 ay saklanır. Panel yalnız solfado.destek@gmail.com (Cloudflare Access). `veri-kullanici-hesabinda.md`, panel ekranları `analitik.md`.                                                                                                                                                                                                                                                                                                                                                                                              |
| Hesap         | **1.0'da**, uygulandı (29 Kasım): uygulama karşılama ekranıyla açılır (Misafir / Google / Apple). Misafir tam kullanır, ilerlemesi yalnız o cihazda. Yeni hesapta cihazdaki ilerleme hesaba taşınır; **var olan hesaba girince cihazdaki Misafir ilerlemesi silinir**, hesaptaki gelir ve tanıtım atlanır. 13 yaş altı hesap açamaz (yalnız doğum yılı, temkinli). Apple/Google'dan yalnız ilk ad, yalnız telefonda ad kutusuna öneri. Hesap Ayarlar'da en üstte. İlerleme kullanıcının kendi bulutunda (Google Drive / iCloud); iPhone ile Android arasında Google ile taşınır. E-postayla kodlu giriş kendi sunucumuzda hesap gerektirir; bu düzenle uyuşmaz, istenirse yeniden değerlendirilir. Ayrıntı `docs/ozellikler/hesap.md`. |
| Sekmeler      | Ana sayfa · İlerleme · Öğren · Profil, yüzen kapsül alt menü (25 Kasım, revize R13).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Native iOS    | `solvato-ios` **Swift/SwiftUI ile native** yeniden yazılır; web görünümü ve üçüncü taraf kod yok, güvenlik ve performans tam optimize. **1. öncelik** (22 Kasım). Plan `docs/PLAN.md` Paket 0.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| Platform      | Önce iOS (iPhone + iPad), Android App Store'dan sonra. Web sürümü yok; tarayıcı önizlemesi TestFlight çalışınca kalkar.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Instagram     | Yayından önce uygulamanın içeriği paylaşılmaz; genel nota ipuçları ve bilmeceler, sonunda "uygulama yolda, takipte kal".                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |

## Anket (17–20 Kasım, 12 yanıt: 7 eğitmen, 5 öğrenci)

- Eğitmenler öğrencisine önerir mi: **4,9/5**. Öğrencilere yararı: **4,4/5**.
- İki grubun da bir numaralı isteği **ilerlemeyi görmek**.
- Eğitmenler en çok ek çizgiler ve fa anahtarında, öğrenciler hızda ve iki eli birlikte okumada zorlanıyor.
- Ücretli eğitmen sürümüne 7 eğitmenden 5'i "evet" ya da "belki".
- Bir eğitmen: "Orta seviyede oktav farkı gözetmeden notayı buldurmak yanlış." (29 Kasım: yapılmayacak)

## Açık işler

Önce yapılacaklar:

- [x] **Hesap ve analitiği cihazda denemek** (Ceren denedi, 30 Kasım): iki cihazda hesap aç / gir / çık / sil, eşitleme; panelde sayılar.
- [x] **Hukuki kontrol** (avukat okudu, 3 Aralık): gizlilik metni ve KVKK; önerisiyle tanıtımın girişine "Gizlilik
      politikasını okudum, onaylıyorum" onayı eklendi.
- [ ] **Mağaza**: ekran görüntüleri yeniden (karşılama ekranı, hesap), açıklamada "veri toplamaz" cümlesi kalmasın,
      inceleme notu (hesap isteğe bağlı, Apple ile giriş, hesap silme).
- [x] **Ritmi Tut gerçek telefonda** (Ceren denedi, iyi; 30 Kasım): dokunuş gecikmesi cihaza göre değişir; gerekirse `audioLatency`ye düzeltme.
- [x] ~~Kapalı test~~: yapılmayacak; Ceren çevresiyle yüz yüze deniyor (30 Kasım).

Yayın sonrası:

- [ ] **Android, yayından sonra ilk iş** (Ceren, 3 Aralık). App Store'da yayında (6 Aralık; yayındaki derleme 2045, `b6dae6b`). Karar (6 Aralık):
      **Kotlin ile native**, iOS'la birebir; giriş Misafir + Google; tablet iPad düzeniyle; ana ekran widget'ı ilk
      sürümde; Play kapalı testi (12 kişi, 14 gün) her şey bitince. Doküman `docs/ozellikler/android.md`.
      Durum (6 Aralık): A0 (repo, Gradle, CI) ve A1 (çekirdek Kotlin'de, iOS'un bütün testleri geçiyor) bitti;
      sırada A2 (tasarım sistemi, sekmeler, gezinme).

Sonraki adaylar:

- [ ] İki el / iki porte okuma (5 kişi istedi); kaldırılan sürümden daha basit bir yaklaşımla.
- [ ] Aralık ve kalıp okuma (notayı tek tek değil, çizgi ve boşluk ilişkisiyle).
- [ ] Sınav / konservatuvar hazırlık içeriği; metot kitabıyla uyumlu sıra.
- [ ] Solvato Plus ve öğretmen paneli (hesap altyapısı üstüne).
- [ ] E-postayla şifresiz kodlu giriş (sunucuda hesap ister; `veri-kullanici-hesabinda.md` ile yeniden değerlendirilecek).

Kod borcu:

- [ ] 6 dosyada kalan 23 Tailwind sınıfı → token + satır içi stil.

## Yayın planı

- Hedef yayın: ~~23 Aralık – 5 Ocak~~ → ~~Ocak sonu – Şubat ortası 2027~~ → **Aralık ortası 2026** (2 Aralık: native
  sürüm erken bitti). Kalan: avukat dönüşü (KVKK, yurt dışına aktarım), mağaza görselleri, App Store Connect formları,
  Apple incelemesi (1–3 gün). Yılbaşı döneminde Apple incelemeyi birkaç gün durdurabilir; olası bir ret ondan önce
  bitsin.
- **Büyüme hedefleri** (Ceren, 13 Aralık): ana ölçü haftalık aktif cihaz; ilk yılın sonunda haftada **400** aktif cihaz,
  **3.300** kurulum, 30. gün geri gelme **%8**. Aylık hedefler ve kilometre taşları "Solfado büyüme hedefleri ve aylık
  durum" panelinde (Claude artifact); gerçekleşen rakamlar ayda bir `scripts/aylik-durum.py` ile güncellenir ve her ay
  başında birlikte değerlendirilir.
- Google Play kapalı testi: en az **12 test kullanıcısı, 14 gün**. Ankette 6 kişi test için e-posta bıraktı.
- Mac yok: iOS derlemesi bulut servisiyle (Capawesome, Capgo ya da Codemagic; Ionic Appflow kapanıyor).
- Mağaza ekran görüntüleri hazır (7 kare: ana sayfa, soru, tur sonucu, Ritmi Tut, arkadaşla yarış, öğretmen kodu,
  ilerleme). Arayüz değişirse yeniden çekilmeli.

## Ceren'in dokümanları (claude.ai, yalnızca Ceren ve paylaştığı kişiler açabilir)

| Doküman                                                                | Bağlantı                                          |
| ---------------------------------------------------------------------- | ------------------------------------------------- |
| Uygulama önizlemesi (tek dosyalık sürüm)                               | https://claude.ai/artifact/AK45sA3bSP2kZX5TZacarf |
| Mağaza metinleri (açıklamalar, gizlilik etiketi, veri güvenliği formu) | https://claude.ai/artifact/DPUzuXN5pS4ZB28BYkrgJd |
| Gizlilik politikası                                                    | https://claude.ai/artifact/DSSS7vsiYzhdbiZ9K6Jdro |
| Yayın planı tablosu (24 adım)                                          | https://claude.ai/artifact/7UwiAXdPwGsVrn3HfWPfTu |
| Solvato Tasarım Sistemi                                                | https://claude.ai/artifact/8JMKAcRX1hgxapisT4EUp9 |
| Anket analizi                                                          | https://claude.ai/artifact/MSbDVsT4FUmHBsHdgSaLcJ |
| UI alternatifleri tuvali                                               | https://claude.ai/artifact/DS6UyyLHT2W82avAaHpoY2 |
| Logo ve maskot tuvali                                                  | https://claude.ai/artifact/DiL9N6hfZ1JrNrEn5k5eXi |
