// Tanıtım videosu (35 sn, minimal): uygulama ekranı yok. İki stok çekim (Pexels, siyah-beyaz: öğretmenin kalemi,
// piyanoda eller) ve aradaki koyu zeminli tipografi sahneleri: konular, kolaylık, seri ve ünvan, meydan okuma,
// ilerleme, öğretmen kodu, haftalık rapor. Storyboard: 3 Aralık v3. Stok dosyalar public/tanitim/ (lisans: README).
import React from "react"
import { AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, Easing } from "remotion"
import { logoMark } from "../../scripts/reels/marka.mjs"

const C = { bg: "#080F1E", text: "#F8FAFC", muted: "#94A3B8", line: "#1E293B", violet: "#A78BFA", amber: "#FBBF24" }
const ease = Easing.out(Easing.cubic)

export const SAHNE = [
  ["kalem", 90],
  ["gunler", 75],
  ["logo", 75],
  ["konular", 90],
  ["kolay", 75],
  ["seri", 90],
  ["meydan", 75],
  ["ilerleme", 90],
  ["ogretmen", 90],
  ["rapor", 75],
  ["eller", 120],
  ["kapanis", 105],
]
export const TANITIM_SURE = SAHNE.reduce((a, [, d]) => a + d, 0)

const fonts = [
  ["Outfit", 500, "Outfit_500Medium"],
  ["Outfit", 600, "Outfit_600SemiBold"],
  ["Outfit", 700, "Outfit_700Bold"],
  ["Outfit", 800, "Outfit_800ExtraBold"],
  ["Mono", 500, "JetBrainsMono_500Medium"],
]
  .map(([f, w, n]) => `@font-face{font-family:${f};font-weight:${w};src:url(${staticFile(`fonts/${n}.ttf`)})}`)
  .join("")

/** Görünme: `bas` karesinden itibaren 10 karede belirir, 24 px yukarı kayar */
const useGir = (bas = 0, sure = 10) => {
  const f = useCurrentFrame()
  return {
    opacity: interpolate(f, [bas, bas + sure], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" }),
    transform: `translateY(${interpolate(f, [bas, bas + sure + 4], [24, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: ease })}px)`,
  }
}

const Baslik = ({ children, bas = 0, size = 96, style }) => (
  <div style={{ fontWeight: 800, fontSize: size, lineHeight: 1.05, letterSpacing: "-0.03em", ...useGir(bas), ...style }}>
    {children}
  </div>
)
const Mor = ({ children }) => <span style={{ color: C.violet }}>{children}</span>
const Orta = ({ children, gap = 56 }) => (
  <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column", gap, textAlign: "center", padding: "0 90px" }}>
    {children}
  </AbsoluteFill>
)

/** Stok çekim: siyah-beyaz, altta koyulaşan geçiş, yavaş yakınlaşma */
const Cekim = ({ children, sure, yazi }) => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <AbsoluteFill style={{ transform: `scale(${interpolate(f, [0, sure], [1, 1.07])})` }}>{children}</AbsoluteFill>
      <AbsoluteFill style={{ background: `linear-gradient(180deg, rgba(8,15,30,.15) 30%, ${C.bg} 92%)` }} />
      <AbsoluteFill style={{ justifyContent: "flex-end", padding: "0 90px 380px" }}>
        <Baslik bas={8}>{yazi}</Baslik>
      </AbsoluteFill>
    </AbsoluteFill>
  )
}

const Kalem = () => (
  <Cekim sure={90} yazi={<>Ders haftada <Mor>bir.</Mor></>}>
    <Img src={staticFile("tanitim/kalem.jpg")} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
  </Cekim>
)

const Eller = () => (
  <Cekim sure={120} yazi={<>Ders günü <Mor>hazırsın.</Mor></>}>
    <OffthreadVideo src={staticFile("tanitim/eller.mp4")} muted style={{ width: "100%", height: "100%", objectFit: "cover" }} />
  </Cekim>
)

/** Haftanın yedi günü: ilki (ders) dolu, kalan altısı sırayla yanar */
const Gunler = () => {
  const f = useCurrentFrame()
  return (
    <Orta gap={90}>
      <Baslik bas={2}>Peki diğer<br />altı gün?</Baslik>
      <div style={{ display: "flex", gap: 34 }}>
        {[...Array(7)].map((_, i) => {
          const on = i === 0 ? 1 : interpolate(f, [24 + i * 6, 30 + i * 6], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" })
          return (
            <div
              key={i}
              style={{
                width: 64, height: 64, borderRadius: 32, border: `4px solid ${i === 0 ? C.text : C.violet}`,
                background: i === 0 ? C.text : `rgba(167,139,250,${on})`, opacity: i === 0 ? 1 : 0.35 + 0.65 * on,
              }}
            />
          )
        })}
      </div>
    </Orta>
  )
}

const Kelime = ({ children, size, renk }) => (
  <span style={{ fontWeight: 800, fontSize: size, letterSpacing: "-0.03em", color: renk }}>{children}</span>
)

const Logo = () => {
  const s = useGir(0, 14)
  return (
    <Orta gap={36}>
      <div style={s}>
        <Kelime size={190}>Solf</Kelime>
        <Kelime size={190} renk={C.violet}>ado</Kelime>
      </div>
      <div style={{ fontWeight: 600, fontSize: 52, color: C.muted, ...useGir(14) }}>Ders arası pratik</div>
    </Orta>
  )
}

const Konular = () => (
  <AbsoluteFill style={{ justifyContent: "center", padding: "0 110px", gap: 6 }}>
    {["Nota.", "Ritim.", "Kulak.", "Akor."].map((k, i) => (
      <Baslik key={k} bas={i * 15} size={180} style={{ color: i === 3 ? C.violet : C.text }}>
        {k}
      </Baslik>
    ))}
  </AbsoluteFill>
)

/** Tek dokunuş: halka yayılır, ortadaki daire dolar */
const Kolay = () => {
  const f = useCurrentFrame()
  const r = interpolate(f, [18, 42], [1, 1.9], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: ease })
  const ro = interpolate(f, [18, 42], [0.8, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" })
  const dolu = interpolate(f, [16, 22], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" })
  return (
    <Orta gap={110}>
      <div style={{ position: "relative", width: 200, height: 200 }}>
        <div style={{ position: "absolute", inset: 0, borderRadius: 100, border: `4px solid ${C.violet}`, transform: `scale(${r})`, opacity: ro }} />
        <div style={{ position: "absolute", inset: 0, borderRadius: 100, border: `4px solid ${C.violet}`, background: `rgba(167,139,250,${dolu})` }} />
        <svg viewBox="0 0 100 100" style={{ position: "absolute", inset: 0 }}>
          <path d="M42 34 L68 50 L42 66 Z" fill={dolu > 0.5 ? C.bg : C.violet} />
        </svg>
      </div>
      <Baslik bas={30}>Aç, dokun, <Mor>başla.</Mor></Baslik>
    </Orta>
  )
}

const Etiket = ({ children, bas = 0 }) => (
  <div style={{ fontWeight: 600, fontSize: 46, color: C.muted, letterSpacing: "0.02em", ...useGir(bas) }}>{children}</div>
)

/** Seri 1 → 7 sayar, ardından ünvan belirir */
const Seri = () => {
  const f = useCurrentFrame()
  const n = Math.min(7, 1 + Math.floor(Math.max(0, f - 4) / 5))
  return (
    <Orta gap={30}>
      <Etiket>Günlük seri</Etiket>
      <div style={{ fontWeight: 800, fontSize: 360, lineHeight: 1, letterSpacing: "-0.04em", fontVariantNumeric: "tabular-nums" }}>{n}</div>
      <div style={{ height: 2, width: 260, background: C.line, margin: "30px 0" }} />
      <div style={{ ...useGir(46), display: "flex", flexDirection: "column", gap: 14, alignItems: "center" }}>
        <span style={{ fontFamily: "Mono", fontWeight: 500, fontSize: 44, color: C.amber }}>+20 XP</span>
        <Kelime size={96} renk={C.violet}>Nota Avcısı</Kelime>
      </div>
    </Orta>
  )
}

/** Kod harf harf yazılır (meydan okuma ve öğretmen kodu) */
const Kod = ({ kod, bas = 0, hiz = 3 }) => {
  const f = useCurrentFrame()
  const k = Math.max(0, Math.floor((f - bas) / hiz))
  return (
    <div
      style={{
        fontFamily: "Mono", fontWeight: 500, fontSize: 104, letterSpacing: "0.06em", padding: "30px 54px",
        border: `3px solid ${C.line}`, borderRadius: 32, color: C.text, ...useGir(bas - 6),
      }}
    >
      {kod.slice(0, k)}
      <span style={{ color: k < kod.length ? C.violet : "transparent" }}>{kod.slice(k, k + 1).replace(/./, "_")}</span>
      <span style={{ color: "transparent" }}>{kod.slice(k + 1)}</span>
    </div>
  )
}

const Meydan = () => (
  <Orta gap={90}>
    <Baslik>Arkadaşına<br /><Mor>meydan oku.</Mor></Baslik>
    <Kod kod="ABCD-EFGH" bas={18} />
  </Orta>
)

/** Haftanın çubukları dolar; zorlanılan gün amberden mora döner */
const Ilerleme = () => {
  const f = useCurrentFrame()
  const boy = [0.55, 0.8, 0.35, 0.7, 0.9, 0.6, 1]
  return (
    <Orta gap={110}>
      <div style={{ display: "flex", gap: 30, alignItems: "flex-end", height: 460 }}>
        {boy.map((b, i) => {
          const h = interpolate(f, [4 + i * 4, 22 + i * 4], [0, b * 460], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: ease })
          const zor = i === 2
          const renk = zor ? (f < 58 ? C.amber : C.violet) : "rgba(167,139,250,.35)"
          const hz = zor ? h + interpolate(f, [58, 76], [0, 0.5 * 460], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: ease }) : h
          return <div key={i} style={{ width: 70, height: hz, borderRadius: 18, background: renk }} />
        })}
      </div>
      <Baslik bas={10}>Nerede <Mor>zorlandığını</Mor><br />gör.</Baslik>
    </Orta>
  )
}

const Ogretmen = () => (
  <Orta gap={40}>
    <Etiket>Öğretmen kodu</Etiket>
    <Kod kod="K7M-2QX" bas={8} />
    <div style={{ height: 60 }} />
    <Baslik bas={34}>Öğretmenin seçer,<br /><Mor>sen çalışırsın.</Mor></Baslik>
  </Orta>
)

/** Paylaş simgesi yukarı kalkar */
const Rapor = () => {
  const f = useCurrentFrame()
  const y = interpolate(f, [14, 34], [0, -26], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: ease })
  return (
    <Orta gap={100}>
      <svg width="150" height="215" viewBox="0 -14 60 86" style={{ overflow: "visible" }} fill="none" stroke={C.violet} strokeWidth="4" strokeLinecap="round" strokeLinejoin="round">
        <path d="M20 28 H12 V66 H48 V28 H40" />
        <g transform={`translate(0 ${y / 3})`}>
          <path d="M30 44 V6 M18 17 L30 5 L42 17" />
        </g>
      </svg>
      <Baslik bas={6}>Haftalık raporun<br /><Mor>öğretmeninde.</Mor></Baslik>
    </Orta>
  )
}

const Kapanis = () => (
  <Orta gap={40}>
    <div style={{ display: "flex", alignItems: "center", gap: 30, ...useGir(0, 14) }}>
      <div dangerouslySetInnerHTML={{ __html: logoMark(150) }} style={{ lineHeight: 0 }} />
      <div>
        <Kelime size={130}>Solf</Kelime>
        <Kelime size={130} renk={C.violet}>ado</Kelime>
      </div>
    </div>
    <div style={{ fontWeight: 700, fontSize: 64, marginTop: 40, ...useGir(14) }}>Çok yakında App Store'da</div>
    <div style={{ fontWeight: 500, fontSize: 38, color: C.muted, ...useGir(24) }}>iPhone ve iPad · ücretsiz · reklamsız</div>
  </Orta>
)

const BILESEN = { kalem: Kalem, gunler: Gunler, logo: Logo, konular: Konular, kolay: Kolay, seri: Seri, meydan: Meydan, ilerleme: Ilerleme, ogretmen: Ogretmen, rapor: Rapor, eller: Eller, kapanis: Kapanis }

export const Tanitim = ({ ses = true }) => {
  let bas = 0
  return (
    <AbsoluteFill style={{ background: C.bg, color: C.text, fontFamily: "Outfit" }}>
      <style>{fonts}</style>
      {SAHNE.map(([ad, sure]) => {
        const B = BILESEN[ad]
        const el = (
          <Sequence key={ad} from={bas} durationInFrames={sure}>
            <B />
          </Sequence>
        )
        bas += sure
        return el
      })}
      {ses && <Audio src={staticFile("tanitim/ses.wav")} />}
    </AbsoluteFill>
  )
}
