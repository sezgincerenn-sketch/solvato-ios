// Günlük Story'ler (1080×1920, açık tema): paylaşım takvimindeki öğretici ve etkileşim Story'leri. Her Story birkaç kare;
// kareler `GunlukKare` ile `seri` + `no` seçilerek çizilir. Ekranlar uygulamanın gerçek görüntüleri (public/lansman),
// Kolay hatırla cümleleri uygulamanın Öğren kartlarından birebir. Kesik çizgili kutular Instagram çıkartmalarının yeri
// (storyboard'da görünür, son çıktıda `yer: false`). 6 Aralık; 10–12 Aralık Story'leri 10 Aralık.
import React from "react"
import { Img, staticFile } from "remotion"
import { M, yaz, mono, govde, Kabuk, Solfie, Telefon, Yer } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"
import { NotaPorte } from "./Bildin.jsx"
import { Klavye, N } from "./Biliyor.jsx"

/** Tek nota değeri (SMuFL): baş, yukarı sap, bayrak. `tur`: 1 birlik, 2 ikilik, 4 dörtlük, 8 sekizlik, 16 onaltılık.
 *  (x, y) başın sol kenarı ve ortası; sp aralık boyu */
export const Deger = ({ tur, x, y, sp = 40, renk = M.mor600 }) => {
  const bas = tur === 1 ? "noteheadWhole" : tur === 2 ? "noteheadHalf" : "noteheadBlack"
  const bw = sp * 1.18, sap = sp * 3.4, k = sp * 0.12
  return (
    <svg style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }} width="1" height="1">
      <Glif ad={bas} x={x} y={y} sp={sp} fill={renk} />
      {tur > 1 && <rect x={x + bw - k} y={y - sap} width={k} height={sap - sp * 0.15} fill={renk} />}
      {tur >= 8 && <Glif ad={tur === 8 ? "flag8thUp" : "flag16thUp"} x={x + bw - k} y={y - sap} sp={sp} fill={renk} />}
    </svg>
  )
}

/** Üstte küçük seri etiketi (öne çıkan grup ya da çıkartma türü), her karede aynı yerde, solda. Story'de logo yok:
 *  Instagram hesabın fotoğrafını (logo) zaten üstte gösteriyor (Ceren, 11–12 Aralık). */
const Ust = ({ etiket }) => <div style={{ position: "absolute", left: 72, top: 262, ...mono(28) }}>{etiket}</div>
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
/** Uygulama ekranından büyütülmüş kesit (public/lansman/<ekran>.png, kartın dışı şeffaf); çerçeve eklenmez, uygulamanın
 *  kendi kartı görünür (Ceren, 26 Aralık) */
const Kesit = ({ ekran, top, x = 60, w = 960 }) => <Img src={staticFile(`lansman/${ekran}.png`)} style={{ position: "absolute", left: x, top, width: w, display: "block" }} />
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
          Bu kartlar Solfado'da, <span style={{ color: M.mor600 }}>Öğren</span> bölümünde.
        </Satir>
        <Yer top={1695} h={90} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 10 Aralık, öğretici (öne çıkan: Başla): Hesap açmam gerekiyor mu? Metinler uygulamanın karşılama ve hesap ekranlarından */
  hesap: [
    () => (
      <>
        <Ust etiket="BAŞLA · 2" />
        <Baslik top={400} size={120}>
          Hesap açmam
          <br />
          gerekiyor mu?
        </Baslik>
        <Satir top={680} size={56}>
          Kısa cevap: <span style={{ color: M.mor600 }}>hayır.</span>
        </Satir>
        <Telefon ekran="karsilama" w={560} x={260} y={860} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="BAŞLA · 2" />
        <Baslik top={400} size={104}>
          İki yol var.
        </Baslik>
        <Kart top={560} h={400}>
          <KartAd>Misafir olarak devam et</KartAd>
          <div style={{ position: "absolute", left: 52, right: 50, top: 130, ...govde(42) }}>Girişsiz başlarsın; ilerlemen bu cihazda tutulur. Uygulamanın her şeyi açık.</div>
        </Kart>
        <Kart top={990} h={470}>
          <KartAd>Apple ya da Google ile</KartAd>
          <div style={{ position: "absolute", left: 52, right: 50, top: 130, ...govde(42) }}>Hesap açarsan iPad'inde ya da yeni telefonunda kaldığın yerden devam edersin.</div>
          <div style={{ position: "absolute", left: 52, right: 50, top: 330, ...govde(32, M.mor600) }}>Hesap açmak için 13 yaşında olmalısın.</div>
        </Kart>
        <Satir top={1500} size={36}>
          Sonra açmak istersen: Ayarlar › Hesap.
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="BAŞLA · 2" />
        <Baslik top={400} size={112}>
          İndir,
          <br />
          hemen başla.
        </Baslik>
        <Magaza y={700} takip={false} />
        <Yer top={850} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
        <Telefon ekran="tanitim-hazir" w={500} x={290} y={1060} don={3} />
      </>
    ),
  ],
  /** 11 Aralık, mini ders (Kolay hatırla: Sol anahtarı) + test; cevap üçüncü karede */
  hatirla: [
    () => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={380} size={96}>
          Çizgideki notaları
          <br />
          <span style={{ color: M.mor400 }}>tek cümleyle</span> ezberle.
        </Baslik>
        <Kart top={660} h={640}>
          <KartAd>Sol anahtarı · çizgiler</KartAd>
          <div style={{ position: "absolute", left: 52, right: 40, top: 116, ...yaz(54, M.text, { letterSpacing: "-0.01em", lineHeight: 1.2 }) }}>
            {[["Mi", "safir"], ["Sol", "a"], ["Si", "lgiyi"], ["Re", "çele"], ["F", "ırlattı"]].map(([a, b], i) => (
              <span key={i}>
                <span style={{ color: M.mor600 }}>{a}</span>
                <span style={{ fontWeight: 600, color: M.ikincil }}>{b}</span>{" "}
              </span>
            ))}
          </div>
          <Porte x={50} y={300} w={880} sp={40} anahtar="sol" adlar />
        </Kart>
        <Satir top={1340} size={42}>
          Alttan yukarı, her kelime bir çizgi: Mi, Sol, Si, Re, Fa.
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ŞİMDİ SEN DENE" />
        <Baslik top={400} size={112}>
          Bu çizgideki
          <br />
          nota hangisi?
        </Baslik>
        <Kart top={700} h={560}>
          <NotaPorte x={60} y={40} w={840} sp={64} anahtar="sol" basamak={6} />
        </Kart>
        <Yer top={1300} h={240} yazi="TEST ÇIKARTMASI: Mi / Si / Re (doğru: Re)" goster={yer} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="CEVAP" />
        <Baslik top={400} size={130}>
          Cevap: <span style={{ color: M.amberYazi }}>Re.</span>
        </Baslik>
        <Kart top={620} h={560}>
          <NotaPorte x={60} y={40} w={840} sp={64} anahtar="sol" basamak={6} renk={M.amberYazi} />
        </Kart>
        <Satir top={1220} size={44}>
          Alttan dördüncü çizgi: <span style={{ color: M.mor600 }}>Re</span>çele, yani Re.
        </Satir>
        <Satir top={1340} size={38}>
          Bu kart Solfado'da, Öğren bölümünde.
        </Satir>
        <Yer top={1450} h={140} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 13 Aralık, test (Instagram test çıkartması): Sol anahtarı, üçüncü aralıktaki Do; cevap ikinci karede */
  test: [
    ({ yer }) => (
      <>
        <Ust etiket="TEST · SOL ANAHTARI" />
        <Baslik top={400} size={120}>
          Bu nota
          <br />
          hangisi?
        </Baslik>
        <Kart top={700} h={560}>
          <NotaPorte x={60} y={40} w={840} sp={64} anahtar="sol" basamak={5} />
        </Kart>
        <Yer top={1300} h={240} yazi="TEST ÇIKARTMASI: La / Do / Mi (doğru: Do)" goster={yer} />
        <Satir top={1600} size={40}>
          Cevap bir sonraki karede.
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="CEVAP" />
        <Baslik top={400} size={130}>
          Cevap: <span style={{ color: M.amberYazi }}>Do.</span>
        </Baslik>
        <Kart top={620} h={560}>
          <NotaPorte x={60} y={40} w={840} sp={64} anahtar="sol" basamak={5} renk={M.amberYazi} />
        </Kart>
        <Satir top={1220} size={44}>
          Alttan üçüncü aralık. Aralıklar alttan yukarı: Fa, La, <span style={{ color: M.mor600 }}>Do</span>, Mi.
        </Satir>
        <Satir top={1380} size={38}>
          Her gün yeni sorular Solfado'da.
        </Satir>
        <Magaza y={1470} takip={false} />
        <Yer top={1620} h={130} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 14 Aralık, öğretici (öne çıkan: Pratik): Pratik nasıl yapılır? Metinler uygulamadan (Bugün kartı, cevap satırı,
   *  tur sonu "Hatalarını tekrar et") */
  pratik: [
    () => (
      <>
        <Ust etiket="PRATİK · 1" />
        <Baslik top={400} size={120}>
          Pratik nasıl
          <br />
          yapılır?
        </Baslik>
        <Satir top={680} size={56}>
          Her gün kısa bir tur, üç adım.
        </Satir>
        {["Devam et'e dokun.", "Soruyu cevapla.", "Hatalarını tekrar et."].map((t, i) => (
          <div key={t} style={{ position: "absolute", left: 72, right: 72, top: 900 + i * 190, height: 150, borderRadius: 40, background: M.hap, boxShadow: "0 20px 50px rgba(46,16,101,.10), 0 0 0 2px rgba(124,58,237,.14)", display: "flex", alignItems: "center", gap: 36, paddingLeft: 44 }}>
            <div style={mono(34, M.amberYazi)}>{i + 1}</div>
            <div style={yaz(64)}>{t}</div>
          </div>
        ))}
      </>
    ),
    ...[
      ["ADIM 1", "Devam et'e dokun.", "Ana sayfadaki Bugün kartında günün turu hazır: Karma · 10 soru · ~3 dk.", "ana"],
      ["ADIM 2", "Soruyu cevapla.", "Doğruysa yeşil satır: \"Doğru! Bu nota Si\". Yanlışsa senin cevabın ve doğrusu birlikte görünür.", "pratik"],
    ].map(([etiket, baslik, satir, ekran]) => () => (
      <>
        <Ust etiket="PRATİK · 1" />
        <div style={{ position: "absolute", left: 72, top: 400, ...mono(30, M.amberYazi) }}>{etiket}</div>
        <Baslik top={450} size={100}>
          {baslik}
        </Baslik>
        <Satir top={590} size={42}>
          {satir}
        </Satir>
        <Telefon ekran={ekran} w={560} x={260} y={880} don={3} />
      </>
    )),
    ({ yer }) => (
      <>
        <Ust etiket="PRATİK · 1" />
        <div style={{ position: "absolute", left: 72, top: 400, ...mono(30, M.amberYazi) }}>ADIM 3</div>
        <Baslik top={450} size={100}>
          Hatalarını tekrar et.
        </Baslik>
        <Satir top={590} size={42}>
          Tur bitince sonucunu görürsün. Yanlışın varsa "Hatalarını tekrar et" ile aynı soruları bir daha çöz.
        </Satir>
        <Solfie x={340} y={800} boy={420} poz="cheer" />
        <Magaza y={1360} takip={false} />
        <Yer top={1500} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 15 Aralık, Ritmi Tut (kaydırma çubuğu): gerçek oyun ekranı (ekranlar dalı, ritmi-tut-iphone-koyu); metinler
   *  uygulamadan ("Dört vuruş say, sonra ritmi dokunarak çal", Ana sayfada Ritim & Ölçü'nün altında) */
  ritmitut: [
    ({ yer }) => (
      <>
        <Ust etiket="RİTMİ TUT" />
        <Baslik top={400} size={112}>
          Bu ritmi
          <br />
          tutabilir misin?
        </Baslik>
        <Satir top={660} size={44}>
          Dört vuruş say, sonra ritmi dokunarak çal.
        </Satir>
        <Yer top={770} h={160} yazi="KAYDIRMA ÇUBUĞU 🥁 İlk seferde tutar mısın?" goster={yer} />
        <Telefon ekran="ritmi-tut" w={540} x={270} y={980} don={-3} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="RİTMİ TUT" />
        <Baslik top={400} size={112}>
          Ritmi Tut,
          <br />
          <span style={{ color: M.mor400 }}>Solfado'da.</span>
        </Baslik>
        <Satir top={680} size={44}>
          Ana sayfada, Ritim & Ölçü'nün altında. Bir turda 6 ritim, metronomla.
        </Satir>
        <Satir top={850} size={52}>
          Arkadaşını etiketle: kim daha iyi tutacak?
        </Satir>
        <Yer top={1010} h={130} yazi="BAHSET ÇIKARTMASI (@arkadaşın)" goster={yer} />
        <Magaza y={1220} takip={false} />
        <Yer top={1400} h={140} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 15 Aralık, öğretici (öne çıkan: Pratik): Hangi konular var? Adlar ve alt satırlar uygulamanın Ana sayfasından
   *  (HomeContent.baseCategories + Akor); Diyez & Bemol Başlangıç seviyesinde görünmez */
  konular: [
    () => (
      <>
        <Ust etiket="PRATİK · 2" />
        <Baslik top={400} size={120}>
          Hangi konular
          <br />
          var?
        </Baslik>
        <Satir top={680} size={56}>
          Ana sayfada 8 konu var.
        </Satir>
        <Telefon ekran="ana" w={560} x={260} y={860} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="PRATİK · 2" />
        <Baslik top={360} size={96}>
          8 konu.
        </Baslik>
        {[
          ["Sol Anahtarı", "Sağ el notaları"],
          ["Fa Anahtarı", "Sol el notaları"],
          ["Diyez & Bemol", "Siyah tuşlar: ♯ yukarı, ♭ aşağı"],
          ["Akor", "Tanı, tuşlara bas"],
          ["Ritim & Ölçü", "Nota değerleri, ölçüler"],
          ["Kulak", "Dinle, notayı ve akoru bul"],
          ["Nota Yazımı", "Hangisi doğru yazılmış?"],
          ["Müzik Terimleri", "Dinamik, tempo, artikülasyon"],
        ].map(([ad, alt], i) => (
          <div key={ad} style={{ position: "absolute", left: 60, right: 60, top: 520 + i * 142, height: 120, borderRadius: 34, background: M.hap, boxShadow: "0 14px 34px rgba(46,16,101,.08), 0 0 0 2px rgba(124,58,237,.12)", display: "flex", alignItems: "center", gap: 30, paddingLeft: 40 }}>
            <div style={mono(30, M.amberYazi)}>{i + 1}</div>
            <div>
              <div style={yaz(46)}>{ad}</div>
              <div style={{ marginTop: 6, ...govde(30) }}>{alt}</div>
            </div>
          </div>
        ))}
        <Satir top={1680} size={34}>
          Diyez & Bemol, Orta seviyeden itibaren açılır.
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="PRATİK · 2" />
        <Baslik top={400} size={112}>
          Hangisiyle
          <br />
          <span style={{ color: M.mor400 }}>başlarsın?</span>
        </Baslik>
        <Satir top={680} size={44}>
          Bir konuya dokunursan yalnız o konudan sorular gelir. Bugün kartındaki Karma turda ise hepsi karışık gelir.
        </Satir>
        <Magaza y={920} takip={false} />
        <Yer top={1090} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 12 Aralık, öğretici (öne çıkan: Başla): İlk gün ne yapmalıyım? Ekranlar tanıtımdan, metinler uygulamadan */
  ilkgun: [
    () => (
      <>
        <Ust etiket="BAŞLA · 3" />
        <Baslik top={400} size={120}>
          İlk gün ne
          <br />
          yapmalıyım?
        </Baslik>
        <Satir top={680} size={56}>
          Üç adımda başla.
        </Satir>
        <Telefon ekran="tanitim-deneme" w={560} x={260} y={860} don={-3} />
      </>
    ),
    ...[
      ["ADIM 1", "Kendini tanıt.", "Hangi anahtarı okuduğunu ve piyanoda nerede olduğunu seç. Sorular buna göre gelir.", "tanitim-ayarlar"],
      ["ADIM 2", "Günlük hedefini seç.", "10, 20 ya da 30 soru. Hedefini tamamladığın her gün serin 1 artar.", "ana"],
    ].map(([etiket, baslik, satir, ekran]) => () => (
      <>
        <Ust etiket="BAŞLA · 3" />
        <div style={{ position: "absolute", left: 72, top: 400, ...mono(30, M.amberYazi) }}>{etiket}</div>
        <Baslik top={450} size={100}>
          {baslik}
        </Baslik>
        <Satir top={590} size={42}>
          {satir}
        </Satir>
        <Telefon ekran={ekran} w={560} x={260} y={880} don={3} />
      </>
    )),
    ({ yer }) => (
      <>
        <Ust etiket="BAŞLA · 3" />
        <div style={{ position: "absolute", left: 72, top: 400, ...mono(30, M.amberYazi) }}>ADIM 3</div>
        <Baslik top={450} size={100}>
          İlk turunu çöz.
        </Baslik>
        <Satir top={590} size={42}>
          Günde 10 soru yeter. Doğru cevapladıkça yeni sorular açılır.
        </Satir>
        <Magaza y={800} takip={false} />
        <Yer top={950} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
        <Telefon ekran="pratik" w={500} x={290} y={1160} don={-3} />
      </>
    ),
  ],
  /** 17 Aralık, öğretici (öne çıkan: Pratik): Günlük hedef ve seri nasıl işler? Kurallar Progress.recordStats ve
   *  HelpContent'ten: hedef 10/20/30/50 soru (Ayarlar › Günlük hedef), hedef tamamlanan her gün seri +1, gün atlanırsa 1'den */
  hedef: [
    () => (
      <>
        <Ust etiket="PRATİK · 3" />
        <Baslik top={380} size={104}>
          Günlük hedef
          <br />
          ve seri nasıl
          <br />
          <span style={{ color: M.mor400 }}>işler?</span>
        </Baslik>
        <Satir top={760} size={46}>
          Günlük hedefin, bir günde çözmek istediğin soru sayısıdır. Bugün kartında kaç soru kaldığını görürsün.
        </Satir>
        <Telefon ekran="ana-acik" w={520} x={280} y={1000} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="PRATİK · 3" />
        <Baslik top={380} size={104}>
          Hedefini
          <br />
          <span style={{ color: M.mor400 }}>sen seçersin.</span>
        </Baslik>
        <Satir top={640} size={46}>
          Ayarlar'da Günlük hedef satırına dokun ve 10, 20, 30 ya da 50 soru arasından seç.
        </Satir>
        <Telefon ekran="hedef-sec" w={520} x={280} y={880} don={3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="PRATİK · 3" />
        <Baslik top={380} size={104}>
          Her gün
          <br />
          <span style={{ color: M.mor400 }}>serin 1 artar.</span>
        </Baslik>
        <Satir top={640} size={46}>
          Hedefini tamamladığın her gün serin 1 artar. Bir gün atlarsan seri yeniden başlar.
        </Satir>
        <Telefon ekran="kutlama" w={520} x={280} y={880} don={-3} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="PRATİK · 3" />
        <Baslik top={400} size={112}>
          Serin bugün
          <br />
          <span style={{ color: M.mor400 }}>başlasın.</span>
        </Baslik>
        <Satir top={680} size={44}>
          Küçük bir hedefle başla. Her gün birkaç dakika yeter, önemli olan her gün çalışmaktır.
        </Satir>
        <Solfie x={360} y={830} boy={360} />
        <Magaza y={1270} takip={false} />
        <Yer top={1470} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 19 Aralık, mini ders (Öğren › Nota değerleri) + test; adlar ve vuruşlar uygulamadaki dersten (4/4, dörtlük = 1
   *  vuruş). Soru: bir birlik kaç sekizlik eder; cevap üçüncü karede */
  degerler: [
    () => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={380} size={84}>
          Her nota bir öncekinin <span style={{ color: M.mor400 }}>yarısı kadar</span> sürer.
        </Baslik>
        <Kart top={680} h={760}>
          {[
            [1, "Birlik", "4 vuruş", 1],
            [2, "İkilik", "2 vuruş", 0.5],
            [4, "Dörtlük", "1 vuruş", 0.25],
            [8, "Sekizlik", "½ vuruş", 0.125],
            [16, "Onaltılık", "¼ vuruş", 0.0625],
          ].map(([tur, ad, vurus, oran], i) => (
            <div key={ad} style={{ position: "absolute", left: 0, right: 0, top: 40 + i * 140, height: 120 }}>
              <Deger tur={tur} x={70} y={tur === 1 ? 60 : 92} sp={26} />
              <div style={{ position: "absolute", left: 180, top: 10, ...yaz(46) }}>{ad}</div>
              <div style={{ position: "absolute", right: 50, top: 14, ...yaz(40, M.mor600) }}>{vurus}</div>
              <div style={{ position: "absolute", left: 180, right: 50, top: 82, height: 16, borderRadius: 8, background: "rgba(124,58,237,.12)" }}>
                <div style={{ width: `${oran * 100}%`, height: "100%", borderRadius: 8, background: M.mor600 }} />
              </div>
            </div>
          ))}
        </Kart>
        <Satir top={1480} size={42}>
          Dörtlük nota 1 vuruş sayılır (4/4 ölçüde).
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ŞİMDİ SEN DENE" />
        <Baslik top={400} size={112}>
          Bir birlik kaç
          <br />
          sekizlik eder?
        </Baslik>
        <Kart top={720} h={440}>
          <Deger tur={1} x={150} y={250} sp={70} />
          <div style={{ position: "absolute", left: 360, top: 160, ...yaz(130, M.ikincil) }}>=</div>
          <div style={{ position: "absolute", left: 520, top: 150, ...yaz(150, M.amberYazi) }}>?</div>
          <div style={{ position: "absolute", left: 640, top: 190, ...yaz(90, M.ikincil) }}>×</div>
          <Deger tur={8} x={760} y={290} sp={60} />
        </Kart>
        <Yer top={1240} h={240} yazi="TEST ÇIKARTMASI: 4 / 6 / 8 (doğru: 8)" goster={yer} />
        <Satir top={1560} size={40}>
          Cevap bir sonraki karede.
        </Satir>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="CEVAP" />
        <Baslik top={400} size={130}>
          Cevap: <span style={{ color: M.amberYazi }}>8.</span>
        </Baslik>
        <Kart top={620} h={460}>
          <div style={{ position: "absolute", left: 50, right: 50, top: 50, height: 140, borderRadius: 28, background: "rgba(124,58,237,.10)" }} />
          <Deger tur={1} x={440} y={120} sp={46} />
          {[...Array(8)].map((_, i) => (
            <Deger key={i} tur={8} x={78 + i * 106} y={360} sp={40} renk={M.amberYazi} />
          ))}
        </Kart>
        <Satir top={1120} size={44}>
          Birlik 4 vuruş sürer, sekizlik ise yarım vuruş. Bu yüzden 4 vuruşa 8 sekizlik sığar.
        </Satir>
        <Satir top={1320} size={38}>
          Bu kart Solfado'da, Öğren bölümünde.
        </Satir>
        <Magaza y={1410} takip={false} />
        <Yer top={1570} h={130} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 20 Aralık, öğretici (öne çıkan: Öğren): Öğren bölümünde ne var? Bölüm ve ders adları StudyContent'ten (Lessons.all:
   *  Notalar 5, Ritim 3, Akorlar 5, Terimler 6 = 19 konu); sekmenin adı "Öğren" (ScreenStack) */
  ogren: [
    () => (
      <>
        <Ust etiket="ÖĞREN · 1" />
        <Baslik top={380} size={104}>
          Öğren bölümünde
          <br />
          <span style={{ color: M.mor400 }}>ne var?</span>
        </Baslik>
        <Satir top={640} size={46}>
          Alttaki Öğren sekmesinde notaları, ritmi ve akorları adım adım öğrenirsin.
        </Satir>
        <Telefon ekran="ogren" w={520} x={280} y={880} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞREN · 1" />
        <Baslik top={380} size={104}>
          4 bölüm,
          <br />
          <span style={{ color: M.mor400 }}>19 konu.</span>
        </Baslik>
        {[
          ["Notalar", "Sol ve Fa anahtarı notaları, Kolay hatırla cümleleri, diyez ve bemol"],
          ["Ritim", "Nota değerleri, sus işaretleri, noktalı notalar"],
          ["Akorlar", "Majör ve minör nasıl kurulur, dört seviyede akor kartları"],
          ["Terimler", "Tempo, dinamikler, artikülasyon ve daha fazlası"],
        ].map(([ad, alt], i) => (
          <div key={ad} style={{ position: "absolute", left: 60, right: 60, top: 660 + i * 225, height: 200, borderRadius: 40, background: M.hap, boxShadow: "0 14px 34px rgba(46,16,101,.08), 0 0 0 2px rgba(124,58,237,.12)", padding: "34px 44px" }}>
            <div style={yaz(52)}>{ad}</div>
            <div style={{ marginTop: 10, ...govde(34) }}>{alt}</div>
          </div>
        ))}
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞREN · 1" />
        <Baslik top={380} size={104}>
          Notaları bir
          <br />
          <span style={{ color: M.mor400 }}>cümleyle hatırla.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Kolay hatırla kartlarında her nota bir kelimeyle eşleşir. Dinle düğmesine dokunursan notaları duyarsın.
        </Satir>
        <Telefon ekran="kolay-hatirla" w={520} x={280} y={940} don={3} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ÖĞREN · 1" />
        <Baslik top={400} size={112}>
          Bugün bir
          <br />
          <span style={{ color: M.mor400 }}>kart aç.</span>
        </Baslik>
        <Satir top={680} size={44}>
          Derste gördüğün konuyu Öğren'de bul, sonra Pratik'te sorularla pekiştir.
        </Satir>
        <Solfie x={360} y={830} boy={360} />
        <Magaza y={1270} takip={false} />
        <Yer top={1470} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 22 Aralık, öğretici (öne çıkan: Öğren): Kaldığın yer ve arama. StudyScreen: "KALDIĞIN YER" kartı son açılan dersi
   *  gösterir; "Konu ara: legato, Fa anahtarı…" ders adı, alt satırı ve bölüm adında arar (Lessons.groups) */
  kaldigin: [
    () => (
      <>
        <Ust etiket="ÖĞREN · 2" />
        <Baslik top={380} size={104}>
          Kaldığın yerden
          <br />
          <span style={{ color: M.mor400 }}>devam et.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Öğren sekmesini açınca en üstte Kaldığın yer kartı çıkar. Son açtığın konuya tek dokunuşla dönersin.
        </Satir>
        <Telefon ekran="calisma-kaldigin-yer" w={520} x={280} y={920} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞREN · 2" />
        <Baslik top={380} size={104}>
          Aradığın konuyu
          <br />
          <span style={{ color: M.mor400 }}>yaz, bul.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Arama kutusuna legato, Fa anahtarı ya da ritim gibi bir kelime yaz. Uyan konular hemen listelenir.
        </Satir>
        <Telefon ekran="calisma-arama" w={520} x={280} y={920} don={3} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ÖĞREN · 2" />
        <Baslik top={400} size={100}>
          Derste duydun mu?
          <br />
          <span style={{ color: M.mor400 }}>Öğren'de ara.</span>
        </Baslik>
        <Satir top={680} size={44}>
          Öğretmeninin söylediği terimi ara, kartını aç ve sonra Pratik'te sorularla dene.
        </Satir>
        <Solfie x={360} y={830} boy={360} />
        <Magaza y={1270} takip={false} />
        <Yer top={1470} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 24 Aralık, Kolay hatırla (Öğren › Diyez ve bemol), testsiz (Ceren, 24 Aralık): bilgi kartı tek karede, ikinci kare
   *  dersin gerçek ekranı. Kural uygulamadan: "Her siyah tuşun iki adı vardır (aynı ses)." */
  diyez: [
    () => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={380} size={96}>
          Her siyah tuşun <span style={{ color: M.mor400 }}>iki adı</span> vardır.
        </Baslik>
        <Satir top={620} size={42}>
          Diyez notayı yarım ses yükseltir, bemol yarım ses alçaltır. İkisi aynı siyah tuşta buluşur.
        </Satir>
        <Klavye y={880} h={400} vurgu={Object.fromEntries([["Do", "Re"], ["Re", "Mi"], ["Fa", "Sol"], ["Sol", "La"], ["La", "Si"]].map(([d, b]) => [d + "+", { renk: M.amber, adlar: [<N key="d" ad={d} t="d" boy={28} />, <N key="b" ad={b} t="b" boy={28} />], boy: 28 }]))} />
        <Kart top={1300} h={400}>
          {[
            [["Do", "d"], ["Re", "b"]],
            [["Re", "d"], ["Mi", "b"]],
            [["Fa", "d"], ["Sol", "b"]],
            [["Sol", "d"], ["La", "b"]],
            [["La", "d"], ["Si", "b"]],
          ].map(([a, b], i) => (
            <div key={i} style={{ position: "absolute", left: i < 3 ? 60 : 550, top: 40 + (i % 3) * 112, ...yaz(54), whiteSpace: "nowrap" }}>
              <N ad={a[0]} t={a[1]} boy={54} /> = <N ad={b[0]} t={b[1]} boy={54} />
            </div>
          ))}
        </Kart>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={380} size={104}>
          Dokun,
          <br />
          <span style={{ color: M.mor400 }}>dinle, gör.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Öğren bölümündeki Diyez ve bemol dersinde bir siyah tuşa basınca notayı portede görür, sesini duyarsın.
        </Satir>
        <Telefon ekran="ders-diyez" w={430} x={50} y={880} don={-3} />
        <Magaza x={555} y={1080} takip={false} />
        {yer && <div style={{ position: "absolute", left: 555, right: 60, top: 1280, height: 220, borderRadius: 32, border: `5px dashed ${M.mor400}`, display: "flex", alignItems: "center", justifyContent: "center", textAlign: "center", padding: 20, ...mono(26) }}>BAĞLANTI ÇIKARTMASI</div>}
      </>
    ),
  ],
  /** 29 Aralık, Kolay hatırla (Öğren › Kolay hatırla: Sol anahtarı, aralıklar), testsiz. Cümle uygulamadan birebir
   *  ("Fare Lahanayı Dolapta Mideledi"); 11 Aralık'taki çizgi cümlesiyle birlikte dokuz notanın sırası */
  aralik: [
    () => {
      const sp = 40, y0 = 40, w = 880
      const ara = (w - 230 - 60) / 3
      const dizi = ["Mi", "Fa", "Sol", "La", "Si", "Do", "Re", "Mi", "Fa"]
      const dx = (w - 200 - 50) / 8
      return (
        <>
          <Ust etiket="KOLAY HATIRLA" />
          <Baslik top={360} size={92}>
            Aralıktaki notalar da
            <br />
            <span style={{ color: M.mor400 }}>tek cümleyle</span> ezberlenir.
          </Baslik>
          <Kart top={600} h={530}>
            <KartAd>Sol anahtarı · aralıklar</KartAd>
            <div style={{ position: "absolute", left: 52, right: 40, top: 116, ...yaz(56, M.text, { letterSpacing: "-0.01em" }) }}>
              {[["Fa", "re"], ["La", "hanayı"], ["Do", "lapta"], ["Mi", "deledi"]].map(([a, b], i) => (
                <span key={i}>
                  <span style={{ color: M.mor600 }}>{a}</span>
                  <span style={{ fontWeight: 600, color: M.ikincil }}>{b}</span>{" "}
                </span>
              ))}
            </div>
            <svg width={w} height={330} style={{ position: "absolute", left: 50, top: 200, overflow: "visible" }}>
              {[...Array(5)].map((_, i) => <rect key={i} x="0" y={y0 + i * sp - 2.5} width={w} height="5" rx="2.5" fill={M.text} opacity=".8" />)}
              <Glif ad="gClef" x={24} y={y0 + 3 * sp} sp={sp} fill={M.text} />
              {["Fa", "La", "Do", "Mi"].map((n, i) => {
                const nx = 230 + i * ara, ny = y0 + (3.5 - i) * sp
                return (
                  <g key={i}>
                    <Glif ad="noteheadWhole" x={nx} y={ny} sp={sp} fill={M.mor600} />
                    <text x={nx + sp * 0.84} y={y0 + 4 * sp + 80} textAnchor="middle" fill={M.mor600} style={{ ...yaz(46, M.mor600), letterSpacing: 0 }}>{n}</text>
                  </g>
                )
              })}
            </svg>
          </Kart>
          <Satir top={1180} size={42}>
            Misafir cümlesi çizgileri, Fare cümlesi aralıkları verir. Sırayla dizince alttan yukarı dokuz nota çıkar: <span style={{ color: M.mor600 }}>mor</span> olanlar çizgide, <span style={{ color: M.amberYazi }}>turuncular</span> aralıkta.
          </Satir>
          <svg width={w} height={300} style={{ position: "absolute", left: 100, top: 1410, overflow: "visible" }}>
            {[...Array(5)].map((_, i) => <rect key={i} x="0" y={y0 + i * sp - 2.5} width={w} height="5" rx="2.5" fill={M.text} opacity=".8" />)}
            <Glif ad="gClef" x={14} y={y0 + 3 * sp} sp={sp} fill={M.text} />
            {dizi.map((n, i) => {
              const nx = 170 + i * dx, ny = y0 + (4 - i / 2) * sp, c = i % 2 ? M.amberYazi : M.mor600
              return (
                <g key={i}>
                  <Glif ad="noteheadWhole" x={nx} y={ny} sp={sp} fill={c} />
                  <text x={nx + sp * 0.84} y={y0 + 4 * sp + 76} textAnchor="middle" fill={c} style={{ ...yaz(34, c), letterSpacing: 0 }}>{n}</text>
                </g>
              )
            })}
          </svg>
        </>
      )
    },
    ({ yer }) => (
      <>
        <Ust etiket="KOLAY HATIRLA" />
        <Baslik top={380} size={104}>
          İki cümle,
          <br />
          <span style={{ color: M.mor400 }}>dokuz nota.</span>
        </Baslik>
        <Satir top={640} size={44}>
          İki cümle de Öğren bölümündeki Kolay hatırla kartında. Dinle düğmesine dokunursan notaları sırayla duyarsın, klavyedeki yerleri de renkli görünür.
        </Satir>
        <Telefon ekran="kolay-hatirla" w={430} x={50} y={940} don={-3} />
        <Magaza x={555} y={1140} takip={false} />
        {yer && <div style={{ position: "absolute", left: 555, right: 60, top: 1340, height: 220, borderRadius: 32, border: `5px dashed ${M.mor400}`, display: "flex", alignItems: "center", justifyContent: "center", textAlign: "center", padding: 20, ...mono(26) }}>BAĞLANTI ÇIKARTMASI</div>}
      </>
    ),
  ],
  /** 30 Aralık, öğretici (öne çıkan: Öğretmen): Öğretmen kodu nedir, nasıl girilir? Metinler uygulamadan (Profil kartı,
   *  "Öğretmeninden kod mu geldi?", "Kodu yapıştır", "Öğretmeninin seçtiği konular", "Kodu kaldır"). Kod uzunluğu
   *  yazılmaz: App Store'daki 2045'te 6, sonraki derlemelerde 7 karakter */
  kod: [
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 1" />
        <Baslik top={380} size={112}>
          Öğretmenin varsa
          <br />
          <span style={{ color: M.mor400 }}>onunla birlikte</span>
          <br />
          çalışabilirsin.
        </Baslik>
        <Satir top={790} size={46}>
          Öğretmenin ne çalışacağını seçer ve sana bir kod gönderir. Kodu girince Solfado onun seçtikleriyle kurulur.
        </Satir>
        <Solfie x={330} y={1080} boy={420} poz="wave" />
        <Satir top={1560} size={40}>
          Nasıl girileceği sonraki karelerde, adım adım.
        </Satir>
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 1" />
        <Baslik top={380} size={104}>
          Önce
          <br />
          <span style={{ color: M.mor400 }}>Profil'e git.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Alttaki Profil sekmesine, sonra Öğretmen kodu kartına dokun.
        </Satir>
        <Kesit ekran="ogretmen-profil" top={880} />
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 1" />
        <Baslik top={380} size={104}>
          Kodu yapıştır,
          <br />
          <span style={{ color: M.mor400 }}>Uygula'ya dokun.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Mesajdaki kodu kopyaladıysan Kodu yapıştır düğmesi onu kutuya yazar. Elle de yazabilirsin; tire kendiliğinden gelir.
        </Satir>
        <Kesit ekran="ogretmen-gir" top={960} />
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 1" />
        <Baslik top={380} size={104}>
          Kod altı ayarı
          <br />
          <span style={{ color: M.mor400 }}>birlikte kurar.</span>
        </Baslik>
        <div style={{ position: "absolute", left: 72, right: 72, top: 640 }}>
          {[
            ["Konular", "Hangi konulardan soru geleceği."],
            ["Anahtar", "Sol, Fa ya da ikisi de."],
            ["Seviye", "Değişirse seviye ilerlemen baştan başlar."],
            ["Notalar", "Çalışacağın notalar."],
            ["Günlük hedef", "Günde kaç soru çözeceğin."],
            ["Nota adları", "Klavye tuşlarında görünür ya da gizli."],
          ].map(([b, t], i) => (
            <div key={i} style={{ display: "flex", gap: 24, alignItems: "baseline", marginBottom: 16 }}>
              <div style={{ width: 300, flexShrink: 0, ...yaz(44, M.mor600, { letterSpacing: "-0.01em" }) }}>{b}</div>
              <div style={{ ...govde(40) }}>{t}</div>
            </div>
          ))}
        </div>
        <Kesit ekran="ogretmen-ozet" top={1150} x={170} w={740} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ÖĞRETMEN · 1" />
        <Baslik top={380} size={104}>
          Konuların
          <br />
          <span style={{ color: M.mor400 }}>ana sayfanda.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Öğretmeninin seçtiği konular ana sayfada ayrı bir başlıkla çıkar; günlük karışık tur da bu konulardan gelir. Kodu istediğin zaman Profil'den kaldırabilirsin.
        </Satir>
        <Kesit ekran="ogretmen-uygulandi" top={900} />
        <Magaza y={1460} takip={false} />
        <Yer top={1600} h={130} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 2 Ocak, öğretici (öne çıkan: Öğretmen): Öğretmenler kodu nasıl hazırlar? Metinler uygulamadan (TeacherScreen:
   *  "Öğretmensen: öğrencine kod hazırla", "Kodu gönder"). 1. karedeki kod ekran görüntüsündeki seçimlerin gerçek kodu.
   *  Nota listeleri gösterilmez: App Store'daki 2045'te tek liste, sonraki derlemelerde anahtara göre ayrı */
  hazirla: [
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 2" />
        <Baslik top={380} size={118}>
          Öğretmensen
          <br />
          ödevi <span style={{ color: M.mor400 }}>tek kodla</span>
          <br />
          gönder.
        </Baslik>
        <Satir top={800} size={46}>
          Öğrencinin ne çalışacağını sen seçersin. Öğrencin kodu girince Solfado senin seçtiklerinle kurulur.
        </Satir>
        <div style={{ position: "absolute", left: 72, right: 60, top: 1050, display: "flex", flexWrap: "wrap", gap: 20 }}>
          {["Tüm konular", "Orta seviye", "20 soru"].map((t) => (
            <div key={t} style={{ padding: "20px 38px", borderRadius: 40, background: M.mor600, ...yaz(46, "#FFFFFF", { letterSpacing: "-0.01em" }) }}>{t}</div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 0, right: 0, top: 1165, textAlign: "center", ...yaz(84, M.mor400) }}>↓</div>
        <div style={{ position: "absolute", left: 60, right: 60, top: 1290, height: 230, borderRadius: 52, background: M.hap, border: "5px dashed rgba(124,58,237,.45)", boxSizing: "border-box", display: "grid", placeItems: "center", ...mono(112, M.text), fontWeight: 800, letterSpacing: "0.08em" }}>XP9-UM5G</div>
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 2" />
        <Baslik top={380} size={104}>
          Profil'de
          <br />
          <span style={{ color: M.mor400 }}>bu karta dokun.</span>
        </Baslik>
        <Kesit ekran="ogretmen-profil" top={660} />
        <Satir top={950} size={44}>
          Açılan sayfada şu bölüme in:
        </Satir>
        <Kesit ekran="ogretmen-hazirla" top={1040} />
        <Satir top={1370} size={40}>
          Bu bölümü görmüyorsan sayfanın altındaki "Öğretmen misin? Öğrencin için kod hazırla" yazısına dokun.
        </Satir>
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 2" />
        <Baslik top={380} size={104}>
          Ne çalışacağını
          <br />
          <span style={{ color: M.mor400 }}>sen seç.</span>
        </Baslik>
        <Satir top={630} size={42}>
          Seçtiğin konular öğrencinin ana sayfasında en üstte çıkar. Aşağı inince notaları da seçersin.
        </Satir>
        <Kesit ekran="ogretmen-secim" top={800} x={110} w={860} />
      </>
    ),
    () => (
      <>
        <Ust etiket="ÖĞRETMEN · 2" />
        <Baslik top={380} size={104}>
          Kod hazır,
          <br />
          <span style={{ color: M.mor400 }}>göndermen yeterli.</span>
        </Baslik>
        <Satir top={630} size={42}>
          Kodu gönder'e dokun, WhatsApp ya da mesajı seç. Mesajda kodun altında seçimlerin de yazar; öğrencin neyi çalışacağını görür.
        </Satir>
        <Kesit ekran="ogretmen-gonder" top={850} x={110} w={860} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="ÖĞRETMEN · 2" />
        <Baslik top={380} size={104}>
          Her öğrenciye
          <br />
          <span style={{ color: M.mor400 }}>ayrı kod.</span>
        </Baslik>
        <Satir top={630} size={44}>Başlamak için üç örnek:</Satir>
        <div style={{ position: "absolute", left: 60, right: 60, top: 720, display: "flex", flexDirection: "column", gap: 24 }}>
          {[
            ["Yeni başlayan", "Başlangıç, Sol anahtarı, Do Re Mi, 10 soru, nota adları görünür."],
            ["Fa anahtarına geçen", "Konu Fa anahtarı, Do – Sol arası notalar, 20 soru."],
            ["Ritimde zorlanan", "Konu Ritim, bulunduğu seviye, 10 soru."],
          ].map(([b, t]) => (
            <div key={b} style={{ padding: "30px 44px", borderRadius: 44, background: M.hap, boxShadow: "0 20px 50px rgba(46,16,101,.08), 0 0 0 2px rgba(124,58,237,.14)" }}>
              <div style={yaz(50, M.mor600, { letterSpacing: "-0.02em" })}>{b}</div>
              <div style={{ marginTop: 8, ...govde(38) }}>{t}</div>
            </div>
          ))}
        </div>
        <Magaza y={1420} takip={false} />
        <Yer top={1595} h={130} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 26 Aralık, öğretici (öne çıkan: İlerleme): İlerleme ekranı nasıl okunur? Başlıklar ProgressContent'ten (Bu hafta /
   *  Bu ay / Tümü, Doğruluk, Süre · Tur · Soru, Serin, Konular ve "Çalış"). Kesitler uygulamanın ekran görüntüsünden;
   *  Ceren'in isteğiyle (26 Aralık) konular, zorlandığın notalar ve son turlar da burada (ogr-10 bununla birleşti) */
  ilerleme: [
    () => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          İlerleme ekranı
          <br />
          <span style={{ color: M.mor400 }}>nasıl okunur?</span>
        </Baslik>
        <Satir top={640} size={44}>
          Alttaki İlerleme sekmesinde ne kadar çalıştığını ve hangi konuda ne durumda olduğunu görürsün.
        </Satir>
        <Telefon ekran="ilerleme" w={520} x={280} y={920} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          Doğruluğun
          <br />
          <span style={{ color: M.mor400 }}>tek bakışta.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Bu hafta, Bu ay ya da Tümü'nü seç. Halka doğru cevap oranını gösterir; altındaki kutularda süre, tur ve soru sayısı yazar.
        </Satir>
        <Kesit ekran="ilerleme-donem" top={980} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          Haftan
          <br />
          <span style={{ color: M.mor400 }}>Serin kartında.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Hedefini tamamladığın günler yeşil işaretlenir. Altında bu hafta kaç gün çalıştığın ve kaç soru çözdüğün yazar.
        </Satir>
        <Kesit ekran="ilerleme-seri" top={940} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          Bütün konular
          <br />
          <span style={{ color: M.mor400 }}>tek listede.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Her konunun doğruluğu ayrı yazar; Sol ve Fa anahtarında ek çizgilerdeki notalar da gösterilir. Çalış düğmesine dokunursan o konuda yeni bir tur başlar.
        </Satir>
        <Kesit ekran="ilerleme-konular" top={1000} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          Zorlandığın
          <br />
          <span style={{ color: M.mor400 }}>notalar.</span>
        </Baslik>
        <Satir top={640} size={44}>
          En çok yanıldığın notalar portede, doğruluk oranıyla görünür. Bu notaları çalış düğmesi yalnız onlardan bir tur hazırlar.
        </Satir>
        <Kesit ekran="ilerleme-zor" top={920} x={120} w={840} />
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="İLERLEME · 1" />
        <Baslik top={380} size={104}>
          Son turlarını
          <br />
          <span style={{ color: M.mor400 }}>tekrar çöz.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Son turlar listesinde puanını ve süreni görürsün. Bir tura dokunursan aynı konuda yeni bir tur başlar.
        </Satir>
        <Kesit ekran="ilerleme-turlar" top={900} x={120} w={840} />
        <Magaza y={1440} takip={false} />
        <Yer top={1610} h={120} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
      </>
    ),
  ],
  /** 27 Aralık, öğretici (öne çıkan: İlerleme): XP ve ünvanlar. Rank.swift: 15 ünvan (Yeni Başlayan 0 … Efsane 22.000 XP),
   *  Progress: her doğru 10 XP; tur sonucu "Bu turda +20 XP. Ritim Tutan ünvanına 210 XP kaldı." (ResultContent) */
  xp: [
    () => (
      <>
        <Ust etiket="İLERLEME · 2" />
        <Baslik top={380} size={104}>
          XP ve ünvanlar
          <br />
          <span style={{ color: M.mor400 }}>nedir?</span>
        </Baslik>
        <Satir top={640} size={44}>
          Her doğru cevap sana XP kazandırır. Biriken XP'n ünvanını yükseltir; ünvanını Profil'de görürsün.
        </Satir>
        <Telefon ekran="profil" w={520} x={280} y={900} don={-3} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 2" />
        <Baslik top={380} size={104}>
          Her doğru
          <br />
          <span style={{ color: M.mor400 }}>10 XP.</span>
        </Baslik>
        <Satir top={640} size={44}>
          Tur bitince o turda kaç XP kazandığını ve bir sonraki ünvana kaç XP kaldığını görürsün.
        </Satir>
        <Kesit ekran="sonuc-xp" top={900} x={110} w={860} />
        <Kesit ekran="sonuc-unvan" top={1180} x={110} w={860} />
      </>
    ),
    () => (
      <>
        <Ust etiket="İLERLEME · 2" />
        <Baslik top={380} size={96}>
          15 ünvan, <span style={{ color: M.mor400 }}>Efsane'ye kadar.</span>
        </Baslik>
        <Kart top={640} h={1060}>
          {[
            ["Yeni Başlayan", "0"], ["Meraklı", "100"], ["Nota Avcısı", "300"], ["Çırak", "600"], ["Porte Gezgini", "1.000"],
            ["Ritim Tutan", "1.500"], ["Kulağı Açık", "2.200"], ["Kendinden Emin", "3.000"], ["Hızlı Okuyucu", "4.000"],
            ["Deşifreci", "5.500"], ["Solist", "7.500"], ["Maestro Adayı", "10.000"], ["Maestro", "13.000"], ["Virtüöz", "17.000"],
            ["Efsane", "22.000"],
          ].map(([ad, xp], i) => (
            <div key={ad} style={{ position: "absolute", left: 50, right: 50, top: 40 + i * 66, height: 60, display: "flex", alignItems: "center", gap: 24 }}>
              <div style={{ width: 52, height: 52, borderRadius: 26, background: i === 14 ? M.amber : "rgba(124,58,237,.12)", display: "grid", placeItems: "center", ...yaz(26, i === 14 ? M.text : M.mor600) }}>{i + 1}</div>
              <div style={{ flex: 1, ...yaz(38) }}>{ad}</div>
              <div style={{ ...mono(28, M.ikincil), letterSpacing: "0.04em" }}>{xp} XP</div>
            </div>
          ))}
        </Kart>
      </>
    ),
    ({ yer }) => (
      <>
        <Ust etiket="İLERLEME · 2" />
        <Baslik top={400} size={104}>
          Seviye başka,
          <br />
          <span style={{ color: M.mor400 }}>ünvan başka.</span>
        </Baslik>
        <Satir top={680} size={44}>
          Başlangıç, Orta ve İleri seviyeleri doğru cevap oranınla açılır. Ünvanın ise topladığın XP ile yükselir.
        </Satir>
        <Solfie x={360} y={900} boy={340} />
        <Magaza y={1300} takip={false} />
        <Yer top={1480} h={150} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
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
