// Öne çıkan hikâye kapakları (1080×1920): mor zemin, ortada beyaz, sade simge. Instagram ortadaki daireyi gösterir,
// simge o dairenin içinde kalır. Gruplar paylaşım takvimindeki öne çıkanlarla aynı. 9 Aralık.
import React from "react"
import { AbsoluteFill } from "remotion"
import { M } from "./Lansman.jsx"
import { Glif } from "./Hafta.jsx"

const B = "#FFFFFF"
const cizgi = { fill: "none", stroke: B, strokeWidth: 26, strokeLinecap: "round", strokeLinejoin: "round" }

/** Her simge 400×400 kutuda, (0,0) sol üst */
const SIMGE = {
  basla: () => (
    <>
      <rect x="40" y="70" width="320" height="260" rx="56" {...cizgi} />
      {[120, 200, 280].map((x) => <line key={x} x1={x} y1="96" x2={x} y2="304" {...cizgi} strokeWidth="20" />)}
      <rect x="226" y="70" width="34" height="130" rx="12" fill={M.amber} />
    </>
  ),
  pratik: () => (
    <>
      <Glif ad="noteheadBlack" x={112} y={300} sp={96} fill={B} />
      <rect x={112 + 96 * 1.18 - 22} y={40} width="22" height="262" rx="8" fill={B} />
    </>
  ),
  calis: () => (
    <>
      <path d="M200 110 C160 80 100 72 50 80 V320 C100 312 160 320 200 350 C240 320 300 312 350 320 V80 C300 72 240 80 200 110 Z" {...cizgi} />
      <line x1="200" y1="110" x2="200" y2="350" {...cizgi} />
    </>
  ),
  hatirla: () => <path d="M110 50 H290 V360 L200 290 L110 360 Z" {...cizgi} />,
  ilerleme: () => (
    <>
      <line x1="90" y1="340" x2="90" y2="250" {...cizgi} strokeWidth="56" />
      <line x1="200" y1="340" x2="200" y2="170" {...cizgi} strokeWidth="56" />
      <line x1="310" y1="340" x2="310" y2="70" {...cizgi} strokeWidth="56" />
    </>
  ),
  ogretmen: () => (
    <>
      <rect x="30" y="120" width="340" height="160" rx="48" {...cizgi} />
      {[120, 200, 280].map((x) => <circle key={x} cx={x} cy="200" r="22" fill={B} />)}
    </>
  ),
  oyunlar: () => (
    <>
      <path d="M120 120 H280 C340 120 370 170 380 250 C390 320 340 340 300 300 L270 270 H130 L100 300 C60 340 10 320 20 250 C30 170 60 120 120 120 Z" {...cizgi} />
      <line x1="110" y1="200" x2="170" y2="200" {...cizgi} strokeWidth="22" />
      <line x1="140" y1="170" x2="140" y2="230" {...cizgi} strokeWidth="22" />
      <circle cx="270" cy="185" r="18" fill={B} />
      <circle cx="300" cy="225" r="18" fill={B} />
    </>
  ),
  sss: () => (
    <>
      <path d="M130 140 C130 90 165 60 205 60 C250 60 280 92 280 135 C280 190 205 195 205 250" {...cizgi} strokeWidth="34" />
      <circle cx="205" cy="335" r="26" fill={B} />
    </>
  ),
}
export const KAPAKLAR = Object.keys(SIMGE)

export const Kapak = ({ ad = "basla" }) => {
  const S = SIMGE[ad]
  return (
    <AbsoluteFill style={{ background: M.mor600 }}>
      <svg width="1080" height="1920">
        <g transform="translate(340 760)">
          <S />
        </g>
      </svg>
    </AbsoluteFill>
  )
}
