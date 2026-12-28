// Tela de criar personagem em pixel fino (1280x720, mostrada em 640x360): o sitio de dia, visto da porteira.
// Uso: node art_src/scenery/creator.mjs <pasta do jogo> [previa.png]
// Os paineis cobrem o meio (x 220 a 1060, y 100 a 620): o que importa fica nas beiradas.
import { mkdirSync } from "node:fs"
import { Tela, mix, acaso, ruido, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
const [, , R, previa] = process.argv, D = `${R}/art/ui/creator`, W = 1280, H = 720; mkdirSync(D, { recursive: true })
const feitas = {}, salva = (n, t) => { t.salva(`${D}/${n}.png`); feitas[n] = t }
const prende = (v, a, b) => Math.max(a, Math.min(b, v)), tom = (K, k) => K[prende(Math.round(k), 0, K.length - 1)]
const suave = (a, b, v) => { v = prende((v - a) / (b - a), 0, 1); return v * v * (3 - 2 * v) }
const onda = (x, s, L) => L.reduce((q, [e, a], i) => q + (ruido(x, 0, e, s + i) - 0.5) * 2 * a, 0)
const cor = (t, x, y) => { const i = (y * t.w + x) * 4; return "#" + [0, 1, 2].map((k) => t.d[i + k].toString(16).padStart(2, "0")).join("") }

// ---------------------------------------------------------------- nuvens de bom tempo: bolas com luz de cima, da esquerda
const NUV = ["#9cc0e4", "#b9d5ef", "#d3e6f7", "#e8f2fb", "#f8fbff", "#ffffff"]
const nuvem = (t, cx, base, w, h, s) => { const r = sorte(s), B = [], n = Math.round(w / 11)
  for (let i = 0; i < n; i++) { const u = (i + 0.5) / n * 2 - 1, alto = h * (1 - Math.abs(u) ** 1.7) * (0.55 + r() * 0.5); for (let y = 0; y < alto; y += 13) B.push([cx + u * w / 2 + (r() - 0.5) * 12, base - y, (9 + r() * 11) * (0.75 + 0.5 * (1 - Math.abs(u)))]) }
  for (const [x, y, q] of B.sort((a, b) => a[1] - b[1])) for (let j = Math.floor(y - q); j <= y + q; j++) for (let i = Math.floor(x - q); i <= x + q; i++) { const d = Math.hypot(i - x, j - y) + (ruido(i, j, 5, s) - 0.5) * 3; if (d > q || j > base + 4 + (ruido(i, 0, 14, s + 2) - 0.5) * 8 || !t.dentro(i, j)) continue
      const l = -((i - x) * 0.5 + (j - y) * 0.9) / q; t.p(i, j, tom(NUV, 3.1 + l * 1.9 - prende(1 - (base - j) / h, 0, 1) * 1.6 + (ruido(i, j, 9, s + 4) - 0.5) * 0.8)) } }
{ const t = new Tela(W, 460), P = ["#4f9be0", "#5ea7e6", "#70b3ea", "#83c0ee", "#98cdf1", "#aed9f3", "#c4e4f4", "#d8edf3", "#e6f3ee"]
  for (let y = 0; y < 460; y++) for (let x = 0; x < W; x++) { const v = y / 420 * 8 + onda(x, 3, [[190, 0.5], [60, 0.2]]) + (ruido(x, y * 4, 60, 5) - 0.5) * 0.7; let k = Math.floor(v * 2) / 2; const a = prende(Math.floor(k), 0, 8); t.p(x, y, k % 1 ? mix(P[a], P[Math.min(8, a + 1)], 0.5) : P[a]) }
  nuvem(t, 230, 330, 460, 200, 11); nuvem(t, 1080, 330, 500, 230, 23); nuvem(t, 620, 330, 420, 90, 31); salva("sky", t) }
{ const a = new Tela(200, 64); nuvem(a, 100, 52, 170, 38, 41); salva("cloud_big", a); const b = new Tela(120, 40); nuvem(b, 60, 32, 96, 20, 47); salva("cloud_small", b) }

// ---------------------------------------------------------------- paisagem
const t = new Tela(W, H), r = sorte(77)
const V = ["#1d4a30", "#2b6636", "#3f823c", "#5c9f42", "#82ba4c", "#b0d25c", "#d6e57e"]                    // capim
// serras com mata, da mais longe para a mais perto
const mata = (alt, K, n, q0, s, ate) => { const g = sorte(s), P = []; for (let x = 0; x < W; x++) for (let y = Math.round(alt(x)); y < ate; y++) t.p(x, y, K[1])
  for (let i = 0; i < n; i++) { const x = g() * (W + 40) - 20, v = g(); P.push([x, alt(x) + v * (ate - alt(x)), q0 * (0.7 + g() * 0.6)]) }
  for (const [x, y, q] of P.sort((a, b) => a[1] - b[1])) for (let j = -Math.ceil(q); j <= q; j++) for (let i = -Math.ceil(q * 1.15); i <= q * 1.15; i++) { const X = Math.round(x + i), Y = Math.round(y + j), d = Math.hypot(i / 1.15, j) + (ruido(X, Y, 3, s) - 0.5) * 2.4; if (d > q || Y >= ate || !t.dentro(X, Y)) continue; t.p(X, Y, tom(K, 2.1 - (i * 0.5 + j * 0.95) / q * 1.7 + (ruido(X, Y, 3.4, s + 3) - 0.5) * 1.4)) } }
const pico = (x, c, l, a) => { const u = 1 - Math.abs(x - c) / l; return u > 0 ? a * (u * u * (3 - 2 * u)) : 0 }
mata((x) => 330 - pico(x, 150, 330, 76) - pico(x, 1130, 380, 120) - pico(x, 760, 240, 26) + onda(x, 50, [[70, 10], [22, 4]]), ["#6c9cb0", "#7cabb6", "#8ebabc", "#a2c8c2", "#b8d6c8"], 900, 9, 61, 420)
mata((x) => 366 - pico(x, 0, 330, 62) - pico(x, 1270, 330, 70) + onda(x, 57, [[90, 10], [26, 5]]), ["#477f78", "#57917e", "#6ba484", "#84b78a", "#a2ca92"], 700, 11, 67, 430)
mata((x) => 400 + onda(x, 63, [[100, 9], [30, 5]]), ["#2b6248", "#3a764a", "#50904e", "#6fab56", "#96c464"], 420, 14, 71, 446)
// campina: faixas de claro e sombra que se alargam ao chegar perto
const chao = (x) => 424 + onda(x, 80, [[160, 9], [50, 3]])
const trilha = (y) => { const v = prende((y - 440) / 280, 0, 1); return [204 + v * 270 + Math.sin(v * 5) * 26, 5 + v * 96] }
const rio = (y) => { const v = prende((y - 438) / 282, 0, 1); return [742 + v * 250 + Math.sin(v * 4.4 + 0.6) * 74, 6 + v * 104] }
for (let x = 0; x < W; x++) for (let y = Math.round(chao(x)); y < H; y++) { const v = (y - 420) / 300, e = 22 + v * 60; t.p(x, y, tom(V, 3.9 - v * 1.1 + (ruido(x, y * 2.4, e, 200) - 0.5) * 2.3 + (ruido(x, y * 2, 8 + v * 8, 201) - 0.5) * 0.9)) }
// trilha de terra, com a beira comida pelo capim
const TERRA = ["#7c5836", "#966e43", "#b18752", "#caa267", "#e0bf84"], naTrilha = (x, y) => { const [c, m] = trilha(y); return Math.abs(x - c) < m + (ruido(x, y, 16, 90) - 0.5) * m * 0.7 + (ruido(x, y, 5, 91) - 0.5) * 5 }
for (let y = 446; y < H; y++) for (let x = 0; x < W; x++) if (naTrilha(x, y)) { const v = (y - 440) / 280; t.p(x, y, tom(TERRA, 2.6 + (ruido(x, y * 2.6, 26, 92) - 0.5) * 2.6 + (naTrilha(x, y - 3) ? 0 : -1.4) - v * 0.4)) }
// riacho: fundo, reflexo do ceu e riscos de luz
const AGUA = ["#22608a", "#2f79a4", "#4594ba", "#68b0cc", "#98cee0", "#d2eef2"], noRio = (x, y, f = 0) => { const [c, m] = rio(y); return Math.abs(x - c) < m + f + (ruido(x, y, 26, 95) - 0.5) * m * 0.36 }
for (let y = 438; y < H; y++) for (let x = 0; x < W; x++) if (noRio(x, y)) { const [c, m] = rio(y), v = (y - 438) / 282, f = ruido(x, y * 5, 14 + v * 26, 96); let k = 2.2 - (x - c) / m * 0.8 + (ruido(x, y * 3, 30, 97) - 0.5) * 1.6; if (f > 0.74) k = f > 0.83 ? 5 : 4; if (!noRio(x, y - 6 - v * 10)) k = 0.4; t.p(x, y, tom(AGUA, k)) }
const lamina = (x, y, n, k) => { const d = (r() - 0.5) * 0.8; for (let i = 0; i < n; i++) t.p(x + d * i, y - i, tom(V, k + (i > n - 2 ? 1 : i < 1 ? -1.6 : 0))) }
// celeiro ao longe: empena vermelha de frente e o lado em sombra
const celeiro = (x0, base) => { const VM = ["#5e1f22", "#842c2a", "#a83c32", "#c4523e", "#da6c4e"], TE = ["#3c4660", "#56637f", "#74839d", "#98a8bc"], BR = "#f0e4cc", w = 62, h = 40
  const topo = (i) => { const u = Math.abs(i - w / 2) / (w / 2); return u < 0.55 ? 34 - u / 0.55 * 13 : 21 - (u - 0.55) / 0.45 * 21 } // empena quebrada
  for (let i = 0; i < 40; i++) { const x = x0 + w + i, y = base - i * 0.16; for (let j = 0; j < h; j++) t.p(x, y - j, i % 6 === 5 ? VM[0] : VM[1]) }
  for (let j = 0; j < 36; j++) { const u = j < 14 ? 0.55 * j / 14 : 0.55 + 0.45 * (j - 14) / 22, a = x0 + w / 2 + u * (w / 2 + 3); for (let i = 0; i < 45; i++) t.p(a + i, base - h - 35 + j - i * 0.16, j < 2 ? TE[3] : i > 43 || j > 34 ? TE[0] : tom(TE, (j < 14 ? 2.2 : 1.3) - ((j + 1) % 6 === 0 ? 1 : 0))) }
  for (let i = 0; i < w; i++) { const a = topo(i); for (let j = 0; j < h + a; j++) t.p(x0 + i, base - j, tom(VM, 3.1 - i / w * 0.9 + (i % 6 === 5 ? -1.4 : i % 6 === 0 ? 0.6 : 0))) ; for (let k = 0; k < 4; k++) t.p(x0 + i, base - h - a + k - 1, k === 0 ? TE[3] : k === 3 ? TE[0] : BR) }
  for (const i of [0, 1, w - 2, w - 1]) for (let j = 0; j < h; j++) t.p(x0 + i, base - j, i > 5 ? "#c8b89c" : BR)
  const porta = (x, y, a, b) => { for (let j = 0; j < b; j++) for (let i = 0; i < a; i++) { const q = i < 2 || j < 2 || i >= a - 2 || Math.abs(i / a - j / b) < 0.05 || Math.abs(1 - i / a - j / b) < 0.05; t.p(x + i, y + j, q ? BR : VM[1]) } }
  porta(x0 + 17, base - 29, 14, 30); porta(x0 + 31, base - 29, 14, 30); for (let j = 0; j < 13; j++) for (let i = 0; i < 14; i++) t.p(x0 + 24 + i, base - 57 + j, i < 2 || j < 2 || i > 11 || j > 10 ? BR : j > 7 ? "#dcae4c" : "#3a1c20")
  for (let i = -6; i < w + 44; i += 2) lamina(x0 + i, base + 3 - (i > w ? (i - w) * 0.16 : 0), 3 + r() * 5, 3.2) }
celeiro(126, 452)
// cerca de tabua que acompanha o terreno
const MAD = ["#4a2f22", "#6e4830", "#8f6340", "#b08252", "#cda56e", "#e4c692"]
const cerca = (x0, x1, y0, y1, k, passo) => { const Y = (x) => y0 + (y1 - y0) * (x - x0) / (x1 - x0); for (const e of [0.42, 0.78]) for (let x = x0; x <= x1; x++) for (let j = 0; j < 7 * k; j++) t.p(x, Y(x) - 40 * k * e + j, tom(MAD, j < 1 ? 5 : j >= 7 * k - 1.2 ? 0 : 3 + (ruido(x, j * 5, 12, y0) - 0.5) * 2))
  for (let x = x0 + 6; x < x1; x += passo) { const m = 5 * k; for (let j = 0; j < 44 * k; j++) for (let i = -m; i <= m; i++) { if (j > 44 * k - 3 && Math.abs(i) > m - (j - 44 * k + 4)) continue; t.p(x + i, Y(x) + 2 - j, Math.abs(i) > m - 1 ? MAD[i < 0 ? 4 : 0] : tom(MAD, 3.4 - i / m * 1.2 + (ruido(i * 4, j, 11, x) - 0.5) * 1.6)) } for (let i = -m * 1.6; i < m * 1.8; i += 2) lamina(x + i, Y(x) + 4, 4 + r() * 8 * k, 3.4) } }
cerca(0, 118, 470, 462, 0.62, 28); cerca(1010, W, 470, 486, 0.72, 40)
// pedras: mureta do riacho e soltas
const PD = ["#5a4f4c", "#7c6d62", "#9f8d7a", "#bfac92", "#d9c9ac", "#efe4cb"]
const pedra = (x, y, a, b, s) => { for (let j = -Math.ceil(b); j <= b; j++) for (let i = -Math.ceil(a); i <= a; i++) { const u = i / a, v = j / b, d = u ** 4 + v ** 4 + (ruido(x + i, y + j, 5, s) - 0.5) * 0.35; if (d > 1) continue; t.p(x + i, y + j, d > 0.8 && (u > 0 || v > 0) ? PD[0] : tom(PD, 3 - v * 1.8 - u * 0.7 + (acaso(s, 1, 5) - 0.5) * 1.2 + (ruido(x + i, y + j, 6, s + 1) - 0.5))) } }
{ const P = []; for (let y = 446; y < H + 14;) { const v = (y - 438) / 282, a = 5 + v * 17, b = 3.4 + v * 9, [c, m] = rio(Math.min(y, H)); let xe = c - m, xd = c + m; while (noRio(Math.round(xe), Math.min(H - 1, Math.round(y)))) xe -= 2; while (noRio(Math.round(xd), Math.min(H - 1, Math.round(y)))) xd += 2; P.push([xe - a * 0.3, y, a, b], [xd + a * 0.4, y, a, b], [xd + a * 2.1, y + b * 0.4, a, b * 0.9]); y += b * 1.35 }
  P.sort((a, b) => a[1] - b[1]).forEach(([x, y, a, b], i) => pedra(Math.round(x + (r() - 0.5) * a * 0.4), Math.round(y), a * (0.85 + r() * 0.3), b, 300 + i)) }
for (const [x, y, a, b] of [[690, 664, 17, 10], [716, 672, 10, 7], [250, 652, 13, 8], [560, 700, 15, 9], [1246, 606, 16, 11]]) pedra(x, y, a, b, x)
// caixotes
const caixote = (x, y, w, h, p) => { const T = Math.round(p * 0.5); for (let j = 0; j < T; j++) { const f = j / T, a = Math.round((1 - f) * p * 0.45); for (let i = a; i < w + a; i++) t.p(x + i, y - h - T + j, j === 0 || i === a || i === w + a - 1 ? MAD[1] : (i - a) % Math.round(w / 4) === 0 ? MAD[1] : tom(MAD, 4.4 + (ruido(i, j * 5, 12, x) - 0.5) * 1.4)) }
  for (let i = 0; i < p * 0.45; i++) for (let j = 0; j < h; j++) t.p(x + w + i, y - j - Math.round(i / 0.9), i > p * 0.45 - 2 || j < 2 || j > h - 3 ? MAD[0] : j % Math.round(h / 3) < 1.5 ? MAD[0] : MAD[1])
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const e = Math.min(i, w - 1 - i, j, h - 1 - j), q = Math.max(5, w * 0.11), diag = Math.abs(i / w - (1 - j / h)) < 0.09; let k = 2.7 + (ruido(e < q && (i < q || i > w - q) ? i * 5 : i, e < q && (i < q || i > w - q) ? j : j * 5, 13, x + 3) - 0.5) * 1.8; if (e >= q && !diag) k = (h - j) % Math.round(h / 4) === 0 ? 0 : k - 0.8; if (e < q) k += 0.7; if (Math.abs(e - q) < 1 && !diag) k = 0.6; if (e === 0) k = j === h - 1 ? 5 : i === 0 ? 5 : 0; t.p(x + i, y - j, tom(MAD, k)) }
  for (const [a, b] of [[4, 4], [w - 6, 4], [4, h - 6], [w - 6, h - 6]]) { t.p(x + a, y - b, "#3a3440"); t.p(x + a + 1, y - b, "#3a3440"); t.p(x + a, y - b - 1, "#c8ccd8") }
  for (let i = -5; i < w + p * 0.45; i += 2) lamina(x + i, y + 5 - (i > w ? i - w : 0), 6 + r() * 9, 3.1) }
// capim solto (nao nasce na trilha nem na agua)
const T = []; for (let i = 0; i < 9000; i++) { const x = r() * W, v = r(); T.push([x, chao(x) + 2 + v * (H + 8 - chao(x)), v]) }
for (const [x, y, v] of T.sort((a, b) => a[1] - b[1])) { const X = Math.round(x), Y = Math.min(H - 1, Math.round(y)); if (naTrilha(X, Y) || noRio(X, Y, 12 + v * 44) || ruido(x, y * 1.8, 34, 210) < 0.44) continue; if (cor(t, X, Y)[1] > "8" && v < 0.2) continue; const n = 2 + v * 9 + r() * 4; for (let i = 0; i < 3; i++) lamina(x + i * 2 - 2, y, n * (i === 1 ? 1 : 0.7), 4 - v * 1.3 + (r() - 0.5) * 1.6) }
caixote(170, 580, 48, 36, 28); caixote(120, 672, 74, 56, 44)
// flores: miudas longe, com petalas perto; canteiros cheios nos dois cantos
const FL = [["#c83e5e", "#ee7088", "#ffb0b8"], ["#d8942c", "#f4c04c", "#fff0a0"], ["#7a5cc0", "#a488e0", "#d8c8fa"], ["#c0ccdc", "#f2f4f4", "#ffffff"], ["#d8643a", "#f48c54", "#ffc890"]]
const flor = (x, y, q, [a, b, c]) => { x = Math.round(x); y = Math.round(y); for (let k = 1; k < 5 + q * 3; k++) t.p(x, y + k, V[1]); if (q > 2) { for (const s of [-1, 1]) for (let k = 1; k < q + 2; k++) { t.p(x + s * k, y + q * 2 + 3 - k * 0.6, V[k > q ? 4 : 3]) } }
  if (q < 2) { for (const [i, j] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) t.p(x + i, y + j, b); t.p(x, y, "#fff0a0"); return }
  for (let j = -q * 2; j <= q * 2; j++) for (let i = -q * 2; i <= q * 2; i++) { const d = Math.hypot(i, j * 1.25), an = Math.atan2(j * 1.25, i), R = q * (1.35 + 0.42 * Math.cos(an * 5 + 1.57)); if (d > R) continue; t.p(x + i, y + j, d > R - 0.9 ? (i + j > 0 ? a : b) : i + j * 1.4 < -q * 0.5 ? c : b) }
  for (let j = -1; j <= (q > 2 ? 1 : 0); j++) for (let i = -1; i <= (q > 2 ? 1 : 0); i++) t.p(x + i, y + j, i + j > 0 ? "#c88428" : "#ffdc60") }
const moita = (x, y, q, s) => { for (let j = -q; j <= q * 0.5; j++) for (let i = -q * 1.5; i <= q * 1.5; i++) { const X = Math.round(x + i), Y = Math.round(y + j), d = Math.hypot(i / 1.5, j > 0 ? j * 2 : j) + (ruido(X, Y, 5, s) - 0.5) * q * 0.5; if (d > q) continue; t.p(X, Y, tom(V, 2.7 - (i * 0.3 + j) / q * 1.5 + (ruido(X, Y, 4, s + 1) - 0.5) * 2.6)) } }
for (const [x, y, q] of [[1180, 560, 20], [1262, 580, 22], [1130, 604, 18], [1210, 636, 24], [1268, 668, 26], [1150, 668, 22], [1206, 706, 26], [1100, 700, 18], [10, 580, 20], [70, 604, 16], [22, 650, 24], [78, 690, 22], [236, 694, 18], [20, 712, 24]]) moita(x, y, q, x)
{ const F = []; for (let i = 0; i < 1500; i++) { const x = r() * W, v = r(), y = chao(x) + 12 + v * (H - 20 - chao(x)), beira = Math.max(suave(300, 60, x), suave(1040, 1190, x)); if (r() > 0.06 + beira * 0.8) continue; F.push([x, y, v]) }
  for (const [x, y, v] of F.sort((a, b) => a[1] - b[1])) { const X = Math.round(x), Y = Math.round(y); if (naTrilha(X, Y) || noRio(X, Y, 18 + v * 60) || (X > 118 && X < 240 && Y > 420 && Y < 460) || (X > 116 && X < 228 && Y > 520 && Y < 672)) continue; const canteiro = Math.floor(ruido(x, y, 46, 230) * 9.9) % 5; flor(x, y, v < 0.22 ? 1 : v < 0.5 ? 2 : v < 0.8 ? 3 : 4, FL[r() < 0.65 ? canteiro : r() * 5 | 0]) } }
// arvores das beiradas: tronco com raizes e copa que sai do quadro
const CAS = ["#3a2420", "#56382c", "#74503a", "#94704c", "#b48f64", "#d2b284"], FOL = ["#1f4a2c", "#2f6c34", "#4a8c3a", "#6fac42", "#a0c94e", "#d2e474"]
const arvore = (tx, base, alto, gr, COPA, ox, oy, w, h, s) => { const cx = (y) => tx + Math.sin((y - alto) / 80 + s) * 6
  for (let y = alto; y < base + 5; y++) { const v = (y - alto) / (base - alto), pe = Math.max(0, v - 0.76) / 0.24, m = gr * (1.05 - v * 0.12) + pe * pe * gr * 0.95, c = cx(y); for (let x = Math.ceil(c - m); x <= c + m; x++) { const u = (x - c) / m; if (pe > 0.6 && Math.sin(x * 0.32 + s) > 1.6 - pe) continue; let k = 3.1 - u * 1.7 + (ruido(x * 1.9 + Math.sin(y / 17) * 4, y * 0.16, 6, s) - 0.5) * 2.2; if (ruido(x * 1.3 + Math.sin(y / 23) * 5, y * 0.13, 8, s + 1) > 0.7) k = 1; if (Math.abs(u) > 0.94) k = 0; if (y < alto + 90) k -= (alto + 90 - y) / 45; t.p(x, y, tom(CAS, k)) } }
  const cp = folhagem({ W: w, H: h, CX: w / 2, s, r: sorte(s), cor: FOL, folha: 1.35, passo: [27, 15], raio: [16, 6], copa: COPA })
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (cp.tem(x, y)) { let q = 1; for (const [a, b, c] of COPA) { const u = (x - a) / c / 1.1 + (ruido(x, y, 15, s + 2) - 0.5) * 0.5, v = (y - b) / c + (ruido(x, y, 12, s + 3) - 0.5) * 0.5; if (u * u + v * v < 1.1) q = (u * 0.5 + v * 0.95 + 0.62) / 1.7 } cp.p(x, y, mix(cor(cp, x, y), "#1c4a44", Math.round(prende(q * 0.62, 0, 0.55) * 9) / 9)) }
  t.cola(cp, ox, oy)
  for (let k = 0; k < 130; k++) { const v = k / 130; lamina(tx - gr * 2.4 + r() * gr * 4.8, base + 2 + v * 9, 5 + r() * 11, 3.6 - v * 0.5 + (r() - 0.5) * 1.4) } }
arvore(46, 520, 170, 19, [[120, 90, 92], [220, 130, 84], [50, 150, 80], [150, 190, 84], [270, 200, 56], [60, 240, 58], [200, 250, 50]], -80, -50, 360, 330, 81)
arvore(1222, 536, 170, 21, [[210, 80, 96], [110, 130, 84], [290, 130, 90], [70, 210, 60], [180, 200, 86], [290, 230, 70], [130, 270, 50], [230, 280, 48]].map(([a, b, c]) => [a + 40, b, c]), 960, -52, 420, 350, 93)
// tufos e flores bem na frente, nos cantos
for (let k = 0; k < 260; k++) { const x = k % 2 ? r() * 330 : W - r() * 150; if (!naTrilha(Math.round(x), H - 1) && !noRio(Math.round(x), H - 1, 40)) lamina(x, H + 4 - r() * 6, 14 + r() * 22, 2.6 + r()) }
for (const [x, y, q, c] of [[26, 676, 6, 3], [66, 696, 6, 1], [104, 688, 5, 0], [44, 642, 5, 2], [232, 694, 5, 3], [274, 702, 5, 4], [1250, 664, 6, 0], [1212, 692, 6, 3], [1262, 698, 6, 1], [1226, 640, 5, 2], [1176, 700, 5, 4]]) flor(x, y, q, FL[c])
salva("landscape", t)

if (previa) { const v = new Tela(W, H); v.cola(feitas.sky, 0, 0); v.cola(feitas.cloud_big, 520, 40); v.cola(t, 0, 0); v.salva(previa) }
console.log(Object.keys(feitas).join(" "))
