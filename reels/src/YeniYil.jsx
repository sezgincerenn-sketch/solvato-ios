// "Yeni yıl hedefin Şubat'ı görsün" (1 Ocak): 6 karelik kaydırmalı gönderi (1080×1350) ve 3 karelik Story (1080×1920),
// açık tema. Alışkanlık bilgisi kaynaklı: ne zaman/nerede planı Gollwitzer (1999), 66 gün ve kaçan gün Lally vd. (2010).
// Kapakta 2027'nin sıfırı porte üzerinde bir birlik nota. İşaretlenecek 28 günlük takvim iki parçada ortak (`Takvim`).
import React from "react"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad, Telefon, Yer, Konfeti } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"
import { Kart } from "./Piyano.jsx"

/** Porte üzerinde 2 𝅝 2 7: sıfır yerine birlik nota */
const Yil = ({ top, w = 1080 }) => {
  const sp = 78
  const rakam = (t, x) => (
    <text x={x} y={sp * 4 + 33} textAnchor="middle" style={{ fontFamily: "Outfit", fontWeight: 800, fontSize: 436, letterSpacing: "-0.04em" }} fill={M.text}>
      {t}
    </text>
  )
  return (
    <svg width={w} height={sp * 5 + 60} style={{ position: "absolute", left: 0, top, overflow: "visible" }}>
      {[0, 1, 2, 3, 4].map((i) => <rect key={i} x="0" y={30 + i * sp} width={w} height="6" fill={M.mor400} opacity=".45" />)}
      {rakam("2", 158)}
      <Glif ad="noteheadWhole" x={278} y={30 + 2 * sp} sp={168} fill={M.amber} />
      {rakam("2", 682)}
      {rakam("7", 938)}
    </svg>
  )
}

/** 28 günlük takvim: `dolu` işaretli gün sayısı, 28. gün amber */
const Takvim = ({ top, x = 60, w = 960, h = 124, dolu = 0 }) => {
  const g = 14, bw = (w - 6 * g) / 7
  return [...Array(28)].map((_, i) => {
    const on = i < dolu, son = i === 27
    return (
      <div key={i} style={{ position: "absolute", left: x + (i % 7) * (bw + g), top: top + Math.floor(i / 7) * (h + g), width: bw, height: h, boxSizing: "border-box", borderRadius: 30, background: on ? M.mor600 : son ? M.amber : M.hap, border: `4px solid ${son ? M.amber : on ? M.mor600 : "rgba(124,58,237,.28)"}`, display: "grid", placeItems: "center", ...yaz(44, on ? "#FFFFFF" : son ? M.text : M.mor600, { letterSpacing: "-0.01em" }) }}>
        {i + 1}
      </div>
    )
  })
}

const Ust = ({ sayfa }) => (
  <>
    <div style={{ position: "absolute", left: 72, top: 90, ...mono(28) }}>YENİ YIL{sayfa ? ` · ${sayfa}` : ""}</div>
    <Imza top={90} />
  </>
)
const Adim = ({ no, sayfa, baslik, cumle, children }) => (
  <>
    <Ust sayfa={sayfa} />
    <div style={{ position: "absolute", left: 66, top: 160, ...yaz(130, M.mor400) }}>{no}</div>
    <div style={{ position: "absolute", left: 66, right: 50, top: 320, display: "flex", flexDirection: "column", gap: 26 }}>
      <div style={yaz(88)}>{baslik}</div>
      <div style={{ ...govde(42), paddingLeft: 6, paddingRight: 30 }}>{cumle}</div>
    </div>
    {children}
  </>
)
const Bosluk = ({ children }) => <span style={{ color: M.mor600, borderBottom: `6px solid ${M.amber}`, paddingBottom: 2 }}>{children}</span>

const KARELER = [
  () => (
    <>
      <div style={{ position: "absolute", left: 0, top: 440, width: 1080, height: 580, overflow: "hidden" }}><Konfeti f={24} an={0} x={540} y={330} n={60} guc={1} W={1080} H={580} /></div>
      <Ust />
      <div style={{ position: "absolute", left: 66, right: 50, top: 200, ...yaz(112) }}>
        Yeni yıl hedefin
        <br />
        <span style={{ color: M.mor400 }}>neden yarım kalır?</span>
      </div>
      <Yil top={530} />
      <div style={{ position: "absolute", left: 72, right: 90, top: 1060, ...govde(50) }}>Bu yıl kalmasın diye dört adım.</div>
      <div style={{ position: "absolute", right: 72, top: 1250, ...mono(28) }}>KAYDIR →</div>
    </>
  ),
  () => (
    <Adim no="01" sayfa="2/6" baslik="Hedefini küçült." cumle="Büyük hedef ilk yoğun günde atlanır. Küçük hedefi yorgun olduğun gün de yaparsın; alışkanlığı kuran da o günlerdir.">
      <Kart top={700} h={210}>
        <div style={{ position: "absolute", left: 50, top: 42, ...mono(26, M.ikincil) }}>ZOR</div>
        <div style={{ position: "absolute", left: 48, top: 92, ...yaz(66, "#64748B"), textDecoration: "line-through", textDecorationThickness: 6 }}>Her gün bir saat</div>
      </Kart>
      <Kart top={940} h={270}>
        <div style={{ position: "absolute", inset: 0, background: M.mor600 }} />
        <div style={{ position: "absolute", left: 50, top: 42, ...mono(26, "#EDE9FE") }}>KOLAY</div>
        <div style={{ position: "absolute", left: 48, top: 88, ...yaz(84, "#FFFFFF") }}>Her gün bir tur</div>
        <div style={{ position: "absolute", left: 50, top: 188, ...govde(38, "#EDE9FE") }}>Solfado'da bir tur 10 soru, yaklaşık 3 dakika.</div>
      </Kart>
    </Adim>
  ),
  () => (
    <Adim no="02" sayfa="3/6" baslik="Zamanını ve yerini söyle." cumle="Psikolog Peter Gollwitzer'in araştırmalarına göre ne zaman ve nerede yapacağını önceden belirleyenler, planını daha sık uyguluyor.">
      <Kart top={740} h={430}>
        <div style={{ position: "absolute", left: 50, top: 44, ...mono(26, M.ikincil) }}>CÜMLENİ TAMAMLA</div>
        <div style={{ position: "absolute", left: 50, right: 40, top: 110, ...yaz(66, M.text, { lineHeight: 1.36, letterSpacing: "-0.02em" }) }}>
          <Bosluk>Akşam yemeğinden</Bosluk> sonra <Bosluk>piyanonun başında</Bosluk> bir tur çözeceğim.
        </div>
      </Kart>
    </Adim>
  ),
  () => (
    <Adim no="03" sayfa="4/6" baslik="Bir gün kaçarsa bırakma." cumle="Londra'da yapılan bir araştırmada yeni alışkanlıkların oturması ortalama 66 gün sürdü; kişiden kişiye çok değişti. Tek bir günü kaçırmak ise süreci bozmadı.">
      <Kart top={760} h={400}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 70, display: "flex", justifyContent: "space-between" }}>
          {["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"].map((g, i) => (
            <div key={g} style={{ textAlign: "center" }}>
              <div style={{ width: 104, height: 104, boxSizing: "border-box", borderRadius: 34, background: i === 3 ? "transparent" : i === 4 ? M.amber : M.mor600, border: i === 3 ? "5px dashed rgba(124,58,237,.45)" : "none", display: "grid", placeItems: "center", ...yaz(52, i === 4 ? M.text : "#FFFFFF") }}>{i === 3 ? "" : "✓"}</div>
              <div style={{ marginTop: 18, ...govde(32, M.ikincil) }}>{g}</div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, right: 50, top: 290, ...yaz(48) }}>
          Perşembe kaçtı. <span style={{ color: M.mor600 }}>Önemli olan Cuma.</span>
        </div>
      </Kart>
    </Adim>
  ),
  () => (
    <Adim no="04" sayfa="5/6" baslik="Yaptığın günü işaretle." cumle="İlk dört haftan burada. Her turdan sonra bir kutu boya; dolan kutular ertesi gün de başlamanı kolaylaştırır.">
      <Takvim top={670} dolu={0} />
    </Adim>
  ),
  () => (
    <>
      <Ust sayfa="6/6" />
      <div style={{ position: "absolute", left: 66, right: 50, top: 220, ...yaz(130) }}>
        1. gün
        <br />
        <span style={{ color: M.mor400 }}>bugün.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 540, ...govde(46) }}>Solfado'da günlük hedefini tamamladığın her gün serin bir artar. En küçük hedef 10 soru, yani bir tur.</div>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const YENIYIL_KARE = KARELER.length

const SUst = () => <div style={{ position: "absolute", left: 72, top: 262, ...mono(28) }}>YENİ YIL</div>
const STORY = [
  () => (
    <>
      <div style={{ position: "absolute", left: 0, top: 740, width: 1080, height: 640, overflow: "hidden" }}><Konfeti f={24} an={0} x={540} y={370} n={70} guc={1} W={1080} H={640} /></div>
      <SUst />
      <div style={{ position: "absolute", left: 66, right: 50, top: 400, ...yaz(150) }}>
        Bu yıl her gün
        <br />
        <span style={{ color: M.mor400 }}>bir tur.</span>
      </div>
      <Yil top={860} />
      <div style={{ position: "absolute", left: 72, right: 90, top: 1420, ...govde(50) }}>Bir tur yaklaşık 3 dakika sürer. Yorgun olduğun gün bile yaparsın.</div>
    </>
  ),
  () => (
    <>
      <SUst />
      <div style={{ position: "absolute", left: 66, right: 50, top: 370, ...yaz(116) }}>
        Küçük başla:
        <br />
        <span style={{ color: M.mor400 }}>10 soru.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 640, ...govde(46) }}>Ayarlar'da Günlük hedef satırına dokun ve 10 soruyu seç. Kolay gelince artırırsın.</div>
      <Telefon ekran="hedef-sec" w={480} x={300} y={870} don={3} />
    </>
  ),
  ({ yer }) => (
    <>
      <SUst />
      <div style={{ position: "absolute", left: 66, right: 50, top: 350, ...yaz(116) }}>
        İlk 28 günün
        <br />
        <span style={{ color: M.mor400 }}>burada.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 80, top: 610, ...govde(44) }}>Ekran görüntüsü al ve tur çözdüğün her gün bir kutu işaretle.</div>
      <Takvim top={780} h={128} />
      <Magaza y={1390} takip={false} />
      <Yer top={1570} h={130} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
    </>
  ),
]
export const YENIYIL_STORY = STORY.length

export const YeniYil = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
export const YeniYilStory = ({ no = 1, yer = true }) => {
  const Kare = STORY[no - 1]
  return (
    <Kabuk>
      <Kare yer={yer} />
    </Kabuk>
  )
}
