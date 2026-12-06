// "Şimdi App Store'da" seti: Ceren'in seçtiği G düzeni (Ozet G: "Müzik teorisi, cebinde." + tikli altı özellik + ana
// sayfa) üzerine kaydırmalı gönderi (8 kare, 1080×1350), hikâye (1080×1920) ve Reels (10 sn, 120 BPM). Ekranlar
// uygulamanın gerçek görüntüleri (public/lansman). Müzik ses/simdi.py. 6 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Solfie, Telefon, Yer, RENK, rastgele, ReelsKapanis } from "./Lansman.jsx"
import { Marka, Magaza, ALTI } from "./Ozet.jsx"
import { yay, nabiz, VURUS } from "./Hafta.jsx"

/** Tikli altı özellik (G düzeni): başlık + kısa satır. `gor(i)` her satırın görünürlüğü (0–1). */
const Liste = ({ top, ara, w = 500, size = 42, alt = 28, gor = () => 1 }) =>
  ALTI.map((o, i) => {
    const g = gor(i)
    return (
      <div key={o.b} style={{ position: "absolute", left: 70, width: w, top: top + i * ara, display: "flex", gap: size * 0.52, opacity: Math.min(1, g * 1.5), transform: `translateX(${(1 - g) * -50}px)` }}>
        <div style={{ flex: "none", width: size * 1.05, height: size * 1.05, marginTop: 2, borderRadius: 99, background: M.mor600, display: "grid", placeItems: "center", transform: `scale(${0.6 + 0.4 * g})`, ...yaz(size * 0.62, "#FFFFFF", { letterSpacing: 0 }) }}>✓</div>
        <div>
          <div style={yaz(size, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 })}>{o.b}</div>
          <div style={{ ...govde(alt), marginTop: 6 }}>{o.k}</div>
        </div>
      </div>
    )
  })

const Baslik = ({ top, size = 116, width = 560, children }) => <div style={{ position: "absolute", left: 66, width, top, ...yaz(size) }}>{children}</div>
const Cebinde = () => (
  <>
    Müzik teorisi, <span style={{ color: M.mor400 }}>cebinde.</span>
  </>
)
// MARK: Kaydırmalı gönderi (1080×1350, 8 kare: G, altı özellik listedeki sırayla, kapanış)

/** Özellik kareleri: kapaktaki listeyle aynı sıra ve aynı adlar; tik + tam cümle, açıklama, altta kadrajdan taşan telefon */
const DETAY = [
  { ad: "Pratik yap.", satir: "Her gün birkaç soru çöz: nota, ritim, kulak, akor.", ekran: "pratik" },
  { ad: "Çalış.", satir: "Konuyu kartlarla öğren, kolay cümlelerle aklında tut.", ekran: "calis" },
  { ad: "İlerlemeni gör.", satir: "Serini, haftanı ve her konudaki doğruluğunu takip et.", ekran: "ilerleme" },
  { ad: "Öğretmeninden kod al.", satir: "Ne çalışacağını öğretmenin seçer; kodu gir, pratiğe başla.", ekran: "kod" },
  { ad: "Raporunu gönder.", satir: "Haftanın özetini tek dokunuşla öğretmenine gönder.", ekran: "rapor", kay: 420 },
  { ad: "Oyun oyna.", satir: "Ritmi tut, akorları bul. Kodu arkadaşına gönder, aynı soruları o da çözsün.", ekran: "oyun" },
]
export const SIMDI_KARE = 2 + DETAY.length

export const SimdiKaydir = ({ no = 1 }) => {
  let icerik
  if (no === 1) {
    icerik = (
      <>
        <Marka />
        <Baslik top={200} size={86} width={600}>
          <Cebinde />
        </Baslik>
        <Liste top={440} ara={112} />
        <Magaza y={1170} takip={false} />
        <div style={{ position: "absolute", left: 520, top: 1192, ...mono(28) }}>KAYDIR →</div>
        <Telefon ekran="ana" w={410} x={650} y={260} don={5} />
      </>
    )
  } else if (no < SIMDI_KARE) {
    const d = DETAY[no - 2]
    icerik = (
      <>
        <Marka />
        <div style={{ position: "absolute", left: 66, right: 60, top: 200, display: "flex", gap: 30 }}>
          <div style={{ flex: "none", width: 92, height: 92, marginTop: 4, borderRadius: 99, background: M.mor600, display: "grid", placeItems: "center", ...yaz(56, "#FFFFFF", { letterSpacing: 0 }) }}>✓</div>
          <div style={{ display: "flex", flexDirection: "column", gap: 22 }}>
            <div style={yaz(100)}>{d.ad}</div>
            <div style={govde(40)}>{d.satir}</div>
          </div>
        </div>
        {/* Telefon büyük, ortada; alttan kadrajdan taşar */}
        <Telefon ekran={d.ekran} w={540} x={270} y={d.ad.length > 17 ? 600 : 520} kay={d.kay || 0} don={no % 2 ? 3 : -3} />
      </>
    )
  } else {
    icerik = (
      <>
        <Solfie x={640} y={90} boy={340} />
        <Logo x={70} y={360} boy={160} />
        <Ad x={66} y={560} size={190} />
        <div style={{ position: "absolute", left: 72, right: 70, top: 800, ...govde(46) }}>Pratik yap, çalış, ilerlemeni gör; öğretmeninle birlikte. İndir, ilk sorunu çöz.</div>
        <Magaza y={1040} takip={false} />
        <div style={{ position: "absolute", left: 72, bottom: 70, ...mono(24, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
      </>
    )
  }
  return <Kabuk>{icerik}</Kabuk>
}

// MARK: Hikâye (1080×1920)

export const SimdiHikaye = ({ yer = true }) => (
  <Kabuk>
    <Marka x={70} y={110} />
    <Baslik top={250} size={124} width={960}>
      <Cebinde />
    </Baslik>
    <Liste top={620} ara={150} w={600} size={42} alt={30} />
    <Telefon ekran="ana" w={380} x={672} y={610} don={4} />
    <Magaza y={1560} takip={false} />
    <Yer top={1690} h={110} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
  </Kabuk>
)

// MARK: Coşkulu hikâye (1080×1920): az yazı, üç telefon, kadraja eşit yayılmış konfeti

/** Durağan konfeti: kadraj ızgaraya bölünür, her hücreye bir parça (hafif kaydırılmış); `bos` dikdörtgenlerine düşenler çizilmez */
const Serpinti = ({ W = 1080, H = 1920, adim = 120, bos = [] }) => {
  const parcalar = []
  let i = 0
  for (let y = 0; y < H; y += adim)
    for (let x = 0; x < W; x += adim) {
      i++
      const px = x + adim * (0.15 + 0.7 * rastgele(i, 1))
      const py = y + adim * (0.15 + 0.7 * rastgele(i, 2))
      if (bos.some(([x0, y0, x1, y1]) => px > x0 && px < x1 && py > y0 && py < y1)) continue
      const r = 9 + 9 * rastgele(i, 4)
      const renk = RENK[i % RENK.length]
      parcalar.push(
        <g key={i} transform={`translate(${px} ${py}) rotate(${(rastgele(i, 3) - 0.5) * 300})`}>
          {i % 3 === 0 ? <circle r={r * 0.7} fill={renk} /> : <rect x={-r} y={-r * 0.35} width={r * 2} height={r * 0.7} rx={r * 0.3} fill={renk} />}
        </g>,
      )
    }
  return (
    <svg width={W} height={H} style={{ position: "absolute", inset: 0 }}>
      {parcalar}
    </svg>
  )
}

export const SimdiCoskuHikaye = ({ yer = true }) => (
  <Kabuk>
    {/* Yazıların altı boş kalır (okunurluk) */}
    <Serpinti bos={[[50, 130, 200, 280], [50, 290, 1000, 660], [50, 660, 780, 800]]} />
    <Logo x={70} y={150} boy={110} />
    <div style={{ position: "absolute", left: 66, top: 300, ...yaz(176) }}>
      App Store'
      <br />
      <span style={{ color: M.mor400 }}>dayız!</span>
    </div>
    <div style={{ position: "absolute", left: 72, top: 670, ...govde(44) }}>Müzik teorisi, cebinde.</div>
    <div style={{ position: "absolute", left: 74, top: 740, ...mono(24, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    <Telefon ekran="ilerleme" w={360} x={20} y={900} don={-10} />
    <Telefon ekran="oyun" w={360} x={700} y={900} don={10} />
    <Telefon ekran="pratik" w={430} x={325} y={830} />
    <Yer top={1700} h={120} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
  </Kabuk>
)

// MARK: Reels (1080×1920, 10 sn)

export const S1 = 12 * VURUS
export const S2 = 8 * VURUS
export const SIMDI_SURE = S1 + S2
/** Özellik satırlarının belirdiği kareler (her vuruşta bir satır); müzik (ses/simdi.py) aynı zamanlarda */
export const SATIR_AN = (i) => 30 + i * VURUS

const Cebinde10 = () => {
  const f = useCurrentFrame()
  const a = yay(f, 4, 12)
  const b = yay(f, 12, 12)
  const t = yay(f, 18, 14)
  return (
    <AbsoluteFill>
      <div style={{ opacity: interpolate(f, [0, 5], [0, 1], cl) }}>
        <Marka x={70} y={110} />
      </div>
      <div style={{ position: "absolute", left: 66, top: 250, ...yaz(124), transform: `translateY(${(1 - a) * 60}px)`, opacity: Math.min(1, a * 1.5) }}>Müzik teorisi,</div>
      <div style={{ position: "absolute", left: 66, top: 372, ...yaz(124, M.mor400), transform: `translateY(${(1 - b) * 60}px) scale(${1 + 0.04 * nabiz(Math.max(0, f - 12))})`, transformOrigin: "left center", opacity: Math.min(1, b * 1.5) }}>cebinde.</div>
      <Telefon ekran="ana" w={380} x={672} y={610 + (1 - t) * 1300} don={4} />
      <div style={{ opacity: interpolate(f, [SATIR_AN(5) + 12, SATIR_AN(5) + 20], [0, 1], cl) }}>
        <Magaza y={1560} takip={false} />
      </div>
      <Liste top={620} ara={150} w={600} size={42} alt={30} gor={(i) => yay(f, SATIR_AN(i), 13)} />
    </AbsoluteFill>
  )
}

export const SimdiReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={S1}>
      <Cebinde10 />
    </Sequence>
    <Sequence from={S1}>
      <ReelsKapanis />
    </Sequence>
    {ses && <Audio src={staticFile("lansman/simdi.wav")} />}
  </Kabuk>
)
