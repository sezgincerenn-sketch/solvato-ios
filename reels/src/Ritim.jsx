// "Ritimle oku" serisi (Reels, 1080×1920, açık tema, iki haftada bir Pazartesi): şehir adlarıyla ritim (Ceren'in
// eşleşmesi, README "Ritimle oku"). #1: Van (dörtlük) ve Tatvan (2 sekizlik); her kelime bir ölçü çalınır, sonra ikisi
// bir arada iki kez. 100 BPM, vuruş 18 kare; ses ses/ritim.py, zamanlar aynı. Logo yalnız kapanışta, her karede sağ
// üstte @solfado.app; kapakta logo yok. 13 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Imza } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif, yay } from "./Hafta.jsx"

export const RITIM_V = 18
const GIRIS = 75
const KAPANIS = 120
/** Ölçü: vuruş başına "d" (dörtlük, 1 hece) ya da "s" (2 sekizlik, 2 hece) */
const SAHNELER = [
  { vurus: 6, olcu: ["d", "d", "d", "d"], hece: ["Van", "Van", "Van", "Van"], kelime: "Van.", alt: "1 dörtlük = 1 vuruş", satir: "Bir hece, bir vuruş." },
  { vurus: 6, olcu: ["s", "s", "s", "s"], hece: ["Tat-", "van", "Tat-", "van", "Tat-", "van", "Tat-", "van"], kelime: "Tatvan.", alt: "2 sekizlik = 1 vuruş", satir: "İki hece, bir vuruşta." },
  { vurus: 10, olcu: ["d", "s", "d", "s"], hece: ["Van", "Tat-", "van", "Van", "Tat-", "van"], kelime: "İkisi bir arada.", alt: "Van, Tat-van, Van, Tat-van", satir: "Sen de oku. İki kez.", tekrar: 2 },
]
export const RITIM_SURE = GIRIS + SAHNELER.reduce((a, s) => a + s.vurus * RITIM_V, 0) + KAPANIS

/** Ölçünün olayları (vuruş cinsinden) */
const olaylar = (olcu) => olcu.flatMap((t, b) => (t === "d" ? [b] : [b, b + 0.5]))

/** Tek çizgili ritim satırı: notalar, kirişler, altta heceler; `aktif` çalan hecenin sırası */
export const Olcu = ({ x, y, w, olcu, hece, aktif = -1, sp = 40, dortDort = false }) => {
  const sol = dortDort ? 150 : 40
  const slot = (w - sol - 30) / 4
  const notalar = []
  olcu.forEach((t, b) => {
    if (t === "d") notalar.push({ nx: sol + b * slot + slot * 0.32 })
    else notalar.push({ nx: sol + b * slot + slot * 0.14, kiris: 1 }, { nx: sol + b * slot + slot * 0.64, kiris: 2 })
  })
  const cy = 300
  const bas = 1.18 * sp, sap = 3.4 * sp, kal = 0.11 * sp
  return (
    <div style={{ position: "absolute", left: x, top: y, width: w, height: 520 }}>
      <svg width={w} height={520} style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }}>
        <rect x={0} y={cy - 3} width={w} height={6} rx={3} fill={M.text} opacity=".8" />
        <rect x={w - 6} y={cy - 2 * sp} width={6} height={4 * sp} rx={3} fill={M.text} opacity=".8" />
        {dortDort && (
          <>
            <Glif ad="timeSig4" x={40} y={cy - sp} sp={sp} fill={M.text} />
            <Glif ad="timeSig4" x={40} y={cy + sp} sp={sp} fill={M.text} />
          </>
        )}
        {notalar.map((n, i) => {
          const renk = i === aktif ? M.amberYazi : M.text
          const sx = n.nx + bas - kal
          return (
            <g key={i}>
              <Glif ad="noteheadBlack" x={n.nx} y={cy} sp={sp} fill={renk} />
              <rect x={sx} y={cy - sap} width={kal} height={sap - 0.2 * sp} fill={renk} />
              {n.kiris === 1 && <rect x={sx} y={cy - sap} width={notalar[i + 1].nx - n.nx + kal} height={0.5 * sp} fill={M.text} />}
            </g>
          )
        })}
      </svg>
      {notalar.map((n, i) => (
        <div key={i} style={{ position: "absolute", left: n.nx + bas / 2, top: cy + 70, transform: `translateX(-50%) scale(${i === aktif ? 1.15 : 1})`, ...yaz(hece.length > 6 ? 44 : 54, i === aktif ? M.amberYazi : M.ikincil, { letterSpacing: "-0.01em" }) }}>
          {hece[i]}
        </div>
      ))}
    </div>
  )
}

const Ust = () => (
  <>
    <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>RİTİMLE OKU · #1</div>
    <Imza />
  </>
)
const Kart = ({ top, children }) => <div style={{ position: "absolute", left: 50, right: 50, top, height: 520, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>{children}</div>

const Giris = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 50}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 520, ...yaz(150), ...g(2) }}>Şehir adlarıyla</div>
      <div style={{ position: "absolute", left: 64, top: 680, ...yaz(150, M.mor400), ...g(14) }}>ritim oku.</div>
      <div style={{ position: "absolute", left: 70, top: 900, right: 80, ...govde(60), ...g(28) }}>Bugün: Van ve Tatvan.</div>
    </AbsoluteFill>
  )
}

const Sahne = ({ s }) => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 40}px)` })
  const V = RITIM_V
  const vur = f / V
  const ev = olaylar(s.olcu)
  const cal = vur - 2 // çalma 2 hazırlık vuruşundan sonra
  const tur = Math.floor(cal / 4)
  const icinde = cal - tur * 4
  let aktif = -1
  if (cal >= 0) ev.forEach((b, i) => { if (icinde >= b && icinde < b + 0.45) aktif = i })
  const hazir = vur < 2
  const nabiz = Math.exp(-((f % V) / V) * 4)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 380, ...yaz(s.tekrar ? 120 : 190), ...g(0) }}>{s.kelime}</div>
      <div style={{ position: "absolute", left: 70, top: s.tekrar ? 540 : 600, ...govde(52, M.mor600), ...g(6) }}>{s.alt}</div>
      <Kart top={760}>
        <Olcu x={30} y={0} w={920} olcu={s.olcu} hece={s.hece} aktif={aktif} dortDort={!!s.tekrar} />
      </Kart>
      {/* Hazırlık sayımı, sonra vuruş noktaları */}
      <div style={{ position: "absolute", left: 0, right: 0, top: 1340, display: "flex", justifyContent: "center", gap: 46 }}>
        {hazir
          ? [1, 2].map((n) => <div key={n} style={{ ...yaz(110, Math.floor(vur) + 1 >= n ? M.mor600 : "rgba(124,58,237,.2)"), transform: `scale(${Math.floor(vur) + 1 === n ? 1 + 0.2 * nabiz : 1})` }}>{n}</div>)
          : [0, 1, 2, 3].map((b) => {
              const on = Math.floor(icinde) === b
              return <div key={b} style={{ width: 54, height: 54, borderRadius: 27, marginTop: 28, background: on ? M.amber : "rgba(124,58,237,.18)", transform: `scale(${on ? 1 + 0.35 * nabiz : 1})` }} />
            })}
      </div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 1500, textAlign: "center", ...govde(48), opacity: interpolate(f, [2 * V, 2 * V + 10], [0, 1], cl) }}>
        {s.tekrar && tur >= 1 ? "Bir daha!" : s.satir}
      </div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 420, ...yaz(140), transform: `scale(${yay(f, 0)})`, transformOrigin: "left center" }}>
        Ritim pratiği
        <br />
        <span style={{ color: M.mor400 }}>Solfado'da.</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 780, right: 90, ...govde(52), opacity: o(12) }}>Takip et: sırada Ankara, Karaman ve Gelibolu.</div>
      <Logo x={70} y={1060} boy={130} s={yay(f, 30)} />
      <Ad x={220} y={1070} size={110} />
      <div style={{ opacity: o(40) }}>
        <Magaza y={1260} takip={false} />
      </div>
    </AbsoluteFill>
  )
}

export const RitimReels = ({ ses = true }) => {
  let t = GIRIS
  return (
    <Kabuk>
      <Sequence durationInFrames={GIRIS}>
        <Giris />
      </Sequence>
      {SAHNELER.map((s, i) => {
        const from = t
        t += s.vurus * RITIM_V
        return (
          <Sequence key={i} from={from} durationInFrames={s.vurus * RITIM_V}>
            <Sahne s={s} />
          </Sequence>
        )
      })}
      <Sequence from={t}>
        <Kapanis />
      </Sequence>
      <Ust />
      {ses && <Audio src={staticFile("ritim/ritim-1.wav")} />}
    </Kabuk>
  )
}

/** Kapak (ızgarada görünen kare): logo yok, önemli her şey ortadaki 3:4 alanda (y 240–1680) */
export const RitimKapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 64, top: 330, ...yaz(150) }}>
      Ritimle
      <br />
      <span style={{ color: M.mor400 }}>oku.</span>
    </div>
    <div style={{ position: "absolute", left: 70, top: 680, ...govde(60) }}>Van ve Tatvan.</div>
    <Kart top={820}>
      <Olcu x={30} y={0} w={920} olcu={["d", "s", "d", "s"]} hece={["Van", "Tat-", "van", "Van", "Tat-", "van"]} dortDort />
    </Kart>
    <div style={{ position: "absolute", left: 70, top: 1420, ...mono(30) }}>RİTİMLE OKU · #1</div>
  </Kabuk>
)
