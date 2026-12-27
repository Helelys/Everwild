// Pedras de minerio e mira do canteiro em pixel fino. node ores.mjs <raiz do projeto> [previa.png]
import { mkdirSync } from "node:fs"
import { Tela, acaso, sorte } from "./tela.mjs"
import { PEDRA, bloco } from "./rocks.mjs"
const R = process.argv[2], PREVIA = process.argv[3], G = 6 // folga dos lados, para a sombra
// pedra em volta e tons do minerio: contorno, sombra funda, sombra, meio, claro, brilho
const MINERIO = {
  copper: { pedra: PEDRA.cinza, cor: ["#3a1a16", "#6e2f22", "#a34a2c", "#cf6b3c", "#f0965a", "#ffd9a0"], veio: [2, 4], cristal: false },
  emerald: { pedra: PEDRA.azul, cor: ["#0b2a26", "#0a5a40", "#0b8251", "#0cb258", "#34dc79", "#c4fbd2"], veio: [2, 4], cristal: true },
  obsidian: { pedra: ["#14101c", "#2c2638", "#433b50", "#5c5269", "#7d7289", "#a79cb0"], cor: ["#0c0916", "#1a1433", "#261b4a", "#3b2680", "#7a45d8", "#d9bcff"], veio: [4, 5], cristal: true },
}
// de tras para a frente, em px do mundo: p = pedra, m = minerio [x do meio, pe' (0 = chao), largura, altura, inclinacao em graus]
const FORMAS = [
  [20, 19, "p 10 0 17 12", "m 7 -5 7 9 -14", "m 13 -4 8 11 12"],
  [24, 21, "p 9 -3 15 13", "m 15 -4 8 13 14", "p 17 0 13 10", "m 6 -2 7 11 -16", "m 12 0 6 7 4"],
  [28, 28, "p 14 -6 18 16", "m 13 -11 9 14 -4", "p 6 0 12 13", "m 21 -8 7 12 20", "p 21 0 14 12", "m 13 -1 8 12 -6", "m 4 -5 6 9 -20"],
  [32, 31, "p 12 -8 17 16", "m 11 -14 9 15 -10", "p 22 -5 16 16", "m 20 -13 9 16 8", "p 7 0 13 12", "m 28 -7 6 10 24", "p 25 0 13 10", "m 15 0 9 14 0", "m 5 -5 6 9 -18"],
  [54, 45, "p 25 -16 26 20", "m 22 -24 12 19 -8", "p 41 -8 21 23", "m 34 -21 11 20 10", "p 12 -5 22 22", "m 44 -21 9 14 22", "p 27 -2 23 21", "m 9 -14 10 16 -18", "p 45 0 17 13", "m 27 -8 12 18 2", "p 14 0 15 10", "m 38 -1 9 13 10", "m 5 0 7 9 -14"],
  [56, 49, "p 28 -18 28 22", "m 26 -28 13 20 -4", "p 42 -9 22 24", "m 37 -24 11 20 14", "p 13 -7 22 24", "m 15 -24 11 18 -14", "p 28 -3 25 21", "m 49 -16 8 14 24", "m 7 -13 9 14 -22", "p 46 0 18 14", "m 28 -9 14 20 6", "p 12 0 18 12", "m 42 -2 9 14 8", "m 19 0 9 13 -8", "m 34 0 7 8 6"],
]
/** Cristal de seis lados visto de frente: tres faces compridas e a ponta cortada. */
function cristal(t, [cx, pe, w, h, ang], cor, s) {
  const b = new Tela(t.w, t.h), a = ang * Math.PI / 180, co = Math.cos(a), si = Math.sin(a), hw = w / 2, corte = w * 0.85, q1 = -0.3, q2 = 0.42
  for (let y = Math.floor(pe - h - w); y <= pe; y++) for (let x = Math.floor(cx - h); x <= cx + h; x++) {
    const dx = x - cx, dy = pe - y, u = (dx * co - dy * si) / hw, v = dx * si + dy * co, sobe = h - v
    if (sobe < 0 || v < -w || Math.abs(u) > 1 || sobe < Math.abs(u - 0.1) * corte) continue
    // a ponta: cada face vira para cima e clareia um tom
    const topo = sobe < corte * (0.75 + Math.abs(u - 0.1) * 0.35), face = u < q1 ? 4 : u < q2 ? 3 : 1
    let k = topo ? Math.min(5, face + 1) : face
    if (!topo && u > q1 && u < q2 && acaso(Math.floor((v + u * 5) / 5), 1, s) < 0.3) k = 2
    if (!topo && Math.abs(u - q1) < 1.1 / hw) k = 5
    if (v < h * 0.16 && k > 1) k--
    b.p(x, y, cor[k]) }
  b.contorno(cor[0]); t.cola(b, 0, 0) }
/** Veio: risco quebrado do minerio na frente da pedra. */
function veio(t, [cx, pe, w, h], cor, [e, c], r) {
  let x = Math.round(cx - w * 0.28 + r() * w * 0.2), y = Math.round(pe - h * (0.3 + r() * 0.35))
  for (let i = 0; i < w * 0.5; i++) { if (t.tem(x, y + 1) && t.tem(x, y)) { t.p(x, y, cor[c]); t.p(x, y + 1, cor[e]) } x += 1; const q = r(); if (q < 0.3) y -= 1; else if (q > 0.62) y += 1 } }
function minerio(nome, n) {
  const { pedra, cor, veio: tons, cristal: ponta } = MINERIO[nome], [w, h, ...itens] = FORMAS[n - 1], t = new Tela(w * 2 + G * 2, h * 2 + 10), r = sorte(n * 31 + nome.length)
  itens.forEach((item, i) => { const [tipo, ...v] = item.split(" "), [x, pe, l, a, ang] = v.map(Number), base = [G + x * 2, t.h - 3 + pe * 2], s = n * 100 + i * 7 + nome.length
    if (tipo === "p") { bloco(t, [...base, l * 2, a * 2], pedra, s); if (l > 11) veio(t, [...base, l * 2, a * 2], cor, tons, r) }
    // no pe' do cristal, lascas de pedra; o cobre e' um torrao com outro menor encostado
    else if (ponta) { cristal(t, [...base, l * 1.35, a * 2, ang], cor, s); const q = Math.max(6, l * 0.85), f = pe === 0 ? 0 : 2
      bloco(t, [base[0] - l * 0.55, base[1] + f, q, q * 0.75], pedra, s + 1); bloco(t, [base[0] + l * 0.5, base[1] + f, q * 1.15, q * 0.62], pedra, s + 2) }
    else { const y = base[1] - (pe === 0 ? 0 : a * 0.2), lado = ang > 0 ? -1 : 1
      bloco(t, [base[0], y, l * 2.2, a * 1.15], cor, s); bloco(t, [base[0] + lado * l * 0.95, y + (pe === 0 ? 0 : 1), l * 1.2, a * 0.65], cor, s + 1) } })
  t.contorno(pedra[0])
  const cx = t.w / 2 + 2, cy = t.h - 5, rx = t.w / 2 - 1, ry = 4 + n * 0.7
  for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (!t.tem(x, y) && ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 }
  return t }
/** Mira do canteiro: quatro cantos dourados e um brilho leve no meio. */
function mira() {
  const t = new Tela(36, 36), L = 9
  for (let i = 0; i < L; i++) for (let g = 0; g < 3; g++) { if (i + g < 1) continue // canto arredondado
    for (const [a, b] of [[i, g], [g, i]]) for (const [fx, fy] of [[0, 0], [1, 0], [0, 1], [1, 1]]) { const x = fx ? 33 - a : 2 + a, y = fy ? 33 - b : 2 + b
      t.p(x, y, g === 0 ? (fy ? "#f2b63d" : "#fff3b0") : g === 1 ? "#ffd95e" : fy ? "#c98a2b" : "#f2b63d") } }
  t.contorno("#3a2a12")
  for (let y = 2; y < 34; y++) for (let x = 2; x < 34; x++) if (!t.tem(x, y)) { t.p(x, y, "#fff299"); t.d[(y * 36 + x) * 4 + 3] = 26 }
  return t }

mkdirSync(`${R}/art/farm/ores`, { recursive: true })
const todas = Object.keys(MINERIO).map((m) => FORMAS.map((_, i) => { const t = minerio(m, i + 1); t.salva(`${R}/art/farm/ores/${m}_${i + 1}.png`); return t }))
const alvo = mira(); alvo.salva(`${R}/art/farm/plot_cursor.png`)
if (PREVIA) { const v = new Tela(520, 340); v.d.fill(Buffer.from([88, 150, 74, 255])); todas.forEach((l, j) => { let x = 4; for (const t of l) { v.cola(t, x, j * 112 + 110 - t.h); x += t.w + 4 } }); alvo.d.forEach((_, i) => { if (i % 4 === 3 && alvo.d[i] < 255) alvo.d[i] = 0 }); v.cola(alvo, 4, 4); v.ampliada(3).salva(PREVIA) }
