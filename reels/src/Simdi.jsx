// "Şimdi App Store'da" seti: Ceren'in seçtiği iki tek kareden (Ozet A "Müzik teorisi, cebinde." ve Ozet C "Solfado'da
// neler var?") kaydırmalı gönderi (8 kare, 1080×1350), hikâye (1080×1920) ve Reels (14 sn, 120 BPM). Ekranlar
// uygulamanın gerçek görüntüleri ve kaydı (public/lansman). Müzik ses/simdi.py. Storyboard: 6 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Solfie, Telefon, Konfeti, Yer, ReelsKapanis } from "./Lansman.jsx"
import { Marka, Magaza, OGELER } from "./Ozet.jsx"
import { yay, nabiz, VURUS } from "./Hafta.jsx"

/** iPad karesinde gösterilen ekran (ana sayfa görüntüsü gelene kadar İlerleme) */
const IPAD_EKRAN = "ipad-ilerleme"

/** iPad çerçevesi: gerçek iPad ekran görüntüsü (public/lansman/ipad-*.jpg, 1200 × 1565, durum çubuğu kırpılmış) */
const Tablet = ({ ekran, w, x, y, don = 0 }) => {
  const pad = w * 0.028
  return (
    <div style={{ position: "absolute", left: x, top: y, width: w, padding: pad, borderRadius: w * 0.06, background: "#0F172A", transform: `rotate(${don}deg)`, transformOrigin: "center top", boxShadow: "0 50px 90px rgba(46,16,101,.30), 0 0 0 3px rgba(124,58,237,.35)" }}>
      <div style={{ width: w - 2 * pad, height: (w - 2 * pad) * (1565 / 1200), borderRadius: w * 0.035, overflow: "hidden", background: "#080F1E" }}>
        <Img src={staticFile(`lansman/${ekran}.jpg`)} style={{ width: "100%", display: "block" }} />
      </div>
    </div>
  )
}

/** "Neler var" haritası: ortada ana sayfa, iki yanda üçer özellik. `gor(i)` her özelliğin görünürlüğü (0–1). */
const Harita = ({ pw, py, satir, ara, gor = () => 1, telefonKay = 0, kw = 280, bosluk = 30 }) => {
  const px = 540 - pw / 2
  return (
    <>
      <Telefon ekran="ana" w={pw} x={px} y={py + telefonKay} />
      {OGELER.map(([b, a], i) => {
        const sag = i >= 3
        const g = gor(i)
        return (
          <div
            key={b}
            style={{
              position: "absolute", top: satir + (i % 3) * ara, width: kw, opacity: Math.min(1, g * 1.5),
              transform: `translateX(${(1 - g) * (sag ? 60 : -60)}px)`, ...(sag ? { left: px + pw + bosluk } : { left: px - bosluk - kw, textAlign: "right" }),
            }}
          >
            <div style={yaz(42, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 })}>{b}</div>
            <div style={{ ...govde(30), marginTop: 10 }}>{a}</div>
            <div style={{ position: "absolute", top: 18, [sag ? "left" : "right"]: -40, width: 16, height: 16, borderRadius: 99, background: M.mor400 }} />
          </div>
        )
      })}
    </>
  )
}

const Baslik = ({ top, size = 116, width = 560, children }) => <div style={{ position: "absolute", left: 66, width, top, ...yaz(size) }}>{children}</div>
const Cebinde = () => (
  <>
    Müzik teorisi, <span style={{ color: M.mor400 }}>cebinde.</span>
  </>
)
const NelerVar = () => (
  <>
    Solfado'da <span style={{ color: M.mor400 }}>neler var?</span>
  </>
)

// MARK: Kaydırmalı gönderi (1080×1350, 7 kare)

/** Özellik kareleri: üstte boydan boya cümle ve satır, altta kadrajdan taşan büyük telefon */
const DETAY = [
  { kelime: "Çalış.", satir: "Konuyu kartlarla öğren, kolay hatırla.", ekran: "calis" },
  { kelime: "İlerlemeni gör.", satir: "Serin, haftan ve her konuda doğruluğun.", ekran: "ilerleme" },
  { kelime: "İstersen öğretmenin kod versin.", satir: "Ne çalışacağını o seçer; haftanın özeti tek dokunuşla ona gider.", ekran: "kod" },
  { kelime: "Oyun oyna.", satir: "Ritmi tut, akorları bul. Kodu arkadaşına gönder, aynı soruları o da çözsün.", ekran: "oyun" },
]
const boyut = (k) => (k.length > 20 ? 84 : k.length > 12 ? 100 : 116)
export const SIMDI_KARE = 4 + DETAY.length

export const SimdiKaydir = ({ no = 1 }) => {
  let icerik
  if (no === 1) {
    icerik = (
      <>
        <Marka />
        <Baslik top={230} size={128} width={560}>
          <Cebinde />
        </Baslik>
        <div style={{ position: "absolute", left: 70, width: 440, top: 860, ...govde(42) }}>Nota, ritim, kulak, akor: her gün birkaç soru. Öğretmeninle birlikte.</div>
        <Magaza y={1170} takip={false} />
        <div style={{ position: "absolute", left: 520, top: 1192, ...mono(28) }}>KAYDIR →</div>
        <Telefon ekran="pratik" w={460} x={640} y={210} don={6} />
      </>
    )
  } else if (no === 2) {
    icerik = (
      <>
        <div style={{ position: "absolute", left: 0, right: 0, top: 70, textAlign: "center", ...yaz(84) }}>
          <NelerVar />
        </div>
        <div style={{ position: "absolute", left: 0, right: 0, top: 175, textAlign: "center", ...govde(36) }}>Piyano öğrencileri için müzik teorisi pratiği</div>
        <Harita pw={380} py={270} satir={330} ara={250} />
      </>
    )
  } else if (no < SIMDI_KARE - 1) {
    const d = DETAY[no - 3]
    const uzun = d.kelime.length > 20
    icerik = (
      <>
        <Marka />
        <Baslik top={200} size={uzun ? 92 : 112} width={940}>
          {d.kelime}
        </Baslik>
        <div style={{ position: "absolute", left: 70, right: 70, top: uzun ? 420 : 340, ...govde(40) }}>{d.satir}</div>
        {/* Telefon büyük, ortada; alttan kadrajdan taşar (ekranın üst kısmı görünür) */}
        <Telefon ekran={d.ekran} w={560} x={260} y={uzun ? 560 : 500} don={no % 2 ? 3 : -3} />
      </>
    )
  } else if (no === SIMDI_KARE - 1) {
    icerik = (
      <>
        <Marka />
        <Baslik top={200} size={112} width={940}>
          iPhone ve iPad'de.
        </Baslik>
        <div style={{ position: "absolute", left: 70, right: 70, top: 340, ...govde(40) }}>Telefonda da tablette de aynı Solfado.</div>
        {/* İki cihaz eşit ağırlıkta: yan yana, aynı yükseklikte, alt kenarları hizalı */}
        <Tablet ekran={IPAD_EKRAN} w={560} x={70} y={490} />
        <Telefon ekran="ana" w={350} x={660} y={512} />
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
    <div style={{ position: "absolute", left: 70, right: 60, top: 520, ...govde(40) }}>Nota, ritim, kulak, akor: her gün birkaç soru.</div>
    <Harita pw={440} py={630} satir={700} ara={280} kw={270} bosluk={20} />
    <Magaza x={355} y={1565} takip={false} />
    <Yer top={1690} h={120} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
  </Kabuk>
)

// MARK: Reels (1080×1920, 14 sn)

export const S1 = 8 * VURUS
export const S2 = 12 * VURUS
export const S3 = 8 * VURUS
export const SIMDI_SURE = S1 + S2 + S3

const Cep = () => {
  const f = useCurrentFrame()
  const a = yay(f, 6, 12)
  const b = yay(f, 15, 12)
  const t = yay(f, 22, 14)
  return (
    <AbsoluteFill>
      <div style={{ opacity: interpolate(f, [0, 5], [0, 1], cl) }}>
        <Marka x={70} y={130} />
      </div>
      <div style={{ position: "absolute", left: 66, top: 300, ...yaz(150), transform: `translateY(${(1 - a) * 70}px)`, opacity: Math.min(1, a * 1.5) }}>Müzik teorisi,</div>
      <div style={{ position: "absolute", left: 66, top: 450, ...yaz(150, M.mor400), transform: `translateY(${(1 - b) * 70}px) scale(${1 + 0.04 * nabiz(Math.max(0, f - 15))})`, transformOrigin: "left center", opacity: Math.min(1, b * 1.5) }}>cebinde.</div>
      <div style={{ position: "absolute", left: 70, right: 60, top: 640, ...govde(48), opacity: interpolate(f, [26, 34], [0, 1], cl) }}>Nota, ritim, kulak, akor: her gün birkaç soru.</div>
      <Telefon ekran="pratik" video="pratik.mp4" w={600} x={240} y={800 + (1 - t) * 1100} don={-4} yakin={interpolate(f, [30, S1], [0, 0.04], cl)} />
    </AbsoluteFill>
  )
}

const Neler = () => {
  const f = useCurrentFrame()
  const k = yay(f, 0, 13)
  const t = yay(f, 4, 14)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 0, right: 0, top: 210, textAlign: "center", ...yaz(96), transform: `scale(${0.9 + 0.1 * k})`, opacity: Math.min(1, k * 1.5) }}>
        <NelerVar />
      </div>
      <div style={{ position: "absolute", left: 0, right: 0, top: 340, textAlign: "center", ...govde(40), opacity: interpolate(f, [8, 14], [0, 1], cl) }}>Piyano öğrencileri için müzik teorisi pratiği</div>
      <Harita pw={440} py={500} satir={590} ara={300} kw={270} bosluk={20} telefonKay={(1 - t) * 1200} gor={(i) => yay(f, 20 + i * VURUS, 13)} />
    </AbsoluteFill>
  )
}

export const SimdiReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={S1}>
      <Cep />
    </Sequence>
    <Sequence from={S1} durationInFrames={S2}>
      <Neler />
    </Sequence>
    <Sequence from={S1 + S2}>
      <ReelsKapanis />
    </Sequence>
    {ses && <Audio src={staticFile("lansman/simdi.wav")} />}
  </Kabuk>
)
