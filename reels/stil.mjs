// Durağan paylaşımlar (hikâye, kaydırmalı gönderi): Still kompozisyonlarını tam boy PNG olarak çizer.
// Kullanım: node stil.mjs <klasör> <ölçek> '[["Kaydir1", {props}], …]'  (props isteğe bağlı, ör. {"yer": false})
import { bundle } from "@remotion/bundler"
import { renderStill, selectComposition } from "@remotion/renderer"
import { join, resolve } from "node:path"
const [dir, scale, list] = process.argv.slice(2)
const browserExecutable = process.env.CHROMIUM || "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell"
const serveUrl = await bundle({ entryPoint: resolve("src/index.jsx"), publicDir: resolve("public") })
for (const [id, props = {}] of JSON.parse(list)) {
  const composition = await selectComposition({ serveUrl, id, browserExecutable, inputProps: props })
  await renderStill({ composition, serveUrl, output: join(dir, `${id}.png`), browserExecutable, inputProps: props, scale: Number(scale) })
  console.log(id)
}
