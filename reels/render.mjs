// Reels çizimi: src/index.jsx'teki kompozisyonu paketler ve MP4'e çizer.
// Kullanım: node render.mjs <kompozisyon> <çıktı.mp4>. Tarayıcı: sistemdeki Chromium (CHROMIUM yolu), indirme yapılmaz.
import { bundle } from "@remotion/bundler"
import { renderMedia, selectComposition } from "@remotion/renderer"
import { resolve } from "node:path"
const [id = "Deneme", out = "out/deneme.mp4"] = process.argv.slice(2)
const browserExecutable = process.env.CHROMIUM || "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell"
const serveUrl = await bundle({ entryPoint: resolve("src/index.jsx"), publicDir: resolve("public") })
const composition = await selectComposition({ serveUrl, id, browserExecutable })
await renderMedia({ composition, serveUrl, codec: "h264", crf: 14, audioBitrate: "256k", outputLocation: out, browserExecutable })
console.log("Çizildi:", out)
