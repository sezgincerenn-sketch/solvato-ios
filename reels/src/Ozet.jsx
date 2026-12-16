// Tek karede Solfado: uygulamanın ne olduğunu ilk bakışta anlatan, merak uyandıran gönderi alternatifleri (1080×1350).
// App Store'a çıkınca paylaşılır. Beş yaklaşım: A tek cümle + büyük telefon, B soru kancası (gerçek soru ekranından porte), C "neler var" haritası,
// D öğretmenle döngü (kod → pratik → rapor), E ders günü. Ekranlar uygulamanın gerçek görüntüleri (public/lansman).
// Ortak parçalar Lansman.jsx'ten. Storyboard: 6 Aralık.
import React from "react"
import { Img, staticFile } from "remotion"
import { M, yaz, mono, govde, Kabuk, Logo, Ad, Telefon } from "./Lansman.jsx"

/** Üstte küçük logo + ad */
export const Marka = ({ x = 70, y = 70 }) => (
  <>
    <Logo x={x} y={y} boy={84} />
    <Ad x={x + 104} y={y + 8} size={64} />
  </>
)

/** "Şimdi App Store'da" hapı (amber, tek vurgu) ve yanında cihazlar */
// İndirme çağrısı: Apple'ın resmî Türkçe "App Store'dan İndirin" rozeti (public/rozet/app-store.svg, Apple'ın dosyası,
// değiştirilmez: renk, yazı, oran aynı; çevresinde boşluk). 10 Aralık'a kadar amber "Şimdi App Store'da" düğmesiydi.
// Rozetin altında "Android çok yakında" (Android kapalı testte; Ceren, 14 Aralık). Play'de yayına girince bu satır
// kalkar, yanına Google Play rozeti gelir.
export const Magaza = ({ x = 70, y, takip = true, android = true }) => (
  <div style={{ position: "absolute", left: x, top: y }}>
    <div style={{ display: "flex", alignItems: "center", gap: 30 }}>
      <Img src={staticFile("rozet/app-store.svg")} style={{ height: 96, width: 96 * (151.29018 / 40) }} />
      {takip && <div style={mono(26, M.etiket)}>IPHONE VE IPAD</div>}
    </div>
    {android && <div style={{ marginTop: 16, ...mono(24, M.etiket) }}>ÇOK YAKINDA GOOGLE PLAY'DE</div>}
  </div>
)

/** Gerçek ekrandan bir bölge: (sx, sy, sw, sh) 900 genişlikteki görüntüde; w genişliğinde, yuvarlak köşeli kart */
const Kesit = ({ ekran, sx, sy, sw, sh, x, y, w }) => {
  const k = w / sw
  return (
    <div style={{ position: "absolute", left: x, top: y, width: w, height: sh * k, borderRadius: 44, overflow: "hidden", background: "#080F1E", boxShadow: "0 40px 80px rgba(46,16,101,.25), 0 0 0 3px rgba(124,58,237,.35)" }}>
      <Img src={staticFile(`lansman/${ekran}.jpg`)} style={{ position: "absolute", width: 900 * k, left: -sx * k, top: -sy * k }} />
    </div>
  )
}

const A = () => (
  <>
    <Marka />
    <div style={{ position: "absolute", left: 66, width: 560, top: 250, ...yaz(116) }}>
      Müzik teorisi, <span style={{ color: M.mor400 }}>cebinde.</span>
    </div>
    <div style={{ position: "absolute", left: 70, width: 500, top: 640, ...govde(42) }}>Nota, ritim, kulak, akor: her gün birkaç soru. Öğretmeninle birlikte.</div>
    <Magaza y={1170} takip={false} />
    <Telefon ekran="pratik" w={460} x={620} y={230} don={6} />
  </>
)

const B = () => (
  <>
    <div style={{ position: "absolute", left: 70, top: 80, ...mono(30) }}>GÜNÜN SORUSU · SOL ANAHTARI</div>
    <div style={{ position: "absolute", left: 66, top: 150, ...yaz(130) }}>
      Bu nota <span style={{ color: M.mor400 }}>hangisi?</span>
    </div>
    <Kesit ekran="pratik" sx={36} sy={420} sw={828} sh={420} x={70} y={340} w={940} />
    <div style={{ position: "absolute", left: 70, top: 860, ...yaz(64, M.text, { letterSpacing: "-0.02em" }) }}>Cevabı yorumlara yaz 👇</div>
    <div style={{ position: "absolute", left: 70, width: 940, top: 960, ...govde(38) }}>Solfado'da her gün birkaç soru: nota, ritim, kulak, akor.</div>
    <Logo x={70} y={1150} boy={84} />
    <Magaza x={180} y={1155} takip={false} />
  </>
)

export const OGELER = [
  ["Pratik", "Her gün birkaç soru"],
  ["Çalış", "Konuyu kartlarla öğren"],
  ["İlerleme", "Serin ve doğruluğun"],
  ["Öğretmen kodu", "Ne çalışacağını o seçer"],
  ["Haftalık rapor", "Tek dokunuşla öğretmeninde"],
  ["Oyunlar", "Ritmi tut, meydan oku"],
]
const C = () => (
  <>
    <div style={{ position: "absolute", left: 0, right: 0, top: 70, textAlign: "center", ...yaz(84) }}>
      Solfado'da <span style={{ color: M.mor400 }}>neler var?</span>
    </div>
    <div style={{ position: "absolute", left: 0, right: 0, top: 175, textAlign: "center", ...govde(36) }}>Piyano öğrencileri için müzik teorisi pratiği</div>
    <Telefon ekran="ana" w={380} x={350} y={270} />
    {OGELER.map(([b, a], i) => {
      const sag = i >= 3
      const y = 330 + (i % 3) * 250
      return (
        <div key={b} style={{ position: "absolute", top: y, width: 280, ...(sag ? { left: 760 } : { left: 50, textAlign: "right" }) }}>
          <div style={{ ...yaz(42, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 }) }}>{b}</div>
          <div style={{ ...govde(30), marginTop: 10 }}>{a}</div>
          <div style={{ position: "absolute", top: 18, [sag ? "left" : "right"]: -40, width: 16, height: 16, borderRadius: 99, background: M.mor400 }} />
        </div>
      )
    })}
    <div style={{ position: "absolute", left: 0, right: 0, top: 1170, display: "flex", justifyContent: "center" }}>
      <div style={{ padding: "18px 34px", borderRadius: 999, background: M.amber, ...yaz(38, "#0F172A", { letterSpacing: "-0.01em" }) }}>Şimdi App Store'da</div>
    </div>
  </>
)

const ADIMLAR = [
  ["kod", "Öğretmenin kod verir"],
  ["pratik", "Her gün birkaç soru çözersin"],
  ["rapor", "Haftanın özeti ona gider"],
]
const D = () => (
  <>
    <Marka />
    <div style={{ position: "absolute", left: 66, right: 60, top: 210, ...yaz(96) }}>
      Dersten derse, <span style={{ color: M.mor400 }}>öğretmeninle.</span>
    </div>
    {ADIMLAR.map(([e, t], i) => (
      <React.Fragment key={e}>
        <Kesit ekran={e} sx={0} sy={e === "rapor" ? 380 : 0} sw={900} sh={1100} x={60 + i * 340} y={470} w={280} />
        <div style={{ position: "absolute", left: 60 + i * 340, width: 280, top: 830, display: "flex", gap: 14 }}>
          <div style={{ ...mono(34, M.amberYazi), letterSpacing: 0 }}>{i + 1}</div>
          <div style={{ ...govde(34, M.text), fontWeight: 700 }}>{t}</div>
        </div>
        {i < 2 && <div style={{ position: "absolute", left: 60 + i * 340 + 284, top: 600, ...yaz(56, M.mor400) }}>→</div>}
      </React.Fragment>
    ))}
    <div style={{ position: "absolute", left: 70, width: 940, top: 1010, ...govde(38) }}>Solfado, piyano dersleri arasında müzik teorisi pratiği.</div>
    <Magaza y={1170} />
  </>
)

const E = () => (
  <>
    <Marka />
    <div style={{ position: "absolute", left: 70, top: 260, ...mono(30) }}>DERS GÜNÜ</div>
    <div style={{ position: "absolute", left: 66, width: 560, top: 320, ...yaz(120) }}>
      Bu sefer <span style={{ color: M.mor400 }}>hazırsın.</span>
    </div>
    <div style={{ position: "absolute", left: 70, width: 500, top: 600, ...govde(40) }}>Öğretmeninin verdiği konuyu her gün birkaç soruyla çalış: nota, ritim, kulak, akor.</div>
    <Magaza y={1170} />
    <Telefon ekran="ilerleme" w={440} x={630} y={250} don={-6} />
  </>
)

// MARK: Tüm özellikler tek karede (6 Aralık): F ızgara, G liste + telefon, H ana sayfa çevresinde ekran kartları

/** Altı özellik: başlık, tek satır, gerçek ekran ve kesitin başladığı yer (900 genişlikteki görüntüde y) */
export const ALTI = [
  { b: "Pratik yap", a: "Her gün birkaç soru çöz: nota, ritim, kulak, akor", k: "Her gün birkaç soru çöz", ekran: "pratik", sy: 250 },
  { b: "Çalış", a: "Konuyu kartlarla öğren, kolayca hatırla", k: "Konuyu kartlarla öğren", ekran: "calis", sy: 230 },
  { b: "İlerlemeni gör", a: "Serini, haftanı ve doğruluğunu takip et", k: "Serini ve doğruluğunu takip et", ekran: "ilerleme", sy: 260 },
  { b: "Öğretmeninden kod al", a: "Ne çalışacağını öğretmenin seçsin", k: "Ne çalışacağını o seçsin", ekran: "kod", sy: 0 },
  { b: "Raporunu gönder", a: "Haftanın özetini tek dokunuşla öğretmenine gönder", k: "Özetini öğretmenine yolla", ekran: "rapor", sy: 800 },
  { b: "Oyun oyna", a: "Ritmi tut, arkadaşına meydan oku", k: "Ritmi tut, arkadaşına meydan oku", ekran: "oyun", sy: 230 },
]

/** Ekran penceresi: görüntünün tam genişliği w'ye sığar, sy'den başlayan h yüksekliği görünür */
const Pencere = ({ ekran, sy, x, y, w, h, r = 30 }) => (
  <div style={{ position: "absolute", left: x, top: y, width: w, height: h, borderRadius: r, overflow: "hidden", background: "#080F1E", boxShadow: "0 24px 50px rgba(46,16,101,.22), 0 0 0 3px rgba(124,58,237,.35)" }}>
    <Img src={staticFile(`lansman/${ekran}.jpg`)} style={{ position: "absolute", width: w, left: 0, top: (-sy * w) / 900 }} />
  </div>
)

const F = () => (
  <>
    <div style={{ position: "absolute", left: 60, top: 64, ...yaz(80) }}>
      Solfado'da <span style={{ color: M.mor400 }}>neler var?</span>
    </div>
    <div style={{ position: "absolute", left: 62, top: 162, ...govde(34) }}>Piyano öğrencileri için müzik teorisi pratiği</div>
    {ALTI.map((o, i) => {
      const x = 60 + (i % 3) * 330
      const y = 250 + Math.floor(i / 3) * 470
      return (
        <React.Fragment key={o.b}>
          <Pencere ekran={o.ekran} sy={o.sy} x={x} y={y} w={300} h={290} />
          <div style={{ position: "absolute", left: x, width: 300, top: y + 306, ...yaz(38, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 }) }}>{o.b}</div>
          <div style={{ position: "absolute", left: x, width: 300, top: y + 352, ...govde(26) }}>{o.a}</div>
        </React.Fragment>
      )
    })}
    <Magaza y={1200} />
  </>
)

const G = () => (
  <>
    <Marka />
    <div style={{ position: "absolute", left: 66, width: 600, top: 200, ...yaz(86) }}>
      Müzik teorisi, <span style={{ color: M.mor400 }}>cebinde.</span>
    </div>
    {ALTI.map((o, i) => (
      <div key={o.b} style={{ position: "absolute", left: 70, width: 500, top: 440 + i * 112, display: "flex", gap: 22 }}>
        <div style={{ flex: "none", width: 44, height: 44, marginTop: 2, borderRadius: 99, background: M.mor600, color: "#FFFFFF", display: "grid", placeItems: "center", ...yaz(26, "#FFFFFF", { letterSpacing: 0 }) }}>✓</div>
        <div>
          <div style={yaz(42, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 })}>{o.b}</div>
          <div style={{ ...govde(28), marginTop: 6 }}>{o.k}</div>
        </div>
      </div>
    ))}
    <Magaza y={1170} takip={false} />
    <Telefon ekran="ana" w={410} x={650} y={260} don={5} />
  </>
)

const H = () => (
  <>
    <div style={{ position: "absolute", left: 0, right: 0, top: 64, textAlign: "center", ...yaz(80) }}>
      Solfado'da <span style={{ color: M.mor400 }}>neler var?</span>
    </div>
    <div style={{ position: "absolute", left: 0, right: 0, top: 162, textAlign: "center", ...govde(34) }}>Piyano öğrencileri için müzik teorisi pratiği</div>
    <Telefon ekran="ana" w={360} x={360} y={260} />
    {ALTI.map((o, i) => {
      const sag = i >= 3
      const x = sag ? 760 : 60
      const y = 250 + (i % 3) * 310
      return (
        <React.Fragment key={o.b}>
          <Pencere ekran={o.ekran} sy={o.sy} x={x} y={y} w={260} h={200} r={24} />
          <div style={{ position: "absolute", left: x, width: 260, top: y + 214, textAlign: "center", ...yaz(32, M.text, { letterSpacing: "-0.02em", lineHeight: 1.05 }) }}>{o.b}</div>
        </React.Fragment>
      )
    })}
    <div style={{ position: "absolute", left: 0, right: 0, top: 1210, display: "flex", justifyContent: "center" }}>
      <div style={{ padding: "18px 34px", borderRadius: 999, background: M.amber, ...yaz(38, "#0F172A", { letterSpacing: "-0.01em" }) }}>Şimdi App Store'da</div>
    </div>
  </>
)

const SECENEK = { A, B, C, D, E, F, G, H }
export const Ozet = ({ s = "A" }) => {
  const Icerik = SECENEK[s]
  return (
    <Kabuk>
      <Icerik />
    </Kabuk>
  )
}
