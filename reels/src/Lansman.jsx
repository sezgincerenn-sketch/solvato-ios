// App Store lansmanı: "App Store'dayız!" coşkusuyla üç paylaşım, ön planda özellikler. Hikâye (tek kare, 1080×1920;
// Instagram bağlantı çıkartması üstüne eklenir), kaydırmalı gönderi (8 kare, 1080×1350) ve Reels (24 sn,
// 120 BPM). Her özellik büyük cümle + tek satır + telefonda uygulamanın gerçek ekranı (ekran testlerinin görüntüleri ve
// Reels kaydı, public/lansman; durum çubuğu kırpılır). Uydurma arayüz yok. Marka: açık tema, mor palet, amber tek vurgu, Outfit + JetBrains Mono; konfeti yalnız marka
// renklerinde. Solfie yalnız açılış ve kapanışta. Storyboard v4: 3 Aralık (gerçek ekranlarla).
import React from "react"
import { AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { logoMark, solfie } from "../../scripts/reels/marka.mjs"
import { TEMA, fonts, yay, nabiz, VURUS } from "./Hafta.jsx"

export const M = TEMA.acik
export const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
export const yaz = (size, renk = M.text, extra = {}) => ({ fontFamily: "Outfit", fontWeight: 800, fontSize: size, lineHeight: 0.98, letterSpacing: "-0.035em", color: renk, ...extra })
export const mono = (size, renk = M.etiket) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.16em", color: renk })
export const govde = (size, renk = M.ikincil) => ({ fontFamily: "Outfit", fontWeight: 600, fontSize: size, lineHeight: 1.25, color: renk })

// MARK: Ortak parçalar

const Zemin = () => <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />

export const Kabuk = ({ children }) => (
  <AbsoluteFill style={{ background: M.bgDeep }}>
    <style>{fonts}</style>
    <Zemin />
    {children}
  </AbsoluteFill>
)

/** Hesap imzası: Reels ve kaydırmalı gönderilerde her karede sağ üstte (paylaşılınca, TikTok'a gidince kaynak belli
 *  olsun; Ceren, 11 Aralık). Story'lerde yok: Instagram hesap adını zaten üstte gösteriyor. */
export const Imza = ({ top = 222, right = 70 }) => <div style={{ position: "absolute", right, top, ...mono(28) }}>@solfado.app</div>
export const Logo = ({ x, y, boy = 150, s = 1 }) => <div style={{ position: "absolute", left: x, top: y, transform: `scale(${s})`, transformOrigin: "left center" }} dangerouslySetInnerHTML={{ __html: logoMark(boy) }} />
export const Solfie = ({ x, y, boy = 360, poz = "cheer", style }) => <div style={{ position: "absolute", left: x, top: y, ...style }} dangerouslySetInnerHTML={{ __html: solfie(boy, poz) }} />
export const Ad = ({ x, y, size }) => (
  <div style={{ position: "absolute", left: x, top: y, ...yaz(size) }}>
    Solf<span style={{ color: M.mor400 }}>ado</span>
  </div>
)

/** Hap: yuvarlak etiket; `vurgu` amber */
const Hap = ({ children, vurgu = false, size = 52, s = 1, soluk = false, style }) => (
  <div
    style={{
      display: "inline-flex", alignItems: "center", justifyContent: "center", padding: `${size * 0.38}px ${size * 0.72}px`, borderRadius: 999,
      background: vurgu ? M.amber : M.hap, border: `${Math.max(3, size / 12)}px solid ${vurgu ? M.amber : M.mor600}`, transform: `scale(${s})`,
      fontFamily: "Outfit", fontWeight: 700, fontSize: size, color: vurgu ? "#0F172A" : M.text, whiteSpace: "nowrap", opacity: soluk ? 0.35 : 1, ...style,
    }}
  >
    {children}
  </div>
)

/** Storyboard'da Instagram çıkartmalarının yeri (son çıktıda yok) */
export const Yer = ({ top, h, yazi, goster }) =>
  goster ? (
    <div style={{ position: "absolute", left: 140, right: 140, top, height: h, borderRadius: 40, border: `5px dashed ${M.mor400}`, display: "flex", alignItems: "center", justifyContent: "center", textAlign: "center", padding: 30, ...mono(30, M.etiket), letterSpacing: "0.06em", lineHeight: 1.4 }}>
      {yazi}
    </div>
  ) : null

/** Konfeti: marka renklerinde yuvarlak ve şerit parçalar; `an` karesinde (x, y)'den patlar, yerçekimiyle düşer, `bitis` sn'de söner */
export const RENK = ["#8B5CF6", "#7C3AED", "#FBBF24", "#C4B5FD", "#F59E0B", "#A78BFA"]
export const rastgele = (i, k) => {
  const x = Math.sin(i * 127.1 + k * 311.7) * 43758.5453
  return x - Math.floor(x)
}
export const Konfeti = ({ f, an = 0, x = 540, y = 700, n = 70, guc = 1, bitis = 2.8, W = 1080, H = 1920 }) => {
  const t = (f - an) / 30
  if (t < 0) return null
  return (
    <svg width={W} height={H} style={{ position: "absolute", inset: 0, pointerEvents: "none" }}>
      {[...Array(n)].map((_, i) => {
        const a = -Math.PI / 2 + (rastgele(i, 1) - 0.5) * 2.6
        const v = (900 + 900 * rastgele(i, 2)) * guc
        const px = x + Math.cos(a) * v * t * Math.exp(-t * 0.8)
        const py = y + Math.sin(a) * v * t * Math.exp(-t * 0.8) + 700 * t * t
        const don = (rastgele(i, 3) - 0.5) * 900 * t
        const r = 10 + 12 * rastgele(i, 4)
        const o = interpolate(t, [0, 0.05, bitis - 0.6, bitis], [0, 1, 1, 0], cl)
        const renk = RENK[i % RENK.length]
        return (
          <g key={i} transform={`translate(${px} ${py}) rotate(${don})`} opacity={o}>
            {i % 3 === 0 ? <circle r={r * 0.7} fill={renk} /> : <rect x={-r} y={-r * 0.35} width={r * 2} height={r * 0.7} rx={r * 0.3} fill={renk} />}
          </g>
        )
      })}
    </svg>
  )
}

// MARK: Telefon (gerçek ekran görüntüsü ya da kayıt)

/** Ekran oranı: görüntüler 900 × 1861 (durum çubuğu kırpılmış) */
export const ORAN = 1861 / 900

/** Telefon: koyu çerçeve, yuvarlak ekran; içinde gerçek ekran (`ekran` görüntü adı, `video` ya da `children`). `yakin` hafif yakınlaşma, `kay` ekranı yukarı kaydırır (900 genişlikteki görüntüde px). */
export const Telefon = ({ ekran, video, w, x, y, don = 0, s = 1, yakin = 0, kay = 0, golge = true, children }) => {
  const pad = w * 0.035
  return (
    <div
      style={{
        position: "absolute", left: x, top: y, width: w, padding: pad, borderRadius: w * 0.14, background: "#0F172A",
        transform: `rotate(${don}deg) scale(${s})`, transformOrigin: "center top",
        boxShadow: golge ? "0 50px 90px rgba(46,16,101,.30), 0 0 0 3px rgba(124,58,237,.35)" : "none",
      }}
    >
      <div style={{ width: w - 2 * pad, height: (w - 2 * pad) * ORAN, borderRadius: w * 0.105, overflow: "hidden", background: "#080F1E" }}>
        {children ? (
          <div style={{ position: "relative", width: "100%", height: "100%" }}>{children}</div>
        ) : video ? (
          <OffthreadVideo src={staticFile(`lansman/${video}`)} muted style={{ width: "100%", height: "100%", objectFit: "cover" }} />
        ) : (
          <Img src={staticFile(`lansman/${ekran}.jpg`)} style={{ width: "100%", display: "block", marginTop: (-kay * (w - 2 * pad)) / 900, transform: `scale(${1 + yakin})`, transformOrigin: "50% 20%" }} />
        )}
      </div>
    </div>
  )
}

/** Altı özellik: Reels ve kaydırmalı gönderi aynı sırayı, metni ve ekranı kullanır */
export const OZELLIKLER = [
  { ad: "PRATİK", kelime: "Pratik yap.", satir: "Her gün birkaç soru: nota, ritim, kulak, akor.", ekran: "pratik", video: "pratik.mp4" },
  { ad: "ÇALIŞ", kelime: "Çalış.", satir: "Konuyu kartlarla öğren, kolay hatırla.", ekran: "calis" },
  { ad: "İLERLEME", kelime: "İlerlemeni gör.", satir: "Serin, haftan ve her konuda doğruluğun.", ekran: "ilerleme" },
  { ad: "ÖĞRETMEN KODU", kelime: "İstersen öğretmenin kod versin.", satir: "Ne çalışacağını o seçer; kodu gir, pratiğe başla.", ekran: "kod" },
  { ad: "HAFTALIK RAPOR", kelime: "İstersen öğretmenine gönder.", satir: "Haftanın özeti tek dokunuşla öğretmeninde.", ekran: "rapor" },
  { ad: "OYUNLAR", kelime: "Oyun oyna.", satir: "Ritmi tut, akorları bul. Kodu arkadaşına gönder, aynı soruları o da çözsün.", ekran: "oyun" },
]
const boyut = (k, uzun, orta, kisa) => (k.length > 20 ? uzun : k.length > 12 ? orta : kisa)

// MARK: Hikâye (1080×1920, tek kare)

export const Hikaye = ({ yer = true }) => (
  <Kabuk>
    <Konfeti f={22} an={0} x={540} y={420} n={70} />
    <div style={{ position: "absolute", left: 80, top: 230, ...mono(32) }}>BUGÜN</div>
    <Logo x={80} y={290} boy={150} />
    <Solfie x={730} y={190} boy={260} />
    <div style={{ position: "absolute", left: 76, top: 470, ...yaz(160) }}>
      App Store'
      <br />
      <span style={{ color: M.mor400 }}>dayız!</span>
    </div>
    <div style={{ position: "absolute", left: 80, top: 800, ...mono(26, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    <Telefon ekran="ilerleme" w={290} x={95} y={930} don={-9} />
    <Telefon ekran="oyun" w={290} x={695} y={930} don={9} />
    <Telefon ekran="pratik" w={320} x={380} y={880} />
    <Yer top={1600} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
  </Kabuk>
)

// MARK: Kaydırmalı gönderi (1080×1350, sekiz kare)

export const Kaydir = ({ no = 1 }) => {
  let icerik
  if (no === 1) {
    icerik = (
      <>
        <Konfeti f={20} an={0} x={540} y={380} n={60} W={1080} H={1350} />
        <div style={{ position: "absolute", left: 70, top: 80, ...mono(30) }}>BUGÜN</div>
        <Logo x={70} y={150} boy={140} />
        <div style={{ position: "absolute", left: 66, top: 340, ...yaz(170) }}>
          App Store'
          <br />
          <span style={{ color: M.mor400 }}>dayız!</span>
        </div>
        <div style={{ position: "absolute", left: 70, width: 470, top: 740, ...govde(44) }}>Piyano öğrencileri için pratik. İçinde neler var?</div>
        <div style={{ position: "absolute", left: 70, bottom: 80, padding: "24px 44px", borderRadius: 999, background: M.mor600, ...yaz(48, "#FFFFFF", { letterSpacing: "-0.01em" }) }}>Kaydır →</div>
        <Telefon ekran="ana" w={300} x={560} y={760} don={-7} />
        <Telefon ekran="pratik" w={300} x={770} y={820} don={8} />
      </>
    )
  } else if (no <= 7) {
    const o = OZELLIKLER[no - 2]
    icerik = (
      <>
        <div style={{ position: "absolute", left: 70, top: 80, ...mono(28) }}>
          {no - 1}/6 · {o.ad}
        </div>
        <div style={{ position: "absolute", left: 66, width: 470, top: 190, display: "flex", flexDirection: "column", gap: 30 }}>
          <div style={yaz(boyut(o.kelime, 84, 96, 120))}>{o.kelime}</div>
          <div style={govde(40)}>{o.satir}</div>
        </div>
        <div style={{ position: "absolute", left: 70, bottom: 60, ...mono(30, M.etiket) }}>→</div>
        <Telefon ekran={o.ekran} w={460} x={600} y={150} don={no % 2 ? 5 : -5} />
      </>
    )
  } else {
    icerik = (
      <>
        <Konfeti f={24} an={0} x={760} y={300} n={60} W={1080} H={1350} />
        <Solfie x={640} y={80} boy={340} />
        <Logo x={70} y={360} boy={160} />
        <Ad x={66} y={560} size={190} />
        <div style={{ position: "absolute", left: 72, top: 770, ...yaz(76, M.text, { letterSpacing: "-0.02em" }) }}>
          Şimdi <span style={{ color: M.amberYazi }}>App Store'da.</span>
        </div>
        <div style={{ position: "absolute", left: 72, right: 70, top: 880, ...govde(46) }}>
          Pratik yap, çalış, ilerlemeni gör; öğretmeninle birlikte. İndir, ilk sorunu çöz.
        </div>
        <div style={{ position: "absolute", left: 72, bottom: 70, ...mono(24, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
      </>
    )
  }
  return <Kabuk>{icerik}</Kabuk>
}

// MARK: Reels (1080×1920, 24 sn)

export const ACILIS = 4 * VURUS
export const OZELLIK = 6 * VURUS
export const LANSMAN_KAPANIS = 8 * VURUS
export const LANSMAN_SURE = ACILIS + OZELLIKLER.length * OZELLIK + LANSMAN_KAPANIS

const Acilis = () => {
  const f = useCurrentFrame()
  const a = yay(f, 6, 12)
  const b = yay(f, 15, 12)
  const t1 = yay(f, 24, 14)
  const t2 = yay(f, 30, 14)
  return (
    <AbsoluteFill>
      <Konfeti f={f} an={15} x={540} y={1300} n={90} />
      <div style={{ position: "absolute", left: 80, top: 130, ...mono(34), opacity: interpolate(f, [0, 4], [0, 1], cl) }}>BUGÜN</div>
      <Logo x={70} y={300} boy={190} s={yay(f, 0, 9)} />
      <div style={{ position: "absolute", left: 70, top: 560, ...yaz(200), transform: `translateY(${(1 - a) * 80}px)`, opacity: Math.min(1, a * 1.5) }}>App Store'</div>
      <div style={{ position: "absolute", left: 70, top: 760, ...yaz(200, M.mor400), transform: `translateY(${(1 - b) * 80}px) scale(${1 + 0.05 * nabiz(Math.max(0, f - 30))})`, transformOrigin: "left center", opacity: Math.min(1, b * 1.5) }}>dayız!</div>
      <Telefon ekran="ana" w={440} x={90} y={1080 + (1 - t1) * 900} don={-7} />
      <Telefon ekran="pratik" w={440} x={550} y={1140 + (1 - t2) * 900} don={7} />
    </AbsoluteFill>
  )
}

/** Özellik sahnesi: üstte etiket, büyük cümle ve tek satır; altta telefon yaylanarak çıkar, kadrajdan taşar */
const OzellikSahne = ({ o, i }) => {
  const f = useCurrentFrame()
  const k = yay(f, 0, 13)
  const t = yay(f, 4, 14)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, top: 130, ...mono(34) }}>
        {i + 1}/{OZELLIKLER.length} · {o.ad}
      </div>
      <div style={{ position: "absolute", left: 70, right: 60, top: 210, display: "flex", flexDirection: "column", gap: 26 }}>
        <div style={{ ...yaz(boyut(o.kelime, 104, 128, 170)), transform: `translateX(${(1 - k) * -120}px)`, opacity: Math.min(1, k * 1.5) }}>{o.kelime}</div>
        <div style={{ ...govde(48), opacity: interpolate(f, [6, 12], [0, 1], cl) }}>{o.satir}</div>
      </div>
      <Telefon ekran={o.ekran} video={o.video} w={600} x={240} y={boyut(o.kelime, 760, 680, 600) + (1 - t) * 1000} don={i % 2 ? 4 : -4} yakin={interpolate(f, [10, OZELLIK], [0, 0.05], cl)} />
    </AbsoluteFill>
  )
}

export const ReelsKapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  const zipla = f >= 15 ? -26 * nabiz(f) : 0
  return (
    <AbsoluteFill>
      {/* Solfie'nin yanından patlar, yazıların üstüne inmeden söner */}
      <Konfeti f={f} an={16} x={780} y={440} n={80} guc={0.75} bitis={1.1} />
      <Solfie x={600} y={240} boy={400} style={{ transform: `translateY(${zipla}px) scale(${yay(f, 2)})`, transformOrigin: "center bottom" }} />
      <Logo x={70} y={700} boy={200} s={yay(f, 6)} />
      <Ad x={70} y={930} size={230} />
      <div style={{ position: "absolute", left: 80, top: 1200, ...yaz(84, M.text, { letterSpacing: "-0.02em" }), opacity: o(16) }}>
        Şimdi <span style={{ color: M.amberYazi }}>App Store'da.</span>
      </div>
      <div style={{ position: "absolute", left: 80, top: 1320, ...govde(54), opacity: o(26) }}>İndir, ilk sorunu çöz.</div>
      <div style={{ position: "absolute", left: 80, top: 1430, ...mono(26, M.ikincil), opacity: o(36) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    </AbsoluteFill>
  )
}

export const LansmanReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={ACILIS}>
      <Acilis />
    </Sequence>
    {OZELLIKLER.map((o, i) => (
      <Sequence key={i} from={ACILIS + i * OZELLIK} durationInFrames={OZELLIK}>
        <OzellikSahne o={o} i={i} />
      </Sequence>
    ))}
    <Sequence from={ACILIS + OZELLIKLER.length * OZELLIK}>
      <ReelsKapanis />
    </Sequence>
    {ses && <Audio src={staticFile("lansman/ses.wav")} />}
  </Kabuk>
)
