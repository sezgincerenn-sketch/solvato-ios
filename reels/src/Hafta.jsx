// "Pazartesiden pazartesiye" tanıtımı (~33 sn), Risograph stili (Lemo-Opuscar'ın risograph rehberinden dil; kod bizim):
// kâğıt zemin, iki mürekkep (mor + sarı) üst üste baskı, yarım ton nokta, kayık kalıp. Haftanın her günü bir özellik;
// her gün gamın bir notası (Do → Do). Uygulama ekranı, stok ya da yapay zekâ görseli yok. Storyboard: 3 Aralık.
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
const Yazi = ({ x = 80, y, size, children, bas = 0, renk = R.mor, w = 920, align = "left" }) => {
  const f = useCurrentFrame()
  const o = f >= bas ? 1 : 0
  const st = { position: "absolute", left: x, top: y, width: w, fontFamily: "Bric", fontWeight: 800, fontSize: size, lineHeight: 0.95, letterSpacing: "-0.03em", textAlign: align, opacity: o }
  return (
    <>
      <Kalip dx={7} dy={5}>
        <div style={{ ...st, color: R.sari }}>{children}</div>
      </Kalip>
      <Kalip>
        <div style={{ ...st, color: renk }}>{children}</div>
      </Kalip>
    </>
  )
}
const Alt = ({ children, bas = 14 }) => {
  const f = useCurrentFrame()
  return (
    <Kalip>
      <div style={{ position: "absolute", left: 80, right: 80, bottom: 250, fontFamily: "Bric", fontWeight: 800, fontSize: 70, lineHeight: 1.05, letterSpacing: "-0.02em", color: R.mor, clipPath: `inset(0 ${interpolate(f, [bas, bas + 10], [100, 0], { ...cl, easing: ease })}% 0 0)` }}>
        {children}
      </div>
    </Kalip>
  )
}

/** Haftanın şeridi: 7 nokta, bugüne kadar olan günler dolu */
const Serit = ({ gun }) => (
  <Kalip>
    <div style={{ position: "absolute", left: 80, bottom: 150, display: "flex", gap: 18 }}>
      {[...Array(7)].map((_, i) => (
        <div key={i} style={{ width: 30, height: 30, borderRadius: 15, border: `4px solid ${R.mor}`, background: i <= gun ? R.mor : "transparent" }} />
      ))}
    </div>
  </Kalip>
)

/** Güneş diski: gün ilerledikçe soldan sağa yürür (zamanın geçişi) */
const Gunes = ({ gun }) => (
  <Kalip dx={-5} dy={3}>
    <div style={{ position: "absolute", left: 60 + gun * 95 - 140, top: 640, width: 560, height: 560, borderRadius: "50%", background: R.sari }} />
  </Kalip>
)

const Gun = ({ ad, gun, alt, children, gunes = true }) => (
  <AbsoluteFill>
    {gunes && <Gunes gun={gun} />}
    <Silindir sure={9}>{children}</Silindir>
    <Yazi y={140} size={176}>{ad}</Yazi>
    <Alt>{alt}</Alt>
    <Serit gun={gun % 7} />
  </AbsoluteFill>
)

const Svg = ({ children }) => (
  <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
    {children}
  </svg>
)

// MARK: Günler

const Kart = ({ kod, x = 140, y = 820, w = 800 }) => {
  const f = useCurrentFrame()
  const n = Math.max(0, Math.floor((f - 16) / 3))
  return (
    <>
      <Kalip dx={14} dy={14}>
        <div style={{ position: "absolute", left: x, top: y, width: w, height: 300, borderRadius: 26, background: nokta(R.mor, 0.45) }} />
      </Kalip>
      <Kalip>
        <div style={{ position: "absolute", left: x, top: y, width: w, height: 300, borderRadius: 26, border: `8px solid ${R.mor}`, background: R.paper, display: "flex", alignItems: "center", justifyContent: "center", fontFamily: "Mono", fontWeight: 500, fontSize: 120, letterSpacing: "0.06em", color: R.mor }}>
          {kod.slice(0, n)}
          <span style={{ color: "transparent" }}>{kod.slice(n)}</span>
        </div>
      </Kalip>
    </>
  )
}

const Pzt = () => (
  <Gun ad="Pazartesi" gun={0} alt={<>Ders günü. Öğretmenin<br />ödevi tek kodda.</>}>
    <Kart kod="K7M-2QX" />
  </Gun>
)

const Sal = () => {
  const f = useCurrentFrame()
  const sp = 46, y0 = 820
  const notalar = [0, 2, 4, 1, 3]
  return (
    <Gun ad="Salı" gun={1} alt={<>Notaları oku.</>}>
      <Kalip>
        <Svg>
          {[...Array(5)].map((_, i) => <rect key={i} x="80" y={y0 + i * sp} width="920" height="7" fill={R.mor} />)}
          {notalar.map((p, i) => {
            const t = interpolate(f, [10 + i * 8, 20 + i * 8], [-160, 0], { ...cl, easing: Easing.out(Easing.back(1.4)) })
            const y = y0 + 4 * sp - p * (sp / 2) + t
            return <ellipse key={i} cx={260 + i * 160} cy={y} rx="34" ry="25" transform={`rotate(-20 ${260 + i * 160} ${y})`} fill={i === 4 ? R.sari : R.mor} stroke={R.mor} strokeWidth="8" opacity={f > 10 + i * 8 ? 1 : 0} />
          })}
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Car = () => {
  const f = useCurrentFrame()
  const a = Math.sin((f / 30) * Math.PI * (66 / 60)) * 26 // 66 BPM metronom
  return (
    <Gun ad="Çarşamba" gun={2} alt={<>Ritmi tut.</>}>
      <Kalip>
        <Svg>
          <polygon points="400,1260 680,1260 600,760 480,760" fill={R.mor} />
          <rect x="420" y="1090" width="240" height="20" fill={R.paper} />
          <g transform={`rotate(${a} 540 1180)`}>
            <rect x="532" y="700" width="16" height="490" rx="8" fill={R.paper} stroke={R.mor} strokeWidth="5" />
            <rect x="510" y="860" width="60" height="44" rx="8" fill={R.sari} stroke={R.mor} strokeWidth="5" />
          </g>
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Per = () => {
  const f = useCurrentFrame()
  return (
    <Gun ad="Perşembe" gun={3} alt={<>Kulağını çalıştır.</>}>
      <Kalip>
        <Svg>
          {[0, 1, 2, 3].map((i) => {
            const r = ((f * 4 + i * 90) % 360) + 60
            return <circle key={i} cx="540" cy="980" r={r} fill="none" stroke={R.mor} strokeWidth={14} opacity={1 - r / 420} />
          })}
          <path d="M440 1000 v-60 a100 100 0 0 1 200 0 v60" fill="none" stroke={R.mor} strokeWidth="26" strokeLinecap="round" />
          <rect x="410" y="980" width="70" height="120" rx="22" fill={R.mor} />
          <rect x="600" y="980" width="70" height="120" rx="22" fill={R.mor} />
        </Svg>
      </Kalip>
    </Gun>
  )
}

const Cum = () => {
  const f = useCurrentFrame()
  const d = interpolate(f, [8, 26], [260, 120], { ...cl, easing: ease })
  return (
    <Gun ad="Cuma" gun={4} gunes={false} alt={<>Arkadaşına meydan oku.</>}>
      <Kalip dx={4} dy={-3}>
        <div style={{ position: "absolute", left: 540 - d - 220, top: 760, width: 440, height: 440, borderRadius: "50%", background: R.sari }} />
      </Kalip>
      <Kalip tekme={26}>
        <div style={{ position: "absolute", left: 540 + d - 220, top: 760, width: 440, height: 440, borderRadius: "50%", background: nokta(R.mor, 0.85, 9) }} />
      </Kalip>
      <Kalip>
        <div style={{ position: "absolute", left: 0, right: 0, top: 1240, textAlign: "center", fontFamily: "Mono", fontWeight: 500, fontSize: 84, letterSpacing: "0.08em", color: R.mor }}>ABCD-EFGH</div>
      </Kalip>
    </Gun>
  )
}

const Cmt = () => {
  const f = useCurrentFrame()
  return (
    <Gun ad="Cumartesi" gun={5} alt={<>Altı günlük seri.<br />Yeni ünvan: Çırak.</>}>
      <Yazi x={80} y={620} size={720} w={600}>6</Yazi>
      <Kalip tekme={40}>
        <div style={{ position: "absolute", left: 560, top: 900, fontFamily: "Mono", fontWeight: 500, fontSize: 60, color: R.mor, opacity: f > 34 ? 1 : 0 }}>+20 XP</div>
      </Kalip>
    </Gun>
  )
}

const Paz = () => {
  const f = useCurrentFrame()
  const boy = [0.5, 0.7, 0.4, 0.8, 0.6, 0.9, 0.3]
  const uc = interpolate(f, [44, 70], [0, -520], { ...cl, easing: Easing.in(Easing.cubic) })
  return (
    <Gun ad="Pazar" gun={6} alt={<>Haftalık raporun<br />öğretmenine.</>}>
      <AbsoluteFill style={{ transform: `translateY(${uc}px) rotate(${uc / -60}deg)` }}>
        <Kalip dx={12} dy={12}>
          <div style={{ position: "absolute", left: 250, top: 700, width: 580, height: 600, borderRadius: 18, background: nokta(R.mor, 0.4) }} />
        </Kalip>
        <Kalip>
          <div style={{ position: "absolute", left: 250, top: 700, width: 580, height: 600, borderRadius: 18, border: `8px solid ${R.mor}`, background: R.paper }} />
          <Svg>
            {boy.map((b, i) => {
              const h = interpolate(f, [6 + i * 3, 20 + i * 3], [0, b * 380], { ...cl, easing: ease })
              return <rect key={i} x={300 + i * 72} y={1240 - h} width="50" height={h} rx="8" fill={i === 6 ? R.sari : R.mor} stroke={R.mor} strokeWidth="6" />
            })}
          </Svg>
        </Kalip>
      </AbsoluteFill>
    </Gun>
  )
}

function piyano(x, y, c) {
  return (
    <>
      <rect x={x} y={y} width="520" height="430" rx="10" fill={c} />
      <rect x={x - 30} y={y + 200} width="580" height="40" fill={c} />
      {[...Array(13)].map((_, i) => <rect key={i} x={x - 18 + i * 43} y={y + 250} width="38" height="70" fill={R.paper} />)}
      <rect x={x + 20} y={y + 430} width="30" height="110" fill={c} />
      <rect x={x + 470} y={y + 430} width="30" height="110" fill={c} />
    </>
  )
}

const Pzt2 = () => (
  <Gun ad="Pazartesi" gun={7} alt={<>Ders günü.<br />Bu sefer hazırsın.</>}>
    <Kalip>
      <Svg>{piyano(280, 760, R.mor)}</Svg>
    </Kalip>
  </Gun>
)

// MARK: Giriş ve kapanış

const Giris = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Kalip dx={-5} dy={3}>
        <div style={{ position: "absolute", left: -140, top: 640, width: 560, height: 560, borderRadius: "50%", background: R.sari, clipPath: `inset(${interpolate(f, [0, 12], [100, 0], { ...cl, easing: ease })}% 0 0 0)` }} />
      </Kalip>
      <Yazi y={330} size={150} bas={4}>Pazartesiden</Yazi>
      <Yazi y={500} size={150} bas={20}>pazartesiye.</Yazi>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Kalip dx={6} dy={-4}>
        <div style={{ position: "absolute", left: 160, top: 420, width: 760, height: 760, borderRadius: "50%", background: R.sari }} />
      </Kalip>
      <Silindir sure={12}>
        <Kalip>
          <div style={{ position: "absolute", left: 0, right: 0, top: 640, display: "flex", justifyContent: "center" }} dangerouslySetInnerHTML={{ __html: logoMark(260) }} />
        </Kalip>
      </Silindir>
      <Yazi y={980} size={150} x={0} w={1080} align="center" bas={8}>Solfado</Yazi>
      <Yazi y={1240} size={72} x={0} w={1080} align="center" bas={20}>Çok yakında App Store'da</Yazi>
      <Kalip>
        <div style={{ position: "absolute", left: 0, right: 0, top: 1350, textAlign: "center", fontFamily: "Bric", fontWeight: 800, fontSize: 38, color: R.mor, opacity: f > 30 ? 0.8 : 0 }}>iPhone ve iPad · ücretsiz · reklamsız</div>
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
