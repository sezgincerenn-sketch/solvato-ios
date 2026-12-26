// "Neden piyano? #2" (kaydırmalı gönderi, 1080×1350, 27 Aralık): günde birkaç dakika neden yeter? Kısa ve düzenli
// çalışmanın kazandırdıkları; sayı ve araştırma uydurmadan. Kapak #1'in numaralı listesine ve Diyez'in klavyesine
// benzemesin diye iki satırlık hafta çizimi (haftada bir uzun / her gün biraz). Son kare uygulamadaki günlük hedef.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Ust, Kart, Kazanim } from "./Piyano.jsx"

const GUN = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]

/** Bir haftalık sütunlar: `boy` her günün çubuk yüksekliği (0 boş gün) */
const Hafta = ({ top, etiket, boy, renk, x = 60, w = 960, h = 230 }) => {
  const sw = w / 7
  return (
    <div style={{ position: "absolute", left: x, top, width: w, height: h + 70 }}>
      <div style={{ position: "absolute", left: 6, top: -54, ...mono(26, M.ikincil) }}>{etiket}</div>
      {GUN.map((g, i) => (
        <div key={g} style={{ position: "absolute", left: i * sw, width: sw, top: 0, height: h + 70 }}>
          <div style={{ position: "absolute", left: sw * 0.18, right: sw * 0.18, bottom: 70, height: Math.max(14, boy[i] * h), borderRadius: 20, background: boy[i] ? renk : "rgba(124,58,237,.10)" }} />
          <div style={{ position: "absolute", left: 0, right: 0, bottom: 14, textAlign: "center", ...govde(30, M.ikincil) }}>{g}</div>
        </div>
      ))}
    </div>
  )
}

const KARELER = [
  () => (
    <>
      <Ust sayfa="#2" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 220, ...yaz(130) }}>
        Uzun değil,
        <br />
        <span style={{ color: M.mor400 }}>her gün.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 560, ...govde(48) }}>Günde birkaç dakika neden yeter?</div>
      <Hafta top={760} etiket="HAFTADA BİR, UZUN" boy={[0, 0, 0, 0, 0, 0, 1]} renk="#C4B5FD" h={130} />
      <Hafta top={1060} etiket="HER GÜN, BİRAZ" boy={[0.3, 0.3, 0.3, 0.3, 0.3, 0.3, 0.3]} renk={M.amber} h={130} />
      <div style={{ position: "absolute", right: 72, top: 1286, ...mono(28) }}>KAYDIR →</div>
    </>
  ),
  () => (
    <Kazanim no={1} sayfa="2/6" baslik="Başlamak kolaylaşır." cumle="Birkaç dakikalık bir çalışmaya oturmak, bir saatlik bir çalışmaya oturmaktan çok daha kolaydır. Ertelemek için bahane kalmaz.">
      <Kart top={800} h={400}>
        <div style={{ position: "absolute", left: 0, right: 0, top: 90, textAlign: "center", ...yaz(150, M.mor600) }}>5 dk</div>
        <div style={{ position: "absolute", left: 0, right: 0, top: 290, textAlign: "center", ...mono(28) }}>BUGÜNLÜK BU KADAR YETER</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={2} sayfa="3/6" baslik="Öğrendiğin unutulmaz." cumle="Bir notayı bugün okuyup yarın yeniden okursan aklında kalır. Bir hafta ara verince çoğunu baştan hatırlamak gerekir.">
      <Hafta top={880} etiket="AYNI NOTA, HER GÜN" boy={[0.25, 0.4, 0.55, 0.7, 0.8, 0.9, 1]} renk={M.mor600} h={240} />
    </Kazanim>
  ),
  () => (
    <Kazanim no={3} sayfa="4/6" baslik="Alışkanlığa dönüşür." cumle="Her gün aynı saatte birkaç dakika çalışmak, zamanla diş fırçalamak kadar sıradan bir alışkanlık olur.">
      <Kart top={800} h={400}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 110, display: "flex", justifyContent: "space-between" }}>
          {GUN.map((g) => (
            <div key={g} style={{ textAlign: "center" }}>
              <div style={{ width: 96, height: 96, borderRadius: 48, background: M.amber, display: "grid", placeItems: "center", ...yaz(48, M.text) }}>✓</div>
              <div style={{ marginTop: 20, ...govde(30, M.ikincil) }}>{g}</div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, top: 310, ...mono(28) }}>7 GÜNLÜK SERİ</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={4} sayfa="5/6" baslik="Derse hazır gelirsin." cumle="Her gün biraz çalıştıysan öğretmeninle derste yeni konuya geçebilirsiniz. Ders, geçen haftayı hatırlamakla geçmez.">
      <Kart top={800} h={400}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 100, display: "flex", justifyContent: "space-between" }}>
          {GUN.map((g, i) => (
            <div key={g} style={{ textAlign: "center" }}>
              <div style={{ width: 96, height: 96, borderRadius: 30, background: i === 5 ? M.mor600 : "rgba(124,58,237,.16)", display: "grid", placeItems: "center", ...yaz(30, i === 5 ? "#FFFFFF" : M.mor600) }}>{i === 5 ? "DERS" : ""}</div>
              <div style={{ marginTop: 20, ...govde(30, M.ikincil) }}>{g}</div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, top: 310, ...mono(28) }}>ARADAKİ GÜNLERDE BİRKAÇ DAKİKA</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <>
      <Ust sayfa="6/6" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 220, ...yaz(124) }}>
        Günlük hedefini
        <br />
        <span style={{ color: M.mor400 }}>sen seç.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 560, ...govde(46) }}>Solfado'da günlük hedefin 10, 20, 30 ya da 50 soru olabilir. Hedefini tamamladığın her gün serin bir artar.</div>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const PIYANO2_KARE = KARELER.length
export const Piyano2 = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
