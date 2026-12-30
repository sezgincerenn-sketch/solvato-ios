# Reels

Solfado'nun Instagram Reels videoları. Uygulamanın gerçek ekranı GitHub Actions'ın Mac sunucusunda simülatörden
kaydedilir, kurgu burada (Linux) yapılır.

## Ceren'in kuralları (2 Aralık)

- **Önce storyboard:** hiçbir içerik storyboard paylaşılıp onaylanmadan üretilmez.
- **Marka kimliği (3 Aralık):** her video uygulamanın kimliğini taşır: koyu zemin (`bgDeep` + üstte `violet950` ışık),
  mor palet (`violet300/400/600/950`), tek vurgu olarak logodaki amber (`amber400`), yazıda Outfit, kodlarda JetBrains
  Mono, yuvarlak köşeler, kapanışta logo. Değerler `SolvatoCore` `Colors.swift`'ten. Dış stiller (Lemo-Opuscar vb.)
  yalnız kurgu ve hareket fikri için; renk ve yazı tipi değişmez.
- **Zemin açık, koyu istisna (30 Aralık):** Reels ve gönderiler genelde açık temada yapılır (yukarıdaki "koyu zemin"in
  yerine). Koyu yalnız çok istisnai içeriklerde, konu gerçekten istediğinde (ör. yılbaşı gecesi); düzenli bir koyu/açık
  sırası yok. İçerik koyu olacaksa storyboard'da nedeni yazılır.
- **Özellikler öne çıkar:** pratik yapma, oyunlar, ilerlemeni görme, çalışma (Öğren), öğretmen kodu, haftalık raporu
  paylaşma, seriler, puan kazanıp ünvan alma ve kullanım kolaylığı.
- **"Ücretsiz · reklamsız"** küçük gösterilir (kapanışta, logonun altında, ikincil renkte); videonun konusu yapılmaz.
- **AI slop yok:**
  - Ekranlar yalnız uygulamanın gerçek kaydı. Uydurma arayüz ya da yapay zekâ görseli kullanılmaz.
  - Stok çekim (3 Aralık, Ceren'in isteğiyle) yalnız gerçek dünya görüntüsü için: lisanslı (Pexels), yüz, marka ve logo
    görünmez. Kullanılanlar: Pexels 7178772 (piyanoda eller), 7322031 (kalemle nota, fotoğraf).
  - Yorum, kullanıcı sayısı ya da başarı oranı uydurulmaz.
  - Kalıp cümle kullanılmaz ("potansiyelini keşfet", "oyunun kurallarını değiştir" gibi). Yazılar uygulamadaki dille
    yazılır: kısa, "sen" diliyle, Türkçe yazım kurallarına uygun.
  - Ekranda aynı anda tek mesaj, en fazla 1–2 emoji, gereksiz efekt ve geçiş yok.
  - Solfie yalnız açılışta ya da kapanışta görünür.

## İçerik derinliği (Ceren, 27 Aralık)

Yüzeysel içerik yok. Her Reels, gönderi ve Story şunları taşır:

- **Kuvvetli kanca:** ilk kare ya da ilk 1–2 saniye bir soru, şaşırtan bir bilgi ya da yaygın bir yanlışla açılır
  ("Haftada bir uzun çalışmak neden işe yaramaz?"). "Bugün … öğreneceğiz" gibi düz girişler yok.
- **Yeni bir şey öğret:** her içerikte izleyenin bilmediği en az bir somut bilgi, kural ya da yöntem olur (neden ve
  nasıl birlikte). Kaynağı belli bilgi kaynağıyla anılır (ör. Ebbinghaus, 1885); uydurma sayı ve araştırma yok, emin
  olunmayan bilgi yumuşak yazılır.
- **Merak ettir, geçtirme:** gönderide her kare bir sonrakine bağlanır (numaralı adımlar, "kaydır", cevabı sonraki
  karede); Reels'te cevap hemen verilmez, geri sayım ya da tahmin anı olur. Kare ve sahne sayısı konunun gerektirdiği
  kadar; dolgu kare yok. Kaydırmalı gönderi en çok 7 kare (benzer kareler birleştirilir).
- **Kaydettir ve gönderttir:** içerikte saklanmaya değer bir parça olur (tablo, tek karede özet, örnek çalışma planı).
  "Kaydet", "gönder" çağrısı karelere ve videoya yazılmaz, yalnız açıklama metninde olur (Ceren, 27 Aralık). Açıklama
  kancayla başlar, öğrettiğini kısaca özetler ve tam bir cümleyle kaydetme ya da gönderme çağrısı yapar ("Kaydet,
  çalışmaya otururken aç.", "Piyano çalışan bir arkadaşına gönder.").
- **Sıkmadan:** kısa cümleler, karede tek fikir, gerçek uygulama ekranı gerektiği yerde.

## Oyun Reels'leri (Ceren, 28 Aralık)

Grid'de en çok izlenen içerikler "Kaç tane bildin?" Reels'leri (1.200–1.450); kaydırmalı gönderiler 55–300'de kaldı.
Bu yüzden haftada 2 oyun Reels'i (Çar, Cum) ve 1 kaydırmalı gönderi. Oyun Reels'lerinde **başlık ve kalıp her hafta
değişir**, aynısı üst üste gelmez: Kaç tane bildin?, 3 saniyen var (hızlanan sorular), Mutlu mu hüzünlü mü? (majör ve
minör, sesli), Hangisi yanlış?, Seviyeni bul, Ritim merdiveni. Ders anlatan Reels de "önce tahmin et, sonra öğren"
kalıbıyla yapılır.

**Reels süresi ve açılış** (Ceren, 28 Aralık): "Kaç tane bildin? #2 Kulak" 1.216 kişiye ulaştı ama ortalama izlenme
8 sn (36 sn'lik videonun ilk sorusu bittiğinde). Bu yüzden ayrı açılış kartı yok: **soru ilk karede**, kanca cümlesi
sorunun üstünde. Hedef 15–25 sn; quizlerde **5 soru**, bekleme 2 sn; en zor soru sonda ("Son soru en zoru.").

İkisi de Ceren'in onayladığı diller; yeni içerik bunlardan biriyle yapılır (istenirse karıştırılır).

| Dil                             | Örnek (kod · çıktı)                                        | Nasıl                                                                                                                                                                                                              |
| ------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Koyu minimal + gerçek çekim** | `src/Tanitim.jsx` · `cikti/solfado-tanitim.mp4` (3 Aralık) | Koyu zemin, ortada büyük yazı (bir kelimesi mor), sade şekiller (noktalar, çubuklar, kod kutusu); açılış ve sonda siyah-beyaz stok çekim. Sahne başına bir mesaj, sakin piyano.                                    |
| **Pazartesiden pazartesiye**    | `src/Hafta.jsx` · `cikti/solfado-hafta.mp4` (3 Aralık)     | Uygulamanın açık (ya da koyu) teması; sahne başına kadrajdan taşan tek dev şekil, altta tek büyük kelime ve küçük satır, üstte mono etiket. Amber tek vurgu. Ses: her sahnede gamın bir notası. Ceren'in favorisi. |

## Paylaşım planı (3 Aralık)

- **Kime:** öncelik öğrenci ve veli. Öğretmene yönelik içerik ayda 1–2.
- **Sıklık:** haftada 2: bir **tek özellik** ve bir **mini soru**. Uzun tanıtım ayda bir, yayın gibi anlarda.
- **Kanallar (3 Aralık):** Instagram (ana kanal) ve TikTok, aynı adla. Aynı video aynı gün ikisine; TikTok'a ayrı
  içerik üretilmez. Yüklenen dosya `cikti/`deki temiz mp4 (Instagram'dan indirilmiş, damgalı kopya değil). Açıklama
  ve etiketler her platform için ayrı yazılır (TikTok'ta daha kısa). App Store bağlantısında kanal etiketi
  (`ct=instagram`, `ct=tiktok`) kullanılır; hangi kanalın indirme getirdiği App Store Connect'te görülür. 4–6 hafta
  sonra bakılır.
- **Logo az (11 Aralık, Ceren):** profilin adı ve fotoğrafı zaten Solfado diyor; ızgarada her karede logo reklam panosu
  gibi duruyor. (1) Kapakta logo ve "Solfado" yazısı yok, yalnız kanca (soru, nota, konu). (2) Karelerin üstünde logo
  yerine küçük mono seri etiketi ("KAÇ TANE BİLDİN? · #2"). (3) Logo yalnız son karede, App Store rozetiyle bir kez. Story'de logo hiç yok (hesap fotoğrafı zaten logo); seri etiketi her karede sol üstte.
  (4) Kapakta önemli her şey ortadaki 3:4 alanda (1080×1440, üstten ve alttan 240 px); profil ızgarası kırpıyor.
- **İmza (11 Aralık, Ceren):** Reels ve kaydırmalı gönderilerde her karede sağ üstte küçük mono "@solfado.app"
  (`Imza`, `Lansman.jsx`). Alt kenar ve sağ kenar olmaz (Instagram açıklama ve düğmeleri). Story'de yok. Kullanıcı adı 21 Aralık'tan beri Instagram ve TikTok'ta **@solfado.app** (eskisi @solfadoapp).
- **"Bağlantı profilde" yok (25 Aralık, Ceren):** açıklamalarda ve karelerde "bağlantı profilde" denmez. Çağrı
  "Solfado App Store'da." gibi tam cümle; Story'lerde App Store bağlantı çıkartması aynen kalır.
- **Android (14 Aralık, Ceren):** Android kapalı testte. Son karedeki App Store rozetinin altında küçük "ÇOK YAKINDA
  GOOGLE PLAY'DE" (`Magaza`), açıklamanın son satırı "Çok yakında Google Play'de." (15 Aralık'ta güncellendi) Teste davet yok. Play'de yayına girince
  satır kalkar, Google Play rozeti eklenir ve ayrı duyuru yapılır.
- **Story (14 Aralık, Ceren):** takipçi az, Story'yi 10 kişi kadar izliyor. 15 Aralık'tan itibaren yalnız öne çıkanlara
  girecek Story'ler (öğretici konular, Kolay hatırla mini dersleri), haftada 4 (Sal, Per, Cmt, Paz). Anket, test,
  Ritmi Tut ve soru kutusu Story'leri izleyen düzenli olarak 100'ü geçince döner; hazırlananlar `cikti/gunluk/bekleyen/`.
- **Kolay hatırla testsiz (24 Aralık, Ceren):** Kolay hatırla Story'leri öne çıkanlara girdiği için test çıkartması
  yok. 1. kare bilgi kartı, konunun bütün cevaplarıyla (tek başına başvuru kartı); 2. kare dersin uygulamadaki gerçek
  ekranı ve App Store bağlantısı.
- **Tam cümle (15 Aralık, Ceren):** karelerdeki ve açıklamalardaki metinler yüklemi olan, anlamlı cümleler. "Solfado'da
  her gün birkaç dakika: nota, ritim, kulak." gibi yarım bırakılmış, iki noktayla sıralanmış kesik cümle yok. Yalnız
  başlık ve küçük etiketler kısa olabilir.
- **Sekme adları uygulamadaki gibi (20 Aralık):** alt sekmeler Ana sayfa, İlerleme, **Öğren**, Profil. Ders kartlarının olduğu bölüm "Öğren"; "Çalış" deme (eski içeriklerde yanlış yazıldı). Bir ekran adı yazmadan önce `ios-native/SolvatoCore`'dan doğrula.
- **Ekran kayıtlarında ad "Deniz" (21 Aralık, Ceren):** uygulama görüntülerindeki örnek kullanıcı gibi. Ceren'in kaydında Ana sayfadaki "Merhaba, Ceren" satırı `ekran-ad.py` ile "Merhaba, Deniz" yapılır.
- **Etiketler (11 Aralık):** en fazla 5, #solfado yok. Hep aynı 5'i kullanma; içeriğin serisine göre aşağıdaki
  gruptan seç (1 geniş, 3 konuya özel, 1 kitleye yönelik). Açıklama cümlesinde de konu kelimeleri geçsin ("nota
  okuma", "solfej"…); Instagram aramada açıklamaya da bakıyor. "Çocuk" geçen etiket kullanılmaz (Ceren, 27 Aralık).

| Seri                                | Etiketler                                                                  |
| ----------------------------------- | -------------------------------------------------------------------------- |
| Kaç tane bildin? (nota soruları)    | #notaokuma #solfej #müzikteorisi #müzikeğitimi #piyano                     |
| Kulak / akor soruları               | #kulakeğitimi #akor #müzikteorisi #solfej #müzisyen                        |
| Ritimle oku                         | #ritim #ritimeğitimi #notaokuma #müzikeğitimi #müzikoğretmeni              |
| Birlikte deneyelim (uygulama kaydı) | #müzikuygulaması #notaokuma #müzikeğitimi #solfej #piyanoçalışmak          |
| Bunu biliyor muydun?                | #müzikbilgisi #müziktarihi #müzikteorisi #piyano #müzik                    |
| Neden piyano?                       | #piyano #piyanodersi #müzikeğitimi #piyanoçalışmak #müzik                  |
| Öğretmen içerikleri                 | #müzikoğretmeni #piyanoöğretmeni #müzikeğitimi #solfej #konservatuvar      |
| Konservatuvar hazırlık              | #konservatuvar #konservatuvarahazırlık #solfej #müzikteorisi #kulakeğitimi |
| Kaydet                              | #ritim #notaokuma #solfej #müzikeğitimi #müzikoğretmeni                    |

| Kalıp                | Süre     | Dil                         | Ne anlatır                                                                     |
| -------------------- | -------- | --------------------------- | ------------------------------------------------------------------------------ |
| Tek özellik          | 8–15 sn  | Pazartesiden pazartesiye    | Bir özelliğin ne işe yaradığı ve nasıl çalıştığı; uygulamayı bilmeyen anlasın. |
| Mini soru            | 7–10 sn  | Pazartesiden pazartesiye    | "Bu nota hangisi?": soru, 3 sn bekleme, cevap. Yorumda cevap ister.            |
| Uzun tanıtım         | 30–40 sn | Pazartesiden pazartesiye    | Uygulamanın bütünü (`Hafta.jsx`).                                              |
| Öğretmene / duygusal | 20–30 sn | Koyu minimal + gerçek çekim | Öğretmen kodu, haftalık rapor, dersler arası (`Tanitim.jsx`).                  |

Mini sorular uygulamadaki soru kategorilerini sırayla dolaşır; soru metni ve şıklar uygulamanın soru bankasından
(`soru-bankasi.json`) ya da oyun ekranından birebir alınır, sorunun hangi kategoriden olduğu üstteki mono etikette yazar.

| Kategori (uygulamadaki adı) | Örnek soru                                         |
| --------------------------- | -------------------------------------------------- |
| Sol Anahtarı                | Bu nota hangisi?                                   |
| Ritim & Ölçü                | 4/4 ölçüde kaç sekizlik bir ölçüye sığar?          |
| Müzik Terimleri             | 'Rallentando' ne demektir?                         |
| Nota Yazımı                 | Diyez hangisinde doğru yazılmış? (dört porte, A–D) |
| Fa Anahtarı                 | Bu nota hangisi?                                   |
| Kulak                       | Önce Do, sonra bir nota: hangisi? (sesli)          |
| Diyez & Bemol               | Nota işaretine dikkat: bu nota hangisi?            |
| Akor                        | Klavyede basılı akor hangisi?                      |

Konu sırası (her biri yine storyboard onayıyla):

| Hafta | Tek özellik                             | Mini soru       |
| ----- | --------------------------------------- | --------------- |
| 1     | Öğretmen kodu: ödev tek kodda           | Sol Anahtarı    |
| 2     | Kulak: önce Do, sonra hangi nota?       | Ritim & Ölçü    |
| 3     | Seri, XP ve ünvanlar                    | Müzik Terimleri |
| 4     | Haftalık rapor: öğretmenine tek dokunuş | Nota Yazımı     |
| 5     | Arkadaşına meydan oku                   | Fa Anahtarı     |
| 6     | Ritmi Tut                               | Kulak           |
| 7     | Öğren (çalışma) bölümü                  | Diyez & Bemol   |
| 8     | Akor: tanı, tuşlara bas                 | Akor            |

Ayda bir de öğretmene yönelik koyu video (ilk konu: "Ödevini kodla ver, haftalık raporu al").

### App Store lansmanı (3 Aralık)

"App Store'dayız!" coşkusu, özellikler önde; açık tema ve gerçek ekran görüntüleri telefon çerçevesinde
(`public/lansman/`, `ekranlar` dalından, durum çubuğu kırpılmış, 900 genişlik). Kod `src/Lansman.jsx`, müzik
`ses/lansman.py` (çalgılar `ses/calgi.py`, Hafta müziğiyle ortak).

| Parça               | Çıktı                                               | Nasıl                                                    |
| ------------------- | --------------------------------------------------- | -------------------------------------------------------- |
| Reels (24 sn)       | `cikti/solfado-lansman.mp4`, kapak `…-kapak.jpg`    | `node render.mjs LansmanReels cikti/solfado-lansman.mp4` |
| Story (tek kare)    | `cikti/lansman/solfado-lansman-story.png`           | `node stil.mjs <klasör> 1 '[["Hikaye",{"yer":false}]]'`  |
| Kaydırmalı (8 kare) | `cikti/lansman/solfado-lansman-1…8.png` (1080×1350) | `node stil.mjs <klasör> 1 '[["Kaydir1"], …]'`            |

Paylaşım metinleri: `cikti/lansman/aciklamalar.md`.

### Şimdi App Store'da (6 Aralık)

Ceren'in tek kare alternatiflerinden (`src/Ozet.jsx`, A–H) seçtiği G ("Müzik teorisi, cebinde." + tikli altı özellik +
ana sayfa) üzerine kurulu set: `src/Simdi.jsx`, müzik `ses/simdi.py`. Kaydırmalı gönderi
`cikti/simdi/solfado-simdi-1…8.png` (G, altı özellik listedeki sırayla, kapanış), Story `solfado-simdi-story.png`, Reels
`cikti/solfado-simdi.mp4` (10 sn: özellikler vuruşla tiklenir, kapanış). Metinler `cikti/simdi/aciklamalar.md`.

Lansman haftası (6 Aralık, uygulama App Store'da): 1. gün Reels (`solfado-simdi.mp4`) ve coşkulu Story paylaşıldı,
profil bağlantısı App Store'a gidiyor. 2–3 gün sonra 8 karelik kaydırmalı gönderi ve listeli Story. 24 sn'lik
"App Store'dayız!" seti (`cikti/lansman/`) kullanılmadı; istenirse sonra hatırlatma olarak.

## Ritimle oku (Ceren'in eşleşmesi, 9 Aralık)

Uygulamadaki "Kelimelerle ritim" dersiyle aynı (`SolvatoCore` `CityRhythm.swift`; eski adı "Şehirlerle ritim"). 27
Aralık'ta Bursa, Sinop ve Terazi eklendi; Terazi şehir değil, öğretmenlerin bilinen dizisinden (senkop).

| Kelime   | Nota değerleri                   | Okunuş                                  |
| -------- | -------------------------------- | --------------------------------------- |
| Van      | 1 dörtlük                        | Tek vuruş (Van)                         |
| Tatvan   | 2 sekizlik                       | İki eşit yarım vuruş (Tat-van)          |
| Ankara   | 1 sekizlik + 2 onaltılık         | İlk hece uzun (An-ka-ra)                |
| Karaman  | 2 onaltılık + 1 sekizlik         | Son hece uzun (Ka-ra-man)               |
| Gelibolu | 4 onaltılık                      | Dört eşit, hızlı (Ge-li-bo-lu)          |
| Bursa    | noktalı sekizlik + onaltılık     | İlk hece çok uzun (Bur-sa)              |
| Sinop    | onaltılık + noktalı sekizlik     | Son hece uzun (Si-nop)                  |
| Terazi   | onaltılık + sekizlik + onaltılık | Ortadaki hece uzun, senkoplu (Te-ra-zi) |

## Araçlar

| Araç                     | Ne için                                       | Not                                                    |
| ------------------------ | --------------------------------------------- | ------------------------------------------------------ |
| Remotion                 | Yazı, sayaç ve geçişlerle videoyu kodla çizer | `node render.mjs <kompozisyon> <çıktı.mp4>`            |
| Remotion (kare)          | Storyboard için tek tek kare çizer            | `node kare.mjs <kompozisyon> <klasör> '[["ad",kare]]'` |
| Remotion (durağan)       | Story ve kaydırmalı gönderi (PNG)             | `node stil.mjs <klasör> <ölçek> '[["Kaydir1",{}]]'`    |
| HyperFrames              | HTML'den video çizer (alternatif)             | `HYPERFRAMES_NO_TELEMETRY=1` ile çalıştır (telemetri)  |
| FFmpeg                   | Kesme, birleştirme, ses                       | Sistemde kurulu                                        |
| Whisper (faster-whisper) | Konuşmalı videolara altyazı                   | Model Hugging Face'ten iner (ortamda izinli)           |
| yt-dlp                   | Video indirme                                 | YouTube/Instagram bu ortamda kapalı (ağ izni yok)      |

Kurulum: bulut ortamı açılışta `reels/` için `npm ci` çalıştırır (Remotion, HyperFrames hazır gelir). Whisper ve yt-dlp
gerekince kurulur: `pip install --break-system-packages faster-whisper yt-dlp` (Whisper için `HF_HUB_DISABLE_XET=1`).

Ham kayıtlar: Actions'ta "Reels kayıtları" iş akışı (`.github/workflows/reels.yml`) → `reels-ham` dalı.
