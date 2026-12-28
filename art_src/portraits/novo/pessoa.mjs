// Partes comuns dos retratos: rosto, corpo, cabelo, barba e adornos. Medidas do Seu Anselmo, o modelo aprovado.
import { Retrato, fundo, tons, mix, curva, K } from "./pincel.mjs"
export { Retrato, fundo, tons, mix, K }
export const PELE = {
  clara: { L: "#f8cfa2", S: "#efb484", s: "#d98f69", t: "#b7645a", T: "#7d3f49", M: "#96504f" },
  rosada: { L: "#fcdabc", S: "#f4c3a0", s: "#e09f83", t: "#bd7069", T: "#83454f", M: "#a84f58" },
  bronze: { L: "#e4b080", S: "#d29566", s: "#b4724f", t: "#8c4c44", T: "#5c2f3a", M: "#7a3b3f" },
  escura: { L: "#ba8464", S: "#a06b50", s: "#825042", t: "#613739", T: "#3d2230", M: "#5a2c34" },
}
export const cabelo = (K, a, b, c, d) => ({ K, a, b, c, d })
export const LINHO = tons("#d9d2c4", 0.5), COURO = tons("#8a5a3e"), OURO = tons("#cf9f4c"), LATAO = ["#8c5f3a", "#d8ad62", "#f0d596"]
const DIR = [[78, -10], [130, -10], [130, 160], [90, 160], [82, 60]], ESQ = [[-10, -10], [60, 6], [48, 24], [42, 44], [40, 160], [-10, 160]]

/** Tronco: `w` meia largura dos ombros, `y` altura deles. */
export function corpo(t, R, { w = 52, y = 112 } = {}) {
  const e = 60 - w, d = 60 + w, m = t.mole([[e - 3, 152], [e, y + 18], [e + 12, y + 6], [44, y - 3], [76, y - 3], [d - 12, y + 6], [d, y + 18], [d + 3, 152], [60, 162]], R[4])
  t.mole([[74, y - 8], [d - 14, y + 2], [d + 8, y + 18], [d + 8, 156], [72, 156], [78, y + 14]], R[3], m); t.mole([[d - 16, y], [d + 12, y + 12], [d + 12, 156], [d - 12, 156], [d - 10, y + 18]], R[2], m)
  t.mole([[e - 6, 152], [e - 2, y + 16], [e + 13, y + 3], [e + 22, y + 1], [e + 10, y + 12], [e + 5, 152]], R[5], m)
  t.peca([[e + 16, y + 21], [e + 19, y + 21], [e + 18, 146], [e + 13, 146]], R[3], m); t.peca([[d - 19, y + 19], [d - 16, y + 19], [d - 13, 146], [d - 17, 146]], R[1], m)
  t.borda(m, R[1], "d"); t.borda(m, R[2], "ce"); return m }
export function pescoco(t, P, { l = 11, y = 118 } = {}) { const m = t.peca([[60 - l, 88], [60 + l, 88], [60 + l + 1, y - 4], [62, y + 6], [58, y + 6], [60 - l - 1, y - 4]], P.s); t.mole([[48, 90], [84, 90], [80, 124], [66, 122], [64, 110], [52, 106], [46, 104]], P.t, m); t.borda(m, P.T, "ed"); return m }
/** Colarinho aberto em duas pontas. */
export function gola(t, R, { y = 108, l = 13, b = 17 } = {}) { const e = t.peca([[60 - l, y - 3], [60 - l - 5, y + 5], [60 - l + 2, y + b - 1], [59, y + 9]], R[5]); t.borda(e, R[2], "db"); const d = t.peca([[60 + l, y - 3], [60 + l + 5, y + 5], [60 + l - 2, y + b - 1], [61, y + 9]], R[3]); t.borda(d, R[1], "db") }
/** Alcas (e peitilho, se `y` couber) de macacao ou avental. */
export function alcas(t, M, em, { xe = 32, xd = 77, l = 12, peito = 134, botao = true, topo = 104 } = {}) {
  if (peito) { const p = t.peca([[xe - 2, peito], [xd + l + 2, peito], [xd + l + 4, 150], [xe - 4, 150]], M[4], em); t.peca([[72, peito], [120, peito], [120, 150], [70, 150]], M[3], p); t.peca([[xe - 2, peito], [xe + 5, peito], [xe + 4, 150], [xe - 4, 150]], M[5], p); t.borda(p, M[1], "ced") }
  const e = t.peca([[xe + 2, topo], [xe + l, topo], [xe + l, 150], [xe, 150]], M[4], em), d = t.peca([[xd, topo], [xd + l - 2, topo], [xd + l, 150], [xd, 150]], M[3], em)
  t.peca([[xe, topo], [xe + 4, topo], [xe + 4, 150], [xe, 150]], M[5], e); t.peca([[xd + l - 5, topo], [xd + l, topo], [xd + l, 150], [xd + l - 4, 150]], M[2], d); t.borda(e, M[1], "ed"); t.borda(d, M[1], "ed")
  if (botao) for (const [x, q] of [[xe + Math.round(l / 2) - 3, 0], [xd + Math.round(l / 2) - 4, 1]]) t.linhas(x, Math.max(peito || 0, 129) + 2, ".kkkkk.\nk22112k\nk21111k\nk11110k\nk11100k\n.kkkkk.", { k: K, 2: LATAO[2], 1: LATAO[q ? 1 : 2], 0: LATAO[0] }) }
export function orelhas(t, P, { l = 28 } = {}) { for (const s of [-1, 1]) { const X = (d) => 60 + s * (l + d), m = t.mole([[X(-1), 62], [X(4), 61], [X(6), 67], [X(4), 76], [X(-2), 80]], s < 0 ? P.S : P.s); t.borda(m, P.T); t.traco([[X(0), 66], [X(2), 68], [X(1), 74]], s < 0 ? P.t : P.T, 2, m) } }

/** Rosto de frente. l: meia largura; fino: queixo mais estreito; ver os outros campos no uso. */
export function rosto(t, P, o = {}) {
  const l = o.l ?? 28, e = 60 - l, d = 60 + l, f = o.fino ? 1 : 0, rosa = mix(P.S, "#d8605c", o.corado ?? 0.13)
  orelhas(t, P, { l })
  const r = t.mole(f ? [[e + 1, 30], [e, 66], [e + 1, 82], [e + 6, 94], [52, 103], [68, 103], [d - 6, 94], [d - 1, 82], [d, 66], [d - 1, 30], [60, 18]] : [[e + 1, 30], [e, 66], [e + 1, 84], [e + 7, 97], [51, 105], [69, 105], [d - 7, 97], [d - 1, 84], [d, 66], [d - 1, 30], [60, 18]], P.S)
  t.mole([[d - 11, 20], [d + 6, 30], [d + 6, 92], [72, 110], [62, 108], [d - 12, 92], [d - 7, 78], [d - 10, 60]], P.s, r); t.mole([[d - 4, 34], [d + 5, 40], [d + 5, 92], [74, 110], [d - 8, 94], [d - 3, 76]], P.t, r)
  t.mole([[e + 4, 76], [e + 10, 73], [e + 16, 77], [e + 14, 83], [e + 7, 84]], rosa, r); t.mole([[d - 17, 77], [d - 11, 74], [d - 5, 77], [d - 7, 83], [d - 15, 83]], mix(P.s, "#a8404c", (o.corado ?? 0.13) * 0.8), r)
  t.mole([[e + 4, 71], [e + 8, 70], [e + 10, 73], [e + 6, 75]], P.L, r)
  if (f) t.mole([[54, 99], [60, 98], [63, 100], [58, 102]], P.L, r)
  t.borda(r, P.T, "b"); t.borda(r, P.T, "ed")
  // olhos
  const [i, I] = [o.olho, mix(o.olho, "#e8f4f0", 0.6)]
  for (const [x, q] of [[41, 0], [68, 1]]) { t.linhas(x, 64, "..kkkkkkkk..\n.kkkkkkkkkk.\nkkwwiiiiiwkk\n.twwiIppiwg.\n.twwiippiwg.\n..wwiiiigg..\n...tttttt...", { k: K, w: q ? "#d9d6d2" : "#f8f6f0", g: "#a9a8b4", i, I, p: "#1f2438", t: q ? P.t : P.s })
    if (o.cilios) { const c = q ? x + 11 : x, s = q ? 1 : -1; t.p(c + s, 65, K); t.p(c + s, 64, K); t.p(c + 2 * s, 64, K); t.p(c + 2 * s, 63, K); t.p(c, 64, K) } }
  if (o.rugas) { t.traco([[42, 74], [47, 76], [52, 74]], P.s, 1); t.traco([[69, 74], [74, 76], [79, 73]], P.t, 1); t.traco([[e + 3, 67], [e + 6, 68]], P.s, 1); t.traco([[d - 6, 68], [d - 3, 67]], P.T, 1); if (!o.bigode) { t.traco([[50, 86], [47, 90], [47, 94]], P.s, 1); t.traco([[70, 86], [73, 90], [73, 94]], P.t, 1) } }
  // sobrancelhas
  const B = o.sobr, g = o.cilios ? 0 : 1; if (B) { const a = t.mole([[39, 61 - g], [43, 57 - g], [49, 56 - g], [55, 58], [55, 60 + g], [48, 59 + g]], B.b); t.borda(a, B.a, "b"); const b = t.mole([[65, 60 + g], [65, 58], [71, 56 - g], [77, 57 - g], [81, 61 - g], [72, 59 + g]], B.a); t.borda(b, B.K, "b") }
  // nariz
  if (f) { t.peca([[62, 66], [65, 66], [65, 76], [62, 80]], P.s, r); t.mole([[55, 81], [58, 77], [62, 77], [65, 81], [63, 85], [57, 85]], mix(P.S, P.s, 0.3), r); t.mole([[61, 78], [65, 80], [65, 84], [61, 85]], P.s, r); t.linhas(57, 77, "L\nL\nL", { L: P.L }); t.p(56, 84, P.t); t.p(57, 85, P.t); t.traco([[61, 85], [64, 84]], P.T, 1) }
  else { t.peca([[62, 63], [66, 62], [66, 74], [68, 82], [62, 84]], P.s, r); t.mole([[53, 80], [56, 75], [60, 73], [66, 76], [68, 81], [64, 86], [56, 86]], mix(P.S, P.s, 0.45), r); t.mole([[62, 74], [68, 78], [69, 83], [63, 87], [61, 82]], P.t, r); t.mole([[56, 76], [59, 75], [60, 78], [57, 79]], P.L, r); t.peca([[58, 62], [60, 62], [60, 74], [58, 74]], P.L, r); t.traco([[55, 85], [58, 86]], P.T, 1); t.traco([[62, 86], [66, 85]], P.T, 1) }
  // boca
  const M = o.boca ?? P.M, M2 = mix(M, K, 0.35); if (f) { t.mole([[53, 93], [57, 91], [60, 92], [63, 91], [67, 93], [64, 96], [60, 97], [56, 96]], M); t.traco([[51, 93], [56, 94], [60, 94], [64, 94], [69, 93]], mix(M, P.T, 0.6), 1); t.traco([[57, 96], [61, 96]], mix(M, "#ffd8c8", 0.3), 1); t.traco([[57, 99], [63, 99]], P.s, 1) }
  else { t.mole([[51, 94], [60, 92], [69, 94], [64, 98], [56, 98]], M); t.traco([[49, 93], [55, 95], [65, 95], [71, 93]], M2, 1); t.traco([[56, 101], [64, 101]], P.t, 1) }
  if (o.sardas) for (const [x, y] of [[42, 76], [46, 78], [50, 76], [47, 74], [70, 76], [74, 78], [78, 76], [74, 74]]) { t.p(x, y, P.t); t.p(x + 1, y, P.t) }
  return r }
/** Massa de cabelo: pontos do contorno, brilho em bloco e mechas [pontos, tom, grossura]. */
export function juba(t, pts, L, { brilho, mechas = [], dir = DIR, esq = ESQ, borda = "edcb" } = {}) { const m = t.mole(pts, L.b); t.mole(esq, L.c, m); t.peca(dir, L.a, m); if (brilho) t.mole(brilho, L.d, m); for (const [q, c, g] of mechas) t.traco(q, L[c], g, m); t.borda(m, L.K, borda); return m }
/** Barba: a comprida e' a do Anselmo; `curta` acompanha o queixo. */
export function barba(t, L, { curta = false } = {}) {
  const m = t.mole(curta ? [[31, 70], [30, 88], [34, 102], [42, 112], [50, 116], [55, 120], [60, 117], [66, 120], [71, 115], [79, 111], [86, 102], [90, 88], [89, 70], [84, 80], [76, 86], [60, 88], [44, 86], [36, 80]] : [[31, 72], [30, 88], [33, 108], [40, 122], [48, 128], [51, 134], [57, 132], [61, 138], [66, 132], [72, 133], [78, 124], [86, 109], [90, 88], [89, 72], [84, 80], [76, 86], [60, 88], [44, 86], [36, 80]], L.c)
  t.mole([[78, 78], [94, 66], [94, 104], [80, 128], [64, 142], [66, 118], [74, 102]], L.b, m); t.mole([[86, 72], [94, 68], [94, 106], [78, 124], [68, 134], [78, 110], [85, 94]], L.a, m); t.mole([[31, 78], [35, 84], [38, 98], [44, 110], [40, 114], [33, 102]], L.d, m); t.mole([[46, 100], [51, 100], [53, 112], [56, 122], [49, 114]], L.d, m)
  for (const [q, c, g] of [[[[40, 90], [42, 102], [48, 114]], "b", 2], [[[56, 102], [56, 112], [59, 126]], "b", 2], [[[66, 101], [68, 110], [65, 122]], "a", 2], [[[74, 94], [77, 104], [72, 118]], "a", 2], [[[83, 84], [84, 96], [79, 108]], "K", 1]]) t.traco(q, L[c], g, m)
  t.borda(m, L.K, "db"); t.borda(m, L.a, "e") }
export function bigode(t, L, { sobe = 0, boca = "#96504f", queixo = true } = {}) {
  if (queixo) { t.mole([[52, 95], [60, 94], [68, 95], [64, 99], [56, 99]], boca); t.traco([[53, 95], [60, 96], [67, 95]], mix(boca, K, 0.4), 1) }
  const e = t.mole([[60, 85], [53, 84], [45, 87], [39, 92 - sobe], [32, 93 - sobe * 2], [37, 99 - sobe / 2], [47, 101 - sobe / 3], [55, 97], [60, 92]], L.c); t.mole([[56, 86], [50, 86], [42, 91], [46, 93], [54, 91]], L.d, e); t.traco([[58, 91], [50, 95], [42, 98]], L.a, 1, e); t.borda(e, L.K, "bce")
  const d = t.mole([[60, 85], [67, 84], [75, 87], [81, 92 - sobe], [88, 93 - sobe * 2], [83, 99 - sobe / 2], [73, 101 - sobe / 3], [65, 97], [60, 92]], L.b); t.traco([[62, 91], [70, 95], [78, 98]], L.K, 1, d); t.borda(d, L.K, "bcd"); t.traco([[60, 86], [60, 92]], L.a, 1) }
export function oculos(t) { const O = ["#7a5230", "#b98a40", "#e0b95e", "#f4dc98"]; for (const x of [47, 73]) for (let a = 0; a < 6.283; a += 0.02) for (const q of [11, 12]) { const X = Math.round(x + Math.cos(a) * q), Y = Math.round(68 + Math.sin(a) * (q - 1)); t.p(X, Y, O[q === 11 ? (a > 3.3 && a < 5 ? 1 : 0) : a > 2.6 && a < 5 ? 3 : a > 5.6 || a < 1 ? 1 : 2]) }
  t.traco([[58, 66], [60, 65], [62, 66]], O[2], 2); t.traco([[35, 66], [31, 65]], O[2], 2); t.traco([[85, 66], [89, 65]], O[1], 2); for (const x of [40, 66]) t.linhas(x, 62, "..w\n.w.\nw..", { w: "#fdf4e4" }) }
/** Gravata-borboleta. */
export function laco(t, R, x, y, k = 1) { const f = (P, c) => { const m = t.peca(P.map(([a, b]) => [x + a * k, y + b * k]), c); t.borda(m, R[1]); return m }; f([[0, -2], [-11, -6], [-12, 6], [0, 3]], R[4]); f([[0, -2], [11, -6], [12, 6], [0, 3]], R[3]); f([[-3, -3], [3, -3], [3, 4], [-3, 4]], R[4]) }
export function flor(t, x, y, q, c, meio) { for (let k = 0; k < 5; k++) { const a = k * 1.2566 - 1.57; const m = t.mole([0, 1, 2, 3].map((i) => [x + 0.5 + Math.cos(a) * q * 0.62 + Math.cos(i * 1.57) * q * 0.5, y + 0.5 + Math.sin(a) * q * 0.62 + Math.sin(i * 1.57) * q * 0.5]), k === 1 || k === 2 ? mix(c, "#6a5a7c", 0.25) : c); t.borda(m, mix(c, "#4a3a5c", 0.5), "db") } t.mole([[x - 1.6, y], [x + 0.5, y - 1.8], [x + 2.6, y], [x + 0.5, y + 2.6]], meio) }
/** Chapeu de aba larga: copa, fita e aba. */
export function chapeu(t, R, F) { const c = t.mole([[34, 42], [36, 24], [44, 13], [60, 10], [76, 13], [84, 24], [86, 42], [60, 46]], R[4]); t.peca([[70, 0], [100, 0], [100, 50], [72, 50]], R[3], c); t.peca([[79, 0], [100, 0], [100, 50], [80, 50]], R[2], c); t.mole([[39, 34], [41, 22], [48, 16], [54, 16], [47, 24], [45, 34]], R[5], c); t.mole([[52, 12], [60, 15], [68, 12], [64, 20], [58, 20]], R[3], c); t.borda(c, R[1])
  const f = t.mole([[34, 34], [60, 38], [86, 34], [87, 43], [60, 47], [33, 43]], F[4], c); t.peca([[70, 20], [100, 20], [100, 60], [71, 60]], F[3], f); t.peca([[80, 20], [100, 20], [100, 60], [81, 60]], F[2], f); t.borda(f, F[1], "cb")
  const a = t.mole([[10, 46], [22, 42], [40, 43], [60, 44], [80, 43], [98, 42], [110, 46], [102, 53], [82, 55], [60, 56], [38, 55], [18, 53]], R[4]); t.mole([[8, 44], [30, 42], [50, 44], [40, 48], [16, 49]], R[5], a); t.peca([[74, 30], [130, 30], [130, 70], [78, 70]], R[3], a); t.mole([[10, 50], [40, 52], [60, 53], [84, 52], [112, 47], [104, 58], [60, 62], [16, 58]], R[2], a); t.borda(a, R[1]) }
