// "Ayın parçası" serisi (Reels, 1080×1920, ayda bir; 10 Aralık'ta haftalıktan aylığa geçti): Ceren'in çaldığı parça, yüz görünmeden ellere kırpılmış
// video (public/parca/parca-<no>.mp4, ses videonun kendisi). Parça baştan sona çalınır (Ceren'in isteği); video bitince
// son kare 4 sn durur ve Solfado kapanışı gelir. Üstte seri adı, altta kısa satır. Parçanın adı ve bestecisi ekranda değil, açıklamada (Ceren'in isteği). 10 Aralık.
import React from "react"
import { AbsoluteFill, OffthreadVideo, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk } from "./Lansman.jsx"
import { Marka, Magaza } from "./Ozet.jsx"
import { yay } from "./Hafta.jsx"

// Parça başına: sure = videonun toplam kare sayısı (son kare 4 sn uzatılmış), kapanis = kapanışın başladığı kare
// (son akorun sönümü). Yeni parça eklenince buraya bir satır.
export const PARCALAR = { 1: { sure: 2778, kapanis: 2655 } }
export const parcaSure = ({ props }) => ({ durationInFrames: PARCALAR[props.no].sure })

export const ParcaReels = ({ no = 1 }) => {
  const f = useCurrentFrame()
  const KAPANIS_AN = PARCALAR[no].kapanis
  const o = (a, b = 10) => interpolate(f, [a, a + b], [0, 1], cl)
  const son = o(KAPANIS_AN, 14)
  return (
    <Kabuk>
      <Marka x={70} y={200} />
      <div style={{ position: "absolute", right: 70, top: 232, ...mono(30) }}>#{no}</div>
      <div style={{ position: "absolute", left: 64, top: 360, ...yaz(120), opacity: Math.min(1, yay(f, 2) * 1.5), transform: `translateY(${(1 - yay(f, 2)) * 40}px)` }}>
        Ayın <span style={{ color: M.mor400 }}>parçası.</span>
      </div>
      {/* Ellere kırpılmış video: 1080×760 kaynak, kenarlardan içeride yuvarlak kart */}
      <div style={{ position: "absolute", left: 40, right: 40, top: 560, height: 1000 * (760 / 1080), borderRadius: 56, overflow: "hidden", background: "#0F172A", boxShadow: "0 40px 80px rgba(46,16,101,.25), 0 0 0 3px rgba(124,58,237,.25)" }}>
        <OffthreadVideo src={staticFile(`parca/parca-${no}.mp4`)} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
      </div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 1340, ...govde(48), opacity: o(20) * (1 - son) }}>Sesi aç.</div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 1420, ...govde(40, M.ikincil), opacity: o(40) * (1 - son) }}>Her ay yeni bir parça.</div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 1320, ...govde(46), opacity: son, transform: `translateY(${(1 - son) * 30}px)` }}>
        Bu parçayı çalmak için önce notaları okumak gerek. <span style={{ color: M.mor600 }}>Solfado'da her gün birkaç dakika.</span>
      </div>
      <div style={{ opacity: o(KAPANIS_AN + 20, 12) }}>
        <Magaza y={1520} takip={false} />
      </div>
    </Kabuk>
  )
}
