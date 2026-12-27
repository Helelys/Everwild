// Coqueiros, pier, cabana, barco, placa, respingos e ondas da praia em pixel fino.
// node beach_props.mjs <raiz do projeto> [previa.png]
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const R = process.argv[2], { TOM, caixa, viga } = P, E = TOM.escura, T = TOM.tabua, lim = (v, a, b) => Math.max(a, Math.min(b, v))
const V = ["#12312a", "#1d4a30", "#2c6a35", "#43903c", "#69b445", "#a3d95c", "#d6f08a"], CA = ["#3a2018", "#5f3a25", "#855636", "#a97648", "#c99a62", "#e4c088"]
const AG = ["#143f6a", "#1b5684", "#236f9f", "#2e8ab4", "#46a8c4", "#74c8d0", "#a8e2dc", "#e2f8f0", "#ffffff"]
const apaga = (t, x, y) => { if (t.dentro(x, y)) t.d[(y * t.w + x) * 4 + 3] = 0 }

// ------------------------------------------------------------- coqueiros
/** Folha em arco: nervura que sobe e cai, com foliolos pendentes dos dois lados. */
function palma(W, H, cx, cy, ang, L, queda, tom, s) { const b = new Tela(W, H), n = L * 1.25 | 0, dx = Math.cos(ang), dy = Math.sin(ang), pt = (u) => [cx + dx * L * u * (1.08 - 0.2 * u * u), cy + dy * L * u * 0.8 - Math.abs(dx) * L * 0.34 * u + queda * u ** 2.2 * L]
  for (let i = 3; i <= n; i++) { const u = i / n, [x, y] = pt(u), [x2, y2] = pt(Math.min(1.05, u + 0.04)), q = Math.hypot(x2 - x, y2 - y) || 1, tx = (x2 - x) / q, ty = (y2 - y) / q, m = L * 0.27 * Math.sin(Math.PI * (0.1 + 0.84 * u)) ** 0.75
    if (i % 5 === 4 && u > 0.3) continue
    for (const lado of [-1, 1]) { let fx = tx * 0.62 - ty * lado * 0.8, fy = ty * 0.62 + tx * lado * 0.8 + 0.42; const f = Math.hypot(fx, fy); fx /= f; fy /= f; const comp = m * (0.84 + acaso(i, lado + 2, s) * 0.3), cima = -fy * 0.5 - fx * 0.32
      for (let j = 0; j < comp; j++) { const v = j / comp, l = 3 + tom + (cima > 0 ? 1 : cima < -0.35 ? -1 : 0) + (i % 5 === 3 ? -1 : i % 5 === 0 ? 0.7 : 0) + (v > 0.8 ? 0.6 : v < 0.2 ? -0.7 : 0); b.p(x + fx * j, y + fy * j + v * v * comp * 0.22, V[lim(Math.round(l), 1, 6)]) } } }
  for (let i = 0; i <= n; i++) { const [x, y] = pt(i / n); b.p(x, y, V[lim(4 + Math.round(tom), 2, 6)]); if (i < n * 0.5) b.p(x, y + 1, V[lim(2 + Math.round(tom), 1, 5)]) }
  b.contorno(V[0]); return b }
function coqueiro({ alt, inclina = 0, L, n = 9, cocos = 0, s, gros = 5 }) { const W = 140, H = 152, PE = 146, CX = 70, t = new Tela(W, H), r = sorte(s)
  const eixo = (v) => CX + inclina * (Math.sin(v * 1.9) * 0.72 + v * 0.28), topo = PE - alt, cx = eixo(1), cy = topo
  // moita e areia no pe'
  const tronco = new Tela(W, H); for (let y = topo; y <= PE; y++) { const v = (PE - y) / alt, c = eixo(v), m = gros * (0.72 + 0.28 * (1 - v)) + (v < 0.1 ? (0.1 - v) * 38 : 0), anel = (y + 400 - Math.round(v * 3)) % 7
    for (let x = Math.ceil(c - m); x <= c + m; x++) { const k = (x - c) / m, arco = Math.round(k * k * 1.6), a = (anel + arco) % 7; let l = k < -0.55 ? 4 : k < 0.1 ? 3 : k < 0.6 ? 2 : 1; if (a === 0) l = Math.max(0, l - 2); else if (a === 1) l = Math.min(5, l + 1); else if (ruido(x * 3, y, 5, s) > 0.72) l = Math.max(1, l - 1); if (v > 0.86) l = Math.max(0, l - 1); tronco.p(x, y, CA[l]) } }
  tronco.contorno(CA[0]); t.cola(tronco, 0, 0)
  // de tras para a frente: as de cima e de tras escuras, depois as laterais, por fim as claras
  const fs = []; for (let i = 0; i < n; i++) { const a = -Math.PI / 2 + (i + 0.5 - n / 2) / n * 6.2832 + (r() - 0.5) * 0.22, frente = Math.sin(a); fs.push([a, L * (frente < -0.7 ? 0.8 : frente > 0.75 ? 0.62 : 1) * (0.92 + r() * 0.14), frente]) }
  const solta = fs.map(([a, l, f]) => [a, l * 0.94, f]).sort((p, q) => q[2] - p[2])
  for (const [a, l] of solta) { const b = palma(W, H, cx, cy + 3, a + (Math.cos(a) > 0 ? -0.14 : 0.14), l * 0.9, 0.8, -1.5, s + Math.round(a * 50)); t.cola(b, 0, 0) }
  for (const [a, l, f] of fs.sort((p, q) => p[2] - q[2])) { if (f > 0.55) continue; const b = palma(W, H, cx, cy, a, l, 0.66 - f * 0.1, f < -0.5 ? -0.5 : Math.cos(a) < 0 ? 0.6 : 0, s + Math.round(a * 90)); t.cola(b, 0, 0) }
  const frutos = []; for (let i = 0; i < cocos; i++) frutos.push([cx - 8 + i * (16 / Math.max(1, cocos - 1)), cy + 7 + (i % 2 ? 3 : 0)])
  for (const [x, y] of frutos) for (let j = -5; j <= 5; j++) for (let i = -5; i <= 5; i++) { const d = Math.hypot(i, j * 0.95); if (d > 5.1) continue; const l = d > 4.2 ? 0 : i + j < -4 ? 5 : i + j < -1 ? 4 : i + j < 3 ? 3 : 2; t.p(x + i, y + j, ["#2c1610", "#4e2a1a", "#6f3f22", "#96592c", "#b9793c", "#e0ab64"][l]) }
  for (let j = -3; j <= 3; j++) for (let i = -4; i <= 4; i++) if (i * i / 16 + j * j / 9 <= 1) t.p(cx + i, cy + j, V[i + j < -1 ? 5 : i + j < 2 ? 4 : 2])
  // capim do pe'
  for (let i = -15; i <= 15; i += 1) { const h = (1 - Math.abs(i) / 17) * (4 + acaso(i, 5, s) * 8); for (let j = 0; j < h; j++) t.p(CX + i + (j / 6 * Math.sign(i) | 0), PE + 2 - (Math.abs(i) / 7 | 0) - j, V[j < 1 ? 0 : j < h * 0.45 ? 2 : j < h - 1 ? 3 : 5]) }
  return t }

// ------------------------------------------------------------------ pier
const estaca = (t, x, y, h, w = 9) => caixa(t, x, y, w, h, (i, j) => i === 0 || i === w - 1 || j === 0 ? E[0] : j < 4 ? (j === 1 ? T[5] : (i + j) % 4 === 0 ? T[3] : T[4]) : j === 4 ? E[0] : j > h - 7 ? (i < 3 ? "#5c8a5c" : j % 3 ? "#3c6448" : "#2a4a3a") : i < 3 ? T[4] : i < w - 3 ? T[2 + ((x + i) * 7 + (j >> 2) & 1)] : T[1])
const espuma = (t, x, y, w) => { for (let i = -2; i < w + 2; i++) { t.p(x + i, y + (i < 0 || i >= w ? -1 : 0), AG[7]); if (i % 3) t.p(x + i, y + 1, AG[5]) } }
/** Estrado: tabuas deitadas, cada uma com o seu tom, comprimento e pregos. */
function estrado(t, x, y, w, h, s, { falhas = [], C = T, torto = 2, L = 9 } = {}) { for (let q = 0; q * L < h; q++) { if (falhas.includes(q)) continue; const y0 = y + q * L, r = acaso(q, 1, s), a = Math.round(acaso(q, 2, s) * torto), b = Math.round(acaso(q, 3, s) * torto), hh = Math.min(L, h - q * L)
    for (let j = 0; j < hh; j++) for (let i = a; i < w - b; i++) { const n = ruido((x + i), (y0 + j) * 5, 13, s + q); let l = j === 0 ? 5 : j === hh - 1 ? 0 : j === hh - 2 ? 1 : r < 0.28 ? 2 : r > 0.76 ? 4 : 3; if (j > 0 && j < hh - 2) { if (n > 0.7) l++; else if (n < 0.27) l-- } if (i === a || i === w - b - 1) l = 0; t.p(x + i, y0 + j, C[lim(l, 0, 5)]) }
    for (const i of [a + 5, w - b - 6]) { t.p(x + i, y0 + 3, E[0]); t.p(x + i, y0 + 4, C[5]) }
    if (r > 0.6 && r < 0.72) for (let k = 0; k < 9; k++) t.p(x + w * 0.4 + k, y0 + 3 + (k > 4 ? 1 : 0), C[1]) } }
const VELHA = ["#2a1a16", "#4c352a", "#6b5040", "#876a54", "#a3876c", "#c4aa8a"]
function pier() { const t = new Tela(72, 252); for (const y of [30, 92, 154, 212]) for (const x of [0, 63]) { estaca(t, x, y, 34); espuma(t, x, y + 33, 9) }
  estrado(t, 8, 0, 56, 240, 21, { C: VELHA, falhas: [], torto: 4 })
  for (const [x, y, w] of [[14, 74, 22], [34, 182, 20]]) { caixa(t, x, y, w, 7, (i, j) => j === 6 || i === 0 || i === w - 1 ? E[0] : ["#174a74", "#1b5684", "#236f9f"][i + j & 1 && j > 2 ? 2 : j < 2 ? 0 : 1]) } // tabuas quebradas: a agua aparece
  caixa(t, 8, 240, 56, 6, (i, j) => j === 5 ? E[0] : VELHA[j < 2 ? 2 : 1]); for (const x of [2, 61]) { estaca(t, x, 222, 28); espuma(t, x, 249, 9) }
  for (let k = 0; k < 14; k++) t.p(3 + k * 0.1, 226 + k % 3, "#d8c090"); return t }
/** Pier novo do projeto da vila (72 x 148 no mundo): quebrado, em obra e pronto. */
function pierVila(fase) { const t = new Tela(144, 296), par = (y, a = true, b = true) => { for (const [x, ok] of [[32, a], [104, b]]) if (ok) { estaca(t, x, y, 26, 10); espuma(t, x, y + 25, 10) } }
  if (fase !== "new") { const obra = fase === "site"; for (const [x, y] of [[8, 184], [8, 268], [124, 184], [124, 268]]) { estaca(t, x, y, 26, 10); espuma(t, x, y + 25, 10) }
    if (obra) { estrado(t, 41, 0, 64, 131, 31, { torto: 1 }); par(28); par(88); par(148); for (const k of [0, 1, 2]) caixa(t, 52 + k * 3, 14 + k * 9, 42 - k * 2, 7, (i, j) => j === 0 ? "#ffe9b8" : j === 6 ? "#7a5228" : i < 2 ? "#c99a5c" : ruido(i, j * 4, 9, k) > 0.6 ? "#e8bc78" : "#d9a865"); t.grade(56, 96, "kkkkkkkk\nkaaaabbk\nkkkkkkkk\n...kk...\n...ek...\n...ek...\n...ek...\n...ek...\n...ek...", { k: E[0], a: TOM.ferro[5], b: TOM.ferro[3], e: T[4] }) }
    else { estrado(t, 41, 0, 64, 62, 31, { C: VELHA, falhas: [3], torto: 6 }); par(28); par(88, true, false); par(148)
      for (const [x, y, w, f] of [[52, 118, 46, 0.24], [60, 206, 30, -0.4]]) { for (let i = 0; i < w; i++) for (let j = 0; j < 7; j++) t.p(x + i, y + i * f + j, j === 0 ? VELHA[5] : j > 5 ? VELHA[0] : j > 3 ? VELHA[2] : VELHA[3 + (i >> 3 & 1)]); for (let i = -3; i < w + 3; i++) if (i % 5 > 1) t.p(x + i, y + i * f + 9, AG[6]) } }
    return t }
  estrado(t, 41, 0, 64, 192, 31, { torto: 1 }); for (const y of [28, 88, 148]) par(y); estrado(t, 10, 184, 124, 99, 47, { torto: 1 }); caixa(t, 10, 281, 124, 6, (i, j) => j === 5 ? E[0] : T[j < 2 ? 2 : 1])
  for (const x of [8, 126]) for (const y of [182, 266]) { estaca(t, x, y, 27, 10); espuma(t, x, y + 26, 10) }
  // balde, boia pendurada e corda enrolada
  caixa(t, 24, 200, 17, 16, (i, j) => { const F = TOM.ferro, m = j / 16 * 2.4; if (i < m || i > 16 - m) return null; return i < m + 1 || i > 15 - m || j === 15 || j === 0 ? F[0] : j < 5 ? (j < 2 ? F[4] : i % 5 ? AG[4] : AG[7]) : i < 6 ? F[5] : i < 11 ? F[4] : F[3] })
  for (let j = -9; j <= 9; j++) for (let i = -9; i <= 9; i++) { const d = Math.hypot(i, j); if (d > 9.4 || d < 3.6) continue; const f = Math.floor((Math.atan2(j, i) + 6.2832 + 0.4) / 1.5708) % 2; t.p(114 + i, 238 + j, d > 8.5 || d < 4.4 ? "#4a1c22" : f ? (i + j < -3 ? "#f28d78" : "#c43d3f") : i + j < 2 ? "#fff6e4" : "#d8cbb8") }
  for (let k = 0; k < 260; k++) { const a = k * 0.17, d = 2 + k * 0.032; t.p(32 + Math.cos(a) * d, 262 + Math.sin(a) * d * 0.7, (k / 9 | 0) % 2 ? "#e4cc94" : "#a88850") }
  return t }

// ---------------------------------------------------------------- cabana
function rede(t, x, y, w, h, s) { for (let i = 0; i < w; i++) for (let j = 0; j < h + Math.sin(i / w * 3.14) * 7; j++) if ((i + j) % 6 === 0 || (i - j + 600) % 6 === 0) t.p(x + i, y + j, i + j < w ? "#e6e2cc" : "#b4b09c"); for (let i = 0; i < w; i++) t.p(x + i, y + (Math.sin(i / w * 3.14) * 2 | 0), "#a88850"); for (let i = 3; i < w; i += 9) t.grade(x + i, y + h + Math.sin(i / w * 3.14) * 7 | 0, ".a.\nabb\n.c.", { a: "#f28d78", b: "#c43d3f", c: "#741d2c" }) }
function cabana() { const g = 12, t = new Tela(180, 164), C = ["#241812", "#46332a", "#66503f", "#856b53", "#a3886a", "#c4ab86"], P0 = 158
  P.tabuas(t, g + 10, g + 145, 74, P0 - 6, 5, C, 10); viga(t, g + 6, 72, 7, P0 - 74, 1); viga(t, g + 142, 72, 7, P0 - 74, 2); viga(t, g + 6, P0 - 8, 143, 8, 3)
  // remendos, frestas e nos de corda
  for (const [x, y, w, h] of [[g + 72, 128, 30, 9], [g + 14, 92, 21, 8]]) { caixa(t, x, y, w, h, (i, j) => i === 0 || i === w - 1 || j === h - 1 ? E[0] : j === 0 ? T[5] : ruido(i, j * 5, 9, x) > 0.6 ? T[4] : T[3]); t.p(x + 3, y + 3, E[0]); t.p(x + w - 4, y + 3, E[0]) }
  P.porta(t, g + 38, 104, 28, P0 - 104, ["#1c2a34", "#2c4654", "#3c6272", "#4f7c8a", "#6c9ca6", "#9cc4c4"], { s: 4 })
  P.janela(t, g + 84, 98, 28, 24, { C: E }); rede(t, g + 116, 88, 28, 38, 1)
  P.telhado(t, [g + 16, g + 138, 14], [g - 6, g + 161, 78], ["#2a1c18", "#4d382c", "#6b5140", "#876a52", "#a58868", "#c8ac84"], 23, { fiada: 11, larg: 18, musgo: 0.16 })
  for (const [x, y, w, a] of [[g + 24, 40, 32, 0.12], [g + 98, 30, 36, -0.1], [g + 64, 56, 24, 0]]) for (let i = 0; i < w; i++) for (let j = 0; j < 9; j++) t.p(x + i, y + i * a + j, i === 0 || i === w - 1 || j === 8 ? E[0] : j === 0 ? T[5] : (i === 3 || i === w - 4) && j === 4 ? E[0] : T[3 + (ruido(i, j * 5, 9, x) > 0.6 ? 1 : 0)]) // tabuas pregadas nos buracos
  P.sombraEm(t, g + 6, g + 148, 84, 9)
  // peixe de madeira na empena da porta, boias, vara e caixote
  t.grade(g + 41, 86, "......kkkkk......k\n....kkaaabbkk..kkbk\n..kkaaaabbbbbkkabbk\n.kaakaabbbbbbbbabck\n.kaaaabbbbbbbccbbck\n..kkbbbbbbccckkbcck\n....kkccccckk..kkck\n......kkkkk......k", { k: E[0], a: "#f0d8a0", b: "#cfa765", c: "#96703c" })
  for (const [x, y, c] of [[g + 14, 108, 0], [g + 22, 118, 1]]) { for (let j = -7; j <= 7; j++) for (let i = -5; i <= 5; i++) { const d = (i / 5.4) ** 2 + (j / 7.4) ** 2; if (d > 1) continue; t.p(x + i, y + j, d > 0.74 ? "#3a1a1c" : Math.abs(j) < 2 ? (i < 0 ? "#fff6e4" : "#d8cbb8") : c ? (i + j < -1 ? "#8cc8d4" : "#4f94a8") : i + j < -1 ? "#f28d78" : "#c43d3f") } for (let k = 0; k < 9; k++) t.p(x + (k & 1), y - 8 - k, "#a88850") }
  caixa(t, g + 112, 136, 30, 24, (i, j) => i === 0 || i === 29 || j === 23 || j === 0 ? E[0] : i < 4 || i > 25 ? T[i < 2 || i === 26 ? 5 : 3] : j < 8 ? null : j % 8 === 0 ? T[5] : j % 8 === 7 ? T[1] : T[3])
  for (const [x, a] of [[g + 118, 0], [g + 126, 1], [g + 133, 0]]) t.grade(x, 133 + a, ".kkk.\nkaabk\nkakbk\nkaabk\nkabbk\nkabck\nkabck\nkbbck", { k: "#26384a", a: "#cfe6ee", b: "#8fb4c8", c: "#5c86a0" })
  t.contorno("#241812"); P.sombraChao(t, g - 8, g + 164, 150, 163); return t }

// ----------------------------------------------------------- barco e placa
function barco() { const W = 60, H = 92, t = new Tela(W, H), meia = (y) => { const v = (y - 3) / 84; return 23 * Math.sin(Math.PI * lim(v * 0.86 + 0.1, 0, 1)) ** 0.62 * (v < 0 || v > 1 ? 0 : 1) }
  for (let y = 3; y < 88; y++) { const m = meia(y); for (let x = Math.ceil(30 - m); x <= 30 + m; x++) { const b = m - Math.abs(x - 30), e = x < 30; let c
      if (b < 1) c = E[0]; else if (b < 5) c = b < 2 ? T[e ? 5 : 3] : b < 4 ? T[e ? 4 : 2] : E[0]; else { const q = (x + 200) % 7, n = ruido(x * 5, y, 9, 3); c = q === 0 ? E[1] : [E[2], E[3], E[4]][n > 0.66 ? 2 : n < 0.3 ? 0 : 1]; if (x - (30 - m) < 9) c = q === 0 ? E[0] : E[2] } t.p(x, y, c) } }
  for (const y of [24, 48, 70]) { const m = meia(y) - 3; caixa(t, 30 - m | 0, y, m * 2 + 1 | 0, 9, (i, j) => j === 8 ? E[0] : j === 7 ? T[1] : j === 0 ? T[5] : ruido(i, j * 5, 11, y) > 0.62 ? T[4] : T[3]) }
  for (const l of [-1, 1]) { const x0 = 30 + l * 10; for (let j = 0; j < 50; j++) for (let k = 0; k < 3; k++) t.p(x0 + l * j * 0.12 + k, 20 + j, ["#e8c890", "#c49c60", "#7a5830"][k]); caixa(t, x0 + l * 6 - 2 | 0, 64, 8, 15, (i, j) => i === 0 || i === 7 || j === 14 ? E[0] : i < 3 ? "#f0d8a0" : "#c49c60") } // remos
  for (let k = 0; k < 70; k++) { const a = k * 0.32, d = 2 + k * 0.055; t.p(30 + Math.cos(a) * d, 40 + Math.sin(a) * d * 0.6, k % 9 < 5 ? "#e4cc94" : "#a88850") }
  for (let k = 0; k < 9; k++) { t.p(30 - k * 0.1, 3 - k * 0.3, "#d8c090") } return t }
function placa() { const t = new Tela(48, 56); viga(t, 20, 14, 8, 38, 2); caixa(t, 2, 4, 44, 25, (i, j) => { const q = j / 8 | 0, v = j % 8, a = [0, 2, 1][Math.min(2, q)]; if (i < a || i > 43 - (2 - a) || j > 23) return j === 24 && i > 1 && i < 42 ? E[0] : null; return i === a || i === 43 - (2 - a) || j === 0 ? E[0] : v === 7 ? E[0] : v === 0 || j === 1 ? T[5] : ruido(i, j * 5, 9, q) > 0.64 ? T[4] : ruido(i, j * 5, 9, q) < 0.3 ? T[2] : T[3] })
  t.grade(17, 7, "...kkkkkk...\n..kaaaabbk..\n.kaaaabbbck.\n.kaaaabbbck.\n.kakkabkkck.\n.kakkabkkck.\n.kaaakkbbck.\n..kaabbbck..\n..kakbkbck..\n..kakbkbck..\n...kkkkkk...", { k: "#3a241c", a: "#f4ead0", b: "#d8c8a4", c: "#a8946c" })
  for (const [x, y] of [[6, 8], [40, 8], [6, 23], [40, 23]]) t.p(x, y, E[0]); for (let i = -9; i <= 9; i++) for (let j = 0; j < 3 + acaso(i, 1, 3) * 6 * (1 - Math.abs(i) / 11); j++) t.p(24 + i, 53 - j, V[j < 2 ? 1 : 3]); return t }

// ----------------------------------------------------- respingos e ondas
const bolha = (t, x, y, q) => { for (let j = -Math.ceil(q); j <= q; j++) for (let i = -Math.ceil(q); i <= q; i++) { const d = Math.hypot(i, j); if (d <= q) t.p(x + i, y + j, d > q - 1 && i + j > q * 0.5 ? AG[5] : i + j > q * 0.55 ? AG[7] : AG[8]) } }
function respingo(q) { const t = new Tela(96, 64), r = sorte(9), u = q / 5, B = 52 // gotas em arco que sobem e caem
  for (let k = 0; k < 34; k++) { const a = -Math.PI * (0.12 + 0.76 * r()), v = 22 + r() * 26, fase = u + r() * 0.16, x = 48 + Math.cos(a) * v * (0.35 + fase) * 1.1, y = B + Math.sin(a) * v * Math.sin(Math.min(1, fase) * Math.PI) * 1.05, tam = (1 - Math.abs(u - 0.4)) * (1.4 + r() * 3.4); if (tam > 0.7 && y < B + 3) bolha(t, x, y, tam) }
  const m = 16 + u * 28; for (let x = -m; x <= m; x++) { const h = (1 - (x / m) ** 2) * (7 - u * 5) + ruido(x + 200, q, 5, 3) * 4 - u * 2; for (let j = 0; j < h; j++) t.p(48 + x, B + 3 - j, j < 1 ? AG[5] : ruido(x + 200, j + q * 7, 4, 4) > 0.72 ? AG[6] : AG[8]) }
  return t }
function onda(q) { const t = new Tela(128, 72), u = q / 8, base = (i, v) => Math.round(62 - v * v * 9 + (ruido(i + 300, 2, 19, 11) - 0.5) * 5), força = Math.sin(Math.PI * Math.min(1, u * 1.02 + 0.1)), alto = 17 * força, meia = 44 + u * 12, quebra = lim((u - 0.22) * 1.7, 0, 1)
  for (let i = -meia; i <= meia; i++) { const v = i / meia, h = alto * (1 - v * v) ** 0.8 * (0.9 + ruido(i + 300, 1, 17, 5) * 0.2), B = base(i, v), cr = 1.5 + quebra * 8 * (1 - v * v) + ruido(i + 300, q * 3, 6, 6) * 4 * força; if (h < 1.5) continue; const desvio = (y) => (y / 40) * 7
    for (let y = 0; y < h; y++) { const k = y / h, veio = ruido(i + 300 + y * 0.8, y * 2.6 + q * 5, 12, 7); let l = k < 0.35 ? 1 : k < 0.65 ? 2 : k < 0.85 ? 3 : 4; if (veio > 0.68) l += 1; else if (veio < 0.24) l -= 1; t.p(64 + i + desvio(y), B - y, AG[lim(l, 1, 6)]) }
    for (let y = -2; y < cr; y++) t.p(64 + i + desvio(h - y), B - h + y, y > cr - 2 ? AG[6] : ruido(i + 300, y * 1.6 + q * 4, 5, 8) > 0.74 ? AG[6] : AG[8]) }
  const r = sorte(3 + q); for (let k = 0; k < 22 * quebra * força; k++) bolha(t, 64 + (r() - 0.5) * meia * 1.5, 60 - alto - 2 - r() * 9 + Math.abs(r() - 0.5) * 12, 0.8 + r() * 2)
  for (let i = -meia; i <= meia; i++) { const v = i / meia, B = base(i, v), n = ruido(i + 300, q * 2, 7, 9) - v * v * 0.25; if (n > 0.36 + (1 - força) * 0.22) for (let j = 0; j < 1 + quebra * 5 * n; j++) t.p(64 + i, B + 2 - j, j < 1 ? AG[6] : AG[8]) }
  return t }

const O = {}
// [altura, inclinacao, tamanho da folha, folhas, cocos]: 0-5 com cocos, 6-9 sem
for (const [k, [alt, inclina, L, n, cocos, gros]] of [[92, 0, 50, 9, 4], [84, 13, 48, 9, 3], [88, -14, 49, 9, 4], [66, 5, 44, 9, 3], [72, -22, 45, 9, 3], [98, 8, 47, 9, 4], [80, 10, 47, 9, 0], [62, -6, 42, 9, 0], [90, -8, 48, 9, 0], [46, 4, 36, 9, 0, 4]].entries()) O[`beach/palm_${k}`] = () => coqueiro({ alt, inclina, L, n, cocos, gros, s: 100 + k * 17 })
O["beach/fisher_shack"] = cabana; O["beach/pier"] = pier; O["beach/boat"] = barco; O["beach/sign"] = placa
for (const f of ["broken", "site", "new"]) O[`village/pier_${f}`] = () => pierVila(f)
for (let q = 0; q < 6; q++) O[`beach/splash_${q}`] = () => respingo(q)
for (let q = 0; q < 8; q++) O[`beach/wave_${q}`] = () => onda(q)
const v = new Tela(1100, 900); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, y > 330 ? (y > 640 ? "#236f9f" : "#236f9f") : "#e4c997"); let x = 4, y = 4, a = 0
for (const [n, f] of Object.entries(O)) { const t = f(); t.salva(`${R}/art/farm/${n}.png`); if (x + t.w > v.w) { x = 4; y += a + 4; a = 0 } v.cola(t, x, y); x += t.w + 4; a = Math.max(a, t.h) }
if (process.argv[3]) v.recorte(0, 0, 1100, Math.min(900, y + a + 4)).salva(process.argv[3])
