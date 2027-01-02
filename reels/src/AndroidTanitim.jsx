// Google Play tanıtım videosu (1080×1920, açık zemin, 75 BPM): her sahne bir özelliği anlatır. Üstte başlık ve ne işe
// yaradığını söyleyen cümle, altta yeri hiç değişmeyen telefon; önemli yazı `Buyutec` ile büyür. Görüntüler gerçek Android
// ekranlarından hareketli kayıt (public/android/*.mp4; ekran-kaydi/kayit.sh), dokunuşlar da gerçek. Ölçü 96 kare, vuruş 24;
// müzik (ses/android.py) SAHNELER, SESLER ve RITIM_VURUS'u buradan okur.
// Ceren, 2 Ocak: ilk sürüm durağandı, ikincisi fazla hareketliydi; "bu kadar hareketli olmasın, özellikleri iyi anlatalım".
import React from "react"
import { AbsoluteFill, Audio, Freeze, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, Easing } from "remotion"
import { M, cl, yaz, govde, Kabuk, Imza, Logo, Ad, Solfie, Telefon } from "./Lansman.jsx"

const O = 96 // ölçü (kare)
const GECIS = 12
const EN = 884 // kaydın eni
const DOLGU = 46 // kaydın üstüne eklenen boşluk (telefon köşesi başlığı kesmesin)
const TEL = { w: 540, x: 270, y: 650 }
const PAY = TEL.w * 0.035
const OR = (TEL.w - 2 * PAY) / EN
const yumusak = { ...cl, easing: Easing.out(Easing.cubic) }
/** Kare eşlemesi: sahne karesi → kayıt karesi */
const esle = (f, a, b) => Math.round(interpolate(f, a, b, cl))
/** Yumuşak beliriş: saydamlık ve 24 piksel yükseliş */
const belir = (f, an) => ({ opacity: interpolate(f, [an, an + 10], [0, 1], cl), transform: `translateY(${interpolate(f, [an, an + 14], [24, 0], yumusak)}px)` })

/** Kayıttan tek kare: kayıt istenen hızda, dura kalka oynatılabilir */
const Kayit = ({ ad, kare }) => (
  <Freeze frame={kare}>
    <OffthreadVideo src={staticFile(`android/${ad}.mp4`)} muted style={{ width: "100%", display: "block" }} />
  </Freeze>
)

/** Dokunuş: kayıttaki yerinde parmak izi ve tek halka. `t`: [[sahne karesi, x, y], …] (kayıt pikseli) */
const Dokunus = ({ f, t }) =>
  t.map(([an, x, y], i) => {
    const g = f - an
    if (g < -8 || g > 14) return null
    const r = interpolate(g, [0, 14], [30, 78], cl)
    const yer = (b) => ({ position: "absolute", left: x * OR - b, top: (y + DOLGU) * OR - b, width: 2 * b, height: 2 * b, borderRadius: 999, boxSizing: "border-box" })
    return (
      <React.Fragment key={i}>
        <div style={{ ...yer(30), background: "rgba(91,33,182,.45)", border: "4px solid #fff", boxShadow: "0 6px 18px rgba(46,16,101,.3)", opacity: interpolate(g, [-8, -3, 6, 12], [0, 1, 1, 0], cl) }} />
        {g >= 0 && <div style={{ ...yer(r), border: `4px solid ${M.mor400}`, opacity: 0.8 * (1 - g / 14) }} />}
      </React.Fragment>
    )
  })

/** Ekrandaki önemli yazı, kendi yerinden öne çıkıp büyür. `b`: kayıttaki kutu [x, y, en, boy] */
const Buyutec = ({ ad, kare, an, b: [x, y, w, h], en = 920, zemin = "#F8FAFC", kenar = 0 }) => {
  const f = useCurrentFrame()
  if (f < an) return null
  const s = interpolate(f, [an, an + 16], [0, 1], yumusak)
  const o = en / w
  const merkez = TEL.y + PAY + (y + h / 2 + DOLGU) * OR
  return (
    <div style={{ position: "absolute", left: 540 - en / 2 - kenar, top: merkez - (h * o) / 2 - kenar, padding: kenar, background: zemin, borderRadius: 36, boxShadow: "0 26px 60px rgba(46,16,101,.28), 0 0 0 3px rgba(124,58,237,.25)", transform: `scale(${0.6 + 0.4 * s})`, opacity: Math.min(1, s * 1.6) }}>
      <div style={{ position: "relative", width: en, height: h * o, overflow: "hidden", borderRadius: kenar ? 0 : 36 }}>
        <div style={{ position: "absolute", left: -x * o, top: -y * o, width: EN * o }}>
          <Kayit ad={ad} kare={kare} />
        </div>
      </div>
    </div>
  )
}

/** Özellik sahnesi: başlık (ikinci satırı mor), ne işe yaradığı ve telefon */
const Sahne = ({ baslik, mor, satir, ad, kare, t = [], ust = "#F8FAFC", children }) => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 66, right: 50, top: 292, ...yaz(98), ...belir(f, 4) }}>
        {baslik}
        <br />
        <span style={{ color: "#7C3AED" }}>{mor}</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 60, top: 508, ...govde(43, "#334155"), ...belir(f, 14) }}>{satir}</div>
      <Telefon {...TEL}>
        <div style={{ paddingTop: DOLGU * OR, background: ust }}>
          <Kayit ad={ad} kare={kare} />
        </div>
        <Dokunus f={f} t={t} />
      </Telefon>
      {children}
    </AbsoluteFill>
  )
}

// MARK: Sahneler

const Acilis = () => {
  const f = useCurrentFrame()
  const g = interpolate(f, [6, 34], [0, 1], yumusak)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 66, right: 40, top: 310, ...yaz(146) }}>
        Solfado artık
        <br />
        <span style={{ color: "#7C3AED" }}>Android'de.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 60, top: 630, ...govde(48, "#334155"), ...belir(f, 16) }}>Nota okumayı telefonunda çalış.</div>
      <Telefon ekran="android-ogren" w={420} x={330 - 255 * g} y={860} don={-7 * g} />
      <Telefon ekran="android-soru" w={420} x={330 + 255 * g} y={860} don={7 * g} />
      <Telefon ekran="android-ana" w={470} x={305} y={790} />
    </AbsoluteFill>
  )
}

const Tur = () => {
  const f = useCurrentFrame()
  return (
    <Sahne
      baslik="Bu nota" mor="hangisi?" satir="Solfado sorar, sen klavyede cevaplarsın. Nota, ritim, kulak ve akor soruları var."
      ad="tur" kare={esle(f, [62, 72, 108, 126, 136, 180], [0, 8, 38, 38, 43, 74])} t={[[72, 801, 1535], [136, 561, 1535]]}
    />
  )
}
const Yanlis = () => {
  const f = useCurrentFrame()
  const kare = esle(f, [14, 24, 64], [105, 113, 152])
  return (
    <Sahne baslik="Yanılırsan" mor="nedenini gör." satir="Doğru cevabı ve notanın portedeki yerini hemen açıklar." ad="tur" kare={kare} t={[[24, 82, 1535]]}>
      <Buyutec ad="tur" kare={kare} an={56} b={[37, 1128, 811, 172]} />
    </Sahne>
  )
}
const Ogren = () => {
  const f = useCurrentFrame()
  return (
    <Sahne
      baslik="Takıldığın konuyu" mor="öğren." satir="Notalar, ritim, akorlar ve müzik terimleri kısa derslerle anlatılır."
      ad="ogren" kare={esle(f, [44, 52, 72], [0, 12, 29])} t={[[52, 442, 804]]}
    />
  )
}

const KELIME = [["Mi", "safir", "#D97706"], ["Sol", "a", "#059669"], ["Si", "lgiyi", "#7C3AED"], ["Re", "çele", "#EA580C"], ["F", "ırlattı", "#16A34A"]]
const Ezber = () => {
  const f = useCurrentFrame()
  const o = 940 / 680
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 66, right: 50, top: 292, ...yaz(98), ...belir(f, 4) }}>
        Notaları cümleyle
        <br />
        <span style={{ color: "#7C3AED" }}>hatırla.</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 60, top: 508, ...govde(43, "#334155"), ...belir(f, 14) }}>Her kelimenin başı, çizgideki notanın adı.</div>
      <div style={{ position: "absolute", left: 70, top: 610, width: 940, height: 240 * o, borderRadius: 44, overflow: "hidden", background: "#fff", boxShadow: "0 26px 56px rgba(46,16,101,.16)", ...belir(f, 10) }}>
        <Img src={staticFile("android/ezber.png")} style={{ width: 940, display: "block" }} />
        {KELIME.map(([, , renk], i) => {
          const g = f - 24 * (i + 1)
          if (g < 0 || g > 24) return null
          return <div key={i} style={{ position: "absolute", left: (157 + 110 * i) * o - 42, top: (154 - 25 * i) * o - 42, width: 84, height: 84, borderRadius: 999, border: `7px solid ${renk}`, boxSizing: "border-box", opacity: interpolate(g, [0, 4, 16, 24], [0, 1, 1, 0], cl) }} />
        })}
      </div>
      {KELIME.map(([b, s, renk], i) => (
        <div key={i} style={{ position: "absolute", left: 90, top: 990 + i * 122, ...yaz(116), ...belir(f, 24 * (i + 1)) }}>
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
  const kare = Math.min(284, Math.round(64.5 + f * 1.1837))
  return (
    <Sahne baslik="Ritmi" mor="dokunarak çal." satir="Dört vuruş say, sonra notaları çal. Kaç vuruşun yerinde, sonunda görürsün." ad="ritim" kare={kare} t={RITIM_VURUS.map((a) => [a, 640, 1600])}>
      <Buyutec ad="ritim" kare={284} an={156} b={[20, 838, 440, 120]} en={680} kenar={30} />
    </Sahne>
  )
}
const Duello = () => {
  const f = useCurrentFrame()
  return (
    <Sahne
      baslik="Arkadaşınla" mor="akor düellosu yap." satir="Telefonu ortaya koyun, ilk bilen puanı alsın."
      ad="duello" kare={esle(f, [36, 46, 62, 70, 90, 120], [0, 10, 26, 72, 80, 108])} t={[[46, 650, 1699], [90, 651, 82]]}
    />
  )
}
const Seri = () => {
  const f = useCurrentFrame()
  const kare = esle(f, [0, 72], [8, 50])
  return (
    <Sahne baslik="Her gün çalış," mor="serin büyüsün." satir="Günlük hedefini tamamladıkça serin bir gün uzar." ad="kutlama" kare={kare} ust="#4a4f5b">
      <Buyutec ad="kutlama" kare={kare} an={48} b={[105, 909, 675, 277]} en={800} zemin="#fff" kenar={28} />
    </Sahne>
  )
}
const Kod = () => {
  const f = useCurrentFrame()
  const kare = esle(f, [20, 26, 66, 82, 110], [6, 9, 36, 40, 80])
  return (
    <Sahne baslik="Öğretmenin" mor="kod göndersin." satir="Kodu girersin; konular, seviye ve günlük hedef onun seçtiği gibi ayarlanır." ad="kod" kare={kare} t={[[26, 338, 447], [80, 717, 447]]}>
      <Buyutec ad="kod" kare={kare} an={108} b={[37, 308, 811, 545]} en={860} zemin="#EEF0F4" />
    </Sahne>
  )
}
const Kapanis = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <div style={belir(f, 2)}>
        <Solfie x={610} y={300} boy={380} style={{ transform: `rotate(${Math.sin(f / 15) * 3}deg)`, transformOrigin: "center bottom" }} />
        <Logo x={70} y={650} boy={180} />
        <Ad x={66} y={870} size={210} />
      </div>
      <div style={{ position: "absolute", left: 74, top: 1110, ...yaz(76, M.text, { letterSpacing: "-0.02em" }), ...belir(f, 16) }}>Ücretsiz ve reklamsız.</div>
      <div style={{ position: "absolute", left: 74, top: 1240, display: "flex", gap: 30, ...belir(f, 28) }}>
        <Img src={staticFile("rozet/google-play.png")} style={{ height: 112, width: 112 * (646 / 192) }} />
        <Img src={staticFile("rozet/app-store.svg")} style={{ height: 112, width: 112 * (151.29018 / 40) }} />
      </div>
    </AbsoluteFill>
  )
}

/** ad (müzik de okur), ölçü, çizim */
export const SAHNELER = [
  ["acilis", 1, Acilis],
  ["tur", 2, Tur],
  ["yanlis", 1.5, Yanlis],
  ["ogren", 1.25, Ogren],
  ["ezber", 1.75, Ezber],
  ["ritim", 2.25, Ritim],
  ["duello", 1.5, Duello],
  ["seri", 1.25, Seri],
  ["kod", 2, Kod],
  ["kapanis", 1.5, Kapanis],
]
// Ekrandaki olayların sesi: [sahne, kare, nota] (müzik okur)
export const SESLER = [["tur", 72, "B5"], ["tur", 136, "G4"], ["yanlis", 56, "A5"], ["duello", 46, "D5"], ["duello", 90, "A5"], ["seri", 48, "G5"], ["kod", 108, "E5"]]
const bas = SAHNELER.map((_, i) => O * SAHNELER.slice(0, i).reduce((t, s) => t + s[1], 0))
export const ANDROID_SURE = O * SAHNELER.reduce((t, s) => t + s[1], 0)

/** Sahneler yumuşakça birbirine geçer: telefon yerinde kalır, ekranı ve yazısı değişir */
const Gecis = ({ ilk, children }) => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill style={{ opacity: ilk ? 1 : interpolate(f, [0, GECIS], [0, 1], cl) }}>
      <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />
      {children}
    </AbsoluteFill>
  )
}

export const AndroidTanitim = ({ ses = true }) => (
  <Kabuk>
    {SAHNELER.map(([ad, n, S], i) => (
      <Sequence key={ad} from={bas[i]} durationInFrames={n * O + (i < SAHNELER.length - 1 ? GECIS : 0)}>
        <Gecis ilk={i === 0}>
          <S />
        </Gecis>
      </Sequence>
    ))}
    <Imza />
    {ses && <Audio src={staticFile("android/muzik.wav")} />}
  </Kabuk>
)
