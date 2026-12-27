# Öğretmen kodu 2: sol ve fa anahtarına ayrı notalar

Ocak güncellemesi. Ceren, 17 Aralık. Android'e de aynısı (`android.md`).

## Amaç

Öğretmen, öğrencinin sol anahtarında ve fa anahtarında çalışacağı notaları **ayrı ayrı** seçebilsin. Örneğin sol
anahtarında bütün notalar, fa anahtarında yalnız Do Re Mi olabilir. Bugün tek bir nota listesi iki anahtar için de
geçerli.

## Kullanıcı ne görür

**Öğretmen ekranı (kod oluşturma):**

- "Notalar" bölümü ikiye ayrılır: **"Sol anahtarı notaları"** ve **"Fa anahtarı notaları"**. Her birinin altında
  Do Re Mi Fa Sol La Si çipleri vardır (bugünkü çiplerle aynı görünüm).
- Anahtar seçimi "Sol anahtarı" ise yalnız sol listesi, "Fa anahtarı" ise yalnız fa listesi görünür. "Sol ve fa
  anahtarı" seçiliyse ikisi de görünür.
- Her listede en az 3 nota seçili olmalı (bugünkü kural). Az seçilince listenin altında bugünkü uyarı çıkar.
- Oluşan kod **7 karakterli**: `K7M-2QXA` (tire üçüncü karakterden sonra).

**Kodun içeriği (öğrenciye ve paylaşım metnine giden satırlar):**

- İki anahtar da seçiliyse ve listeler aynıysa: "Tüm notalar" ya da "Notalar: Do Re Mi" (bugünkü gibi tek satır).
- Listeler farklıysa iki satır: "Sol anahtarı: Tüm notalar" ve "Fa anahtarı: Do Re Mi".

**Öğrenci, Profil > Çalışılacak notalar:**

- Ekran iki bölüm olur: "Sol anahtarı" ve "Fa anahtarı"; her birinde nota çipleri. Öğrencinin ayarlarındaki anahtar
  seçimine göre yalnız ilgili bölüm görünür (ikisi seçiliyse ikisi).

**Öğrenci, kod girme:**

- Kod kutusu hem 6 hem 7 karakterli kodu kabul eder. Tire, yazılan kodun uzunluğuna göre konur (6'da `K7M-2QX`, 7'de
  `K7M-2QXA`). Yapıştırmada her iki uzunluk tanınır.

## Kurallar ve sınır durumları

- **Eski 6 haneli kodlar** çalışmaya devam eder: içindeki tek nota listesi iki anahtara da yazılır.
- Çalışırken soru sol anahtarındaysa sol listesinden, fa anahtarındaysa fa listesinden nota gelir. Akor, ritim, terim
  soruları etkilenmez. Liste 3'ten az notaya düşerse bugünkü yedek kural uygulanır.
- **Depolama:** bugünkü `notes` anahtarı yeniden adlandırılmaz, **sol anahtarı listesi** olarak kalır. Yeni anahtar
  `solvato_notesBass` fa anahtarı listesidir. O anahtar yoksa (eski kurulum) fa listesi = sol listesi. Hesap
  eşitlemesine (`Sync`) yeni anahtar eklenir.
- Konu listesi (7 konu) değişmez. Kelimelerle ritim ve beşliler çemberi yalnız Öğren'de; öğretmen kodunda konu olarak
  yer almaz (`ogren-ritim-besliler.md`).
- Kod biçimi: 7 karakter = 35 bit. Ayırt edici işaret, nota maskeleri (7 + 7), anahtar, seviye, hedef, harf etiketi,
  konular ve sağlama (5 bit) sığar. Biçim kodda yorum satırıyla belgelenir ve altın tabloya örnekler eklenir.
- Telefon/tablet, koyu/açık tema: mevcut çipler ve tokenlar; yeni renk yok.

## Kabul ölçütleri

- [ ] Öğretmen ekranında "Sol ve fa anahtarı" seçiliyken iki ayrı nota listesi var; sol ya da fa tek seçilince yalnız o
      liste görünüyor. (Kodda var; ekran görüntüsüyle bakılacak.)
- [x] Sol: tümü, fa: Do Re Mi seçilip oluşturulan 7 haneli kod girildiğinde öğrencinin Çalışılacak notalar ekranında sol
      bölümünde 7, fa bölümünde 3 nota seçili (`CodeGameTests.testSeparateClefNotes`; ekran görüntüsüyle de bakılacak).
- [x] Bu ayarla çalışmada fa anahtarı sorularında yalnız Do, Re, Mi çıkıyor (çekirdek testi).
- [x] Eski bir 6 haneli kod (altın tablodaki örnekler) aynı ayarları veriyor; iki listeye aynı notalar yazılıyor.
- [x] Kod kutusu 6 ve 7 karakteri doğru tireyle biçimliyor; yapıştırılan mesajdan ikisini de buluyor.
- [x] Bozuk 7 haneli kod "geçersiz" uyarısı veriyor (sağlama; altın tablo `odd7`).
- [x] Android çekirdeği aynı kodlardan aynı ayarı çıkarıyor (ortak altın tablo).

## Uygulama notları (21 Aralık)

- Kod biçimi `Logic/Codes.swift` (Android `logic/Codes.kt`) başındaki yorumda: işaret 2 · sol 7 · fa 7 · anahtar 2 ·
  seviye 2 · hedef 2 · harf etiketi 1 · konular 7 · sağlama 5 = 35 bit. Altın tablo `ogretmen-kodu.json`: `valid`/`odd`
  eski 6 haneli kodlar, `valid7`/`odd7` yeni kodlar (açıklama satırlarıyla).
- Hata metni "Kod geçersiz. 6 karakteri kontrol et." yerine **"Kod geçersiz. Karakterleri kontrol et."** (iki uzunluk
  da geçerli olduğu için).
- Yapıştırmada önce geçerli bir kod olan sözcük aranır: mesajdaki 7 harfli bir sözcük ("Solvato", "merhaba") kodla
  karışmasın diye.
- Ayarlar › Çalışılacak notalar satırı: anahtar seçimine göre o listenin değeri; iki anahtarda listeler farklıysa
  "Sol: Hepsi · Fa: Do Re Mi".
- Öğretmen tek anahtar seçtiğinde görünmeyen liste de koda girer (öğretmenin kendi ayarındaki liste); öğrencide yalnız
  o anahtarın bölümü görünür.
- Kulak turundaki nota soruları anahtarsız; sol listesini kullanmaya devam eder.

## Kapsam dışı

- Oktava göre seçim (Do4, Do5 ayrı): telefonda oktav kontrolü yapılmayacak kararı sürüyor.
- Öğretmen koduna yeni konu eklemek.

## Etkilenen dosyalar (tahmini)

- `SolvatoCore/Logic/Codes.swift` (`TeacherSetup.notesBass`, 7 haneli kodlama, 6 haneliyi okuma),
  `Logic/Settings.swift` (`notesBass`), `Logic/Session.swift` (anahtara göre havuz), `Logic/Sync.swift`,
  `App/TeacherContent.swift`, testler ve `Fixtures/altin/` öğretmen kodu örnekleri.
- `Solvato/Screens/TeacherScreen.swift`, `Screens/NotesSettingsScreen.swift`, `UI/CodeField` kullanımı.
- Android: `core` karşılıkları, `TeacherScreen.kt`, `NotesSettingsScreen.kt`.

## Gizlilik etkisi

Yok. Kod yine cihazda çözülür; ağ isteği yok.
