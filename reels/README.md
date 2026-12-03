# Reels

Solfado'nun Instagram Reels videoları. Uygulamanın gerçek ekranı GitHub Actions'ın Mac sunucusunda simülatörden
kaydedilir, kurgu burada (Linux) yapılır.

## Ceren'in kuralları (2 Aralık)

- **Önce storyboard:** hiçbir içerik storyboard paylaşılıp onaylanmadan üretilmez.
- **Marka kimliği (3 Aralık):** her video uygulamanın kimliğini taşır: koyu zemin (`bgDeep` + üstte `violet950` ışık),
  mor palet (`violet300/400/600/950`), tek vurgu olarak logodaki amber (`amber400`), yazıda Outfit, kodlarda JetBrains
  Mono, yuvarlak köşeler, kapanışta logo. Değerler `SolvatoCore` `Colors.swift`'ten. Dış stiller (Lemo-Opuscar vb.)
  yalnız kurgu ve hareket fikri için; renk ve yazı tipi değişmez.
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

## Video dilleri

İkisi de Ceren'in onayladığı diller; yeni içerik bunlardan biriyle yapılır (istenirse karıştırılır).

| Dil                             | Örnek (kod · çıktı)                                        | Nasıl                                                                                                                                                                                                              |
| ------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Koyu minimal + gerçek çekim** | `src/Tanitim.jsx` · `cikti/solfado-tanitim.mp4` (3 Aralık) | Koyu zemin, ortada büyük yazı (bir kelimesi mor), sade şekiller (noktalar, çubuklar, kod kutusu); açılış ve sonda siyah-beyaz stok çekim. Sahne başına bir mesaj, sakin piyano.                                    |
| **Pazartesiden pazartesiye**    | `src/Hafta.jsx` · `cikti/solfado-hafta.mp4` (3 Aralık)     | Uygulamanın açık (ya da koyu) teması; sahne başına kadrajdan taşan tek dev şekil, altta tek büyük kelime ve küçük satır, üstte mono etiket. Amber tek vurgu. Ses: her sahnede gamın bir notası. Ceren'in favorisi. |

## Araçlar

| Araç                     | Ne için                                       | Not                                                    |
| ------------------------ | --------------------------------------------- | ------------------------------------------------------ |
| Remotion                 | Yazı, sayaç ve geçişlerle videoyu kodla çizer | `node render.mjs <kompozisyon> <çıktı.mp4>`            |
| Remotion (kare)          | Storyboard için tek tek kare çizer            | `node kare.mjs <kompozisyon> <klasör> '[["ad",kare]]'` |
| HyperFrames              | HTML'den video çizer (alternatif)             | `HYPERFRAMES_NO_TELEMETRY=1` ile çalıştır (telemetri)  |
| FFmpeg                   | Kesme, birleştirme, ses                       | Sistemde kurulu                                        |
| Whisper (faster-whisper) | Konuşmalı videolara altyazı                   | Model Hugging Face'ten iner (ortamda izinli)           |
| yt-dlp                   | Video indirme                                 | YouTube/Instagram bu ortamda kapalı (ağ izni yok)      |

Kurulum: bulut ortamı açılışta `reels/` için `npm ci` çalıştırır (Remotion, HyperFrames hazır gelir). Whisper ve yt-dlp
gerekince kurulur: `pip install --break-system-packages faster-whisper yt-dlp` (Whisper için `HF_HUB_DISABLE_XET=1`).

Ham kayıtlar: Actions'ta "Reels kayıtları" iş akışı (`.github/workflows/reels.yml`) → `reels-ham` dalı.
