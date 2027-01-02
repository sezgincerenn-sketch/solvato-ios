# Yenilikler penceresi

Ocak güncellemesi. Ceren, 2 Ocak 2027. Uygulandı: 2 Ocak (iOS + Android).

## Amaç

Otomatik güncelleme yüzünden çoğu kişi mağazadaki "Yenilikler" notunu görmez; yeni özellikleri uygulamanın içinde, kısa
ve bir kez duyurmak.

## Kullanıcı ne görür

Güncellemeden sonraki ilk açılışta Ana sayfada alttan "Solfado'da yenilikler" açılır (Ceren, 2 Ocak: her özellik bir
sayfada, "Dene" o özelliğe gitsin, ortadaki pencere yerine alttan açılan sayfa). Üç sayfa; yana kaydırılır, altta
noktalar. Her sayfada uygulamadaki gerçek parçadan bir çizim, özelliğin adı ve bir cümle:

| Sayfa                  | Çizim                                   | Cümle                                                    | "Dene"                          |
| ---------------------- | --------------------------------------- | -------------------------------------------------------- | ------------------------------- |
| Kelimelerle ritim      | An·ka·ra, Tat·van, Te·ra·zi ve notaları | Ritimleri Ankara, Tatvan, Terazi diye heceleyerek öğren. | Öğren › Kelimelerle ritim       |
| Beşliler çemberi       | Dersteki çember                         | Tonları çember üzerinde gör.                             | Öğren › Beşliler çemberi        |
| Bağlantıyla meydan oku | Paylaşılan sonuç mesajı                 | Arkadaşın dokunsun, aynı soruları çözsün.                | Oyunlar › Arkadaşına meydan oku |

Düğmeler: solda "Sıradaki" (son sayfada "Kapat"), sağda mor "Dene". Dene'den sonra geri: Öğren ya da Oyunlar.

## Kurallar ve sınır durumları

- **Bir kez:** "Kapat", "Dene", aşağı çekmek ya da Android geri tuşu bitirir ("Dene"den sonra kalan sayfalar için yeniden
  açılmaz). Hiçbiri yapılmadan uygulama kapatılırsa sonraki açılışta yine çıkar.
- **Yeni kurana çıkmaz:** uygulama tanıtımı bitmemiş halde açılırsa bu yenilikler görülmüş sayılır.
- **Üst üste pencere yok:** yalnız Ana sayfada; açılış, tanıtım, kutlama ve ipuçları kapalıyken. Google hesabının
  taşınması o açılışta sorulacaksa yenilikler sonraki açılışa kalır. Kullanım verisi bildirimi pencere kapanınca
  görünür.
- **Ne zaman yeniden çıkar:** yalnız `WhatsNew.edition` değişince. Hata düzeltmesi sürümlerinde değiştirme; en fazla üç
  yenilik yaz. iOS ve Android metni aynı.
- Kayıt: `solvato_whatsNew` (görülen son baskı). Cihaza özel; eşitlemeye girmez, çıkışta silinmez. Ağ isteği ve kullanım
  olayı yok.
- Duyuru için bildirim gönderilmez (bildirim izni günlük hatırlatma için).

## Kabul ölçütleri

- [x] Güncelleyene bir kez, yeni kurana hiç çıkmaz; hesap taşımayla aynı açılışta çıkmaz (`WhatsNewTests` /
      `WhatsNewTest`).
- [x] "Dene" o sayfadaki özelliği açar, "Kapat" Ana sayfada bırakır; büyük yazıda içerik kayar.
- [x] iPhone'da görüldü (TestFlight 2067; Ceren, 2 Ocak).
- [ ] Android telefonda (kapalı test 2015) ve iPad'de görüldü.

## Uygulama notları

- Kural ve metinler `SolvatoCore` `Logic/WhatsNew.swift` (Android `logic/WhatsNew.kt`), ne zaman görüneceği
  `AppModel.whatsNewVisible`, çizim `UI/WhatsNewSheet`.
- Testlerde çıkmaz; `SOLVATO_SENARYO_YENILIK=1` ile açılır (iOS `testYenilikler`).

## Mağaza notu (iki mağazada aynı)

```
• Kelimelerle ritim: ritimleri kelimelerin heceleriyle öğren
• Beşliler çemberi: tonları çember üzerinde gör
• Arkadaşına bağlantıyla meydan oku
• Öğretmen kodunda sol ve fa anahtarına ayrı notalar
• İlerlemen artık kendi Google hesabında ya da iCloud'unda saklanıyor
```
