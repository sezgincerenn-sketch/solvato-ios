// "Kaydet" serisi (kaydırmalı gönderi, 1080×1350, açık tema, ayda 2): derste işe yarayan, tek bakışta okunan kartlar.
// #1 (20 Aralık): nota değerleri ve susları. Adlar ve vuruşlar uygulamadaki Öğren › Nota değerleri ve Sus işaretleri
// derslerinden (4/4 ölçüde dörtlük = 1 vuruş). Sol üstte seri etiketi, sağ üstte @solfado.app; logo yalnız son karede.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"
import { Deger } from "./Gunluk.jsx"

const Ust = ({ sayfa }) => (
  <>
    <div style={{ position: "absolute", left: 72, top: 90, ...mono(28) }}>KAYDET · {sayfa}</div>
    <Imza top={90} />
  </>
)

/** Kısa porte parçası üzerinde sus işareti: birlik 4. çizgiden sarkar, ikilik 3. çizginin üstüne oturur */
const Sus = ({ ad, x, y, sp = 22, w = 150 }) => {
  const orta = y + 2 * sp
  const gy = ad === "restWhole" ? y + sp : orta
  return (
    <svg style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }} width="1" height="1">
      {[...Array(5)].map((_, i) => <rect key={i} x={x} y={y + i * sp - 1} width={w} height="2.5" fill={M.text} opacity=".35" />)}
      <Glif ad={ad} x={x + w / 2 - sp * 0.6} y={gy} sp={sp} fill={M.mor600} />
    </svg>
  )
}

const SATIR = [
  [1, "restWhole", "Birlik", "4 vuruş"],
  [2, "restHalf", "İkilik", "2 vuruş"],
  [4, "restQuarter", "Dörtlük", "1 vuruş"],
  [8, "rest8th", "Sekizlik", "½ vuruş"],
  [16, "rest16th", "Onaltılık", "¼ vuruş"],
]

const KARELER = [
  () => (
    <>
      <Ust sayfa="#1" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 160, ...yaz(92) }}>
        Nota değerleri,
        <br />
        <span style={{ color: M.mor400 }}>tek bakışta.</span>
      </div>
      <div style={{ position: "absolute", left: 50, right: 50, top: 400, height: 830, borderRadius: 52, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.10), 0 0 0 2px rgba(124,58,237,.12)" }}>
        {["NOTA", "SUS", "AD", "SÜRE"].map((t, i) => (
          <div key={t} style={{ position: "absolute", top: 40, left: [56, 230, 440, undefined][i], right: i === 3 ? 56 : undefined, ...mono(24, M.ikincil) }}>{t}</div>
        ))}
        {SATIR.map(([tur, sus, ad, sure], i) => (
          <div key={ad} style={{ position: "absolute", left: 0, right: 0, top: 100 + i * 142, height: 142, borderTop: "2px solid rgba(124,58,237,.10)" }}>
            <Deger tur={tur} x={80} y={tur === 1 ? 72 : 100} sp={28} />
            <Sus ad={sus} x={210} y={28} />
            <div style={{ position: "absolute", left: 440, top: 44, ...yaz(48) }}>{ad}</div>
            <div style={{ position: "absolute", right: 56, top: 48, ...yaz(42, M.mor600) }}>{sure}</div>
          </div>
        ))}
      </div>
      <div style={{ position: "absolute", left: 72, right: 72, top: 1250, ...govde(34) }}>Her notanın aynı süren bir susu vardır. 4/4 ölçüde dörtlük 1 vuruş sayılır.</div>
    </>
  ),
  () => (
    <>
      <Ust sayfa="2/2" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 200, ...yaz(104) }}>
        Kaydet,
        <br />
        <span style={{ color: M.mor400 }}>derste lazım</span>
        <br />
        <span style={{ color: M.mor400 }}>olacak.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 570, ...govde(44) }}>Bu kart ve daha fazlası Solfado'nun Öğren bölümünde. Ritim & Ölçü sorularıyla da her gün pratik yapabilirsin.</div>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const KAYDET_KARE = KARELER.length
export const Kaydet = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
