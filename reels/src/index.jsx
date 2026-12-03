// Remotion giriş noktası: Reels kompozisyonlarını kaydeder (render.mjs bunları çizer).
// Kompozisyonlar: Yakinda (9 sn, gerçek ekrandan beş yakın plan + logo), Tanitim (35 sn, minimal tipografi + iki stok çekim),
// Hafta (33 sn, marka kimliğiyle: pazartesiden pazartesiye, her gün bir özellik).
import { registerRoot, Composition } from "remotion"
import React from "react"
import { Yakinda, YAKINDA_SURE } from "./Yakinda.jsx"
import { Tanitim, TANITIM_SURE } from "./Tanitim.jsx"
import { Hafta, HAFTA_SURE } from "./Hafta.jsx"

const Root = () => (
  <>
    <Composition id="Yakinda" component={Yakinda} durationInFrames={YAKINDA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Hafta" component={Hafta} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="HaftaAcik" component={Hafta} defaultProps={{ tema: "acik" }} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Tanitim" component={Tanitim} durationInFrames={TANITIM_SURE} fps={30} width={1080} height={1920} />
  </>
)
registerRoot(Root)
