# Reels

Solfado'nun Instagram Reels videoları. Uygulamanın gerçek ekranı GitHub Actions'ın Mac sunucusunda simülatörden
kaydedilir, kurgu burada (Linux) yapılır.

## Ceren'in kuralları (2 Aralık)

- **Önce storyboard:** hiçbir içerik storyboard paylaşılıp onaylanmadan üretilmez.
- **Özellikler öne çıkar:** pratik yapma, oyunlar, ilerlemeni görme, çalışma (Öğren), öğretmen kodu, haftalık raporu
  paylaşma, seriler, puan kazanıp ünvan alma ve kullanım kolaylığı.
- **"Ücretsiz · reklamsız"** küçük gösterilir (kapanışta, logonun altında, ikincil renkte); videonun konusu yapılmaz.
- **AI slop yok:**
  - Ekranlar yalnız uygulamanın gerçek kaydı. Uydurma arayüz, stok görsel ya da yapay zekâ görseli kullanılmaz.
  - Yorum, kullanıcı sayısı ya da başarı oranı uydurulmaz.
  - Kalıp cümle kullanılmaz ("potansiyelini keşfet", "oyunun kurallarını değiştir" gibi). Yazılar uygulamadaki dille
    yazılır: kısa, "sen" diliyle, Türkçe yazım kurallarına uygun.
  - Ekranda aynı anda tek mesaj, en fazla 1–2 emoji, gereksiz efekt ve geçiş yok.
  - Solfie yalnız açılışta ya da kapanışta görünür.

## Araçlar

| Araç                     | Ne için                                       | Not                                                   |
| ------------------------ | --------------------------------------------- | ----------------------------------------------------- |
| Remotion                 | Yazı, sayaç ve geçişlerle videoyu kodla çizer | `node render.mjs <kompozisyon> <çıktı.mp4>`           |
| HyperFrames              | HTML'den video çizer (alternatif)             | `HYPERFRAMES_NO_TELEMETRY=1` ile çalıştır (telemetri) |
| FFmpeg                   | Kesme, birleştirme, ses                       | Sistemde kurulu                                       |
| Whisper (faster-whisper) | Konuşmalı videolara altyazı                   | Model Hugging Face'ten iner (ortamda izinli)          |
| yt-dlp                   | Video indirme                                 | YouTube/Instagram bu ortamda kapalı (ağ izni yok)     |

Ham kayıtlar: Actions'ta "Reels kayıtları" iş akışı (`.github/workflows/reels.yml`) → `reels-ham` dalı.
