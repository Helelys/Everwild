// Golpes das ferramentas: 6 quadros x (5 ferramentas x baixo, esquerda, direita, cima).
// Quadro 144x152: o corpo de 64x88 entra em (40, 32), entao centro -> pes e' o mesmo do andar.
import { Tela, W, K, tons, mix } from "./base.mjs"
import { costas, lado } from "./vistas.mjs"
export const GW = 144, GH = 152, OX = 40, OY = 32
export const FERRAMENTAS = ["axe", "pickaxe", "watering_can", "hoe", "sickle"]
const CABO = tons("#96683f"), ACO = tons("#93a0ae", 0.5), FIO = "#dfe8e8"
const RAD = Math.PI / 180
/** Palco em coordenadas do corpo; `esp` espelha a forma, a luz fica a esquerda. */
class Palco extends Tela {
  constructor(esp) { super(GW, GH); this.esp = esp }
  q(x, y, c) { x = Math.round(x); this.p((this.esp ? W - 1 - x : x) + OX, Math.round(y) + OY, c) }
  corpo(o) { this.cola(o, OX, OY) }
  camada(fn) { const c = new Palco(this.esp); fn(c); return c }
}
/** Cola uma camada com linha escura so' do lado da sombra (direita e baixo). */
function comSombra(d, c, cor = K) { for (let y = 0; y < GH; y++) for (let x = 0; x < GW; x++) if (!c.tem(x, y) && (c.tem(x - 1, y) || c.tem(x, y - 1))) d.p(x, y, cor); d.cola(c, 0, 0) }

// ------------------------------------------------ braco articulado: ombro, cotovelo, punho
const OSSO = 11
export function alcanca([sx, sy], [x, y], max = 21.5) { const a = x - sx, b = y - sy, d = Math.hypot(a, b); return d <= max ? [x, y] : [sx + a * max / d, sy + b * max / d] }
function braco(d, S, M, f, para, longe) {
  const [sx, sy] = S, [hx, hy] = M, a = hx - sx, b = hy - sy, D = Math.max(0.01, Math.hypot(a, b)), h = Math.sqrt(Math.max(0, OSSO * OSSO - D * D / 4))
  const cand = [1, -1].map((s) => [sx + a / 2 - s * b / D * h, sy + b / 2 + s * a / D * h]), nota = ([x, y]) => x * para[0] + y * para[1], E = nota(cand[0]) > nota(cand[1]) ? cand[0] : cand[1]
  const P = f.P, pele = [null, P.T, P.t, P.s, P.S, P.S], manga = f.manga, e = longe ? 1 : 0, lx = d.esp ? 0.86 : -0.86, ly = -0.5, seg = [[S, E, 0], [E, M, 1]]
  const c = d.camada((c) => { const [x0, x1, y0, y1] = [Math.min(sx, E[0], hx) - 5, Math.max(sx, E[0], hx) + 5, Math.min(sy, E[1], hy) - 5, Math.max(sy, E[1], hy) + 5].map(Math.round)
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) { let m = null
      for (const [A, B, n] of seg) { const ux = B[0] - A[0], uy = B[1] - A[1], L = Math.hypot(ux, uy) || 1, t = Math.max(0, Math.min(1, ((x - A[0]) * ux + (y - A[1]) * uy) / (L * L))), dx = x - A[0] - ux * t, dy = y - A[1] - uy * t, q = Math.hypot(dx, dy), s = (n ? OSSO : 0) + t * L, r = s < manga ? (f.larg > 4 ? 2.75 : 2.45) : f.larg > 4 ? 2.2 : 1.95; if (q <= r && (!m || q / r < m.v)) m = { v: q / r, luz: (dx * lx + dy * ly) / r, s } }
      if (!m) continue; const Q = m.s < manga ? f.J : pele
      let k = m.luz > 0.25 ? 4 : m.luz > -0.45 ? 3 : 2; if (m.s < manga && m.s > manga - 1.2) k = 2; c.q(x, y, Q[Math.max(1, k - e)]) } })
  comSombra(d, c, P.T)
}
function mao(d, [x, y], P, longe) { const c = d.camada((c) => { for (let j = -2; j <= 2; j++) for (let i = -2; i <= 2; i++) { if (Math.abs(i) + Math.abs(j) > 3) continue; const u = (c.esp ? -i : i) + j * 0.8; c.q(x + i, y + j, longe ? (u < 0 ? P.s : P.t) : u < 0 ? P.S : u < 2 ? P.s : P.t) } }); comSombra(d, c, P.T) }

// ------------------------------------------------ ferramentas: u ao longo do cabo, v para o lado do golpe
const cabo = (u, v, a, b) => (u >= a && u <= b && v >= -1.6 && v < 1.6 ? (u < a + 2 ? CABO[2] : v < -0.5 ? CABO[4] : v < 0.6 ? CABO[3] : CABO[2]) : null)
const FERR = {
  axe: { r: 36, cor: (u, v) => { const m = 3.6 + Math.max(0, v) * 0.42; if (v >= -3.4 && v <= 11 && Math.abs(u - 20) <= m) return v > 9 ? FIO : v < 0 ? ACO[2] : v < 2 ? ACO[1] : u > 20.5 ? ACO[4] : ACO[3]; return cabo(u, v, -12, 25) } },
  pickaxe: { r: 36, cor: (u, v) => { const e = u - (23 - v * v * 0.045), l = 2.9 - Math.abs(v) * 0.14; if (Math.abs(v) <= 14.5 && Math.abs(e) <= l) return Math.abs(v) > 11.5 ? FIO : Math.abs(v) < 2.6 ? ACO[2] : e > 0.2 ? ACO[4] : ACO[3]; return cabo(u, v, -12, 25) } },
  hoe: { r: 36, cor: (u, v) => { if (v >= 0.5 && v <= 11.5 && Math.abs(u - 23.5 + v * 0.35) <= (v > 4.5 ? 3.6 : 1.7)) return v > 9.6 ? FIO : v < 4.5 ? ACO[2] : u > 23 - v * 0.35 ? ACO[4] : ACO[3]; return cabo(u, v, -12, 25) } },
  sickle: { r: 32, cor: (u, v) => { const x = u - 16, y = v - 2.5, q = Math.hypot(x, y), a = Math.atan2(y, x), l = 2.5 - Math.max(0, a + 1) * 0.8; if (a > -2.8 && a < 1.3 && Math.abs(q - 9.6) < l) return q < 8.8 ? FIO : q < 10 ? ACO[4] : ACO[3]; return cabo(u, v, -5, 7.5) } },
}
const LATA = { r: 30, cor: (x, y) => { // alca no (0,0), corpo embaixo, bico para a direita
  const e = Math.hypot(x, (y - 4) * 0.9); if (y < 6 && e > 5.4 && e < 7.8) return x < 0 ? ACO[4] : ACO[3]
  if (y >= 5 && y <= 18 && Math.abs(x) <= 8) return y < 6.6 ? ACO[2] : y > 16.6 ? ACO[1] : y > 9 && y < 10.6 ? ACO[2] : x < -4 ? ACO[5] : x < 1.5 ? ACO[4] : x < 5 ? ACO[3] : ACO[2]
  if (x > 7.5 && x < 19 && Math.abs(y - 15.5 + (x - 7.5) * 0.8) < 1.9) return y - 15.5 + (x - 7.5) * 0.8 < 0 ? ACO[4] : ACO[2]
  if (x >= 17.6 && x < 21.4 && Math.abs(y - 6 + (x - 17.6) * 0.5) < 3.9) return x > 19.6 ? FIO : ACO[2]; return null } }
function ferr(d, F, [x, y], grau, k = 1) { const a = grau * RAD, c0 = Math.cos(a), s0 = Math.sin(a), x0 = Math.round(x), y0 = Math.round(y)
  comSombra(d, d.camada((c) => { for (let j = -F.r; j <= F.r; j++) for (let i = -F.r; i <= F.r; i++) { const u = (i * c0 + j * s0) / k, v = -i * s0 + j * c0, q = F.cor(u, v); if (q) c.q(x0 + i, y0 + j, q) } })) }
/** Rastro do golpe: arco que afina, do angulo de antes ate' o de agora. */
function rastro(d, [cx, cy], r, a0, a1) { let g = ((a1 - a0 + 540) % 360) - 180; for (let j = -r - 1; j <= r + 1; j++) for (let i = -r - 1; i <= r + 1; i++) { const q = Math.hypot(i, j); if (q > r || q < r - 6) continue
    let t = ((Math.atan2(j, i) / RAD - a0) * Math.sign(g) % 360 + 360) % 360 / Math.abs(g); if (t > 1 || q < r - 0.6 - t * 5) continue
    const x = Math.round((d.esp ? W - 1 - (cx + i) : cx + i) + OX), y = Math.round(cy + j) + OY; if (!d.dentro(x, y) || d.tem(x, y)) continue; d.p(x, y, t > 0.55 && q > r - 2 ? "#f4f8ff" : "#d5e0f8"); d.d[(y * GW + x) * 4 + 3] = t > 0.6 ? 0xd8 : t > 0.3 ? 0xa0 : 0x60 } }
function agua(d, x, y, fase, sobe) { const C = ["#d9ecf2", "#8fbfd8", "#5f93bd"], s = sobe ? -1 : 1, p = (i, j, k) => { d.q(i, j, C[k]); d.q(i, j + 1, C[k]) }
  if (fase === 0) for (let j = 0; j < 3; j++) p(x + j, y + s * j * 2, 1)
  if (fase === 1) for (const [o, n] of sobe ? [[-3, 4], [0, 6], [3, 5]] : [[-3, 9], [0, 12], [3, 10], [1, 6]]) for (let j = 0; j < n; j++) if ((j + o * 3 + 9) % 5) p(x + o + (sobe ? 0 : j * 0.25), y + s * j * 2, (j + o + 9) % 3)
  if (fase >= 1) for (const [i, j] of sobe ? [[-6, 8], [-3, 11], [5, 9], [7, 6], [0, 12]] : [[-8, 23], [-5, 21], [7, 22], [10, 24], [0, 26], [-1, 24], [4, 26]]) { d.q(x + i + 1, y + s * j, C[(i + 9) % 3]); d.q(x + i + 2, y + s * j, C[(i + 9) % 3]) } }

// golpes: [mao x, mao y, angulo, desce, inclina]
const ALTO = {
  f: [[38, 51, 48, 0, 0], [47, 24, -58, -1, 0], [46, 19, -88, -1, 0], [46, 36, -14, 1, 0], [35, 53, 84, 3, 0], [36, 52, 70, 2, 0]],
  s: [[43, 52, 28, 0, 0], [45, 28, -72, -1, -1], [24, 18, -116, -1, -2], [51, 28, -36, 1, 2], [49, 50, 26, 3, 4], [48, 48, 12, 2, 3]],
  b: [[45, 50, -32, 0, 0], [47, 24, -58, -1, 0], [44, 17, -88, -1, 0], [44, 24, -66, 0, 0], [35, 28, -90, 2, 0], [36, 30, -84, 1, 0]] }
const VARRE = {
  f: [[46, 52, 34, 0, 0], [52, 46, -8, 0, 0], [53, 44, -24, 0, 0], [37, 55, 82, 2, 0], [21, 50, 158, 2, 0], [21, 48, 170, 1, 0]],
  s: [[27, 55, 140, 0, 0], [20, 50, 172, 0, -1], [18, 47, 186, 0, -2], [41, 55, 62, 2, 2], [52, 45, -4, 2, 3], [51, 44, -14, 1, 2]],
  b: [[46, 52, -34, 0, 0], [52, 46, 6, 0, 0], [53, 43, 18, 0, 0], [37, 34, -86, 1, 0], [21, 46, -158, 1, 0], [21, 47, -170, 0, 0]] }
const REGA = {
  f: [[40, 49, 0, 0, 0], [40, 47, -6, 0, 0], [40, 48, 8, 1, 0], [41, 48, 20, 1, 0], [41, 48, 30, 1, 0], [41, 48, 26, 1, 0]],
  s: [[44, 48, 0, 0, 0], [45, 46, -8, 0, 0], [46, 47, 8, 1, 1], [47, 47, 22, 1, 2], [47, 47, 34, 1, 2], [47, 47, 30, 1, 2]],
  b: [[46, 48, -4, 0, 0], [47, 45, -12, 0, 0], [47, 42, -14, 0, 0], [47, 40, -18, 0, 0], [47, 39, -22, 0, 0], [47, 40, -18, 0, 0]] }
/** Inclina o corpo da cintura para cima, em degraus de 1 px. */
function pende(o, inc, esp, c = 56) { if (!inc) return o; const n = new Tela(o.w, o.h); for (let y = 0; y < o.h; y++) { const s = y < c ? Math.round(inc * Math.min(1, (c - y) / 40)) * (esp ? -1 : 1) : 0; n.cola(o.recorte(0, y, o.w, 1), s, y) } return n }
export function golpe(f, frente, tool, v, esp = false) {
  const lata = tool === "watering_can", foice = tool === "sickle", Q = (lata ? REGA : foice ? VARRE : ALTO)[v], w = f.w, P = f.P, F = lata ? LATA : FERR[tool]
  return Q.map(([x, y, ang, dy, inc], i) => { const d = new Palco(esp), a = ang * RAD, pose = { dy, esp, semBraco: true }, incO = inc * Math.min(1, 21 / 40)
    const s = v === "s", yo = f.o + 4 + dy, longeS = s ? [33 + incO, yo] : [31 - w - 1, yo], pertoS = s ? [31 + incO, yo] : [32 + w + 1, yo]
    const pes = lata ? [2, 0, -2, 0] : i < 3 ? [4, 0, -4, 0] : [6, 0, -5, 0]
    const corpo = pende(v === "f" ? frente({ dy, semBraco: true }) : v === "b" ? costas(f, pose) : lado(f, { ...pose, pes }), inc, esp)
    const M = alcanca(pertoS, [x, y])
    // a outra mao: no cabo, embaixo da lata, ou solta (foice)
    const O = alcanca(longeS, foice ? (s ? [36 + incO, 54 + dy] : [19, 53 + dy]) : lata ? (s ? [x - 2, y + 10] : v === "b" ? [36, 50] : [x - 9 * Math.cos(a) - 14 * Math.sin(a), y - 9 * Math.sin(a) + 14 * Math.cos(a)]) : [M[0] - Math.cos(a) * 9, M[1] - Math.sin(a) * 9])
    const paraP = s ? [-0.7, 1] : [0.7, 1], paraL = s ? [-0.7, 1] : [-0.7, 1], solta = foice
    const usa = () => ferr(d, F, M, ang), molha = () => { if (lata && i >= 3) { const bx = 20 * Math.cos(a) - 6 * Math.sin(a), by = 20 * Math.sin(a) + 6 * Math.cos(a); agua(d, M[0] + bx, M[1] + by + (v === "b" ? -5 : 2), i - 3, v === "b") } }
    if (v === "b") { usa(); braco(d, longeS, O, f, paraL); braco(d, pertoS, M, f, paraP); mao(d, M, P); mao(d, O, P); d.corpo(corpo); for (const [S, X, l] of [[longeS, O, paraL], [pertoS, M, paraP]]) if (X[1] > f.o + 12) { braco(d, S, X, f, l); mao(d, X, P) } }
    else { const atras = s && (solta || lata || M[0] < 30); braco(d, longeS, O, f, paraL, s); if (atras) mao(d, O, P, true); if (s) d.corpo(corpo); else { const e = new Palco(esp); e.corpo(corpo); braco(e, longeS, O, f, paraL); d.d.set(e.d) }
      if (solta && !s) mao(d, O, P); usa(); if (!solta && !atras) mao(d, O, P, s); braco(d, pertoS, M, f, paraP); mao(d, M, P) }
    molha()
    if (i === 3 && !lata && !(v === "b" && !foice)) { const [px, py, pa] = Q[2], R = foice ? 24 : 27, cx = 32, cy = f.o + 8, ponta = (mx, my, g) => Math.atan2(my + Math.sin(g * RAD) * R - cy, mx + Math.cos(g * RAD) * R - cx) / RAD
      rastro(d, [cx, cy], foice ? 40 : 46, ponta(px, py, pa), ponta(x, y, ang) - (foice ? 0 : 6)) }
    return d }) }
export function folhaGolpes(f, frente) { const v = new Tela(GW * 6, GH * 20)
  FERRAMENTAS.forEach((t, k) => [["f"], ["s", true], ["s", false], ["b"]].forEach(([d, e], l) => golpe(f, frente, t, d, e).forEach((o, i) => { for (let y = 0; y < GH; y++) o.d.copy(v.d, (((k * 4 + l) * GH + y) * v.w + i * GW) * 4, y * GW * 4, (y + 1) * GW * 4) }))); return v }
