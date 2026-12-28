// Partes de rosto comuns aos retratos, com o traco do Anselmo e da Iara.
// P = pele { osso, luz, base, meio, sombra, fundo, linha }; a luz vem da esquerda.
import { mix, curva, forma, dentro, enche, mancha, bola, traco, rnd, amplia } from "./paint.mjs"

export const contorno = (p, l, cor, o = {}) => traco([...curva(p, true), ...curva(p, true).slice(0, 2)], l, cor, { ini: 1, fim: 1, ...o })
export const OURO = ["#5e2a1c", "#a8622a", "#dba040", "#ffd978", "#fff6cc"]
export function fioDeOuro(p, l, fechado = false) { const q = curva(p, fechado); if (fechado) q.push(...q.slice(0, 2)); const o = { ini: 1, fim: 1 }
  traco(q, l + 2.6, OURO[0], o); traco(q, l, OURO[1], o); traco(q.map(([x, y]) => [x - 0.5, y - 0.7]), l * 0.6, OURO[2], o); traco(q.map(([x, y]) => [x - 0.8, y - 1.1]), l * 0.28, OURO[3], { ...o, alfa: 0.9 }) }

/** Orelhas a `dx` do centro, com a parte de cima em `y`. */
export function orelhas(P, cx, dx, y, t = 1) { for (const d of [-1, 1]) { const X = (x) => cx + d * (dx + x * t), Y = (v) => y + v * t
  const o = [X(-6), Y(6), X(8), Y(-6), X(22), Y(0), X(25), Y(24), X(16), Y(54), X(4), Y(70), X(-6), Y(64)], m = forma(o)
  enche(m, d < 0 ? P.base : P.meio)
  dentro(m, () => { mancha([X(5), Y(10), X(16), Y(12), X(14), Y(42), X(3), Y(56), X(0), Y(34)], P.sombra, 0.85, 4); mancha([X(16), Y(0), X(26), Y(10), X(22), Y(44), X(18), Y(24)], d < 0 ? P.osso : P.luz, 0.75, 3) })
  traco(o, 3.2, P.linha); traco([X(2), Y(12), X(12), Y(8), X(15), Y(22), X(8), Y(38)], 2, P.fundo, { alfa: 0.8 }) } }

/** Olhos nos centros `xs`; iris = [borda, meio, brilho]; `abre` = altura; `feliz` sobe a palpebra de baixo. */
export function olhos(P, xs, cy, { iris, olha = 3, abre = 1, feliz = 0, larg = 1, cilios = 0, t = 1 }) { xs.forEach((cx, k) => amplia(t, cx, cy, () => { const d = k ? 1 : -1, X = (x) => cx + d * x * larg, a = abre, f = feliz * 4
  mancha([X(-28), cy - 6, X(0), cy - 20, X(32), cy - 8, X(30), cy + 14, X(0), cy + 22, X(-26), cy + 14], P.sombra, d < 0 ? 0.4 : 0.55, 8)
  const m = forma([X(-21), cy + 4, X(-12), cy - 6 * a, X(2), cy - 9.5 * a, X(15), cy - 6.5 * a, X(24), cy + 2, X(13), cy + 9 * a - f, X(-2), cy + 10.5 * a - f, X(-13), cy + 9 * a - f])
  enche(m, d < 0 ? "#fbf2e8" : "#ecdde0")
  dentro(m, () => { mancha([X(-26), cy - 14, X(26), cy - 14, X(26), cy - 4, X(0), cy - 5, X(-26), cy - 3], "#8d6a90", 0.72, 3.5)
    const ix = cx + olha
    bola(ix, cy, 11.4, 12.2, iris[0], 1, 0.8); bola(ix, cy + 1, 9.6, 10.4, iris[1], 1, 1.4); bola(ix, cy + 5, 7, 5.4, iris[2], 0.95, 2.4)
    for (let i = 0; i < 14; i++) { const g = i / 14 * 6.28; traco([ix + Math.cos(g) * 4, cy + 1 + Math.sin(g) * 4, ix + Math.cos(g) * 9, cy + 1 + Math.sin(g) * 9.4], 1, i % 2 ? iris[2] : iris[0], { alfa: 0.5 }) }
    bola(ix, cy, 4.8, 5.3, "#140e28", 1, 0.8); mancha([ix - 14, cy - 14, ix + 14, cy - 14, ix + 13, cy - 5, ix, cy - 6, ix - 13, cy - 5], "#1d1638", 0.58, 3)
    bola(ix - 4.3, cy - 4.3, 3.2, 3.4, "#ffffff", 1, 0.5); bola(ix + 4, cy + 4, 1.6, 1.6, "#ffffff", 0.85, 0.6); bola(X(-18), cy + 4, 3.6, 2.8, "#e2796c", 0.9, 1.5) })
  traco([X(-22), cy + 5, X(-13), cy - 6 * a, X(2), cy - 10 * a, X(15), cy - 7 * a, X(28), cy + 3 - cilios * 5], 5, P.linha, { ini: 0.3, fim: 0.12 })
  if (cilios) for (const [x, y, u, v] of [[12, -9, 19, -16], [17, -7, 25, -12], [21, -4, 30, -7]]) traco([X(x), cy + y, X((x + u) / 2 + 1), cy + (y + v) / 2 + 1, X(u), cy + v], 2.6, P.linha, { ini: 1, fim: 0.05 })
  traco([X(-14), cy + 9 * a - f, X(-2), cy + 11.5 * a - f, X(12), cy + 10 * a - f, X(24), cy + 3], 1.9, P.fundo, { alfa: 0.8 })
  traco([X(-19), cy - 7 * a, X(-3), cy - 16 * a, X(13), cy - 14.5 * a, X(29), cy - 2], 2.3, P.fundo, { alfa: 0.75 })
  mancha([X(-13), cy - 9 * a, X(2), cy - 14.5 * a, X(20), cy - 9 * a, X(2), cy - 11.5 * a], P.osso, 0.6, 2) })) }

/** Nariz: `cx` meio, `y0` raiz, `y1` ponta, `r` largura da ponta. */
export function nariz(P, cx, y0, y1, r, cor = "#ef7f5a") { const L = (y1 - y0), m = forma([cx - 8, y0, cx - r * 0.5, y0 + L * 0.55, cx - r, y1 - 6, cx - r, y1 + 9, cx - r * 0.5, y1 + 18, cx + 1, y1 + 22, cx + r * 0.6, y1 + 17, cx + r + 1, y1 + 9, cx + r + 1, y1 - 6, cx + r * 0.6, y0 + L * 0.55, cx + 9, y0], 1.5)
  dentro(m, () => { mancha([cx - 8, y0 - 6, cx + 4, y0 - 6, cx + 6, y0 + L * 0.7, cx, y1 + 4, cx - r * 0.55, y1], P.luz, 0.95, 5); mancha([cx + 8, y0, cx + r * 0.75, y0 + L * 0.4, cx + r * 1.3, y1, cx + r, y1 + 20, cx + r * 0.4, y1 + 12, cx + r * 0.5, y1 - 14], P.sombra, 0.75, 6)
    bola(cx - 1, y1, r * 0.62, r * 0.52, cor, 0.7, 7); bola(cx - 5, y1 - 7, r * 0.27, r * 0.2, P.osso, 0.95, 3.5); traco([cx - 2, y0, cx - 2, y0 + L * 0.4, cx - 4, y0 + L * 0.7], 4.6, P.osso, { alfa: 0.75, seco: 0.3 })
    mancha([cx - r, y1 + 13, cx, y1 + 14, cx + r, y1 + 13, cx + r * 0.7, y1 + 28, cx - r * 0.6, y1 + 28], P.fundo, 0.7, 4) })
  traco([cx - r + 2, y1 - 8, cx - r - 2, y1 + 5, cx - r + 3, y1 + 14, cx - r * 0.48, y1 + 14], 2.8, P.fundo); traco([cx + r - 1, y1 - 8, cx + r + 4, y1 + 5, cx + r - 1, y1 + 15, cx + r * 0.6, y1 + 14], 3, P.linha); traco([cx - r * 0.38, y1 + 17, cx + 1, y1 + 22, cx + r * 0.5, y1 + 17], 2.6, P.linha)
  bola(cx - r * 0.46, y1 + 13, r * 0.16, 2.2, P.linha, 0.85, 1.4); bola(cx + r * 0.52, y1 + 13, r * 0.16, 2.2, P.linha, 0.85, 1.4) }

/** Rugas e dobras: linha escura com um fio de luz embaixo. */
export const rugas = (P, lista) => { for (const [p, l] of lista) { traco(p, l, P.fundo, { alfa: 0.62 }); traco(p.map((v, i) => i % 2 ? v + 2.3 : v - 0.5), l, P.osso, { alfa: 0.4 }) } }
/** Textura de pele: pinceladas secas. */
export const poros = (P, n, x0, y0, x1, y1) => { for (let i = 0; i < n; i++) { const x = rnd(x0, x1), y = rnd(y0, y1); traco([x, y, x + 7, y + rnd(4, 11), x + 12, y + rnd(12, 24)], rnd(1, 2.3), rnd() < 0.5 ? P.osso : P.meio, { alfa: 0.14, seco: 0.6 }) } }
/** Oculos redondos de ouro, com reflexo. */
export function oculos(xs, y, rx, ry, hastes) { const aro = (cx) => Array.from({ length: 12 }, (_, i) => [cx + Math.cos(i / 12 * 6.2832) * rx, y + Math.sin(i / 12 * 6.2832) * ry]).flat()
  for (const cx of xs) { const m = forma(aro(cx)); enche(m, "#dcecff", 0.1)
    dentro(m, () => { mancha([cx - rx, y - 7, cx - 12, y - ry - 1, cx - 2, y - ry - 1, cx - rx, y + 11], "#ffffff", 0.34, 2); mancha([cx - 29, y + 17, cx + 6, y - ry, cx + 11, y - ry + 1, cx - 24, y + 23], "#ffffff", 0.2, 2) })
    traco([...curva(aro(cx).map((q, i) => i % 2 ? q + 3 : q + 1.5), true)], 4, "#7c2433", { alfa: 0.35, ini: 1, fim: 1 }) }
  for (const cx of xs) fioDeOuro(aro(cx), 4, true)
  fioDeOuro([xs[0] + rx, y - 6, (xs[0] + xs[1]) / 2, y - 12, xs[1] - rx, y - 6], 4)
  fioDeOuro([xs[0] - rx, y - 5, hastes[0], y - 9], 3.6); fioDeOuro([xs[1] + rx, y - 5, hastes[1], y - 9], 3.6)
  for (const cx of xs) traco([cx - rx * 0.8, y - ry * 0.6, cx - rx * 0.53, y - ry * 0.86, cx - rx * 0.24, y - ry * 0.97], 2.2, OURO[4], { alfa: 0.95 }) }
export const sombreia = (a, b, x0, larg) => (x) => mix(a, b, Math.max(0, Math.min(1, (x - x0) / larg)))

/** Nariz pequeno e delicado, com a ponta em `y`. */
export function narizinho(P, cx, y, t = 1) { amplia(t, cx, y, () => {
  dentro(forma([cx - 8, y - 46, cx - 10, y - 16, cx - 19, y + 1, cx - 16, y + 12, cx, y + 18, cx + 17, y + 12, cx + 20, y + 1, cx + 10, y - 16, cx + 7, y - 46], 1.5), () => {
    mancha([cx - 8, y - 50, cx + 3, y - 50, cx + 5, y - 5, cx - 2, y + 8, cx - 14, y + 6], P.osso, 0.6, 5); mancha([cx + 7, y - 40, cx + 14, y - 14, cx + 23, y + 2, cx + 14, y + 17, cx + 6, y + 8, cx + 9, y - 10], P.sombra, 0.5, 5)
    bola(cx - 1, y, 11, 8, P.rubor ?? "#f58f7c", 0.55, 5); bola(cx - 4, y - 5, 4.6, 3.6, "#fff4e2", 0.9, 2.4); mancha([cx - 17, y + 11, cx, y + 12, cx + 18, y + 11, cx + 10, y + 22, cx - 10, y + 22], P.sombra, 0.6, 3) })
  traco([cx - 16, y, cx - 19, y + 6, cx - 15, y + 12, cx - 9, y + 11], 1.9, P.fundo, { alfa: 0.85 }); traco([cx + 17, y, cx + 21, y + 7, cx + 16, y + 13, cx + 10, y + 11], 2.2, P.fundo); traco([cx - 6, y + 14, cx, y + 17, cx + 7, y + 14], 2, P.fundo) }) }

/** Sorriso com dentes; labio = [escuro, meio, claro]; `abre` = quanto a boca abre. */
export function sorriso(P, cx, y, r, labio, { abre = 1, batom = 1 } = {}) { const a = abre
  mancha([cx - r, y, cx - r * 0.5, y - 3 * batom, cx - 5, y - 5 * batom, cx, y - 3 * batom, cx + 5, y - 5 * batom, cx + r * 0.5, y - 3 * batom, cx + r, y, cx + r * 0.66, y + 13 * a, cx + r * 0.3, y + 20 * a + 3 * batom, cx, y + 21 * a + 4 * batom, cx - r * 0.3, y + 20 * a + 3 * batom, cx - r * 0.66, y + 13 * a], labio[1], 1, 1)
  const boca = forma([cx - r * 0.88, y + 1, cx, y + 4, cx + r * 0.88, y + 1, cx + r * 0.56, y + 12 * a, cx, y + 17 * a, cx - r * 0.56, y + 12 * a])
  enche(boca, "#6a1a34"); dentro(boca, () => { mancha([cx - r, y - 4, cx + r, y - 4, cx + r * 0.7, y + 8 * a, cx, y + 11 * a, cx - r * 0.7, y + 8 * a], "#fff7ec", 1, 0.8); mancha([cx - r, y - 6, cx + r, y - 6, cx + r, y + 3, cx, y + 6, cx - r, y + 3], "#8a4a68", 0.45, 1.6); bola(cx, y + 18 * a, r * 0.4, 5 * a, "#e2726e", 0.9, 1.5) })
  traco([cx - r - 2, y - 1.5, cx - r * 0.6, y + 2, cx, y + 4, cx + r * 0.6, y + 2, cx + r + 2, y - 1.5], 2.3, P.linha, { ini: 0.5, fim: 0.5 }); if (batom) bola(cx - 3, y + 19.5 * a + 1, r * 0.3, 1.6, labio[2], 0.95, 1.2)
  traco([cx - r * 0.42, y + 23 * a + 5, cx, y + 25 * a + 6, cx + r * 0.42, y + 23 * a + 5], 2, P.sombra, { alfa: 0.65 }); for (const d of [-1, 1]) bola(cx + d * (r + 1.5), y - 1.5, 2.6, 2.4, P.sombra, 0.75, 1.5) }
