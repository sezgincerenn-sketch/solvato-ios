// Reels kurgusunun marka parçaları: Solfie (web src/components/Solfie.tsx'in durağan SVG'si, `web-arsiv` dalı),
// Solfado logosu ve renkler (SolvatoCore Colors.swift'teki değerler). Kullanan: scripts/reels-kurgu.mjs.
export const C = {
  bg: "#0F172A",
  bgDeep: "#080F1E",
  violet50: "#F5F3FF",
  violet100: "#EDE9FE",
  violet200: "#DDD6FE",
  violet300: "#C4B5FD",
  violet400: "#A78BFA",
  violet600: "#7C3AED",
  violet950: "#2E1065",
  purple950: "#3B0764",
  amber300: "#FCD34D",
  amber400: "#FBBF24",
  amber500: "#F59E0B",
  green400: "#4ADE80",
  white: "#FFFFFF",
  text: "#F8FAFC",
  textSecondary: "#CBD5E1",
}

const INK = "#1E1B2E"
const BLUSH = "#F9A8D4"

function arm(d, [hx, hy]) {
  return `<g><path d="${d}" stroke="${C.violet300}" stroke-width="24" stroke-linecap="round" fill="none"/>
<path d="${d}" stroke="${C.violet50}" stroke-width="15" stroke-linecap="round" fill="none"/>
<circle cx="${hx}" cy="${hy}" r="14" fill="${C.violet50}" stroke="${C.violet300}" stroke-width="4.5"/></g>`
}

/** pose: "wave" | "cheer" | "idle" */
export function solfie(size, pose = "wave") {
  const happy = pose !== "idle"
  const sparkles =
    pose === "cheer"
      ? `<g fill="${C.amber400}"><path d="M44 150 l8 -22 l8 22 l22 8 l-22 8 l-8 22 l-8 -22 l-22 -8 Z"/>
<path d="M372 300 l6 -16 l6 16 l16 6 l-16 6 l-6 16 l-6 -16 l-16 -6 Z"/><circle cx="96" cy="88" r="7"/><circle cx="372" cy="232" r="5"/></g>`
      : ""
  const leftArm = pose === "cheer" ? arm("M72 268 Q 40 228 52 190", [52, 186]) : arm("M70 290 Q 44 312 52 338", [52, 340])
  const rightArm =
    pose === "wave"
      ? arm("M284 262 Q 322 232 320 192", [320, 188]) +
        `<path d="M346 170 q 12 12 6 30" stroke="${C.violet300}" stroke-width="5" stroke-linecap="round" fill="none"/>`
      : pose === "cheer"
        ? arm("M284 256 Q 322 220 322 182", [322, 178])
        : arm("M282 270 Q 312 292 306 320", [306, 322])
  const eyes =
    pose === "cheer"
      ? `<g stroke="${INK}" stroke-width="8" stroke-linecap="round" fill="none"><path d="M124 272 q 16 -20 32 0"/><path d="M190 258 q 16 -20 32 0"/></g>`
      : `<g><ellipse cx="140" cy="268" rx="15" ry="21" fill="${INK}"/><ellipse cx="206" cy="254" rx="15" ry="21" fill="${INK}"/>
<circle cx="146" cy="260" r="6" fill="#fff"/><circle cx="212" cy="246" r="6" fill="#fff"/>
<circle cx="135" cy="276" r="2.5" fill="#fff"/><circle cx="201" cy="262" r="2.5" fill="#fff"/></g>`
  const mouth = happy
    ? `<g><path d="M150 298 Q 180 338 214 290 Q 182 306 150 298 Z" fill="${INK}" stroke="${INK}" stroke-width="4" stroke-linejoin="round"/>
<ellipse cx="186" cy="314" rx="11" ry="6" transform="rotate(-14 186 314)" fill="#F472B6"/></g>`
    : `<path d="M154 302 Q 180 322 208 298" stroke="${INK}" stroke-width="8" stroke-linecap="round" fill="none"/>`
  return `<svg width="${size}" height="${size}" viewBox="20 20 380 380" style="overflow:visible">
<defs><radialGradient id="sb" cx="0.35" cy="0.3" r="0.8"><stop offset="0" stop-color="#fff"/><stop offset="0.55" stop-color="${C.violet50}"/><stop offset="1" stop-color="${C.violet200}"/></radialGradient>
<linearGradient id="sf" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${C.amber300}"/><stop offset="1" stop-color="${C.amber500}"/></linearGradient></defs>
${sparkles}
<g fill="${C.violet100}" stroke="${C.violet300}" stroke-width="4.5"><ellipse cx="128" cy="356" rx="30" ry="15"/><ellipse cx="214" cy="350" rx="30" ry="15"/></g>
${leftArm}
<rect x="250" y="56" width="32" height="232" rx="14" fill="url(#sb)" stroke="${C.violet300}" stroke-width="5"/>
<path d="M270 56 C 340 86 382 146 346 232 C 336 176 304 156 270 150 Z" fill="url(#sf)" stroke="${C.amber500}" stroke-width="5" stroke-linejoin="round"/>
<path d="M284 80 C 318 98 340 124 344 156" stroke="#fff" stroke-opacity="0.55" stroke-width="7" stroke-linecap="round" fill="none"/>
<ellipse cx="175" cy="268" rx="118" ry="90" transform="rotate(-18 175 268)" fill="url(#sb)" stroke="${C.violet300}" stroke-width="5"/>
${rightArm}
<circle cx="108" cy="300" r="16" fill="${BLUSH}" opacity="0.75"/><circle cx="240" cy="282" r="16" fill="${BLUSH}" opacity="0.75"/>
${eyes}${mouth}</svg>`
}

/** Uygulama ikonu: mor kare, piyano tuşları, sarı tuşta anahtar deliği (web Logo.tsx) */
export function logoMark(size) {
  const keys = [0, 1, 2, 3]
    .map((i) => `<rect x="${166 + i * 182}" y="250" width="166" height="524" rx="30" fill="${i === 2 ? C.amber400 : "#fff"}"/>`)
    .join("")
  const blacks = [296, 478, 660].map((x) => `<rect x="${x}" y="250" width="92" height="300" rx="22" fill="${C.violet950}"/>`).join("")
  return `<svg width="${size}" height="${size}" viewBox="0 0 1024 1024"><defs><linearGradient id="lg" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="${C.violet600}"/><stop offset="1" stop-color="${C.purple950}"/></linearGradient></defs>
<rect width="1024" height="1024" rx="230" fill="url(#lg)"/>${keys}${blacks}
<g fill="${C.violet950}"><circle cx="613" cy="636" r="32"/><path d="M595 652 L631 652 L644 716 L582 716 Z"/></g></svg>`
}

/** "Solf" kalın beyaz, "ado" mor (uygulamadaki logo yazısı) */
export function wordmark(px) {
  return `<span style="font-family:Outfit;font-weight:800;font-size:${px}px;letter-spacing:-0.02em;color:${C.text}">Solf<span style="color:${C.violet400};font-weight:600;letter-spacing:0.03em;margin-left:1px">ado</span></span>`
}
