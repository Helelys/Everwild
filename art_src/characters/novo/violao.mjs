// Violao do Ravi pendurado na parede da taverna (2026-12-27): fim da historia dele.
//   node art_src/characters/novo/violao.mjs <pasta>
import { Tela } from "./base.mjs"
const K = "#2b1a24", M = ["#5a2f2a", "#8a4a30", "#b86f3c", "#dc9c56"], E = ["#3a2430", "#5b3a3a"], O = "#f0d9a0", W = 26, H = 62
const t = new Tela(W, H), cx = 12.5
// Meia largura do corpo em cada linha: dois bojos com cintura.
const corpo = (y) => { const a = (y - 34) / 7, b = (y - 48) / 10, r = (v, n) => (Math.abs(v) < 1 ? n * Math.sqrt(1 - v * v) : 0); return Math.max(r(a, 8.5), r(b, 11.5), y > 38 && y < 44 ? 7 : 0) }
for (let y = 26; y < 60; y++) { const w = corpo(y); for (let x = 0; x < W; x++) { const d = Math.abs(x - cx); if (d > w) continue; const borda = d > w - 1.2 || !corpo(y - 1) || !corpo(y + 1); t.p(x, y, borda ? K : d > w - 2.6 ? M[x < cx ? 1 : 0] : x < cx - 3 ? M[3] : x > cx + 5 ? M[1] : M[2]) } }
for (let y = 36; y < 43; y++) for (let x = 9; x < 17; x++) if ((x - cx) ** 2 + (y - 39) ** 2 < 11) t.p(x, y, (x - cx) ** 2 + (y - 39) ** 2 > 6 ? M[0] : K)
for (let y = 8; y < 36; y++) { t.p(10, y, K); t.p(15, y, K); for (let x = 11; x < 15; x++) t.p(x, y, y % 5 === 3 ? O : E[x < 13 ? 1 : 0]) }
for (let y = 1; y < 9; y++) { for (let x = 9; x < 17; x++) t.p(x, y, x === 9 || x === 16 || y === 1 || y === 8 ? K : M[x < 13 ? 2 : 1]); if (y === 3 || y === 6) { t.p(8, y, O); t.p(17, y, O) } }
for (let x = 9; x < 17; x++) { t.p(x, 51, K); t.p(x, 50, M[0]) }
for (let y = 10; y < 50; y++) { t.p(12, y, O); if (y > 35) t.p(14, y, O) }
t.p(12, 0, "#908f99"); t.p(13, 0, "#676473")
const s = process.argv[2]; if (s) { t.salva(`${s}/violao_parede.png`); t.ampliada(6).salva(`${s}/_violao.png`) }
