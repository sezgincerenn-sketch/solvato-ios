# Puan ver penceresi

Ocak güncellemesi. Ceren, 17 Aralık. Uygulandı: 21 Aralık (iOS + Android).

## Amaç

Uygulamayı düzenli kullanan ve memnun olan öğrenciden mağazada puan istemek; mağaza puanını ve görünürlüğü artırmak.

## Kullanıcı ne görür

**iPhone/iPad:** Apple'ın kendi puanlama penceresi (yıldızlar, "Gönder"/"Şimdi değil"). Metnini ve görünümünü Apple
belirler. Apple bir yılda en çok 3 kez gösterir; istediğimiz an göstermeyebilir de.

**Android:** Bizim tasarımımızda küçük bir pencere (mevcut onay penceresi görünümü):

- Başlık: "Solfado'yu beğendin mi?"
- Metin: "Bir puan vermen başka öğrencilerin de bizi bulmasına yardım eder."
- Düğmeler: "Puan ver" (Google Play'de Solfado sayfasını açar), "Sonra".

## Kurallar ve sınır durumları

- **Ne zaman:** yalnız bir tur sonucu ekranında, şu koşulların hepsi tutunca:
  - Uygulama en az **5 farklı günde** kullanılmış (tur oynanan gün sayısı).
  - Bu tur **3 yıldız** (iyi geçen tur).
  - Ekranda o an kutlama (yeni ünvan, yeni seviye) yoksa; varsa bir sonraki uygun tura kalır.
- **Ne sıklıkla (bizim sınırımız, iki platformda aynı):** ilk soruştan sonra en az **120 gün** geçmeden ve **uygulama
  sürümü değişmeden** tekrar sorulmaz. Android'de "Puan ver"e basıldıysa bir daha hiç sorulmaz; "Sonra" dendiyse 120
  gün kuralı.
- Pencere tur sonucu ekranı açıldıktan ~1 sn sonra çıkar (sonuç önce görünsün).
- Kayıt: yeni anahtar `solvato_reviewAsk` (son soruş tarihi, sürüm, Android'de "puan verildi"). Eşitlemeye girmez (cihaza
  özel).
- Ağ isteği yok: iOS'ta pencere Apple'ın; Android'de düğme Play Store'u açar.
- Testlerde ve ekran görüntüsü alımında pencere çıkmaz.

## Kabul ölçütleri

- [x] Koşul hesabı çekirdekte testli: 4 gün → sorulmaz; 5. gün 3 yıldız → sorulur; 2 yıldız → sorulmaz; kutlama varken →
      sorulmaz; 119. gün → sorulmaz; 121. gün aynı sürüm → sorulmaz, yeni sürüm → sorulur; Android "Puan ver" sonrası →
      hiç.
- [x] iOS: koşullar tutunca Apple'ın penceresi isteniyor (TestFlight'ta Apple pencereyi göstermez; geliştirici
      derlemesinde elle).
- [x] Android: pencere metinleri yukarıdaki gibi; "Puan ver" Play'deki Solfado sayfasını açıyor.

## Uygulama notları

- Kural: `SolvatoCore` `Logic/ReviewAsk.swift` (Android `logic/ReviewAsk.kt`), testleri `ReviewAskTests` /
  `ReviewAskTest`. Gün sayısı istatistiklerdeki günlük tur kaydından (`dailyLog`, en az bir tur oynanan gün).
- Tekrar sorma: son soruştan en az 120 gün geçmiş **ve** sürüm değişmiş olmalı (ikisi birden). Kutlama: tur sonunda
  herhangi bir kutlama penceresi (ünvan, seviye, günlük hedef, seri) açıksa sorulmaz.
- Kayıt pencere istendiği an yazılır; sonuç ekranından 1 sn dolmadan çıkılırsa ne sorulur ne kaydedilir.
- Test senaryosuyla açılan modelde kapalı (`reviewAskEnabled`); iOS'ta senaryosuz UI testlerinde de istenmez.
- Doğrulama: iOS'ta Apple'ın penceresi TestFlight'ta çıkmaz; Android penceresi dahili testte 5 farklı günde 3 yıldızlı
  turla görülür.

## Kapsam dışı

- Uygulama içi yorum toplama, "neden beğenmedin" formu.

## Etkilenen dosyalar (tahmini)

- `SolvatoCore` yeni `Logic/ReviewAsk.swift` (+ test), `Logic/Persistence.swift` (anahtar).
- `Solvato/Screens/ResultScreen.swift` (`requestReview`), `PrivacyInfo.xcprivacy` gerekmiyor (StoreKit puanlama).
- Android: `ResultScreen.kt`, yeni pencere; `android.md` "Bilinçli farklar"a satır (Google'ın penceresi yerine kendi
  penceremiz, Ceren 17 Aralık).

## Gizlilik etkisi

Yok.
