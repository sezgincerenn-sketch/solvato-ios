// "Bu hangi yılbaşı şarkısı?" (Reels, 1080×1920, 31 Aralık, 23,3 sn). Jingle Bells nakaratı (J. Pierpont,
// 1857; telifsiz), Do majör. v2 (Ceren: ilk hali yılbaşı için sıkıcıydı): gece, kar, ışık zinciri; notalar ampul, çaldıkça
// yanıp yanık kalır. Akış: soru ve yılbaşı geri sayımı (sessiz okuma), ilk dört ölçü, cevapla birlikte nakaratın sonu
// (Ceren, 31 Aralık: şarkı yarıda kesilmesin), "kısa kısa uzun" dev ışıklarla,
// havai fişekli kapanış. 150 BPM, vuruş 12 kare; ses ses/yilbasi.py, zamanlar aynı. Logo yalnız kapanışta.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { cl, yaz, mono, govde, Logo, rastgele } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { TEMA, Glif, yay, fonts } from "./Hafta.jsx"

const M = TEMA.koyu
const V = 12
const OKU = 90
const CAL = 16 * V
const CEVAP = 16 * V // nakaratın son dört ölçüsü
const NEDEN = 135
const KAPANIS = 90
export const YILBASI_SURE = OKU + CAL + CEVAP + NEDEN + KAPANIS
const ISIK = ["#FBBF24", "#A78BFA", "#F8FAFC", "#7C3AED"]

/** [nota adı, portedeki basamak (Mi4 = 0), vuruş, süre] */
const NOTALAR = [
  ["Mi", 0, 0, 1], ["Mi", 0, 1, 1], ["Mi", 0, 2, 2],
  ["Mi", 0, 4, 1], ["Mi", 0, 5, 1], ["Mi", 0, 6, 2],
  ["Mi", 0, 8, 1], ["Sol", 2, 9, 1], ["Do", -2, 10, 1.5], ["Re", -1, 11.5, 0.5],
  ["Mi", 0, 12, 4],
  ["Fa", 1, 16, 1], ["Fa", 1, 17, 1], ["Fa", 1, 18, 1.5], ["Fa", 1, 19.5, 0.5],
  ["Fa", 1, 20, 1], ["Mi", 0, 21, 1], ["Mi", 0, 22, 1], ["Mi", 0, 23, 0.5], ["Mi", 0, 23.5, 0.5],
  ["Sol", 2, 24, 1], ["Sol", 2, 25, 1], ["Fa", 1, 26, 1], ["Re", -1, 27, 1],
  ["Do", -2, 28, 4],
]

/** Kar: üç derinlik; yazının arkasında kalır */
const Kar = () => {
  const f = useCurrentFrame()
  return (
    <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
      {[...Array(70)].map((_, i) => {
        const d = 1 + (i % 3)
        const y = (rastgele(i, 1) * 1960 + f * d * 1.5) % 1960
        const x = rastgele(i, 2) * 1080 + Math.sin(f / 30 + i) * 14
        return <circle key={i} cx={x} cy={y - 20} r={1.6 + d * 1.7} fill="#F8FAFC" opacity={0.12 + d * 0.13} />
      })}
    </svg>
  )
}

/** Üstteki ışık zinciri: ampuller vuruşla sırayla parlar */
const Zincir = () => {
  const f = useCurrentFrame()
  const y = (x) => 70 + 80 * Math.sin((((x + 60) % 400) / 400) * Math.PI)
  const yol = [...Array(109)].map((_, i) => `${i ? "L" : "M"}${i * 10} ${y(i * 10)}`).join("")
  return (
    <svg width="1080" height="260" style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }}>
      <path d={yol} fill="none" stroke="#475569" strokeWidth="5" />
      {[...Array(13)].map((_, i) => {
        const x = 30 + i * 85
        const c = ISIK[i % 4]
        const on = Math.floor(f / V) % 2 === i % 2 ? 1 : 0.35
        return (
          <g key={i} opacity={0.4 + 0.6 * on}>
            <circle cx={x} cy={y(x) + 34} r={44} fill={c} opacity={0.2 * on} />
            <rect x={x - 8} y={y(x) - 4} width={16} height={16} rx={4} fill="#475569" />
            <ellipse cx={x} cy={y(x) + 32} rx={16} ry={22} fill={c} />
          </g>
        )
      })}
    </svg>
  )
}

/** Gece porte satırı (iki ölçü). `yanik`: yanan nota sayısı, `aktif`: çalan nota */
const Satir = ({ y, bas, aktif = -1, yanik = 0, alt }) => {
  const f = useCurrentFrame()
  const sp = 44, w = 1080, y0 = 90
  const ilk = bas === 0
  const sol = ilk ? 290 : bas === 16 ? 190 : 210
  const orta = { 0: 665, 8: 850, 16: 645, 24: 850 }[bas]
  const son = 1040
  const kal = 0.13 * sp
  const notalar = NOTALAR.map((n, i) => [...n, i]).filter(([, , v]) => v >= bas && v < bas + 8)
  // Yan yana iki sekizlik kirişle bağlanır
  const cift = (v) => [0, 0.5].every((k) => notalar.some((n) => n[2] === Math.floor(v) + k && n[3] === 0.5))
  const pay = ([, , v, d]) => cift(v) ? 1 : (d >= 2 ? 1.25 : d === 1.5 ? 1.3 : d === 0.5 ? (bas === 16 ? 1.5 : 1.05) : 1)
  const yerX = (v) => {
    const o = Math.floor((v - bas) / 4)
    const [x0, x1] = o ? [orta, son] : [sol, orta]
    const ol = notalar.filter((n) => Math.floor((n[2] - bas) / 4) === o)
    if (ol.length === 1) return x0 + 70
    const top = ol.reduce((a, n) => a + pay(n), 0)
    let x = x0
    for (const n of ol) {
      const g = (pay(n) / top) * (x1 - x0)
      if (n[2] === v) return x + g / 2 - 0.59 * sp
      x += g
    }
  }
  return (
    <div style={{ position: "absolute", left: 0, top: y, width: w, height: 400 }}>
      <svg width={w} height={400} style={{ position: "absolute", inset: 0, overflow: "visible" }}>
        {[0, 1, 2, 3, 4].map((i) => <rect key={i} x={0} y={y0 + i * sp - 2} width={w} height={4} fill={M.mor400} opacity=".6" />)}
        <Glif ad="gClef" x={56} y={y0 + 3 * sp} sp={sp} fill={M.text} />
        {ilk && [1, 3].map((k) => <Glif key={k} ad="timeSig4" x={196} y={y0 + k * sp} sp={sp} fill={M.text} />)}
        <rect x={orta} y={y0} width={5} height={4 * sp} fill={M.mor400} opacity=".6" />
        {notalar.map(([, b, v, d, i]) => {
          const x = yerX(v), ny = y0 + 4 * sp - (b * sp) / 2
          const on = i < yanik
          const cal = i === aktif
          const renk = on ? M.amber : M.text
          const ustu = ny - 3.4 * sp
          const cx = x + 0.59 * sp
          return (
            <g key={i}>
              {on && <circle cx={cx} cy={ny} r={(cal ? 92 : 56) + 4 * Math.sin(f / 5 + i)} fill="url(#ampul)" />}
              {b <= -2 && <rect x={x - 0.4 * sp} y={y0 + 5 * sp - 2} width={2 * sp} height={4} fill={M.mor400} />}
              <Glif ad={d >= 4 ? "noteheadWhole" : d >= 2 ? "noteheadHalf" : "noteheadBlack"} x={x} y={ny} sp={sp} fill={renk} />
              {d < 4 && <rect x={x + 1.18 * sp - kal} y={ustu} width={kal} height={ny - ustu - 0.17 * sp} fill={renk} />}
              {d === 0.5 && !cift(v) && <Glif ad="flag8thUp" x={x + 1.18 * sp - kal} y={ustu} sp={sp} fill={renk} />}
              {cift(v) && v % 1 === 0 && <rect x={x + 1.18 * sp - kal} y={ustu} width={yerX(v + 0.5) - x + kal} height={0.5 * sp} fill={renk} />}
              {d === 1.5 && <Glif ad="augmentationDot" x={x + 1.6 * sp} y={b % 2 ? ny : ny - sp / 2} sp={sp} fill={renk} />}
            </g>
          )
        })}
        <defs>
          <radialGradient id="ampul">
            <stop offset="0" stopColor="#FBBF24" stopOpacity=".65" />
            <stop offset="1" stopColor="#FBBF24" stopOpacity="0" />
          </radialGradient>
        </defs>
      </svg>
      {alt &&
        notalar.map(([ad, , v, , i]) => (
          <div key={i} style={{ position: "absolute", left: yerX(v) + 0.59 * sp, top: y0 + 6.1 * sp, transform: "translateX(-50%)", ...yaz(50, i < yanik ? M.amber : M.ikincil, { letterSpacing: "-0.01em" }) }}>
            {ad}
          </div>
        ))}
    </div>
  )
}

const Baslik = () => (
  <div style={{ position: "absolute", left: 64, right: 40, top: 330, ...yaz(136, M.text) }}>
    Bu hangi
    <br />
    <span style={{ color: M.amber }}>yılbaşı şarkısı?</span>
  </div>
)
const Melodi = ({ aktif, yanik, alt, bas = 0 }) => (
  <>
    <Satir y={730} bas={bas} aktif={aktif} yanik={yanik} alt={alt} />
    <Satir y={1100} bas={bas + 8} aktif={aktif} yanik={yanik} alt={alt} />
  </>
)
const AltYazi = ({ children, o = 1, top = 1500 }) => <div style={{ position: "absolute", left: 70, right: 70, top, textAlign: "center", ...yaz(76, M.text), opacity: o }}>{children}</div>
const calan = (vurus) => NOTALAR.findIndex(([, , v, d]) => vurus >= v && vurus < v + d * 0.9)

const Oku = () => {
  const f = useCurrentFrame()
  const sn = 3 - Math.floor(f / 30)
  const p = (f % 30) / 30
  return (
    <AbsoluteFill>
      <Baslik />
      <div style={{ position: "absolute", left: 70, top: 630, ...govde(52, M.ikincil) }}>Notalardan bul, sonra dinle.</div>
      <Melodi yanik={0} />
      <svg width="260" height="260" style={{ position: "absolute", left: 410, top: 1450 }}>
        <circle cx="130" cy="130" r="112" fill="rgba(8,15,30,.6)" stroke={M.mor600} strokeWidth="14" />
        <circle cx="130" cy="130" r="112" fill="none" stroke={M.amber} strokeWidth="14" strokeLinecap="round" strokeDasharray={`${(1 - p) * 704} 704`} transform="rotate(-90 130 130)" />
      </svg>
      <div style={{ position: "absolute", left: 410, width: 260, top: 1505, textAlign: "center", ...yaz(150, M.text), transform: `scale(${1 + 0.25 * Math.exp(-p * 6)})` }}>{sn}</div>
    </AbsoluteFill>
  )
}

const Cal = () => {
  const f = useCurrentFrame()
  const vurus = f / V
  const yanik = NOTALAR.filter(([, , v]) => v < 16 && vurus >= v).length
  return (
    <AbsoluteFill>
      <Baslik />
      <Melodi aktif={calan(vurus)} yanik={yanik} />
      <AltYazi o={interpolate(f, [8 * V, 8 * V + 8], [0, 1], cl)}>Buldun mu?</AltYazi>
    </AbsoluteFill>
  )
}

const Cevap = () => {
  const f = useCurrentFrame()
  const vurus = 16 + f / V
  const yanik = NOTALAR.filter(([, , v]) => vurus >= v).length
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 0, right: 0, top: 400, textAlign: "center", ...yaz(190, M.amber), textShadow: "0 0 70px rgba(251,191,36,.55)", transform: `scale(${0.6 + 0.4 * yay(f, 0, 8)}) rotate(${-4 * Math.sin(f / 5) * Math.exp(-f / 25)}deg)` }}>Jingle Bells!</div>
      <Melodi bas={16} aktif={calan(vurus)} yanik={yanik} alt />
      <AltYazi o={Math.min(1, yay(f, 14))} top={1590}>Nakaratın sonunu da oku.</AltYazi>
      <AbsoluteFill style={{ background: "#F8FAFC", opacity: interpolate(f, [0, 9], [0.7, 0], cl) }} />
    </AbsoluteFill>
  )
}

/** Dev ışıklar: kısa nota yuvarlak ampul, uzun nota uzun ışık çubuğu; iki ölçü alt alta, vuruşla yanar */
const Neden = () => {
  const f = useCurrentFrame()
  const vurus = f / V - 2
  const isik = (x, y, w, bas, d, yazi) => {
    const on = vurus >= bas
    const n = on ? Math.exp(-(vurus - bas) * 1.6) : 0
    const dol = Math.min(1, Math.max(0, (vurus - bas) / (d * 0.85)))
    return (
      <div key={bas} style={{ position: "absolute", left: x, top: y, width: w, height: 190, borderRadius: 95, overflow: "hidden", border: `6px solid ${on ? M.amber : M.mor600}`, background: "rgba(46,16,101,.6)", boxShadow: on ? `0 0 ${50 + 70 * n}px rgba(251,191,36,.6)` : "none", transform: `scale(${1 + 0.08 * n})` }}>
        <div style={{ position: "absolute", inset: 0, width: d === 1 ? "100%" : `${dol * 100}%`, background: M.amber, opacity: on ? 1 : 0 }} />
        <div style={{ position: "absolute", inset: 0, display: "grid", placeItems: "center", ...yaz(56, !on ? M.mor400 : d === 1 || dol > 0.6 ? "#0F172A" : M.text, { letterSpacing: "-0.01em" }) }}>{yazi}</div>
      </div>
    )
  }
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, right: 40, top: 330, ...yaz(136, M.text), transform: `translateY(${(1 - yay(f, 0)) * 40}px)` }}>
        Tek notayla
        <br />
        <span style={{ color: M.amber }}>nasıl tanıdın?</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 640, ...govde(52, M.ikincil) }}>İlk 7 nota hep Mi. Yalnız ritmini dinle.</div>
      {[0, 4].flatMap((b, k) => [isik(70, 800 + k * 250, 200, b, 1, "kısa"), isik(300, 800 + k * 250, 200, b + 1, 1, "kısa"), isik(530, 800 + k * 250, 480, b + 2, 2, "uzuuun")])}
      <div style={{ position: "absolute", left: 50, right: 50, top: 1370, textAlign: "center", ...yaz(80, M.text, { lineHeight: 1.1 }), opacity: Math.min(1, yay(f, 6 * V)) }}>
        Şarkıyı notaların
        <br />
        <span style={{ color: M.amber }}>süresi</span> de tanıtır.
      </div>
    </AbsoluteFill>
  )
}

/** Havai fişek: `an` karesinde (x, y)'de açılan ışınlar */
const Fisek = ({ f, an, x, y, r, renk }) => {
  const t = (f - an) / 34
  if (t < 0 || t > 1) return null
  const a = 1 - Math.pow(1 - t, 3)
  return (
    <g opacity={1 - t * t}>
      {[...Array(18)].map((_, i) => {
        const o = (i / 18) * 2 * Math.PI
        const u = r * (i % 2 ? 1 : 0.68)
        const p = (k) => [x + Math.cos(o) * u * k, y + Math.sin(o) * u * k + 60 * t * t]
        const [x1, y1] = p(a * Math.min(0.9, t * 1.1)), [x2, y2] = p(a)
        return (
          <g key={i}>
            <line x1={x1} y1={y1} x2={x2} y2={y2} stroke={renk} strokeWidth={9 * (1 - t * 0.6)} strokeLinecap="round" />
            <circle cx={x2} cy={y2} r={9} fill={i % 2 ? "#F8FAFC" : renk} />
          </g>
        )
      })}
    </g>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
        <Fisek f={f} an={0} x={810} y={520} r={230} renk="#FBBF24" />
        <Fisek f={f} an={12} x={300} y={400} r={110} renk="#A78BFA" />
        <Fisek f={f} an={24} x={890} y={800} r={150} renk="#C4B5FD" />
        <Fisek f={f} an={36} x={700} y={420} r={130} renk="#FBBF24" />
        <Fisek f={f} an={52} x={850} y={580} r={230} renk="#A78BFA" />
      </svg>
      <div style={{ position: "absolute", left: 64, top: 480, ...yaz(210, M.text), transform: `scale(${yay(f, 0, 9)})`, transformOrigin: "left center" }}>
        Mutlu
        <br />
        <span style={{ color: M.amber, textShadow: "0 0 70px rgba(251,191,36,.5)" }}>yıllar!</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 90, top: 940, ...govde(58, M.ikincil), opacity: o(12) }}>2027'de her gün bir tur çöz.</div>
      <Logo x={70} y={1130} boy={130} s={yay(f, 20)} />
      <div style={{ position: "absolute", left: 220, top: 1140, ...yaz(110, M.text) }}>
        Solf<span style={{ color: M.mor400 }}>ado</span>
      </div>
      <div style={{ opacity: o(28) }}>
        <Magaza y={1330} takip={false} android={false} />
        <div style={{ position: "absolute", left: 70, top: 1442, ...mono(24, M.etiket) }}>ÇOK YAKINDA GOOGLE PLAY'DE</div>
      </div>
    </AbsoluteFill>
  )
}

const Gece = ({ children }) => (
  <AbsoluteFill style={{ background: `radial-gradient(130% 70% at 50% 0%, #3B1A7A 0%, ${M.isik} 28%, ${M.bgDeep} 78%)` }}>
    <style>{fonts}</style>
    <Kar />
    {children}
  </AbsoluteFill>
)
const SIRA = [[Oku, OKU], [Cal, CAL], [Cevap, CEVAP], [Neden, NEDEN], [Kapanis, KAPANIS]]

export const YilbasiReels = ({ ses = true }) => {
  let t = 0
  return (
    <Gece>
      <Zincir />
      {SIRA.map(([Sahne, sure], i) => {
        const from = t
        t += sure
        return (
          <Sequence key={i} from={from} durationInFrames={sure}>
            <Sahne />
          </Sequence>
        )
      })}
      <div style={{ position: "absolute", left: 70, top: 250, ...mono(28, M.etiket) }}>ÖNCE OKU, SONRA DİNLE</div>
      <div style={{ position: "absolute", right: 70, top: 250, ...mono(28, M.etiket) }}>@solfado.app</div>
      {ses && <Audio src={staticFile("yilbasi/yilbasi.wav")} />}
    </Gece>
  )
}

/** Kapak: logo ve cevap yok; ışık zinciri 3:4 alanın dışında kalmasın diye aşağıda (y 240–1680) */
export const YilbasiKapak = () => (
  <Gece>
    <div style={{ position: "absolute", left: 0, top: 200 }}>
      <Zincir />
    </div>
    <div style={{ position: "absolute", left: 0, top: 130, width: 1080, height: 1700 }}>
      <Baslik />
      <div style={{ position: "absolute", left: 70, top: 630, ...govde(52, M.ikincil) }}>Notalardan bulabilir misin?</div>
      <Melodi yanik={7} />
    </div>
  </Gece>
)
