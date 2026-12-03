// Remotion giriş noktası: Reels kompozisyonlarını kaydeder (render.mjs bunları çizer).
// Kompozisyonlar: Yakinda (9 sn, gerçek ekrandan beş yakın plan + logo), Tanitim (35 sn, minimal tipografi + iki stok çekim),
// Hafta (40 sn, marka kimliğiyle: pazartesiden pazartesiye, her gün bir özellik), Lansman (App Store çıkışı: hikâye 1–2,
// kaydırmalı gönderi 1–8, Reels 22 sn).
import { registerRoot, Composition, Still } from "remotion"
import React from "react"
import { Yakinda, YAKINDA_SURE } from "./Yakinda.jsx"
import { Tanitim, TANITIM_SURE } from "./Tanitim.jsx"
import { Hafta, HAFTA_SURE } from "./Hafta.jsx"
import { Hikaye, Kaydir, LansmanReels, LANSMAN_SURE } from "./Lansman.jsx"

const Root = () => (
  <>
    <Composition id="Yakinda" component={Yakinda} durationInFrames={YAKINDA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Hafta" component={Hafta} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="HaftaAcik" component={Hafta} defaultProps={{ tema: "acik" }} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Tanitim" component={Tanitim} durationInFrames={TANITIM_SURE} fps={30} width={1080} height={1920} />
    <Composition id="LansmanReels" component={LansmanReels} durationInFrames={LANSMAN_SURE} fps={30} width={1080} height={1920} />
    {[1, 2].map((no) => <Still key={no} id={`Hikaye${no}`} component={Hikaye} defaultProps={{ no }} width={1080} height={1920} />)}
    {[1, 2, 3, 4, 5, 6, 7, 8].map((no) => <Still key={no} id={`Kaydir${no}`} component={Kaydir} defaultProps={{ no }} width={1080} height={1350} />)}
  </>
)
registerRoot(Root)
