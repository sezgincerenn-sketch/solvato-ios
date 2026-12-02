#!/usr/bin/env node
// Instagram Reels kurgusu: `reels-ham` dalındaki ham simülatör kayıtlarından (scripts/native-reels.sh) 1080×1920,
// 30 fps Reels videoları yapar. Yazılar ve kapanış kartı Chromium'da (Playwright) Outfit yazı tipiyle çizilir; kesme,
// dondurma, yerleştirme ve ses ffmpeg ile. Ritmi Tut'un sesi burada üretilir (simülatör kaydı ses almaz).
// Kullanım: node scripts/reels-kurgu.mjs <ham klasör> <çıktı klasörü> [reel adı …]
// Ham klasörde <test>.mp4 ve <test>.txt (REELS|olay|zaman satırları) durur. Linux'ta koşar (ffmpeg, Playwright).
import { execFileSync } from "node:child_process"
import { mkdirSync, readFileSync, writeFileSync, existsSync } from "node:fs"
import { join, resolve } from "node:path"
import { createRequire } from "node:module"
import { C, solfie, logoMark, wordmark } from "./reels/marka.mjs"

const require = createRequire(import.meta.url)
const { chromium } = require("playwright")
const ROOT = resolve(new URL("..", import.meta.url).pathname)
const FONTS = join(ROOT, "ios-native/Solvato/Resources/Fonts")
const W = 1080
const H = 1920
const FPS = 30

const [rawDir, outDir, ...only] = process.argv.slice(2)
if (!rawDir || !outDir) {
  console.error("Kullanım: node scripts/reels-kurgu.mjs <ham klasör> <çıktı klasörü> [reel adı …]")
  process.exit(1)
}
const work = join(outDir, "_parcalar")
mkdirSync(work, { recursive: true })

// MARK: Ham kayıt ve olay anları
function events(test) {
  const lines = readFileSync(join(rawDir, `${test}.txt`), "utf8").trim().split("\n")
  const ev = Object.fromEntries(lines.map((l) => l.split("|")).map(([, k, t]) => [k, Number(t)]))
  // Video kayıt başladığında (kayit) 0. saniye; kaydın kendisi ~2 sn önce başladı (native-reels.sh: sleep 2)
  const t0 = ev.kayit - 2
  return Object.fromEntries(Object.entries(ev).map(([k, t]) => [k, t - t0]))
}

function probe(file) {
  const out = execFileSync("ffprobe", ["-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height:format=duration", "-of", "json", file])
  const j = JSON.parse(out)
  return { w: j.streams[0].width, h: j.streams[0].height, dur: Number(j.format.duration) }
}

// MARK: Yazı ve kartlar (Chromium)
const fontFace = ["400Regular", "500Medium", "600SemiBold", "700Bold", "800ExtraBold"]
  .map((n, i) => `@font-face{font-family:Outfit;font-weight:${(i + 4) * 100};src:url(data:font/ttf;base64,${readFileSync(join(FONTS, `Outfit_${n}.ttf`)).toString("base64")})}`)
  .join("")

let browser
async function png(name, body, { bg = "transparent" } = {}) {
  const file = join(work, `${name}.png`)
  browser ??= await chromium.launch()
  const page = await browser.newPage({ viewport: { width: W, height: H } })
  await page.setContent(
    `<html><head><style>${fontFace}*{box-sizing:border-box;margin:0}html,body{width:${W}px;height:${H}px;background:${bg};font-family:Outfit;color:${C.text};overflow:hidden}</style></head><body>${body}</body></html>`,
  )
  await page.evaluate(() => document.fonts.ready)
  await page.screenshot({ path: file, omitBackground: bg === "transparent" })
  await page.close()
  return file
}

const BG = `radial-gradient(120% 70% at 50% 0%, ${C.violet950} 0%, ${C.bgDeep} 62%)`

/** Arka plan: koyu mor geçiş, altta küçük logo ve ad */
const background = (name) =>
  png(
    name,
    `<div style="position:absolute;inset:0;background:${BG}"></div>
     <div style="position:absolute;left:0;right:0;bottom:70px;display:flex;justify-content:center;align-items:center;gap:16px;opacity:.9">
       ${logoMark(56)}${wordmark(46)}</div>`,
  )

/** Üst başlık (kanca): büyük başlık + küçük alt satır */
const header = (name, title, sub) =>
  png(
    name,
    `<div style="position:absolute;top:110px;left:60px;right:60px;text-align:center">
       <div style="font-weight:800;font-size:92px;line-height:1.02;letter-spacing:-0.02em">${title}</div>
       ${sub ? `<div style="margin-top:18px;font-weight:600;font-size:44px;color:${C.violet300}">${sub}</div>` : ""}
     </div>`,
  )

/** Sağ üstte yuvarlak sayaç rozeti (3, 2, 1) */
const countdown = (name, n, y) =>
  png(
    name,
    `<div style="position:absolute;top:${y}px;right:70px;width:150px;height:150px;border-radius:75px;background:${C.amber400};
       color:${C.violet950};display:flex;align-items:center;justify-content:center;font-weight:800;font-size:96px;
       box-shadow:0 10px 40px rgba(0,0,0,.45)">${n}</div>`,
  )

/** Sol üstte küçük etiket ("1/4") */
const chip = (name, text, y) =>
  png(
    name,
    `<div style="position:absolute;top:${y}px;left:70px;padding:16px 30px;border-radius:40px;background:rgba(255,255,255,.12);
       border:2px solid rgba(255,255,255,.18);font-weight:700;font-size:44px">${text}</div>`,
  )

/** Kapanış kartı: Solfie, iki satır, logo ve mağaza satırı */
const outro = (name, line1, line2, store) =>
  png(
    name,
    `<div style="position:absolute;inset:0;background:${BG}"></div>
     <div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:34px;padding:0 80px;text-align:center">
       ${solfie(380, "cheer")}
       <div style="font-weight:800;font-size:84px;line-height:1.05;letter-spacing:-0.02em;margin-top:30px">${line1}</div>
       <div style="font-weight:600;font-size:46px;color:${C.violet300};line-height:1.25">${line2}</div>
       <div style="display:flex;align-items:center;gap:22px;margin-top:70px">${logoMark(110)}${wordmark(92)}</div>
       <div style="font-weight:600;font-size:40px;color:${C.textSecondary}">${store}</div>
     </div>`,
  )

export { background, header, countdown, chip, outro, png, events, probe, work, W, H, FPS, rawDir, outDir, only }
export async function done() {
  await browser?.close()
}
