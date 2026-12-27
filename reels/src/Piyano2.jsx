// "Neden piyano? #2" (kaydırmalı gönderi, 1080×1350, 27 Aralık): günde birkaç dakika neden yeter? Ceren'in isteğiyle
// derin anlatım: unutma eğrisi (Ebbinghaus, 1885), aralıklı tekrar, hareketlerin uykuda pekişmesi, yorgunken hatalı
// tekrar, örnek 10 dakika, alışkanlık ve öğretmenle haftalık rapor. Eğriler şemadır, sayı ve ölçek yok. Kapak iki
// satırlık hafta çizimi (#1'in numaralı listesine ve Diyez'in klavyesine benzemesin).
import React from "react"
import { M, yaz, mono, govde, Kabuk, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Ust, Kart } from "./Piyano.jsx"

/** Kazanım karesi (#2): başlık iki satıra taşabilir, cümle altından akar; çizim sabit yerde */
const Kazanim = ({ no, sayfa, baslik, cumle, children }) => (
  <>
    <Ust sayfa={sayfa} />
    <div style={{ position: "absolute", left: 66, top: 160, ...yaz(130, M.mor400) }}>{String(no).padStart(2, "0")}</div>
    <div style={{ position: "absolute", left: 66, right: 66, top: 320, display: "flex", flexDirection: "column", gap: 26 }}>
      <div style={{ ...yaz(74) }}>{baslik}</div>
      <div style={{ ...govde(37), paddingLeft: 6, paddingRight: 20 }}>{cumle}</div>
    </div>
    {children}
  </>
)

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

/** Hatırlama eğrisi şeması (sayısız): `tekrar` true ise her gün tekrar edilir ve her tekrardan sonra unutma yavaşlar */
const egri = (tekrar, w, h) => {
  const nokta = []
  for (let k = 0; k <= 280; k++) {
    const t = (k / 280) * 7
    let r
    if (!tekrar) r = Math.exp(-t / 0.9)
    else {
      const g = Math.min(6, Math.floor(t))
      r = Math.exp(-(t - g) / (0.9 * Math.pow(2.2, g)))
    }
    nokta.push([(t / 7) * w, h - (0.08 + 0.86 * r) * h])
  }
  return nokta.map(([x, y], k) => (k ? "L" : "M") + x.toFixed(1) + " " + y.toFixed(1)).join(" ")
}
const Egri = ({ top, ikisi }) => {
  const w = 900, h = 330
  return (
    <div style={{ position: "absolute", left: 90, top, width: w, height: h + 70 }}>
      <svg width={w} height={h} style={{ position: "absolute", left: 0, top: 0, overflow: "visible" }}>
        <rect x="0" y={h} width={w} height="3" fill={M.text} opacity=".25" />
        <rect x="0" y="0" width="3" height={h} fill={M.text} opacity=".25" />
        <path d={egri(false, w, h)} fill="none" stroke={ikisi ? "#C4B5FD" : M.mor600} strokeWidth="9" strokeLinecap="round" />
        {ikisi && <path d={egri(true, w, h)} fill="none" stroke={M.amber} strokeWidth="9" strokeLinejoin="round" strokeLinecap="round" />}
      </svg>
      <div style={{ position: "absolute", left: -6, top: -50, ...mono(24, M.ikincil) }}>AKILDA KALAN</div>
      {GUN.map((g, i) => (
        <div key={g} style={{ position: "absolute", left: (i / 7) * w - 10, top: h + 14, ...govde(26, M.ikincil) }}>{g}</div>
      ))}
      {ikisi && (
        <>
          <div style={{ position: "absolute", right: 0, top: -50, ...mono(24, M.amberYazi) }}>HER GÜN TEKRAR</div>
          <div style={{ position: "absolute", right: 0, top: h - 70, ...mono(24, M.mor400) }}>TEK SEFER</div>
        </>
      )}
    </div>
  )
}

/** Hilal (uyku karesi) */
const Ay = ({ dolu, boy = 84 }) => (
  <svg width={boy} height={boy} viewBox="0 0 100 100">
    <defs>
      <mask id={"ay" + (dolu ? 1 : 0)}>
        <rect width="100" height="100" fill="white" />
        <circle cx="66" cy="38" r="38" fill="black" />
      </mask>
    </defs>
    <circle cx="50" cy="50" r="42" fill={dolu ? M.mor600 : "rgba(124,58,237,.14)"} mask={`url(#ay${dolu ? 1 : 0})`} />
  </svg>
)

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
    <Kazanim no={1} sayfa="2/9" baslik="Unutmak en çok ilk günlerde olur." cumle="Psikolog Hermann Ebbinghaus 1885'te bunu kendi üzerinde deneyerek gösterdi: yeni öğrenilen bir şeyin çoğu ilk bir iki günde unutulur. Haftada bir çalışınca dersin büyük kısmı bir sonraki çalışmaya kadar silinir.">
      <Egri top={800} />
    </Kazanim>
  ),
  () => (
    <Kazanim no={2} sayfa="3/9" baslik="Her tekrar unutmayı yavaşlatır." cumle="Aynı şeyi ertesi gün yeniden görünce hatırlamak kolaylaşır ve sonraki unutma daha yavaş olur. Buna aralıklı tekrar denir. Her gün birkaç dakika, bu tekrarı kendiliğinden yapar.">
      <Egri top={800} ikisi />
    </Kazanim>
  ),
  () => (
    <Kazanim no={3} sayfa="4/9" baslik="Parmakların uykuda da öğrenir." cumle="Araştırmalar, yeni çalışılan parmak hareketlerinin uykuda pekiştiğini gösteriyor. Haftada bir çalışan bir gece bu fırsatı yakalar; her gün biraz çalışan her gece yakalar.">
      <Kart top={760} h={400}>
        {[["HAFTADA BİR", [0, 0, 0, 0, 0, 0, 1]], ["HER GÜN", [1, 1, 1, 1, 1, 1, 1]]].map(([ad, dizi], r) => (
          <div key={ad} style={{ position: "absolute", left: 50, right: 50, top: 40 + r * 170 }}>
            <div style={{ ...mono(24, M.ikincil) }}>{ad}</div>
            <div style={{ marginTop: 14, display: "flex", justifyContent: "space-between" }}>
              {dizi.map((d, i) => (
                <Ay key={i} dolu={d} />
              ))}
            </div>
          </div>
        ))}
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={4} sayfa="5/9" baslik="Kısa çalışmada dikkat taze kalır." cumle="Yorulunca hata artar. Aynı hatayı tekrar tekrar çalmak da parmaklara yanlışı öğretir. Dikkatin dağılmadan bitirdiğin kısa bir çalışma, uzun ve yorgun bir çalışmadan daha çok işe yarar.">
      <Kart top={760} h={380}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 60, display: "flex", gap: 14, alignItems: "flex-end", height: 230 }}>
          {[1, 1, 1, 1, 0.92, 0.82, 0.7, 0.58, 0.46, 0.36].map((v, i) => (
            <div key={i} style={{ flex: 1, height: v * 230, borderRadius: 16, background: i < 4 ? M.amber : "rgba(124,58,237,.22)" }} />
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, top: 315, ...mono(24, M.amberYazi) }}>DİKKAT TAZE</div>
        <div style={{ position: "absolute", right: 50, top: 315, ...mono(24, M.mor400) }}>YORGUNLUK</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={5} sayfa="6/9" baslik="Örnek bir 10 dakika." cumle="Her gün aynı sırayla çalışırsan ne yapacağını düşünmekle vakit kaybetmezsin. Sırayı öğretmeninle birlikte belirleyebilirsin.">
      <div style={{ position: "absolute", left: 60, right: 60, top: 640 }}>
        {[
          ["2 dk", "Isınma", "Bildiğin bir gamı ya da alıştırmayı yavaşça çal."],
          ["3 dk", "Nota ve ritim", "Solfado'da bir tur çöz: nota okuma, ritim, kulak."],
          ["5 dk", "Parça", "Ödevindeki parçanın en zor iki ölçüsünü çalış."],
        ].map(([sure, ad, alt], i) => (
          <div key={ad} style={{ display: "flex", gap: 34, alignItems: "flex-start", padding: "24px 10px", borderTop: i ? "2px solid rgba(124,58,237,.14)" : "none" }}>
            <div style={{ width: 150, ...yaz(60, M.mor600) }}>{sure}</div>
            <div style={{ flex: 1 }}>
              <div style={{ ...yaz(50) }}>{ad}</div>
              <div style={{ marginTop: 8, ...govde(36) }}>{alt}</div>
            </div>
          </div>
        ))}
        <div style={{ marginTop: 28, padding: "24px 34px", borderRadius: 28, background: "rgba(251,191,36,.16)", ...yaz(36, M.amberYazi) }}>Bu planı kaydet, çalışmaya otururken aç.</div>
      </div>
    </Kazanim>
  ),
  () => (
    <Kazanim no={6} sayfa="7/9" baslik="Alışkanlığı kolaylaştır." cumle="Çalışmayı her gün yaptığın bir şeye bağla: okuldan dönünce ya da akşam yemeğinden önce. Hedefi küçük tut; bir gün kaçırırsan ertesi gün kaldığın yerden devam et.">
      <Kart top={760} h={340}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 70, display: "flex", justifyContent: "space-between" }}>
          {GUN.map((g, i) => (
            <div key={g} style={{ textAlign: "center" }}>
              <div style={{ width: 96, height: 96, borderRadius: 48, background: i === 3 ? "rgba(124,58,237,.12)" : M.amber, display: "grid", placeItems: "center", ...yaz(44, M.text) }}>{i === 3 ? "" : "✓"}</div>
              <div style={{ marginTop: 18, ...govde(30, M.ikincil) }}>{g}</div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, top: 250, ...mono(24) }}>BİR GÜN KAÇTI, ERTESİ GÜN DEVAM</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={7} sayfa="8/9" baslik="Öğretmeninle haftayı birlikte görün." cumle="Her gün biraz çalıştıysan derste yeni konuya geçebilirsiniz; ders geçen haftayı hatırlamakla geçmez. Solfado'daki haftalık raporu Profil'den öğretmenine gönderebilirsin.">
      <Kart top={760} h={340}>
        <div style={{ position: "absolute", left: 50, right: 50, top: 70, display: "flex", justifyContent: "space-between" }}>
          {GUN.map((g, i) => (
            <div key={g} style={{ textAlign: "center" }}>
              <div style={{ width: 96, height: 96, borderRadius: 30, background: i === 5 ? M.mor600 : "rgba(124,58,237,.16)", display: "grid", placeItems: "center", ...yaz(28, i === 5 ? "#FFFFFF" : M.mor600) }}>{i === 5 ? "DERS" : ""}</div>
              <div style={{ marginTop: 18, ...govde(30, M.ikincil) }}>{g}</div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 50, top: 250, ...mono(24) }}>ARADAKİ GÜNLERDE BİRKAÇ DAKİKA</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <>
      <Ust sayfa="9/9" />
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
