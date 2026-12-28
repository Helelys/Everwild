// Objetos dos encontros (2026-12-27): toalha de piquenique e fogueira.
//   node art_src/characters/novo/encontros.mjs <pasta>
import { Tela } from "./base.mjs"
const K = "#2b1a24", s = process.argv[2]
// Toalha xadrez no chao, vista de cima e um pouco de frente (linhas inclinadas).
const W = 112, H = 60, t = new Tela(W, H), R = ["#8f2f3f", "#c2485a"], C = ["#d8c3a5", "#f3e6cf"]
for (let y = 0; y < H; y++) {
  const f = y / (H - 1), a = Math.round(10 - 9 * f), b = W - 1 - a
  for (let x = a; x <= b; x++) {
    const u = Math.floor(((x - a) / (b - a)) * 11.99), v = Math.floor(f * 6.99)
    const borda = y === 0 || y === H - 1 || x === a || x === b, luz = y < H - 4 ? 1 : 0
    t.p(x, y, borda ? K : u % 2 === 0 && v % 2 === 0 ? R[luz] : u % 2 === 0 || v % 2 === 0 ? (luz ? "#dd8f8f" : "#b56a70") : C[luz])
  }
}
// Fogueira: pedras em roda, lenha cruzada e chama em tres tons.
const f = new Tela(44, 52), P = ["#4a4657", "#6d6a7c", "#96939f"], L = ["#5a2f2a", "#8a4a30", "#b86f3c"]
const pedra = (cx, cy, r) => { for (let y = -r; y <= r; y++) for (let x = -r - 1; x <= r + 1; x++) { const d = (x / (r + 1)) ** 2 + (y / r) ** 2; if (d <= 1.15) f.p(cx + x, cy + y, d > 0.75 ? K : y < 0 && x < 1 ? P[2] : y < 1 ? P[1] : P[0]) } }
for (const [x, y] of [[13, 36], [22, 34], [31, 36]]) pedra(x, y, 4)
for (let i = 0; i < 24; i++) for (let k = 0; k < 5; k++) { f.p(10 + i, 38 + Math.round(i / 4) + k - 2, k === 0 || k === 4 ? K : L[3 - k]); f.p(33 - i, 38 + Math.round(i / 4) + k - 2, k === 0 || k === 4 ? K : L[3 - k]) }
const chama = (alt, larg, cor, base) => { for (let y = 0; y < alt; y++) { const u = y / alt, w = larg * Math.sqrt(1 - u) * (0.75 + 0.35 * Math.sin(u * 5 + 0.6)), cx = 21.5 + Math.sin(u * 4.2) * 2.6 * u; for (let x = Math.ceil(cx - w); x <= cx + w; x++) f.p(x, base - y, cor) } }
chama(34, 11, "#a63324", 41); chama(30, 9, "#e2662c", 41); chama(21, 6.4, "#f7a53a", 41); chama(12, 3.8, "#ffe59a", 41)
for (const [x, y] of [[6, 41], [37, 41], [12, 46], [22, 47], [32, 46]]) pedra(x, y, 4)
if (s) { t.salva(`${s}/toalha.png`); f.salva(`${s}/fogueira.png`); t.ampliada(6).salva(`${s}/_toalha.png`); f.ampliada(8).salva(`${s}/_fogueira.png`) }
