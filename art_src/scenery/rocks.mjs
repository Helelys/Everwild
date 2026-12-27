// Bloco de pedra facetado, comum as pedras soltas, ao paredao e a beira do lago.
import { Tela, acaso, sorte } from "./tela.mjs"
// tons: contorno, sombra funda, sombra, meio, claro, brilho (as cores das pedras antigas)
export const PEDRA = {
  cinza: ["#241c28", "#443a50", "#5e5560", "#7d7673", "#a19a98", "#c4bdb8"], lilas: ["#2a1f33", "#4c3d55", "#6b5871", "#8c7691", "#b09ab2", "#d2c0d0"],
  marrom: ["#2a1a16", "#50362a", "#754a3c", "#96604a", "#b98063", "#dba985"], areia: ["#33221c", "#694a3d", "#93705a", "#b58f70", "#d3b18f", "#ecd4b4"], azul: ["#1c2030", "#3a4560", "#55627a", "#768492", "#9ba7b0", "#c6d0d4"],
}
/** Um bloco: contorno de cantos retos, cortado em poucas faces planas (cada pixel pega a face mais perto e o tom dela). */
export function bloco(t, [cx, pe, w, h], cor, s) {
  const b = new Tela(t.w, t.h), r = sorte(s), rx = w / 2, ry = h / 2, my = pe - ry
  // contorno: topo estreito e quebrado, base larga e reta
  const V = [[-0.98, 0.62], [-0.9 - r() * 0.1, -0.05 - r() * 0.3], [-0.5 - r() * 0.22, -0.72 - r() * 0.14], [-0.2 + r() * 0.3, -1], [0.34 + r() * 0.2, -0.86 + r() * 0.12], [0.8 + r() * 0.12, -0.32 + r() * 0.24], [1, 0.5 + r() * 0.12], [0.8, 0.93], [0.1, 1], [-0.74, 0.95]]
  const dentro = (u, v) => V.every(([x0, y0], i) => { const [x1, y1] = V[(i + 1) % V.length]; return (x1 - x0) * (v - y0) - (y1 - y0) * (u - x0) >= 0 })
  // faces: a de cima clara, a da frente media, a da direita escura; blocos grandes ganham mais cortes
  const j = () => (r() - 0.5) * 0.22, F = [[-0.28 + j(), -0.72 + j(), 5], [0.42 + j(), -0.5 + j(), 3], [-0.62 + j(), 0.22 + j(), 4], [0.02 + j(), 0.34 + j(), 3], [0.74 + j(), 0.3 + j(), 1], [0.36 + j(), 0.86, 1], [-0.5 + j(), 0.92, 2]]
  if (w * h > 560) F.push([-0.7 + j(), -0.3 + j(), 4], [0.3 + j(), 0.02 + j(), 2]); if (w * h > 1300) F.push([0.1 + j(), -0.62 + j(), 4], [-0.24 + j(), 0.02 + j(), 3], [0.62 + j(), -0.12 + j(), 2], [-0.2 + j(), 0.7 + j(), 2])
  if (w * h < 170) F.splice(5, 2)
  const id = new Int8Array(t.w * t.h).fill(-1)
  for (let y = Math.floor(my - ry); y <= pe; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) { const u = (x - cx) / rx, v = (y - my) / ry; if (!b.dentro(x, y) || !dentro(u, v)) continue
    let m = 9, k = 0; F.forEach(([fx, fy], i) => { const d = (u - fx) ** 2 + (v - fy) ** 2 * 0.8; if (d < m) { m = d; k = i } }); id[y * t.w + x] = k; b.p(x, y, cor[F[k][2]]) }
  const I = (x, y) => b.dentro(x, y) ? id[y * t.w + x] : -1
  for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) { const k = I(x, y); if (k < 0) continue; const T = F[k][2], d = I(x + 1, y), bx = I(x, y + 1)
    // quina entre uma face clara e uma escura pega um fio de luz, com falhas
    if (T >= 3 && T < 5 && [d, bx].some((o) => o >= 0 && F[o][2] <= T - 1) && acaso(x >> 2, y >> 2, s) < 0.7) b.p(x, y, cor[T + 1])
    if (bx < 0 || I(x, y + 2) < 0) b.p(x, y, cor[1]) }
  // lascas: um corte escuro com a beirada de baixo clara
  for (let i = 0; i < w * h / 330; i++) { const x = cx + (r() - 0.5) * w * 0.66 | 0, y = my + (r() - 0.35) * h * 0.6 | 0, k = I(x, y), n = 2 + (r() * 3 | 0); if (k < 0) continue; const T = F[k][2]
    for (let q = 0; q < n; q++) { if (I(x + q, y + (q >> 1)) === k) b.p(x + q, y + (q >> 1), cor[Math.max(1, T - 1)]); if (T < 5 && I(x + q, y + 1 + (q >> 1)) === k) b.p(x + q, y + 1 + (q >> 1), cor[T + 1]) } }
  // o bloco da frente encosta e escurece o de tras
  for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y) && !b.tem(x, y) && (b.tem(x + 1, y) || b.tem(x - 1, y) || b.tem(x, y + 1) || b.tem(x, y - 1))) t.p(x, y, cor[0])
  t.cola(b, 0, 0) }
