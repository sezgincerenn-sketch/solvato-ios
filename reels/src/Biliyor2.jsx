// "Bunu biliyor muydun?" #2 (kaydırmalı gönderi, 1080×1350, 23 Aralık): anahtarlar adını nereden alır? Sol anahtarı
// Sol çizgisini sarar, Fa anahtarının iki noktası Fa çizgisini gösterir, Do anahtarının ortası Do çizgisidir (viyola).
// Anahtarlar G, F, C harflerinden doğdu. Do anahtarı çizimi Bravura'dan (OFL, uygulamanın nota yazı tipi): cclef.json.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"
import { Ust, Baslik, Satir } from "./Biliyor.jsx"
import cclef from "./cclef.json"

/** Glif, Do anahtarı dahil (cClef smufl.json'da yok) */
const Isaret = ({ ad, x, y, sp, fill }) =>
  ad === "cClef" ? <path d={cclef.cClef.d} transform={`translate(${x} ${y}) scale(${sp / 250} ${-sp / 250})`} fill={fill} /> : <Glif ad={ad} x={x} y={y} sp={sp} fill={fill} />

const ANAHTAR = { sol: { ad: "gClef", cizgi: 2 }, fa: { ad: "fClef", cizgi: 4 }, do: { ad: "cClef", cizgi: 3 } }

/** Beş çizgili porte; anahtarın çizgisi amber, istenirse o çizgide bir nota ve adı */
const Porte = ({ y, anahtar = "sol", sp = 80, nota, x = 70, w = 940 }) => {
  const a = ANAHTAR[anahtar]
  const y0 = sp * 1.6
  const cy = (k) => y0 + (5 - k) * sp
  const nx = w * 0.56
  return (
    <svg width={w} height={y0 * 2 + 4 * sp} style={{ position: "absolute", left: x, top: y, overflow: "visible" }}>
      <rect x={-10} y={cy(a.cizgi) - sp * 0.2} width={w + 20} height={sp * 0.4} rx={sp * 0.2} fill={M.amber} opacity=".45" />
      {[1, 2, 3, 4, 5].map((k) => <rect key={k} x="0" y={cy(k) - sp * 0.05} width={w} height={sp * 0.1} rx={sp * 0.05} fill={M.text} opacity=".85" />)}
      <Isaret ad={a.ad} x={sp * 0.5} y={cy(a.cizgi)} sp={sp} fill={M.text} />
      {nota && <Glif ad="noteheadWhole" x={nx} y={cy(a.cizgi)} sp={sp} fill={M.mor600} />}
      {nota && (
        <foreignObject x={nx + sp * 2.4} y={cy(a.cizgi) - 40} width={400} height={80}>
          <div style={{ display: "inline-block", padding: "8px 26px", borderRadius: 999, background: "#0F172A", ...yaz(44, "#FFFFFF", { letterSpacing: "-0.01em", lineHeight: 1.4 }) }}>{nota}</div>
        </foreignObject>
      )}
    </svg>
  )
}

/** Harf → anahtar satırı (2. kare) */
const Dogus = ({ top, harf, ad, anahtar }) => {
  const sp = 32
  const a = ANAHTAR[anahtar]
  return (
    <div style={{ position: "absolute", left: 70, right: 70, top, height: 196, borderRadius: 40, background: M.hap, boxShadow: "0 14px 34px rgba(46,16,101,.08), 0 0 0 2px rgba(124,58,237,.12)" }}>
      <div style={{ position: "absolute", left: 60, top: 30, ...yaz(120, M.mor600), lineHeight: 1 }}>{harf}</div>
      <div style={{ position: "absolute", left: 200, top: 74, ...mono(40, M.etiket) }}>→</div>
      <svg width={300} height={196} style={{ position: "absolute", left: 300, top: 0, overflow: "visible" }}>
        {[1, 2, 3, 4, 5].map((k) => <rect key={k} x="0" y={34 + (5 - k) * sp - 2} width={260} height={4} rx={2} fill={M.text} opacity=".35" />)}
        <Isaret ad={a.ad} x={30} y={34 + (5 - a.cizgi) * sp} sp={sp} fill={M.text} />
      </svg>
      <div style={{ position: "absolute", right: 60, top: 60, ...yaz(60) }}>{ad}</div>
    </div>
  )
}

const KARELER = [
  () => (
    <>
      <Ust sayfa="#2" />
      <Baslik top={230} size={112}>
        Sol anahtarının
        <br />
        içinde <span style={{ color: M.mor400 }}>bir Sol saklı.</span>
      </Baslik>
      <Porte y={640} anahtar="sol" sp={90} />
      <div style={{ position: "absolute", right: 72, top: 1220, ...mono(28) }}>KAYDIR →</div>
    </>
  ),
  () => (
    <>
      <Ust sayfa="2/6" />
      <Baslik>Anahtarlar harflerden doğdu.</Baslik>
      <Satir top={420}>Eskiden notalar harflerle de yazılırdı: Sol için G, Fa için F, Do için C. Anahtar işaretleri bu harflerin zamanla değişmiş hâlidir.</Satir>
      <Dogus top={660} harf="G" ad="Sol" anahtar="sol" />
      <Dogus top={880} harf="F" ad="Fa" anahtar="fa" />
      <Dogus top={1100} harf="C" ad="Do" anahtar="do" />
    </>
  ),
  () => (
    <>
      <Ust sayfa="3/6" />
      <Baslik>Sol anahtarı Sol çizgisini sarar.</Baslik>
      <Satir top={420}>Kıvrımın ortası alttan ikinci çizgide durur. Bu çizgideki nota Sol'dür; anahtar adını buradan alır.</Satir>
      <Porte y={700} anahtar="sol" nota="Sol" />
    </>
  ),
  () => (
    <>
      <Ust sayfa="4/6" />
      <Baslik>Fa anahtarının iki noktası Fa'yı gösterir.</Baslik>
      <Satir top={420}>İki nokta üstten ikinci çizginin iki yanında durur. Bu çizgideki nota Fa'dır.</Satir>
      <Porte y={700} anahtar="fa" nota="Fa" />
    </>
  ),
  () => (
    <>
      <Ust sayfa="5/6" />
      <Baslik>Bir de Do anahtarı var.</Baslik>
      <Satir top={330}>Ortası hangi çizgiyi gösterirse o çizgideki nota Do olur. Bugün en çok viyola notalarında görülür.</Satir>
      <Porte y={700} anahtar="do" nota="Do" />
    </>
  ),
  () => (
    <>
      <Ust sayfa="6/6" />
      <Baslik top={230} size={120}>
        Sen bunu
        <br />
        <span style={{ color: M.mor400 }}>biliyor muydun?</span>
      </Baslik>
      <Satir top={520} size={52}>
        Yoruma yaz.
      </Satir>
      <Satir top={640}>Sol ve Fa anahtarındaki notaları Solfado'daki Kolay hatırla kartlarıyla öğrenebilirsin.</Satir>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const BILIYOR2_KARE = KARELER.length
export const Biliyor2 = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
