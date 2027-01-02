// Google Play tanıtım videosu (1080×1920, açık ve renkli zeminler, 150 BPM): uygulamayı baştan sona hızlı gösterir.
// Görüntüler gerçek Android ekranlarından hareketli kayıt (public/android/*.mp4; ekran-kaydi/kayit.sh), dokunuşlar da
// gerçek. Bir ölçü 48 kare, bir vuruş 12 kare; müzik (ses/android.py) SAHNELER, TUR_DOGRU ve RITIM_VURUS'u buradan okur.
// Ceren, 2 Ocak: ilk sürüm (45 sn) yavaştı, "daha hızlı, hareketli, eğlenceli".
import React from "react"
import { AbsoluteFill, Audio, Freeze, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, govde, Kabuk, Imza, Logo, Ad, Solfie, Telefon, Konfeti } from "./Lansman.jsx"
import { yay } from "./Hafta.jsx"

const V = 12 // vuruş (kare)
const O = 4 * V // ölçü
const EN = 884 // kaydın eni
const DOLGU = 46 // kaydın üstüne eklenen boşluk (telefon köşesi başlığı kesmesin)
const vurus = (f) => Math.exp(-(f % V) / 3)
/** Kare eşlemesi: sahne karesi → kayıt karesi */
const esle = (f, a, b) => Math.round(interpolate(f, a, b, cl))

/** Kayıttan tek kare: kayıt istenen hızda, dura kalka oynatılabilir */
const Kayit = ({ ad, kare }) => (
  <Freeze frame={kare}>
    <OffthreadVideo src={staticFile(`android/${ad}.mp4`)} muted style={{ width: "100%", display: "block" }} />
  </Freeze>
)

/** Dokunuş: kayıttaki yerinde parmak izi ve halka. `t`: [[sahne karesi, x, y], …] (kayıt pikseli) */
const Dokunus = ({ f, t, o }) =>
  t.map(([an, x, y], i) => {
    const g = f - an
    if (g < -5 || g > 11) return null
    const r = interpolate(g, [0, 11], [40, 150], cl)
    return (
      <React.Fragment key={i}>
        <div style={{ position: "absolute", left: x * o - 38, top: (y + DOLGU) * o - 38, width: 76, height: 76, borderRadius: 99, background: "rgba(91,33,182,.55)", border: "5px solid #fff", boxSizing: "border-box", boxShadow: "0 8px 24px rgba(46,16,101,.4)", transform: `scale(${interpolate(g, [-5, 0, 4], [1.7, 0.8, 1], cl)})`, opacity: interpolate(g, [-5, -2, 5, 9], [0, 1, 1, 0], cl) }} />
        {g >= 0 && <div style={{ position: "absolute", left: x * o - r, top: (y + DOLGU) * o - r, width: 2 * r, height: 2 * r, borderRadius: 999, border: `8px solid ${M.mor400}`, boxSizing: "border-box", opacity: 1 - g / 11 }} />}
      </React.Fragment>
    )
  })

/** Kayıt oynayan telefon: yaylanarak girer, vuruşta hafif zıplar */
const Cihaz = ({ ad, kare, t = [], w = 600, x = 240, y = 580, don = 0, yon = 1, buyu = 0 }) => {
  const f = useCurrentFrame()
  const g = yay(f, 0, 12)
  const o = (w * 0.93) / EN
  return (
    <div style={{ position: "absolute", inset: 0, transform: `translate(${(1 - g) * 700 * yon}px, ${(1 - g) * 500}px) rotate(${(1 - g) * 25 * yon}deg) scale(${1 + 0.012 * vurus(f) + buyu})`, transformOrigin: "50% 70%" }}>
      <Telefon w={w} x={x} y={y} don={don}>
        <div style={{ paddingTop: DOLGU * o, background: "#F8FAFC" }}>
          <Kayit ad={ad} kare={kare} />
        </div>
        <Dokunus f={f} t={t} o={o} />
      </Telefon>
    </div>
  )
}

/** Kelimeler vuruşla tek tek patlar. `k`: [[kelime, mor mu, kare], …]; "\n" yeni satır */
const Patlak = ({ k, size = 122, top = 300 }) => {
  const f = useCurrentFrame()
  return (
    <div style={{ position: "absolute", left: 66, right: 40, top, ...yaz(size) }}>
      {k.map(([s, mor, an], i) =>
        s === "\n" ? <br key={i} /> : (
          <span key={i} style={{ display: "inline-block", marginRight: "0.22em", color: mor ? "#7C3AED" : M.text, transform: `scale(${an < 0 ? 1 : yay(f, an, 9)}) rotate(${an < 0 ? 0 : (1 - yay(f, an, 9)) * (i % 2 ? 14 : -14)}deg)`, transformOrigin: "left bottom" }}>
            {s}
          </span>
        ),
      )}
    </div>
  )
}

/** Çıkartma: kısa söz, yana yatık hap */
const Cikartma = ({ an, x, y, renk, yazi = "#fff", don = -8, size = 70, children }) => {
  const f = useCurrentFrame()
  if (f < an) return null
  return (
    <div style={{ position: "absolute", left: x, top: y, padding: "18px 38px 22px", borderRadius: 999, background: renk, ...yaz(size, yazi), whiteSpace: "nowrap", boxShadow: "0 20px 44px rgba(46,16,101,.28)", transform: `scale(${yay(f, an, 8)}) rotate(${don}deg)` }}>
      {children}
    </div>
  )
}

// MARK: Sahneler

const Acilis = () => {
  const f = useCurrentFrame()
  const g = yay(f, 3 * V, 10)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", inset: 0, transform: `scale(${1 + 0.03 * vurus(f)})`, transformOrigin: "50% 75%" }}>
        {f >= 3 * V && <Telefon ekran="android-ogren" w={430} x={325 - 270 * g} y={880} don={-10 * g} />}
        {f >= 3 * V && <Telefon ekran="android-soru" w={430} x={325 + 270 * g} y={880} don={10 * g} />}
        <Telefon ekran="android-ana" w={480} x={300} y={790 + (1 - yay(f, -6, 12)) * 600} don={f < 3 * V ? Math.sin(f / 2) * 2 : 0} />
      </div>
      <Konfeti f={f} an={3 * V} x={540} y={1250} n={110} guc={0.95} />
      <Patlak size={150} top={300} k={[["Solfado", 0, -1], ["\n"], ["artık", 0, V], ["\n"], ["Android'de!", 1, 3 * V]]} />
    </AbsoluteFill>
  )
}

const TUR_DOGRU = [48, 72, 96]
const Tur = () => {
  const f = useCurrentFrame()
  const kalan = interpolate(f, [4, 44], [100, 0], cl)
  const n = TUR_DOGRU.filter((a) => f >= a + 2).length
  return (
    <AbsoluteFill>
      <Patlak k={[["Bu", 0, -1], ["nota", 0, -1], ["\n"], ["hangisi?", 1, V / 2]]} />
      <Cihaz ad="tur" kare={esle(f, [38, 48, 72, 96, 120], [0, 8, 43, 78, 112])} t={[[48, 801, 1535], [72, 561, 1535], [96, 801, 1535]]} don={2} buyu={f >= 48 ? 0.02 * Math.exp(-((f - 48) % 24) / 4) : 0} />
      {n === 0 ? (
        <div style={{ position: "absolute", left: 70, right: 70, top: 556, height: 20, borderRadius: 10, background: "rgba(124,58,237,.18)" }}>
          <div style={{ width: `${kalan}%`, height: 20, borderRadius: 10, background: "#7C3AED" }} />
        </div>
      ) : (
        <Sequence from={TUR_DOGRU[n - 1] + 2} layout="none">
          <Cikartma an={0} x={n % 2 ? 640 : 90} y={n % 2 ? 1230 : 1180} renk="#10B981" don={n % 2 ? 8 : -9} size={88}>
            {["Si!", "Sol!", "Yine Si!"][n - 1]}
          </Cikartma>
        </Sequence>
      )}
    </AbsoluteFill>
  )
}
const Yanlis = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Patlak k={[["Yanılırsan", 0, 0], ["\n"], ["doğrusunu", 1, V], ["gör.", 1, V + 6]]} />
      <Cihaz ad="tur" kare={esle(f, [0, 10, 50], [105, 113, 152])} t={[[10, 82, 1535]]} don={-2} yon={-1} w={600} />
      <Cikartma an={30} x={560} y={1180} renk="#FBBF24" yazi="#0F172A">Cevap La</Cikartma>
    </AbsoluteFill>
  )
}
const Ogren = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Patlak k={[["Takıldın", 0, 0], ["mı?", 0, 4], ["\n"], ["Öğren.", 1, V]]} />
      <Cihaz ad="ogren" kare={esle(f, [14, 22, 36], [4, 12, 29])} t={[[22, 442, 804]]} don={3} />
    </AbsoluteFill>
  )
}

const KELIME = [["Mi", "safir", "#D97706"], ["Sol", "a", "#059669"], ["Si", "lgiyi", "#7C3AED"], ["Re", "çele", "#EA580C"], ["F", "ırlattı", "#16A34A"]]
const Ezber = () => {
  const f = useCurrentFrame()
  const o = 940 / 680
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 310, ...yaz(92) }}>Tek cümleyle ezberle.</div>
      <div style={{ position: "absolute", left: 70, top: 440, width: 940, height: 240 * o, borderRadius: 48, overflow: "hidden", background: "#fff", boxShadow: "0 30px 60px rgba(46,16,101,.18)", transform: `scale(${yay(f, 0, 12)})` }}>
        <Img src={staticFile("android/ezber.png")} style={{ width: 940, display: "block" }} />
        {KELIME.map(([, , renk], i) => {
          const g = f - i * V
          if (g < 0 || g > 12) return null
          const r = 30 + g * 5
          return <div key={i} style={{ position: "absolute", left: (157 + 110 * i) * o - r, top: (154 - 25 * i) * o - r, width: 2 * r, height: 2 * r, borderRadius: 999, border: `9px solid ${renk}`, boxSizing: "border-box", opacity: 1 - g / 12 }} />
        })}
      </div>
      {KELIME.map(([b, s, renk], i) => (
        <div key={i} style={{ position: "absolute", left: 70 + i * 62, top: 830 + i * 148, ...yaz(150), transform: `scale(${yay(f, i * V, 8) * (f >= 5 * V ? 1 + 0.03 * vurus(f) : 1)}) rotate(${(1 - yay(f, i * V, 8)) * -16}deg)`, transformOrigin: "left center" }}>
          <span style={{ color: renk }}>{b}</span>
          {s}
        </div>
      ))}
    </AbsoluteFill>
  )
}

const RITIM_VURUS = [48, 72, 78, 84, 96, 108, 114, 120]
const Ritim = () => {
  const f = useCurrentFrame()
  const son = RITIM_VURUS.filter((a) => f >= a)
  const g = son.length ? f - son[son.length - 1] : 99
  const bitti = f >= 156
  return (
    <AbsoluteFill>
      {g < 9 && <AbsoluteFill style={{ background: "#22D3EE", opacity: 0.35 * (1 - g / 9) }} />}
      {f < 48 ? <Patlak k={[["Ritmi", 0, 0], ["tut:", 0, 4], ["\n"], [f < 24 ? "üç…" : "dört…", 1, f < 24 ? 0 : 24]]} /> : !bitti ? <Patlak k={[["Şimdi", 0, -1], ["\n"], ["sen dokun!", 1, 48]]} /> : <Patlak k={[["Hepsi", 0, 156], ["\n"], ["yerinde!", 1, 162]]} />}
      <Cihaz ad="ritim" kare={Math.min(284, Math.round(64.5 + f * 1.1837))} t={RITIM_VURUS.map((a) => [a, 640, 1600])} buyu={g < 9 ? 0.025 * (1 - g / 9) : 0} />
      {bitti && <Cikartma an={160} x={600} y={1210} renk="#10B981" size={120} don={-9}>%100</Cikartma>}
      <Konfeti f={f} an={160} x={720} y={1250} n={60} guc={0.9} />
    </AbsoluteFill>
  )
}
const Duello = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Patlak k={[["Tek telefon,", 0, 0], ["\n"], ["iki oyuncu!", 1, V]]} />
      <Cihaz ad="duello" kare={esle(f, [0, 24, 40, 46, 60, 96], [0, 10, 30, 70, 80, 116])} t={[[24, 650, 1699], [60, 651, 82]]} don={-3} yon={-1} />
      {f < 50 && <Cikartma an={27} x={80} y={1120} size={62} renk="#7C3AED">1. oyuncu bildi!</Cikartma>}
      <Cikartma an={63} x={330} y={960} size={62} renk="#F59E0B" yazi="#0F172A" don={6}>2. oyuncu da bildi!</Cikartma>
    </AbsoluteFill>
  )
}
const Seri = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Patlak k={[["Her", 0, 0], ["gün", 0, 4], ["çalış,", 0, 8], ["\n"], ["serin büyüsün!", 1, V + 6]]} />
      <Cihaz ad="kutlama" kare={esle(f, [0, 90], [4, 52])} don={2} buyu={0.03 * (1 - Math.min(1, f / 90))} />
      <Konfeti f={f} an={10} x={540} y={900} n={80} />
    </AbsoluteFill>
  )
}
const Kod = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <Patlak k={[["Öğretmenin", 0, 0], ["\n"], ["kod", 1, V], ["göndersin.", 1, V + 4]]} />
      <Cihaz ad="kod" kare={esle(f, [6, 12, 40, 48, 80], [6, 9, 36, 40, 80])} t={[[12, 338, 447], [46, 717, 447]]} don={-2} yon={-1} w={640} x={220} />
      <Cikartma an={54} x={400} y={1400} renk="#10B981">Her şey hazır!</Cikartma>
    </AbsoluteFill>
  )
}
const Kapanis = () => {
  const f = useCurrentFrame()
  const z = (a) => ({ transform: `scale(${yay(f, a, 9)})`, transformOrigin: "left center" })
  return (
    <AbsoluteFill>
      <Solfie x={610} y={300 - 46 * Math.abs(Math.sin((f * Math.PI) / (2 * V)))} boy={380} style={{ transform: `scale(${yay(f, 0, 9)}) rotate(${Math.sin((f * Math.PI) / (2 * V)) * 7}deg)`, transformOrigin: "center bottom" }} />
      <Logo x={70} y={650} boy={180} s={yay(f, 2, 9)} />
      <div style={{ position: "absolute", inset: 0, transform: `scale(${yay(f, 4, 10)})`, transformOrigin: "20% 50%" }}>
        <Ad x={66} y={870} size={210} />
      </div>
      <div style={{ position: "absolute", left: 74, top: 1110, ...yaz(76, M.text, { letterSpacing: "-0.02em" }), ...z(V) }}>Ücretsiz ve reklamsız.</div>
      <div style={{ position: "absolute", left: 74, top: 1240, ...z(2 * V) }}>
        <div style={{ display: "flex", gap: 30, transform: `scale(${1 + 0.02 * vurus(f)})`, transformOrigin: "left center" }}>
          <Img src={staticFile("rozet/google-play.png")} style={{ height: 112, width: 112 * (646 / 192) }} />
          <Img src={staticFile("rozet/app-store.svg")} style={{ height: 112, width: 112 * (151.29018 / 40) }} />
        </div>
      </div>
      <div style={{ position: "absolute", left: 76, top: 1400, ...govde(50), ...z(3 * V) }}>İlk soruyu bugün çöz.</div>
      <Konfeti f={f} an={2} x={800} y={650} n={80} />
    </AbsoluteFill>
  )
}

/** ad (müzik de okur), ölçü, zemin, geçiş dairesinin merkezi, çizim */
export const SAHNELER = [
  ["acilis", 2, "#EDE9FE", "50% 50%", Acilis],
  ["tur", 2.5, "#DBEAFE", "50% 60%", Tur],
  ["yanlis", 1.5, "#FFE4E6", "75% 80%", Yanlis],
  ["ogren", 1, "#EDE9FE", "20% 30%", Ogren],
  ["ezber", 2, "#FEF3C7", "50% 45%", Ezber],
  ["ritim", 4, "#CFFAFE", "50% 80%", Ritim],
  ["duello", 2, "#EDE9FE", "80% 20%", Duello],
  ["seri", 2, "#FFEDD5", "50% 50%", Seri],
  ["kod", 2, "#D1FAE5", "20% 80%", Kod],
  ["kapanis", 2.5, "#F5F3FF", "50% 50%", Kapanis],
]
const GECIS = 8
const bas = SAHNELER.map((_, i) => O * SAHNELER.slice(0, i).reduce((t, s) => t + s[1], 0))
export const ANDROID_SURE = O * SAHNELER.reduce((t, s) => t + s[1], 0)

/** Sahne: öncekinin üstünde büyüyen daireyle açılır */
const Acil = ({ zemin, merkez, ilk, children }) => {
  const f = useCurrentFrame()
  const r = ilk ? 200 : interpolate(f, [0, GECIS], [0, 130], cl)
  return (
    <AbsoluteFill style={{ clipPath: r >= 130 ? undefined : `circle(${r}% at ${merkez})` }}>
      <AbsoluteFill style={{ background: `radial-gradient(90% 55% at 50% 62%, #fff 0%, ${zemin} 100%)` }} />
      {children}
    </AbsoluteFill>
  )
}

export const AndroidTanitim = ({ ses = true }) => (
  <Kabuk>
    {SAHNELER.map(([ad, n, zemin, merkez, S], i) => (
      <Sequence key={ad} from={bas[i]} durationInFrames={n * O + (i < SAHNELER.length - 1 ? GECIS : 0)}>
        <Acil zemin={zemin} merkez={merkez} ilk={i === 0}>
          <S />
        </Acil>
      </Sequence>
    ))}
    <Imza />
    {ses && <Audio src={staticFile("android/muzik.wav")} />}
  </Kabuk>
)
