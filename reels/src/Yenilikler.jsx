// "Solfado'da 5 yenilik" (1.0.1 yayın günü): 7 karelik kaydırmalı gönderi (1080×1350) ve
// gönderiyi duyuran tek karelik Story (1080×1920), açık tema. Yenilikler mağaza
// notuyla aynı (docs/ozellikler/yenilikler.md). Ekran parçaları gerçek görüntülerden (public/yenilik): dersler
// solvato-android `ekranlar` dalından, öğretmen kodu ve ilerleme ekran-kaydi/ ile. 2 Ocak.
import React from "react"
import { Img, staticFile } from "remotion"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad, Solfie, Yer } from "./Lansman.jsx"

const Parca = ({ ad, x, y, w, don = 0, r = 44, golge = true }) => (
  <div style={{ position: "absolute", left: x, top: y, width: w, borderRadius: r, overflow: "hidden", transform: `rotate(${don}deg)`, boxShadow: golge ? "0 34px 70px rgba(46,16,101,.20), 0 0 0 3px rgba(124,58,237,.22)" : "none" }}>
    <Img src={staticFile(`yenilik/${ad}.png`)} style={{ width: "100%", display: "block" }} />
  </div>
)
const Ust = ({ no, baslik, mor, satir }) => (
  <>
    <div style={{ position: "absolute", left: 70, top: 62, width: 76, height: 76, borderRadius: 99, background: M.mor600, display: "grid", placeItems: "center", ...yaz(44, "#fff", { letterSpacing: 0 }) }}>{no}</div>
    <div style={{ position: "absolute", left: 66, right: 40, top: 176, ...yaz(96) }}>
      {baslik}
      <br />
      <span style={{ color: "#7C3AED" }}>{mor}</span>
    </div>
    <div style={{ position: "absolute", left: 70, right: 70, top: 390, ...govde(42, "#334155") }}>{satir}</div>
  </>
)

const Kapak = () => (
  <>
    <div style={{ position: "absolute", left: 66, top: 176, ...yaz(170) }}>
      Solfado'da
      <br />
      <span style={{ color: "#7C3AED" }}>5 yenilik.</span>
    </div>
    <div style={{ position: "absolute", left: 330, top: 600, width: 980, height: 980, borderRadius: 999, overflow: "hidden", boxShadow: "0 40px 90px rgba(46,16,101,.28)", transform: "rotate(-8deg)" }}>
      <Img src={staticFile("yenilik/cember.png")} style={{ position: "absolute", width: 1008, left: -14, top: -28 }} />
    </div>
    <div style={{ position: "absolute", left: 60, top: 760, width: 560, height: 393, borderRadius: 40, overflow: "hidden", transform: "rotate(-5deg)", boxShadow: "0 34px 70px rgba(46,16,101,.30), 0 0 0 3px rgba(124,58,237,.25)" }}>
      <Img src={staticFile("yenilik/kelime.png")} style={{ position: "absolute", width: 760, left: -20, top: -134 }} />
    </div>
  </>
)
const Kelime = () => (
  <>
    <Ust no={1} baslik="Ritmi kelimelerle" mor="öğren." satir="Kelimeyi hecele, ritmi çal: An·ka·ra, Tat·van, Te·ra·zi." />
    <Parca ad="kelime" x={125} y={540} w={830} />
  </>
)
const Cember = () => (
  <>
    <Ust no={2} baslik="Tonları çemberde" mor="gör." satir="Bir tona dokun: gamını, diyez ve bemollerini gör, sesini dinle." />
    <Parca ad="cember" x={165} y={530} w={750} />
  </>
)
const Baglanti = () => (
  <>
    <Ust no={3} baslik="Bağlantıyla" mor="meydan oku." satir="Arkadaşın bağlantıya dokunsun, aynı soruları çözsün." />
    <div style={{ position: "absolute", left: 150, right: 70, top: 600, padding: "52px 54px", borderRadius: "56px 56px 14px 56px", background: "#DDD6FE", boxShadow: "0 34px 70px rgba(46,16,101,.18)", ...govde(50, M.text), lineHeight: 1.45 }}>
      <b style={{ fontWeight: 800 }}>Solfado · Meydan okuma</b>
      <br />
      Karışık · 8/10 · 42 sn
      <div style={{ display: "flex", gap: 12, marginTop: 26 }}>
        {[1, 1, 0, 1, 1, 1, 1, 0, 1, 1].map((d, i) => <div key={i} style={{ width: 58, height: 58, borderRadius: 12, background: d ? "#22C55E" : "#EF4444" }} />)}
      </div>
    </div>
    <div style={{ position: "absolute", left: 70, top: 1060, right: 250, padding: "40px 50px", borderRadius: "56px 56px 56px 14px", background: "#fff", boxShadow: "0 24px 54px rgba(46,16,101,.14)", ...yaz(58, M.text, { letterSpacing: "-0.02em", lineHeight: 1.15 }) }}>
      Sen kaç yaparsın?
    </div>
  </>
)
const Ogretmen = () => (
  <>
    <Ust no={4} baslik="Her anahtara" mor="ayrı notalar." satir="Öğretmenin sol ve fa anahtarında farklı notalar seçip kodunu gönderir." />
    <Parca ad="ogretmen" x={110} y={560} w={860} />
  </>
)
const Hesap = () => (
  <>
    <Ust no={5} baslik="İlerlemen" mor="kendi hesabında." satir="Giriş yaparsan ilerlemen Google hesabında ya da iCloud'unda saklanır." />
    <Parca ad="ilerleme" x={130} y={560} w={820} />
  </>
)
const Son = () => (
  <>
    <Solfie x={640} y={170} boy={330} />
    <Logo x={70} y={330} boy={160} />
    <Ad x={66} y={530} size={190} />
    <div style={{ position: "absolute", left: 72, right: 60, top: 770, ...yaz(76, M.text, { lineHeight: 1.08 }) }}>
      Güncelle,
      <br />
      yenilikleri dene.
    </div>
    <div style={{ position: "absolute", left: 72, top: 1000, display: "flex", gap: 28 }}>
      <Img src={staticFile("rozet/google-play.png")} style={{ height: 108, width: 108 * (646 / 192) }} />
      <Img src={staticFile("rozet/app-store.svg")} style={{ height: 108, width: 108 * (151.29018 / 40) }} />
    </div>
  </>
)
const KARELER = [Kapak, Kelime, Cember, Baglanti, Ogretmen, Hesap, Son]
export const YENILIK_KARE = KARELER.length
export const Yenilikler = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
      <Imza top={90} />
    </Kabuk>
  )
}

/** Story'de logo ve @ yok; alttaki alan gönderinin bağlantı çıkartmasına */
const LISTE = ["Ritmi kelimelerle öğren", "Tonları çemberde gör", "Bağlantıyla meydan oku", "Her anahtara ayrı notalar", "İlerlemen kendi hesabında"]
export const YenilikStory = ({ yer = true }) => (
  <Kabuk>
    <div style={{ position: "absolute", left: 72, top: 262, ...mono(28) }}>YENİ SÜRÜM</div>
    <div style={{ position: "absolute", left: 66, top: 340, ...yaz(160) }}>
      Solfado'da
      <br />
      <span style={{ color: "#7C3AED" }}>5 yenilik.</span>
    </div>
    {LISTE.map((t, i) => (
      <div key={i} style={{ position: "absolute", left: 66, right: 66, top: 730 + i * 142, height: 122, borderRadius: 40, background: "#fff", boxShadow: "0 16px 40px rgba(46,16,101,.12)", display: "flex", alignItems: "center", gap: 32, paddingLeft: 26 }}>
        <div style={{ width: 72, height: 72, borderRadius: 99, background: M.mor600, display: "grid", placeItems: "center", ...yaz(40, "#fff", { letterSpacing: 0 }) }}>{i + 1}</div>
        <div style={yaz(54, M.text, { letterSpacing: "-0.02em" })}>{t}</div>
      </div>
    ))}
    <Yer top={1490} h={140} yazi="BAĞLANTI ÇIKARTMASI (gönderi)" goster={yer} />
  </Kabuk>
)
