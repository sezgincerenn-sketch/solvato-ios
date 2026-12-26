# Anonim kullanım analitiği ve admin paneli

> **Güncel düzen `veri-kullanici-hesabinda.md` (26 Aralık 2026):** cihaz kimliği ve tek tek olaylar yok, yalnız kimliksiz
> günlük sayımlar (`POST /v1/counts`). Bu dokümandan anahtarın davranışı ve panel girişi geçerli; cihaz kimliği, `open`
> olayı, tablolar ve gizlilik beyanı bölümleri eski sürümü anlatır.

Durum: **uygulandı (29 Kasım 2026)**; panel girişi için Cloudflare Zero Trust kurulumu bekliyor ("Ceren'in
yapacakları"). Sürüm **1.1** (`docs/PLAN.md` Paket 4, `docs/URUN.md` "Veri
(1.1)"). Uygulama tarafı `ios-native/`, sunucu ve panel `solvato-admin` (hesap sunucusuyla aynı Worker ve D1). Bitince
`inceleyici` ajanının karşılaştıracağı ölçüttür.

## Amaç

Ceren uygulamanın nasıl kullanıldığını görsün: kaç kişi her gün geliyor, tanıtımın neresinde bırakıyorlar, hangi konular
çalışılıyor ve nerede zorlanılıyor, iPhone/iPad ve sürüm dağılımı. Kimin kim olduğu bilinmez: isim yok, hesap yok,
yalnız rastgele bir cihaz kimliği.

## Alınmış kararlar (önceden)

- **Anonim**: isim, e-posta, hesap kimliği gönderilmez; her kurulum rastgele bir cihaz kimliğiyle görünür. Hesapla
  **birleştirilmez** (hesap.md "Kapsam dışı"): hesaplı kullanıcının olaylarında da hesap kimliği yok.
- **Kendi sunucumuz** (Cloudflare); üçüncü taraf analitik aracı yok. IP adresi saklanmaz, günlüğe yazılmaz.
- Kullanıcı istediği an kapatabilir.

## Kullanıcı ne görür

### 1. Tanıtım › Ayarların (bir kez)

"Ayarların" adımının en altında, Hatırlatma kartının altında yeni kart **"Gizlilik"**:

- Anahtar: **"Uygulamayı geliştirmemize yardım et"**, **açık** gelir.
- Alt yazı: "Hangi ekranların kullanıldığını adsız olarak paylaşır. Adın ve ilerlemen kimseyle eşleştirilmez."
- Öğretmen yolunda ("Ben öğretmenim", tanıtım 4. adımda biter) ve tanıtım atlanırsa ("Atla") anahtar **açık**
  kalır; Ayarlar'dan kapatılabilir. Tanıtımdaki seçim kaydedilir, bir daha sorulmaz.

### 2. Ayarlar › Diğer

- Yeni satır (Tema'nın altında): **"Kullanım verisi paylaş"** anahtarı, alt yazı "Adsız; ayrıntı Gizlilik'te".
- Kapatınca: bundan sonra hiçbir şey gönderilmez, telefonda bekleyen olaylar ve cihaz kimliği silinir. Yeniden
  açılınca **yeni** bir kimlik oluşur (eski kayıtlarla bağlanmaz).

### 3. Gizlilik metni (`hukuk.json`, uygulama ve site)

Yeni bölüm **"Kullanım verisi"**: ne gönderildiği (aşağıdaki olay listesi, sade dille), ne gönderilmediği (ad, hesap,
e-posta, ilerlemenin kendisi, IP), 13 ay sonra silindiği, Ayarlar'dan kapatılabildiği. Özet ve KVKK bölümleri
güncellenir.

**Duyuru** (gizlilik metni "veri toplayan özellik uygulamada duyurulur" diyor): yeni kullanıcıya tanıtımdaki kart yeter.
Güncellemeyle gelen (tanıtımı daha önce görmüş) kullanıcıya Ana sayfada **bir kez** kısa bildirim: "Yeni: adsız kullanım
verisi. Ayarlar'dan kapatabilirsin." Bildirim görünmeden hiçbir olay gönderilmez.

### 4. Admin paneli (yalnız Ceren; web, iPad'de rahat okunur)

Adres `https://panel.solfado.workers.dev` gibi; **Cloudflare Access** ile korunur, yalnız **solfado.destek@gmail.com**
e-postaya gelen kodla girer (şifre yok). Türkçe, koyu/açık tema. Üstte tarih aralığı (7 gün / 30 gün / 90 gün / 1 yıl; Ceren, 13 Aralık) ve
platform süzgeci (Hepsi / iPhone / iPad).

1. **Günlük kullanım**: günlük ve haftalık aktif cihaz (grafik), yeni kurulum, ortalama çalışma süresi (cihaz başına,
   gün başına), haftalık aktif cihaz (takvim haftası başına sütun grafik ve tablo, yeni kurulumla; Ceren, 13 Aralık),
   geri gelme: 1., 7. ve 30. gün (kurulum haftasına göre tablo).
2. **Huni**: tanıtım adım adım (giriş → Do → Sol → öğretmen → Ayarların → hesap → hazır) kaç cihaz geçti, nerede
   bırakıldı, "Atla" oranı; ilk tur başladı / bitti; ikinci gün geldi; hesap açıldı (yalnız evet/hayır); öğretmen kodu
   uygulandı; hatırlatma açıldı.
3. **Konu ve seviye**: konu başına tur sayısı ve ortalama doğruluk; seviye dağılımı (Başlangıç / Orta / İleri); en çok
   yanlış yapılan 10 nota; oyunlar, akor turu, Ritmi Tut, günün meydan okuması kullanımı; turdan yarıda çıkma oranı.
4. **Cihaz ve sürüm**: iPhone / iPad oranı; uygulama sürümü ve iOS sürümü dağılımı; tema (koyu/açık/sistem); büyük yazı
   kullanan oranı; VoiceOver açık oranı.
5. **Ünvanlar** (1.0.1): her ünvanda kaç cihaz, Efsane'de ve Efsane'ye yaklaşan cihaz sayısı (`panel-unvan.md`).

Tek cihazın yolculuğu (cihaz cihaz olay listesi) **gösterilmez**.

## Gönderilen olaylar

Her olayda: rastgele cihaz kimliği, olay adı, zaman (dakikaya yuvarlanmış), uygulama sürümü, platform (`ios`), cihaz
türü (telefon/tablet). Başka hiçbir şey eklenmez; olay listesi ve alanları `SolvatoCore`'da tek yerde, testli.

| Olay              | Ayrıntı                                                                                   |
| ----------------- | ----------------------------------------------------------------------------------------- |
| `open`            | iOS sürümü, tema, büyük yazı (evet/hayır), VoiceOver (evet/hayır), dil (tr/diğer)         |
|                   | ünvan (1–15) ve toplam XP (1.0.1'den; `panel-unvan.md`)                                   |
| `onboarding_step` | adım adı                                                                                  |
| `onboarding_end`  | sonuç (bitti / atlandı / öğretmen), seviye, anahtar, günlük hedef                         |
| `round_end`       | tür (konu / akor / Ritmi Tut / oyun / meydan okuma), konu, seviye, soru, doğru, süre (sn) |
|                   | yanlış yapılan nota konumları (ör. `treble:70`), en çok 10                                |
| `round_exit`      | tür, konu, cevaplanan soru                                                                |
| `lesson_open`     | ders kimliği                                                                              |
| `study_time`      | gün içinde sayılan çalışma süresi (sn), günde en çok bir kez                              |
| `teacher_code`    | uygulandı / kaldırıldı                                                                    |
| `reminder`        | açıldı / kapandı                                                                          |
| `account`         | açıldı / giriş / çıkış / silindi (sağlayıcı ve hesap kimliği yok)                         |
| `analytics_off`   | kapatıldı (son olay; sonra hiçbir şey gitmez)                                             |

Gönderilmeyenler: ad, hesap kimliği, Apple/Google kimliği, e-posta, doğum yılı, öğretmen kodunun kendisi, IP adresi,
konum, reklam kimliği (IDFA), cihaz adı ya da modeli.

## Kurallar ve sınır durumları

- **Gönderim**: olaylar telefonda sıraya alınır; uygulama açılınca ve arka plana geçerken toplu gönderilir (en çok 200
  olay bir istekte). Çevrimdışıyken sıra bekler (en çok 1000 olay; dolarsa en eskiler atılır). Gönderim hatası
  kullanıcıya hiçbir şey göstermez ve uygulamayı yavaşlatmaz.
- **Kapalıyken** hiçbir ağ isteği gitmez (güvenlik taraması: analitik ağ kodu yalnız izinli dosyada, yalnız kendi
  sunucumuza).
- **Saklama**: sunucuda **13 ay**; daha eski olaylar her gün kendiliğinden silinir. Panel sayıları günlük özetlerden
  çizilir.
- **Kimlik**: ilk açılışta rastgele (UUID), telefonda saklanır; yedekten geri yüklenen telefonda aynı kalır. Kapatıp
  açınca yenilenir. Hesap girişi/çıkışı kimliği değiştirmez.
- **Çocuklar**: olaylarda kişiyi tanımlayan bilgi yok; 13 yaş altı için ayrı kural yok (hesap gibi yaş sorulmaz).
- **UI testleri ve senaryolar**: hiçbir olay gönderilmez.
- **Sunucu**: yalnız tanınan olay adları ve alanlar kabul edilir; bilinmeyen alan atılır; istek sınırı (cihaz ve IP
  başına, IP saklanmadan).

## Kabul ölçütleri

- [ ] Tanıtımın "Ayarların" adımında "Uygulamayı geliştirmemize yardım et" anahtarı açık geliyor; kapatılıp tanıtım
      bitirilince hiçbir istek gitmiyor.
- [ ] Ayarlar › Diğer'de "Kullanım verisi paylaş" kapatılınca bekleyen olaylar ve cihaz kimliği siliniyor; açılınca yeni
      kimlik oluşuyor.
- [ ] Gönderilen her olay yukarıdaki listedeki alanlardan ibaret; ad, hesap kimliği, öğretmen kodu hiçbir olayda yok
      (çekirdek testi).
- [ ] Çevrimdışı birikip bağlanınca gönderiliyor; aynı olay iki kez sayılmıyor.
- [ ] Panel yalnız solfado.destek@gmail.com ile açılıyor; başka e-postayla giriş reddediliyor.
- [ ] Panelde dört bölüm (günlük kullanım, huni, konu ve seviye, cihaz ve sürüm) TestFlight verisiyle dolu görünüyor.
- [ ] 13 aydan eski olaylar siliniyor (sunucu testi).
- [ ] Gizlilik metni (uygulama + site), `PrivacyInfo.xcprivacy` ve App Store gizlilik beyanı yeni duruma göre güncel.

## Kapsam dışı

- Tek cihazın olay listesi / yolculuğu, kullanıcı arama.
- Çökme ve hata raporu (ayrı iş olabilir).
- Hesapla birleştirme, öğretmen paneli, Solvato Plus.
- Android (aynı sunucu, Android başlayınca).
- Ülke/şehir bilgisi, reklam ve kampanya ölçümü.

## Etkilenen dosyalar (tahmini)

- `ios-native/SolvatoCore`: `Analytics` (olay listesi ve alanları, sıra, toplu gönderim kuralları) + testler;
  `Settings` (yeni ayar `shareUsage`), metinler.
- `ios-native/Solvato`: gönderici (ağ, yalnız kendi sunucumuz), tanıtım Ayarların kartı, Ayarlar › Diğer satırı, Ana
  sayfa bir kez bildirim; olayların tetiklendiği yerler (AppRoot, AppModel çağrıları).
- `scripts/native-guvenlik.py` (izinli ağ dosyası, toplanan veri türleri), `PrivacyInfo.xcprivacy`, `hukuk.json`,
  `docs/URUN.md`, README.
- `solvato-admin`: Worker'a `POST /v1/events` ve panel sorguları, D1 tabloları (cihaz, olay, günlük özet), günlük
  silme (cron), panel sayfası (Cloudflare Pages ya da aynı Worker) ve Cloudflare Access.

## Gizlilik etkisi

Hesap açmayanlardan da (Misafir dahil, 13 yaş altı dahil) ilk kez veri gönderilir: anonim kullanım olayları ve rastgele
cihaz kimliği. Mağaza beyanına **Usage Data › Product Interaction** ve **Identifiers › Device ID** eklenir: "Not
Linked to You", amaç **Analytics**, takip yok. Gizlilik metni ve KVKK bölümü güncellenir (amaç: uygulamanın
geliştirilmesi; hukuki sebep: meşru menfaat; anahtar kapatılınca işleme durur). Yayından önce hukuki kontrol önerilir.

## Ceren'in yapacakları

- Cloudflare **Zero Trust** (ücretsiz) açılması ve Access uygulamasının solfado.destek@gmail.com ile kurulması
  (adımlar uygulama oturumunda).
- App Store Connect gizlilik beyanının güncellenmesi (1.1 gönderiminden önce).

## Uygulama notları (29 Kasım 2026)

- Anahtar `Settings`'te değil ayrı kayıtta (`solvato_analytics_v1`): hesapla eşitlenmesin ve çıkışta (telefon
  boşalınca) kapalı seçim kaybolmasın.
- Tur türleri: konu turu, akor turu, Ritmi Tut, günün meydan okuması, kodla meydan okuma, akor düellosu (oyun). Huni'deki
  "ilk tur başladı" = bitirilen ya da yarıda bırakılan tur (ayrı "başladı" olayı yok).
- `study_time` gün bitince (ertesi açılışta) o günün toplamıyla gider; zamanı o gün son sayılan an.
- Güncellemeyle gelen kullanıcı tanıtımı yeniden açıp "Atla"rsa bildirim yine Ana sayfada gösterilir.
- Panel ayrı Worker (`panel`), hesap/olay sunucusuyla aynı veritabanını okur; `solvato-admin` README "Kurulum".
