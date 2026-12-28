// Lumons pequenos do mapa (totens, companheiro, ajudantes): reduz as folhas de batalha para
// art/<id>/<id>_map_sheet.png (6 colunas x 4 linhas: frente, costas, trabalho e dormindo).
// Uso: node art_src/lumons/mapa.mjs <pasta do jogo> [previa.png]. Rodar depois de folha.mjs.
import { readdirSync, existsSync } from "node:fs"
import { Tela, abre, h2 } from "../scenery/tela.mjs"
const [, , R, previa] = process.argv, L = 100, A = 72, PES = 68, MAIOR = 60, CONTORNO = h2("#1b1630")
const LINHAS = [["front", 0, [0, 1, 2, 3, 4, 5]], ["back", 0, [0, 1, 2, 3, 4, 5]], ["front", 1, [0, 1, 2, 3, 4, 7]], ["front", 3, [0, 0, 0, 1, 1, 1]]]
const ids = readdirSync(`${R}/art`).filter((id) => existsSync(`${R}/art/${id}/${id}_back_sheet.png`)), feitas = []

/** Caixa do desenho no quadro (coluna, linha) da folha. */
function caixa(t, Q, c, l) { let x0 = Q, y0 = Q, x1 = 0, y1 = 0; for (let y = 0; y < Q; y++) for (let x = 0; x < Q; x++) if (t.tem(c * Q + x, l * Q + y)) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y) } return { w: x1 - x0 + 1, h: y1 - y0 + 1 } }

/** Reduz um quadro: media da area, presa a cor mais proxima que ja' existe ali, e contorno escuro. */
function reduz(t, Q, c, l, k, pes) { const o = new Tela(L, A)
  for (let y = 0; y < A; y++) for (let x = 0; x < L; x++) { const X0 = Q / 2 + (x - L / 2) * k, Y0 = pes + (y - PES) * k, soma = [0, 0, 0], cores = []; let n = 0, tot = 0
    for (let Y = Math.floor(Y0); Y < Y0 + k; Y++) for (let X = Math.floor(X0); X < X0 + k; X++) { tot++; if (X < 0 || Y < 0 || X >= Q || Y >= Q || !t.tem(c * Q + X, l * Q + Y)) continue; const i = ((l * Q + Y) * t.w + c * Q + X) * 4, v = [t.d[i], t.d[i + 1], t.d[i + 2]]; cores.push(v); n++; v.forEach((q, j) => (soma[j] += q)) }
    if (n < tot * 0.5) continue
    const m = soma.map((v) => v / n), perto = cores.reduce((a, b) => (dist(b, m) < dist(a, m) ? b : a)); o.p(x, y, perto.map((v, j) => Math.round(v * 0.6 + m[j] * 0.4))) }
  o.contorno(CONTORNO); return o }
const dist = (a, b) => (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2

for (const id of ids) { const D = `${R}/art/${id}/${id}`, F = { front: abre(`${D}_sheet.png`), back: abre(`${D}_back_sheet.png`) }, Q = F.front.w / 8, pes = Q === 192 ? 176 : 240
  const b = caixa(F.front, Q, 0, 0), k = Math.max(b.w / MAIOR, b.h / 54), s = new Tela(L * 6, A * 4)
  LINHAS.forEach(([lado, l, quadros], j) => quadros.forEach((c, i) => s.cola(reduz(F[lado], Q, c, l, k, pes), i * L, j * A)))
  s.salva(`${D}_map_sheet.png`); feitas.push(s); console.log(id, Q, b.w, b.h, k.toFixed(2)) }
if (previa) { const v = new Tela(L * 12, A * Math.ceil(feitas.length / 3)); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); feitas.forEach((s, i) => { const x = (i % 3) * L * 4, y = (i / 3 | 0) * A; for (let j = 0; j < 4; j++) v.cola(s.recorte(j === 2 ? 3 * L : 0, j * A, L, A), x + j * L, y) }); v.ampliada(2).salva(previa) }
