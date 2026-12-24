// "Bunu biliyor muydun?" serisi (kaydırmalı gönderi, 1080×1350, açık tema, iki haftada bir): doğruluğu bilinen bir
// müzik bilgisi, son kare uygulamaya bağlanır. Her karede sol üstte seri etiketi, sağ üstte @solfado.app; logo yalnız
// son karede. #1 (13 Aralık): her diyez siyah tuş değildir (Mi♯ = Fa, Si♯ = Do; Fa♭ = Mi, Do♭ = Si). 12 Aralık.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"

/** Diyez ya da bemol işareti, yazının içinde (SMuFL glifi; yazı tipinde ♯ ♭ yok) */
const ISARET = { d: { ad: "accidentalSharp", w: 0.996, ust: 1.4, alt: -1.392 }, b: { ad: "accidentalFlat", w: 0.904, ust: 1.756, alt: -0.7 } }
const Isaret = ({ t, boy, renk = "currentColor" }) => {
  const g = ISARET[t]
  const sp = boy * 0.34
  return (
    <svg width={g.w * sp + boy * 0.04} height={(g.ust - g.alt) * sp} style={{ display: "inline-block", verticalAlign: t === "d" ? "-0.08em" : "-0.02em", marginLeft: boy * 0.03, overflow: "visible" }}>
      <Glif ad={g.ad} x={0} y={g.ust * sp} sp={sp} fill={renk} />
    </svg>
  )
}
/** Nota adı ve işareti: <N ad="Mi" t="d" boy={…} /> → Mi♯ */
export const N = ({ ad, t, boy }) => (
  <span style={{ whiteSpace: "nowrap" }}>
    {ad}
    {t && <Isaret t={t} boy={boy} />}
  </span>
)

/** Bir oktavlık klavye (Do'dan Do'ya, 8 beyaz tuş). `vurgu`: tuş adı → { renk, yazi, adlar } ; siyahlar "Do+" gibi;
 *  `adlar` siyah tuşun içine alt alta yazılır (Do♯ / Re♭) */
const BEYAZ = ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si", "Do'"]
const SIYAH = [["Do+", 0], ["Re+", 1], ["Fa+", 3], ["Sol+", 4], ["La+", 5]]
export const Klavye = ({ x = 70, y, w = 940, h = 440, vurgu = {}, adlar = true }) => {
  const bw = w / 8
  const sw = bw * 0.6, sh = h * 0.62
  return (
    <div style={{ position: "absolute", left: x, top: y, width: w, height: h }}>
      {BEYAZ.map((ad, i) => {
        const v = vurgu[ad]
        return (
          <div key={ad} style={{ position: "absolute", left: i * bw, top: 0, width: bw - 6, height: h, borderRadius: "0 0 22px 22px", background: v ? v.renk : "#FFFFFF", boxShadow: "0 0 0 2px rgba(15,23,42,.12), 0 14px 30px rgba(46,16,101,.10)", display: "flex", alignItems: "flex-end", justifyContent: "center", paddingBottom: 26 }}>
            {adlar && <div style={govde(34, v ? "#0F172A" : M.ikincil)}>{ad.replace("'", "")}</div>}
          </div>
        )
      })}
      {SIYAH.map(([ad, i]) => {
        const v = vurgu[ad]
        return (
          <div key={ad} style={{ position: "absolute", left: (i + 1) * bw - sw / 2 - 3, top: 0, width: sw, height: sh, borderRadius: "0 0 16px 16px", background: v ? v.renk : "#0F172A", boxShadow: v ? `0 0 0 4px ${v.renk}` : "none", display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "flex-end", paddingBottom: 16, gap: 2 }}>
            {v?.adlar?.map((a, k) => <div key={k} style={{ ...yaz(v.boy ?? 24, "#0F172A", { letterSpacing: "-0.03em", lineHeight: 1.1 }) }}>{a}</div>)}
          </div>
        )
      })}
      {/* Mi–Fa ve Si–Do arasında siyah tuş yok: istenirse işaretlenir */}
      {Object.entries(vurgu)
        .filter(([, v]) => v.yazi)
        .map(([ad, v]) => {
          const siyah = SIYAH.find(([a]) => a === ad)
          const cx = siyah ? (siyah[1] + 1) * bw - 3 : (BEYAZ.indexOf(ad) + 0.5) * bw - 3
          return (
            <div key={ad} style={{ position: "absolute", left: cx, top: -112, transform: "translateX(-50%)", padding: "12px 26px", borderRadius: 999, background: "#0F172A", whiteSpace: "nowrap", ...yaz(42, "#FFFFFF", { letterSpacing: "-0.01em" }) }}>
              {v.yazi}
            </div>
          )
        })}
    </div>
  )
}

export const Ust = ({ sayfa }) => (
  <>
    <div style={{ position: "absolute", left: 72, top: 90, ...mono(28) }}>BUNU BİLİYOR MUYDUN? · {sayfa}</div>
    <Imza top={90} />
  </>
)
export const Baslik = ({ top = 190, size = 96, children }) => <div style={{ position: "absolute", left: 66, right: 66, top, ...yaz(size) }}>{children}</div>
export const Satir = ({ top, size = 44, children }) => <div style={{ position: "absolute", left: 72, right: 80, top, ...govde(size) }}>{children}</div>

const AMBER = M.amber
const MOR = "#C4B5FD"
const KARELER = [
  // 1 · Kapak: ızgarada görünen kare; önemli her şey ortadaki 3:4 alanda değil, ama gönderi 4:5 olduğu için tamamı görünür
  () => (
    <>
      <Ust sayfa="#1" />
      <Baslik top={230} size={124}>
        Diyez = siyah tuş.
        <br />
        <span style={{ color: M.mor400 }}>Değil mi?</span>
      </Baslik>
      <Klavye y={720} vurgu={{ "Do+": { renk: AMBER }, "Re+": { renk: AMBER }, "Fa+": { renk: AMBER }, "Sol+": { renk: AMBER }, "La+": { renk: AMBER } }} adlar={false} />
      <div style={{ position: "absolute", right: 72, top: 1220, ...mono(28) }}>KAYDIR →</div>
    </>
  ),
  () => (
    <>
      <Ust sayfa="2/6" />
      <Baslik>Diyez notayı yarım ses yükseltir.</Baslik>
      <Satir top={420}>Yarım ses: klavyede hemen sağdaki tuş. Do'nun sağında siyah bir tuş var, o Do diyez.</Satir>
      <Klavye y={800} vurgu={{ Do: { renk: MOR }, "Do+": { renk: AMBER, yazi: <N ad="Do" t="d" boy={42} /> } }} />
    </>
  ),
  () => (
    <>
      <Ust sayfa="3/6" />
      <Baslik>Ama Mi ile Fa arasında siyah tuş yok.</Baslik>
      <Satir top={420}>
        Mi'nin hemen sağı Fa. Yani <N ad="Mi" t="d" boy={44} />, beyaz bir tuş: Fa'nın tuşu.
      </Satir>
      <Klavye y={800} vurgu={{ Mi: { renk: MOR }, Fa: { renk: AMBER, yazi: <><N ad="Mi" t="d" boy={42} /> = Fa</> } }} />
    </>
  ),
  () => (
    <>
      <Ust sayfa="4/6" />
      <Baslik>Si ile Do arasında da yok.</Baslik>
      <Satir top={420}>
        Si'nin hemen sağı Do. Yani <N ad="Si" t="d" boy={44} /> de beyaz bir tuş: Do'nun tuşu.
      </Satir>
      <Klavye y={800} vurgu={{ Si: { renk: MOR }, "Do'": { renk: AMBER, yazi: <><N ad="Si" t="d" boy={42} /> = Do</> } }} />
    </>
  ),
  () => (
    <>
      <Ust sayfa="5/6" />
      <Baslik>Bemolde de aynısı.</Baslik>
      <Satir top={420}>
        Bemol yarım ses indirir: bir soldaki tuş. <span style={{ whiteSpace: "nowrap" }}><N ad="Fa" t="b" boy={44} /> = Mi</span>, <span style={{ whiteSpace: "nowrap" }}><N ad="Do" t="b" boy={44} /> = Si</span>.
      </Satir>
      <Klavye y={800} vurgu={{ Mi: { renk: AMBER, yazi: <><N ad="Fa" t="b" boy={42} /> = Mi</> }, Si: { renk: AMBER, yazi: <><N ad="Do" t="b" boy={42} /> = Si</> } }} />
    </>
  ),
  () => (
    <>
      <Ust sayfa="6/6" />
      <Baslik top={230} size={120}>
        Sen hangisini
        <br />
        <span style={{ color: M.mor400 }}>biliyordun?</span>
      </Baslik>
      <Satir top={520} size={52}>
        Yoruma yaz.
      </Satir>
      <Satir top={640}>Diyez ve bemol soruları Solfado'da: her gün birkaç soru.</Satir>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const BILIYOR_KARE = KARELER.length
export const Biliyor = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
