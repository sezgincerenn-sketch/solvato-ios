// "Pazartesiden pazartesiye" tanıtımı (~33 sn), Solfado marka kimliğiyle (koyu ve açık tema): uygulamanın zemini, mor paleti, tek
// vurgu olarak logodaki amber, Outfit yazı tipi, kodlarda JetBrains Mono, yuvarlak köşeler. Her sahnede kadrajdan taşan
// tek dev şekil ve tek büyük kelime; haftanın her günü bir özellik, her gün gamın bir notası (Do → Do).
// Uygulama ekranı, stok ya da yapay zekâ görseli yok. Renkler SolvatoCore Colors.swift'teki değerler. Storyboard v3: 3 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame, Easing } from "remotion"
import { logoMark } from "../../scripts/reels/marka.mjs"

// Colors.swift'teki koyu ve açık tema değerleri. Koyu: bgDeep, text, textSecondary, violet300/400/600/950, amber400.
// Açık: bg, text, textSecondary, violetText (violet700), violet100 ışık, amber500 (açık zeminde okunur), beyaz tuş + border.
const TEMA = {
  koyu: {
    bgDeep: "#080F1E", isik: "#2E1065", text: "#F8FAFC", ikincil: "#CBD5E1", etiket: "#C4B5FD", tus: "#F8FAFC", cubuk: "#F8FAFC", tusKenar: "transparent",
    mor400: "#A78BFA", mor600: "#7C3AED", mor950: "#2E1065", amber: "#FBBF24", amberYazi: "#FBBF24",
  },
  acik: {
    bgDeep: "#F8FAFC", isik: "#EDE9FE", text: "#0F172A", ikincil: "#334155", etiket: "#6D28D9", tus: "#FFFFFF", cubuk: "#0F172A", tusKenar: "rgba(15,23,42,.22)",
    mor400: "#8B5CF6", mor600: "#7C3AED", mor950: "#2E1065", amber: "#FBBF24", amberYazi: "#F59E0B",
  },
}
let M = TEMA.koyu
const ease = Easing.out(Easing.cubic)
const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }

export const GIRIS = 75
export const GUN = 99
export const KAPANIS = 120
export const GUNLER = ["pzt", "sal", "car", "per", "cum", "cmt", "paz", "pzt2"]
export const HAFTA_SURE = GIRIS + GUNLER.length * GUN + KAPANIS

const fonts = [
  ["Outfit", 600, "Outfit_600SemiBold"],
  ["Outfit", 800, "Outfit_800ExtraBold"],
  ["Mono", 500, "JetBrainsMono_500Medium"],
]
  .map(([f, w, n]) => `@font-face{font-family:${f};font-weight:${w};src:url(${staticFile(`fonts/${n}.ttf`)})}`)
  .join("")

const yaz = (size, renk = M.text, extra = {}) => ({ fontFamily: "Outfit", fontWeight: 800, fontSize: size, lineHeight: 0.92, letterSpacing: "-0.035em", color: renk, ...extra })
const mono = (size, renk = M.etiket) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.16em", color: renk })

/** Vurgu: öğe vurgu anında hafifçe sıçrar ve yerine oturur (yay) */
const Sicra = ({ children, an = 0 }) => {
  const f = useCurrentFrame()
  const k = f >= an ? Math.exp(-(f - an) / 4) * Math.cos((f - an) / 1.6) * 0.04 : 0
  return <AbsoluteFill style={{ transform: `scale(${1 + k})` }}>{children}</AbsoluteFill>
}

/** Şekil sahneye aşağıdan yukarı açılan bir kenarla girer */
const Ac = ({ children, sure = 9 }) => {
  const f = useCurrentFrame()
  const p = interpolate(f, [0, sure], [100, 0], { ...cl, easing: ease })
  return <AbsoluteFill style={{ clipPath: `inset(${p}% 0 0 0)` }}>{children}</AbsoluteFill>
}

const Svg = ({ children }) => (
  <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
    {children}
  </svg>
)

/** Zemin: uygulamanın koyu zemini, üstte hafif mor ışık */
const Zemin = () => <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />

/** Gün sahnesi: üstte küçük gün etiketi, ortada dev şekil (children), altta tek büyük kelime ve küçük satır */
const Gun = ({ ad, no, kelime, satir, children }) => {
  const f = useCurrentFrame()
  const k = interpolate(f, [4, 14], [100, 0], { ...cl, easing: ease })
  const s = interpolate(f, [12, 20], [0, 1], cl)
  return (
    <AbsoluteFill>
      <Ac>{children}</Ac>
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, display: "flex", justifyContent: "space-between", ...mono(34) }}>
        <span>{ad}</span>
        <span>{no}</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 1330, ...yaz(250), clipPath: `inset(0 ${k}% 0 0)` }}>{kelime}</div>
      <div style={{ position: "absolute", left: 80, top: 1590, fontFamily: "Outfit", fontWeight: 600, fontSize: 50, color: M.ikincil, opacity: s }}>{satir}</div>
    </AbsoluteFill>
  )
}

// MARK: Günler (amber her sahnede tek yerde)

const Pzt = () => {
  const f = useCurrentFrame()
  const n = Math.max(0, Math.floor((f - 10) / 3))
  const kod = "K7M-2QX"
  const g = (i) => (i < n ? 1 : 0)
  return (
    <Gun ad="PAZARTESİ" no="1/7" kelime="Kod." satir="Öğretmenin ödevi tek kodda.">
      <div style={{ position: "absolute", left: 60, top: 330, ...mono(420, M.mor400), letterSpacing: "-0.02em", lineHeight: 1.05 }}>
        {[...kod.slice(0, 3)].map((c, i) => <span key={i} style={{ opacity: g(i) }}>{c}</span>)}
        <br />
        {[...kod.slice(4)].map((c, i) => <span key={i} style={{ opacity: g(i + 4), color: M.amberYazi }}>{c}</span>)}
      </div>
    </Gun>
  )
}

const Sal = () => {
  const f = useCurrentFrame()
  const y = interpolate(f, [6, 22], [-300, 0], { ...cl, easing: Easing.out(Easing.back(1.2)) })
  return (
    <Gun ad="SALI" no="2/7" kelime="Nota." satir="Sol anahtarında, Fa anahtarında.">
      <Svg>
        {[...Array(5)].map((_, i) => <rect key={i} x="0" y={560 + i * 130} width="1080" height="10" rx="5" fill={M.mor600} />)}
        <g transform={`translate(0 ${y})`}>
          <rect x="800" y="-40" width="34" height="900" rx="17" fill={M.mor400} />
          <ellipse cx="560" cy="890" rx="290" ry="200" transform="rotate(-22 560 890)" fill={M.amber} />
        </g>
      </Svg>
    </Gun>
  )
}

const Car = () => {
  const f = useCurrentFrame()
  const a = Math.sin((f / 30) * Math.PI * (66 / 60)) * 24 // 66 BPM (uygulamadaki Ritmi Tut)
  return (
    <Gun ad="ÇARŞAMBA" no="3/7" kelime="Ritim." satir="Dinle, sonra sen tut.">
      <Svg>
        <path d="M200 1290 L880 1290 Q900 1290 895 1270 L700 320 Q696 300 676 300 L404 300 Q384 300 380 320 L185 1270 Q180 1290 200 1290 Z" fill={M.mor600} />
        <g transform={`rotate(${a} 540 1240)`}>
          <rect x="528" y="180" width="24" height="1080" rx="12" fill={M.cubuk} />
          <rect x="480" y="520" width="120" height="80" rx="20" fill={M.amber} />
        </g>
      </Svg>
    </Gun>
  )
}

const Per = () => {
  const f = useCurrentFrame()
  return (
    <Gun ad="PERŞEMBE" no="4/7" kelime="Kulak." satir="Duy, tanı, bul.">
      <Svg>
        {[0, 1, 2, 3, 4].map((i) => {
          const r = 60 + i * 110 + ((f * 4) % 110)
          return r < 520 ? <circle key={i} cx="0" cy="780" r={r} fill="none" stroke={i === 2 ? M.amber : M.mor600} strokeWidth="40" /> : null
        })}
      </Svg>
    </Gun>
  )
}

const Cum = () => {
  const f = useCurrentFrame()
  const d = interpolate(f, [6, 24], [220, 0], { ...cl, easing: ease })
  return (
    <Gun ad="CUMA" no="5/7" kelime="Oyun." satir="Arkadaşına meydan oku.">
      <div style={{ position: "absolute", left: -320 - d, top: 320, width: 900, height: 900, borderRadius: "50%", background: M.amber }} />
      <Sicra an={24}>
        <div style={{ position: "absolute", left: 500 + d, top: 320, width: 900, height: 900, borderRadius: "50%", background: M.mor600, opacity: 0.92 }} />
      </Sicra>
    </Gun>
  )
}

const Cmt = () => (
  <Gun ad="CUMARTESİ" no="6/7" kelime="Seri." satir="6 gün · +20 XP · Yeni ünvan: Çırak">
    <Sicra an={30}>
      <div style={{ position: "absolute", left: 140, top: 40, ...yaz(1500, M.amber, { lineHeight: 0.85 }) }}>6</div>
    </Sicra>
  </Gun>
)

const Paz = () => {
  const f = useCurrentFrame()
  const uc = interpolate(f, [30, 70], [0, -260], { ...cl, easing: Easing.in(Easing.cubic) })
  const boy = [0.45, 0.7, 0.35, 0.8, 0.6, 0.9, 1]
  return (
    <Gun ad="PAZAR" no="7/7" kelime="Rapor." satir="Haftalık raporun öğretmenine.">
      <Svg>
        <g transform={`translate(0 ${uc})`}>
          <rect x="490" y="250" width="100" height="710" rx="50" fill={M.mor400} />
          <path d="M540 70 L800 360 Q815 380 790 380 L290 380 Q265 380 280 360 Z" fill={M.mor400} />
        </g>
        {boy.map((b, i) => {
          const h = b * 220 * interpolate(f, [4 + i * 2, 18 + i * 2], [0, 1], cl)
          return <rect key={i} x={80 + i * 136} y={1250 - h} width="96" height={h} rx="16" fill={i === 6 ? M.amber : M.mor600} />
        })}
      </Svg>
    </Gun>
  )
}

/** Yukarıdan bakılan dev piyano tuşları: logodaki gibi beyaz tuşlar, koyu mor siyah tuşlar, biri amber */
const Pzt2 = () => (
  <Gun ad="PAZARTESİ" no="1/7" kelime="Ders." satir="Bu sefer hazırsın.">
    <Svg>
      {[...Array(5)].map((_, i) => <rect key={i} x={-60 + i * 250} y="240" width="232" height="1040" rx="40" fill={i === 2 ? M.amber : M.tus} stroke={i === 2 ? "none" : M.tusKenar} strokeWidth="4" />)}
      {[0, 1, 3].map((i) => <rect key={i} x={-60 + i * 250 + 168} y="240" width="146" height="600" rx="30" fill={M.mor950} />)}
    </Svg>
  </Gun>
)

// MARK: Giriş ve kapanış

const Giris = () => {
  const f = useCurrentFrame()
  const k = interpolate(f, [18, 30], [100, 0], { ...cl, easing: ease })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, ...mono(34) }}>7 GÜN · 1 DERS</div>
      <div style={{ position: "absolute", left: 70, top: 715, ...yaz(150), opacity: f >= 4 ? 1 : 0 }}>Pazartesiden</div>
      <div style={{ position: "absolute", left: 70, top: 870, ...yaz(150, M.mor400), clipPath: `inset(0 ${k}% 0 0)` }}>pazartesiye.</div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <Ac sure={12}>
        <div style={{ position: "absolute", left: 70, top: 640 }} dangerouslySetInnerHTML={{ __html: logoMark(220) }} />
        <div style={{ position: "absolute", left: 70, top: 900, ...yaz(230) }}>
          Solf<span style={{ color: M.mor400 }}>ado</span>
        </div>
      </Ac>
      <div style={{ position: "absolute", left: 80, top: 1180, ...yaz(64, M.text, { letterSpacing: "-0.02em" }), opacity: o(16) }}>Çok yakında App Store'da</div>
      <div style={{ position: "absolute", left: 80, top: 1270, ...mono(26, M.ikincil), opacity: o(26) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    </AbsoluteFill>
  )
}

const BILESEN = { pzt: Pzt, sal: Sal, car: Car, per: Per, cum: Cum, cmt: Cmt, paz: Paz, pzt2: Pzt2 }

export const Hafta = ({ ses = true, tema = "koyu" }) => {
  M = TEMA[tema]
  return (
  <AbsoluteFill style={{ background: M.bgDeep }}>
    <style>{fonts}</style>
    <Zemin />
    <Sequence durationInFrames={GIRIS}>
      <Giris />
    </Sequence>
    {GUNLER.map((g, i) => {
      const B = BILESEN[g]
      return (
        <Sequence key={g} from={GIRIS + i * GUN} durationInFrames={GUN}>
          <B />
        </Sequence>
      )
    })}
    <Sequence from={GIRIS + GUNLER.length * GUN}>
      <Kapanis />
    </Sequence>
    {ses && <Audio src={staticFile("hafta/ses.wav")} />}
  </AbsoluteFill>
  )
}
