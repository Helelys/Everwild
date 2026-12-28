// Paredes da caverna refeitas em 2026-12-28: paredao continuo (face.png, 512 px sem emenda) e
// pedras soltas da beirada (rim.png, 12 quadros). node cave_walls.mjs <raiz do projeto>
import { Tela, sorte, h2 } from "./tela.mjs"
import { bloco } from "./rocks.mjs"
const PARA = process.argv[2] + "/art/farm/cave/"
const C = ["#0d0f1c", "#1f2439", "#2e3550", "#414b67", "#5a6683", "#828da6"], Q = [C[0], "#262138", "#3a334e", "#514964", "#6d647e", "#958ba2"]
// a rocha do paredao e' um tom abaixo da beirada, para a borda de cima saltar
const baixa = (c) => [c[0], c[1], c[1], c[2], c[3], c[4]]
const W = 512, H = 80, face = new Tela(W, H), r = sorte(41)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) face.p(x, y, C[0])
const fiadas = [[26, 22], [44, 24], [62, 26], [79, 28]]
fiadas.forEach(([pe, alto], l) => { const n = 20, passo = W / n
  const ps = []; for (let i = 0; i < n; i++) ps.push([(i + (l & 1) * 0.5 + (r() - 0.5) * 0.3) * passo, pe - (l === 3 ? r() * 2 : r() * 4), passo * (1.12 + r() * 0.3), alto + r() * 6, r() < 0.2 ? Q : C])
  for (const [x, p, a, b, cor] of ps) { const s = r() * 1e6 | 0; for (const v of [-W, 0, W]) if (x + v > -40 && x + v < W + 40) bloco(face, [Math.round(x) + v, Math.round(p), a, b], l < 3 ? baixa(cor) : cor, s) } })
// mais escuro perto do alto, em degraus pontilhados
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5], f = h2(C[0])
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = Math.max(0, Math.floor((1 - y / 46) * 3 + (B4[(y & 3) * 4 + (x & 3)] + 0.5) / 16 * 0.9)) * 0.2, i = (y * W + x) * 4; for (let c = 0; c < 3; c++) face.d[i + c] = Math.round(face.d[i + c] + (f[c] - face.d[i + c]) * k) }
face.salva(PARA + "face.png")
const N = 12, w = 40, h = 40, rim = new Tela(N * w, h)
for (let i = 0; i < N; i++) { const t = new Tela(w, h); bloco(t, [w / 2, h - 2, 25 + r() * 9, 25 + r() * 9], i % 4 === 3 ? Q : C, 700 + i * 17); t.contorno(C[0]); rim.cola(t, i * w, 0) }
rim.salva(PARA + "rim.png")
