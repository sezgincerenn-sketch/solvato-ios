# Meydan okuma bağlantısı

Ocak güncellemesi. Ceren, 17 Aralık. Android'e de aynısı. **Uygulandı: 21 Aralık** (iOS, Android, sunucu); kabul
ölçütlerinden cihazda denenecekler TestFlight ve dahili testte.

## Amaç

Arkadaşına meydan okuma ve günün meydan okuması paylaşıldığında, alan kişi kod yapıştırmakla uğraşmasın: bağlantıya
dokununca uygulama doğrudan o meydan okumayı açsın. Uygulama yüklü değilse mağazaya yönlendirilsin. Ücretsiz yol:
mevcut sunucumuzun adresi (Ceren, 17 Aralık; alan adı satın alınmayacak).

## Kullanıcı ne görür

**Paylaşım metni:**

- Arkadaşına meydan oku, "Kodu gönder": bugünkü metnin sonuna bir satır eklenir:
  `https://solvato.solfado.workers.dev/m/ABCD-EFGH`. Kod metinde kalmaya devam eder (bağlantı açılmazsa elle girilir).
- "Sonucu gönder" (rövanş): sonuna `https://solvato.solfado.workers.dev/m/` eklenir; kodsuz bağlantı Arkadaşına meydan oku ekranını açar (Ceren, 27 Aralık). Bağlantı sayfası ve önizleme kartı kodsuzken "Solfado'da meydan okuma" der (sunucu yayın gününde güncellenir).
- **Üç mesaj aynı kalıpta** (Ceren, 27 Aralık): `🎹 Solfado · başlık`, `Karışık · 2/10 · 5 sn`, renkli kareler, varsa tek cümle, bağlantı. Başlıklar: "Günün meydan okuması #40", "Ayşe sana meydan okuyor!" (kod en üstte), "Meydan okuma sonucu".
- **Mesajda tek bağlantı** (Ceren, 27 Aralık): bu mesajlarda mağaza satırı yok; uygulama yüklü değilse aynı bağlantı mağazaya götürür. WhatsApp'a da `https://` ile gider (yoksa `.dev` adresi dokunulabilir olmuyor). iPhone'da paylaşım menüsündeki "Kopyala" yalnız kodu alır (Android'de menü mesajın tamamını kopyalar).
- Günün meydan okuması, "Sonucu paylaş": sonuna `https://solvato.solfado.workers.dev/g` eklenir (bugünün meydan
  okumasını açar).

**Bağlantıya dokununca, uygulama yüklüyse (iPhone, iPad, Android):**

- `/m/KOD`: uygulama açılır ve meydan okuma kabul edilmiş gibi tur başlar (Arkadaşına meydan oku ekranında kodu
  yazıp "Kabul et"e basmakla aynı). Kod bozuksa Arkadaşına meydan oku ekranı açılır, kutuda kod ve "Kod geçersiz"
  uyarısı görünür.
- `/g`: Günün meydan okuması ekranı açılır. Bugün oynandıysa sonuç ve "Yeni meydan okuma yarın" görünür.
- **Her kod aynı telefonda bir kez oynanır** (Ceren, 27 Aralık): bağlantıyla ya da elle girilsin, tur bittiyse yeniden başlamaz; Arkadaşına meydan oku ekranı açılır, kutunun altında "Bu meydan okumayı zaten oynadın." yazar. Kendi hazırladığı kod da oynanmış sayılır; yarıda bırakılan tur sayılmaz. Kayıt yalnız telefonda (`solvato_played_challenges_v1`), eşitlenmez, çıkışta silinir.
- Tanıtım (ilk açılış) bitmemişse bağlantı bekletilir, tanıtım bitince açılır.
- O sırada bir tur oynanıyorsa önce bugünkü çıkış onayı sorulur.

**Uygulama yüklü değilse:**

- **Telefon ve tablette doğrudan mağaza** (Ceren, 21 Aralık: "direkt indirme ekranı açılsın"): iPhone/iPad (ve Mac)
  App Store'a, Android Google Play'e yönlenir; ara sayfa yok. Uygulamayı yükleyince bağlantıya tekrar dokunmak ya da
  mesajdaki kodu yazmak yeter.
- Başka cihazda (bilgisayar) ve bağlantı önizlemesinde (WhatsApp, Instagram) tarayıcıda sayfa açılır: koyu mor, bizim tasarımımızda tek sayfa: Solfado logosu, "Sana bir meydan okuma geldi!" (ya da `/g` için "Günün
  meydan okuması"), kod büyük harflerle, altında "App Store'dan indir" ve "Google Play'den indir" düğmeleri. Cihaz
  iPhone/iPad ise App Store, Android ise Google Play düğmesi önde. "Uygulamayı yükledikten sonra bu bağlantıya tekrar
  dokun ya da kodu Oyunlar > Arkadaşına meydan oku'ya yaz."

## Kurallar ve sınır durumları

- **iOS:** Evrensel bağlantı (Associated Domains, `applinks:solvato.solfado.workers.dev`). Sunucu
  `/.well-known/apple-app-site-association` dosyasını verir (yalnız `/m/*` ve `/g`).
- **Android:** App Links (`autoVerify`). Sunucu `/.well-known/assetlinks.json` dosyasını verir. İçine Play imza
  anahtarının SHA-256 parmak izi girer: **Ceren'in yapacağı adım** (uygulama sırasında tam yeri gösterilir: Play
  Console > Solfado > Test ve yayın > Uygulama bütünlüğü > Uygulama imzalama > "SHA-256 sertifika parmak izi").
- Mevcut `solfado://` widget bağlantıları değişmez.
- Sunucu sayfası betik çalıştırmaz, çerez koymaz, dış kaynak yüklemez. Hangi mağaza düğmesinin önde olacağına
  tarayıcı bilgisine bakarak sunucu karar verir. Kodu, IP'yi, tarayıcı bilgisini ya da ziyareti **kaydetmez, günlüğe
  yazmaz** (sunucuda günlük zaten kapalı). Sayfaya mevcut istek sınırı uygulanır.
- Uygulama bağlantıyı açarken ağ isteği yapmaz (kod bağlantının içinde, cihazda çözülür).
- Bağlantı paylaşım metninin son satırı; Instagram/WhatsApp önizlemesi için sayfada başlık ve açıklama etiketi var
  (resim yok).

## Kabul ölçütleri

- [x] iPhone'da Notlar'a yazılan `…/m/<geçerli kod>` bağlantısına dokununca Solfado açılıyor ve o meydan okumanın turu
      başlıyor (TestFlight'ta elle).
- [ ] Geçersiz kodlu bağlantı Arkadaşına meydan oku ekranını kutu dolu ve "geçersiz" uyarısıyla açıyor.
- [ ] `…/g` Günün meydan okuması ekranını açıyor.
- [ ] Android'de aynı üç durum (dahili testte elle).
- [ ] Uygulama yüklü olmayan telefonda bağlantı doğrudan doğru mağazayı açıyor; bilgisayarda sayfa açılıyor, kod ve iki
      mağaza düğmesi görünüyor.
- [ ] Bağlantıdan kod okuma çekirdekte testli (`/m/abcd-efgh`, küçük harf, tiresiz, fazladan `/` gibi durumlar).
- [ ] Sunucu testleri: `/m/KOD` 200 ve HTML; `/.well-known/…` doğru içerik türüyle; sunucu hiçbir tabloya yazmıyor.
- [ ] Gizlilik metni (`hukuk.json` `privacy`) güncel ve sitede aynı.

## Kapsam dışı

- Kendi alan adı (ileride alınırsa bağlantı adresi tek yerden değişir).
- Uygulama yüklenince bağlantıyı hatırlayıp açma (ertelenmiş derin bağlantı): veri saklamayı gerektirir.
- Öğretmen kodu bağlantısı (istenirse aynı altyapıyla sonra).

## Etkilenen dosyalar (tahmini)

- `solvato-admin/worker/src/index.ts` (+ yeni `links.ts`: sayfa ve `.well-known` dosyaları), testleri.
- iOS: `Solvato.entitlements` (Associated Domains), `AppRoot.swift` (`onOpenURL` / `onContinueUserActivity`),
  `SolvatoCore` yeni `Logic/ChallengeLink.swift` (+ test), `App/GameScreensContent.swift` (paylaşım metinleri),
  `AppModel` (bağlantıdan açma).
- Android: `AndroidManifest.xml` (intent-filter, autoVerify), `MainActivity`, `core` karşılıkları.
- `hukuk.json` `privacy`, `docs/APP-STORE-KONTROL.md` özellik kontrolü satırı.

## Gizlilik etkisi

Uygulamanın kendisi yeni veri göndermez. Uygulaması olmayan biri bağlantıyı açtığında tarayıcısı sunucumuzdan bir sayfa
ister; sunucu bunu kaydetmez. Gizlilik metnine bu bir cümle eklenir (Ceren onayladı, 17 Aralık). App Store gizlilik
etiketi değişmez (uygulama veri toplamıyor; sayfa ziyareti uygulama verisi değil).
