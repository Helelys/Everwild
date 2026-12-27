// Muda de arvore (3 fases), graos de adubo e irrigadores em pixel fino.
// node farm_tools.mjs <raiz do projeto> [previa.png]
import { Tela, acaso, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
const R = process.argv[2], D = R + "/art/farm"
const VERDE = ["#1f3320", "#2b5a30", "#3f7f3c", "#57a04b", "#74bd5c", "#a5d67a"], T = ["#2c1a14", "#4f3520", "#6b4a2f", "#8a6640", "#a98254"], TERRA = ["#3c2617", "#5a3b25", "#7a5335", "#9b7049", "#b98d62"]
const sombra = (t, cx, cy, rx, ry) => { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (!t.tem(x, y) && ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 } }
const copia = (f, q, x0) => { for (let y = 0; y < q.h; y++) q.d.copy(f.d, (y * f.w + x0) * 4, y * q.w * 4, (y + 1) * q.w * 4) }

// ----------------------------------------------------------- muda: 3 quadros de 48x68
function muda(n) {
  const W = 48, H = 68, CX = 24, PE = 64, t = new Tela(W, H), r = sorte(30 + n)
  for (let j = -3; j <= 3; j++) for (let i = -9; i <= 9; i++) if ((i / 9) ** 2 + (j / 3.4) ** 2 < 1) t.p(CX + i, PE - 1 + j, TERRA[acaso(i + 50, j + 9, 3) < 0.2 ? 1 : j < -1 ? 4 : j < 1 ? 3 : 1])
  const alto = [15, 28, 34][n], g = [1.2, 2, 3.2][n]
  const b = new Tela(W, H); for (let y = PE - alto; y <= PE; y++) { const m = g * (0.75 + (y - PE + alto) / alto * 0.5), c = CX + Math.sin((PE - y) * 0.13) * 1.2; for (let x = Math.round(c - m); x <= c + m; x++) { const u = (x - c) / m; b.p(x, y, n ? T[u < -0.3 ? 4 : u < 0.4 ? ((x + y * 3) % 5 ? 3 : 2) : 1] : VERDE[u < 0 ? 4 : 2]) } } b.contorno(n ? T[0] : VERDE[0]); t.cola(b, 0, 0)
  if (n === 0) for (const [x, y, d, k] of [[CX - 1, PE - 9, -1, 9], [CX + 1, PE - 12, 1, 10], [CX, PE - 15, -1, 6]]) { const f = new Tela(W, H); for (let i = 0; i < k; i++) { const m = Math.sin((i + 1) / (k + 1) * 3.14) * 3; for (let j = -Math.round(m); j <= Math.round(m); j++) f.p(x + d * i, y - i * 0.6 + j, VERDE[j === 0 && i < k - 2 ? 5 : j < 0 ? 4 : d < 0 ? 3 : 2]) } f.contorno(VERDE[0]); t.cola(f, 0, 0) }
  else { const c = folhagem({ W, H, CX, s: 60 + n, cor: VERDE, r, copa: n === 1 ? [[CX, 31, 9], [CX - 6, 37, 6], [CX + 6, 37, 6]] : [[CX, 19, 10], [CX - 6, 27, 9], [CX + 6, 27, 9], [CX, 32, 8]], passo: [8, 5.5], raio: [6.2, 1.2], inicio: 6, folha: 0.72 })
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (t.tem(x, y) && !c.tem(x, y) && (c.tem(x, y - 2) || c.tem(x, y - 4))) t.p(x, y, T[1]); t.cola(c, 0, 0) }
  sombra(t, CX + 2, PE, [11, 15, 20][n], 4); return t }
const M = new Tela(144, 68); [0, 1, 2].forEach((n) => copia(M, muda(n), n * 48)); M.salva(D + "/props/sapling.png")

// ----------------------------------------------------------- adubo: 2 quadros de 32x32
const A = new Tela(64, 32)
;[["#f2e2b4", "#cbb27c", "#8a6c40", "#3c2617"], ["#e4d4ff", "#ab8fe0", "#6a4c9c", "#2c1a34"]].forEach((c, q) => { const r = sorte(70 + q), pos = []
  for (let i = 0; i < 500 && pos.length < 22; i++) { const x = 3 + (r() * 25 | 0), y = 3 + (r() * 25 | 0); if (pos.every(([a, b]) => Math.hypot(a - x, b - y) > 4.4)) pos.push([x, y]) }
  pos.forEach(([x, y], i) => { const X = q * 32 + x; A.p(X, y, c[0]); A.p(X + 1, y, c[1]); if (i % 3) { A.p(X, y + 1, c[1]); A.p(X + 1, y + 1, c[2]) } A.p(X + (i % 3 ? 1 : 0), y + (i % 3 ? 2 : 1), c[3]); if (i % 5 === 0) A.p(X - 1, y + 1, c[2]) }) })
A.salva(D + "/crops/soil_fertilizer.png")

// ----------------------------------------------------------- irrigadores: 32x36 cada
const METAL = { copper: [["#3c1a14", "#7a3a22", "#a8562e", "#d07c44", "#eaa468", "#ffd8a4"], null], emerald: [["#10302a", "#1c5a48", "#288464", "#3eb084", "#74d8a8", "#c8f8dc"], ["#0f4a38", "#2fd090", "#c8ffe0"]], obsidian: [["#14121e", "#2a2838", "#403e54", "#5c5a76", "#8886a4", "#c0bed8"], ["#3a1470", "#9a50f0", "#ecc8ff"]] }
const ir = Object.entries(METAL).map(([n, [C, G]]) => {
  const t = new Tela(32, 36), F = ["#17161f", "#33343f", "#50525f", "#737683", "#9a9ea8", "#ccd0d6"], cx = 16
  const oval = (y, rx, ry, h, P, tampa = 5) => { const b = new Tela(32, 36); for (let j = -ry; j <= ry + h; j++) for (let i = -rx; i <= rx; i++) { const k = Math.min(Math.max(j, 0), h), d = (i / rx) ** 2 + ((j - k) / ry) ** 2; if (d > 1) continue; const topo = (i / rx) ** 2 + (j / ry) ** 2 <= 1, u = i / rx; b.p(cx + i, y + j, P[topo ? (d > 0.7 && j < 0 ? 5 : u + j / ry < 0.5 ? Math.min(tampa, 4) : 3) : u < -0.6 ? 4 : u < 0 ? 3 : u < 0.6 ? 2 : 1]) } b.contorno(P[0]); t.cola(b, 0, 0) }
  oval(28, 11, 4, 3, F, 4); oval(25, 7.4, 2.8, 2, C)
  for (const x of [8, 23]) { t.p(x, 28, F[5]); t.p(x + 1, 29, F[1]) } // parafusos
  { const b = new Tela(32, 36); for (let y = 13; y < 26; y++) for (let i = -3; i <= 3; i++) b.p(cx + i, y, C[i === -2 ? 5 : i < 0 ? 4 : i < 2 ? 3 : i < 3 ? 2 : 1]); for (let i = -4; i <= 4; i++) for (const y of [15, 21]) { b.p(cx + i, y, C[i < 0 ? 5 : 4]); b.p(cx + i, y + 1, C[i < 0 ? 2 : 1]) } b.contorno(C[0]); t.cola(b, 0, 0) }
  // barra giratoria, com um bico em cada ponta
  { const b = new Tela(32, 36); for (let i = -11; i <= 11; i++) { for (let j = 0; j < 3; j++) b.p(cx + i, 13 + j, C[[5, 3, 1][j]]) } for (const d of [-1, 1]) for (let j = 0; j < 5; j++) for (let i = 0; i < 4; i++) if (i < 3 || (j > 0 && j < 4)) b.p(cx + d * (10 + i), 12 + j, i === 3 ? "#22324a" : i === 0 ? C[1] : C[[5, 4, 3, 2, 1][j]]); b.contorno(C[0]); t.cola(b, 0, 0) }
  oval(9, 4, 2.2, 3, C)
  if (G) t.grade(cx - 3, 3, "..kkk..\n.kccbk.\nkcbbbak\nkbbbbak\nkbbbaak\n.kbaak.\n..kkk..", { k: C[0], a: G[0], b: G[1], c: G[2] }); else t.grade(cx - 2, 4, ".kkk.\nkcbak\nkbbak\nkbaak\n.kkk.", { k: C[0], a: C[2], b: C[4], c: C[5] })
  for (const [x, y] of [[3, 9], [28, 9], [1, 7], [30, 7], [5, 7], [26, 7]]) { t.p(x, y, "#c4eaf8"); t.p(x, y + 1, "#58a8d8") } // gotas
  sombra(t, cx + 1, 31, 14, 4); t.salva(`${D}/tools/sprinkler_${n}.png`); return t })
if (process.argv[3]) { const v = new Tela(330, 72); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, x < 146 ? "#57964a" : "#8a6040"); v.cola(M, 0, 2); v.cola(A, 150, 20); ir.forEach((t, i) => v.cola(t, 222 + i * 35, 18)); v.ampliada(5).salva(process.argv[3]) }
