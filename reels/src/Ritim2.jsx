// "Ritimle oku #2" (Reels, 1080×1920, 28 Aralık): Ankara, Karaman, Gelibolu. Kanca "Ankara ile Karaman'ın ritmi aynı
// mı?", 3-2-1 tahmin anı, iki kelime çalınır, cevap kartı (hece sayısı aynı, uzun hecenin yeri farklı), Gelibolu, sonda
// beş şehirle iki karışık ölçü. Kapanış: sırada Bursa ve Sinop (Şehirlerle ritim dersi). 100 BPM, vuruş 18 kare; ses ses/ritim-2.py, zamanlar aynı. Notalar vuruşa göre değil
// hece sayısına göre yerleşir (onaltılıklar sıkışmasın). Logo yalnız kapanışta; kapakta yok.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Logo, Ad, Imza } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif, yay } from "./Hafta.jsx"

const V = 18
const GIRIS = 0 // ayrı açılış yok: soru ilk karede (Ceren, 28 Aralık; ortalama izlenme 8 sn)
const TAHMIN = 90
const CEVAP = 120
const KAPANIS = 90

/** Vuruş içi kalıplar: hecelerin vuruştaki yeri ve ikinci kiriş (onaltılık) aralıkları */
const KALIP = {
  d: { t: [0], ek: [] },
  s: { t: [0, 0.5], ek: [] },
  a: { t: [0, 0.5, 0.75], ek: [[1, 2]] },
  k: { t: [0, 0.25, 0.5], ek: [[0, 1]] },
  g: { t: [0, 0.25, 0.5, 0.75], ek: [[0, 3]] },
}
const HECE = { d: ["Van"], s: ["Tat-", "van"], a: ["An-", "ka-", "ra"], k: ["Ka-", "ra-", "man"], g: ["Ge-", "li-", "bo-", "lu"] }
const agirlik = (t) => Math.max(KALIP[t].t.length, 1.6) + 0.4

/** Ölçünün olayları: [vuruş, nota sırası, süre] */
const olaylar = (olcu) => {
  const ev = []
  olcu.forEach((t, b) => KALIP[t].t.forEach((x) => ev.push(b + x)))
  return ev.map((x, i) => [x, i, (ev[i + 1] ?? olcu.length) - x])
}

/** Tek çizgili ritim satırı. `aktif` çalan notanın sırası, `vurgu` uzun hecenin sırası (sabit amber) */
export const Olcu2 = ({ x, y, w, olcu, aktif = -1, vurgu = -1, sp = 40, cy = 300, h = 520, dortDort = false, bitis = true }) => {
  const sol = dortDort ? 150 : 30
  const toplam = olcu.reduce((a, t) => a + agirlik(t), 0)
  const birim = (w - sol - 40) / toplam
  const bas = 1.18 * sp, sap = 3.4 * sp, kal = 0.11 * sp, kirisH = 0.5 * sp
  const notalar = []
  const gruplar = []
  let x0 = sol
  olcu.forEach((t) => {
    const sw = agirlik(t) * birim
    const n = KALIP[t].t.length
    const adim = sw / n
    const ilk = notalar.length
    KALIP[t].t.forEach((_, i) => notalar.push({ nx: x0 + adim * (i + 0.5) - bas / 2, hece: HECE[t][i], adim }))
    if (n > 1) gruplar.push({ ilk, son: ilk + n - 1, ek: KALIP[t].ek.map(([a, b]) => [ilk + a, ilk + b]) })
    x0 += sw
  })
  const sx = (i) => notalar[i].nx + bas - kal
  return (
    <div style={{ position: "absolute", left: x, top: y, width: w, height: h }}>
      <svg width={w} height={h} style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }}>
        <rect x={0} y={cy - 3} width={w} height={6} rx={3} fill={M.text} opacity=".8" />
        {bitis && <rect x={w - 6} y={cy - 2 * sp} width={6} height={4 * sp} rx={3} fill={M.text} opacity=".8" />}
        {dortDort && (
          <>
            <Glif ad="timeSig4" x={40} y={cy - sp} sp={sp} fill={M.text} />
            <Glif ad="timeSig4" x={40} y={cy + sp} sp={sp} fill={M.text} />
          </>
        )}
        {notalar.map((n, i) => {
          const renk = i === aktif || i === vurgu ? M.amberYazi : M.text
          return (
            <g key={i}>
              <Glif ad="noteheadBlack" x={n.nx} y={cy} sp={sp} fill={renk} />
              <rect x={sx(i)} y={cy - sap} width={kal} height={sap - 0.2 * sp} fill={renk} />
            </g>
          )
        })}
        {gruplar.map((g, k) => (
          <g key={k}>
            <rect x={sx(g.ilk)} y={cy - sap} width={sx(g.son) - sx(g.ilk) + kal} height={kirisH} fill={M.text} />
            {g.ek.map(([a, b], j) => (
              <rect key={j} x={sx(a)} y={cy - sap + 0.75 * sp} width={sx(b) - sx(a) + kal} height={kirisH} fill={M.text} />
            ))}
          </g>
        ))}
      </svg>
      {notalar.map((n, i) => {
        const on = i === aktif || i === vurgu
        return (
          <div key={i} style={{ position: "absolute", left: n.nx + bas / 2, top: cy + 70, transform: `translateX(-50%) scale(${i === aktif ? 1.15 : 1})`, ...yaz(Math.min(54, n.adim * 0.62), on ? M.amberYazi : M.ikincil, { letterSpacing: "-0.01em" }) }}>
            {n.hece}
          </div>
        )
      })}
    </div>
  )
}

/** Çalınan sahneler: `olculer` sırayla çalınır, `tekrar` kez; çalma 2 hazırlık vuruşundan sonra */
const SAHNELER = [
  { olculer: [["a", "a"]], tekrar: 2, kelime: "Ankara.", alt: "1 sekizlik + 2 onaltılık", satir: "Sen de oku: An-ka-ra." },
  { olculer: [["k", "k"]], tekrar: 2, kelime: "Karaman.", alt: "2 onaltılık + 1 sekizlik", satir: "Sen de oku: Ka-ra-man." },
  { cevap: true },
  { olculer: [["g", "g"]], tekrar: 2, kelime: "Gelibolu.", alt: "4 onaltılık", satir: "Dört hece, bir vuruşta." },
  { olculer: [["a", "k", "g", "d"], ["s", "a", "k", "d"]], tekrar: 1, kelime: "Hepsi bir arada.", alt: "Önce bu ölçü, sonra ikincisi.", satir: "Sen de oku.", karisik: true },
]
const vurusSay = (s) => 2 + s.olculer.reduce((a, o) => a + o.length, 0) * s.tekrar
const sure = (s) => (s.cevap ? CEVAP : vurusSay(s) * V)
export const RITIM2_SURE = GIRIS + TAHMIN + SAHNELER.reduce((a, s) => a + sure(s), 0) + KAPANIS

const Ust = () => (
  <>
    <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>RİTİMLE OKU · #2</div>
    <Imza />
  </>
)
const Kart = ({ top, h = 520, children }) => <div style={{ position: "absolute", left: 50, right: 50, top, height: h, borderRadius: 56, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>{children}</div>
const Hap = ({ children, style }) => <div style={{ padding: "30px 46px", borderRadius: 40, background: M.hap, boxShadow: "0 20px 50px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.16)", ...yaz(84), ...style }}>{children}</div>

const Giris = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 50}px)` })
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, right: 64, top: 460, ...yaz(132), ...g(2) }}>
        Ankara ile Karaman'ın
        <br />
        <span style={{ color: M.mor400 }}>ritmi aynı mı?</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 900, right: 80, ...govde(58), ...g(26) }}>İkisi de üç hece. Önce sen tahmin et.</div>
    </AbsoluteFill>
  )
}

const Tahmin = () => {
  const f = useCurrentFrame()
  const n = 3 - Math.floor(f / 30)
  const p = (f % 30) / 30
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, right: 64, top: 360, ...yaz(112) }}>
        Ankara ile Karaman'ın
        <br />
        <span style={{ color: M.mor400 }}>ritmi aynı mı?</span>
      </div>
      <div style={{ position: "absolute", left: 0, right: 0, top: 780, display: "flex", justifyContent: "center", alignItems: "center", gap: 40 }}>
        <Hap style={{ fontSize: 66, padding: "26px 38px" }}>An-ka-ra</Hap>
        <div style={{ ...yaz(90, M.mor400) }}>?</div>
        <Hap style={{ fontSize: 66, padding: "26px 38px" }}>Ka-ra-man</Hap>
      </div>
      <div style={{ position: "absolute", left: 0, right: 0, top: 1010, textAlign: "center", ...yaz(260, M.mor600), transform: `scale(${1 + 0.25 * Math.exp(-p * 5)})` }}>{Math.max(1, n)}</div>
      <div style={{ position: "absolute", left: 0, right: 0, top: 1380, textAlign: "center", ...govde(46, M.ikincil) }}>Cevabı yoruma yaz, sonra dinle.</div>
    </AbsoluteFill>
  )
}

const Sahne = ({ s }) => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 40}px)` })
  const vur = f / V
  const cal = vur - 2
  // sıradaki ölçü ve ölçü içindeki zaman
  const dizi = Array.from({ length: s.tekrar }, () => s.olculer).flat()
  let kalan = Math.max(0, cal), oi = 0
  while (oi < dizi.length - 1 && kalan >= dizi[oi].length) kalan -= dizi[oi].length, oi++
  const olcu = dizi[oi]
  let aktif = -1
  if (cal >= 0) olaylar(olcu).forEach(([t, i, d]) => { if (kalan >= t && kalan < t + Math.min(0.45, d * 0.9)) aktif = i })
  const hazir = vur < 2
  const nab = Math.exp(-((f % V) / V) * 4)
  const sonraki = s.karisik && oi === 0
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 380, ...yaz(s.karisik ? 120 : 170), ...g(0) }}>{s.kelime}</div>
      <div style={{ position: "absolute", left: 70, top: s.karisik ? 540 : 590, ...govde(52, M.mor600), ...g(6) }}>{s.alt}</div>
      {s.karisik ? (
        <Kart top={700} h={660}>
          {(() => {
            const ilk = olcu.slice(0, 2), ikinci = olcu.slice(2)
            const n1 = ilk.reduce((a, t) => a + KALIP[t].t.length, 0)
            return (
              <>
                <Olcu2 x={30} y={-90} w={920} olcu={ilk} aktif={aktif < n1 ? aktif : -1} dortDort bitis={false} />
                <Olcu2 x={30} y={220} w={920} olcu={ikinci} aktif={aktif >= n1 ? aktif - n1 : -1} />
              </>
            )
          })()}
        </Kart>
      ) : (
        <Kart top={760}>
          <Olcu2 x={30} y={0} w={920} olcu={olcu} aktif={aktif} />
        </Kart>
      )}
      <div style={{ position: "absolute", left: 0, right: 0, top: s.karisik ? 1400 : 1340, display: "flex", justifyContent: "center", gap: 46 }}>
        {hazir
          ? [1, 2].map((n) => <div key={n} style={{ ...yaz(110, Math.floor(vur) + 1 >= n ? M.mor600 : "rgba(124,58,237,.2)"), transform: `scale(${Math.floor(vur) + 1 === n ? 1 + 0.2 * nab : 1})` }}>{n}</div>)
          : olcu.map((_, b) => {
              const on = Math.floor(kalan) === b
              return <div key={b} style={{ width: 54, height: 54, borderRadius: 27, marginTop: 28, background: on ? M.amber : "rgba(124,58,237,.18)", transform: `scale(${on ? 1 + 0.35 * nab : 1})` }} />
            })}
      </div>
      <div style={{ position: "absolute", left: 70, right: 70, top: s.karisik ? 1540 : 1500, textAlign: "center", ...govde(48), opacity: interpolate(f, [2 * V, 2 * V + 10], [0, 1], cl) }}>
        {s.karisik ? (sonraki ? s.satir : "Şimdi ikinci ölçü.") : cal >= olcu.length ? "Bir daha!" : s.satir}
      </div>
    </AbsoluteFill>
  )
}

const Cevap = () => {
  const f = useCurrentFrame()
  const g = (an) => ({ opacity: Math.min(1, yay(f, an) * 1.5), transform: `translateY(${(1 - yay(f, an)) * 40}px)` })
  const Satir = ({ top, ad, olcu, vurgu, yazi, an }) => (
    <div style={g(an)}>
      <Kart top={top} h={300}>
        <div style={{ position: "absolute", left: 50, top: 70, ...yaz(70) }}>{ad}</div>
        <div style={{ position: "absolute", left: 50, top: 170, ...govde(40, M.amberYazi) }}>{yazi}</div>
        <Olcu2 x={480} y={0} w={440} olcu={olcu} vurgu={vurgu} sp={34} cy={150} h={300} />
      </Kart>
    </div>
  )
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 380, ...yaz(150), ...g(0) }}>
        <span style={{ color: M.mor400 }}>Aynı değil.</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 80, top: 570, ...govde(50), ...g(8) }}>İkisi de üç hece, ama uzun hecenin yeri farklı.</div>
      <Satir top={760} ad="Ankara" olcu={["a"]} vurgu={0} yazi="İlk hece uzun." an={18} />
      <Satir top={1100} ad="Karaman" olcu={["k"]} vurgu={2} yazi="Son hece uzun." an={30} />
      <div style={{ position: "absolute", left: 70, right: 70, top: 1460, textAlign: "center", ...yaz(52), ...g(48) }}>Ritmi hece sayısı değil, uzun hece belirler.</div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 64, top: 420, ...yaz(140), transform: `scale(${yay(f, 0)})`, transformOrigin: "left center" }}>
        Ritim pratiği
        <br />
        <span style={{ color: M.mor400 }}>Solfado'da.</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 780, right: 90, ...govde(52), opacity: o(12) }}>Sırada Bursa, Sinop ve Terazi var.</div>
      <Logo x={70} y={1060} boy={130} s={yay(f, 30)} />
      <Ad x={220} y={1070} size={110} />
      <div style={{ opacity: o(40) }}>
        <Magaza y={1260} takip={false} />
      </div>
    </AbsoluteFill>
  )
}

export const Ritim2Reels = ({ ses = true }) => {
  let t = GIRIS + TAHMIN
  return (
    <Kabuk>
      <Sequence from={GIRIS} durationInFrames={TAHMIN}>
        <Tahmin />
      </Sequence>
      {SAHNELER.map((s, i) => {
        const from = t
        t += sure(s)
        return (
          <Sequence key={i} from={from} durationInFrames={sure(s)}>
            {s.cevap ? <Cevap /> : <Sahne s={s} />}
          </Sequence>
        )
      })}
      <Sequence from={t}>
        <Kapanis />
      </Sequence>
      <Ust />
      {ses && <Audio src={staticFile("ritim/ritim-2.wav")} />}
    </Kabuk>
  )
}

/** Kapak: logo yok, cevap yok; soru ve iki kelime (y 240–1680). #1'in porteli kapağına benzemesin */
export const Ritim2Kapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 64, right: 64, top: 360, ...yaz(132) }}>
      Ankara ile Karaman'ın
      <br />
      <span style={{ color: M.mor400 }}>ritmi aynı mı?</span>
    </div>
    <div style={{ position: "absolute", left: 0, right: 0, top: 900, display: "flex", justifyContent: "center", alignItems: "center", gap: 40 }}>
      <Hap style={{ fontSize: 66, padding: "26px 38px" }}>An-ka-ra</Hap>
      <div style={{ ...yaz(90, M.mor400) }}>?</div>
      <Hap style={{ fontSize: 66, padding: "26px 38px" }}>Ka-ra-man</Hap>
    </div>
    <div style={{ position: "absolute", left: 70, right: 70, top: 1160, textAlign: "center", ...govde(54) }}>İkisi de üç hece. Dinle ve bul.</div>
    <div style={{ position: "absolute", left: 70, top: 1420, ...mono(30) }}>RİTİMLE OKU · #2</div>
  </Kabuk>
)
