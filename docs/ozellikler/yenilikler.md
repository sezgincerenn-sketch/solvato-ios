# Yenilikler penceresi

Ocak güncellemesi. Ceren, 2 Ocak 2027. Uygulandı: 2 Ocak (iOS + Android).

## Amaç

Otomatik güncelleme yüzünden çoğu kişi mağazadaki "Yenilikler" notunu görmez; yeni özellikleri uygulamanın içinde, kısa
ve bir kez duyurmak.

## Kullanıcı ne görür

Güncellemeden sonraki ilk açılışta Ana sayfanın ortasında küçük bir pencere (turdan çıkış onayının görünümü):

- Başlık: "Solfado'da yenilikler"
- 🎵 **Kelimelerle ritim** · Ritimleri Ankara, Tatvan, Terazi diye heceleyerek öğren.
- ⭕ **Beşliler çemberi** · Tonları çember üzerinde gör.
- 🔗 **Bağlantıyla meydan oku** · Arkadaşın dokunsun, aynı soruları çözsün.
- Düğmeler: solda "Kapat", sağda "Dene" (mor; Öğren › Kelimelerle ritim dersini açar, geri dönünce Öğren).

## Kurallar ve sınır durumları

- **Bir kez:** "Kapat", "Dene" ya da Android geri tuşu pencereyi bitirir. Hiçbirine basılmadan uygulama kapatılırsa
  sonraki açılışta yine çıkar.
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
- [x] "Dene" dersi açar, "Kapat" Ana sayfada bırakır; büyük yazıda liste kayar, düğmeler ekranda kalır.
- [ ] Telefonda görüldü (TestFlight ve kapalı test).

## Uygulama notları

- Kural ve metinler `SolvatoCore` `Logic/WhatsNew.swift` (Android `logic/WhatsNew.kt`), ne zaman görüneceği
  `AppModel.whatsNewVisible`, çizim `UI/WhatsNewDialog`.
- Testlerde çıkmaz; `SOLVATO_SENARYO_YENILIK=1` ile açılır (iOS `testYenilikler`).

## Mağaza notu (iki mağazada aynı)

```
• Kelimelerle ritim: ritimleri kelimelerin heceleriyle öğren
• Beşliler çemberi: tonları çember üzerinde gör
• Arkadaşına bağlantıyla meydan oku
• Öğretmen kodunda sol ve fa anahtarına ayrı notalar
• İlerlemen artık kendi Google hesabında ya da iCloud'unda saklanıyor
```
