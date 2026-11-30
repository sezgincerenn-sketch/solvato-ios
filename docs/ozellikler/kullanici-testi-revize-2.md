# Kullanıcı testi revizeleri 2

Durum: **yapıldı (29 Kasım 2026); Bize yaz sunucuyla çalışıyor (Ceren denedi, 30 Kasım).** Yalnız native iOS (`ios-native/`); "Bize yaz" için sunucu
`solvato-admin`. Kaynak: bir kişiyle yapılan kullanıcı testi. Bitince `inceleyici` ajanının karşılaştıracağı ölçüttür.

## Amaç

Testte takılınan beş yeri düzeltmek: zayıf turdan sonra öğrenciyi derse yönlendirmek, soru ekranlarında ipucu ve
doğru/yanlış mesajını hep aynı yerde göstermek, seviye kartının nereye götürdüğünü anlaşılır yapmak, destek mesajını
adresimizi göstermeden uygulamadan göndermek.

## Kullanıcı ne görür

### 1. Tur sonucu: "Öğren'de çalış"

- Soru turu (konu, karma, zayıf notalar, hataların tekrarı) bittiğinde doğruluk **%60'ın altındaysa** sonuç ekranında,
  "Yeni tur" ve "Hataları tekrar et" düğmelerinin üstünde ikincil düğme: **"Öğren'de çalış: <ders adı>"** (ör.
  "Öğren'de çalış: Fa anahtarı notaları").
- Dokununca Öğren sekmesinde o ders açılır (geri gelince Öğren sekmesi).
- Hangi ders: konu turunda o konunun dersi; karma turda en çok yanlış yapılan konunun dersi (eşitse turdaki ilk
  konu). Konu → ders eşlemesi `SolvatoCore`'da tek tabloda, testli (Sol anahtarı → "Sol anahtarı notaları", Fa
  anahtarı → "Fa anahtarı notaları", ritim → ritim dersi, terimler → terimler, akor → akor dersi, kulak ve nota yazımı →
  uygun ders; dersi olmayan konu için düğme çıkmaz).
- Akor turunda da aynı kural (akor dersi). Ritmi Tut, oyunlar ve günün meydan okumasında düğme yok.
- %60 ve üstünde düğme görünmez; sonuç ekranının geri kalanı bugünkü gibi.

### 2. Soru ekranı: ipucu ve sonuç hep aynı yerde

Bütün soru türlerinde (nota, ritim, müzik terimi, kulak, nota yazımı, akor turu):

- **Soru kartının boyu sabit**: ipucu açılınca ya da cevap verilince büyümez, küçülmez (bugün yanlışta kart
  küçülüyor, ipucu kartın içinde açılıyor).
- **İpucu düğmesi** hep kartın sağ üst köşesinde, aynı görünümde ("💡 İpucu"). Akor turundaki "Formülü Göster" de bu
  düğme olur ("İpucu"; içerik formül), aynı yerde.
- **Kartın hemen altında tek sabit alan** ("mesaj alanı"): yüksekliği ayrılmıştır, içi değişir; alttaki cevap alanı
  (klavye / şıklar) yukarı aşağı kaymaz.
  - Cevaptan önce: ipucu açıksa ipucu metni (amber), kapalıysa boş.
  - Doğru cevapta: yeşil satır **"Doğru! Bu nota Sol"** (türe göre: "Doğru! Do majör", "Doğru! Forte: güçlü"). Nota
    sorusunda kartın içindeki yeşil etiket kalkar.
  - Yanlış cevapta: kırmızı kutu **"Senin cevabın: Fa · Doğru cevap: Sol"**, altında kısa açıklama (bugünkü metin);
    oktav yanlışsa amber satır "Nota doğru, oktav yanlış."
  - Süre dolunca (zaman yarışı): kırmızı kutu "Süre doldu · Doğru cevap: Sol".
  - Akor turundaki alttan çıkan "Harika! …" bildirimi kalkar; yerine bu alandaki yeşil satır ("Doğru! Do majör · +10
    XP").
- Uzun açıklama alana sığmazsa alan kendi içinde kayar; kart ve cevap alanı yer değiştirmez.
- Yan çevrilmiş telefonda (sol: soru, sağ: şıklar) mesaj alanı sol sütunda kartın altında, aynı kural.

### 3. Seviye kartı

- **Ana sayfa**: seviye kartına dokununca **Ayarlar** açılır ve **seviye seçim penceresi açık** gelir (Başlangıç /
  Orta / İleri). Pencere kapanınca Ayarlar'da kalınır; geri ile Ana sayfa.
- **Profil**: seviye kartı **kalkar** (ünvan kartı ve diğerleri kalır).
- Ana sayfa ipucu turundaki seviye adımının metni buna göre: "Seviyeni buradan değiştirebilirsin."

### 4. Ayarlar › Yardım ve destek › Bize yaz

- E-posta penceresi yerine uygulama içinde form; adresimiz hiçbir yerde görünmez.
- Sayfa başlığı **"Bize yaz"**; metin: "Bir sorun ya da önerin mi var? Yaz, okuyalım."
  - **Mesaj** kutusu (çok satırlı, en çok 1000 karakter, sayaç "120/1000").
  - **"Cevap istersen e-postan (isteğe bağlı)"** kutusu; altında küçük not: "13 yaşından küçüksen e-posta yazma;
    mesajını yine okuruz."
  - **"Gönder"** (mesaj boşken pasif).
- Gönderilince: "Mesajın bize ulaştı. Teşekkürler!" ve form temizlenir. İnternet yoksa: "İnternet bağlantısı yok.
  Mesajın burada duruyor; bağlanınca yeniden gönder." (metin silinmez).
- Mesajla birlikte yalnız uygulama sürümü, iOS sürümü ve cihaz türü (telefon/tablet) gider; hesap kimliği, cihaz
  kimliği, ad gitmez.
- **Admin paneli**: yeni bölüm **"Mesajlar"**: tarih, mesaj, (varsa) e-posta, sürüm; "Okundu" işareti ve "Sil".

## Kurallar ve sınır durumları

- Koyu ve açık temada okunur; büyük yazıda (xxxLarge) mesaj alanı ve form kayar; iPad'de 680 pt sütun.
- VoiceOver: mesaj alanındaki sonuç değişince duyurulur ("Doğru! Bu nota Sol"); İpucu düğmesi "İpucu, kapalı/açık".
- Bize yaz: e-posta biçimi basitçe denetlenir (boş ya da `@` içeren); mesaj en çok 1000 karakter; aynı cihazdan
  dakikada en çok 3 mesaj (sunucuda, IP saklanmadan). Mesajlar sunucuda **12 ay** sonra kendiliğinden silinir; panelden
  hemen silinebilir.

## Kabul ölçütleri

- [ ] Konu turunda 10 sorudan 5 doğru → sonuçta "Öğren'de çalış: <ders>" görünüyor ve dersi açıyor; 6 doğru → görünmüyor.
- [ ] Karma turda düğme en çok yanlış yapılan konunun dersini açıyor (çekirdek testi).
- [ ] Nota, ritim, terim, kulak, yazım ve akor sorularında ipucu açıp kapatınca, doğru ve yanlış cevapta soru kartının
      boyu ve klavye/şıkların yeri değişmiyor (UI testi görüntüleri).
- [ ] Doğru, yanlış ve süre doldu mesajları her türde kartın hemen altındaki aynı alanda; akor turunda alttan çıkan
      bildirim yok.
- [ ] Ana sayfadaki seviye kartı Ayarlar'ı seviye penceresi açık olarak açıyor; Profil'de seviye kartı yok.
- [ ] Bize yaz formu adres göstermeden gönderiyor; mesaj panelde görünüyor; çevrimdışıyken metin kaybolmuyor.
- [ ] Gizlilik metni, `PrivacyInfo.xcprivacy`, güvenlik taraması ve mağaza beyanı Bize yaz'a göre güncel.

## Kapsam dışı

- Panelden mesaja cevap yazma (Ceren e-postayla kendisi cevaplar).
- Ek dosya / ekran görüntüsü gönderme.
- Soru içeriklerinin ve açıklama metinlerinin değişmesi.

## Etkilenen dosyalar (tahmini)

- `ios-native/SolvatoCore`: `ResultContent` (Öğren düğmesi kuralı, konu → ders eşlemesi), `QuizRound` / `ChordRound`
  (mesaj alanı metinleri: doğru, yanlış, süre), `HomeContent` (ipucu turu metni), `HelpContent` (form metinleri),
  `Support` (mesaj gövdesi, doğrulama) + testler.
- `ios-native/Solvato`: `QuizScreen`, `ChordQuizScreen` (sabit kart, mesaj alanı, İpucu düğmesi), `ResultScreen`,
  `HomeScreen` (seviye kartı → Ayarlar), `ProfileScreen` (seviye kartı kalkar), `SettingsScreen` (seviye penceresi
  açık gelme), `HelpScreen` + yeni form, ağ gönderici (yalnız kendi sunucumuz); `MailSupport` kalkar.
- `solvato-admin`: `POST /v1/messages`, D1 tablosu `messages`, panelde Mesajlar bölümü, 12 ay silme.
- `scripts/native-guvenlik.py`, `PrivacyInfo.xcprivacy`, `hukuk.json`, README, `ui-testleri.txt`.

## Gizlilik etkisi

Bize yaz ile ilk kez kullanıcının yazdığı metin ve isteğe bağlı e-posta adresi sunucuya gider. Mağaza beyanına
**Contact Info › Email Address** (isteğe bağlı, App Functionality) ve **User Content › Customer Support** (App
Functionality) eklenir; ikisi de takip için kullanılmaz. Gizlilik metninde yeni madde: ne gider, 12 ay saklanır,
yalnız cevap vermek için kullanılır, 13 yaş altı için e-posta yazmama notu. KVKK bölümüne amaç (destek talebine cevap)
eklenir.

## Uygulama notları (29 Kasım)

Dokümanın açık bıraktığı yerlerde verilen kararlar:

- **Konu → ders tablosu** (`LessonTopic.lessonId`): Sol anahtarı → Sol anahtarı notaları; Fa anahtarı → Fa anahtarı
  notaları; diyez/bemol → Diyez ve bemol; ritim ve nota yazımı (sap yönü, ölçü doldurma) → Nota değerleri; terimler →
  ilk terim grubu (Dinamikler); kulak (Do'dan nota ve majör/minör akor) ve akor turu → Majör ve minör nasıl kurulur.
  Her konunun dersi var; düğmesiz konu yok (Ritmi Tut hariç).
- **"Hataları tekrar et" ve "Zayıf notalar" turları:** hataların tekrarı ilk turun konusunu taşır; zayıf notalar karma
  sayılır (en çok yanlış yapılan konu).
- **İpucu:** düğme yalnız ipucu olan sorularda (nota sorusu, akor turu); ritim, terim, kulak ve yazım sorularına yeni
  ipucu metni yazılmadı (kapsam dışı: soru içerikleri). Akor turunda ipucu cevaptan önce (akorun formülü); cevaptan
  sonra mesaj alanında sonuç ve altında "Notalar: … · formül".
- **Doğru satırı:** nota sorusunda "Doğru! Bu nota Sol"; yazım sorusunda yalnız "Doğru!" (şıklar A–D); diğerlerinde
  "Doğru! <cevap>" (ör. "Doğru! Hafif/sessiz"); akorda "Doğru! Do majör · +10 XP".
- **Oktav yanlış:** amber satırda bugünkü uzun metin ("Nota doğru, oktav yanlış: bu nota Do (4. oktav).").
- **Bize yaz sonuçları:** gönderildi ve internet yok metinleri dokümandaki gibi; ayrıca "Kısa sürede çok mesaj
  gönderdin…" (429) ve "Mesaj şu an gönderilemedi…" (sunucu hatası); ikisinde de metin kalır.
- Mağaza beyanı (manifest): Email Address ve Customer Support, bağlı (e-posta kişiyi tanıtır), App Functionality, takip
  yok. App Store Connect formunu Ceren elle günceller.

## Sunucu sözleşmesi (solvato-admin)

`POST https://solvato.solfado.workers.dev/v1/messages`, `Content-Type: application/json`:

```json
{ "message": "Ses gelmiyor", "email": "veli@ornek.com", "app": "1.0 (2042)", "ios": "26.1", "form": "phone" }
```

- `message` zorunlu, kırpılmış, 1–1000 karakter; `email` isteğe bağlı, boş değilse `@` içeren, boşluksuz, en çok 254
  karakter; `app`, `ios` kısa metin; `form` `phone` | `tablet`. Başka alan kabul edilmez.
- Yanıt: `201` kaydedildi; `400` geçersiz; `429` aynı IP'den dakikada 3'ten fazla (IP yalnız bellekte ya da 60 sn ömürlü
  özetle tutulur, D1'e yazılmaz); diğerleri sunucu hatası.
- D1 tablosu `messages`: `id`, `created_at`, `message`, `email` (null olabilir), `app`, `ios`, `form`, `read` (0/1).
  12 aydan eskiler zamanlanmış işle silinir.
- Panel: "Mesajlar" bölümü (tarih, mesaj, e-posta, sürüm, cihaz türü; "Okundu" işareti, "Sil").
