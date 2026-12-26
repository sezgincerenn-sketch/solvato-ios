// "Neden piyano?" serisi (kaydırmalı gönderi, 1080×1350, açık tema, iki haftada bir): piyano çalmanın ve müzik
// öğrenmenin kazandırdıkları; sayı ve araştırma uydurmadan, sade cümlelerle. Kare başına bir kazanım ve küçük bir
// müzik çizimi. Sol üstte seri etiketi, sağ üstte @solfado.app; logo yalnız son karede. #1: 16 Aralık. 15 Aralık.
import React from "react"
import { M, yaz, mono, govde, Kabuk, Imza, Logo, Ad } from "./Lansman.jsx"
import { Magaza } from "./Ozet.jsx"
import { Glif } from "./Hafta.jsx"
import { Klavye } from "./Biliyor.jsx"

export const Ust = ({ sayfa }) => (
  <>
    <div style={{ position: "absolute", left: 72, top: 90, ...mono(28) }}>NEDEN PİYANO? · {sayfa}</div>
    <Imza top={90} />
  </>
)
export const Kart = ({ top = 760, h = 440, children }) => <div style={{ position: "absolute", left: 60, right: 60, top, height: h, borderRadius: 52, background: M.hap, boxShadow: "0 30px 70px rgba(46,16,101,.10), 0 0 0 2px rgba(124,58,237,.12)", overflow: "hidden" }}>{children}</div>

/** Kazanım karesi: büyük sıra numarası, başlık, cümle, altta çizim */
export const Kazanim = ({ no, sayfa, baslik, cumle, children }) => (
  <>
    <Ust sayfa={sayfa} />
    <div style={{ position: "absolute", left: 66, top: 170, ...yaz(150, M.mor400) }}>{String(no).padStart(2, "0")}</div>
    <div style={{ position: "absolute", left: 66, right: 66, top: 340, ...yaz(84) }}>{baslik}</div>
    <div style={{ position: "absolute", left: 72, right: 90, top: 540, ...govde(42) }}>{cumle}</div>
    {children}
  </>
)

/** Çift porte: üstte Sol, altta Fa anahtarı (iki el) */
const CiftPorte = () => {
  const sp = 30, w = 840
  const satir = (y0, ad, el) => (
    <g>
      {[...Array(5)].map((_, i) => <rect key={i} x="40" y={y0 + i * sp - 2} width={w} height="4" rx="2" fill={M.text} opacity=".8" />)}
      <Glif ad={ad} x={60} y={y0 + (ad === "gClef" ? 3 : 1) * sp} sp={sp} fill={M.text} />
      {[0, 1, 2, 3].map((i) => <Glif key={i} ad="noteheadBlack" x={260 + i * 150 + (el ? 0 : 75)} y={y0 + (el ? [3, 2, 1, 2][i] : [1, 2, 3, 1][i]) * sp} sp={sp} fill={el ? M.mor600 : M.amberYazi} />)}
    </g>
  )
  return (
    <svg width="960" height="440" style={{ position: "absolute", left: 0, top: 0 }}>
      {satir(70, "gClef", true)}
      {satir(260, "fClef", false)}
      <rect x="40" y="68" width="5" height={190 + 4 * sp} fill={M.text} opacity=".8" />
    </svg>
  )
}

const KARELER = [
  () => (
    <>
      <Ust sayfa="#1" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 220, ...yaz(130) }}>
        Piyano yalnız
        <br />
        müzik <span style={{ color: M.mor400 }}>öğretmez.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 560, ...govde(48) }}>Çalmayı öğrenirken beş şey kazanırsın.</div>
      <div style={{ position: "absolute", left: 60, right: 60, top: 690 }}>
        {["Koordinasyon", "Dikkat", "Dinlemek", "Adım adım çalışmak", "Kendini ifade etmek"].map((t, i) => (
          <div key={t} style={{ display: "flex", alignItems: "baseline", gap: 36, padding: "22px 12px", borderTop: i ? "2px solid rgba(124,58,237,.14)" : "none" }}>
            <span style={{ width: 86, ...yaz(56, M.mor400) }}>{String(i + 1).padStart(2, "0")}</span>
            <span style={{ ...yaz(52) }}>{t}</span>
          </div>
        ))}
      </div>
      <div style={{ position: "absolute", right: 72, top: 1230, ...mono(28) }}>KAYDIR →</div>
    </>
  ),
  () => (
    <Kazanim no={1} sayfa="2/7" baslik="Koordinasyonu geliştirir." cumle="Sağ el Sol anahtarını, sol el Fa anahtarını okur. İki el aynı anda farklı şeyler çalarken birlikte çalışmayı öğrenir.">
      <Kart>
        <CiftPorte />
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={2} sayfa="3/7" baslik="Dikkatini toplar." cumle="Çalarken aynı anda notayı okur, tuşu bulur ve vuruşu sayarsın. Aklın başka bir yere gitmez.">
      <Kart>
        <div style={{ position: "absolute", left: 0, right: 0, top: 120, display: "flex", justifyContent: "center", gap: 70 }}>
          {[1, 2, 3, 4].map((n) => (
            <div key={n} style={{ textAlign: "center" }}>
              <div style={{ width: 110, height: 110, borderRadius: 55, background: n === 3 ? M.amber : "rgba(124,58,237,.16)", margin: "0 auto" }} />
              <div style={{ marginTop: 30, ...yaz(64, n === 3 ? M.amberYazi : M.ikincil) }}>{n}</div>
            </div>
          ))}
        </div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={3} sayfa="4/7" baslik="Dinlemeyi öğretir." cumle="Doğru tuşa bastığını önce kulağın söyler. Zamanla yan yana iki tuşun farkını bile duyarsın.">
      <Klavye x={70} y={800} w={940} h={400} vurgu={{ Do: { renk: M.amber }, "Do+": { renk: "#C4B5FD" } }} />
    </Kazanim>
  ),
  () => (
    <Kazanim no={4} sayfa="5/7" baslik="Adım adım çalışırsın." cumle="Bir parça ölçü ölçü öğrenilir. Böylece büyük bir işi küçük parçalara bölmeyi ve her gün biraz ilerlemeyi öğrenirsin.">
      <Kart>
        <div style={{ position: "absolute", left: 70, right: 70, top: 150, display: "flex", gap: 24 }}>
          {[1, 2, 3, 4, 5, 6].map((n) => (
            <div key={n} style={{ flex: 1, height: 150, borderRadius: 26, background: n <= 4 ? M.mor600 : "rgba(124,58,237,.14)", display: "grid", placeItems: "center", ...yaz(48, n <= 4 ? "#FFFFFF" : M.ikincil) }}>
              {n}
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 70, top: 340, ...mono(28) }}>ÖLÇÜ 4 / 6</div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <Kazanim no={5} sayfa="6/7" baslik="Kendini ifade edersin." cumle="Aynı notaları herkes başka türlü çalar: kimi yavaş ve yumuşak, kimi hızlı ve güçlü. Müzikte söz sende.">
      <Kart>
        <svg width="960" height="440" style={{ position: "absolute", left: 0, top: 0 }}>
          <Glif ad="dynamicPiano" x={130} y={270} sp={70} fill={M.mor400} />
          <Glif ad="dynamicMezzo" x={380} y={270} sp={70} fill={M.mor600} />
          <Glif ad="dynamicForte" x={510} y={270} sp={70} fill={M.mor600} />
          <Glif ad="dynamicForte" x={730} y={270} sp={70} fill={M.text} />
        </svg>
        <div style={{ position: "absolute", left: 0, right: 0, top: 330, display: "flex", justifyContent: "space-around", padding: "0 60px", ...mono(26) }}>
          <span>YUMUŞAK</span>
          <span>ORTA</span>
          <span>GÜÇLÜ</span>
        </div>
      </Kart>
    </Kazanim>
  ),
  () => (
    <>
      <Ust sayfa="7/7" />
      <div style={{ position: "absolute", left: 66, right: 66, top: 220, ...yaz(124) }}>
        Hepsi nota
        <br />
        <span style={{ color: M.mor400 }}>okumakla başlar.</span>
      </div>
      <div style={{ position: "absolute", left: 72, right: 90, top: 560, ...govde(46) }}>Solfado ile her gün birkaç dakika nota okuma, ritim ve kulak pratiği yapabilirsin. Öğretmeninle birlikte de çalışabilirsin.</div>
      <Logo x={70} y={880} boy={110} />
      <Ad x={196} y={888} size={92} />
      <Magaza y={1060} takip={false} />
    </>
  ),
]
export const PIYANO_KARE = KARELER.length
export const Piyano = ({ no = 1 }) => {
  const Kare = KARELER[no - 1]
  return (
    <Kabuk>
      <Kare />
    </Kabuk>
  )
}
