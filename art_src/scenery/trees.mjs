// Arvores em pixel fino. node trees.mjs <pasta de saida> [previa.png]
// `_b` = segundo desenho da mesma arvore, para as espelhadas no mapa (a luz vem sempre da esquerda).
import { Tela, acaso, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
const TR = ["#2c1a20", "#4f3520", "#6b4a2f", "#855e3b", "#a67c50"]
const W = 112, H = 108, CX = 56, CH = 104
/** Copa do salgueiro: cupula redonda de onde caem mechas compridas, as de tras (escuras) primeiro. */
function cortinas({ s, cor, r }) {
  const t = new Tela(W, H)
  // [mechas, meia largura, altura do topo, altura da cupula, fim, tom, largura da mecha]
  for (const [n, meia, y0, cup, fim, tom, larg] of [[13, 41, 24, 22, 80, -1.7, 5.5], [10, 45, 14, 30, 82, 0, 5.8], [8, 35, 11, 24, 66, 0.5, 5.6], [6, 24, 9, 16, 50, 0.9, 5.4], [3, 11, 7, 6, 35, 1.3, 5.2]]) {
    const ordem = [...Array(n).keys()].map((i) => (i + 0.5) / n * 2 - 1).sort((p, q) => Math.abs(q) - Math.abs(p))
    for (const u0 of ordem) { const u = u0 + (r() - 0.5) * 0.06, b = new Tela(W, H), y1 = y0 + cup * (1 - Math.sqrt(Math.max(0, 1 - u * u))), y2 = fim + (r() - 0.5) * 15, fase = r() * 6
      for (let y = Math.floor(y1); y <= y2; y++) { const v = (y - y1) / (y2 - y1), c = CX + u * meia * (0.8 + 0.2 * Math.sin(Math.min(1, v * 2) * 1.57)) + Math.sin(v * 3.4 + fase) * 1.2
        const m = larg * Math.min(1, 0.45 + v * 3) * (1 - Math.max(0, v - 0.35) ** 1.3 * 1.25)
        for (let x = Math.ceil(c - m); x <= c + m; x++) { const j = (x - c) / Math.max(1, m), fio = Math.round((x - c) + 20), ponta = acaso(fio, 1, s + Math.round(u * 50)) * 7; if (y > y2 - ponta) continue
          const passo = (y - Math.abs(x - c) * 1.6 + fase * 3 + 70) % 7, sorteio = acaso(Math.floor((y - Math.abs(x - c) * 1.6 + fase * 3 + 70) / 7), x < c ? 1 : 2, s + Math.round(u * 90)) // pares de folhas em V
          let k = 3.5 + tom - v * 1.7 - u * 0.6 - j * 0.75 + (passo < 1.2 ? -1.1 : passo > 4.6 ? 0.5 : 0) + (sorteio - 0.5) * 1.1
          b.p(x, y, cor[Math.max(1, Math.min(5, Math.round(k)))]) } }
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (t.tem(x, y) && !b.tem(x, y) && (b.tem(x - 1, y) || b.tem(x + 1, y) || b.tem(x, y - 1))) t.p(x, y, cor[tom > 0.6 ? 1 : 0]) // sombra em volta da mecha da frente
      t.cola(b, 0, 0) } }
  t.contorno(cor[0]); return t }
/** Neve por cima da copa e pingentes de gelo embaixo. */
function gela(cp, s, r) {
  const tem = (x, y) => cp.tem(x, y), marca = []
  for (let x = 1; x < W - 1; x++) { let v = 0; for (let y = 0; y < H; y++) { if (!tem(x, y)) { v = 0; continue } v++; const n = 4 + acaso(x >> 2, y >> 4, s) * 5 + acaso(x, 3, s) * 2; if (v > 1 && v <= n && y < 74) marca.push([x, y, v > n - 1.6 ? "#a9c9ec" : v > n * 0.6 ? "#d6e8f8" : "#f8fdff"]) } }
  for (const [x, y, c] of marca) cp.p(x, y, c)
  for (let i = 0; i < 15; i++) { const x = CX - 36 + Math.round(i * 5.1 + r() * 3); let y = H - 1; while (y > 40 && !tem(x, y)) y--; if (y <= 40) continue; const n = 3 + (r() * 5 | 0); for (let k = 0; k < n; k++) { cp.p(x, y + k, k < n - 1 ? "#e8f6ff" : "#a9d4f4"); if (k < n - 2) cp.p(x + 1, y + k, "#86b4e2") } } }
function arvore({ s, cor, copa, tronco = TR, galhos = 1, casca, chorao, neve }) {
  copa = copa.map(([x, y, q]) => [x + CX - 52, y, q]) // fichas escritas com o centro em 52
  const t = new Tela(W, H), r = sorte(s)
  // tronco com raizes
  const tr = new Tela(W, H)
  for (let y = 62; y <= CH; y++) { const v = (y - 62) / (CH - 62), pe = Math.max(0, v - 0.72) / 0.28, m = 6.2 + pe * pe * 8 + (1 - v) * 1.2, bal = Math.sin(v * 3) * 1.6
    for (let x = Math.ceil(CX + bal - m); x <= CX + bal + m; x++) { const u = (x - CX - bal) / m, fib = Math.sin(x * 1.9 + Math.sin(y * 0.16) * 2.2) ; if (pe > 0.6 && Math.abs(Math.sin(x * 0.55 + 0.7)) < (pe - 0.6) * 0.9) continue
      let k = u < -0.55 ? 3 : u < 0.1 ? 2 + (fib > 0.6 ? 1 : fib < -0.7 ? -1 : 0) : u < 0.62 ? 2 - (fib > 0.35 ? 1 : 0) : 1; if (y < 76) k = Math.max(0, k - 1); tr.p(x, y, tronco[k]) } }
  if (casca) for (let i = 0; i < 9; i++) { const x = CX - 5 + (r() * 9 | 0), y = 72 + (r() * 27 | 0); for (let k = 0; k < 2 + r() * 3; k++) tr.p(x + k, y, casca) }
  if (galhos) for (const [x1, y1, w] of [[CX - 20, 54, 3], [CX + 21, 52, 3]]) for (let i = 0; i <= 26; i++) { const u = i / 26, x = CX + (x1 - CX) * u, y = 72 + (y1 - 72) * u; for (let k = 0; k < w; k++) tr.p(x, y + k, tronco[k === 0 ? 3 : k === w - 1 ? 1 : 2]) }
  tr.contorno(TR[0]); t.cola(tr, 0, 0)
  const cp = chorao ? cortinas({ s, cor, r }) : folhagem({ W, H, CX, s, cor, copa, r })
  if (neve) gela(cp, s, r)
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (t.tem(x, y) && !cp.tem(x, y) && [1, 2, 3, 4].some((k) => cp.tem(x, y - k))) t.p(x, y, tronco[0]) // copa escurece o tronco
  t.cola(cp, 0, 0)
  // sombra da copa no chao, meio transparente
  for (let y = 88; y < H; y++) for (let x = 0; x < W; x++) if (!t.tem(x, y) && ((x - CX - 3) / 34) ** 2 + ((y - 98) / 9) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * W + x) * 4 + 3] = 72 }
  return t }
const redonda = [[36, 36, 18], [68, 36, 18], [52, 28, 20], [27, 52, 16], [77, 52, 16], [52, 48, 24], [38, 62, 17], [67, 62, 17], [52, 66, 14], [40, 40, 14], [62, 38, 13]]
const larga = [[52, 30, 18], [33, 38, 18], [71, 38, 18], [25, 53, 14], [79, 53, 14], [52, 46, 23], [34, 60, 17], [70, 60, 17], [53, 62, 15], [36, 40, 13], [66, 42, 13]]
const alta = [[52, 26, 17], [39, 36, 17], [65, 36, 17], [30, 52, 17], [74, 52, 17], [52, 44, 21], [40, 64, 16], [64, 64, 16], [52, 68, 13], [46, 32, 12], [62, 48, 12]]
export const TODAS = {
  spring_cherry: { s: 5, copa: redonda, cor: ["#5c1c40", "#99305a", "#c94f78", "#e87ba6", "#f7aec8", "#ffdfe6"] },
  spring_jacaranda: { s: 8, copa: larga, cor: ["#2a1c52", "#46357e", "#6450a8", "#8672cc", "#ab9ae6", "#d6caf8"] },
  spring_birch: { s: 13, copa: alta, cor: ["#1f3f2a", "#346a38", "#559246", "#7cb556", "#a6d26c", "#d2ec98"], tronco: ["#3a3440", "#8b8794", "#c2bec4", "#e2dfdc", "#f8f5ee"], casca: "#4c4654" },
  summer_oak: { s: 21, copa: larga, cor: ["#122c22", "#1d4a30", "#2c6a3c", "#418a48", "#62aa56", "#98cc70"] },
  summer_willow: { s: 24, copa: redonda, chorao: 1, galhos: 0, cor: ["#1c3c22", "#2f6232", "#478640", "#66a64c", "#90c660", "#c4e688"] },
  autumn_maple: { s: 31, copa: redonda, cor: ["#54181c", "#8e2c20", "#c44a24", "#e87430", "#fca048", "#ffd684"], outra: { copa: alta, cor: ["#5c3014", "#965018", "#c87a20", "#eaa430", "#fcca50", "#fff09c"] } },
  winter_frost: { s: 37, copa: larga, neve: 1, cor: ["#1c2850", "#2c4480", "#406aac", "#5c92d0", "#88bce8", "#c4e4fa"], outra: { copa: redonda, cor: ["#1c3450", "#2c5678", "#447ea0", "#64a6c0", "#94ccdc", "#ccf0f4"] } },
}
const nomes = Object.keys(TODAS), v = new Tela(W * nomes.length, H * 2)
nomes.forEach((n, i) => { const f = { ...TODAS[n], ...TODAS[n].outra }, b = arvore({ ...f, s: f.s + 40, copa: f.copa.map(([x, y, q]) => [104 - x, y, q]) }); b.salva(`${process.argv[2]}/${n}_b.png`); v.cola(b, i * W, H); const t = arvore(TODAS[n]); t.salva(`${process.argv[2]}/${n}.png`); v.cola(t, i * W, 0) })
if (process.argv[3]) v.ampliada(3).salva(process.argv[3])
