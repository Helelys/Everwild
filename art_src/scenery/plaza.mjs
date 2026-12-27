// Calcamento da praca da vila em pixel fino. node plaza.mjs <raiz do projeto> [previa.png]
// Mesmo tamanho e mesma roda de pedras (centro da fonte) do piso antigo, em dobro.
import { Tela, abre, acaso, ruido, sorte } from "./tela.mjs"
const R = process.argv[2], S = 20261229, velho = abre(R + "/assets/town/plaza_floor.png"), W = velho.w * 2, H = velho.h * 2, t = new Tela(W, H)
const C = ["#5c4a44", "#7c6a62", "#93847b", "#a69a90", "#b7aca1", "#c9beb1", "#dccfbd"], Q = ["#5f4636", "#83634c", "#957a66", "#a88e7a", "#b9a18c", "#cbb69f", "#dccab2"], V = ["#2b5a30", "#3f7a38", "#57964a", "#6fb35a"]
const RODA = [288, 232, 124, 92], ANEIS = [0.2, 0.44, 0.68, 0.93, 1.0]
// contorno: o antigo, sem os recortes de 1 px
const dentro = (x, y) => { const m = 5 + (ruido(x, y, 17, S) - 0.5) * 9 + (acaso(x >> 3, y >> 3, S + 1) - 0.5) * 4, a = Math.max(0, 40 - x), b = Math.max(0, x - (W - 41)), c = Math.max(0, 40 - y), d = Math.max(0, y - (H - 41)); return Math.hypot(Math.max(a, b), Math.max(c, d)) < 41 - m }
const tom = (a, b) => { const r = acaso(a, b, S + 2); return r < 0.2 ? -1 : r > 0.8 ? 1 : 0 }, quente = (a, b) => acaso(a, b, S + 3) < 0.07
/** Uma pedra: e = distancias ate' as bordas (esq, dir, cima, baixo). */
const pedra = (x, y, e, a, b) => { const P = quente(a, b) ? Q : C, canto = Math.min(e[0], e[1]) + Math.min(e[2], e[3]); if (e[0] < 1 || e[2] < 1 || canto < 3) return P[0]; let l = 3 + tom(a, b); const n = ruido(x + a * 7, y * 1.6, 9, S + 4); if (n > 0.72) l++; else if (n < 0.24) l--
  if (e[2] < 2 || e[0] < 2) l += 2; else if (e[3] < 2 || e[1] < 1.6) l = 1; else if (e[3] < 3.4) l -= 1; return P[Math.max(1, Math.min(6, l))] }
for (let y = 0; y < H; y++) { const h = 20, q = Math.floor(y / h), v = y - q * h; let x0 = -(acaso(q, 0, S + 5) * 30 | 0), n = 0
  while (x0 < W) { const w = 24 + (acaso(q, n + 1, S + 6) * 20 | 0); for (let i = 0; i < w; i++) { const x = x0 + i; if (x < 0 || x >= W || !dentro(x, y)) continue; t.p(x, y, pedra(x, y, [i, w - i, v, h - v], q, n)) } x0 += w; n++ } }
// roda de pedras em volta da fonte
const [cx, cy, rx, ry] = RODA
for (let y = cy - ry - 3; y <= cy + ry + 3; y++) for (let x = cx - rx - 3; x <= cx + rx + 3; x++) { const u = (x - cx) / rx, v = (y - cy) / ry, d = Math.hypot(u, v); if (d > 1.02) continue
  if (d > 0.97) { t.p(x, y, C[0]); continue } let k = 0; while (d > ANEIS[k]) k++; const r0 = k ? ANEIS[k - 1] : 0, r1 = Math.min(0.97, ANEIS[k]), nn = [8, 14, 22, 30, 30][k], g = ((Math.atan2(v, u) / 6.2832 + 1) * nn + k * 0.4) % nn, a = Math.floor(g), arco = 6.2832 * d * (rx + ry) / 2 / nn, claro = v < 0
  if (k === 0) { t.p(x, y, d < 0.17 ? C[2] : C[0]); continue }
  const f = g - a, e0 = (d - r0) * ry * 1.15, e1 = (r1 - d) * ry * 1.15; t.p(x, y, pedra(x, y, [f * arco, (1 - f) * arco, claro ? e1 : e0, claro ? e0 : e1], 60 + k, a)) }
// desgaste: rachas, lascas e mato nas juntas da beirada
const r = sorte(S + 9)
for (let i = 0; i < 70; i++) { let x = r() * W, y = r() * H, a = r() * 6.28; const n = 5 + r() * 9; for (let k = 0; k < n; k++) { if (t.tem(x | 0, y | 0)) { t.p(x, y, C[1]); if (t.tem(x | 0, (y | 0) + 1)) t.p(x, y + 1, C[5]) } x += Math.cos(a); y += Math.sin(a) * 0.7; a += (r() - 0.5) * 1.1 } }
const eJunta = (x, y) => { if (!t.tem(x, y)) return false; const k = (y * W + x) * 4; return t.d[k] < 0x64 && t.d[k + 1] < 0x4f }
for (let y = 2; y < H - 2; y++) for (let x = 2; x < W - 2; x++) if (eJunta(x, y)) { const b = Math.min(x, W - x, y, H - y), f = b < 46 ? 0.3 - b * 0.0052 : 0.012; if (ruido(x, y, 20, S + 10) > 0.42 && acaso(x, y, S + 11) < f) { const n = 2 + acaso(x, y, S + 12) * 4 | 0; for (let j = 0; j < n; j++) t.p(x + (acaso(x, y, S + 13) - 0.5) * j, y - j, V[Math.min(3, j)]) } }
// beirada: sombra no chao, embaixo e a' direita
const bs = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!t.tem(x, y)) for (const [i, j] of [[0, 1], [0, 2], [1, 1], [1, 0]]) if (t.tem(x - i, y - j)) { bs.push([x, y]); break }
for (const [x, y] of bs) { t.p(x, y, "#4a382c"); t.d[(y * W + x) * 4 + 3] = 170 }
t.salva(R + "/art/town/plaza_floor.png"); if (process.argv[3]) t.ampliada(2).salva(process.argv[3])
