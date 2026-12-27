// Escada de pedra da montanha em pixel fino (48 x 48 no mundo). node mountain_stairs.mjs <raiz do projeto>
import { Tela, acaso, ruido } from "./tela.mjs"
const R = process.argv[2], W = 96, H = 96, t = new Tela(W, H), C = ["#1a1d2e", "#2d344c", "#444e68", "#636d84", "#8891a0", "#b6babd", "#d2d4d2"], V = ["#24482a", "#2f6334", "#437f3c", "#5fa24e", "#86c866"], N = 8, D = H / N
for (let y = 0; y < H; y++) for (let x = 10; x < W - 10; x++) { const q = y / D | 0, v = y % D, j = (x + q * 17 + (acaso(q, 1, 3) * 20 | 0)) % 31, k = Math.floor((x + q * 17 + (acaso(q, 1, 3) * 20 | 0)) / 31), tom = acaso(k, q, 4), n = ruido(x, y, 5, 5)
  let l = v < 1 ? 6 : v < 7 ? (tom < 0.3 ? 4 : 5) : v < 8 ? 3 : v < D - 1 ? 2 : 0; if (v > 0 && v < 7 && n > 0.72) l--; if (j === 0 && v < D - 1) l = v < 7 ? 3 : 1; if (v < 7 && Math.abs(x - 48) < 17 && n < 0.34 && l > 4) l = 4 // o meio e' gasto
  if (x < 14 && l > 2) l -= 2; t.p(x, y, C[l]) }
for (const x0 of [0, W - 11]) for (let y = 0; y < H; y++) for (let i = 0; i < 11; i++) { const q = y / 24 | 0, v = y % 24; let l = i === 0 || i === 10 || v === 23 ? 0 : v < 2 ? 6 : i < 3 ? 5 : i > 7 ? 2 : 4; if (l > 2 && ruido(x0 + i, y, 5, 6 + q) > 0.7) l--; if (x0 && l > 2 && i > 5) l--; t.p(x0 + i, y, C[l]) }
for (let k = 0; k < 90; k++) { const lado = acaso(k, 1, 7) < 0.5 ? 0 : 1, x = lado ? W - 13 - acaso(k, 2, 7) * 12 : 11 + acaso(k, 2, 7) * 12, q = acaso(k, 3, 7) * N | 0, y = q * D + D - 2; if (ruido(q * 9, lado * 40, 7, 8) < 0.5) continue; const h = 2 + acaso(k, 4, 7) * 5; for (let j = 0; j < h; j++) t.p(x + (acaso(k, 5, 7) - 0.5) * j * 0.8, y - j, V[j < 1 ? 0 : j < h * 0.6 ? 2 : 4]) }
for (const [x, y, w] of [[0, 21, 9], [86, 44, 10], [1, 70, 8], [85, 92, 11]]) for (let i = 0; i < w; i++) { const h = 3 + acaso(i, y, 9) * 5; for (let j = 0; j < h; j++) t.p(x + i, y + j - 2, V[j > h - 2 ? 0 : j < 1 ? 4 : 2]) }
t.salva(R + "/art/farm/mountain/stairs.png")
