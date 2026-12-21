// "Birlikte deneyelim" serisi (eski adı Ekrandan) (Reels, 1080×1920, açık tema): uygulamanın gerçek ekran kaydı. #1 (21 Aralık): bir pratik turu.
// Açılışta telefonun ana ekranında Solfado simgesine dokunulur ve uygulama açılır (simge dışındaki simgeler adsız,
// süs). Kayıt public/ekran/tur-1.mp4: Ceren'in ekran kaydından kırpıldı (durum çubuğu yok), Ana sayfadaki ad "Deniz"
// yapıldı (ekran-ad.py) ve hızlandırıldı; her soru
// ekranda eşit süre (1,8 sn) kalır (Ceren, 20 Aralık); sahne süreleri aşağıdaki ALTYAZI zamanlarıyla aynı. Müzik ses/ekran.py; uygulamanın sesleri
// tur-1-ses.wav (kayıttan, hızı değiştirilmeden).
import React from "react"
import { AbsoluteFill, Audio, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { M, cl, yaz, mono, govde, Kabuk, Imza, Logo, Ad, Telefon, ORAN } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { yay } from "./Hafta.jsx"

export const E_ACILIS = 50 // kayıt bu karede başlar
export const E_TUR = 874 // tur-1.mp4 (29,13 sn)
export const E_KAPANIS = 110
export const EKRAN_SURE = E_ACILIS + E_TUR + E_KAPANIS
const DOKUN = 22

const TW = 600, TX = 240, TY = 560
const pad = TW * 0.035, IW = TW - 2 * pad, IH = IW * ORAN
// Ana ekran ızgarası: 4 sütun; Solfado 2. satır 2. sütun
const IK = 104, ARA = (IW - 4 * IK) / 5
const ikonX = (c) => ARA + c * (IK + ARA)
const ikonY = (r) => 110 + r * (IK + 62)
const SX = ikonX(1), SY = ikonY(1)

/** Ana ekran ve açılış: dokunuş, simgeden ekrana büyüyen açılış, kayda geçiş */
const AnaEkran = () => {
  const f = useCurrentFrame()
  const bas = f >= DOKUN && f < DOKUN + 8 ? 0.9 : 1
  const b = interpolate(f, [DOKUN + 6, DOKUN + 22], [0, 1], { ...cl, easing: (t) => 1 - Math.pow(1 - t, 3) })
  const sol = SX * (1 - b), ust = SY * (1 - b)
  const gen = IK + (IW - IK) * b, yuk = IK + (IH - IK) * b
  const sön = interpolate(f, [E_ACILIS - 2, E_ACILIS + 10], [1, 0], cl)
  const hal = interpolate(f, [DOKUN - 2, DOKUN + 4, DOKUN + 14], [0, 0.55, 0], cl)
  return (
    <div style={{ position: "absolute", inset: 0, opacity: sön }}>
      <div style={{ position: "absolute", inset: 0, background: "linear-gradient(160deg, #4C1D95 0%, #7C3AED 55%, #C4B5FD 100%)" }} />
      {[0, 1, 2, 3, 4].map((r) =>
        [0, 1, 2, 3].map((c) =>
          r === 1 && c === 1 ? null : (
            <div key={r + "-" + c} style={{ position: "absolute", left: ikonX(c), top: ikonY(r), width: IK, height: IK, borderRadius: IK * 0.23, background: "rgba(255,255,255,.18)" }}>
              <div style={{ position: "absolute", left: IK * 0.15, right: IK * 0.15, top: IK + 14, height: 10, borderRadius: 5, background: "rgba(255,255,255,.22)" }} />
            </div>
          ),
        ),
      )}
      <div style={{ position: "absolute", left: ARA, right: ARA, bottom: 26, height: IK + 40, borderRadius: 44, background: "rgba(255,255,255,.16)" }} />
      {[0, 1, 2, 3].map((c) => <div key={c} style={{ position: "absolute", left: ikonX(c), bottom: 46, width: IK, height: IK, borderRadius: IK * 0.23, background: "rgba(255,255,255,.22)" }} />)}
      <div style={{ position: "absolute", left: SX, top: SY, width: IK, height: IK, transform: `scale(${bas})` }}>
        <Logo x={0} y={0} boy={IK} />
      </div>
      <div style={{ position: "absolute", left: SX - 20, width: IK + 40, top: SY + IK + 8, textAlign: "center", ...govde(22, "#FFFFFF") }}>Solfado</div>
      <div style={{ position: "absolute", left: SX + IK / 2 - 70, top: SY + IK / 2 - 70, width: 140, height: 140, borderRadius: 70, background: "#FFFFFF", opacity: hal, transform: `scale(${0.6 + hal})` }} />
      {b > 0 && (
        <div style={{ position: "absolute", left: sol, top: ust, width: gen, height: yuk, borderRadius: IK * 0.23 * (1 - b) + 30 * b, background: "#F6F7F9", overflow: "hidden" }}>
          <div style={{ position: "absolute", left: gen / 2 - 60, top: yuk / 2 - 60, opacity: b }}>
            <Logo x={0} y={0} boy={120} />
          </div>
        </div>
      )}
    </div>
  )
}

// Altyazılar: [başlangıç karesi, metin]; kayıt sahneleri tur-1.mp4 zamanına göre (E_ACILIS + sn × 30)
const k = (sn) => Math.round(E_ACILIS - 4 + sn * 30) // kayıt E_ACILIS - 4. karede başlar
const ALTYAZI = [
  [0, "Solfado'yu aç."],
  [E_ACILIS, "Ana sayfada Bugünün çalışmasına dokun."],
  [k(2.55), "Doğru cevapta tuş yeşil yanar."],
  [k(6.15), "Yanlışta doğru cevabı ve nedenini görürsün."],
  [k(11.55), "Takılırsan İpucu düğmesi yardım eder."],
  [k(13.35), "Karma turda farklı konulardan 10 soru gelir."],
  [k(20.5), "Tur bitince günlük hedefin tamamlanır, serin başlar."],
  [k(24.4), "Yanlışlarını hemen tekrar edebilirsin."],
  [k(27.0), "Bugünün hedefi tamam."],
]

const Ust = () => {
  const f = useCurrentFrame()
  const i = ALTYAZI.findLastIndex(([b]) => f >= b)
  const [b, t] = ALTYAZI[i]
  const g = yay(f, b, 8)
  return (
    <>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>BİRLİKTE DENEYELİM · #1</div>
      <div style={{ position: "absolute", left: 66, right: 66, top: 290, ...yaz(84) }}>
        Bir tur <span style={{ color: M.mor400 }}>böyle geçer.</span>
      </div>
      <div key={i} style={{ position: "absolute", left: 70, right: 70, top: 410, ...govde(44), opacity: Math.min(1, g * 1.5), transform: `translateY(${(1 - g) * 16}px)` }}>{t}</div>
    </>
  )
}

const Kapanis = () => {
  const f = useCurrentFrame()
  const o = (an) => interpolate(f, [an, an + 8], [0, 1], cl)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 70, top: 222, ...mono(28) }}>BİRLİKTE DENEYELİM · #1</div>
      <div style={{ position: "absolute", left: 64, top: 420, ...yaz(150), transform: `scale(${yay(f, 0)})`, transformOrigin: "left center" }}>
        Sen de
        <br />
        <span style={{ color: M.mor400 }}>dene.</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 80, top: 780, ...govde(52), opacity: o(10) }}>Her gün birkaç dakika pratik yapmak için Solfado'yu indir.</div>
      <Logo x={70} y={1120} boy={130} s={yay(f, 24)} />
      <Ad x={220} y={1130} size={110} />
      <div style={{ opacity: o(34) }}>
        <Magaza y={1320} takip={false} />
      </div>
    </AbsoluteFill>
  )
}

export const EkranReels = ({ ses = true }) => {
  const f = useCurrentFrame()
  const tel = yay(f, 0, 14)
  const bitis = E_ACILIS + E_TUR
  return (
    <Kabuk>
      <Sequence durationInFrames={bitis}>
        <Ust />
        <div style={{ opacity: Math.min(1, tel * 1.4) }}>
          <Telefon w={TW} x={TX} y={TY + (1 - tel) * 60}>
            <Sequence from={E_ACILIS - 4}>
              <OffthreadVideo src={staticFile("ekran/tur-1.mp4")} muted style={{ width: "100%", height: "100%", objectFit: "cover" }} />
            </Sequence>
            <Sequence durationInFrames={E_ACILIS + 12}>
              <AnaEkran />
            </Sequence>
          </Telefon>
        </div>
      </Sequence>
      <Sequence from={bitis}>
        <Kapanis />
      </Sequence>
      <Imza />
      {ses && <Audio src={staticFile("ekran/ekran-1.wav")} volume={(f) => (f > E_ACILIS && f < bitis ? 0.45 : 1)} />}
      {ses && (
        <Sequence from={E_ACILIS - 4} durationInFrames={E_TUR}>
          <Audio src={staticFile("ekran/tur-1-ses.wav")} />
        </Sequence>
      )}
    </Kabuk>
  )
}

/** Kapak: logo yok; içerik 3:4 orta alanda */
export const EkranKapak = () => (
  <Kabuk>
    <div style={{ position: "absolute", left: 70, top: 250, ...mono(30) }}>BİRLİKTE DENEYELİM · #1</div>
    <div style={{ position: "absolute", left: 64, top: 310, ...yaz(130) }}>
      Bir tur
      <br />
      <span style={{ color: M.mor400 }}>böyle geçer.</span>
    </div>
    <Telefon ekran="ekran-kapak" w={480} x={300} y={640} don={-3} />
  </Kabuk>
)
