// "Bu hangi yılbaşı şarkısı?" (Reels, 1080×1920, 31 Aralık, 22,5 sn). Jingle Bells nakaratının ilk dört ölçüsü (J. Pierpont,
// 1857; telifsiz), Do majör. Akış: soru ilk karede ve 3 sn sessiz okuma, melodi çalar (notalar sırayla yanar), cevap ve
// nota adları, "ilk 7 nota aynı, şarkıyı ritmi tanıtır" (ilk iki ölçü yalnız vuruşla), kapanış. 120 BPM, vuruş 15 kare;
// ses ses/yilbasi.py, zamanlar aynı. Logo yalnız kapanışta.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Imza, Konfeti } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif, yay } from "./Hafta.jsx"

const V = 15
const OKU = 105 // sessiz okuma: 3 sn geri sayım + yarım saniye
const CAL = 16 * V // dört ölçü
const CEVAP = 90
const NEDEN = 150
const KAPANIS = 90
export const YILBASI_SURE = OKU + CAL + CEVAP + NEDEN + KAPANIS

/** [nota adı, portedeki basamak (Mi4 = 0), vuruş, süre] */
const NOTALAR = [
  ["Mi", 0, 0, 1], ["Mi", 0, 1, 1], ["Mi", 0, 2, 2],
  ["Mi", 0, 4, 1], ["Mi", 0, 5, 1], ["Mi", 0, 6, 2],
  ["Mi", 0, 8, 1], ["Sol", 2, 9, 1], ["Do", -2, 10, 1.5], ["Re", -1, 11.5, 0.5],
  ["Mi", 0, 12, 4],
]

/** Portenin bir satırı: iki ölçü. `aktif` çalan notanın sırası (0–10), `vurgu` amber kalan notalar, `alt` notaların altındaki yazı */
const Satir = ({ y, ilk, aktif = -1, vurgu = [], alt, sp = 38, w = 920 }) => {
  const y0 = 90
  const bas = ilk ? 0 : 8
  const sol = ilk ? 230 : 150
  const olcuW = (w - sol) / 2
  const kal = 0.12 * sp
  const notalar = NOTALAR.map((n, i) => [...n, i]).filter(([, , v]) => v >= bas && v < bas + 8)
  // Ölçü sınırları ve her notanın payı: süreyle orantılı değil, yan yana notalar ve altlarındaki yazılar sıkışmasın
  const orta = ilk ? sol + olcuW - 14 : w - 210
  const pay = (dd) => (dd >= 2 ? 1.25 : dd === 1.5 ? 1.3 : dd === 0.5 ? 1.05 : 1)
  const yerX = (v) => {
    const o = Math.floor((v - bas) / 4)
    const [x0, x1] = o ? [orta, w] : [sol, orta]
    const ol = notalar.filter((n) => Math.floor((n[2] - bas) / 4) === o)
    if (ol.length === 1) return x0 + 70
    const top = ol.reduce((a, n) => a + pay(n[3]), 0)
    let x = x0
    for (const n of ol) {
      const g = (pay(n[3]) / top) * (x1 - x0)
      if (n[2] === v) return x + g / 2 - 0.59 * sp
      x += g
    }
  }
  return (
    <div style={{ position: "absolute", left: 30, top: y, width: w, height: 400 }}>
      <svg width={w} height={400} style={{ position: "absolute", inset: 0, overflow: "visible" }}>
        {[0, 1, 2, 3, 4].map((i) => <rect key={i} x={0} y={y0 + i * sp - 2} width={w} height={4} rx={2} fill={M.text} opacity=".75" />)}
        <Glif ad="gClef" x={12} y={y0 + 3 * sp} sp={sp} fill={M.text} />
        {ilk && [1, 3].map((k) => <Glif key={k} ad="timeSig4" x={140} y={y0 + k * sp} sp={sp} fill={M.text} />)}
        {[orta, w - 5].map((x) => <rect key={x} x={x} y={y0} width={5} height={4 * sp} fill={M.text} opacity=".75" />)}
        {notalar.map(([, b, v, d, i]) => {
          const x = yerX(v), ny = y0 + 4 * sp - (b * sp) / 2
          const renk = i === aktif || vurgu.includes(i) ? M.amberYazi : M.text
          const ustu = ny - 3.4 * sp
          return (
            <g key={i}>
              {b <= -2 && <rect x={x - 0.4 * sp} y={y0 + 5 * sp - 2} width={2 * sp} height={4} rx={2} fill={M.text} />}
              <Glif ad={d >= 4 ? "noteheadWhole" : d >= 2 ? "noteheadHalf" : "noteheadBlack"} x={x} y={ny} sp={sp} fill={renk} />
              {d < 4 && <rect x={x + 1.18 * sp - kal} y={ustu} width={kal} height={ny - ustu - 0.17 * sp} fill={renk} />}
              {d === 0.5 && <Glif ad="flag8thUp" x={x + 1.18 * sp - kal} y={ustu} sp={sp} fill={renk} />}
              {d === 1.5 && <Glif ad="augmentationDot" x={x + 1.6 * sp} y={y0 + 4.5 * sp} sp={sp} fill={renk} />}
            </g>
          )
        })}
      </svg>
      {alt &&
        notalar.map(([ad, , v, d, i]) => (
          <div key={i} style={{ position: "absolute", left: yerX(v) + 0.59 * sp, top: y0 + 6 * sp, transform: "translateX(-50%)", ...yaz(alt === "ad" ? 42 : 36, vurgu.includes(i) || i === aktif ? M.amberYazi : M.ikincil, { letterSpacing: "-0.01em" }) }}>
            {alt === "ad" ? ad : d === 2 ? "uzun" : "kısa"}
          </div>
        ))}
    </div>
  )
}

const Kart = ({ top, h, children }) => <div style={{ position: "absolute", left: 50, right: 50, top, height: h, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>{children}</div>
const Baslik = () => (
  <div style={{ position: "absolute", left: 64, right: 64, top: 300, ...yaz(112) }}>
    Bu hangi
    <br />
    <span style={{ color: M.mor400 }}>yılbaşı şarkısı?</span>
  </div>
)
const Alt = ({ children, o = 1, renk }) => <div style={{ position: "absolute", left: 70, right: 70, top: 1480, textAlign: "center", ...govde(50, renk), opacity: o }}>{children}</div>
const calan = (vurus, son = 99) => NOTALAR.findIndex(([, , v, d]) => v < son && vurus >= v && vurus < v + d * 0.92)

const Melodi = ({ aktif, vurgu, alt }) => (
  <Kart top={640} h={780}>
    <Satir y={0} ilk aktif={aktif} vurgu={vurgu} alt={alt} />
    <Satir y={380} aktif={aktif} vurgu={vurgu} alt={alt} />
  </Kart>
)

const Oku = () => {
  const f = useCurrentFrame()
  const sn = Math.max(1, 3 - Math.floor(f / 30))
  return (
    <AbsoluteFill>
      <Baslik />
      <div style={{ position: "absolute", left: 70, top: 560, ...govde(46) }}>İlk 7 notası aynı. Önce içinden oku.</div>
      <Melodi />
      <div style={{ position: "absolute", left: 0, right: 0, top: 1450, textAlign: "center", ...yaz(170, M.mor600), transform: `scale(${1 + 0.2 * Math.exp(-(f % 30) / 5)})`, opacity: f < 90 ? 1 : 0 }}>{sn}</div>
    </AbsoluteFill>
  )
}

const Cal = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Baslik />
      <div style={{ position: "absolute", left: 70, top: 560, ...govde(46) }}>Şimdi dinle.</div>
      <Melodi aktif={calan(f / V)} />
      <Alt o={interpolate(f, [8 * V, 8 * V + 10], [0, 1], cl)}>Buldun mu?</Alt>
    </AbsoluteFill>
  )
}

const Cevap = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, right: 64, top: 360, ...yaz(160, M.mor400), transform: `scale(${0.8 + 0.2 * yay(f, 0)})`, transformOrigin: "left center" }}>Jingle Bells</div>
      <div style={{ position: "absolute", left: 70, top: 560, ...govde(46) }}>Nakaratının ilk dört ölçüsü.</div>
      <Melodi vurgu={[0, 1, 2, 3, 4, 5, 6]} alt="ad" />
      <Alt o={yay(f, 20)}>İlk 7 nota hep Mi.</Alt>
    </AbsoluteFill>
  )
}

const Neden = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 40}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, right: 50, top: 360, ...yaz(116), ...g(0) }}>
        Tek nota yetti.
        <br />
        <span style={{ color: M.mor400 }}>Çünkü ritmi var.</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 640, ...govde(50), ...g(6) }}>Şimdi yalnız ritmini dinle, yine tanırsın.</div>
      <Kart top={820} h={440}>
        <Satir y={10} ilk aktif={calan((f - 2 * V) / V, 8)} alt="sure" />
      </Kart>
      <div style={{ position: "absolute", left: 70, right: 70, top: 1340, textAlign: "center", ...govde(50), ...g(6 * V) }}>
        Bir şarkıyı yalnız notaları değil,
        <br />
        notaların süresi de tanıtır.
      </div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <Konfeti f={f} an={0} y={700} n={70} />
      <div style={{ position: "absolute", left: 64, top: 420, ...yaz(170), transform: `scale(${yay(f, 0)})`, transformOrigin: "left center" }}>
        Mutlu
        <br />
        <span style={{ color: M.mor400 }}>yıllar!</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 90, top: 820, ...govde(56), opacity: o(12) }}>2027'de her gün bir tur çöz.</div>
      <Logo x={70} y={1060} boy={130} s={yay(f, 24)} />
      <Ad x={220} y={1070} size={110} />
      <div style={{ opacity: o(32) }}>
        <Magaza y={1260} takip={false} />
      </div>
    </AbsoluteFill>
  )
}

const SIRA = [[Oku, OKU], [Cal, CAL], [Cevap, CEVAP], [Neden, NEDEN], [Kapanis, KAPANIS]]
const Etiket = () => <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>ÖNCE OKU, SONRA DİNLE</div>

export const YilbasiReels = ({ ses = true }) => {
  let t = 0
  return (
    <Kabuk>
      {SIRA.map(([Sahne, sure], i) => {
        const from = t
        t += sure
        return (
          <Sequence key={i} from={from} durationInFrames={sure}>
            <Sahne />
          </Sequence>
        )
      })}
      <Etiket />
      <Imza />
      {ses && <Audio src={staticFile("yilbasi/yilbasi.wav")} />}
    </Kabuk>
  )
}

/** Kapak: logo ve cevap yok; soru ve melodi (y 240–1680) */
export const YilbasiKapak = () => (
  <Kabuk>
    <Baslik />
    <div style={{ position: "absolute", left: 70, top: 560, ...govde(46) }}>İlk 7 notası aynı. Okuyabilir misin?</div>
    <Melodi />
  </Kabuk>
)
