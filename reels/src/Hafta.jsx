// "Pazartesiden pazartesiye" tanıtımı (~33 sn), Risograph stili (Lemo-Opuscar'ın risograph rehberinden dil; kod bizim):
// sade riso: kâğıt zemin, mor mürekkep, sarı her sahnede tek vurgu; sahne başına kadrajdan taşan tek dev şekil ve tek
// büyük kelime. Haftanın her günü bir özellik, her gün gamın bir notası (Do → Do). Uygulama ekranı, stok ya da yapay
// zekâ görseli yok. Storyboard v2: 3 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame, Easing } from "remotion"
import { logoMark } from "../../scripts/reels/marka.mjs"

const R = { paper: "#F4EEE2", mor: "#765BA7", sari: "#FFE800" }
const ease = Easing.out(Easing.cubic)
const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }

export const GIRIS = 75
export const GUN = 99
export const KAPANIS = 120
export const GUNLER = ["pzt", "sal", "car", "per", "cum", "cmt", "paz", "pzt2"]
export const HAFTA_SURE = GIRIS + GUNLER.length * GUN + KAPANIS

const fonts = `
@font-face{font-family:Bric;font-weight:800;src:url(${staticFile("fonts/Bricolage_800_latin.woff2")}) format("woff2");unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD}
@font-face{font-family:Bric;font-weight:800;src:url(${staticFile("fonts/Bricolage_800_latinext.woff2")}) format("woff2");unicode-range:U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+1E00-1E9F}
@font-face{font-family:Mono;font-weight:500;src:url(${staticFile("fonts/JetBrainsMono_500Medium.ttf")})}`

// MARK: Riso parçaları

/** Kalıp: bir mürekkebin katmanı; üstüne binen mürekkeple çarpılır (overprint), sahne başına sabit kayma */
const Kalip = ({ children, dx = 0, dy = 0, tekme = 0 }) => {
  const f = useCurrentFrame()
  // Tekme: vurguda 10 px kayar, ~0,25 sn'de hafif salınarak yerine döner
  const k = tekme ? Math.exp(-(f - tekme) / 4) * Math.cos((f - tekme) / 1.6) * (f >= tekme ? 10 : 0) : 0
  return <AbsoluteFill style={{ transform: `translate(${dx + k}px, ${dy - k * 0.6}px)`, mixBlendMode: "multiply" }}>{children}</AbsoluteFill>
}

/** Yarım ton: kâğıda sabit nokta ızgarası (yoğunluk 0–1 → nokta yarıçapı) */
const nokta = (renk, yog, adim = 10, aci = 0) =>
  `radial-gradient(circle at center, ${renk} ${Math.round(yog * 48)}%, transparent ${Math.round(yog * 48) + 6}%) 0 0/${adim}px ${adim}px`

/** Silindir: kalıp yukarıdan aşağı bir kenarla basılır (yeni mürekkep sahneye böyle gelir) */
const Silindir = ({ children, bas = 0, sure = 10 }) => {
  const f = useCurrentFrame()
  const p = interpolate(f, [bas, bas + sure], [100, 0], { ...cl, easing: ease })
  return <AbsoluteFill style={{ clipPath: `inset(0 0 ${p}% 0)` }}>{children}</AbsoluteFill>
}

/** Kâğıt dokusu ve mürekkep tanesi: her karede üçte biri yeniden atılır */
const Tane = () => {
  const f = useCurrentFrame()
  const seed = Math.floor(f / 3) % 7
  return (
    <AbsoluteFill style={{ mixBlendMode: "multiply", opacity: 0.5, pointerEvents: "none" }}>
      <svg width="1080" height="1920">
        <filter id={`t${seed}`}>
          <feTurbulence type="fractalNoise" baseFrequency=".85" numOctaves="2" seed={seed} />
          <feColorMatrix values="0 0 0 0 .55  0 0 0 0 .5  0 0 0 0 .45  0 0 0 -2.2 1.15" />
        </filter>
        <rect width="1080" height="1920" filter={`url(#t${seed})`} />
      </svg>
    </AbsoluteFill>
  )
}

/** Çift vuruş yazı: sarı kalıp kayık, mor kalıp yerinde */
const Svg = ({ children }) => (
  <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
    {children}
  </svg>
)
const yaz = (size, renk = R.mor, extra = {}) => ({ fontFamily: "Bric", fontWeight: 800, fontSize: size, lineHeight: 0.9, letterSpacing: "-0.04em", color: renk, ...extra })
const mono = (size, renk = R.mor) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.18em", color: renk })

/** Gün sahnesi: üstte küçük gün etiketi, ortada dev şekil (children), altta tek büyük kelime ve küçük satır */
const Gun = ({ ad, no, kelime, satir, children }) => {
  const f = useCurrentFrame()
  const k = interpolate(f, [4, 14], [100, 0], { ...cl, easing: ease })
  const s = interpolate(f, [12, 20], [0, 1], cl)
  return (
    <AbsoluteFill>
      <Silindir sure={8}>{children}</Silindir>
      <Kalip>
        <div style={{ position: "absolute", left: 80, right: 80, top: 130, display: "flex", justifyContent: "space-between", ...mono(34) }}>
          <span>{ad}</span>
          <span>{no}</span>
        </div>
        <div style={{ position: "absolute", left: 66, top: 1330, ...yaz(250), clipPath: `inset(0 ${k}% 0 0)` }}>{kelime}</div>
        <div style={{ position: "absolute", left: 80, top: 1580, ...yaz(50, R.mor, { letterSpacing: "-0.01em", lineHeight: 1.1 }), opacity: s }}>{satir}</div>
      </Kalip>
    </AbsoluteFill>
  )
}

// MARK: Günler (her birinde sarı tek yerde)

const Pzt = () => {
  const f = useCurrentFrame()
  const n = Math.max(0, Math.floor((f - 10) / 3))
  const kod = "K7M-2QX"
  const g = (i) => (i < n ? 1 : 0)
  return (
    <Gun ad="PAZARTESİ" no="1/7" kelime="Kod." satir="Öğretmenin ödevi tek kodda.">
      <Kalip>
        <div style={{ position: "absolute", left: 60, top: 330, ...mono(420), letterSpacing: "-0.02em", lineHeight: 1.05 }}>
          {[...kod.slice(0, 3)].map((c, i) => <span key={i} style={{ opacity: g(i) }}>{c}</span>)}
          <br />
          {[...kod.slice(4)].map((c, i) => <span key={i} style={{ opacity: g(i + 4), color: R.sari }}>{c}</span>)}
        </div>
      </Kalip>
    </Gun>
  )
}

const Sal = () => {
  const f = useCurrentFrame()
  const y = interpolate(f, [6, 22], [-300, 0], { ...cl, easing: Easing.out(Easing.back(1.2)) })
  return (
    <Gun ad="SALI" no="2/7" kelime="Nota." satir="Sol anahtarında, Fa anahtarında.">
      <Kalip>
        <Svg>
          {[...Array(5)].map((_, i) => <rect key={i} x="0" y={560 + i * 130} width="1080" height="10" fill={R.mor} />)}
          <g transform={`translate(0 ${y})`}>
            <rect x="800" y="-40" width="34" height="900" fill={R.mor} />
            <ellipse cx="560" cy="890" rx="290" ry="200" transform="rotate(-22 560 890)" fill={R.sari} />
          </g>
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Car = () => {
  const f = useCurrentFrame()
  const a = Math.sin((f / 30) * Math.PI * (66 / 60)) * 24 // 66 BPM
  return (
    <Gun ad="ÇARŞAMBA" no="3/7" kelime="Ritim." satir="Dinle, sonra sen tut.">
      <Kalip>
        <Svg>
          <polygon points="140,1290 940,1290 700,300 380,300" fill={R.mor} />
          <g transform={`rotate(${a} 540 1240)`}>
            <rect x="528" y="180" width="24" height="1080" rx="12" fill={R.paper} />
            <rect x="480" y="520" width="120" height="80" rx="10" fill={R.sari} />
          </g>
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Per = () => {
  const f = useCurrentFrame()
  return (
    <Gun ad="PERŞEMBE" no="4/7" kelime="Kulak." satir="Duy, tanı, bul.">
      <Kalip>
        <Svg>
          {[0, 1, 2, 3, 4].map((i) => {
            const r = 60 + i * 110 + ((f * 4) % 110)
            return r < 520 ? <circle key={i} cx="0" cy="780" r={r} fill="none" stroke={i === 2 ? R.sari : R.mor} strokeWidth="40" /> : null
          })}
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Cum = () => {
  const f = useCurrentFrame()
  const d = interpolate(f, [6, 24], [220, 0], { ...cl, easing: ease })
  return (
    <Gun ad="CUMA" no="5/7" kelime="Oyun." satir="Arkadaşına meydan oku.">
      <Kalip dx={4} dy={-3}>
        <div style={{ position: "absolute", left: -320 - d, top: 320, width: 900, height: 900, borderRadius: "50%", background: R.sari }} />
      </Kalip>
      <Kalip tekme={24}>
        <div style={{ position: "absolute", left: 500 + d, top: 320, width: 900, height: 900, borderRadius: "50%", background: nokta(R.mor, 0.9, 12) }} />
      </Kalip>
    </Gun>
  )
}

const Cmt = () => {
  const f = useCurrentFrame()
  return (
    <Gun ad="CUMARTESİ" no="6/7" kelime="Seri." satir="6 gün · +20 XP · Yeni ünvan: Çırak">
      <Kalip tekme={30}>
        <div style={{ position: "absolute", left: 120, top: 40, ...yaz(1500, R.sari, { lineHeight: 0.85 }) }}>6</div>
      </Kalip>
    </Gun>
  )
}

const Paz = () => {
  const f = useCurrentFrame()
  const uc = interpolate(f, [30, 70], [0, -260], { ...cl, easing: Easing.in(Easing.cubic) })
  const boy = [0.45, 0.7, 0.35, 0.8, 0.6, 0.9, 1]
  return (
    <Gun ad="PAZAR" no="7/7" kelime="Rapor." satir="Haftalık raporun öğretmenine.">
      <Kalip>
        <Svg>
          <g transform={`translate(0 ${uc})`}>
            <rect x="490" y="200" width="100" height="760" fill={R.mor} />
            <polygon points="540,60 820,380 260,380" fill={R.mor} />
          </g>
          {boy.map((b, i) => <rect key={i} x={80 + i * 136} y={1250 - b * 220 * interpolate(f, [4 + i * 2, 18 + i * 2], [0, 1], cl)} width="96" height={b * 220 * interpolate(f, [4 + i * 2, 18 + i * 2], [0, 1], cl)} fill={i === 6 ? R.sari : R.mor} />)}
        </Svg>
      </Kalip>
    </Gun>
  )
}

/** Yukarıdan bakılan dev piyano tuşları; biri (logodaki gibi) sarı */
const Pzt2 = () => (
  <Gun ad="PAZARTESİ" no="1/7" kelime="Ders." satir="Bu sefer hazırsın.">
    <Kalip>
      <Svg>
        {[...Array(5)].map((_, i) => <rect key={i} x={-60 + i * 250} y="280" width="236" height="1000" fill={i === 2 ? R.sari : "none"} stroke={R.mor} strokeWidth="14" />)}
        {[0, 1, 3].map((i) => <rect key={i} x={-60 + i * 250 + 170} y="280" width="146" height="600" fill={R.mor} />)}
      </Svg>
    </Kalip>
  </Gun>
)

// MARK: Giriş ve kapanış

const Giris = () => {
  const f = useCurrentFrame()
  const k = interpolate(f, [18, 30], [100, 0], { ...cl, easing: ease })
  return (
    <AbsoluteFill>
      <Kalip dx={5} dy={-3}>
        <div style={{ position: "absolute", left: 0, top: 860, width: 1000, height: 170, background: R.sari, clipPath: `inset(0 ${k}% 0 0)` }} />
      </Kalip>
      <Kalip>
        <div style={{ position: "absolute", left: 80, right: 80, top: 130, ...mono(34) }}>7 GÜN · 1 DERS</div>
        <div style={{ position: "absolute", left: 66, top: 715, ...yaz(150), opacity: f >= 4 ? 1 : 0 }}>Pazartesiden</div>
        <div style={{ position: "absolute", left: 66, top: 870, ...yaz(150), opacity: f >= 18 ? 1 : 0 }}>pazartesiye.</div>
      </Kalip>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Silindir sure={12}>
        <Kalip>
          <div style={{ position: "absolute", left: 66, top: 640 }} dangerouslySetInnerHTML={{ __html: logoMark(220) }} />
          <div style={{ position: "absolute", left: 66, top: 900, ...yaz(230) }}>Solfado</div>
        </Kalip>
      </Silindir>
      <Kalip>
        <div style={{ position: "absolute", left: 80, top: 1180, ...yaz(64, R.mor, { letterSpacing: "-0.02em" }), opacity: f > 16 ? 1 : 0 }}>Çok yakında App Store'da</div>
        <div style={{ position: "absolute", left: 80, top: 1270, ...mono(26), opacity: f > 26 ? 0.85 : 0 }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
      </Kalip>
    </AbsoluteFill>
  )
}

const BILESEN = { pzt: Pzt, sal: Sal, car: Car, per: Per, cum: Cum, cmt: Cmt, paz: Paz, pzt2: Pzt2 }

export const Hafta = ({ ses = true }) => (
  <AbsoluteFill style={{ background: R.paper }}>
    <style>{fonts}</style>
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
    <Tane />
    {ses && <Audio src={staticFile("hafta/ses.wav")} />}
  </AbsoluteFill>
)
