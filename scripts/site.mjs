// Herkese açık site (App Store'un istediği gizlilik ve destek adresleri): site/ayarlar.json + uygulamanın gizlilik
// metninden (ios-native/SolvatoCore/Sources/SolvatoCore/Resources/hukuk.json) `site/dist/` altına üç sayfa üretir:
// index.html, gizlilik/index.html, destek/index.html, hesap-silme/index.html. Gizlilik sayfası uygulamadaki Gizlilik ekranıyla aynı metni taşır
// (tek kaynak hukuk.json); geliştirici adı ve iletişim e-postası ayarlar.json'dan. Bağımlılığı yok (yalnız Node).
// Hesap silme sayfası (Google Play'in istediği uygulama dışı silme yolu; android.md "Hesap silme"): Google ya da Apple ile
// giriş, kimlik belgesi sunucunun POST /web/delete yoluna gider. Düğmeler ayarlar.json'daki googleWebClientId /
// appleServicesId doluysa görünür; ikisi de boşken sayfa yalnız uygulama içindeki yolu anlatır.
// GitHub Pages yayınlar (.github/workflows/site.yml; adres kökü SITE_BASE, ör. "/solvato-ios/"). Kullanım:
// node scripts/site.mjs  ya da  SITE_BASE=/solvato-ios/ node scripts/site.mjs
import { cpSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"

const root = join(dirname(fileURLToPath(import.meta.url)), "..")
const out = join(root, "site/dist")
// Sitenin adres kökü: kendi alan adında "/", GitHub Pages proje sayfasında "/solvato-ios/"
const base = (process.env.SITE_BASE || "/").replace(/\/?$/, "/")
const cfg = JSON.parse(readFileSync(join(root, "site/ayarlar.json"), "utf8"))
const eksik = ["gelistirici", "eposta"].filter((k) => !cfg[k])
if (eksik.length) console.warn(`Uyarı: site/ayarlar.json'da boş alan: ${eksik.join(", ")} (sayfada yer tutucu görünür)`)
const ad = cfg.gelistirici || "[GELİŞTİRİCİ ADI]"
const eposta = cfg.eposta || "[E-POSTA ADRESİ]"

// Gizlilik metni uygulamanın kendi dosyasından (Ayarlar › Gizlilik ekranı da bunu gösterir)
const PRIVACY = JSON.parse(
  readFileSync(join(root, "ios-native/SolvatoCore/Sources/SolvatoCore/Resources/hukuk.json"), "utf8"),
).privacy

const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
const mail = `<a href="mailto:${esc(eposta)}">${esc(eposta)}</a>`

// Outfit (uygulamanın yazı tipi): uygulamanın kendi TTF dosyaları
const WEIGHTS = [
  [400, "Regular"],
  [700, "Bold"],
  [800, "ExtraBold"],
]
const fonts = WEIGHTS.map(
  ([w]) =>
    `@font-face{font-family:Outfit;font-weight:${w};font-display:swap;src:url(${base}fonts/outfit-${w}.ttf) format("truetype")}`,
).join("\n")

// Uygulamanın renkleri (SolvatoCore Tokens.swift): koyu tema, sistem açıksa açık tema
const css = `
${fonts}
:root{--bg:#0f172a;--surface:#1e293b;--border:rgba(255,255,255,.08);--text:#f1f5f9;--muted:#94a3b8;--accent:#a78bfa}
@media (prefers-color-scheme: light){:root{--bg:#f8fafc;--surface:#fff;--border:rgba(15,23,42,.14);--text:#0f172a;--muted:#475569;--accent:#6d28d9}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font-family:Outfit,system-ui,-apple-system,sans-serif;line-height:1.6}
main{max-width:680px;margin:0 auto;padding:40px 16px 64px}
.logo{font-size:32px;font-weight:800;letter-spacing:-.02em;text-decoration:none;color:var(--text)}
.logo span{color:#8b5cf6}
h1{font-size:24px;line-height:1.3;margin:28px 0 4px}
h2{font-size:18px;margin:28px 0 8px}
h3{font-size:16px;margin:18px 0 4px}
p{margin:0 0 10px;color:var(--text)}
.muted{color:var(--muted);font-size:14px}
a{color:var(--accent)}
.card{background:var(--surface);border:1px solid var(--border);border-radius:20px;padding:20px;margin-top:20px}
nav{display:flex;gap:16px;margin-top:40px;font-size:14px}
button{font:inherit;font-weight:700;border-radius:999px;padding:12px 20px;border:0;cursor:pointer}
.danger{background:#ef4444;color:#fff}
.ghost{background:transparent;color:var(--muted);border:1px solid var(--border)}
.apple{background:var(--text);color:var(--bg);min-width:240px}
.row{display:flex;flex-wrap:wrap;gap:12px;align-items:center;margin-top:12px}
.hidden{display:none}
.ok{color:#22c55e}.err{color:#ef4444}
`
const page = (title, body, head = "") => `<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title><meta name="robots" content="index,follow"><style>${css}</style>${head}</head>
<body><main><a class="logo" href="${base}">Solf<span>ado</span></a>
${body}
<nav><a href="${base}gizlilik/">Gizlilik</a><a href="${base}destek/">Destek</a><a href="${base}hesap-silme/">Hesap silme</a></nav>
<p class="muted">© ${new Date().getFullYear()} ${esc(ad)}</p>
</main></body></html>
`

const gizlilik = page(
  "Solfado · Gizlilik Politikası",
  `<h1>Gizlilik Politikası</h1><p class="muted">Son güncelleme: ${esc(cfg.guncelleme)}</p>
${PRIVACY.map((s) => `<h2>${esc(s.title)}</h2>\n${s.body.map((p) => `<p>${esc(p)}</p>`).join("\n")}`).join("\n")}
<h2>İletişim</h2>
<p>Uygulamayı geliştiren: ${esc(ad)}. Gizlilikle ilgili her soru için: ${mail}</p>`,
)

const destek = page(
  "Solfado · Destek",
  `<h1>Destek</h1>
<p>Bir sorun mu var, ya da bir öneri? Bize e-postayla yaz.</p>
<div class="card"><p><strong>E-posta:</strong> ${mail}</p>
<p class="muted">Yazarken cihazını (ör. iPhone 15, iPad) ve iOS sürümünü eklersen daha hızlı yardımcı oluruz.</p></div>
<h2>Sık sorulanlar</h2>
<h3>İlerlemem nerede saklanıyor?</h3>
<p>Yalnızca kendi cihazında. Uygulamayı silersen ilerleme de silinir. Profil › Ayarlar › İlerlemeyi sıfırla ile istediğin zaman baştan başlayabilirsin.</p>
<h3>Öğretmen kodunu nereye girerim?</h3>
<p>Profil › Öğretmen kodu. Öğretmeninin gönderdiği 6 haneli kodu girince çalışacağın notalar ve seviye öğretmeninin seçtiği gibi ayarlanır.</p>
<h3>Ses gelmiyor.</h3>
<p>Profil › Ayarlar › Ses açık mı, bak. Solfado telefonun sessiz düğmesi açıkken de çalar; ses yine gelmiyorsa cihazın ses düzeyini yükselt.</p>
<h3>Günlük hatırlatma gelmiyor.</h3>
<p>Profil › Ayarlar › Günlük hatırlatma açık olmalı ve iPhone Ayarlar › Bildirimler › Solfado'da bildirimlere izin verilmeli.</p>`,
)

// Hesap silme: tarayıcıda Google (Google Identity Services) ya da Apple (Sign in with Apple JS, açılır pencere) ile
// giriş, onay, POST /web/delete. Kimlik belgesi yalnız sunucuya gider; sayfada saklanmaz.
const googleId = cfg.googleWebClientId || ""
const appleId = cfg.appleServicesId || ""
const web = Boolean(cfg.sunucu && (googleId || appleId))
const silmeScript = `<script>
(() => {
  const API = ${JSON.stringify((cfg.sunucu || "").replace(/\/$/, "") + "/web/delete")}
  const $ = (id) => document.getElementById(id)
  let pending = null
  const show = (id) => ["giris", "onay", "sonuc"].forEach((x) => $(x).classList.toggle("hidden", x !== id))
  const result = (cls, text) => { $("sonucMetni").className = cls; $("sonucMetni").textContent = text; show("sonuc") }
  const ask = (body, who) => { pending = body; $("kim").textContent = who; show("onay") }
  $("vazgec").onclick = () => { pending = null; show("giris") }
  $("tekrar").onclick = () => show("giris")
  $("sil").onclick = async () => {
    $("sil").disabled = true
    try {
      const r = await fetch(API, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(pending) })
      const b = await r.json().catch(() => ({}))
      if (r.ok && b.deleted) result("ok", ${JSON.stringify("Hesabın ve sunucudaki bütün ilerlemen silindi.")})
      else if (r.ok) result("err", ${JSON.stringify("Bu hesapla açılmış bir Solfado hesabı bulunamadı. Hesabı başka bir Apple ya da Google hesabıyla açtıysan onunla dene.")})
      else result("err", ${JSON.stringify("Giriş doğrulanamadı ya da bir sorun oldu. Biraz sonra yeniden dene.")})
    } catch { result("err", ${JSON.stringify("Sunucuya ulaşılamadı. İnternet bağlantını kontrol edip yeniden dene.")}) }
    finally { pending = null; $("sil").disabled = false }
  }
  ${googleId ? `window.onGoogle = () => {
    google.accounts.id.initialize({ client_id: ${JSON.stringify(googleId)}, auto_select: false,
      callback: (r) => ask({ provider: "google", idToken: r.credential }, "Google") })
    google.accounts.id.renderButton($("google"), { theme: "outline", size: "large", text: "signin_with", shape: "pill", locale: "tr" })
  }` : ""}
  ${appleId ? `$("apple").onclick = async () => {
    const raw = crypto.randomUUID()
    const hash = [...new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(raw)))]
      .map((b) => b.toString(16).padStart(2, "0")).join("")
    try {
      AppleID.auth.init({ clientId: ${JSON.stringify(appleId)}, scope: "", redirectURI: location.origin + location.pathname,
        nonce: hash, usePopup: true })
      const r = await AppleID.auth.signIn()
      ask({ provider: "apple", idToken: r.authorization.id_token, nonce: raw }, "Apple")
    } catch (e) { if (e && e.error !== "popup_closed_by_user") result("err", ${JSON.stringify("Apple ile giriş yapılamadı. Yeniden dene.")}) }
  }` : ""}
})()
</script>`
const silmeHead = [
  googleId && `<script src="https://accounts.google.com/gsi/client" async defer onload="onGoogle()"></script>`,
  appleId && `<script src="https://appleid.cdn-apple.com/appleauth/static/jsapi/appleid/1/tr_TR/appleid.auth.js" defer></script>`,
]
  .filter(Boolean)
  .join("")
const silme = page(
  "Solfado · Hesap silme",
  `<h1>Solfado hesabını silme</h1>
<p>Solfado'da hesap açtıysan hesabını ve sunucumuzdaki bütün ilerlemeni silebilirsin. Silme hemen ve kalıcı olarak yapılır.</p>
<h2>Uygulamadan</h2>
<p>Ayarlar › Hesap › Hesabı sil.</p>
${
  web
    ? `<h2>Bu sayfadan</h2>
<p>Uygulama telefonunda değilse hesabı açarken kullandığın Apple ya da Google hesabıyla giriş yap, sonra "Hesabımı sil"e dokun. Giriş yalnızca hangi hesabın silineceğini doğrulamak için yapılır; e-posta adresin ve adın saklanmaz.</p>
<div class="card">
<div id="giris"><div class="row">${googleId ? `<div id="google"></div>` : ""}${appleId ? `<button id="apple" class="apple">Apple ile giriş yap</button>` : ""}</div></div>
<div id="onay" class="hidden"><p><strong><span id="kim"></span> hesabınla açılmış Solfado hesabın silinecek.</strong> Sunucudaki bütün ilerlemen kalıcı olarak silinir; geri alınamaz.</p>
<div class="row"><button id="sil" class="danger">Hesabımı sil</button><button id="vazgec" class="ghost">Vazgeç</button></div></div>
<div id="sonuc" class="hidden"><p id="sonucMetni"></p><div class="row"><button id="tekrar" class="ghost">Başka bir hesap</button></div></div>
</div>${silmeScript}`
    : `<p>Uygulama telefonunda değilse Solfado'yu yeniden kurup hesabı açarken kullandığın Apple ya da Google hesabıyla giriş yap ve Hesabı sil'e dokun.</p>`
}
<h2>Silinenler</h2>
<p>Apple ya da Google'ın bu uygulama için verdiği kullanıcı kimliği, sunucudaki ilerlemen ve ayarların (profildeki ad dahil). Apple ile açtıysan Apple'daki bağlantı da kaldırılır. Silinen hesaptan hiçbir veri saklanmaz.</p>
<h2>Misafir olarak kullanıyorsan</h2>
<p>Hesabın yoktur; ilerlemen yalnızca kendi cihazında tutulur. Uygulamayı sildiğinde ya da Ayarlar › İlerlemeyi sıfırla ile hepsi silinir.</p>
<p class="muted">Sorun yaşarsan: ${mail}</p>`,
  silmeHead,
)

const index = page(
  "Solfado",
  `<h1>Nota okuma ve müzik teorisi pratiği</h1>
<p>Solfado, piyano öğrencileri için günde birkaç dakikalık nota okuma, ritim, akor, kulak ve müzik terimleri pratiği. Öğretmenle birlikte kullanılır.</p>
<p class="muted">iPhone ve iPad için. Reklam yok, hesap gerekmez, veri toplanmaz.</p>`,
)

rmSync(out, { recursive: true, force: true })
for (const [p, html] of [
  ["index.html", index],
  ["gizlilik/index.html", gizlilik],
  ["destek/index.html", destek],
  ["hesap-silme/index.html", silme],
]) {
  mkdirSync(dirname(join(out, p)), { recursive: true })
  writeFileSync(join(out, p), html)
}
mkdirSync(join(out, "fonts"), { recursive: true })
for (const [w, name] of WEIGHTS)
  cpSync(join(root, `ios-native/Solvato/Resources/Fonts/Outfit_${w}${name}.ttf`), join(out, `fonts/outfit-${w}.ttf`))
console.log(`site/dist: 4 sayfa (${ad}, ${eposta}; web'den hesap silme ${web ? "açık" : "kapalı"})`)
