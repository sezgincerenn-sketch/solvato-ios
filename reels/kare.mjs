// Storyboard kareleri: bir kompozisyondan seçilen kareleri PNG olarak çizer (sessiz, yarı boyut).
// Kullanım: node kare.mjs <kompozisyon> <klasör> '[["ad", kare], …]'
import { bundle } from "@remotion/bundler"
import { renderStill, selectComposition } from "@remotion/renderer"
import { join, resolve } from "node:path"
const [id, dir, list] = process.argv.slice(2)
const browserExecutable = process.env.CHROMIUM || "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell"
const inputProps = { ses: false }
const serveUrl = await bundle({ entryPoint: resolve("src/index.jsx"), publicDir: resolve("public") })
const composition = await selectComposition({ serveUrl, id, browserExecutable, inputProps })
for (const [ad, frame] of JSON.parse(list)) {
  await renderStill({ composition, serveUrl, frame, output: join(dir, `${ad}.png`), browserExecutable, inputProps, scale: 0.5 })
  console.log(ad, frame)
}
