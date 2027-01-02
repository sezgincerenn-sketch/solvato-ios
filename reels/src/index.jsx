// Remotion giriş noktası: Reels kompozisyonlarını kaydeder (render.mjs bunları çizer).
// Kompozisyonlar: Yakinda (9 sn, gerçek ekrandan beş yakın plan + logo), Tanitim (35 sn, minimal tipografi + iki stok çekim),
// Hafta (40 sn, marka kimliğiyle: pazartesiden pazartesiye, her gün bir özellik), Lansman (App Store çıkışı: hikâye,
// kaydırmalı gönderi 1–8, Reels 24 sn), Ozet A–E (tek karede uygulama, gönderi alternatifleri), Simdi (A + C'den kaydırmalı 1–7, hikâye, Reels 14 sn).
import { registerRoot, Composition, Still } from "remotion"
import React from "react"
import { Yakinda, YAKINDA_SURE } from "./Yakinda.jsx"
import { Tanitim, TANITIM_SURE } from "./Tanitim.jsx"
import { Hafta, HAFTA_SURE } from "./Hafta.jsx"
import { Hikaye, Kaydir, LansmanReels, LANSMAN_SURE } from "./Lansman.jsx"
import { Ozet } from "./Ozet.jsx"
import { GunlukKare, GUNLUK } from "./Gunluk.jsx"
import { Kapak, KAPAKLAR } from "./Kapak.jsx"
import { Biliyor, BILIYOR_KARE } from "./Biliyor.jsx"
import { Biliyor2, BILIYOR2_KARE } from "./Biliyor2.jsx"
import { RitimReels, RitimKapak, RITIM_SURE } from "./Ritim.jsx"
import { Ritim2Reels, Ritim2Kapak, RITIM2_SURE } from "./Ritim2.jsx"
import { YilbasiReels, YilbasiKapak, YILBASI_SURE } from "./Yilbasi.jsx"
import { AndroidTanitim, ANDROID_SURE } from "./AndroidTanitim.jsx"
import { Yenilikler, YenilikStory, YENILIK_KARE } from "./Yenilikler.jsx"
import { YeniYil, YeniYilStory, YENIYIL_KARE, YENIYIL_STORY } from "./YeniYil.jsx"
import { Piyano, PIYANO_KARE } from "./Piyano.jsx"
import { Piyano2, PIYANO2_KARE } from "./Piyano2.jsx"
import { Kaydet, KAYDET_KARE } from "./Kaydet.jsx"
import { BildinReels, BildinKapak, BILDIN_SURE } from "./Bildin.jsx"
import { KulakReels, KulakKapak, KULAK_SURE } from "./BildinKulak.jsx"
import { AkorReels, AkorKapak, AKOR_SURE } from "./BildinAkor.jsx"
import { EkranReels, EkranKapak, EKRAN_SURE } from "./Ekran.jsx"
import { SimdiKaydir, SimdiHikaye, SimdiCoskuHikaye, SimdiReels, SIMDI_KARE, SIMDI_SURE } from "./Simdi.jsx"

const Root = () => (
  <>
    <Composition id="Yakinda" component={Yakinda} durationInFrames={YAKINDA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Hafta" component={Hafta} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="HaftaAcik" component={Hafta} defaultProps={{ tema: "acik" }} durationInFrames={HAFTA_SURE} fps={30} width={1080} height={1920} />
    <Composition id="Tanitim" component={Tanitim} durationInFrames={TANITIM_SURE} fps={30} width={1080} height={1920} />
    <Composition id="LansmanReels" component={LansmanReels} durationInFrames={LANSMAN_SURE} fps={30} width={1080} height={1920} />
    <Still id="Hikaye" component={Hikaye} width={1080} height={1920} />
    {[1, 2, 3, 4, 5, 6, 7, 8].map((no) => <Still key={no} id={`Kaydir${no}`} component={Kaydir} defaultProps={{ no }} width={1080} height={1350} />)}
    {["A", "B", "C", "D", "E", "F", "G", "H"].map((s) => <Still key={s} id={`Ozet${s}`} component={Ozet} defaultProps={{ s }} width={1080} height={1350} />)}
    <Composition id="AndroidTanitim" component={AndroidTanitim} durationInFrames={ANDROID_SURE} fps={30} width={1080} height={1920} />
    <Composition id="SimdiReels" component={SimdiReels} durationInFrames={SIMDI_SURE} fps={30} width={1080} height={1920} />
    {Object.entries(GUNLUK).flatMap(([seri, n]) => [...Array(n)].map((_, i) => <Still key={seri + i} id={`Gunluk-${seri}-${i + 1}`} component={GunlukKare} defaultProps={{ seri, no: i + 1 }} width={1080} height={1920} />))}
    {KAPAKLAR.map((ad) => <Still key={ad} id={`Kapak-${ad}`} component={Kapak} defaultProps={{ ad }} width={1080} height={1920} />)}
    <Composition id="BildinReels" component={BildinReels} durationInFrames={BILDIN_SURE} fps={30} width={1080} height={1920} />
    {[...Array(BILIYOR_KARE)].map((_, i) => <Still key={"b" + i} id={`Biliyor1-${i + 1}`} component={Biliyor} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    {[...Array(BILIYOR2_KARE)].map((_, i) => <Still key={"b2" + i} id={`Biliyor2-${i + 1}`} component={Biliyor2} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    <Composition id="RitimReels" component={RitimReels} durationInFrames={RITIM_SURE} fps={30} width={1080} height={1920} />
    <Still id="RitimKapak" component={RitimKapak} width={1080} height={1920} />
    <Composition id="Ritim2Reels" component={Ritim2Reels} durationInFrames={RITIM2_SURE} fps={30} width={1080} height={1920} />
    <Still id="Ritim2Kapak" component={Ritim2Kapak} width={1080} height={1920} />
    <Composition id="YilbasiReels" component={YilbasiReels} durationInFrames={YILBASI_SURE} fps={30} width={1080} height={1920} />
    <Still id="YilbasiKapak" component={YilbasiKapak} width={1080} height={1920} />
    {[...Array(KAYDET_KARE)].map((_, i) => <Still key={"k" + i} id={`Kaydet1-${i + 1}`} component={Kaydet} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    {[...Array(PIYANO_KARE)].map((_, i) => <Still key={"p" + i} id={`Piyano1-${i + 1}`} component={Piyano} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    {[...Array(PIYANO2_KARE)].map((_, i) => <Still key={"p2" + i} id={`Piyano2-${i + 1}`} component={Piyano2} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    <Still id="YenilikStory" component={YenilikStory} width={1080} height={1920} />
    {[...Array(YENILIK_KARE)].map((_, i) => <Still key={"yn" + i} id={`Yenilikler-${i + 1}`} component={Yenilikler} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    {[...Array(YENIYIL_KARE)].map((_, i) => <Still key={"yy" + i} id={`YeniYil-${i + 1}`} component={YeniYil} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
    {[...Array(YENIYIL_STORY)].map((_, i) => <Still key={"ys" + i} id={`YeniYilStory-${i + 1}`} component={YeniYilStory} defaultProps={{ no: i + 1 }} width={1080} height={1920} />)}
    <Still id="BildinKapak" component={BildinKapak} width={1080} height={1920} />
    <Composition id="KulakReels" component={KulakReels} durationInFrames={KULAK_SURE} fps={30} width={1080} height={1920} />
    <Still id="KulakKapak" component={KulakKapak} width={1080} height={1920} />
    <Composition id="AkorReels" component={AkorReels} durationInFrames={AKOR_SURE} fps={30} width={1080} height={1920} />
    <Still id="AkorKapak" component={AkorKapak} width={1080} height={1920} />
    <Composition id="EkranReels" component={EkranReels} durationInFrames={EKRAN_SURE} fps={30} width={1080} height={1920} />
    <Still id="EkranKapak" component={EkranKapak} width={1080} height={1920} />
    <Still id="SimdiHikaye" component={SimdiHikaye} width={1080} height={1920} />
    <Still id="SimdiCoskuHikaye" component={SimdiCoskuHikaye} width={1080} height={1920} />
    {[...Array(SIMDI_KARE)].map((_, i) => <Still key={i} id={`SimdiKaydir${i + 1}`} component={SimdiKaydir} defaultProps={{ no: i + 1 }} width={1080} height={1350} />)}
  </>
)
registerRoot(Root)
