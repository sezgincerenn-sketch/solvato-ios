// Günlük Story'ler (1080×1920, açık tema): paylaşım takvimindeki öğretici ve etkileşim Story'leri. Her Story birkaç kare;
// kareler `GunlukKare` ile `seri` + `no` seçilerek çizilir. Ekranlar uygulamanın gerçek görüntüleri (public/lansman),
// Kolay hatırla cümleleri uygulamanın Çalış kartlarından birebir. Kesik çizgili kutular Instagram çıkartmalarının yeri
// (storyboard'da görünür, son çıktıda `yer: false`). 6 Aralık.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Solfie, Telefon, Yer } from "./Lansman.jsx"
import { Marka, Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"

/** Üstte marka ve küçük etiket (öne çıkan grup ya da çıkartma türü) */
const Ust = ({ etiket }) => (
  <>
    <Marka x={70} y={230} />
    <div style={{ position: "absolute", right: 70, top: 262, ...mono(26) }}>{etiket}</div>
  </>
)
const Baslik = ({ top, size = 120, children }) => <div style={{ position: "absolute", left: 66, right: 66, top, ...yaz(size) }}>{children}</div>
const Satir = ({ top, size = 46, children }) => <div style={{ position: "absolute", left: 72, right: 90, top, ...govde(size) }}>{children}</div>

/** Beş çizgili porte; çizgilerdeki notalar ve istenirse altlarında adları (Kolay hatırla cümlesi kartta) */
const ANAHTAR = {
  sol: { glif: "gClef", cizgi: 3, notalar: ["Mi", "Sol", "Si", "Re", "Fa"], cumle: "Misafir Sola Silgiyi Reçele Fırlattı" },
  fa: { glif: "fClef", cizgi: 1, notalar: ["Sol", "Si", "Re", "Fa", "La"], cumle: "Solucan Simit, Reçel, Fasulye, Lahana yedi" },
}
const Porte = ({ x, y, w = 940, sp = 44, anahtar, adlar = false }) => {
  const a = ANAHTAR[anahtar]
  const y0 = 40
  const basla = 230, ara = (w - basla - 60) / 4
  return (
    <svg width={w} height={y0 + 4 * sp + (adlar ? 190 : 60)} style={{ position: "absolute", left: x, top: y, overflow: "visible" }}>
      {[...Array(5)].map((_, i) => <rect key={i} x="0" y={y0 + i * sp - 2.5} width={w} height="5" rx="2.5" fill={M.text} opacity=".8" />)}
      <Glif ad={a.glif} x={24} y={y0 + a.cizgi * sp} sp={sp} fill={M.text} />
      {a.notalar.map((n, i) => {
        const nx = basla + i * ara, ny = y0 + (4 - i) * sp
        return (
          <g key={i}>
            <Glif ad="noteheadWhole" x={nx} y={ny} sp={sp} fill={adlar ? M.mor600 : M.text} />
            {adlar && (
              <>
                <text x={nx + sp * 0.84} y={y0 + 4 * sp + 80} textAnchor="middle" style={{ ...yaz(46, M.mor600), letterSpacing: 0 }}>{n}</text>
              </>
            )}
          </g>
        )
      })}
    </svg>
  )
}

/** Beyaz, yuvarlak köşeli kart */
const Kart = ({ top, h, children }) => <div style={{ position: "absolute", left: 50, right: 50, top, height: h, borderRadius: 48, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.12), 0 0 0 2px rgba(124,58,237,.14)" }}>{children}</div>
const Cumle = ({ children }) => <div style={{ position: "absolute", left: 52, right: 40, top: 108, ...govde(34, M.mor600) }}>{children}</div>
const KartAd = ({ children }) => <div style={{ position: "absolute", left: 50, top: 40, ...yaz(52, M.text, { letterSpacing: "-0.02em" }) }}>{children}</div>

// MARK: Story kareleri

const SERI = {
  /** 7 Aralık, öğretici (öne çıkan: Başla): Solfado nedir? */
  nedir: [
    () => (
      <>
        <Ust etiket="BAŞLA · 1" />
        <Baslik top={420} size={150}>
          Solfado
          <br />
          <span style={{ color: M.mor400 }}>nedir?</span>
        </Baslik>
        <Satir top={760}>Piyano öğrencileri için, bir dakikada anlatalım.</Satir>
        <Telefon ekran="ana" w={600} x={240} y={960} don={-4} />
      </>
    ),
    () => (
      <>
        <Ust etiket="BAŞLA · 1" />
        <Baslik top={400} size={112}>
          Günde birkaç
          <br />
          dakika pratik.
        </Baslik>
        <Satir top={660}>Nota, ritim, kulak, akor. Sorular seviyene göre gelir; her gün biraz, düzenli.</Satir>
        <Telefon ekran="pratik" w={560} x={260} y={920} don={3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="BAŞLA · 1" />
        <Baslik top={400} size={112}>
          Öğretmeninle
          <br />
          <span style={{ color: M.mor400 }}>birlikte.</span>
        </Baslik>
        <Satir top={660}>Öğretmenin bir kodla ne çalışacağını seçer. Sen pratik yaparsın, haftanın özetini ona gönderirsin.</Satir>
        <Telefon ekran="kod" w={560} x={260} y={980} don={-3} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="BAŞLA · 1" />
        <Solfie x={620} y={430} boy={360} poz="wave" />
        <Baslik top={460} size={112}>
          Ücretsiz.
          <br />
          Reklamsız.
        </Baslik>
        <Satir top={730}>iPhone ve iPad'de.</Satir>
        <Magaza y={880} takip={false} />
        <Yer top={1020} h={160} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
        <div style={{ position: "absolute", left: 72, right: 72, top: 1320, ...govde(42) }}>
          <span style={mono(26)}>YARIN</span>
          <br />
          Hesap açmam gerekiyor mu?
        </div>
      </>
    ),
  ],
  /** 7 Aralık, etkileşim (anket): Sol anahtarı mı, Fa anahtarı mı? İkinci kare kısa ders + yönlendirme */
  anket: [
    ({ yer }) => (
      <>
        <Ust etiket="ANKET" />
        <Baslik top={400} size={130}>
          Hangisi
          <br />
          <span style={{ color: M.mor400 }}>daha zor?</span>
        </Baslik>
        <Kart top={700} h={400}>
          <KartAd>Sol anahtarı</KartAd>
          <Porte x={50} y={110} w={880} sp={40} anahtar="sol" />
        </Kart>
        <Kart top={1130} h={400}>
          <KartAd>Fa anahtarı</KartAd>
          <Porte x={50} y={110} w={880} sp={40} anahtar="fa" />
        </Kart>
        <Yer top={1570} h={170} yazi="ANKET ÇIKARTMASI: Sol anahtarı / Fa anahtarı" goster={yer} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={370} size={92}>
          İkisinin de
          <br />
          kısa yolu var.
        </Baslik>
        <Kart top={580} h={505}>
          <KartAd>Sol anahtarı · çizgiler</KartAd>
          <Cumle>{ANAHTAR.sol.cumle}</Cumle>
          <Porte x={50} y={185} w={880} sp={38} anahtar="sol" adlar />
        </Kart>
        <Kart top={1105} h={505}>
          <KartAd>Fa anahtarı · çizgiler</KartAd>
          <Cumle>{ANAHTAR.fa.cumle}</Cumle>
          <Porte x={50} y={170} w={880} sp={38} anahtar="fa" adlar />
        </Kart>
        <Satir top={1632} size={36}>
          Bu kartlar Solfado'da, <span style={{ color: M.mor600 }}>Çalış</span> bölümünde.
        </Satir>
        <Yer top={1695} h={90} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
}
export const GUNLUK = Object.fromEntries(Object.entries(SERI).map(([k, v]) => [k, v.length]))

export const GunlukKare = ({ seri = "nedir", no = 1, yer = true }) => {
  const Kare = SERI[seri][no - 1]
  return (
    <Kabuk>
      <Kare yer={yer} />
    </Kabuk>
  )
}
