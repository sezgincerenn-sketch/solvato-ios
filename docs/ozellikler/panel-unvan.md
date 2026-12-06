# Admin panelinde ünvan dağılımı

6 Aralık 2026. İstek: Ceren ("kullanıcılarım kaçıncı seviyede… 15 seviye var, yaklaşan olursa güncellemek gerekir").
Uygulamada bu basamakların adı **ünvan**dır (XP basamakları, `Ranks`, 15 tane); "seviye" Başlangıç/Orta/İleri için.

## Amaç

Ceren'in panelde kullanıcıların hangi ünvanda olduğunu görmesi ve son ünvana (15. "Efsane", 22.000 XP) yaklaşan
kullanıcı çıktığında yeni ünvanlar eklemeye zamanında karar verebilmesi.

Hız fikri: her doğru cevap 10 XP. Günde 20 soruyu %80 doğrulukla çözen bir öğrenci Efsane'ye yaklaşık **4–5 ayda**,
günde 50 soru çözen biri yaklaşık **2 ayda** ulaşır. Yani acil değil; ilk Efsane'ler en erken şubat gibi beklenir.

## Kullanıcı ne görür

**Uygulamada değişiklik yok** (yalnız arka planda giden kullanım verisine iki sayı eklenir; aşağıda).

**Admin panelinde**, "Konu ve seviye" bölümünün altında yeni bölüm **"Ünvanlar"**:

- 15 çubuklu grafik: her ünvanda kaç cihaz var ("1. Yeni Başlayan" … "15. Efsane"). Sayım, seçili tarih aralığında
  uygulamayı açmış cihazların **son açılıştaki** ünvanına göre. Cihaz türü süzgeci (ve Android gelince platform
  süzgeci) bunu da süzer.
- Grafiğin üstünde iki sayı:
  - **Efsane'de: n cihaz**
  - **Efsane'ye yaklaşan: n cihaz** (Efsane'ye 2.000 XP'den az kalan, yani 20.000 XP ve üstü, henüz Efsane değil)
- Altında not: "Son ünvan Efsane (22.000 XP). Yaklaşan ya da ulaşan çoğalırsa yeni ünvanlar eklenmeli."
- Aralıkta hiç ünvan bilgisi yoksa (eski sürümler): "Henüz ünvan bilgisi yok. 1.0.1 ve sonrasıyla gelir."

## Kurallar ve sınır durumları

- Ünvan ve XP yalnız **`open`** olayıyla gider (uygulama açılırken), turdan sonra değil. Ayrı olay yok.
- Hesaplı kullanıcıda değer telefondaki toplam XP'dir (eşitlemeden sonraki hali); Misafirde de aynı.
- 1.0 sürümünü kullananlardan bu bilgi gelmez; panel yalnız bilgisi olan cihazları sayar ve kaç cihazın bilgisi olmadığını
  küçük yazıyla gösterir ("Bilgisi olmayan: n cihaz").
- Tek bir cihazın XP'si ya da en yüksek XP **gösterilmez** (panel kuralı: yalnız toplamlar).
- Kullanım verisi kapalıysa hiçbir şey gitmez (değişmedi).
- Yeni ünvan eklenirse (ör. 16, 17) panel ünvan listesini sunucudaki listeden çizer; liste uygulamadaki `Ranks` ile
  aynı tutulur.

## Kabul ölçütleri

- [x] `open` olayının alanlarına `rank` (1–15) ve `xp` (tam sayı) eklenir; `SolvatoCore` testleri olay JSON'unu bu
      alanlarla doğrular.
- [x] Sunucu (`solvato-admin` `analytics.ts` SCHEMA) `open` için `rank` ve `xp`'yi kabul eder; bilinmeyen alanlar yine
      atılır; testli.
- [x] Panelde "Ünvanlar" bölümü 15 çubukla, "Efsane'de" ve "Efsane'ye yaklaşan" sayılarıyla görünür; tarih ve cihaz
      süzgeçleri uygulanır.
- [x] Bilgi yokken boş durum metni görünür.
- [x] Gizlilik metni (uygulama ve site) güncellenir: "Uygulama açılırken bunlara ek olarak…" cümlesine "ünvanın ve
      toplam XP'n" eklenir; `analitik.md` olay tablosu güncellenir.
- [x] Değişiklik **1.0.1** sürümüyle App Store'a gider (sürüm numarası 1.0.1).

## Kapsam dışı

- Yeni ünvanların kendisi (16. ve sonrası; adları ve XP sınırları ayrı karar).
- Tek cihaz ya da hesap bazında ünvan listesi.
- Panelde XP dağılımı grafiği (ünvan yeterli).

## Etkilenen dosyalar (tahmini)

- `solvato-ios`: `SolvatoCore/App/Analytics.swift` (`open` alanları) ve testi, uygulamada `open` gönderilen yer (ünvanı
  ve XP'yi verir), `Resources/hukuk.json` (gizlilik metni), `docs/ozellikler/analitik.md`, `project.yml` (sürüm 1.0.1).
- `solvato-admin`: `worker/src/analytics.ts` (SCHEMA), `worker/src/stats.ts` (ünvan sorgusu), `worker/src/panel-html.ts`
  (bölüm), testleri. Ünvan adları için küçük bir liste (`Ranks` ile aynı).
- `docs/ozellikler/android.md`: Android'in `open` olayı da aynı alanları gönderir.

## Gizlilik etkisi

- **Yeni alan:** toplam XP ve ünvan (kullanımdan türeyen sayı). Kişiyi tanıtmaz, hesapla birleştirilmez; mevcut anonim
  kullanım verisinin parçası olarak gider, 13 ay saklanır.
- App Store gizlilik beyanı **değişmez** (zaten "Product Interaction, kullanıcıya bağlı değil, Analytics").
- Gizlilik metnine bir ifade eklenir; uygulama ve site aynı metni gösterir. Ceren bu dokümanı onaylarsa metin değişikliği
  de onaylanmış sayılır.
