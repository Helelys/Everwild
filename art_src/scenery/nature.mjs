// Pinheiros, arbustos e pedras em pixel fino. node nature.mjs <raiz do projeto> [pasta de previa]
import { Tela, abre, acaso, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
import { PEDRA, bloco } from "./rocks.mjs"
const R = process.argv[2], PREVIA = process.argv[3]
const sombra = (t, cx, cy, rx, ry) => { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (!t.tem(x, y) && ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 } }

// -------------------------------------------------------------- pinheiro
function pinheiro(s) {
  const W = 96, H = 124, CX = 48, t = new Tela(W, H), r = sorte(s), C = ["#0d2a2b", "#14403c", "#1d5747", "#2c7350", "#479059", "#7cb267"], T = ["#2c1a20", "#4f3520", "#6b4a2f", "#855e3b"]
  for (let y = 98; y < 121; y++) { const pe = Math.max(0, y - 111) / 9, m = 5 + pe * pe * 8; for (let x = Math.ceil(CX - m); x <= CX + m; x++) { const u = (x - CX) / m; if (pe > 0.6 && Math.abs(Math.sin(x * 0.6)) < (pe - 0.6)) continue; t.p(x, y, T[y < 106 ? 1 : u < -0.4 ? 3 : u < 0.35 ? (x % 3 ? 2 : 1) : 1]) } }
  t.contorno(T[0])
  // saias de galhos, da de baixo para a de cima; cada galho desce em ponta e tem agulhas em diagonal
  const N = 8, cp = new Tela(W, H)
  for (let n = 0; n < N; n++) { const v = n / (N - 1), y0 = 72 - v * 68, alt = 33 - v * 13, meia = 40 - v * 31, b = new Tela(W, H), q = Math.max(3, Math.round(9 - v * 5)), fase = r()
    for (let y = 0; y <= alt + 5; y++) for (let x = -meia - 3; x <= meia + 3; x++) {
      const u = x / meia, f = y / alt, g = (u * 0.5 + 0.5) * q + fase * 0.6, k = g - Math.floor(g), ponta = 1 - Math.abs(k * 2 - 1)
      const lim = alt * (0.74 + ponta * 0.27) * (1 - 0.2 * u * u) + (acaso(x + 99, n, s) - 0.5) * 2.6
      if (y > lim || Math.abs(x) > meia * Math.min(1, f * 1.06 + 0.07) + (acaso(y, n, s + 1) - 0.5) * 2.4) continue
      // agulhas: tracos que descem para fora do tronco
      const d = Math.floor((y * 1.15 - Math.abs(x) * 0.62 + 200) / 3), ag = acaso(d, Math.floor((x + Math.sign(x) * y * 0.5 + 200) / 4), s + 2 + n)
      let l = 0.62 - u * 0.34 - f * 0.2 + (y > lim - 5 ? 0.2 : 0) + (ag - 0.5) * 0.5 - (f < 0.42 ? 0.34 : 0)
      const c = y > lim - 1.2 ? 1 : l > 0.82 ? 5 : l > 0.6 ? 4 : l > 0.38 ? 3 : l > 0.14 ? 2 : 1
      b.p(CX + x, y0 + y, C[c]) }
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (cp.tem(x, y) && !b.tem(x, y)) { if (b.tem(x, y - 1)) cp.p(x, y, C[0]); else if (b.tem(x, y - 2) || b.tem(x, y - 3)) cp.p(x, y, C[1]) }
    cp.cola(b, 0, 0) }
  // pontas soltas no ar saem: fica so' o que esta' ligado ao meio
  const liga = new Uint8Array(W * H), fila = [[CX, 60]]; while (fila.length) { const [x, y] = fila.pop(); if (!cp.tem(x, y) || liga[y * W + x]) continue; liga[y * W + x] = 1; fila.push([x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]) }
  for (let i = 0; i < W * H; i++) if (!liga[i]) cp.d[i * 4 + 3] = 0
  cp.contorno(C[0]); t.cola(cp, 0, 0); sombra(t, CX + 3, 115, 32, 8); return t }

// --------------------------------------------------------------- arbusto
const VERDE = ["#1f3320", "#2b5a30", "#3f7f3c", "#57a04b", "#74bd5c", "#a5d67a"]
function arbusto(s, cor, fruta, w = 52, h = 34) {
  const r = sorte(s), CX = w / 2, t = new Tela(w, h), cp = folhagem({ W: w, H: h, CX, s, cor, r, copa: [[CX - 8, h - 14, 8], [CX + 8, h - 14, 8], [CX, h - 18, 10], [CX, h - 12, 9]], passo: [8, 5.5], raio: [6.4, 1.2], inicio: 6, folha: 0.72 })
  t.cola(cp, 0, 0)
  const pos = []; for (let i = 0; i < 400 && pos.length < 7; i++) { const x = 5 + (r() * (w - 11) | 0), y = 7 + (r() * (h - 16) | 0); if ([[0, 0], [2, 0], [0, 2], [2, 2]].every(([a, b]) => cp.tem(x + a, y + b)) && pos.every(([a, b]) => Math.hypot(a - x, b - y) > 7)) pos.push([x, y]) }
  for (const [x, y] of pos) t.grade(x, y, "ab.\nbbc\n.cc", { a: fruta[0], b: fruta[1], c: fruta[2] })
  sombra(t, CX + 1, h - 4, 18, 4); return t }

// ---------------------------------------------------------------- pedras
// [cor, blocos de tras para a frente: x do meio, pe', largura, altura], na medida da pedra antiga (1 = 1 px do mundo; pe' 0 = chao)
const c = "cinza", l = "lilas", m = "marrom", a = "areia", z = "azul"
const PEDRAS = {
  "1_1": [c, [[6, 0, 11, 10]]], "1_2": [l, [[8, 0, 15, 11]]], "1_3": [c, [[10, 0, 11, 12], [3, 0, 5, 5]]], "1_4": [c, [[8, -3, 11, 10], [13, 0, 6, 5], [4, 0, 6, 5]]], "1_5": [m, [[7, 0, 13, 11]]], "1_6": [m, [[9, 0, 17, 13]]],
  "1_7": [a, [[9, 0, 17, 14]]], "1_8": [z, [[12, -1, 11, 12], [5, 0, 10, 8]]], "1_9": [l, [[8, 0, 15, 12]]],
  "2_1": [c, [[11, -4, 14, 13], [15, 0, 13, 12], [5, -1, 9, 9]]], "2_2": [c, [[14, -6, 12, 13], [7, -1, 13, 15], [23, -4, 9, 9], [19, 0, 11, 9]]], "2_3": [m, [[13, -7, 13, 12], [7, 0, 13, 10], [19, 0, 12, 9]]], "2_4": [a, [[15, -3, 13, 13], [5, 0, 10, 8], [20, 0, 7, 6], [11, 0, 7, 5]]],
  "2_5": [c, [[11, -5, 14, 16], [23, 0, 9, 12], [7, 0, 13, 12], [15, 0, 11, 10]]], "2_6": [z, [[9, -5, 11, 14], [5, 0, 9, 9], [16, 0, 14, 13]]], "2_7": [z, [[13, -6, 14, 15], [23, -4, 11, 12], [6, 0, 11, 12], [28, 0, 7, 8], [17, 0, 11, 8]]], "2_8": [l, [[31, -4, 12, 13], [16, -2, 17, 20], [5, 0, 9, 11], [37, 0, 8, 7], [27, 0, 11, 9], [20, 0, 10, 6]]],
  "3_1": [c, [[17, -5, 27, 22], [8, 0, 14, 19], [25, 0, 17, 18]]], "3_2": [m, [[21, -8, 20, 21], [34, -1, 11, 19], [8, 0, 15, 15], [23, 0, 19, 18]]], "3_3": [a, [[15, -9, 21, 18], [26, -2, 14, 19], [7, -1, 13, 15], [17, 0, 18, 12]]], "3_4": [z, [[15, -11, 22, 19], [30, -4, 15, 15], [7, -1, 13, 14], [24, -1, 12, 13], [15, 0, 13, 13]]],
  "3_5": [z, [[16, -9, 24, 19], [7, -2, 13, 17], [20, -1, 18, 17], [35, -2, 10, 11], [29, 0, 15, 9]]], "3_6": [l, [[21, -11, 24, 21], [9, -1, 17, 20], [34, -1, 18, 20], [22, 0, 18, 13]]],
  "4_1": [c, [[25, -20, 14, 20], [36, -9, 13, 20], [16, -9, 17, 17], [44, -4, 8, 9], [25, -2, 17, 17], [5, 0, 9, 8], [33, 0, 13, 9]]], "4_2": [m, [[22, -20, 11, 19], [12, -11, 13, 21], [37, -1, 20, 24], [22, -8, 15, 18], [6, -1, 12, 14], [17, -1, 13, 15], [27, -2, 10, 10], [21, 0, 11, 7]]],
  "4_3": [a, [[20, -14, 15, 25], [6, -4, 10, 23], [31, -6, 13, 20], [40, -2, 14, 18], [13, -1, 14, 19], [23, -1, 13, 14], [45, 0, 9, 9], [32, 0, 9, 6]]], "4_4": [z, [[24, -18, 16, 19], [18, -10, 16, 17], [32, -9, 18, 16], [10, -2, 17, 17], [24, -2, 14, 14], [37, -2, 14, 15], [30, 0, 17, 10], [46, 0, 8, 9], [5, 0, 9, 8]]],
  "4_5": [l, [[24, -18, 13, 24], [38, -13, 15, 21], [16, -9, 17, 18], [47, -3, 13, 19], [31, -4, 17, 20], [7, -3, 13, 15], [18, -1, 14, 14], [29, 0, 14, 11], [49, 0, 10, 7], [6, 0, 9, 7]]],
  "5_1": [c, [[27, -17, 34, 25], [13, -4, 23, 25], [47, -6, 23, 23], [57, -1, 9, 17], [29, -2, 22, 26], [42, -1, 24, 22], [10, 0, 14, 9], [23, 0, 8, 6]]], "5_2": [m, [[25, -20, 25, 22], [43, -12, 21, 25], [9, -4, 16, 26], [54, -1, 12, 23], [23, -5, 20, 23], [41, -2, 26, 22], [34, 0, 19, 11], [14, 0, 9, 8]]],
  "5_3": [z, [[25, -14, 29, 29], [41, -21, 9, 15], [47, -10, 17, 20], [7, -4, 14, 22], [20, -4, 18, 22], [37, -4, 14, 18], [56, -2, 9, 16], [45, -1, 13, 14], [29, 0, 18, 14], [12, 0, 8, 6]]], "5_4": [l, [[25, -18, 27, 26], [43, -20, 14, 20], [10, -6, 18, 26], [58, -9, 13, 18], [33, -14, 18, 18], [21, -1, 20, 22], [44, -2, 22, 21], [62, -1, 12, 14], [35, 0, 15, 12], [10, 0, 10, 8], [52, 0, 9, 6]]],
}
const G = 6 // folga dos lados, para a sombra
export function pedra(nome, w, h) { const [cor, bl] = PEDRAS[nome], C = PEDRA[cor], t = new Tela(w * 2 + G * 2, h * 2 + 2), [i, j] = nome.split("_").map(Number)
  bl.forEach(([x, pe, bw, bh], n) => bloco(t, [G + x * 2, t.h - 3 + pe * 2 + (pe < -4 && bl.length > 3 ? 6 : 0), bw * 2, bh * 2 + (pe < -4 && bl.length > 3 ? 6 : 0)], C, i * 1000 + j * 50 + n))
  t.contorno(C[0]); sombra(t, t.w / 2 + 2, t.h - 5, t.w / 2 - 1, 4 + i); return t }

// ----------------------------------------------------------------- saida
const D = R + "/art/farm", P = D + "/props"
const pin = [pinheiro(3), pinheiro(17)], arb = [arbusto(4, VERDE, ["#ff9a86", "#d8433f", "#8f2440"])]
pin[0].salva(P + "/pine.png"); pin[1].salva(P + "/pine_b.png"); arb[0].salva(P + "/bush.png")
const ps = Object.keys(PEDRAS).map((n) => { const v = abre(`${R}/assets/environment/rocks/rock_${n}.png`), t = pedra(n, v.w, v.h); t.salva(`${D}/rocks/rock_${n}.png`); return t })
if (PREVIA) { const v = new Tela(260, 126); v.cola(pin[0], 0, 0); v.cola(pin[1], 100, 0); v.cola(arb[0], 200, 80); v.ampliada(4).salva(PREVIA + "/plantas.png")
  const q = new Tela(152 * 6, 96 * 6); ps.forEach((t, i) => q.cola(t, (i % 6) * 152 + 4, (i / 6 | 0) * 96 + 94 - t.h)); q.ampliada(2).salva(PREVIA + "/pedras.png") }
