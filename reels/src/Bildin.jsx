// "Kaç tane bildin?" serisi (Reels, 1080×1920, açık tema, her Cuma): açılış, 5 soru (her biri 3 sn bekler, cevap hemen
// arkasından), kapanış. Soru metni uygulamanın soru bankasıyla aynı ("Bu nota hangisi?"). Müzik ses/bildin.py; zamanlar
// aynı (120 BPM, vuruş 15 kare). Porte çizimi `NotaPorte` günlük Story'lerde de kullanılır. 10 Aralık; 11 Aralık: logo yalnız
// kapanışta, her karede sağ üstte @solfado.app, kapakta logo yok.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Imza } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif, yay, nabiz } from "./Hafta.jsx"

/** Beş çizgili porte ve tek nota. `basamak`: alt çizgiden yarım aralık sayısı (Sol anahtarında Mi4 = 0, Fa anahtarında Sol2 = 0) */
export const NotaPorte = ({ x, y, w = 880, sp = 60, anahtar = "sol", basamak = 2, renk = M.text, nx, dus = 1 }) => {
  const y0 = sp * 2.2
  const ny = y0 + 4 * sp - (basamak * sp) / 2
  const notaX = nx ?? w * 0.58
  const ek = []
  for (let b = -2; b >= basamak; b -= 2) ek.push(b)
  for (let b = 10; b <= basamak; b += 2) ek.push(b)
  return (
    <svg width={w} height={y0 * 2 + 4 * sp} style={{ position: "absolute", left: x, top: y, overflow: "visible" }}>
      {[...Array(5)].map((_, i) => <rect key={i} x="0" y={y0 + i * sp - sp * 0.06} width={w} height={sp * 0.12} rx={sp * 0.06} fill={M.text} opacity=".82" />)}
      <Glif ad={anahtar === "sol" ? "gClef" : "fClef"} x={sp * 0.5} y={y0 + (anahtar === "sol" ? 3 : 1) * sp} sp={sp} fill={M.text} />
      <g transform={`translate(0 ${(1 - dus) * -sp * 4})`} opacity={Math.min(1, dus * 2)}>
        {ek.map((b) => <rect key={b} x={notaX - sp * 0.45} y={y0 + 4 * sp - (b * sp) / 2 - sp * 0.06} width={sp * 2.3} height={sp * 0.12} rx={sp * 0.06} fill={M.text} />)}
        <Glif ad="noteheadWhole" x={notaX} y={ny} sp={sp} fill={renk} />
      </g>
    </svg>
  )
}

export const SORULAR = [
  { anahtar: "sol", basamak: 2, sik: ["Mi", "Sol", "La"], dogru: 1, ipucu: "Alttan ikinci çizgi" },
  { anahtar: "sol", basamak: 3, sik: ["Fa", "La", "Si"], dogru: 1, ipucu: "Alttan ikinci aralık" },
  { anahtar: "sol", basamak: -2, sik: ["Si", "Re", "Do"], dogru: 2, ipucu: "Portenin altında bir ek çizgi" },
  { anahtar: "fa", basamak: 6, sik: ["Fa", "La", "Re"], dogru: 0, ipucu: "Fa anahtarının iki noktası arası" },
  { anahtar: "sol", basamak: 10, sik: ["Sol", "Si", "La"], dogru: 2, ipucu: "Portenin üstünde bir ek çizgi" },
]

export const GIRIS = 60
export const SORU = 135
export const BEKLE = 9 // nota düşer
export const SAY = 90 // 3 sn geri sayım
export const KAPANIS = 105
export const BILDIN_SURE = GIRIS + SORULAR.length * SORU + KAPANIS

const Giris = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 50}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · #1</div>
      <div style={{ position: "absolute", left: 64, top: 560, ...yaz(170), ...g(2) }}>5 nota.</div>
      <div style={{ position: "absolute", left: 64, top: 740, ...yaz(170, M.mor400), ...g(17) }}>3 saniye.</div>
      <div style={{ position: "absolute", left: 70, top: 980, right: 80, ...govde(64), ...g(32) }}>Kaç tanesini bilirsin?</div>
    </AbsoluteFill>
  )
}

const Soru = ({ s, no }) => {
  const f = useCurrentFrame()
  const dus = yay(f, 0, 12)
  const kalan = Math.max(0, SAY - (f - BEKLE))
  const acik = f >= BEKLE + SAY
  const a = yay(f, BEKLE + SAY, 10)
  const sayi = Math.ceil(kalan / 30)
  const sn = (f - BEKLE) % 30
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · {no}/5</div>
      <div style={{ position: "absolute", left: 70, top: 400, ...mono(30, M.ikincil) }}>{s.anahtar === "sol" ? "SOL ANAHTARI" : "FA ANAHTARI"}</div>
      <div style={{ position: "absolute", left: 66, top: 450, ...yaz(104) }}>Bu nota hangisi?</div>
      <div style={{ position: "absolute", left: 50, right: 50, top: 640, height: 560, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>
        <NotaPorte x={60} y={40} w={840} sp={64} anahtar={s.anahtar} basamak={s.basamak} dus={dus} renk={acik ? M.amberYazi : M.text} />
      </div>
      {s.sik.map((t, i) => {
        const dogru = acik && i === s.dogru
        const soluk = acik && i !== s.dogru
        return (
          <div key={t} style={{ position: "absolute", top: 1250, left: 60 + i * 330, width: 300, height: 150, borderRadius: 40, display: "grid", placeItems: "center", background: dogru ? M.amber : M.hap, border: `4px solid ${dogru ? M.amber : "rgba(124,58,237,.25)"}`, opacity: soluk ? 0.4 : Math.min(1, yay(f, 4 + i * 3) * 1.5), transform: `scale(${dogru ? 1 + 0.08 * a : 0.9 + 0.1 * yay(f, 4 + i * 3)})`, ...yaz(72, M.text, { letterSpacing: "-0.01em" }) }}>
            {t}
            {dogru ? " ✓" : ""}
          </div>
        )
      })}
      {/* Geri sayım: sayı ve azalan çubuk; cevapta yerini ipucu alır */}
      {!acik && f >= BEKLE && (
        <>
          <div style={{ position: "absolute", left: 0, right: 0, top: 1450, textAlign: "center", ...yaz(150, M.mor600), transform: `scale(${1 + 0.15 * Math.exp(-sn / 4)})` }}>{sayi}</div>
          <div style={{ position: "absolute", left: 160, right: 160, top: 1640, height: 16, borderRadius: 8, background: "rgba(124,58,237,.15)" }}>
            <div style={{ width: `${(kalan / SAY) * 100}%`, height: "100%", borderRadius: 8, background: M.mor600 }} />
          </div>
        </>
      )}
      {acik && <div style={{ position: "absolute", left: 70, right: 70, top: 1480, textAlign: "center", ...govde(50), opacity: a }}>{s.ipucu}</div>}
    </AbsoluteFill>
  )
}

export const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 420, ...yaz(150), transform: `scale(${yay(f, 0)})`, transformOrigin: "left center" }}>
        Kaç tane
        <br />
        <span style={{ color: M.mor400 }}>bildin?</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 780, ...govde(64), opacity: o(10), transform: `translateY(${-8 * nabiz(Math.max(0, f - 15))}px)` }}>Yoruma yaz.</div>
      <div style={{ position: "absolute", left: 70, top: 880, ...govde(48, M.ikincil), opacity: o(22) }}>Her Cuma yeni 5 soru. Takip et.</div>
      <Logo x={70} y={1180} boy={130} s={yay(f, 34)} />
      <Ad x={220} y={1190} size={110} />
      <div style={{ opacity: o(44) }}>
        <Magaza y={1380} takip={false} />
      </div>
    </AbsoluteFill>
  )
}

export const BildinReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={GIRIS}>
      <Giris />
    </Sequence>
    {SORULAR.map((s, i) => (
      <Sequence key={i} from={GIRIS + i * SORU} durationInFrames={SORU}>
        <Soru s={s} no={i + 1} />
      </Sequence>
    ))}
    <Sequence from={GIRIS + SORULAR.length * SORU}>
      <Kapanis />
    </Sequence>
    <Imza />
    {ses && <Audio src={staticFile("bildin/nota.wav")} />}
  </Kabuk>
)

/** Kapak (Reels ızgarasında görünen kare): seri adı ve ilk soru */
export const BildinKapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 64, top: 400, ...yaz(150) }}>
      Kaç tane
      <br />
      <span style={{ color: M.mor400 }}>bildin?</span>
    </div>
    <div style={{ position: "absolute", left: 70, top: 740, ...govde(56) }}>5 nota, 3 saniye.</div>
    <div style={{ position: "absolute", left: 50, right: 50, top: 900, height: 560, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>
      <NotaPorte x={60} y={40} w={840} sp={64} anahtar="sol" basamak={10} />
    </div>
    <div style={{ position: "absolute", left: 70, top: 1520, ...mono(30) }}>#1 NOTA</div>
  </Kabuk>
)
