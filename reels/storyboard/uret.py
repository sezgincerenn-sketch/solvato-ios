# Reels storyboard sayfasını üretir: sahne tablosu + uygulamanın gerçek kareleri (base64). Çıktı: storyboard.html.
# Kullanım: python3 reels/storyboard/uret.py <kare klasörü> <çıktı.html>
import base64, html, sys
from pathlib import Path

kare = Path(sys.argv[1]); out = Path(sys.argv[2])

def img(n):
    p = kare / f"k-{n}.jpg"
    return "data:image/jpeg;base64," + base64.b64encode(p.read_bytes()).decode() if p.exists() else None

# (zaman, ekran karesi ya da None, ekrandaki yazı, not)
REELS = [
  dict(id="pratik", ad="Tek dokunuşla pratik", ozellik="Pratik · kullanım kolaylığı", kime="Öğrenci, veli", sure="15 sn",
       durum="Kaydı alınacak", kanca="Nota çalışması tek dokunuşla başlıyor",
       sahneler=[
         ("0–2 sn", "ana", "Nota çalışması tek dokunuşla başlıyor", "Ana sayfa. Bugün kartında 8/20 soru, Devam et düğmesi."),
         ("2–3 sn", "ana", "", "Devam et'e dokunuş (parmak izi halkası)."),
         ("3–10 sn", "dogru", "Klavyeden bas, cevap hemen gelir", "Üç soru art arda: nota → tuş → \"Doğru! Bu nota …\". Gerçek hızında."),
         ("10–13 sn", "sonuc", "10 soru, birkaç dakika", "Tur sonucu: doğruluk halkası, XP, süre."),
         ("13–15 sn", None, "Solfado", "Kapanış: logo. Altında küçük, ikincil renkte: iPhone ve iPad · ücretsiz · reklamsız."),
       ],
       metin="Ders arasında nota okumayı birkaç dakikada çalış. Aç, Devam et'e dokun, başla.",
       ses="Instagram'dan sakin bir parça + uygulamanın doğru cevap sesi"),
  dict(id="nota", ad="Bu nota hangisi?", ozellik="Pratik · etkileşim", kime="Öğrenci", sure="18 sn",
       durum="Kayıt hazır", kanca="Bu nota hangisi? 3 saniyen var",
       sahneler=[
         ("0–1 sn", "soru", "Bu nota hangisi?", "İlk karede soru ve porte. Üstte başlık, sağ üstte 3 sayacı."),
         ("1–4 sn", "soru", "3 · 2 · 1", "Sayaç iner; ekran sabit, izleyici düşünür."),
         ("4–5,5 sn", "dogru", "", "Doğru tuş yeşil yanar, \"Doğru! Bu nota Sol\" (0,5 sn dondurulur)."),
         ("5,5–15 sn", "soru", "2/4 · 3/4 · 4/4", "Aynı düzen üç nota daha. Sol üstte küçük sayı."),
         ("15–18 sn", None, "Kaç tanesini bildin?", "Kapanış: Solfie, \"Yorumlara yaz\", logo; küçük satır: ücretsiz · reklamsız."),
       ],
       metin="Dört nota, her birine 3 saniye. Kaç tanesini bildin? Yorumlara yaz.",
       ses="Saat tıkırtısı (sayaç) + doğru cevap sesi; müzik isteğe bağlı"),
  dict(id="unvan", ad="Puan, seri, ünvan", ozellik="Seriler · XP · ünvanlar", kime="Öğrenci", sure="15 sn",
       durum="Kaydı alınacak", kanca="Her doğru cevap XP getiriyor",
       sahneler=[
         ("0–2 sn", "dogru", "Her doğru cevap XP getiriyor", "Soru ekranı, doğru cevap anı."),
         ("2–6 sn", "sonuc", "XP birikir", "Tur sonucu: +XP, ünvan kartı ve dolan çubuk."),
         ("6–9 sn", "kutlama", "Yeni ünvan", "Kutlama ekranı: yeni ünvan. Senaryo XP'yi eşiğin hemen altından başlatır."),
         ("9–12 sn", None, "Yeni Başlayan → Meraklı → Nota Avcısı → … → Efsane", "15 ünvanın gerçek adları alt alta kayar (Remotion)."),
         ("12–15 sn", "ana", "Her gün çalış, serin büyüsün", "Ana sayfa üstünde seri alevi ve XP; kapanış logosu."),
       ],
       metin="Çalıştıkça XP topla, serini büyüt, ünvanını yükselt. Yeni Başlayan'dan Efsane'ye 15 ünvan.",
       ses="Instagram'dan enerjik bir parça"),
  dict(id="oyun", ad="Arkadaşına meydan oku", ozellik="Oyunlar", kime="Öğrenci", sure="15 sn",
       durum="Kaydı alınacak", kanca="Arkadaşınla aynı soruları çöz",
       sahneler=[
         ("0–2 sn", None, "Arkadaşınla aynı soruları çöz", "Oyunlar ekranı: Günün meydan okuması, Arkadaşına meydan oku, Akor düellosu."),
         ("2–8 sn", "soru", "×2", "Meydan okuma turu, iki kat hızda (köşede küçük ×2 yazar)."),
         ("8–11 sn", None, "Kodu gönder", "Sonuç ve meydan okuma kodu."),
         ("11–13 sn", "akor", "Ya da aynı telefonda: Akor düellosu", "Ekran ikiye bölünmüş düello."),
         ("13–15 sn", None, "Solfado", "Kapanış logosu; küçük satır."),
       ],
       metin="Oyna, kodu arkadaşına gönder; o da aynı soruları çözsün. Kim daha hızlı?",
       ses="Instagram'dan yarışma havasında bir parça"),
  dict(id="ilerleme", ad="İlerlemeni gör", ozellik="İlerleme", kime="Öğrenci, veli", sure="12 sn",
       durum="Kaydı alınacak", kanca="Hangi notada zorlandığını gör",
       sahneler=[
         ("0–2 sn", None, "Hangi notada zorlandığını gör", "İlerleme sekmesi açılır."),
         ("2–6 sn", None, "Haftan", "Haftalık çubuklar ve günlük hedef."),
         ("6–9 sn", None, "Zorlandığın notalar", "Mini portelerde en çok karıştırılan notalar."),
         ("9–12 sn", None, "Konu konu doğruluk", "Konuların yüzdeleri; kapanış logosu."),
       ],
       metin="Hangi notada zorlandığını, haftanı ve konu konu doğruluğunu tek ekranda gör.",
       ses="Sakin bir parça"),
  dict(id="ogretmen", ad="Öğretmen kodu ve haftalık rapor", ozellik="Öğretmen kodu · haftalık rapor", kime="Öğretmen", sure="20 sn",
       durum="Kaydı alınacak", kanca="Öğrencin evde ne çalışacağını sen seç",
       sahneler=[
         ("0–3 sn", None, "Öğrencin evde ne çalışacağını sen seç", "Öğretmen kodu hazırlama: konu, nota, seviye, günlük hedef."),
         ("3–7 sn", None, "6 karakterlik kod", "Kod oluşur."),
         ("7–11 sn", None, "Öğrencin kodu girer", "Öğrenci tarafı: kod uygulandı, konular ayarlandı."),
         ("11–16 sn", None, "Haftalık rapor sana gelir", "İlerleme → paylaş simgesi → paylaşım menüsü, rapor metni."),
         ("16–20 sn", None, "Dersin yerini almaz, dersle birlikte", "Kapanış logosu; küçük satır."),
       ],
       metin="Konuları ve notaları sen seç, 6 karakterlik kodu öğrencine ver. Haftanın özeti paylaşım menüsüyle sana gelsin.",
       ses="Sakin bir parça, düşük ses"),
]
SONRA = [("Ritmi Tut", "Kayıt hazır", "\"Bu ritmi tutabilir misin?\" Ritim dinletilir (metronom ve vuruş sesi kurguda eklenir), sonra \"senin sıran\".", "ritim2"),
         ("Kolay hatırla (Öğren)", "Kaydı alınacak", "Ders ekranı; cümlenin heceleri tek tek renklenir, notalar porteye oturur.", None),
         ("Bu nota hangisi? · fa anahtarı", "Kayıt hazır", "2. reels'in fa anahtarı ve şıklı sürümü.", "fa")]

def scene(t, k, yazi, not_):
    src = img(k) if k else None
    vis = f'<img src="{src}" alt="">' if src else '<div class="ph">Ekran kaydı<br>alınacak</div>'
    ov = f'<div class="ov">{html.escape(yazi)}</div>' if yazi else ""
    return f'<figure class="sc"><div class="ph-wrap">{vis}{ov}</div><figcaption><b>{t}</b><span>{html.escape(not_)}</span></figcaption></figure>'

def reel(i, r):
    sc = "".join(scene(*s) for s in r["sahneler"])
    cls = "ok" if r["durum"] == "Kayıt hazır" else "todo"
    return f'''<section class="reel" id="{r["id"]}">
<header><div class="num">{i}</div><div><h2>{html.escape(r["ad"])}</h2>
<p class="meta"><span>{r["ozellik"]}</span><span>{r["kime"]}</span><span>{r["sure"]}</span><span class="st {cls}">{r["durum"]}</span></p></div></header>
<p class="hook"><span>Kanca (ilk 2 sn)</span>{html.escape(r["kanca"])}</p>
<div class="row">{sc}</div>
<dl><dt>Gönderi metni</dt><dd>{html.escape(r["metin"])}</dd><dt>Ses</dt><dd>{html.escape(r["ses"])}</dd></dl>
</section>'''

later = "".join(f'<li>{("<img src=\"%s\" alt=\"\">" % img(k)) if k else ""}<div><b>{html.escape(a)}</b> <span class="st {"ok" if d=="Kayıt hazır" else "todo"}">{d}</span><p>{html.escape(t)}</p></div></li>' for a, d, t, k in SONRA)

page = f'''<title>Solfado Reels Storyboard</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;600;800&family=JetBrains+Mono:wght@500&display=swap">
<style>
/* Tek görünüm (koyu): uygulamanın kendi koyu teması. Reels'ler dikey sahne kartları olarak soldan sağa kayar. */
:root {{ --bg:#0B1222; --panel:#131C31; --line:#26324D; --text:#F1F5F9; --muted:#A3B0C6; --violet:#A78BFA; --amber:#FBBF24; --green:#4ADE80;
  --ui:"Outfit",system-ui,sans-serif; --mono:"JetBrains Mono",ui-monospace,monospace; color-scheme:dark }}
body {{ background:var(--bg); color:var(--text); font-family:var(--ui); font-size:16px; line-height:1.5;
  padding-left:max(16px,env(safe-area-inset-left,0px)); padding-right:max(16px,env(safe-area-inset-right,0px)); padding-block:28px 60px }}
main {{ max-width:1180px; margin:0 auto; display:flex; flex-direction:column; gap:44px }}
h1 {{ font-size:clamp(28px,5vw,40px); font-weight:800; letter-spacing:-.02em; margin:0; text-wrap:balance }}
h1 em {{ font-style:normal; color:var(--violet) }}
.intro p {{ color:var(--muted); max-width:68ch; margin:8px 0 0 }}
.rules {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:12px; margin-top:18px }}
.rules div {{ border:1px solid var(--line); border-radius:12px; padding:12px 14px; color:var(--muted); font-size:14px }}
.rules b {{ color:var(--text); display:block; font-size:15px }}
.reel header {{ display:flex; gap:14px; align-items:flex-start }}
.num {{ font-family:var(--mono); color:var(--violet); font-size:20px; padding-top:4px }}
h2 {{ margin:0; font-size:26px; font-weight:800; letter-spacing:-.01em }}
.meta {{ display:flex; flex-wrap:wrap; gap:6px 14px; margin:4px 0 0; color:var(--muted); font-size:14px }}
.st {{ font-weight:600 }} .st.ok {{ color:var(--green) }} .st.todo {{ color:var(--amber) }}
.hook {{ margin:14px 0 12px; font-size:20px; font-weight:600 }}
.hook span {{ display:block; font-size:12px; letter-spacing:.08em; text-transform:uppercase; color:var(--muted); font-weight:600 }}
.row {{ display:flex; gap:12px; overflow-x:auto; padding-bottom:10px; scroll-snap-type:x mandatory }}
.sc {{ margin:0; flex:0 0 172px; scroll-snap-align:start; display:flex; flex-direction:column; gap:8px; min-width:0 }}
.ph-wrap {{ position:relative; aspect-ratio:9/16; border-radius:14px; overflow:hidden; background:var(--panel); border:1px solid var(--line) }}
.ph-wrap img {{ width:100%; height:100%; object-fit:cover; object-position:top; display:block }}
.ph {{ height:100%; display:flex; align-items:center; justify-content:center; text-align:center; color:var(--muted); font-size:13px }}
.ov {{ position:absolute; left:8px; right:8px; top:10px; background:rgba(11,18,34,.86); border-radius:8px; padding:6px 8px;
  font-size:13px; font-weight:800; line-height:1.25; text-align:center }}
figcaption {{ font-size:13px; color:var(--muted) }} figcaption b {{ display:block; color:var(--text); font-family:var(--mono); font-size:12px; font-weight:500 }}
dl {{ display:grid; grid-template-columns:max-content 1fr; gap:4px 14px; margin:12px 0 0; font-size:15px }}
dt {{ color:var(--muted) }} dd {{ margin:0; min-width:0 }}
.later ul {{ list-style:none; padding:0; margin:12px 0 0; display:grid; gap:12px }}
.later li {{ display:flex; gap:12px; align-items:flex-start; border:1px solid var(--line); border-radius:12px; padding:10px }}
.later img {{ width:64px; border-radius:8px }} .later p {{ margin:2px 0 0; color:var(--muted); font-size:14px }}
.ask {{ border:1px solid var(--violet); border-radius:14px; padding:16px 18px }}
.ask h2 {{ font-size:20px }} .ask ol {{ margin:8px 0 0; padding-left:20px; color:var(--muted) }}
</style>
<main>
<div class="intro"><h1>Solfado Reels <em>storyboard</em></h1>
<p>Altı Reels'in sahne sahne planı. Karelerin hepsi uygulamanın gerçek simülatör kaydından; "Ekran kaydı alınacak" yazan sahneler onaydan sonra kaydedilir. Kartlar sağa kaydırılır.</p>
<div class="rules">
<div><b>Gerçek ekran</b>Uydurma arayüz, stok ya da yapay zekâ görseli yok.</div>
<div><b>Tek mesaj</b>Her sahnede tek kısa yazı; emoji en fazla 1–2.</div>
<div><b>Ücretsiz · reklamsız</b>Yalnız kapanışta, logonun altında küçük ve ikincil renkte.</div>
<div><b>Uydurma yok</b>Yorum, kullanıcı sayısı ya da başarı oranı yazılmaz.</div>
</div></div>
{"".join(reel(i+1, r) for i, r in enumerate(REELS))}
<section class="later"><h2>Sonraki üç Reels</h2><ul>{later}</ul></section>
<section class="ask"><h2>Senden beklediğim</h2><ol>
<li>Hangi Reels'ler kalsın, sıraları nasıl olsun?</li>
<li>Kanca ve gönderi metinlerinde değiştirmek istediğin var mı?</li>
<li>Onayladığın Reels'lerin eksik kayıtlarını alıp ilk iki videoyu üretirim.</li></ol></section>
</main>'''
out.write_text(page)
print(out, len(page)//1024, "KB")
