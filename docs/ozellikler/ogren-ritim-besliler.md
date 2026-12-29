# Öğren: Kelimelerle ritim ve Beşliler çemberi

Ocak güncellemesi. Ceren, 17 Aralık. Android'e de aynısı. İki yeni ders; **yalnız Öğren sekmesinde**. Pratik soru
kategorisi, oyun ya da öğretmen kodu konusu değiller.

Not: `URUN.md`'deki "Ritim heceleri eklenmeyecek" kararı bu dersle kalkar (Ceren, 17 Aralık).

## Amaç

- **Kelimelerle ritim:** öğrenci ritim kalıplarını şehir adlarının heceleriyle hatırlasın, dinlesin ve dokunarak
  denesin.
- **Beşliler çemberi:** tonların sırasını, donanımlarını (diyez/bemol sayısı) ve majör–minör eşlerini görerek
  öğrensin.

## Kullanıcı ne görür

### Öğren > Ritim > "Kelimelerle ritim"

Listede yeni satır: başlık "Kelimelerle ritim", alt yazı "Van, Tatvan, Ankara… heceyle ritim", ritim rengi.

Ders ekranı, üstte kısa açıklama: "Her kelime bir vuruşa sığar. Heceleri söyleyerek çal."

Sekiz satır (bizim kart tasarımımız, resim yok). Her satırda soldan: notası (porte çizimiyle değil, `smufl` nota
simgeleriyle, tek vuruşluk grup), vuruşun nasıl bölündüğünü gösteren küçük daire, şehir adı (hecelere ayrılmış, vurgulu
hece kalın):

| Şehir    | Hece        | Ritim (bir vuruş = dörtlük)      | Daire                   |
| -------- | ----------- | -------------------------------- | ----------------------- |
| Van      | Van         | dörtlük                          | tam                     |
| Tatvan   | Tat·van     | iki sekizlik                     | ikiye bölünmüş          |
| Ankara   | An·ka·ra    | sekizlik + iki onaltılık         | yarım + iki çeyrek      |
| Karaman  | Ka·ra·man   | iki onaltılık + sekizlik         | iki çeyrek + yarım      |
| Gelibolu | Ge·li·bo·lu | dört onaltılık                   | dörde bölünmüş          |
| Bursa    | Bur·sa      | noktalı sekizlik + onaltılık     | üç çeyrek + bir çeyrek  |
| Sinop    | Si·nop      | onaltılık + noktalı sekizlik     | bir çeyrek + üç çeyrek  |
| Terazi   | Te·ra·zi    | onaltılık + sekizlik + onaltılık | çeyrek + yarım + çeyrek |

Terazi şehir değil (Ceren, 27 Aralık): öğretmenlerin bilinen dizisi "Ankara, Karaman, Gelibolu, Terazi"nin son kelimesi;
senkobu (ortadaki hece uzun) öğretir. Bu yüzden açıklama "Her kelime…" der; dersin adı "Kelimelerle ritim" kalır.

- **Satıra dokununca** o kalıp metronom tıkıyla (60 BPM: sayma yok, kalıp dokunur dokunmaz dört kez; Ceren 27 Aralık) çalar; çalan
  hece sırayla renklenir, daire dilimleri yanar.
- Altta **"Birlikte vur"** düğmesi: seçili satırın kalıbı için Ritmi Tut'taki gibi dokunma alanı açılır (bir ölçü tık
  sayımı, sonra kalıp dört kez). Sonuçta "8/12 vuruş yerinde" ve "Tekrar" / "Bitti". Değerlendirme Ritmi Tut'un
  kuralıyla (`RhythmTap`). Bu deneme XP, yıldız, günlük hedef ya da istatistik **vermez** (ders ekranı).
- Ses kapalıysa düğmelerin üstünde Ritmi Tut'taki uyarı: "Bu ders metronomla çalışır; ses kapalı." + "Sesi aç".

### Öğren > Akorlar > "Beşliler çemberi"

Listede yeni satır: başlık "Beşliler çemberi", alt yazı "Tonların sırası, diyez ve bemolleri", akor rengi.

Ders ekranı:

- Üstte kısa açıklama: "Saat yönünde her adım bir beşli yukarı; her adımda bir diyez eklenir. Ters yönde bir bemol."
- **Çember**: 12 dilim, dış halkada majör tonlar (Do, Sol, Re, La, Mi, Si, Fa♯/Sol♭, Re♭, La♭, Mi♭, Si♭, Fa), iç
  halkada eş minörler (La m, Mi m, Si m, Fa♯ m, Do♯ m, Sol♯ m, Re♯/Mi♭ m, Si♭ m, Fa m, Do m, Sol m, Re m). Renkler
  bizim palet tokenlarımızdan; diyezli taraf bir renk ailesi, bemollü taraf diğeri, Do/La m nötr. Ton adları uygulamadaki
  gibi Do Re Mi (Ceren, 17 Aralık).
- Başta **Do majör** seçili. **Bir dilime dokununca** o dilim büyür/vurgulanır ve çemberin altındaki kart güncellenir:
  - Başlık: "Sol majör · Mi minör"
  - Sol anahtarlı küçük porte üzerinde donanım (diyez/bemoller doğru yerlerinde, `MusicalStaffView`)
  - "1 diyez: Fa♯" (ya da "3 bemol: Si♭ Mi♭ La♭"; Do için "Diyez ya da bemol yok")
  - **"Dinle"** düğmesi: majör diziyi (8 nota yukarı) çalar; çalan nota portede renklenir.
  - **"Minörü dinle"**: doğal minör diziyi çalar.
- Fa♯/Sol♭ dilimi iki adı da gösterir; kartta ikisi alt alta (6 diyez / 6 bemol).
- iPad'de ve yatayda çember ile kart yan yana; telefonda alt alta. Çember ekran genişliğine göre ölçeklenir.

## Kurallar ve sınır durumları

- Veriler (kalıplar, tonlar, donanımlar, dizi notaları) ve tüm metinler `SolvatoCore`'da, testli. Dizi notalarının
  doğruluğu testle denetlenir (ör. Mi♭ majör = Mi♭ Fa Sol La♭ Si♭ Do Re Mi♭).
- VoiceOver/TalkBack: her satır ve dilim tek öğe ("Ankara, An ka ra, sekizlik ve iki onaltılık"; "Sol majör, Mi
  minör, 1 diyez"). Metinler `AccessibilityText`.
- Dinamik Yazı: şehir adları ve kart büyür; çember içindeki ton adları `…Fixed` (dilime sığsın).
- Koyu/açık tema: yalnız tokenlar.
- Arama (Öğren'deki arama kutusu) iki dersi de bulur ("van", "besli", "ton").
- Fotoğraftaki görseller ve tasarım başka bir hesaba ait; yalnız yöntem (şehir adları) alınır, görsel alınmaz.

## Kabul ölçütleri

- [x] Öğren > Ritim'de "Kelimelerle ritim", Öğren > Akorlar'da "Beşliler çemberi" satırı var; Pratik soru
      kategorilerinde, oyunlarda ve öğretmen kodu konularında yoklar.
- [x] Kelimelerle ritim: sekiz satır tablodaki sırayla; ikinci satır "Tatvan".
- [ ] Satıra dokununca tık + kalıp çalıyor, heceler sırayla renkleniyor (TestFlight'ta elle; zamanlama testi çekirdekte).
- [x] "Birlikte vur" Ritmi Tut kuralıyla puanlıyor; XP ve istatistik değişmiyor (çekirdek testi).
- [ ] Ses kapalıyken uyarı ve "Sesi aç" görünüyor.
- [x] Beşliler çemberi: 12 dilim doğru sırada; Do seçili açılıyor; Mi♭'ye dokununca "Mi♭ majör · Do minör", "3 bemol:
      Si♭ Mi♭ La♭" ve portede üç bemol.
- [x] "Dinle" ve "Minörü dinle" doğru diziyi çalıyor (çekirdek testi: 12 tonun dizileri).
- [ ] Ekran görüntüleri: iki ders, telefon + iPad, koyu + açık tema; taşan yazı yok.
- [x] Android'de aynı ekranlar, aynı metinler.

Uygulama notu (21 Aralık): vurgulu hece olarak vuruşa düşen ilk hece kalın yazılır. Çekirdek testleri
`CityRhythmTests`, `CircleOfFifthsTests` (Android `CityRhythmTest`, `CircleOfFifthsTest`); ekran görüntüleri iOS
`testDerslerOcak`, Android `EkranlarTest.dersSehirler*`, `dersBesliler*`. Ses ve hece zamanlaması TestFlight'ta elle.

## Kapsam dışı

- Bu konulardan soru, oyun ya da öğretmen kodu konusu.
- Metronom aracı (Ceren, 17 Aralık: şimdilik yok).
- Beşliler çemberinde akor ilerlemeleri, fa anahtarlı donanım.

## Etkilenen dosyalar (tahmini)

- `SolvatoCore/App/StudyContent.swift` (iki ders), yeni `Logic/CityRhythm.swift`, `Logic/CircleOfFifths.swift`
  (+ testler), `App/AccessibilityText.swift`, `Audio` (dizi ve kalıp çalma; mevcut sentezleyici).
- `Solvato/Screens/Lessons/RhythmLessons.swift`, `Screens/Lessons/ChordLessons.swift` (ya da yeni
  `CircleOfFifthsLesson.swift`), `UI/MusicalStaffView` (donanım).
- `ios-native/ui-testleri.txt`. Android karşılıkları.

## Gizlilik etkisi

Yok.
