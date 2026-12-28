// Tronco, roupas, cabelos e chapeus comuns aos retratos. A luz vem da esquerda.
import { mix, rnd, curva, forma, dentro, enche, mancha, bola, traco, mecha, amplia } from "./paint.mjs"
import { contorno, sombreia } from "./rosto.mjs"

/** Cinco tons de uma cor: [linha, sombra, base, luz, brilho]. */
export const tons = (c, claro = "#ffedbc") => [mix(c, "#1c0c28", 0.8), mix(c, "#3a1a50", 0.46), mix(c, c, 0), mix(c, claro, 0.36), mix(c, "#fffaea", 0.68)]
const lado = (d) => (x) => 241 + d * x

export function pescoco(P, larg = 1, y = 0) { const x = (v) => 241 + (v - 241) * larg, p = [x(206), 380 + y, x(207), 432 + y, x(182), 470 + y, x(206), 530 + y, 241, 556 + y, x(276), 530 + y, x(300), 470 + y, x(275), 432 + y, x(277), 380 + y], m = forma(p)
  enche(m, P.meio); dentro(m, () => { mancha([x(182), 464 + y, x(212), 434 + y, x(236), 482 + y, x(228), 550 + y, x(194), 520 + y], P.luz, 0.75, 9); mancha([x(198), 376 + y, x(286), 376 + y, x(287), 440 + y, x(244), 462 + y, x(200), 434 + y], P.fundo, 0.7, 10); mancha([x(262), 434 + y, x(302), 462 + y, x(282), 550 + y, x(254), 530 + y], P.sombra, 0.6, 9)
    for (const d of [-1, 1]) traco([241 + d * 46 * larg, 486 + y, 241 + d * 26 * larg, 491 + y, 241 + d * 10, 502 + y], 2.2, P.fundo, { alfa: 0.5 }) }) }

/** Ombros e peito na cor `T` (tons); `fn` pinta estampas por dentro. */
export function tronco(T, { larg = 1, y = 0, decote = 500, fn } = {}) { const x = (v) => 241 + (v - 241) * larg, p = [x(20), 594 + y, x(28), 532 + y, x(62), 490 + y, x(124), 464 + y, x(184), 446 + y, x(208), decote - 20, 241, decote, x(274), decote - 20, x(298), 446 + y, x(358), 464 + y, x(420), 490 + y, x(454), 532 + y, x(462), 594 + y], m = forma(p)
  enche(m, T[2])
  dentro(m, () => { fn?.(x)
    mancha([x(6), 604 + y, x(18), 524 + y, x(66), 480 + y, x(160), 446 + y, x(158), 486 + y, x(96), 516 + y, x(74), 604 + y], T[3], 0.75, 13); mancha([x(36), 524 + y, x(70), 494 + y, x(126), 472 + y, x(114), 490 + y, x(70), 514 + y, x(50), 556 + y], T[4], 0.5, 8)
    mancha([x(338), 446 + y, x(420), 480 + y, x(470), 536 + y, x(474), 604 + y, x(350), 604 + y, x(366), 520 + y], T[1], 0.8, 17); mancha([x(430), 510 + y, x(466), 540 + y, x(470), 604 + y, x(440), 604 + y], "#6a2c60", 0.4, 10)
    for (const q of [[86, 500, 74, 545, 80, 604], [56, 520, 48, 560, 54, 604], [398, 500, 410, 545, 404, 604], [428, 520, 438, 560, 432, 604]]) { traco(q.map((v, i) => i % 2 ? v + y : x(v)), 7, T[1], { alfa: 0.55 }); traco(q.map((v, i) => i % 2 ? v + y : x(v) - 7), 4, T[4], { alfa: 0.3, seco: 0.4 }) } })
  for (const q of [[20, 594, 28, 532, 62, 490, 124, 464, 178, 448], [304, 448, 358, 464, 420, 490, 454, 532, 462, 594]]) traco(q.map((v, i) => i % 2 ? v + y : x(v)), 4.8, T[0]) }

/** Pontas do colarinho. */
export function colarinho(T, y = 0, larg = 1) { for (const d of [-1, 1]) { const X = (v) => 241 + d * v * larg, g = [X(56), 436 + y, X(70), 452 + y, X(78), 480 + y, X(52), 508 + y, X(8), 522 + y, X(2), 508 + y, X(34), 484 + y, X(50), 456 + y], m = forma(g)
  mancha(g.map((v, i) => i % 2 ? v + 9 : v), T[0], 0.45, 7); enche(m, d < 0 ? T[2] : mix(T[2], T[1], 0.55)); dentro(m, () => { mancha([X(56), 440 + y, X(74), 460 + y, X(62), 488 + y, X(48), 472 + y], d < 0 ? T[4] : T[2], 0.85, 6); mancha([X(2), 508 + y, X(46), 488 + y, X(56), 510 + y, X(8), 528 + y], T[1], 0.55, 6) }); contorno(g, 3.4, T[0]) } }

/** Abas abertas de colete, casaco ou tunica. */
export function abas(T, y = 0, larg = 1) { for (const d of [-1, 1]) { const X = (v) => 241 + d * v * larg, l = [X(56), 440 + y, X(80), 452 + y, X(112), 470 + y, X(118), 520 + y, X(116), 604 + y, X(30), 604 + y, X(34), 560 + y, X(48), 500 + y], m = forma(l)
  mancha(l.map((q, i) => i % 2 ? q + 6 : q), T[0], 0.4, 7); enche(m, d < 0 ? T[2] : mix(T[2], T[1], 0.6)); dentro(m, () => { mancha([X(60), 446 + y, X(104), 470 + y, X(98), 540 + y, X(66), 520 + y], d < 0 ? T[3] : T[2], 0.8, 9); mancha([X(28), 540 + y, X(56), 530 + y, X(50), 610 + y, X(24), 610 + y], T[1], 0.6, 8) }); contorno(l, 3.6, T[0]) } }

/** Macacao: alcas, peito pespontado e botoes de metal. */
export function macacao(T, { larg = 1, y = 0, topo = 530, botao = "#f0c058" } = {}) { const s = larg
  for (const d of [-1, 1]) { const X = (v) => 241 + d * v * s, p = [X(112), 460 + y, X(88), 452 + y, X(62), topo + 8, X(86), topo + 10], m = forma(p); enche(m, d < 0 ? T[2] : T[1]); dentro(m, () => mancha([X(d < 0 ? 114 : 92), 454 + y, X(d < 0 ? 100 : 84), 452 + y, X(d < 0 ? 74 : 60), topo + 12, X(d < 0 ? 88 : 68), topo + 12], d < 0 ? T[3] : T[2], 0.75, 4)); contorno(p, 3.4, T[0]) }
  const a = [241 - 96 * s, 604, 241 - 97 * s, topo + 24, 241 - 82 * s, topo, 241, topo + 8, 241 + 82 * s, topo, 241 + 97 * s, topo + 24, 241 + 96 * s, 604], m = forma(a); enche(m, T[2])
  dentro(m, () => { mancha([241 - 104 * s, topo - 6, 241 - 30 * s, topo, 241 - 40 * s, 604, 241 - 104 * s, 604], T[3], 0.75, 12); mancha([241 + 46 * s, topo - 6, 241 + 104 * s, topo - 6, 241 + 104 * s, 604, 241 + 36 * s, 604], T[1], 0.8, 12)
    for (let i = 0; i < 20; i++) { const u = (i + 0.5) / 10 - 1; traco([241 + u * 84 * s - 2, topo + 16 - u * u * 6, 241 + u * 84 * s + 2, topo + 16 - u * u * 6], 2, T[4], { alfa: 0.75 }) } }); contorno(a, 4, T[0])
  for (const d of [-1, 1]) { const bx = 241 + d * 76 * s, by = topo + 5; bola(bx, by, 8.4, 8.4, "#4a2020", 1, 0.8); bola(bx, by - 0.5, 6.6, 6.6, d < 0 ? botao : mix(botao, "#7a4030", 0.3), 1, 1); bola(bx - 2, by - 3, 2.3, 2, "#fffbe4", 1, 0.8) } }

/** Rosto: hw = meia largura, q = queixo, j = mandibula (0 fina, 1 quadrada), oy = altura dos olhos. */
export function face(P, { hw = 84, q = 409, j = 0.2, oy = 284, bochecha = 0.55, sombraTopo = 0 } = {}) { const X = (v) => 241 + v * hw / 84, m = forma([X(-80), oy - 95, X(-84), oy - 34, X(-81), oy + 16, X(-68 - 8 * j), q - 62, X(-36 - 14 * j), q - 16, 241, q, X(36 + 14 * j), q - 16, X(68 + 8 * j), q - 62, X(81), oy + 16, X(84), oy - 34, X(80), oy - 95, 241, oy - 140])
  enche(m, P.base)
  dentro(m, () => { mancha([X(-78), oy - 94, 241, oy - 114, 241, oy - 14, X(-18), q - 52, X(-54), q - 44, X(-82), oy + 18], P.luz, 0.92, 17); mancha([X(52), oy - 94, X(90), oy - 94, X(90), q, X(26), q + 8, X(54), q - 58, X(66), oy - 14], P.meio, 0.8, 15); mancha([X(72), oy - 74, X(94), oy - 64, X(86), oy + 56, X(58), q - 32, X(72), oy + 28], P.sombra, 0.62, 9)
    mancha([X(-58), q - 32, 241, q - 9, X(58), q - 36, X(40), q + 5, 241, q + 12, X(-38), q + 3], P.meio, 0.65, 8); if (sombraTopo) mancha([X(-94), oy - 130, X(94), oy - 130, X(94), oy - 44, 241, oy - 58, X(-94), oy - 40], P.fundo, sombraTopo, 10)
    const c = P.rubor ?? "#ee6a64"; bola(X(-56), oy + 46, 25, 17, c, bochecha, 13); bola(X(57), oy + 46, 21, 16, mix(c, P.sombra, 0.35), bochecha, 12); bola(X(-59), oy + 33, 14, 6, P.osso, 0.75, 6); bola(X(55), oy + 34, 10, 5, P.osso, 0.45, 5); if (!sombraTopo) bola(X(-20), oy - 60, 30, 13, P.osso, 0.6, 12); bola(238, q - 13, 12, 6, P.osso, 0.55, 6) })
  traco([X(-83), oy - 14, X(-80), oy + 18, X(-68 - 8 * j), q - 62, X(-36 - 14 * j), q - 16, 241, q, X(36 + 14 * j), q - 16, X(68 + 8 * j), q - 62, X(80), oy + 18, X(83), oy - 14], 3, P.linha, { ini: 0.3, fim: 0.3, meio: 0.65 }); return m }

/** Sobrancelhas finas (uma mecha) ou grossas (varias). */
export function sobrancelhas(xs, y, cores, { larg = 7, arco = 10, grossa = 0 } = {}) { xs.forEach((cx, k) => { const d = k ? 1 : -1, X = (v) => cx + d * v, c = cores[k]
  if (!grossa) return mecha([X(-20), y, X(-4), y - arco * 0.9, X(12), y - arco, X(31), y + 1], larg, c, { fios: 2, luz: 0.8, ini: 0.5 })
  for (const [x, v, dx, dy, l] of [[-22, 3, 22, -13, 10], [-12, -2, 24, -10, 12], [0, -7, 24, -3, 12], [12, -8, 22, 9, 10], [-16, 3, 34, -9, 11]]) mecha([X(x), y + v, X(x + dx * 0.4), y + v + dy * 0.8, X(x + dx * 0.8), y + v + dy, X(x + dx), y + v + dy * 0.7 + 3], l * grossa, c, { luz: 0.9, fios: 3 }) }) }

/** Bigode cheio com a boca embaixo; `sobe` enrola as pontas para cima. */
export function bigode(P, cores, y, { t = 1, sobe = 0, dentes = 1 } = {}) { amplia(t, 241, y, () => { const v = (n) => y + n
  mancha([204, v(-2), 241, v(6), 280, v(-3), 268, v(20), 241, v(28), 216, v(20)], "#5a1830", 1, 1.2); if (dentes) mancha([210, v(1), 241, v(7), 274, v(0), 266, v(9), 241, v(13), 218, v(10)], "#fff4e6", 1, 0.8); traco([216, v(22), 241, v(30), 268, v(22)], 5, mix(P.rubor ?? "#d8746a", P.base, 0.35), { alfa: 0.9 }); traco([222, v(34), 241, v(38), 262, v(34)], 2.4, P.sombra, { alfa: 0.7 })
  for (const d of [1, -1]) { const X = lado(d), q = (k) => [X(1 + k * 4), v(-k * 20), X(22 + k * 6), v(6 - k * 25), X(48 + k * 5), v(12 - k * 22), X(72 + k * 4), v(6 - k * 13 - sobe * 0.3), X(88 - k * 2), v(-12 - k * 5 - sobe), ...(sobe ? [X(82 - k * 4), v(-22 - k * 4 - sobe)] : [])]
    for (const [k, l] of [[0, 14], [0.3, 17], [0.95, 14], [0.62, 18]]) mecha(q(k), l, cores[d < 0 ? 0 : 1], { luz: d < 0 ? 1 : 0.8, fios: 6, ini: 0.45, meio: 0.45 }) } }) }

/** Barba cheia; tom(u) da' as cores de u = -1 (luz) a 1 (sombra). */
export function barba(tom, { topo = 308, comp = 1 } = {}) { const Y = (v) => topo + (v - 308) * comp, p = [142, 300, 134, 340, 136, 392, 160, 444, 200, 482, 241, 494, 284, 482, 324, 444, 348, 392, 350, 340, 340, 300, 326, 336, 298, 360, 241, 366, 184, 360, 156, 336].map((v, i) => i % 2 ? Y(v) : v)
  mancha(p.map((v, i) => i % 2 ? v + 12 : v + 6), "#2a0f28", 0.55, 10); enche(forma(p), sombreia(tom(-0.5)[1], tom(0.9)[1], 170, 170))
  for (const [n, y0, l0, larg] of [[11, 392, 92, 32], [12, 350, 92, 30], [11, 308, 84, 26]]) for (let k = 0; k < n; k++) { const i = k % 2 ? n - 1 - (k >> 1) : k >> 1, u = (i + 0.5) / n * 2 - 1, a = Math.abs(u), s = u < 0 ? -1 : 1, x = 241 + u * (y0 > 380 ? 92 : 103), y = Y(y0 + (1 - a ** 2.4) * (y0 < 320 ? 58 : 30)), l = (l0 * (1.1 - a * 0.3) + rnd(-8, 8)) * comp, v = -u * (y0 > 380 ? 40 : 16), o = rnd(5, 9) * s
    mecha([x, y, x + o, y + l * 0.26, x + v * 0.5 + o * 0.3, y + l * 0.55, x + v - o * 0.5, y + l * 0.82, x + v - s * 4, y + l], larg + rnd(-3, 3), tom(u), { luz: Math.max(0.5, 1 - Math.max(0, u + 0.3) * 0.4), fios: 8, meio: 0.35 }) } }

/** Tranca de (x0,y0) a (x1,y1), com `n` gomos. */
export function tranca(x0, y0, x1, y1, n, larg, cores, laco) { for (let k = n - 1; k >= 0; k--) { const t = k / n, x = x0 + (x1 - x0) * t + Math.sin(t * 3) * 5, y = y0 + (y1 - y0) * t, h = (y1 - y0) / n, w = larg * (1 - t * 0.3)
    for (const d of k % 2 ? [-1, 1] : [1, -1]) mecha([x + d * w * 0.34, y - h * 0.55, x + d * w * 0.66, y + h * 0.2, x + d * w * 0.4, y + h * 0.95, x - d * w * 0.12, y + h * 1.45], w * 0.72, cores, { fios: 6, ini: 0.45, fim: 0.12, luz: d < 0 ? 1 : 0.75, meio: 0.45 }) }
  for (const dx of [-8, 8, 0]) mecha([x1, y1 + 8, x1 + dx, y1 + 24, x1 + dx * 1.6, y1 + 42], larg * 0.42, cores, { fios: 4, luz: 0.9 })
  const f = [x1 - larg * 0.34, y1 + 1, x1 + larg * 0.34, y1 + 1, x1 + larg * 0.36, y1 + 14, x1 - larg * 0.36, y1 + 14]; enche(forma(f), laco[2]); dentro(forma(f), () => mancha([f[0], f[1] - 2, x1, y1 - 1, x1, y1 + 16, f[0], y1 + 16], laco[3], 0.8, 3)); contorno(f, 3, laco[0]) }

/** Chapeu de aba larga. aba = meia largura; T = tons; F = tons da fita. */
export function chapeu(T, F, { y = 196, aba = 176, palha = 0, copa = 100 } = {}) { const X = (v) => 241 + v
  const c = [X(-copa), y + 4, X(-copa + 2), y - 50, X(-copa + 22), y - 96, X(-40), y - 112, X(0), y - 104, X(42), y - 114, X(copa - 20), y - 96, X(copa - 2), y - 50, X(copa), y + 4], m = forma(c); enche(m, T[2])
  const trama = () => { if (palha) for (let i = 0; i < 260; i++) { const x = rnd(50, 432), v = rnd(y - 116, y + 40), l = rnd(8, 22), s = (x - 241) / 176; traco([x - l / 2, v - s * l * 0.16 + (i % 2) * 3, x, v, x + l / 2, v + s * l * 0.16 - (i % 2) * 3], rnd(1.4, 2.8), [T[1], T[4], T[3]][i % 3], { alfa: 0.42, seco: 0.3 }) } }
  dentro(m, () => { trama(); mancha([X(-copa - 6), y, X(-copa), y - 70, X(-60), y - 112, X(-20), y - 104, X(-46), y - 50, X(-50), y], T[3], 0.75, 12); bola(X(-52), y - 72, 14, 24, T[4], 0.6, 9); mancha([X(34), y - 116, X(copa + 8), y - 90, X(copa + 8), y + 4, X(40), y + 4, X(58), y - 50], T[1], 0.85, 15); traco([X(-34), y - 104, X(-4), y - 84, X(38), y - 106], 8, T[1], { alfa: 0.6 }) }); contorno(c, 4.6, T[0])
  const f = [X(-copa - 1), y + 6, X(-copa), y - 30, X(0), y - 18, X(copa), y - 30, X(copa + 1), y + 6, X(0), y + 20], mf = forma(f); enche(mf, F[2]); dentro(mf, () => { mancha([X(-copa - 4), y - 34, X(-30), y - 24, X(-36), y + 20, X(-copa - 4), y + 10], F[3], 0.8, 8); mancha([X(44), y - 30, X(copa + 6), y - 34, X(copa + 6), y + 12, X(36), y + 20], F[1], 0.85, 9) }); contorno(f, 3.4, F[0])
  const b = [X(-aba), y + 14, X(-aba * 0.72), y - 6, X(-copa * 0.9), y - 4, X(0), y + 10, X(copa * 0.9), y - 4, X(aba * 0.72), y - 6, X(aba), y + 14, X(aba * 0.8), y + 36, X(aba * 0.42), y + 42, X(0), y + 46, X(-aba * 0.42), y + 42, X(-aba * 0.8), y + 36], mb = forma(b)
  enche(mb, T[2]); dentro(mb, () => { trama(); mancha([X(-aba - 4), y + 10, X(-aba * 0.6), y - 8, X(-20), y + 8, X(-30), y + 26, X(-aba * 0.7), y + 24], T[3], 0.75, 8); traco([X(-aba * 0.86), y + 14, X(-aba * 0.6), y + 5, X(-aba * 0.3), y + 11], 6, T[4], { alfa: 0.7, seco: 0.3 }); mancha([X(60), y - 8, X(aba + 6), y - 6, X(aba + 6), y + 44, X(30), y + 50], T[1], 0.75, 12); mancha([X(-aba), y + 34, X(0), y + 38, X(aba), y + 32, X(aba), y + 60, X(-aba), y + 60], T[1], 0.75, 5) }); contorno(b, 5, T[0]) }

/** Coque enrolado, em espiral, com centro (cx, cy) e raios rx, ry. */
export function coque(cx, cy, rx, ry, cores) { const p = Array.from({ length: 10 }, (_, i) => [cx + Math.cos(i / 10 * 6.2832) * rx, cy + Math.sin(i / 10 * 6.2832) * ry]).flat()
  enche(forma(p), sombreia(cores[2], cores[1], cx - rx, rx * 2))
  for (let k = 0; k < 7; k++) { const r = 1 - k / 6 * 0.74, a0 = 2.7 + k * 1.15, q = []; for (let i = 0; i <= 5; i++) q.push(cx + Math.cos(a0 + i * 0.62) * rx * 0.88 * r, cy + Math.sin(a0 + i * 0.62) * ry * 0.88 * r); mecha(q, rx * (0.46 - k * 0.026), cores, { fios: 6, ini: 0.3, fim: 0.1, luz: 0.95 }) } contorno(p, 2.8, cores[0], { alfa: 0.7 }) }

/** Cachinho: uma volta e meia de mecha. */
export function cacho(x, y, r, cores, giro = 0) { const q = []; for (let i = 0; i <= 7; i++) { const a = giro + i * 0.95, k = 1 - i / 9; q.push(x + Math.cos(a) * r * k, y + Math.sin(a) * r * k) } mecha(q, r * 0.72, cores, { fios: 3, ini: 0.3, fim: 0.25, luz: 0.95 }) }
