// Pedras das paredes da caverna (2026-12-28): altas e pontudas, em ardosia arroxeada, encaixadas como
// escamas por CaveWalls. rim.png = 16 pedras altas + 6 baixas, 48 x 64 cada. node cave_walls.mjs <raiz>
import { Tela, sorte, acaso } from "./tela.mjs"
const PARA = process.argv[2] + "/art/farm/cave/", W = 48, H = 64, ALTAS = 16, BAIXAS = 6
const C = ["#120f24", "#221e35", "#332d48", "#4a435d", "#625b75", "#7d7690"]
const r = sorte(57), entre = (a, b) => a + r() * (b - a), folha = new Tela(W * (ALTAS + BAIXAS), H)
/** Uma pedra: ponta arredondada em cima, barriga no meio, pe' mais estreito; facetas com luz de cima, a' esquerda. */
function pedra(t, w, h, s) {
  const cx = W / 2, pe = H - 3, topo = pe - h, torto = entre(-0.5, 0.5), barriga = entre(0.4, 0.58), ponta = entre(0.36, 0.62), baixo = entre(0.36, 0.62)
  const meia = (v) => v < barriga ? Math.pow(v / barriga, ponta) : 1 - Math.pow((v - barriga) / (1 - barriga), 1.8) * baixo
  const j = () => entre(-0.09, 0.09), F = [[-0.12 + j(), 0.14 + j() * 0.5, 4], [-0.3 + j(), 0.31 + j() * 0.6, 5], [0.3 + j(), 0.3 + j(), 3], [-0.62 + j(), 0.52 + j(), 4], [-0.08 + j(), 0.56 + j(), 3], [0.62 + j(), 0.52 + j(), 2], [-0.45 + j(), 0.84 + j(), 3], [0.2 + j(), 0.84 + j(), 2], [0.78 + j(), 0.82 + j(), 1]]
  if (h < 28) F.splice(6, 1)
  for (let y = topo; y <= pe; y++) for (let x = 0; x < W; x++) { const v = (y - topo + 0.6) / (h + 1), u = (x + 0.5 - cx) / (w / 2) - torto * (0.5 - v); if (Math.abs(u) > meia(v)) continue
    let m = 9, k = 0; F.forEach(([a, b], i) => { const d = (u - a) ** 2 * 0.8 + ((v - b) * 1.7) ** 2; if (d < m) { m = d; k = i } })
    // estrias em diagonal, poucas, so' nas faces de baixo
    let l = F[k][2]; if (v > 0.45 && l > 1 && acaso((x + (y >> 1)) >> 1, y >> 3, s) < 0.13) l--; if (v > 0.93 || u > meia(v) - 0.16 && v > 0.3 && l > 1) l = Math.max(1, l - 1); t.p(x, y, C[l]) }
  t.contorno(C[0]); t.contorno(C[0]) }
for (let i = 0; i < ALTAS + BAIXAS; i++) { const t = new Tela(W, H); i < ALTAS ? pedra(t, [21, 26, 31, 38][i % 4] + entre(-2, 3), [34, 46, 42, 52][i % 4] + entre(-4, 5), i * 13) : pedra(t, entre(15, 27), entre(12, 21), i * 13); folha.cola(t, i * W, 0) }
folha.salva(PARA + "rim.png")
