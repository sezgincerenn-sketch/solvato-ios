// App Store lansmanı: "Kaçını bilirsin?" fikriyle üç paylaşım. Hikâye (2 kare, 1080×1920; Instagram test ve bağlantı
// çıkartması üstüne eklenir), kaydırmalı gönderi (8 kare, 1080×1350) ve Reels (22 sn, 120 BPM). Sorular, şıklar ve
// açıklamalar uygulamanın soru bankasından (soru-bankasi.json) ve Kulak oyunundan birebir alınır; uydurma arayüz yok.
// Marka: açık tema, mor palet, amber tek vurgu, Outfit + JetBrains Mono. Solfie yalnız kapanışta. Storyboard: 3 Aralık.
import React from "react"
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion"
import { logoMark, solfie } from "../../scripts/reels/marka.mjs"
import { TEMA, fonts, yay, nabiz, Glif, VURUS } from "./Hafta.jsx"

const M = TEMA.acik
const cl = { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
const yaz = (size, renk = M.text, extra = {}) => ({ fontFamily: "Outfit", fontWeight: 800, fontSize: size, lineHeight: 0.98, letterSpacing: "-0.035em", color: renk, ...extra })
const mono = (size, renk = M.etiket) => ({ fontFamily: "Mono", fontWeight: 500, fontSize: size, letterSpacing: "0.16em", color: renk })
const govde = (size, renk = M.ikincil) => ({ fontFamily: "Outfit", fontWeight: 600, fontSize: size, lineHeight: 1.25, color: renk })

// MARK: Sorular (soru bankasındaki kimlikleriyle)

/** Kaydırmalı gönderinin beş sorusu */
export const KAYDIR = [
  { id: 5, kat: "SOL ANAHTARI", soru: "Bu nota hangi perdedir?", sik: ["Do", "Re", "Fa", "Sol"], cevap: "Do", not: "Sol anahtarında birinci ek çizgide. Orta Do olarak bilinir.", porte: { clef: "treble", noteY: 90, ledgers: [90] } },
  { id: 157, kat: "FA ANAHTARI", soru: "Bu nota hangisi?", sik: ["Do", "Re", "Mi", "Fa"], cevap: "Mi", not: "Fa anahtarında birinci ek çizgide (aşağıda).", porte: { clef: "bass", noteY: 90, ledgers: [90] } },
  { id: 346, kat: "RİTİM & ÖLÇÜ", soru: "4/4 ölçüde kaç sekizlik bir ölçüye sığar?", sik: ["4", "6", "8", "16"], cevap: "8", not: "4 vuruş × 2: her vuruşa iki sekizlik.", olcu: true },
  { id: 486, kat: "MÜZİK TERİMLERİ", soru: "'Rallentando' ne demektir?", sik: ["Hızlan", "Giderek yavaşla", "Sabit kal", "Duraksama"], cevap: "Giderek yavaşla", not: "Ritardando ile eş anlamlı; tempo giderek yavaşlar.", terim: "rall." },
  { id: 601, kat: "DİYEZ & BEMOL", soru: "Nota işaretine dikkat: bu nota hangisi?", sik: ["Do♯", "Re♯", "Sol♯", "Mi♭"], cevap: "Do♯", not: "Do'yu yarım ses yükseltir. Piyanoda siyah tuştur.", porte: { clef: "treble", noteY: 90, ledgers: [90], acc: "sharp" } },
]

/** Reels'in üç sorusu: Sol anahtarı (25), Ritim (319), Kulak (oyunun kendi soru metni) */
export const REELS = [
  { kat: "SOL ANAHTARI", soru: "Bu nota hangisi?", sik: ["Do", "Re", "Mi", "Fa"], cevap: "Mi", not: "Sol anahtarında Mi, birinci çizgide.", porte: { clef: "treble", noteY: 80, ledgers: [] } },
  { kat: "RİTİM & ÖLÇÜ", soru: "Kaç vuruş sürer?", sik: ["1 vuruş", "2 vuruş", "3 vuruş", "4 vuruş"], cevap: "2 vuruş", not: "İkilik 2 vuruş sürer; birliğin yarısıdır.", ikilik: true },
  { kat: "KULAK", soru: "Önce Do çalınıyor, sonra bir nota. İkinci nota hangisi?", sik: ["Re", "Mi", "Sol", "La"], cevap: "Sol", not: "Do'dan 4 basamak yukarıda (Do–Re–Mi–Fa–Sol).", kulak: true },
]

export const KATEGORILER = ["Sol Anahtarı", "Fa Anahtarı", "Diyez & Bemol", "Ritim & Ölçü", "Kulak", "Nota Yazımı", "Müzik Terimleri", "Akor"]

// MARK: Ortak parçalar

const Zemin = () => <AbsoluteFill style={{ background: `radial-gradient(120% 60% at 50% 0%, ${M.isik} 0%, ${M.bgDeep} 62%)` }} />

/** Porte: noteY uygulamadaki gibi (40 üst çizgi … 80 alt çizgi, 5 = yarım aralık). `ad` verilirse notanın yanında yazar. */
const Porte = ({ clef, noteY, ledgers = [], acc, x = 70, y = 0, w = 940, sp = 70, notaX = 600, renk = M.mor600, inis = 1, ad }) => {
  const Y = (n) => y + ((n - 40) / 10) * sp
  const ny = Y(noteY)
  const yukari = noteY > 60
  const hw = sp * 1.18
  return (
    <g>
      {[0, 1, 2, 3, 4].map((i) => <rect key={i} x={x} y={y + i * sp - 3} width={w} height="7" rx="3" fill={M.text} opacity=".85" />)}
      {clef === "treble" ? <Glif ad="gClef" x={x + 30} y={Y(70)} sp={sp} fill={M.text} /> : <Glif ad="fClef" x={x + 30} y={Y(50)} sp={sp} fill={M.text} />}
      <g transform={`translate(0 ${(1 - inis) * -300})`} opacity={Math.min(1, inis * 2)}>
        {ledgers.map((l) => <rect key={l} x={notaX - sp * 0.45} y={Y(l) - 3} width={hw + sp * 0.9} height="7" rx="3" fill={M.text} />)}
        {acc && <Glif ad={acc === "sharp" ? "accidentalSharp" : "accidentalFlat"} x={notaX - sp * 1.75} y={ny} sp={sp} fill={renk} />}
        <Glif ad="noteheadBlack" x={notaX} y={ny} sp={sp} fill={renk} />
        {yukari ? <rect x={notaX + hw - 10} y={ny - sp * 3.5} width="10" height={sp * 3.5} fill={renk} /> : <rect x={notaX} y={ny} width="10" height={sp * 3.5} fill={renk} />}
        {ad && <text x={notaX + hw + 40} y={ny + sp * 0.4} fill={M.amberYazi} stroke={M.bgDeep} strokeWidth="16" paintOrder="stroke" style={yaz(sp * 1.1, M.amberYazi)}>{ad}</text>}
      </g>
    </g>
  )
}

/** Sorunun görseli: porte, ölçü (4/4 = ? sekizlik), terim, ikilik ya da Kulak (Do, sonra ?) */
const Gorsel = ({ q, w, h, inis = 1, cevap = false, f = 0 }) => {
  const sp = 64
  const y = h / 2 - 2 * sp
  return (
    <svg width={w} height={h} style={{ display: "block", overflow: "visible" }}>
      {q.porte && <Porte {...q.porte} x={60} y={y} w={w - 120} sp={sp} notaX={w / 2 + 40} inis={inis} renk={cevap ? M.amberYazi : M.mor600} />}
      {q.olcu && (
        <g transform={`translate(${w / 2 - 330} ${h / 2})`}>
          <Glif ad="timeSig4" x={0} y={-sp * 1.5} sp={sp * 1.5} fill={M.text} />
          <Glif ad="timeSig4" x={0} y={sp * 1.5} sp={sp * 1.5} fill={M.text} />
          <text x={200} y={sp * 0.85} fill={M.text} style={yaz(sp * 2.4, M.text)}>= {cevap ? <tspan fill={M.amberYazi}>8</tspan> : "?"}</text>
          <g transform={`translate(${cevap ? 560 : 520} 0)`}>
            <Glif ad="noteheadBlack" x={0} y={sp * 1.6} sp={sp * 1.3} fill={M.mor600} />
            <rect x={sp * 1.3 * 1.18 - 11} y={sp * 1.6 - sp * 4.4} width="11" height={sp * 4.4} fill={M.mor600} />
            <Glif ad="flag8thUp" x={sp * 1.3 * 1.18 - 11} y={sp * 1.6 - sp * 4.4} sp={sp * 1.3} fill={M.mor600} />
          </g>
        </g>
      )}
      {q.terim && (
        <text x={w / 2} y={h / 2 + 50} textAnchor="middle" fill={M.mor600} style={{ ...yaz(230, M.mor600), fontStyle: "italic", fontWeight: 700 }}>
          {q.terim}
        </text>
      )}
      {q.ikilik && (
        <g transform={`translate(${w / 2 - sp * 1.4} ${h / 2 + sp * 1.6})`}>
          <Glif ad="noteheadHalf" x={0} y={0} sp={sp * 2} fill={cevap ? M.amberYazi : M.mor600} />
          <rect x={sp * 2 * 1.18 - 14} y={-sp * 7} width="14" height={sp * 7} fill={cevap ? M.amberYazi : M.mor600} />
        </g>
      )}
      {q.kulak && (
        <g transform={`translate(${w / 2} ${h / 2})`}>
          {[
            ["Do", -200, M.mor600, "#FFFFFF", interpolate(f, [4, 12], [0, 1], cl)],
            [cevap ? "Sol" : "?", 200, cevap ? M.amber : M.hap, cevap ? "#0F172A" : M.mor600, interpolate(f, [16, 24], [0, 1], cl)],
          ].map(([t, x, bg, fg, s]) => (
            <g key={x} transform={`translate(${x} 0) scale(${s * (1 + 0.06 * nabiz(f))})`}>
              <circle r="150" fill={bg} stroke={M.mor600} strokeWidth="8" />
              <text y="45" textAnchor="middle" fill={fg} style={yaz(130, fg)}>{t}</text>
            </g>
          ))}
        </g>
      )}
    </svg>
  )
}

/** 2×2 şıklar; cevap gösterilince doğru şık amber ve ✓, diğerleri soluk */
const Siklar = ({ q, top, left = 70, right = 70, gap = 28, h = 140, size = 58, cevap = false, gir = () => 1 }) => (
  <div style={{ position: "absolute", left, right, top, display: "grid", gridTemplateColumns: "1fr 1fr", gap }}>
    {q.sik.map((t, i) => {
      const dogru = cevap && t === q.cevap
      return (
        <div
          key={t}
          style={{
            height: h, borderRadius: 999, display: "flex", alignItems: "center", justifyContent: "center", transform: `scale(${gir(i)})`,
            background: dogru ? M.amber : M.hap, border: `5px solid ${dogru ? M.amber : M.mor600}`, opacity: cevap && !dogru ? 0.35 : 1,
            fontFamily: "Outfit", fontWeight: 700, fontSize: t.length > 10 ? size * 0.72 : size, color: dogru ? "#0F172A" : M.text, whiteSpace: "nowrap",
          }}
        >
          {t}
          {dogru ? " ✓" : ""}
        </div>
      )
    })}
  </div>
)

const Logo = ({ x, y, boy = 150, s = 1 }) => <div style={{ position: "absolute", left: x, top: y, transform: `scale(${s})`, transformOrigin: "left center" }} dangerouslySetInnerHTML={{ __html: logoMark(boy) }} />
const Solfie = ({ x, y, boy = 360, poz = "cheer", style }) => <div style={{ position: "absolute", left: x, top: y, ...style }} dangerouslySetInnerHTML={{ __html: solfie(boy, poz) }} />

/** Storyboard'da Instagram çıkartmalarının yerini gösteren kesik çizgili kutu (son çıktıda yok) */
const Yer = ({ top, h, yazi, goster }) =>
  goster ? (
    <div style={{ position: "absolute", left: 140, right: 140, top, height: h, borderRadius: 40, border: `5px dashed ${M.mor400}`, display: "flex", alignItems: "center", justifyContent: "center", textAlign: "center", padding: 30, ...mono(30, M.etiket), letterSpacing: "0.06em", lineHeight: 1.4 }}>
      {yazi}
    </div>
  ) : null

const Kabuk = ({ children }) => (
  <AbsoluteFill style={{ background: M.bgDeep }}>
    <style>{fonts}</style>
    <Zemin />
    {children}
  </AbsoluteFill>
)

// MARK: Hikâye (1080×1920, iki kare)

export const Hikaye = ({ no = 1, yer = true }) => {
  const q = { porte: { clef: "treble", noteY: 70, ledgers: [] } } // soru 49: Sol, ikinci çizgi
  return (
    <Kabuk>
      <div style={{ position: "absolute", left: 80, right: 80, top: 230, display: "flex", justifyContent: "space-between", ...mono(32) }}>
        <span>{no === 1 ? "SOLFADO · İLK SORU" : "CEVAP"}</span>
        <span>{no}/2</span>
      </div>
      {no === 1 ? (
        <>
          <div style={{ position: "absolute", left: 76, top: 330, ...yaz(150) }}>
            Bu nota
            <br />
            <span style={{ color: M.mor400 }}>hangisi?</span>
          </div>
          <div style={{ position: "absolute", left: 0, top: 680 }}>
            <Gorsel q={q} w={1080} h={420} />
          </div>
          <Yer top={1160} h={360} yazi={<>INSTAGRAM TEST ÇIKARTMASI<br />Do · Re · Mi · Sol (doğru: Sol)</>} goster={yer} />
          <div style={{ position: "absolute", left: 80, right: 80, top: 1580, ...govde(46) }}>Cevap bir sonraki hikâyede.</div>
        </>
      ) : (
        <>
          <div style={{ position: "absolute", left: 76, top: 330, ...yaz(150) }}>
            <span style={{ color: M.amberYazi }}>Sol.</span>
          </div>
          <div style={{ position: "absolute", left: 0, top: 520 }}>
            <svg width="1080" height="420" style={{ overflow: "visible" }}>
              <Porte clef="treble" noteY={70} x={60} y={82} w={960} sp={64} notaX={580} renk={M.amberYazi} ad="Sol" />
            </svg>
          </div>
          <div style={{ position: "absolute", left: 80, right: 80, top: 1000, ...govde(50) }}>
            Sol anahtarı adını bu çizgiden alır: sarmalı ikinci çizgiye, yani Sol'e sarılır.
          </div>
          <Logo x={80} y={1220} boy={120} />
          <div style={{ position: "absolute", left: 230, top: 1232, ...yaz(64) }}>
            Solf<span style={{ color: M.mor400 }}>ado</span>
          </div>
          <div style={{ position: "absolute", left: 230, top: 1300, ...govde(40, M.text) }}>Şimdi App Store'da</div>
          <Yer top={1450} h={170} yazi="BAĞLANTI ÇIKARTMASI (App Store)" goster={yer} />
        </>
      )}
    </Kabuk>
  )
}

// MARK: Kaydırmalı gönderi (1080×1350, sekiz kare)

const KaydirSoru = ({ q, i }) => (
  <>
    <div style={{ position: "absolute", left: 70, right: 70, top: 70, display: "flex", justifyContent: "space-between", ...mono(28) }}>
      <span>SORU {i + 1}/5</span>
      <span>{q.kat}</span>
    </div>
    <div style={{ position: "absolute", left: 66, right: 60, top: 140, ...yaz(q.soru.length > 26 ? 74 : 96) }}>{q.soru}</div>
    <div style={{ position: "absolute", left: 0, top: 400 }}>
      <Gorsel q={q} w={1080} h={420} />
    </div>
    <Siklar q={q} top={900} h={124} size={56} />
    <div style={{ position: "absolute", left: 70, right: 70, bottom: 60, display: "flex", justifyContent: "space-between", ...mono(24, M.ikincil) }}>
      <span>CEVAPLAR 7. SAYFADA</span>
      <span>→</span>
    </div>
  </>
)

export const Kaydir = ({ no = 1 }) => {
  let icerik
  if (no === 1) {
    icerik = (
      <>
        <svg width="1080" height="1350" style={{ position: "absolute", inset: 0 }}>
          <Glif ad="gClef" x={560} y={1040} sp={260} fill={M.isik} />
        </svg>
        <div style={{ position: "absolute", left: 70, top: 90, ...mono(30) }}>PİYANO ÖĞRENCİLERİ İÇİN</div>
        <div style={{ position: "absolute", left: 66, top: 330, ...yaz(170) }}>
          5 soru.
          <br />
          <span style={{ color: M.mor400 }}>Kaçını</span>
          <br />
          <span style={{ color: M.mor400 }}>bilirsin?</span>
        </div>
        <div style={{ position: "absolute", left: 70, top: 920, ...govde(46) }}>
          Nota, ritim, terim: uygulamadaki
          <br />
          sorulardan beşi.
        </div>
        <div style={{ position: "absolute", left: 70, bottom: 80, padding: "24px 44px", borderRadius: 999, background: M.mor600, ...yaz(48, "#FFFFFF", { letterSpacing: "-0.01em" }) }}>Kaydır →</div>
      </>
    )
  } else if (no <= 6) {
    icerik = <KaydirSoru q={KAYDIR[no - 2]} i={no - 2} />
  } else if (no === 7) {
    icerik = (
      <>
        <div style={{ position: "absolute", left: 70, top: 70, ...mono(28) }}>CEVAPLAR</div>
        <div style={{ position: "absolute", left: 70, right: 60, top: 150, display: "flex", flexDirection: "column", gap: 34 }}>
          {KAYDIR.map((q, i) => (
            <div key={q.id} style={{ display: "flex", gap: 28, alignItems: "flex-start" }}>
              <div style={{ ...mono(34, M.etiket), width: 40, paddingTop: 14 }}>{i + 1}</div>
              <div>
                <span style={{ display: "inline-block", padding: "8px 28px", borderRadius: 999, background: M.amber, ...yaz(46, "#0F172A", { letterSpacing: "-0.01em", fontWeight: 700 }) }}>{q.cevap}</span>
                <div style={{ ...govde(34), marginTop: 10 }}>{q.not}</div>
              </div>
            </div>
          ))}
        </div>
        <div style={{ position: "absolute", left: 70, right: 70, bottom: 70, ...yaz(64, M.text, { letterSpacing: "-0.02em" }) }}>
          Kaç tane bildin? <span style={{ color: M.mor400 }}>Yoruma yaz.</span>
        </div>
      </>
    )
  } else {
    icerik = (
      <>
        <Solfie x={640} y={90} boy={340} />
        <Logo x={70} y={420} boy={170} />
        <div style={{ position: "absolute", left: 66, top: 620, ...yaz(200) }}>
          Solf<span style={{ color: M.mor400 }}>ado</span>
        </div>
        <div style={{ position: "absolute", left: 72, top: 840, ...yaz(70, M.text, { letterSpacing: "-0.02em" }) }}>Şimdi App Store'da</div>
        <div style={{ position: "absolute", left: 72, right: 70, top: 950, ...govde(42) }}>
          Bunlar gibi 700'den fazla soru; Kulak, Ritmi Tut ve Akor oyunları. Öğretmeninin verdiği kodla pratik.
        </div>
        <div style={{ position: "absolute", left: 72, bottom: 70, ...mono(24, M.ikincil) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
      </>
    )
  }
  return <Kabuk>{icerik}</Kabuk>
}

// MARK: Reels (1080×1920, 22 sn)

export const KANCA = 4 * VURUS
export const SORU = 8 * VURUS
export const LANSMAN_SURE = KANCA + REELS.length * SORU + 2 * 8 * VURUS

const Kanca = () => {
  const f = useCurrentFrame()
  const a = yay(f, 2, 13)
  const b = yay(f, 17, 13)
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, top: 130, ...mono(34) }}>PİYANO ÇALIYORSAN</div>
      <div style={{ position: "absolute", left: 70, top: 640, ...yaz(200), transform: `translateY(${(1 - a) * 80}px)`, opacity: Math.min(1, a * 1.5) }}>3 soru.</div>
      <div style={{ position: "absolute", left: 70, top: 840, ...yaz(200, M.mor400), transform: `translateY(${(1 - b) * 80}px)`, opacity: Math.min(1, b * 1.5) }}>3 saniye.</div>
    </AbsoluteFill>
  )
}

/** Soru sahnesi: vuruş 0–1 soru gelir, 2–4 geri sayım (3, 2, 1), 5'te cevap ve açıklama */
const ReelsSoru = ({ q, i }) => {
  const f = useCurrentFrame()
  const cevap = f >= 5 * VURUS
  const sayi = 3 - Math.floor((f - 2 * VURUS) / VURUS)
  const sayac = f >= 2 * VURUS && !cevap
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, right: 80, top: 130, display: "flex", justifyContent: "space-between", ...mono(34) }}>
        <span>SORU {i + 1}/3</span>
        <span>{q.kat}</span>
      </div>
      <div style={{ position: "absolute", left: 76, right: 70, top: 220, ...yaz(q.soru.length > 20 ? 80 : 110), opacity: interpolate(f, [0, 6], [0, 1], cl) }}>{q.soru}</div>
      <div style={{ position: "absolute", left: 0, top: 560 }}>
        <Gorsel q={q} w={1080} h={480} inis={yay(f, 2, 9)} cevap={cevap} f={f} />
      </div>
      <Siklar q={q} top={1120} h={150} size={64} cevap={cevap} gir={(k) => yay(f, 6 + k * 3)} />
      {sayac && (
        <div style={{ position: "absolute", left: 0, right: 0, top: 1480, display: "flex", justifyContent: "center" }}>
          <div style={{ width: 240, height: 240, borderRadius: 999, background: M.amber, display: "flex", alignItems: "center", justifyContent: "center", transform: `scale(${0.85 + 0.25 * nabiz(f)})`, ...yaz(150, "#0F172A"), lineHeight: 1 }}>{sayi}</div>
        </div>
      )}
      {cevap && <div style={{ position: "absolute", left: 80, right: 70, top: 1500, ...govde(54, M.text), opacity: interpolate(f, [75, 83], [0, 1], cl) }}>{q.not}</div>}
    </AbsoluteFill>
  )
}

const Kategoriler = () => {
  const f = useCurrentFrame()
  return (
    <AbsoluteFill>
      <div style={{ position: "absolute", left: 80, top: 130, ...mono(34) }}>SOLFADO'DA</div>
      <div style={{ position: "absolute", left: 76, top: 240, ...yaz(130), opacity: interpolate(f, [0, 6], [0, 1], cl) }}>
        Hepsi
        <br />
        <span style={{ color: M.mor400 }}>bir arada.</span>
      </div>
      <div style={{ position: "absolute", left: 70, right: 70, top: 620, display: "flex", flexWrap: "wrap", gap: 26 }}>
        {KATEGORILER.map((k, i) => (
          <div key={k} style={{ padding: "24px 40px", borderRadius: 999, background: i === 7 ? M.amber : M.hap, border: `5px solid ${i === 7 ? M.amber : M.mor600}`, ...yaz(58, i === 7 ? "#0F172A" : M.text, { letterSpacing: "-0.01em", fontWeight: 700 }), transform: `scale(${yay(f, 6 + i * 7)})` }}>
            {k}
          </div>
        ))}
      </div>
      <div style={{ position: "absolute", left: 80, right: 70, top: 1460, ...govde(54), opacity: interpolate(f, [70, 80], [0, 1], cl) }}>
        Bunlar gibi 700'den fazla soru,
        <br />
        oyunlar ve günlük seri.
      </div>
    </AbsoluteFill>
  )
}

const ReelsKapanis = () => {
  const f = useCurrentFrame()
  const o = (a) => interpolate(f, [a, a + 8], [0, 1], cl)
  const zipla = f >= 15 ? -26 * nabiz(f) : 0
  return (
    <AbsoluteFill>
      <Solfie x={600} y={240} boy={400} style={{ transform: `translateY(${zipla}px) scale(${yay(f, 2)})`, transformOrigin: "center bottom" }} />
      <Logo x={70} y={700} boy={200} s={yay(f, 8)} />
      <div style={{ position: "absolute", left: 70, top: 930, ...yaz(230), opacity: o(12) }}>
        Solf<span style={{ color: M.mor400 }}>ado</span>
      </div>
      <div style={{ position: "absolute", left: 80, top: 1200, ...yaz(76, M.text, { letterSpacing: "-0.02em" }), opacity: o(24) }}>Şimdi App Store'da</div>
      <div style={{ position: "absolute", left: 80, top: 1310, ...mono(26, M.ikincil), opacity: o(34) }}>IPHONE VE IPAD · ÜCRETSİZ · REKLAMSIZ</div>
    </AbsoluteFill>
  )
}

export const LansmanReels = ({ ses = true }) => (
  <Kabuk>
    <Sequence durationInFrames={KANCA}>
      <Kanca />
    </Sequence>
    {REELS.map((q, i) => (
      <Sequence key={i} from={KANCA + i * SORU} durationInFrames={SORU}>
        <ReelsSoru q={q} i={i} />
      </Sequence>
    ))}
    <Sequence from={KANCA + REELS.length * SORU} durationInFrames={8 * VURUS}>
      <Kategoriler />
    </Sequence>
    <Sequence from={KANCA + REELS.length * SORU + 8 * VURUS}>
      <ReelsKapanis />
    </Sequence>
    {ses && <Audio src={staticFile("lansman/ses.wav")} />}
  </Kabuk>
)
