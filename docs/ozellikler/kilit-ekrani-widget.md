# Kilit ekranı widget'ları ve widget'tan tur başlatma

Durum: **onaylandı (Ceren, 3 Aralık 2026); uygulandı (3 Aralık 2026), cihazda denenecek; 1.0.1'e girer**. Yalnız native iOS (`ios-native/`). Ana ekran widget'ının
devamıdır (`widget.md`); oradaki kurallar (sayılar, seri, akşam uyarısı, gece yarısı, özet) aynen geçerli, bu doküman
yalnız farkları anlatır.

## Amaç

Öğrenci telefonuna her baktığında, açmadan bugünkü hedefini ve serisini kilit ekranında görsün. Widget'a dokununca
tek adımda pratiğe geçsin: uygulama doğrudan bugünün turuyla açılır.

## Kullanıcı ne görür

Kilit ekranını düzenlerken widget listesinde **"Solfado · Bugün"** altında üç yeni boyut çıkar.

### Görünüm: cam ve canlılık (Ceren, 3 Aralık)

iOS kilit ekranında widget'a kendi rengini vermeye izin vermez: hepsini, öğrencinin kilit ekranı için seçtiği saat
rengine boyar (beyaz, pembe, mavi…). Canlılık bu sınırın içinde şöyle sağlanır:

- **Cam zemin**: yuvarlak ve dikdörtgen, iOS'un buzlu cam baloncuğunun üstünde durur (duvar kâğıdı arkadan bulanık
  görünür); saatin camıyla aynı aile.
- **Renk**: halka, alev ve Solfie kilit ekranının seçili rengini parlak tonda alır; yazılar bir ton daha yumuşak. Pembe
  saat seçen öğrencide widget da pembe olur.
- **Solfie**: dikdörtgende sağda küçük Solfie (tek renk siluet, çizim uygulamadakiyle aynı). Poz ana ekran
  widget'ındaki kurala göre: normal ve seri 0'da sakin, hedef tamamda kutlama, akşam/son uyarıda ve ilk kullanımda el
  sallar.
- **Kalın rakamlar**: "12" ve "5 gün" iri ve kalın (uygulamanın yuvarlak yazı tipi).
- **Değişince kayan rakam**: tur bitip sayı arttığında rakam yukarı kayarak değişir; halka yeni yerine dolarak gider
  (iOS'un widget geçişi; "Hareketi azalt" açıksa yalnız değişir).
- **Durum simgeleri**: hedef tamamda halka içinde ✓ ve alevin yanında küçük yıldız; uyarıda alev dolu ve kalın.

Ana ekran widget'ı da iOS 26'nın **Şeffaf** (cam) görünümünde güzel görünmeli: halka, alev ve Solfie camın üstünde
parlak kalır, yazılar okunur (widget.md'deki renkli/şeffaf kuralı; ekran görüntüsüyle değil cihazda denenir).

### Yuvarlak (saatin altı)

- **Hedef halkası**: çözülen soru oranında dolar. Ortada "12" büyük, altında "/20" küçük.
- **Hedef tamam**: halka tam dolu, ortada onay işareti (✓).
- **İlk kullanım**: boş halka, ortada "0", altında "/10" (ayardaki hedef).

### Dikdörtgen (saatin altı, geniş)

- Sağ üstte küçük Solfie; solda üç satır (önizleme: 3 Aralık):
  1. Alev simgesi + **"5 gün"** (seri 0 ise boş alev + **"Seri yok"**); hedef tamamsa yanında küçük yıldız.
  2. İnce **hedef çubuğu** (çözülen soru oranında dolu).
  3. **"Bugün 12/20 soru"**; şu durumlarda bunun yerine:
     - Hedef tamamsa **"Hedef tamam"**.
     - Akşam uyarısında (18:00 sonrası, seri ≥ 1, hedef tamam değil) **"Serin bugün bitmesin"**.
     - Son uyarıda (22:00 sonrası, aynı koşul) **"2 saat kaldı · Serin bitmesin"** (son saatte "1 saatten az kaldı ·
       Serin bitmesin"; dar alana sığsın diye ana ekrandakinden kısa). Bu durumda alev simgesi dolu ve kalın olur; renk değil, simge ve yazı uyarır.
- **İlk kullanım**: "Solfado" başlığı, altında **"İlk turunu çöz"**.

### Tek satır (saatin üstü)

- Normal: alev + **"5 gün · 12/20"**.
- Seri 0: **"Seri yok · 3/20"**.
- Hedef tamam: alev + **"5 gün · Hedef tamam"**.
- Akşam uyarısı: alev + **"Serin bugün bitmesin"**.
- Son uyarı: alev + **"2 saat kaldı · Serin bitmesin"** (son saatte "1 saatten az kaldı · Serin bitmesin").
- İlk kullanım: **"Solfado · İlk turunu çöz"**.

### Dokununca (kilit ekranı ve ana ekran widget'ları)

Ceren'in kararıyla ikisi aynı davranır. Bu, `widget.md`'deki "Dokununca Ana sayfa açılır, tur kendiliğinden başlamaz"
kuralının yerini alır.

- Telefon kilitliyse iOS önce Face ID / şifre ister. Sonra uygulama **bugünün turuyla** açılır: Ana sayfadaki Bugün
  kartının başlattığı turun aynısı ("Bugünün çalışması" / "Devam et" / "Bir tur daha": Karma · 10 soru; öğretmen kodu
  varsa öğretmenin konularından).
- **Açık bir tur varsa** (soru, akor, Ritmi Tut, oyun, düello): yeni tur başlamaz, öğrenci olduğu yerde kalır. Yarım
  tur kaybolmaz.
- **Tanıtım bitmemişse**: tanıtım nerede kaldıysa oradan açılır, tur başlamaz.
- **Hedef tamamsa da** tur başlar ("Bir tur daha" ile aynı).
- **Turdan çıkınca** (bitince ya da "Çık" ile): Ana sayfa.
- Başka bir sekmedeyse ya da bir ders, Ayarlar, İlerleme açıksa: oradan bugünün turuna geçer. Geri dönüldüğünde Ana
  sayfa açılır.

## Kurallar ve sınır durumları

- **Sayılar ve zamanlar** ana ekran widget'ıyla aynı özetten ve aynı hesaptan (`WidgetContent`) gelir; kilit ekranı
  kendi hesabını yapmaz. 18:00, 22:00, 23:00 ve gece yarısı geçişleri aynı zaman çizelgesiyle gelir.
- **Telefon kilitliyken** özet okunabilir (widget.md: telefon bir kez açıldıktan sonra). Telefon yeniden başlatılıp
  hiç açılmadıysa son gösterilen içerik kalır.
- **Kilit ekranı rengi**: iOS widget'ı kilit ekranının seçili rengine boyar; tasarım bunu varsayar. Okunurluk
  parlaklık farkıyla sağlanır (dolu/boş halka, dolu/boş alev, yazı). Ham renk yok. iOS 17–25'te cam zemin iOS'un o
  sürümdeki kilit ekranı baloncuğudur.
- **Her zaman açık ekran** (iPhone 14 Pro ve sonrası): iOS kilit ekranı widget'larını soluk gösterir; yazılar okunur
  kalır.
- **iPad**: iPadOS kilit ekranı widget'larını destekleyen iPad'lerde aynı üç boyut, aynı içerik.
- **Dinamik Yazı**: kilit ekranı widget'larının yazısını iOS sınırlar; uzun satırlar kısalır ("…"), taşmaz. Dikdörtgende
  son uyarı yazısı iki satıra sığmazsa "2 saat kaldı" kısmı korunur.
- **VoiceOver** (ana ekranla aynı metin): "Bugün 12/20 soru. Seri 5 gün." Uyarıda "Serin bugün bitmesin", son uyarıda
  "Serini kaybedeceksin, 2 saat kaldı" eklenir. İlk kullanımda "Solfado. İlk turunu çöz." Dokunma ipucu: "Bugünün
  turunu başlatır."
- **Ses, titreşim, hareket**: yok.
- **Eski bağlantı**: daha önce eklenmiş ana ekran widget'ları güncellemeden sonra yeni davranışı alır; uygulama eski
  `solfado://home` bağlantısını da tanımaya devam eder (Ana sayfa açar).
- **Yazım**: "5 gün", "Seri yok", "Bugün 12/20 soru", "Hedef tamam", "Serin bugün bitmesin", "2 saat kaldı · Serin bitmesin", "1 saatten az kaldı", "İlk turunu çöz".

## Kabul ölçütleri

- [ ] Kilit ekranı widget listesinde "Solfado · Bugün" altında yuvarlak, dikdörtgen ve tek satır boyutları çıkıyor;
      ana ekran galerisinde Küçük ve Orta aynen duruyor.
- [ ] Bugün 12 soru, hedef 20, seri 5 iken: yuvarlakta %60 dolu halka ve "12" / "/20"; dikdörtgende "5 gün" ve
      "Bugün 12/20 soru"; tek satırda "5 gün · 12/20".
- [ ] Yuvarlak ve dikdörtgen cam baloncuk üstünde; kilit ekranı saat rengi pembe seçilince halka, alev ve Solfie
      pembe ve parlak, yazılar okunur.
- [ ] Dikdörtgende Solfie var; pozu normalde sakin, hedef tamamda kutlama, uyarıda ve ilk kullanımda el sallıyor.
- [ ] Bir tur bitince kilit ekranındaki sayı kayarak değişiyor; "Hareketi azalt" açıkken kaymadan değişiyor.
- [ ] Ana ekran widget'ı iOS 26 Şeffaf görünümünde halka, alev, Solfie ve yazılar okunur.
- [ ] Hedef tamamken yuvarlakta tam halka ve ✓, dikdörtgende "Hedef tamam", tek satırda "5 gün · Hedef tamam".
- [ ] Seri 0 iken dikdörtgende boş alev ve "Seri yok", tek satırda "Seri yok · 3/20".
- [ ] 18:00'den sonra (seri ≥ 1, hedef tamam değil) dikdörtgende ve tek satırda "Serin bugün bitmesin"; 17:59'da yok.
- [ ] 22:00'den sonra dikdörtgende ve tek satırda "2 saat kaldı · Serin bitmesin"; 23:00'te "1 saatten az kaldı"; hedef tamamlanınca uyarı kalkıyor.
- [ ] Tanıtım bitmemişken yuvarlakta "0" / "/10", dikdörtgende "İlk turunu çöz", tek satırda "Solfado · İlk turunu
      çöz".
- [ ] Kilit ekranı widget'ına dokununca (kilit açıldıktan sonra) Bugün kartının turu başlıyor; ana ekran widget'ına
      dokununca da aynısı.
- [ ] Bir tur açıkken widget'a dokununca tur yerinde kalıyor (yeni tur başlamıyor, sorular değişmiyor).
- [ ] Tanıtım bitmemişken widget'a dokununca tanıtım açılıyor, tur başlamıyor.
- [ ] Öğretmen kodu girilmişse widget'tan başlayan tur öğretmenin konularından.
- [ ] Widget'tan başlayan tur bitince ya da çıkınca Ana sayfa görünüyor.
- [ ] Eski `solfado://home` bağlantısı hâlâ Ana sayfayı açıyor.
- [ ] VoiceOver metinleri yukarıdaki gibi (SolvatoCore `AccessibilityText` testli).
- [ ] Çekirdekte kilit ekranı yazıları testli: tek satır ve dikdörtgen metinleri için normal, seri 0, hedef tamam,
      17:59 / 18:00, 21:59 / 22:00 / 23:00, ilk kullanım senaryoları; widget'tan açılış kararı (tur başlat / yerinde kal
      / tanıtım) için açık tur, tanıtım bitmemiş, hedef tamam senaryoları.
- [ ] Widget hiçbir ağ isteği yapmıyor; özet değişmedi (yalnız sayılar).

## Kapsam dışı

- StandBy için ayrı tasarım (Küçük ana ekran widget'ı iOS'un StandBy'ında olduğu gibi görünür, ayrıca uğraşılmaz).
- Apple Watch, Kontrol Merkezi düğmesi, Canlı Etkinlik (Dynamic Island).
- Widget içinde düğme (etkileşimli widget); widget'ın tamamı tek dokunuşla turu başlatır.
- Widget'tan konu seçmek ya da farklı tur türü (akor, Ritmi Tut) başlatmak.
- Kilit ekranında uygulamanın kendi renkleri (iOS izin vermiyor); Solfie'nin hareketli hâli.
- Android widget'ı.

## Etkilenen dosyalar (tahmini)

- `SolvatoCore/Sources/SolvatoCore/App/WidgetSnapshot.swift`: kilit ekranı yazıları (`inlineText`, dikdörtgen
  satırları) `WidgetContent`'e; testleri `WidgetSnapshotTests.swift`.
- `SolvatoCore/Sources/SolvatoCore/App/AppModel.swift`: `openFromWidget` → bugünün turunu başlatma kararı (açık tur,
  tanıtım, Bugün kartıyla aynı `startQuiz(.all)`); testleri `AppModelTests.swift`.
- `SolvatoCore/Sources/SolvatoCore/App/AccessibilityText.swift`: kilit ekranı VoiceOver metinleri ve dokunma ipucu.
- `SolvatoWidget/SolvatoWidget.swift`: `.accessoryCircular`, `.accessoryRectangular`, `.accessoryInline` aileleri;
  yeni bağlantı (ör. `solfado://today`).
- `SolvatoWidget/WidgetViews.swift`: üç kilit ekranı görünümü (`AccessoryWidgetBackground` cam zemin, `widgetAccentable` ile parlak katman, `Gauge` halka, `contentTransition(.numericText)`, Solfie siluet görseli).
- `Solvato/AppRoot.swift`: yeni bağlantıyı tanıma; eski `solfado://home` korunur.
- `docs/ozellikler/widget.md` ("Dokununca" bölümü bu dokümana yönlendirilir), `docs/ozellikler/native-ios.md`,
  `README.md`.
- Ekran görüntüsü: UI testleri widget'ı çekemiyor (widget.md); kilit ekranı görünümü TestFlight'ta cihazda denenir.
  Widget'tan açılış davranışı UI testinde bağlantıyla açılarak (`solfado://today`) doğrulanabilir.

## Gizlilik etkisi

Yok. Ağ isteği yok, yeni veri yazılmıyor; kilit ekranı ana ekran widget'ının okuduğu aynı sayılardan oluşur. Kilit
ekranı herkese görünür, ama gösterilen yalnız soru sayısı ve seri; isim, öğretmen kodu ya da cevap yok. Mağaza gizlilik
beyanı ve `PrivacyInfo.xcprivacy` değişmez.
