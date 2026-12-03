// "Yakında" Reels'i (9 sn): uygulamanın gerçek simülatör kaydından beş yakın plan (nota, tuş, Doğru!, Ritmi Tut, seri),
// her kesmede bir piyano notası (Do→Sol), sonda logo ve "Yakında". Yazılar: "Ders haftada bir." / "Pratik her gün."
// Klipler public/yakinda/ altında (ham kayıttan ffmpeg ile kesildi, reels/README.md).
import React from "react"
import { AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, Easing } from "remotion"

export const YAKINDA_SURE = 270

const SAHNELER = [
  { dosya: "s1-nota.mp4", bas: 0, sure: 45 },
  { dosya: "s2-tus.mp4", bas: 45, sure: 30 },
  { dosya: "s3-dogru.mp4", bas: 75, sure: 30, hiz: 0.8 },
  { dosya: "s4-ritim.mp4", bas: 105, sure: 30 },
  { dosya: "s5-seri.mp4", bas: 135, sure: 30 },
]
const KAPANIS = 165

const font = `@font-face{font-family:Outfit;font-weight:800;src:url(${staticFile("Outfit_800ExtraBold.ttf")})}`

/** Klip: yavaşça yakınlaşır (%100 → %106) */
const Klip = ({ dosya, sure, hiz = 1 }) => {
  const f = useCurrentFrame()
  const s = interpolate(f, [0, sure], [1, 1.06])
  return (
    <AbsoluteFill style={{ transform: `scale(${s})` }}>
      <OffthreadVideo src={staticFile(`yakinda/${dosya}`)} playbackRate={hiz} muted />
    </AbsoluteFill>
  )
}

/** Tek satır yazı, koyu zemin üstünde (arkadaki ekrandan bağımsız okunur); `top`: ekranın boş bölgesi */
const Yazi = ({ children, sure, top }) => {
  const f = useCurrentFrame()
  const o = interpolate(f, [0, 6, sure - 5, sure], [0, 1, 1, 0], { extrapolateRight: "clamp" })
  const y = interpolate(f, [0, 8], [18, 0], { extrapolateRight: "clamp", easing: Easing.out(Easing.cubic) })
  return (
    <AbsoluteFill style={{ alignItems: "center" }}>
      <div
        style={{
          position: "absolute", top, padding: "22px 44px", borderRadius: 36, background: "rgba(8,15,30,.88)",
          border: "2px solid rgba(167,139,250,.35)", fontFamily: "Outfit", fontWeight: 800, fontSize: 92,
          letterSpacing: "-0.02em", color: "#F8FAFC", whiteSpace: "nowrap", opacity: o, transform: `translateY(${y}px)`,
        }}
      >
        {children}
      </div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = interpolate(f, [0, 9], [0, 1], { extrapolateRight: "clamp" })
  const s = interpolate(f, [0, 30], [0.96, 1], { extrapolateRight: "clamp", easing: Easing.out(Easing.cubic) })
  return (
    <AbsoluteFill style={{ background: "#080F1E" }}>
      <Img src={staticFile("yakinda/kapanis.png")} style={{ opacity: o, transform: `scale(${s})` }} />
    </AbsoluteFill>
  )
}

export const Yakinda = () => (
  <AbsoluteFill style={{ background: "#080F1E" }}>
    <style>{font}</style>
    {SAHNELER.map((sc) => (
      <Sequence key={sc.dosya} from={sc.bas} durationInFrames={sc.sure}>
        <Klip {...sc} />
      </Sequence>
    ))}
    <Sequence from={2} durationInFrames={43}>
      <Yazi sure={43} top={880}>Ders haftada bir.</Yazi>
    </Sequence>
    <Sequence from={106} durationInFrames={59}>
      <Yazi sure={59} top={1240}>
        Pratik <span style={{ color: "#A78BFA" }}>her gün.</span>
      </Yazi>
    </Sequence>
    <Sequence from={KAPANIS}>
      <Kapanis />
    </Sequence>
    <Audio src={staticFile("yakinda/ses.wav")} />
  </AbsoluteFill>
)
