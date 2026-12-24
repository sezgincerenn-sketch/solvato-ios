// "Kaç tane bildin? #3 Akor" (Reels, 1080×1920, sesli, 25 Aralık): uygulamadaki "Tuşlardan bul" sorusunun aynısı
// ("Klavyede basılı akor hangisi?", ChordRound). Tuşlar yanar ve akor çalar, sonra arpej; 3 sn geri sayım; cevapta doğru
// şık ve uygulamanın satırı ("Notalar: Do – Mi – Sol"). Akorlar Başlangıç seviyesinden (doğal köklü majör ve minör),
// tek oktava sığanlar. Ses ses/bildin-akor.py, zamanlar aynı.
import React from "react"
import { AbsoluteFill, Audio, Sequence, staticFile, useCurrentFrame } from "remotion"
import { M, yaz, mono, govde, Kabuk, Imza } from "./Lansman.jsx"
import { Klavye, N } from "./Biliyor.jsx"
import { Kapanis } from "./Bildin.jsx"
import { yay } from "./Hafta.jsx"

// tuslar: Klavye adları ("Re+" = Re♯/Mi♭); notalar: [ad, işaret]
export const AKOR_SORULAR = [
  { ad: "Do majör", tuslar: ["Do", "Mi", "Sol"], notalar: [["Do"], ["Mi"], ["Sol"]], sik: ["La minör", "Do majör", "Mi minör"] },
  { ad: "Fa majör", tuslar: ["Fa", "La", "Do'"], notalar: [["Fa"], ["La"], ["Do"]], sik: ["Fa majör", "Re minör", "Fa minör"] },
  { ad: "Re minör", tuslar: ["Re", "Fa", "La"], notalar: [["Re"], ["Fa"], ["La"]], sik: ["Re majör", "Fa majör", "Re minör"] },
  { ad: "Mi minör", tuslar: ["Mi", "Sol", "Si"], notalar: [["Mi"], ["Sol"], ["Si"]], sik: ["Mi minör", "Sol majör", "Mi majör"] },
  { ad: "Do minör", tuslar: ["Do", "Re+", "Sol"], notalar: [["Do"], ["Mi", "b"], ["Sol"]], sik: ["Do majör", "La minör", "Do minör"] },
]

export const A_GIRIS = 75
export const A_SORU = 180
export const A_AKOR = 8 // tuşlar yanar, akor çalar
export const A_ARPEJ = 30 // aynı akor, nota nota
export const A_SAY = 48
export const A_CEVAP = A_SAY + 90
export const A_KAPANIS = 105
export const AKOR_SURE = A_GIRIS + AKOR_SORULAR.length * A_SORU + A_KAPANIS

const Giris = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 50}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · #3 AKOR</div>
      <div style={{ position: "absolute", left: 64, top: 520, ...yaz(170), ...g(2) }}>5 akor.</div>
      <div style={{ position: "absolute", left: 64, top: 700, ...yaz(170, M.mor400), ...g(17) }}>3 saniye.</div>
      <div style={{ position: "absolute", left: 70, top: 940, right: 80, ...govde(60), ...g(32) }}>Sesi aç. Kaç tanesini görür görmez bilirsin?</div>
    </AbsoluteFill>
  )
}

const Soru = ({ s, no }) => {
  const f = useCurrentFrame()
  const kalan = Math.max(0, 90 - (f - A_SAY))
  const acik = f >= A_CEVAP
  const a = yay(f, A_CEVAP, 10)
  const sayi = Math.ceil(kalan / 30)
  const sn = (f - A_SAY) % 30
  const vurus = f >= A_AKOR ? Math.exp(-(f - A_AKOR) / 8) : 0
  const vurgu = {}
  if (f >= A_AKOR) for (const t of s.tuslar) vurgu[t] = { renk: acik ? M.amber : "#C4B5FD" }
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · {no}/5</div>
      <div style={{ position: "absolute", left: 70, top: 380, ...mono(30, M.ikincil) }}>AKOR</div>
      <div style={{ position: "absolute", left: 66, right: 70, top: 430, ...yaz(84) }}>Klavyede basılı akor hangisi?</div>
      <div style={{ position: "absolute", left: 50, right: 50, top: 680, height: 480, borderRadius: 56, background: M.hap, boxShadow: `0 30px 70px rgba(46,16,101,.12), 0 0 0 ${2 + 10 * vurus}px rgba(124,58,237,${0.14 + 0.4 * vurus})` }}>
        <Klavye x={50} y={70} w={880} h={340} vurgu={vurgu} />
      </div>
      {s.sik.map((t, i) => {
        const dogru = acik && t === s.ad
        const soluk = acik && t !== s.ad
        return (
          <div key={t} style={{ position: "absolute", top: 1210 + i * 130, left: 120, right: 120, height: 110, borderRadius: 36, display: "grid", placeItems: "center", background: dogru ? M.amber : M.hap, border: `4px solid ${dogru ? M.amber : "rgba(124,58,237,.25)"}`, opacity: soluk ? 0.35 : Math.min(1, yay(f, 4 + i * 3) * 1.5), transform: `scale(${dogru ? 1 + 0.05 * a : 0.9 + 0.1 * yay(f, 4 + i * 3)})`, ...yaz(56, M.text, { letterSpacing: "-0.01em" }) }}>
            {t}
            {dogru ? " ✓" : ""}
          </div>
        )
      })}
      {!acik && f >= A_SAY && (
        <>
          <div style={{ position: "absolute", left: 0, right: 0, top: 1600, textAlign: "center", ...yaz(110, M.mor600), transform: `scale(${1 + 0.15 * Math.exp(-sn / 4)})` }}>{sayi}</div>
          <div style={{ position: "absolute", left: 200, right: 200, top: 1740, height: 14, borderRadius: 7, background: "rgba(124,58,237,.15)" }}>
            <div style={{ width: `${(kalan / 90) * 100}%`, height: "100%", borderRadius: 7, background: M.mor600 }} />
          </div>
        </>
      )}
      {acik && (
        <div style={{ position: "absolute", left: 80, right: 80, top: 1620, textAlign: "center", ...govde(48), opacity: a }}>
          Notalar:{" "}
          {s.notalar.map(([n, t], i) => (
            <React.Fragment key={i}>
              {i > 0 && " – "}
              <N ad={n} t={t} boy={48} />
            </React.Fragment>
          ))}
        </div>
      )}
    </AbsoluteFill>
  )
}

export const AkorReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={A_GIRIS}>
      <Giris />
    </Sequence>
    {AKOR_SORULAR.map((s, i) => (
      <Sequence key={i} from={A_GIRIS + i * A_SORU} durationInFrames={A_SORU}>
        <Soru s={s} no={i + 1} />
      </Sequence>
    ))}
    <Sequence from={A_GIRIS + AKOR_SORULAR.length * A_SORU}>
      <Kapanis />
    </Sequence>
    <Imza />
    {ses && <Audio src={staticFile("bildin/akor.wav")} />}
  </Kabuk>
)

/** Kapak: logo yok, içerik 3:4 orta alanda (y 240–1680); #1 ve #2 kapaklarından farklı (üç tuş yanık klavye, şıklar) */
export const AkorKapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 64, top: 360, ...yaz(150) }}>
      Kaç tane
      <br />
      <span style={{ color: M.mor400 }}>bildin?</span>
    </div>
    <div style={{ position: "absolute", left: 70, top: 700, right: 80, ...govde(56) }}>Klavyedeki 5 akoru 3'er saniyede bul.</div>
    <div style={{ position: "absolute", left: 50, right: 50, top: 880, height: 480, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>
      <Klavye x={50} y={70} w={880} h={340} vurgu={{ Fa: { renk: M.amber }, "Sol+": { renk: M.amber }, "Do'": { renk: M.amber } }} />
    </div>
    {["Fa majör", "Fa minör", "Re minör"].map((t, i) => (
      <div key={t} style={{ position: "absolute", top: 1400, left: 50 + i * 333, width: 313, height: 110, borderRadius: 36, display: "grid", placeItems: "center", background: M.hap, border: "4px solid rgba(124,58,237,.25)", ...yaz(46, M.text, { letterSpacing: "-0.01em" }) }}>
        {t}
      </div>
    ))}
    <div style={{ position: "absolute", left: 70, top: 1570, ...mono(30) }}>#3 AKOR</div>
  </Kabuk>
)
