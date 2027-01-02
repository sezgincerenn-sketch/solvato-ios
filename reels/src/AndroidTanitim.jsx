// Google Play tanıtım videosu (1080×1920, 46 sn, açık tema): uygulamayı baştan sona gösterir, reklamda da kullanılabilir.
// Ekranlar solvato-android'in gerçek telefon görüntüleri (public/lansman/android-*.jpg, `ekranlar` dalı). `SAHNELER`:
// süre (sn), seslendirme cümlesi ve çizim; süreler seslendirmeye göre ayarlanır. Storyboard: 2 Ocak.
import React from "react"
import { AbsoluteFill, Img, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad, Solfie, Telefon, Konfeti } from "./Lansman.jsx"
import { yay } from "./Hafta.jsx"

const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }

/** Özellik sahnesi: üstte büyük cümle ve satır, altta kadrajdan taşan telefon */
const Sahne = ({ baslik, mor, satir, ekran, don = 4, kay = 0 }) => {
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
      </div>
      <Telefon ekran={`android-${ekran}`} w={580} x={250} y={760 + (1 - t) * 1100} don={don} kay={kay} />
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
const Kapanis = ({ yer }) => {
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
        {yer && <div style={{ width: 400, height: 112, boxSizing: "border-box", borderRadius: 18, border: `5px dashed ${M.mor400}`, display: "grid", placeItems: "center", textAlign: "center", ...mono(24), letterSpacing: "0.04em" }}>GOOGLE PLAY ROZETİ</div>}
        <Img src={staticFile("rozet/app-store.svg")} style={{ height: 112, width: 112 * (151.29018 / 40) }} />
      </div>
    </AbsoluteFill>
  )
}

export const SAHNELER = [
  [4, "Solfado artık Android'de!", Acilis],
  [5, "Bir soruyla başlayalım. Bu nota hangisi?", () => <Sahne baslik="Bu nota" mor="hangisi?" satir="Portedeki notayı klavyede bul." ekran="soru" />],
  [5, "Yanlış yaparsan sorun değil. Solfado doğrusunu hemen gösterir.", () => <Sahne baslik="Yanılırsan" mor="doğrusunu gör." satir="Cevap Si'ydi: üstteki ilk ek çizginin üstünde." ekran="yanlis" don={-4} />],
  [5, "Takıldığın konuyu Öğren bölümünde kısa derslerle çalışırsın.", () => <Sahne baslik="Takıldığın konuyu" mor="öğren." satir="Notalar, ritim, akorlar ve terimler kısa derslerde." ekran="ogren" />],
  [5, "Notaları tek cümleyle ezberlersin: Misafir Sola Silgiyi Reçele Fırlattı.", () => <Sahne baslik="Tek cümleyle" mor="ezberle." satir="Misafir Sola Silgiyi Reçele Fırlattı: Mi, Sol, Si, Re, Fa." ekran="hatirla" don={-4} />],
  [5, "Ritmi tutar, arkadaşına meydan okursun.", () => <Sahne baslik="Ritmi tut," mor="oyun oyna." satir="Arkadaşına kod gönder, aynı soruları o da çözsün." ekran="ritim" />],
  [5, "Her gün birkaç dakika çalış, serin büyüsün.", () => <Sahne baslik="Her gün çalış," mor="serin büyüsün." satir="Haftanı ve her konudaki doğruluğunu görürsün." ekran="ilerleme" don={-4} />],
  [5, "Öğretmenin varsa sana bir kod gönderir; ne çalışacağını o seçer.", () => <Sahne baslik="Öğretmeninle" mor="birlikte çalış." satir="Ne çalışacağını o seçer, sen kodu girersin." ekran="kod" />],
  [7, "Solfado ücretsiz ve reklamsız. Google Play'den indir, ilk soruyu çöz.", Kapanis],
]
const bas = SAHNELER.map((_, i) => 30 * SAHNELER.slice(0, i).reduce((t, s) => t + s[0], 0))
export const ANDROID_SURE = 30 * SAHNELER.reduce((t, s) => t + s[0], 0)

export const AndroidTanitim = ({ yer = true }) => (
  <Kabuk>
    {SAHNELER.map(([sn, , S], i) => (
      <Sequence key={i} from={bas[i]} durationInFrames={sn * 30}>
        <S yer={yer} />
      </Sequence>
    ))}
    <Imza />
  </Kabuk>
)
