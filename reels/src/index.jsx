// Remotion giriş noktası: Reels kompozisyonlarını kaydeder (render.mjs bunları çizer).
import { registerRoot, Composition, AbsoluteFill, useCurrentFrame, interpolate } from "remotion"
import React from "react"

const Deneme = () => {
  const f = useCurrentFrame()
  const o = interpolate(f, [0, 20], [0, 1], { extrapolateRight: "clamp" })
  return (
    <AbsoluteFill style={{ background: "#2E1065", color: "#fff", justifyContent: "center", alignItems: "center", fontSize: 90, fontFamily: "sans-serif", opacity: o }}>
      Remotion çalışıyor
    </AbsoluteFill>
  )
}

const Root = () => <Composition id="Deneme" component={Deneme} durationInFrames={45} fps={30} width={1080} height={1920} />
registerRoot(Root)
