// Google Play tanıtım videosu (1080×1920, 45 sn, açık tema): uygulamayı baştan sona gösterir, reklamda da kullanılabilir.
// Ekranlar solvato-android'in gerçek telefon görüntüleri (public/lansman/android-*.jpg, `ekranlar` dalı). `SAHNELER`:
// süre (sn) ve çizim. Seslendirme yok, yalnız müzik (Ceren, 2 Ocak): ses/android.py, bir ölçü 2,5 sn.
import React from "react"
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad, Solfie, Telefon, Konfeti } from "./Lansman.jsx"
import { yay } from "./Hafta.jsx"

const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }

/** Özellik sahnesi: üstte büyük cümle ve satır, altta kadrajdan taşan telefon */
const Sahne = ({ baslik, mor, satir, ekran, don = 4, kay = 0, sayac = false }) => {
  const f = useCurrentFrame()
  const k = yay(f, 0, 13), t = yay(f, 4, 14)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, right: 60, top: 320, display: "flex", flexDirection: "column", gap: 26 }}>
        <div style={{ ...yaz(118), transform: `translateX(${(1 - k) * -120}px)`, opacity: Math.min(1, k * 1.5) }}>
          {baslik}
          <br />
          <span style={{ color: M.mor400 }}>{mor}</span>
        </div>
        <div style={{ ...govde(46), opacity: interpolate(f, [6, 12], [0, 1], cl) }}>{satir}</div>
        {sayac && <div style={{ height: 16, borderRadius: 8, background: "rgba(124,58,237,.14)", marginRight: 20 }}><div style={{ height: 16, borderRadius: 8, background: M.amber, width: `${interpolate(f, [20, 145], [100, 0], cl)}%` }} /></div>}
      </div>
      <Telefon ekran={`android-${ekran}`} w={580} x={250} y={760 + (1 - t) * 1100} don={don} kay={interpolate(f, [30, 130], [0, kay], cl)} yakin={interpolate(f, [10, 150], [0, 0.04], cl)} />
    </AbsoluteFill>
  )
}
const Acilis = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Telefon ekran="android-ogren" w={430} x={70} y={900} don={-8} />
      <Telefon ekran="android-soru" w={430} x={580} y={900} don={8} />
      <Telefon ekran="android-ana" w={470} x={305} y={830} />
      <Konfeti f={f} an={-10} x={540} y={980} n={70} guc={0.8} />
      <div style={{ position: "absolute", left: 66, right: 50, top: 330, ...yaz(150) }}>
        Solfado artık
        <br />
        <span style={{ color: M.mor400 }}>Android'de.</span>
      </div>
    </AbsoluteFill>
  )
}
const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <Solfie x={610} y={300} boy={380} style={{ transform: `scale(${yay(f, 2)})`, transformOrigin: "center bottom" }} />
      <Logo x={70} y={650} boy={180} s={yay(f, 4)} />
      <Ad x={66} y={870} size={210} />
      <div style={{ position: "absolute", left: 74, right: 70, top: 1110, ...yaz(76, M.text, { letterSpacing: "-0.02em" }), opacity: o(12) }}>
        Ücretsiz ve reklamsız.
      </div>
      <div style={{ position: "absolute", left: 74, top: 1250, display: "flex", gap: 30, opacity: o(20) }}>
        <Img src={staticFile("rozet/google-play.png")} style={{ height: 112, width: 112 * (646 / 192) }} />
        <Img src={staticFile("rozet/app-store.svg")} style={{ height: 112, width: 112 * (151.29018 / 40) }} />
      </div>
    </AbsoluteFill>
  )
}

export const SAHNELER = [
  [2.5, Acilis],
  [5, () => <Sahne baslik="Bu nota" mor="hangisi?" satir="Portedeki notayı klavyede bul." ekran="soru" sayac />],
  [5, () => <Sahne baslik="Yanılırsan" mor="doğrusunu gör." satir="Cevap Si'ydi: üstteki ilk ek çizginin üstünde." ekran="yanlis" don={-4} />],
  [5, () => <Sahne baslik="Takıldığın konuyu" mor="öğren." satir="Notalar, ritim, akorlar ve terimler kısa derslerde." ekran="ogren" kay={120} />],
  [5, () => <Sahne baslik="Tek cümleyle" mor="ezberle." satir="Misafir Sola Silgiyi Reçele Fırlattı: Mi, Sol, Si, Re, Fa." ekran="hatirla" don={-4} />],
  [5, () => <Sahne baslik="Ritmi tut," mor="oyun oyna." satir="Arkadaşına kod gönder, aynı soruları o da çözsün." ekran="ritim" />],
  [5, () => <Sahne baslik="Her gün çalış," mor="serin büyüsün." satir="Haftanı ve her konudaki doğruluğunu görürsün." ekran="ilerleme" don={-4} />],
  [5, () => <Sahne baslik="Öğretmeninle" mor="birlikte çalış." satir="Ne çalışacağını o seçer, sen kodu girersin." ekran="kod" kay={120} />],
  [7.5, Kapanis],
]
const bas = SAHNELER.map((_, i) => 30 * SAHNELER.slice(0, i).reduce((t, s) => t + s[0], 0))
export const ANDROID_SURE = 30 * SAHNELER.reduce((t, s) => t + s[0], 0)

export const AndroidTanitim = ({ ses = true }) => (
  <Kabuk>
    {SAHNELER.map(([sn, S], i) => (
      <Sequence key={i} from={bas[i]} durationInFrames={sn * 30}>
        <S />
      </Sequence>
    ))}
    <Imza />
    {ses && <Audio src={staticFile("android/muzik.wav")} />}
  </Kabuk>
)
