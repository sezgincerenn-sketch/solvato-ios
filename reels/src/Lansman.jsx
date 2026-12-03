// App Store lansmanı: "App Store'dayız!" coşkusuyla üç paylaşım, ön planda özellikler. Hikâye (2 kare, 1080×1920;
// Instagram bağlantı ve test çıkartmaları üstüne eklenir), kaydırmalı gönderi (8 kare, 1080×1350) ve Reels (22 sn,
// 120 BPM). Her özellik tek kelime + tek satır + uygulamadaki işleyişini gösteren sade bir şekil; uydurma arayüz,
// uydurma sayı yok. Marka: açık tema, mor palet, amber tek vurgu, Outfit + JetBrains Mono; konfeti yalnız marka
// renklerinde. Solfie yalnız açılış ve kapanışta. Storyboard v2: 3 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { logoMark, solfie } from "../../scripts/reels/marka.mjs"
import { TEMA, fonts, yay, nabiz, Glif, VURUS } from "./Hafta.jsx"

const M = TEMA.acik
const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
const yaz = (size, renk = M.text, extra = {}) => ({ fontFamily: "Outfit", fontWeight: 800, fontSize: size, lineHeight: 0.98, letterSpacing: "-0.035em", color: renk, ...extra })
const mono = (size, renk = M.etiket) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.16em", color: renk })
const govde = (size, renk = M.ikincil) => ({ fontFamily: "Outfit", fontWeight: 600, fontSize: size, lineHeight: 1.25, color: renk })
/** Durağan karelerde şekillerin son hâli */
const SON = 999

// MARK: Ortak parçalar

const Zemin = () => <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />

const Kabuk = ({ children }) => (
  <AbsoluteFill style={{ background: M.bgDeep }}>
    <style>{fonts}</style>
    <Zemin />
    {children}
  </AbsoluteFill>
)

const Logo = ({ x, y, boy = 150, s = 1 }) => <div style={{ position: "absolute", left: x, top: y, transform: `scale(${s})`, transformOrigin: "left center" }} dangerouslySetInnerHTML={{ __html: logoMark(boy) }} />
const Solfie = ({ x, y, boy = 360, poz = "cheer", style }) => <div style={{ position: "absolute", left: x, top: y, ...style }} dangerouslySetInnerHTML={{ __html: solfie(boy, poz) }} />
const Ad = ({ x, y, size }) => (
  <div style={{ position: "absolute", left: x, top: y, ...yaz(size) }}>
    Solf<span style={{ color: M.mor400 }}>ado</span>
  </div>
)

/** Hap: yuvarlak etiket; `vurgu` amber */
const Hap = ({ children, vurgu = false, size = 52, s = 1, soluk = false, style }) => (
  <div
    style={{
      display: "inline-flex", alignItems: "center", justifyContent: "center", padding: `${size * 0.38}px ${size * 0.72}px`, borderRadius: 999,
      background: vurgu ? M.amber : M.hap, border: `${Math.max(3, size / 12)}px solid ${vurgu ? M.amber : M.mor600}`, transform: `scale(${s})`,
      fontFamily: "Outfit", fontWeight: 700, fontSize: size, color: vurgu ? "#0F172A" : M.text, whiteSpace: "nowrap", opacity: soluk ? 0.35 : 1, ...style,
    }}
  >
    {children}
  </div>
)

/** Storyboard'da Instagram çıkartmalarının yeri (son çıktıda yok) */
const Yer = ({ top, h, yazi, goster }) =>
  goster ? (
    <div style={{ position: "absolute", left: 140, right: 140, top, height: h, borderRadius: 40, border: `5px dashed ${M.mor400}`, display: "flex", alignItems: "center", justifyContent: "center", textAlign: "center", padding: 30, ...mono(30, M.etiket), letterSpacing: "0.06em", lineHeight: 1.4 }}>
      {yazi}
    </div>
  ) : null

/** Konfeti: marka renklerinde yuvarlak ve şerit parçalar; `an` karesinde (x, y)'den patlar, yerçekimiyle düşer */
const RENK = ["#8B5CF6", "#7C3AED", "#FBBF24", "#C4B5FD", "#F59E0B", "#A78BFA"]
const rastgele = (i, k) => {
  const x = Math.sin(i * 127.1 + k * 311.7) * 43758.5453
  return x - Math.floor(x)
}
const Konfeti = ({ f, an = 0, x = 540, y = 700, n = 70, guc = 1, W = 1080, H = 1920 }) => {
  const t = (f - an) / 30
  if (t < 0) return null
  return (
    <svg width={W} height={H} style={{ position: "absolute", inset: 0, pointerEvents: "none" }}>
      {[...Array(n)].map((_, i) => {
        const a = -Math.PI / 2 + (rastgele(i, 1) - 0.5) * 2.6
        const v = (900 + 900 * rastgele(i, 2)) * guc
        const px = x + Math.cos(a) * v * t * Math.exp(-t * 0.8)
        const py = y + Math.sin(a) * v * t * Math.exp(-t * 0.8) + 700 * t * t
        const don = (rastgele(i, 3) - 0.5) * 900 * t
        const r = 10 + 12 * rastgele(i, 4)
        const o = interpolate(t, [0, 0.05, 2.2, 2.8], [0, 1, 1, 0], cl)
        const renk = RENK[i % RENK.length]
        return (
          <g key={i} transform={`translate(${px} ${py}) rotate(${don})`} opacity={o}>
            {i % 3 === 0 ? <circle r={r * 0.7} fill={renk} /> : <rect x={-r} y={-r * 0.35} width={r * 2} height={r * 0.7} rx={r * 0.3} fill={renk} />}
          </g>
        )
      })}
    </svg>
  )
}

// MARK: Özellik şekilleri (w × h kutuda; f = sahne karesi, durağanda SON)

const Porte = ({ x, y, w, sp, notaX, noteY = 70, renk, inis = 1 }) => {
  const Y = (n) => y + ((n - 40) / 10) * sp
  const ny = Y(noteY)
  return (
    <g>
      {[0, 1, 2, 3, 4].map((i) => <rect key={i} x={x} y={y + i * sp - 3} width={w} height="7" rx="3" fill={M.text} opacity=".85" />)}
      <Glif ad="gClef" x={x + 30} y={Y(70)} sp={sp} fill={M.text} />
      <g transform={`translate(0 ${(1 - inis) * -300})`} opacity={Math.min(1, inis * 2)}>
        <Glif ad="noteheadBlack" x={notaX} y={ny} sp={sp} fill={renk} />
        <rect x={notaX + sp * 1.18 - 10} y={ny - sp * 3.5} width="10" height={sp * 3.5} fill={renk} />
      </g>
    </g>
  )
}

/** Nota: porte, nota düşer; Mi · Sol · La şıklarından Sol doğru çıkar */
const NotaV = ({ f, w, h }) => {
  const dogru = f >= 30
  const sp = 60
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      <svg width={w} height={h} style={{ position: "absolute", inset: 0, overflow: "visible" }}>
        <Porte x={50} y={h * 0.38 - 2 * sp} w={w - 100} sp={sp} notaX={w / 2 + 40} renk={dogru ? M.amberYazi : M.mor600} inis={yay(f, 0, 9)} />
      </svg>
      <div style={{ position: "absolute", left: 0, right: 0, bottom: 10, display: "flex", justifyContent: "center", gap: 28 }}>
        {["Mi", "Sol", "La"].map((t, i) => (
          <Hap key={t} size={58} s={yay(f, 6 + i * 4)} vurgu={dogru && t === "Sol"} soluk={dogru && t !== "Sol"} style={{ width: 230 }}>
            {t}
            {dogru && t === "Sol" ? " ✓" : ""}
          </Hap>
        ))}
      </div>
    </div>
  )
}

/** Kulak: önce Do, sonra "?"; ? Mi'ye döner. Dalgalar çalan notadan yayılır. */
const KulakV = ({ f, w, h }) => {
  const cevap = f >= 34
  const cx = w / 2, cy = h / 2
  return (
    <svg width={w} height={h} style={{ overflow: "visible" }}>
      {[0, 1, 2].map((k) => {
        const t = ((f + k * 10) % 30) / 30
        const x = f < 15 ? cx - 190 : cx + 190
        return <circle key={k} cx={x} cy={cy} r={150 + 120 * t} fill="none" stroke={M.mor400} strokeWidth="6" opacity={(1 - t) * 0.5} />
      })}
      {[
        ["Do", -190, M.mor600, "#FFFFFF", yay(f, 0)],
        [cevap ? "Mi" : "?", 190, cevap ? M.amber : M.hap, cevap ? "#0F172A" : M.mor600, yay(f, 12)],
      ].map(([t, dx, bg, fg, s]) => (
        <g key={dx} transform={`translate(${cx + dx} ${cy}) scale(${s})`}>
          <circle r="150" fill={bg} stroke={M.mor600} strokeWidth="8" />
          <text y="45" textAnchor="middle" fill={fg} style={yaz(130, fg)}>{t}</text>
        </g>
      ))}
    </svg>
  )
}

/** Ritmi Tut: metronom vuruşla sallanır, dört dörtlük sırayla yanar, dokunuş halkası */
const RitimV = ({ f, w, h }) => {
  const aci = Math.sin((f / VURUS) * Math.PI) * 26
  const yanan = Math.floor(f / (VURUS / 2)) % 4
  const cx = w / 2
  return (
    <svg width={w} height={h} style={{ overflow: "visible" }}>
      <path d={`M ${cx - 130} ${h * 0.62} L ${cx + 130} ${h * 0.62} L ${cx + 60} ${h * 0.06} L ${cx - 60} ${h * 0.06} Z`} fill={M.mor950} />
      <g transform={`rotate(${aci} ${cx} ${h * 0.56})`}>
        <rect x={cx - 7} y={h * 0.1} width="14" height={h * 0.46} rx="7" fill="#F8FAFC" />
        <rect x={cx - 34} y={h * 0.2} width="68" height="44" rx="12" fill={M.amber} />
      </g>
      {[0, 1, 2, 3].map((i) => {
        const x = cx - 300 + i * 200
        const on = f === SON ? i === 2 : i === yanan
        return (
          <g key={i}>
            {on && <circle cx={x + 34} cy={h * 0.86} r={70 + 40 * (f === SON ? 0.3 : 1 - nabiz(f * 2))} fill="none" stroke={M.amber} strokeWidth="8" opacity={0.7} />}
            <Glif ad="noteheadBlack" x={x} y={h * 0.86} sp={56} fill={on ? M.amberYazi : M.mor600} />
            <rect x={x + 56 * 1.18 - 9} y={h * 0.86 - 56 * 3.3} width="9" height={56 * 3.3} fill={on ? M.amberYazi : M.mor600} />
          </g>
        )
      })}
    </svg>
  )
}

/** Akor: klavye; Do, Mi, Sol sırayla basılır, "Do majör" belirir */
const AkorV = ({ f, w, h }) => {
  const tw = Math.min(150, (w - 80) / 7)
  const x0 = (w - tw * 7) / 2
  const y0 = h * 0.04
  const kh = h * 0.68
  const basili = [0, 2, 4].filter((k, i) => f >= 4 + i * 6)
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      <svg width={w} height={h} style={{ position: "absolute", inset: 0 }}>
        {[...Array(7)].map((_, i) => {
          const on = basili.includes(i)
          return <rect key={i} x={x0 + i * tw + 4} y={y0 + (on ? 14 : 0)} width={tw - 8} height={kh} rx="22" fill={on ? M.amber : M.tus} stroke={on ? "none" : M.tusKenar} strokeWidth="4" />
        })}
        {[0, 1, 3, 4, 5].map((i) => <rect key={i} x={x0 + (i + 1) * tw - tw * 0.3} y={y0} width={tw * 0.6} height={kh * 0.6} rx="14" fill={M.mor950} />)}
      </svg>
      <div style={{ position: "absolute", left: 0, right: 0, bottom: 0, display: "flex", justifyContent: "center" }}>
        <Hap size={58} vurgu s={yay(f, 24)}>Do majör ✓</Hap>
      </div>
    </div>
  )
}

/** Meydan oku: iki disk çarpışır, ortada meydan okuma kodu */
const OyunV = ({ f, w, h }) => {
  const yak = f === SON ? 1 : interpolate(f, [0, 14], [0, 1], cl)
  const titre = f === SON ? 0 : 14 * nabiz(f)
  const r = h * 0.36
  return (
    <div style={{ position: "relative", width: w, height: h }}>
      <svg width={w} height={h} style={{ position: "absolute", inset: 0, overflow: "visible" }}>
        <circle cx={-r * 0.4 + yak * (w / 2 - r * 0.62) - titre} cy={h / 2} r={r} fill={M.amber} />
        <circle cx={w + r * 0.4 - yak * (w / 2 - r * 0.62) + titre} cy={h / 2} r={r} fill={M.mor600} />
      </svg>
      <div style={{ position: "absolute", left: 0, right: 0, top: h / 2 - 60, display: "flex", justifyContent: "center" }}>
        <Hap size={62} s={yay(f, 16)} style={{ fontFamily: "Mono", fontWeight: 500, letterSpacing: "0.06em" }}>ABCD-EFGH</Hap>
      </div>
    </div>
  )
}

/** Öğretmen kodu: öğretmenin seçtikleri (üç hap) ve onlardan çıkan kod */
const KodV = ({ f, w, h }) => {
  const kod = "K7M-2QX"
  const n = f === SON ? 7 : Math.max(0, Math.floor((f - 22) / 3))
  return (
    <div style={{ position: "relative", width: w, height: h, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 18 }}>
      <div style={{ display: "flex", flexWrap: "wrap", justifyContent: "center", gap: 16, maxWidth: w - 40 }}>
        {["Sol anahtarı", "Do'dan Sol'e", "Günde 20 soru"].map((t, i) => (
          <Hap key={t} size={40} s={yay(f, i * 5)}>{t}</Hap>
        ))}
      </div>
      <div style={{ ...yaz(70, M.mor400), lineHeight: 1, opacity: interpolate(f, [16, 20], [0, 1], cl) }}>↓</div>
      <div style={{ width: w - 120, height: 240, borderRadius: 44, border: `6px solid ${M.mor600}`, background: M.hap, display: "flex", alignItems: "center", justifyContent: "center", transform: `scale(${yay(f, 18)})`, ...mono(Math.min(140, w / 7.5), M.mor400), letterSpacing: "0.04em" }}>
        {[...kod].map((c, i) => <span key={i} style={{ opacity: i < n ? 1 : 0, color: i > 3 ? M.amberYazi : undefined }}>{c}</span>)}
      </div>
    </div>
  )
}

/** Seri: amber sayı 1 → 6, +20 XP ve "Çırak" ünvanı */
const SeriV = ({ f, w, h }) => {
  const sayi = f === SON ? 6 : Math.min(6, 1 + Math.floor(f / 5))
  return (
    <div style={{ position: "relative", width: w, height: h, display: "flex", alignItems: "center", justifyContent: "center", gap: 40 }}>
      <div style={{ ...yaz(Math.min(520, h * 0.82), M.amberYazi), lineHeight: 0.8, transform: `scale(${1 + 0.06 * (f === SON ? 0 : nabiz(f * 3))})` }}>{sayi}</div>
      <div style={{ display: "flex", flexDirection: "column", gap: 22, alignItems: "flex-start" }}>
        <div style={yaz(64, M.text, { letterSpacing: "-0.02em" })}>
          günlük
          <br />
          seri
        </div>
        <Hap size={46} s={yay(f, 32)}>+20 XP</Hap>
        <Hap size={46} vurgu s={yay(f, 40)}>Çırak</Hap>
      </div>
    </div>
  )
}

/** Haftalık rapor: yedi gün çubuğu dolar, ok öğretmene fırlar */
const RaporV = ({ f, w, h }) => {
  const boy = [0.42, 0.6, 0.35, 0.72, 0.55, 0.8, 0.95]
  const bw = Math.min(80, (w - 380) / 7)
  const x0 = 70
  const taban = h * 0.92
  const ok = f === SON ? 0.25 : interpolate(f, [34, 52], [0, 1], cl)
  return (
    <svg width={w} height={h} style={{ overflow: "visible" }}>
      {boy.map((b, i) => {
        const s = yay(f, i * 3, 14)
        return <rect key={i} x={x0 + i * (bw + 18)} y={taban - b * h * 0.75 * s} width={bw} height={b * h * 0.75 * s} rx="16" fill={i === 6 ? M.amber : M.mor600} />
      })}
      <g transform={`translate(${w - 110 + ok * 120} ${h * 0.5 - ok * 260}) rotate(-35)`} opacity={f === SON ? 1 : interpolate(f, [26, 32, 50, 56], [0, 1, 1, 0], cl)}>
        <path d="M -80 18 L 30 18 L 30 50 L 100 0 L 30 -50 L 30 -18 L -80 -18 Z" fill={M.amberYazi} />
      </g>
    </svg>
  )
}

/** Özellikler: Reels sekizini sırayla gösterir; kaydırmalı gönderi `KAYDIR_SIRA`daki altısını */
export const OZELLIKLER = [
  { ad: "NOTA", kelime: "Nota.", satir: "Porteyi oku, doğru notayı bul.", uzun: "Porteyi oku, doğru notayı bul. Sol ve Fa anahtarında, diyez ve bemolle.", V: NotaV },
  { ad: "KULAK", kelime: "Kulak.", satir: "Duy, hangi nota olduğunu bul.", uzun: "Önce Do'yu, sonra bir notayı duyarsın; hangisi olduğunu bul. Akorlar da var.", V: KulakV },
  { ad: "RİTMİ TUT", kelime: "Ritim.", satir: "Dinle, sonra dokunarak sen çal.", uzun: "Metronomla ritmi dinle, sonra ekrana dokunarak sen çal.", V: RitimV },
  { ad: "AKOR", kelime: "Akor.", satir: "Akoru tanı, tuşlarına bas.", uzun: "Portedeki ya da klavyedeki akoru tanı, tuşlarına kendin bas.", V: AkorV },
  { ad: "MEYDAN OKU", kelime: "Oyun.", satir: "Kodu gönder, arkadaşın da çözsün.", uzun: "Turu oyna, kodu arkadaşına gönder; aynı soruları o da çözsün.", V: OyunV },
  { ad: "ÖĞRETMEN KODU", kelime: "Ödev.", satir: "Öğretmeninin kodunu gir, başla.", uzun: "Öğretmenin ne çalışacağını seçer, sana bir kod verir. Kodu gir, pratiğe başla.", V: KodV },
  { ad: "SERİ VE ÜNVAN", kelime: "Seri.", satir: "Her gün çalış, ünvan kazan.", uzun: "Her gün çalış, serin büyüsün. XP topla, yeni ünvanlar aç.", V: SeriV },
  { ad: "HAFTALIK RAPOR", kelime: "Rapor.", satir: "Haftanı öğretmenine gönder.", uzun: "Haftanın özeti tek dokunuşla öğretmeninde. İlerlemeni gün gün gör.", V: RaporV },
]
/** Gönderinin 2–7. kareleri: Nota, Kulak, Akor, Ödev, Seri, Rapor (Ritmi Tut ve meydan okuma kapanışta anılır) */
const KAYDIR_SIRA = [0, 1, 3, 5, 6, 7]

// MARK: Hikâye (1080×1920, iki kare)

export const Hikaye = ({ no = 1, yer = true }) => (
  <Kabuk>
    {no === 1 ? (
      <>
        <Konfeti f={22} an={0} x={540} y={560} n={80} />
        <div style={{ position: "absolute", left: 80, top: 230, ...mono(32) }}>BUGÜN</div>
        <Logo x={80} y={300} boy={170} />
        <div style={{ position: "absolute", left: 76, top: 520, ...yaz(170) }}>
          App Store'
          <br />
          <span style={{ color: M.mor400 }}>dayız!</span>
        </div>
        <div style={{ position: "absolute", left: 80, right: 80, top: 900, ...govde(50) }}>
          Solfado artık iPhone ve iPad'de. Nota, kulak, ritim ve akor pratiği; öğretmeninle birlikte.
        </div>
        <Yer top={1180} h={170} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
        <Solfie x={640} y={1400} boy={340} />
      </>
    ) : (
      <>
        <div style={{ position: "absolute", left: 80, right: 80, top: 230, display: "flex", justifyContent: "space-between", ...mono(32) }}>
          <span>İLK SORU SENDEN</span>
          <span>NOTA</span>
        </div>
        <div style={{ position: "absolute", left: 76, top: 330, ...yaz(150) }}>
          Bu nota
          <br />
          <span style={{ color: M.mor400 }}>hangisi?</span>
        </div>
        <svg width="1080" height="420" style={{ position: "absolute", left: 0, top: 680, overflow: "visible" }}>
          <Porte x={60} y={82} w={960} sp={64} notaX={580} renk={M.mor600} />
        </svg>
        <Yer top={1160} h={360} yazi={<>INSTAGRAM TEST ÇIKARTMASI<br />Do · Re · Mi · Sol (doğru: Sol)</>} goster={yer} />
        <div style={{ position: "absolute", left: 80, right: 80, top: 1580, ...govde(46) }}>Bunun gibi 700'den fazla soru Solfado'da.</div>
      </>
    )}
  </Kabuk>
)

// MARK: Kaydırmalı gönderi (1080×1350, sekiz kare)

export const Kaydir = ({ no = 1 }) => {
  let icerik
  if (no === 1) {
    icerik = (
      <>
        <Konfeti f={20} an={0} x={540} y={420} n={70} W={1080} H={1350} />
        <div style={{ position: "absolute", left: 70, top: 80, ...mono(30) }}>BUGÜN</div>
        <Logo x={70} y={150} boy={150} />
        <div style={{ position: "absolute", left: 66, top: 360, ...yaz(170) }}>
          App Store'
          <br />
          <span style={{ color: M.mor400 }}>dayız!</span>
        </div>
        <div style={{ position: "absolute", left: 70, top: 740, ...govde(48) }}>
          Piyano öğrencileri için pratik.
          <br />
          İçinde neler var?
        </div>
        <div style={{ position: "absolute", left: 70, bottom: 80, padding: "24px 44px", borderRadius: 999, background: M.mor600, ...yaz(48, "#FFFFFF", { letterSpacing: "-0.01em" }) }}>Kaydır →</div>
        <Solfie x={700} y={960} boy={320} />
      </>
    )
  } else if (no <= 7) {
    const o = OZELLIKLER[KAYDIR_SIRA[no - 2]]
    const V = o.V
    icerik = (
      <>
        <div style={{ position: "absolute", left: 70, right: 70, top: 70, display: "flex", justifyContent: "space-between", ...mono(28) }}>
          <span>{o.ad}</span>
          <span>{no - 1}/6</span>
        </div>
        <div style={{ position: "absolute", left: 70, top: 150 }}>
          <V f={SON} w={940} h={620} />
        </div>
        <div style={{ position: "absolute", left: 66, top: 830, ...yaz(170) }}>{o.kelime}</div>
        <div style={{ position: "absolute", left: 70, right: 70, top: 1020, ...govde(46) }}>{o.uzun}</div>
        <div style={{ position: "absolute", left: 70, right: 70, bottom: 56, display: "flex", justifyContent: "flex-end", ...mono(26, M.ikincil) }}>→</div>
      </>
    )
  } else {
    icerik = (
      <>
        <Konfeti f={24} an={0} x={760} y={300} n={60} W={1080} H={1350} />
        <Solfie x={640} y={80} boy={340} />
        <Logo x={70} y={360} boy={160} />
        <Ad x={66} y={560} size={190} />
        <div style={{ position: "absolute", left: 72, top: 770, ...yaz(76, M.text, { letterSpacing: "-0.02em" }) }}>
          Şimdi <span style={{ color: M.amberYazi }}>App Store'da.</span>
        </div>
        <div style={{ position: "absolute", left: 72, right: 70, top: 880, ...govde(46) }}>
          Ritmi Tut, meydan okuma ve 700'den fazla soru. İndir, ilk sorunu çöz.
        </div>
        <div style={{ position: "absolute", left: 72, bottom: 70, ...mono(24, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
      </>
    )
  }
  return <Kabuk>{icerik}</Kabuk>
}

// MARK: Reels (1080×1920, 22 sn)

export const ACILIS = 4 * VURUS
export const OZELLIK = 4 * VURUS
export const LANSMAN_KAPANIS = 8 * VURUS
export const LANSMAN_SURE = ACILIS + OZELLIKLER.length * OZELLIK + LANSMAN_KAPANIS

const Acilis = () => {
  const f = useCurrentFrame()
  const a = yay(f, 6, 12)
  const b = yay(f, 15, 12)
  return (
    <AbsoluteFill>
      <Konfeti f={f} an={15} x={540} y={1500} n={90} />
      <div style={{ position: "absolute", left: 80, top: 130, ...mono(34), opacity: interpolate(f, [0, 4], [0, 1], cl) }}>BUGÜN</div>
      <Logo x={70} y={420} boy={200} s={yay(f, 0, 9)} />
      <div style={{ position: "absolute", left: 70, top: 700, ...yaz(200), transform: `translateY(${(1 - a) * 80}px)`, opacity: Math.min(1, a * 1.5) }}>App Store'</div>
      <div style={{ position: "absolute", left: 70, top: 900, ...yaz(200, M.mor400), transform: `translateY(${(1 - b) * 80}px) scale(${1 + 0.05 * nabiz(Math.max(0, f - 30))})`, transformOrigin: "left center", opacity: Math.min(1, b * 1.5) }}>dayız!</div>
    </AbsoluteFill>
  )
}

/** Özellik sahnesi: üstte etiket ve sıra, ortada şekil, altta büyük kelime ve tek satır */
const OzellikSahne = ({ o, i }) => {
  const f = useCurrentFrame()
  const V = o.V
  const k = yay(f, 0, 13)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, display: "flex", justifyContent: "space-between", ...mono(34) }}>
        <span>{o.ad}</span>
        <span>{i + 1}/8</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 280 }}>
        <V f={f} w={940} h={820} />
      </div>
      <div style={{ position: "absolute", left: 70, top: 1250, ...yaz(220), transform: `translateX(${(1 - k) * -120}px)`, opacity: Math.min(1, k * 1.5) }}>{o.kelime}</div>
      <div style={{ position: "absolute", left: 80, right: 60, top: 1480, ...govde(56), opacity: interpolate(f, [6, 12], [0, 1], cl) }}>{o.satir}</div>
    </AbsoluteFill>
  )
}

const ReelsKapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  const zipla = f >= 15 ? -26 * nabiz(f) : 0
  return (
    <AbsoluteFill>
      <Konfeti f={f} an={16} x={540} y={1500} n={90} />
      <Solfie x={600} y={240} boy={400} style={{ transform: `translateY(${zipla}px) scale(${yay(f, 2)})`, transformOrigin: "center bottom" }} />
      <Logo x={70} y={700} boy={200} s={yay(f, 6)} />
      <Ad x={70} y={930} size={230} />
      <div style={{ position: "absolute", left: 80, top: 1200, ...yaz(84, M.text, { letterSpacing: "-0.02em" }), opacity: o(16) }}>
        Şimdi <span style={{ color: M.amberYazi }}>App Store'da.</span>
      </div>
      <div style={{ position: "absolute", left: 80, top: 1320, ...govde(54), opacity: o(26) }}>İndir, ilk sorunu çöz.</div>
      <div style={{ position: "absolute", left: 80, top: 1430, ...mono(26, M.ikincil), opacity: o(36) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    </AbsoluteFill>
  )
}

export const LansmanReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={ACILIS}>
      <Acilis />
    </Sequence>
    {OZELLIKLER.map((o, i) => (
      <Sequence key={i} from={ACILIS + i * OZELLIK} durationInFrames={OZELLIK}>
        <OzellikSahne o={o} i={i} />
      </Sequence>
    ))}
    <Sequence from={ACILIS + OZELLIKLER.length * OZELLIK}>
      <ReelsKapanis />
    </Sequence>
    {ses && <Audio src={staticFile("lansman/ses.wav")} />}
  </Kabuk>
)
