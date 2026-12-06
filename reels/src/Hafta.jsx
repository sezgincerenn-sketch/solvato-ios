// "Pazartesiden pazartesiye" tanıtımı (~40 sn), Solfado marka kimliğiyle (koyu ve açık tema): uygulamanın zemini, mor
// paleti, tek vurgu olarak logodaki amber, Outfit, kodlarda JetBrains Mono, yuvarlak köşeler. Haftanın her günü bir
// özellik; her sahne 120 BPM'de 8 vuruş, şekiller vuruşa oturur. Altta büyük kelime ve uygulamayı bilmeyene ne işe
// yaradığını anlatan iki satır. Uygulama ekranı, stok ya da yapay zekâ görseli yok; Solfie yalnız kapanışta.
// Renkler SolvatoCore Colors.swift'ten. Storyboard v5: 3 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, spring, staticFile, useCurrentFrame, Easing } from "remotion"
import { logoMark, solfie } from "../../scripts/reels/marka.mjs"
import smufl from "../../ios-native/SolvatoCore/Sources/SolvatoCore/Resources/smufl.json"

// Colors.swift'teki koyu ve açık tema değerleri. Koyu: bgDeep, text, textSecondary, violet300/400/600/950, amber400.
// Açık: bg, text, textSecondary, violetText (violet700), violet100 ışık, amber500 (açık zeminde okunur), beyaz tuş + border.
export const TEMA = {
  koyu: {
    bgDeep: "#080F1E", isik: "#2E1065", text: "#F8FAFC", ikincil: "#CBD5E1", etiket: "#C4B5FD", tus: "#F8FAFC", cubuk: "#F8FAFC", tusKenar: "transparent",
    mor400: "#A78BFA", mor600: "#7C3AED", mor950: "#2E1065", amber: "#FBBF24", amberYazi: "#FBBF24", hap: "#1E293B",
  },
  acik: {
    bgDeep: "#F8FAFC", isik: "#EDE9FE", text: "#0F172A", ikincil: "#334155", etiket: "#6D28D9", tus: "#FFFFFF", cubuk: "#0F172A", tusKenar: "rgba(15,23,42,.22)",
    mor400: "#8B5CF6", mor600: "#7C3AED", mor950: "#2E1065", amber: "#FBBF24", amberYazi: "#F59E0B", hap: "#FFFFFF",
  },
}
let M = TEMA.koyu
const ease = Easing.out(Easing.cubic)
const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }

/** 120 BPM: bir vuruş 15 kare; sahne 8 vuruş */
export const VURUS = 15
export const GIRIS = 8 * VURUS
export const GUN = 8 * VURUS
export const KAPANIS = 8 * VURUS
export const GUNLER = ["pzt", "sal", "car", "per", "cum", "cmt", "paz", "pzt2"]
export const HAFTA_SURE = GIRIS + GUNLER.length * GUN + KAPANIS

export const fonts = [
  ["Outfit", 600, "Outfit_600SemiBold"],
  ["Outfit", 700, "Outfit_700Bold"],
  ["Outfit", 800, "Outfit_800ExtraBold"],
  ["Mono", 500, "JetBrainsMono_500Medium"],
]
  .map(([f, w, n]) => `@font-face{font-family:${f};font-weight:${w};src:url(${staticFile(`fonts/${n}.ttf`)})}`)
  .join("")

const yaz = (size, renk = M.text, extra = {}) => ({ fontFamily: "Outfit", fontWeight: 800, fontSize: size, lineHeight: 0.92, letterSpacing: "-0.035em", color: renk, ...extra })
const mono = (size, renk = M.etiket) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.16em", color: renk })

/** Yaylı belirme: `an` karesinde 0'dan 1'e, hafif taşarak */
export const yay = (f, an, damping = 11) => spring({ frame: f - an, fps: 30, config: { damping, stiffness: 170 } })
/** Vuruş nabzı: her vuruşun başında 1'e çıkar, hızla söner */
export const nabiz = (f) => Math.exp(-(f % VURUS) / 3.5)

const Svg = ({ children }) => (
  <svg width="1080" height="1920" style={{ position: "absolute", inset: 0 }}>
    {children}
  </svg>
)

const Zemin = () => <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />

/** Hap: yuvarlak etiket (konu, şık, ünvan); `vurgu` amber dolgu */
const Hap = ({ children, x, y, s = 1, vurgu = false, size = 56, style }) => (
  <div
    style={{
      position: "absolute", left: x, top: y, transform: `scale(${s})`, transformOrigin: "left center", padding: "22px 40px",
      borderRadius: 999, background: vurgu ? M.amber : M.hap, border: `4px solid ${vurgu ? M.amber : M.mor600}`,
      fontFamily: "Outfit", fontWeight: 700, fontSize: size, color: vurgu ? "#0F172A" : M.text, whiteSpace: "nowrap", ...style,
    }}
  >
    {children}
  </div>
)

/** Gün sahnesi: üstte gün etiketi, ortada şekil (children), altta büyük kelime ve iki satır açıklama */
const Gun = ({ ad, no, kelime, satir, children }) => {
  const f = useCurrentFrame()
  const k = yay(f, 2, 14)
  const s = interpolate(f, [10, 18], [0, 1], cl)
  return (
    <AbsoluteFill>
      {children}
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, display: "flex", justifyContent: "space-between", ...mono(34) }}>
        <span>{ad}</span>
        <span>{no}</span>
      </div>
      <div style={{ position: "absolute", left: 70, top: 1250, ...yaz(220), transform: `translateY(${(1 - k) * 60}px)`, opacity: Math.min(1, k * 1.5) }}>{kelime}</div>
      <div style={{ position: "absolute", left: 80, right: 60, top: 1480, fontFamily: "Outfit", fontWeight: 600, fontSize: 50, lineHeight: 1.22, color: M.ikincil, opacity: s }}>{satir}</div>
    </AbsoluteFill>
  )
}

// MARK: Günler

/** Pazartesi: öğretmen konuları seçer (üç hap), haplar koda dönüşür */
const Pzt = () => {
  const f = useCurrentFrame()
  const top = interpolate(f, [58, 70], [1, 0], { ...cl, easing: Easing.in(Easing.cubic) })
  const kod = "K7M-2QX"
  const n = Math.max(0, Math.floor((f - 68) / 3))
  const kutu = yay(f, 64)
  return (
    <Gun ad="PAZARTESİ" no="1/7" kelime="Ödev." satir={<>Öğretmenin ne çalışacağını seçer, sana<br />bir kod verir. Kodu gir, pratiğe başla.</>}>
      <div style={{ position: "absolute", inset: 0, opacity: top, transform: `translateY(${(1 - top) * 120}px) scale(${0.85 + 0.15 * top})`, transformOrigin: "540px 900px" }}>
        <Hap x={110} y={380} s={yay(f, 4)}>Sol anahtarı</Hap>
        <Hap x={250} y={560} s={yay(f, 19)}>Do'dan Sol'e notalar</Hap>
        <Hap x={160} y={740} s={yay(f, 34)}>Günde 20 soru</Hap>
      </div>
      <div style={{ position: "absolute", left: 90, right: 90, top: 520, height: 300, borderRadius: 48, border: `6px solid ${M.mor600}`, background: M.hap, display: "flex", alignItems: "center", justifyContent: "center", transform: `scale(${kutu})`, opacity: f >= 64 ? 1 : 0, ...mono(150, M.mor400), letterSpacing: "0.04em" }}>
        {[...kod].map((c, i) => <span key={i} style={{ opacity: i < n ? 1 : 0, color: i > 3 ? M.amberYazi : undefined }}>{c}</span>)}
      </div>
    </Gun>
  )
}

/** SMuFL glifi (1 aralık = 250 birim, y yukarı) */
export const Glif = ({ ad, x, y, sp, fill }) => <path d={smufl[ad].d} transform={`translate(${x} ${y}) scale(${sp / 250} ${-sp / 250})`} fill={fill} />

/** Salı: porte ve Sol notası; üç şıktan "Sol" doğru çıkar */
const Sal = () => {
  const f = useCurrentFrame()
  const sp = 70, y0 = 380
  const ny = y0 + 3 * sp // Sol anahtarında alttan ikinci çizgi = Sol
  const d = yay(f, 4, 9)
  const dogru = f >= 66
  return (
    <Gun ad="SALI" no="2/7" kelime="Nota." satir={<>Porteyi oku, doğru notayı bul.<br />Sol ve Fa anahtarında.</>}>
      <Svg>
        {[...Array(5)].map((_, i) => <rect key={i} x="70" y={y0 + i * sp - 3} width="940" height="7" rx="3" fill={M.text} opacity=".85" />)}
        <Glif ad="gClef" x={100} y={y0 + 3 * sp} sp={sp} fill={M.text} />
        <g transform={`translate(0 ${(1 - d) * -260})`}>
          <Glif ad="noteheadBlack" x={560} y={ny} sp={sp} fill={dogru ? M.amber : M.mor600} />
          <rect x={560 + sp * 1.18 - 10} y={ny - sp * 3.5} width="10" height={sp * 3.5} fill={dogru ? M.amber : M.mor600} />
        </g>
      </Svg>
      {["Mi", "Sol", "La"].map((t, i) => (
        <Hap key={t} x={90 + i * 320} y={900} s={yay(f, 20 + i * 15)} vurgu={dogru && t === "Sol"} size={64} style={{ width: 260, textAlign: "center", transformOrigin: "center" }}>
          {t}
          {dogru && t === "Sol" ? " ✓" : ""}
        </Hap>
      ))}
    </Gun>
  )
}

/** Çarşamba: metronom vuruşa sallanır; dokunuş halkası her vuruşta yayılır */
const Car = () => {
  const f = useCurrentFrame()
  const a = Math.sin((f / VURUS) * Math.PI) * 22
  const g = yay(f, 2)
  const r = (f % VURUS) / VURUS
  return (
    <Gun ad="ÇARŞAMBA" no="3/7" kelime="Ritim." satir={<>Ritmi dinle, sonra ekrana<br />dokunarak sen çal.</>}>
      <Svg>
        <g transform={`translate(330 1150) scale(${g}) translate(-330 -1150)`}>
          <path d="M120 1150 L540 1150 Q556 1150 552 1134 L430 360 Q426 344 410 344 L250 344 Q234 344 230 360 L108 1134 Q104 1150 120 1150 Z" fill={M.mor600} />
          <g transform={`rotate(${a} 330 1110)`}>
            <rect x="320" y="250" width="20" height="880" rx="10" fill={M.cubuk} />
            <rect x="282" y="520" width="96" height="66" rx="18" fill={M.amber} />
          </g>
        </g>
        {f >= 60 && (
          <>
            <circle cx="820" cy="760" r={70 + r * 140} fill="none" stroke={M.amber} strokeWidth="14" opacity={1 - r} />
            <circle cx="820" cy="760" r={70 * (1 - 0.12 * nabiz(f))} fill={M.amber} />
          </>
        )}
      </Svg>
    </Gun>
  )
}

/** Perşembe: önce Do, sonra "?"; "?" Mi'ye döner; arkada ses halkaları */
const Per = () => {
  const f = useCurrentFrame()
  const cevap = f >= 75
  const don = interpolate(f, [72, 80], [1, -1], cl)
  return (
    <Gun ad="PERŞEMBE" no="4/7" kelime="Kulak." satir={<>Önce Do'yu, sonra bir notayı duyarsın.<br />Kulağınla hangisi olduğunu bul.</>}>
      <Svg>
        {[0, 1, 2, 3].map((i) => {
          const r = 60 + i * 120 + ((f * 4) % 120)
          return r < 480 ? <circle key={i} cx="0" cy="760" r={r} fill="none" stroke={M.mor600} strokeWidth="26" opacity={0.5} /> : null
        })}
      </Svg>
      <div style={{ position: "absolute", left: 330, top: 520, width: 280, height: 280, borderRadius: "50%", background: M.mor600, display: "flex", alignItems: "center", justifyContent: "center", ...yaz(110, "#FFFFFF"), transform: `scale(${yay(f, 4)})` }}>Do</div>
      <div style={{ position: "absolute", left: 680, top: 520, width: 280, height: 280, borderRadius: "50%", background: M.amber, display: "flex", alignItems: "center", justifyContent: "center", ...yaz(110, "#0F172A"), transform: `scale(${yay(f, 34)}) scaleX(${Math.abs(don) < 0.05 ? 0.05 : Math.abs(don)})` }}>
        {cevap ? "Mi" : "?"}
      </div>
    </Gun>
  )
}

/** Cuma: iki disk vuruşta çarpışır; ortada meydan okuma kodu */
const Cum = () => {
  const f = useCurrentFrame()
  const gel = interpolate(f, [2, 20], [260, 0], { ...cl, easing: ease })
  const carp = f >= 30 ? 30 * nabiz(f) : 0
  const kod = yay(f, 60)
  return (
    <Gun ad="CUMA" no="5/7" kelime="Oyun." satir={<>Soruları çöz, kodu arkadaşına gönder.<br />Aynı soruları o da çözsün, kim kazanacak?</>}>
      <div style={{ position: "absolute", left: -340 - gel + carp, top: 300, width: 820, height: 820, borderRadius: "50%", background: M.amber }} />
      <div style={{ position: "absolute", left: 600 + gel - carp, top: 300, width: 820, height: 820, borderRadius: "50%", background: M.mor600 }} />
      <div style={{ position: "absolute", left: 0, right: 0, top: 640, display: "flex", justifyContent: "center", opacity: f >= 60 ? 1 : 0 }}>
        <div style={{ padding: "26px 44px", borderRadius: 999, background: M.hap, border: `4px solid ${M.mor600}`, ...mono(72, M.text), letterSpacing: "0.08em", transform: `scale(${kod})` }}>ABCD-EFGH</div>
      </div>
    </Gun>
  )
}

/** Cumartesi: seri her vuruşta bir artar (1 → 6), sonra +20 XP ve yeni ünvan */
const Cmt = () => {
  const f = useCurrentFrame()
  const n = Math.min(6, 1 + Math.floor(f / VURUS))
  const zip = 1 + 0.08 * (f < 6 * VURUS ? nabiz(f) : 0)
  return (
    <Gun ad="CUMARTESİ" no="6/7" kelime="Seri." satir={<>Her gün çalış, serin büyüsün.<br />XP topla, yeni ünvanlar aç.</>}>
      <div style={{ position: "absolute", left: 110, top: 240, ...yaz(900, M.amber, { lineHeight: 0.85 }), transform: `scale(${zip})`, transformOrigin: "300px 600px", fontVariantNumeric: "tabular-nums" }}>{n}</div>
      <div style={{ position: "absolute", left: 640, top: 360, ...yaz(64, M.ikincil, { letterSpacing: "-0.01em" }) }}>günlük<br />seri</div>
      <Hap x={620} y={620} s={yay(f, 82)} size={60}>+20 XP</Hap>
      <Hap x={620} y={790} s={yay(f, 92)} vurgu size={60}>Çırak</Hap>
    </Gun>
  )
}

/** Pazar: haftanın çubukları vuruşlarla dolar, ok vuruşta fırlar */
const Paz = () => {
  const f = useCurrentFrame()
  const uc = interpolate(f, [78, 104], [0, -420], { ...cl, easing: Easing.in(Easing.cubic) })
  const boy = [0.45, 0.7, 0.35, 0.8, 0.6, 0.9, 1]
  return (
    <Gun ad="PAZAR" no="7/7" kelime="Rapor." satir={<>Haftanın özeti tek dokunuşla<br />öğretmeninde.</>}>
      <Svg>
        <g transform={`translate(0 ${uc}) scale(1 ${1 + 0.06 * (f >= 60 && f < 78 ? nabiz(f) : 0)})`} style={{ transformOrigin: "540px 700px" }}>
          <rect x="490" y="330" width="100" height="560" rx="50" fill={M.mor400} />
          <path d="M540 170 L780 430 Q795 450 770 450 L310 450 Q285 450 300 430 Z" fill={M.mor400} />
        </g>
        {boy.map((b, i) => {
          const h = b * 240 * yay(f, 4 + i * 7)
          return <rect key={i} x={80 + i * 136} y={1170 - h} width="96" height={Math.max(0, h)} rx="16" fill={i === 6 ? M.amber : M.mor600} />
        })}
      </Svg>
    </Gun>
  )
}

/** İkinci pazartesi: dev piyano tuşları, vuruşlarda sırayla basılır (biri amber, logodaki gibi) */
const Pzt2 = () => {
  const f = useCurrentFrame()
  const sira = [0, 2, 4, 2, 1, 3, 2, 2]
  const basili = sira[Math.floor(f / VURUS) % 8]
  const bas = (i) => (i === basili ? 22 * nabiz(f) : 0)
  return (
    <Gun ad="PAZARTESİ" no="1/7" kelime="Ders." satir={<>Ders günü geldi.<br />Bu sefer hazırsın.</>}>
      <Svg>
        {[...Array(5)].map((_, i) => (
          <rect key={i} x={-60 + i * 250} y={260 + bas(i)} width="232" height="920" rx="40" fill={i === 2 ? M.amber : M.tus} stroke={i === 2 ? "none" : M.tusKenar} strokeWidth="4" />
        ))}
        {[0, 1, 3].map((i) => <rect key={i} x={-60 + i * 250 + 168} y="260" width="146" height="540" rx="30" fill={M.mor950} />)}
      </Svg>
    </Gun>
  )
}

// MARK: Giriş ve kapanış

const Giris = () => {
  const f = useCurrentFrame()
  const a = yay(f, 4, 13)
  const b = yay(f, 19, 13)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, ...mono(34) }}>PİYANO ÖĞRENCİLERİ İÇİN</div>
      <div style={{ position: "absolute", left: 70, top: 640, ...yaz(150), transform: `translateY(${(1 - a) * 80}px)`, opacity: Math.min(1, a * 1.5) }}>Pazartesiden</div>
      <div style={{ position: "absolute", left: 70, top: 795, ...yaz(150, M.mor400), transform: `translateY(${(1 - b) * 80}px)`, opacity: Math.min(1, b * 1.5) }}>pazartesiye.</div>
      <div style={{ position: "absolute", left: 80, right: 60, top: 1020, fontFamily: "Outfit", fontWeight: 600, fontSize: 52, lineHeight: 1.22, color: M.ikincil, opacity: interpolate(f, [40, 50], [0, 1], cl) }}>
        Piyano dersin haftada bir gün.<br />Aradaki altı gün Solfado'yla pratik.
      </div>
    </AbsoluteFill>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  const zipla = f >= 15 ? -26 * nabiz(f) : 0
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 600, top: 240, transform: `translateY(${zipla}px) scale(${yay(f, 2)})`, transformOrigin: "center bottom" }} dangerouslySetInnerHTML={{ __html: solfie(400, "cheer") }} />
      <div style={{ position: "absolute", left: 70, top: 700, transform: `scale(${yay(f, 8)})`, transformOrigin: "left center" }} dangerouslySetInnerHTML={{ __html: logoMark(200) }} />
      <div style={{ position: "absolute", left: 70, top: 930, ...yaz(230), opacity: o(12) }}>
        Solf<span style={{ color: M.mor400 }}>ado</span>
      </div>
      <div style={{ position: "absolute", left: 80, top: 1200, ...yaz(64, M.text, { letterSpacing: "-0.02em" }), opacity: o(24) }}>Çok yakında App Store'da</div>
      <div style={{ position: "absolute", left: 80, top: 1290, ...mono(26, M.ikincil), opacity: o(34) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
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
