// Objetos da floresta em pixel fino: sitio do Tiao, altares, pagina, arbusto e sombra das copas.
// node forest_props.mjs <raiz do projeto> [previa.png]
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
import * as P from "./house_parts.mjs"
import { E, F, PALHA, W, bola, caixa, contorno, madeira } from "./furniture_parts.mjs"
const R = process.argv[2], K = P.TOM.pedra, V = ["#1f4a2a", "#2f6b35", "#4a8f42", "#74b858", "#a4d878"], T = P.TOM.tronco
const chao = (t, cx, cy, rx, ry) => { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (!t.tem(x, y) && ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 } }
const capim = (t, x, y, n, s) => { const r = sorte(s); for (let k = 0; k < n; k++) { const h = 4 + r() * 5, l = (k - n / 2) * 0.9; for (let j = 0; j < h; j++) t.p(x + k * 1.5 + l * (j / h) ** 2, y - j, V[j < 2 ? 0 : j < h * 0.6 ? 1 : 3]) } }
// mourao: topo cortado claro, casca com veios
const mourao = (t, x, y, w, h, s) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { if (j === 0 && (i === 0 || i === w - 1)) continue; const n = ruido((x + i) * 4, y + j, 9, s); let l = i < 1 ? 4 : i < w * 0.45 ? 4 : i < w * 0.75 ? 3 : 1; if (n > 0.66) l++; else if (n < 0.3) l--; t.p(x + i, y + j, j < 3 ? (i === 1 && j === 1 ? T[4] : "#dcb27c") : T[Math.max(1, Math.min(5, l))]) } }
const vara = (t, x0, x1, y, h, s) => { for (let x = x0; x <= x1; x++) { const o = Math.round((ruido(x, 3, 34, s) - 0.5) * 2.4); for (let j = 0; j < h; j++) { const n = ruido(x, j * 5, 13, s + 1); let l = j === 0 ? 5 : j === h - 1 ? 1 : j < h * 0.6 ? 4 : 2; if (n > 0.7) l--; t.p(x, y + j + o, T[Math.max(1, l)]) } } }

function cercaDeitada() { // 260 x 40: cobre os 130 x 20 da antiga
  const t = new Tela(268, 46), y0 = 4; vara(t, 5, 262, y0 + 11, 6, 3); vara(t, 5, 262, y0 + 23, 6, 9)
  for (const [i, x] of [4, 66, 128, 190, 252].entries()) { mourao(t, x + 1, y0 + (i % 2), 10, 36 - (i % 2), 20 + i); for (const y of [14, 26]) { t.p(x + 5, y0 + y, F[4]); t.p(x + 6, y0 + y + 1, F[1]) } }
  P.sombraEm(t, 0, 267, y0 + 17, 2, 0.75); t.contorno(T[0]); chao(t, 136, 41, 132, 3); for (const x of [12, 74, 137, 198, 250]) capim(t, x, 43, 5, x); return t }
function cercaEmPe() { // 12 x 128 da antiga
  const t = new Tela(20, 134); for (let y = 8; y < 126; y++) { const o = Math.round((ruido(3, y, 30, 4) - 0.5) * 1.6); for (let i = 0; i < 5; i++) { const n = ruido(i * 5, y, 12, 6); let l = i === 0 ? 5 : i < 3 ? 4 : i < 4 ? 3 : 1; if (n > 0.7) l--; t.p(7 + i + o, y, T[Math.max(1, l)]) } }
  for (const y of [2, 48, 94]) mourao(t, 5, y, 10, 36, y); t.contorno(T[0]); capim(t, 3, 131, 4, 5); return t }
function carroca() { // 116 x 76
  const t = new Tela(126, 82), r = sorte(12)
  // feno: monte com fios
  for (let y = 4; y < 42; y++) for (let x = 10; x < 90; x++) { const u = (x - 48) / 40, top = 5 + u * u * 26 + Math.sin(x * 0.4) * 1.6 + acaso(x, 1, 3) * 2.6; if (y < top) continue; const n = acaso(x + (y >> 1), y >> 1, 5); let l = 4 - (y - top) / 16 - (u > 0.3 ? 0.9 : 0) + (n - 0.5) * 1.7; t.p(x, y, PALHA[Math.max(1, Math.min(5, Math.round(l)))]) }
  for (let k = 0; k < 95; k++) { const x = 14 + r() * 70, y = 10 + r() * 28, d = r() < 0.5 ? 1 : -1; if (!t.tem(x | 0, y - 3 | 0)) continue; for (let i = 0; i < 6; i++) t.p(x + i * d, y - i * 0.5, PALHA[k % 3 ? 5 : 1]) }
  for (const [x, y, d] of [[14, 32, -1], [24, 12, -1], [82, 30, 1], [62, 6, 1]]) for (let i = 0; i < 6; i++) t.p(x + i * d, y - i * 0.7, PALHA[4])
  for (let i = 0; i < 26; i++) for (let j = 0; j < 5; j++) t.p(94 + i, 50 + i * 0.62 + j, W[j === 0 ? 5 : j === 4 ? 1 : 3]) // varal
  for (let k = 0; k < 3; k++) madeira(t, 6, 36 + k * 8, 90, 8, W, 30 + k, 3); for (const x of [6, 35, 63, 90]) { madeira(t, x, 34, 6, 27, E, x, 3); for (const y of [39, 47, 55]) t.p(x + 2, y, F[5]) }
  P.sombraEm(t, 6, 95, 58, 3, 0.7)
  const roda = (cx, cy, m) => { for (let y = -m; y <= m; y++) for (let x = -m; x <= m; x++) { const d = Math.hypot(x, y), a = Math.atan2(y, x), raio = Math.abs(Math.sin(a * 4)) * d < 1.5; if (d > m) continue
      if (d > m - 1.8) t.p(cx + x, cy + y, F[x + y < -4 ? 5 : x + y > 6 ? 2 : 3]); else if (d > m - 5) t.p(cx + x, cy + y, W[x + y < -3 ? 5 : x + y > 6 ? 2 : 4]); else if (d < 3.6) t.p(cx + x, cy + y, d < 1.6 ? F[5] : W[2]); else if (raio) t.p(cx + x, cy + y, W[x < 0 ? 5 : 3]); else if (d > m - 6 || y < -m * 0.2) t.p(cx + x, cy + y, "#1c1210") ; else t.p(cx + x, cy + y, "#2a1c16") } }
  roda(26, 61, 15); roda(73, 61, 15); contorno(t); chao(t, 54, 75, 52, 6); capim(t, 10, 78, 5, 3); capim(t, 90, 78, 5, 8); return t }
function placa() { // 64 x 64
  const t = new Tela(74, 70); for (const x of [13, 51]) madeira(t, x, 30, 9, 35, E, x, 3)
  for (let k = 0; k < 4; k++) madeira(t, 6, 6 + k * 9, 62, 9, W, 50 + k, 4); caixa(t, 4, 3, 66, 4, (i, j) => E[j === 0 ? 5 : j === 3 ? 2 : 4]); for (const [x, y] of [[9, 10], [64, 10], [9, 38], [64, 38]]) { t.p(x, y, F[5]); t.p(x + 1, y + 1, E[1]) }
  P.sombraEm(t, 6, 67, 7, 2, 0.75); P.sombraEm(t, 10, 62, 42, 3, 0.6)
  for (let y = -11; y <= 11; y++) for (let x = -8; x <= 8; x++) { const l = 8 + y * 0.12, d = (x / l) ** 2 + (y / 11.5) ** 2; if (d <= 1) t.p(24 + x, 24 + y, d > 0.8 ? "#8a6a4a" : x + y < -5 ? "#fffaf0" : x + y < 4 ? "#f6e8d0" : "#dcc6a4") } // ovo
  for (const [x, y] of [[21, 20], [27, 26], [20, 28], [26, 17]]) { t.p(x, y, "#c98a6a"); t.p(x + 1, y, "#c98a6a") }
  const L = ["#3c4458", "#66708a", "#8e98ae", "#b6c0d0", "#e4eaf2"]; caixa(t, 41, 17, 18, 19, (i, j) => i === 0 || i === 17 || j === 18 ? L[0] : L[i < 3 ? 3 : i < 6 ? 4 : i < 12 ? 2 : 1]); caixa(t, 44, 13, 12, 4, (i, j) => i === 0 || i === 11 ? L[0] : L[i < 4 ? 3 : 1]); caixa(t, 42, 10, 16, 4, (i, j) => j === 3 || i === 0 || i === 15 ? L[0] : i < 8 ? "#ffffff" : L[3]); caixa(t, 45, 24, 10, 7, (i, j) => i === 0 || i === 9 || j === 0 || j === 6 ? "#e8dcc4" : "#fffaf0") // lata de leite
  contorno(t); chao(t, 38, 64, 32, 4); capim(t, 9, 67, 5, 4); capim(t, 50, 67, 5, 7); return t }

const CRISTAL = { grass: ["#173a24", "#2a6b38", "#469a48", "#7ccb62", "#c8f29a"], stone: ["#5a3a14", "#96682a", "#c89838", "#ecc75c", "#fff2b8"], fire: ["#5a1420", "#9c2434", "#d8433f", "#f48a5c", "#ffe0a0"] }
function altar(id) { // 72 x 72; o cristal do elemento flutua no alto
  const t = new Tela(84, 78), C = CRISTAL[id], cx = 42, s = Object.keys(CRISTAL).indexOf(id) * 7 + 3, r = sorte(s)
  P.pedras(t, 6, 77, 58, 72, s, { h: 14, w: 24 }); P.pedras(t, 14, 69, 40, 58, s + 1, { h: 9, w: 18 })
  caixa(t, 4, 55, 76, 5, (i, j) => i + i === 0 ? K[1] : K[j === 0 ? 5 : j < 3 ? 4 : 2]); caixa(t, 10, 32, 64, 9, (i, j) => { const n = ruido(i * 2, j * 5, 9, s); return K[j < 2 ? 5 : j < 5 ? (n > 0.6 ? 5 : 4) : j < 7 ? 3 : 1] }); P.sombraEm(t, 14, 69, 41, 3, 0.62); P.sombraEm(t, 6, 77, 60, 2, 0.7)
  // runa entalhada que brilha
  t.grade(37, 44, { grass: "....a....\n...aba...\n..ab.ba..\n..a.b.a..\n..ab.ba..\n...aba...\n....a....\n....a....\n....a....", stone: "....a....\n...a.a...\n...a.a...\n..a...a..\n..a.b.a..\n.a.b.b.a.\n.a.....a.\na.......a\naaaaaaaaa", fire: "....a....\n...aa....\n...aba...\n..ab.a.a.\n..a.b.aa.\n.ab...ba.\n.a..b..a.\n.ab.b.ba.\n..aaaaa.." }[id], { a: C[3], b: C[4] })
  // racha, musgo e marcas do elemento
  let x = 20, y = 41; for (let k = 0; k < 15; k++) { t.p(x, y, K[0]); t.p(x + 1, y, K[5]); x += r() < 0.45 ? 1 : r() < 0.4 ? -1 : 0; y++ }
  for (let k = 0; k < (id === "fire" ? 26 : 60); k++) { const a = r() < 0.5 ? 6 + r() * 18 : 60 + r() * 17, b = [31, 55, 70][k % 3] + r() * 4; if (t.tem(a | 0, b | 0)) t.p(a, b, id === "fire" ? C[1 + (k % 3)] : id === "stone" ? ["#8a7a4a", "#b09a58", "#6a6040"][k % 3] : V[1 + (k % 3)]) }
  if (id === "grass") for (const [a, n] of [[11, 14], [71, 11], [64, 7]]) for (let j = 0; j < n; j++) { t.p(a + Math.sin(j * 0.8), 39 + j, V[1]); if (j % 3 === 1) { t.p(a - 1, 39 + j, V[3]); t.p(a + 2, 40 + j, V[2]) } }
  P.sombraEm(t, 32, 52, 33, 5, 0.72)
  // cristal facetado
  for (let j = 0; j <= 27; j++) { const m = j < 10 ? j * 1.05 : (27 - j) * 0.62; for (let i = -Math.floor(m); i <= m; i++) { const u = i / Math.max(1, m), borda = j === 10; t.p(cx + i, 2 + j, C[borda ? 4 : j < 10 ? (u < -0.25 ? 4 : u < 0.35 ? 3 : 2) : u < -0.35 ? 3 : u < 0.3 ? 2 : 1]) } }
  for (const [i, j] of [[-3, 6], [-3, 7], [-4, 8], [-3, 14]]) t.p(cx + i, 2 + j, "#ffffff")
  t.contorno((a, b) => (b < 31 ? C[0] : K[0])); chao(t, 43, 71, 40, 6); capim(t, 3, 75, 5, s); capim(t, 70, 75, 6, s + 2); return t }
function pagina() { // 32 x 34
  const t = new Tela(36, 38), I = "#8a5a48"; for (let y = 0; y < 30; y++) for (let x = 0; x < 22; x++) { const a = 7 + x + Math.round((30 - y) * 0.1 - 1), b = 3 + y; if ((x === 0 || x === 21) && acaso(x, y, 2) < 0.3 || x > 15 && y < 6 && x - 15 > y) continue; t.p(a, b, x + y < 9 ? "#fffaf0" : x > 18 || y > 26 ? "#dcc094" : ruido(x, y, 7, 4) > 0.62 ? "#f0dcb4" : "#f8ebd0") }
  for (const [y, x0, n] of [[6, 3, 9], [10, 3, 15], [13, 3, 13], [16, 3, 15], [19, 3, 8]]) for (let x = 0; x < n; x++) if (acaso(x, y, 3) > 0.16) t.p(8 + x0 + x, 3 + y, I)
  t.grade(20, 22, ".r.r.\nrrrrr\nrrrrr\n.rrr.\n..r..", { r: "#c8414c" }); t.contorno("#4a2c24"); return t }
function arbusto(s, w = 56, h = 38) { // o arbusto da floresta, com frutinhas azuis
  const r = sorte(s), cx = w / 2, t = new Tela(w, h), cor = ["#10281f", "#1c4a30", "#28653a", "#388248", "#54a258", "#8cc874"], cp = folhagem({ W: w, H: h, CX: cx, s, cor, r, copa: [[cx - 9, h - 15, 9], [cx + 9, h - 15, 9], [cx, h - 20, 11], [cx, h - 13, 10]], passo: [8, 5.5], raio: [6.4, 1.2], inicio: 6, folha: 0.72 }); t.cola(cp, 0, 0)
  const pos = []; for (let i = 0; i < 400 && pos.length < 9; i++) { const x = 5 + (r() * (w - 11) | 0), y = 6 + (r() * (h - 16) | 0); if (cp.tem(x, y) && cp.tem(x + 3, y + 3) && pos.every(([a, b]) => Math.hypot(a - x, b - y) > 6)) pos.push([x, y]) }
  for (const [x, y] of pos) t.grade(x, y, "ab.\nbbc\n.cc", { a: "#c5d4ff", b: "#6f86e0", c: "#3a4596" }); chao(t, cx + 1, h - 4, 20, 4); return t }
function sombraDeCopa() { // 96 x 52: mancha de folhas com furos de luz
  const t = new Tela(96, 52); for (let y = 0; y < 52; y++) for (let x = 0; x < 96; x++) { const u = (x - 47.5) / 47, v = (y - 25.5) / 25, d = u * u + v * v + (ruido(x, y, 9, 4) - 0.5) * 0.34 + (ruido(x, y, 4, 5) - 0.5) * 0.16; if (d > 0.88) continue; const furo = ruido(x, y * 1.4, 7, 9) > 0.79; t.p(x, y, "#12301f"); t.d[(y * 96 + x) * 4 + 3] = d > 0.66 ? 38 : furo ? 34 : 62 } return t }

const saida = { "forest/fence_h": cercaDeitada(), "forest/fence_v": cercaEmPe(), "forest/cart": carroca(), "forest/yard_sign": placa(), "farm/heart/page": pagina(), "farm/props/bush_forest": arbusto(5), "farm/props/bush_forest_b": arbusto(31), "farm/props/canopy_shadow": sombraDeCopa() }
for (const id of Object.keys(CRISTAL)) saida["farm/heart/altar_" + id] = altar(id)
for (const [n, t] of Object.entries(saida)) t.salva(`${R}/art/${n}.png`)
if (process.argv[3]) { const v = new Tela(480, 300); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#3b7a42"); let x = 4, y = 4, m = 0; for (const [n, t] of Object.entries(saida)) { if (n.includes("canopy")) continue; if (x + t.w > 476) { x = 4; y += m + 4; m = 0 } v.cola(t, x, y); x += t.w + 6; m = Math.max(m, t.h) } v.ampliada(3).salva(process.argv[3]) }
