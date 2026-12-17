// "Kaç tane bildin? #2 Kulak" (Reels, 1080×1920, sesli, 18 Aralık): uygulamadaki kulak sorusunun aynısı ("Önce Do
// çalınıyor, sonra bir nota. İkinci nota hangisi?", Session.noteQuestion). Önce Do, sonra hedef nota çalar; 3 sn geri
// sayım; cevapta hedef tuş klavyede yanar ve uygulamanın açıklama cümlesi gelir. Ses ses/bildin-kulak.py, zamanlar aynı.
import React from "react"
import { AbsoluteFill, Audio, Sequence, staticFile, useCurrentFrame } from "remotion"
import { M, yaz, mono, govde, Kabuk, Imza } from "./Lansman.jsx"
import { Klavye } from "./Biliyor.jsx"
import { Kapanis } from "./Bildin.jsx"
import { yay } from "./Hafta.jsx"

const NOTALAR = ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"]
// Uygulamanın açıklaması (Session.noteQuestion): adım 0 ise aynı nota, değilse Do'dan kaç basamak yukarıda
const aciklama = (h) => {
  const i = NOTALAR.indexOf(h)
  return i === 0 ? "İki kez aynı nota çalındı: Do." : `İkinci nota ${h} idi: Do'dan ${i} basamak yukarıda (${NOTALAR.slice(0, i + 1).join("–")}).`
}
export const KULAK_SORULAR = [
  { hedef: "Sol", sik: ["Fa", "Sol", "La"] },
  { hedef: "Mi", sik: ["Re", "Mi", "Fa"] },
  { hedef: "Do", sik: ["Re", "Do", "Mi"] },
  { hedef: "La", sik: ["Sol", "La", "Si"] },
  { hedef: "Si", sik: ["La", "Fa", "Si"] },
]

export const K_GIRIS = 75
export const K_SORU = 180
export const K_DO = 6 // birinci ses (Do)
export const K_HEDEF = 30 // ikinci ses
export const K_SAY = 48 // geri sayım başlar
export const K_CEVAP = K_SAY + 90
export const K_KAPANIS = 105
export const KULAK_SURE = K_GIRIS + KULAK_SORULAR.length * K_SORU + K_KAPANIS

const Giris = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 50}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · #2 KULAK</div>
      <div style={{ position: "absolute", left: 64, top: 520, ...yaz(170), ...g(2) }}>5 ses.</div>
      <div style={{ position: "absolute", left: 64, top: 700, ...yaz(170, M.mor400), ...g(17) }}>3 saniye.</div>
      <div style={{ position: "absolute", left: 70, top: 940, right: 80, ...govde(60), ...g(32) }}>Sesi aç. Kaç tanesini duyarak bilirsin?</div>
    </AbsoluteFill>
  )
}

const Soru = ({ s, no }) => {
  const f = useCurrentFrame()
  const kalan = Math.max(0, 90 - (f - K_SAY))
  const acik = f >= K_CEVAP
  const a = yay(f, K_CEVAP, 10)
  const sayi = Math.ceil(kalan / 30)
  const sn = (f - K_SAY) % 30
  // İkinci ses çalarken kartın çevresi atar (notayı ele vermeden)
  const vurus = f >= K_HEDEF ? Math.exp(-(f - K_HEDEF) / 8) : 0
  const vurgu = {}
  if (f >= K_DO) vurgu.Do = { renk: "#C4B5FD", yazi: "Do" }
  if (!acik && f >= K_HEDEF) vurgu.Do = { renk: "#C4B5FD" }
  if (acik) vurgu[s.hedef] = { renk: M.amber, yazi: s.hedef }
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>KAÇ TANE BİLDİN? · {no}/5</div>
      <div style={{ position: "absolute", left: 70, top: 380, ...mono(30, M.ikincil) }}>KULAK</div>
      <div style={{ position: "absolute", left: 66, right: 70, top: 430, ...yaz(76) }}>Önce Do çalınıyor, sonra bir nota. İkinci nota hangisi?</div>
      <div style={{ position: "absolute", left: 50, right: 50, top: 720, height: 500, borderRadius: 56, background: M.hap, boxShadow: `0 30px 70px rgba(46,16,101,.12), 0 0 0 ${2 + 10 * vurus}px rgba(124,58,237,${0.14 + 0.4 * vurus})` }}>
        <div style={{ position: "absolute", left: 50, top: 40, ...mono(26, M.ikincil) }}>{f >= K_HEDEF && !acik ? "2. SES ?" : ""}</div>
        <Klavye x={50} y={160} w={880} h={300} adlar={false} vurgu={vurgu} />
      </div>
      {s.sik.map((t, i) => {
        const dogru = acik && t === s.hedef
        const soluk = acik && t !== s.hedef
        return (
          <div key={t} style={{ position: "absolute", top: 1270, left: 60 + i * 330, width: 300, height: 150, borderRadius: 40, display: "grid", placeItems: "center", background: dogru ? M.amber : M.hap, border: `4px solid ${dogru ? M.amber : "rgba(124,58,237,.25)"}`, opacity: soluk ? 0.4 : Math.min(1, yay(f, 4 + i * 3) * 1.5), transform: `scale(${dogru ? 1 + 0.08 * a : 0.9 + 0.1 * yay(f, 4 + i * 3)})`, ...yaz(72, M.text, { letterSpacing: "-0.01em" }) }}>
            {t}
            {dogru ? " ✓" : ""}
          </div>
        )
      })}
      {!acik && f >= K_SAY && (
        <>
          <div style={{ position: "absolute", left: 0, right: 0, top: 1460, textAlign: "center", ...yaz(150, M.mor600), transform: `scale(${1 + 0.15 * Math.exp(-sn / 4)})` }}>{sayi}</div>
          <div style={{ position: "absolute", left: 160, right: 160, top: 1650, height: 16, borderRadius: 8, background: "rgba(124,58,237,.15)" }}>
            <div style={{ width: `${(kalan / 90) * 100}%`, height: "100%", borderRadius: 8, background: M.mor600 }} />
          </div>
        </>
      )}
      {acik && <div style={{ position: "absolute", left: 80, right: 80, top: 1480, textAlign: "center", ...govde(46), opacity: a }}>{aciklama(s.hedef)}</div>}
    </AbsoluteFill>
  )
}

export const KulakReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={K_GIRIS}>
      <Giris />
    </Sequence>
    {KULAK_SORULAR.map((s, i) => (
      <Sequence key={i} from={K_GIRIS + i * K_SORU} durationInFrames={K_SORU}>
        <Soru s={s} no={i + 1} />
      </Sequence>
    ))}
    <Sequence from={K_GIRIS + KULAK_SORULAR.length * K_SORU}>
      <Kapanis />
    </Sequence>
    <Imza />
    {ses && <Audio src={staticFile("bildin/kulak.wav")} />}
  </Kabuk>
)

/** Kapak: logo yok, içerik 3:4 orta alanda (y 240–1680) */
export const KulakKapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 64, top: 400, ...yaz(150) }}>
      Kaç tane
      <br />
      <span style={{ color: M.mor400 }}>bildin?</span>
    </div>
    <div style={{ position: "absolute", left: 70, top: 740, ...govde(56) }}>Sesi aç ve 5 notayı kulağınla bul.</div>
    <div style={{ position: "absolute", left: 50, right: 50, top: 900, height: 560, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>
      <div style={{ position: "absolute", left: 50, top: 40, ...mono(26, M.ikincil) }}>2. SES ?</div>
      <Klavye x={50} y={210} w={880} h={300} adlar={false} vurgu={{ Do: { renk: "#C4B5FD", yazi: "Do" } }} />
    </div>
    <div style={{ position: "absolute", left: 70, top: 1520, ...mono(30) }}>#2 KULAK</div>
  </Kabuk>
)
