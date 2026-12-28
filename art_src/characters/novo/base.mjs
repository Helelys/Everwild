// Base comum dos personagens no estilo novo (regra: .claude/rules/estilo-personagens.md).
// Medidas do modelo estilo_novo.px.js. Quadro 64x88, eixo em 31.5, sola na linha 84.
import { Tela, mix } from "../../scenery/tela.mjs"
export { Tela, mix }
export const W = 64, H = 88, SOLA = 84, K = "#1f1a2e"
/** Tela com pose: `dy` desce o corpo, `esp` espelha (olhando para a esquerda, com a luz
 *  ainda vindo da esquerda), `pe` levanta os pes, `br` encurta os bracos no balanco. */
export class Quadro extends Tela {
  constructor(o = {}) { super(W, H); Object.assign(this, { dy: 0, esp: false, pe: [0, 0], br: [0, 0], senta: false, colo: false }, o) }
  p(x, y, c) { y += this.dy; if (Math.round(y) <= SOLA) super.p(this.esp ? W - 1 - x : x, y, c) }
  tem(x, y) { return super.tem(this.esp ? W - 1 - x : x, y + this.dy) }
  /** Copia simples, para colar em folhas. */
  plano() { const o = new Tela(W, H); this.d.copy(o.d); return o }
  /** Desenha com os pes no chao, sem o sobe e desce do corpo. */
  chao(fn) { const d = this.dy; this.dy = 0; fn(); this.dy = d }
}
/** Cor base -> 5 tons (1 fundo .. 5 luz fria), apagados para o azul-noite. */
export const tons = (c, luz = 0.26) => [null, mix(c, K, 0.74), mix(c, "#2a2540", 0.5), mix(c, "#34314a", 0.24), c, mix(c, "#cfe0da", luz)]
/** Cabelo: K contorno, a b c d do escuro ao brilho. */
export const cabelo = (K, a, b, c, d) => ({ K, a, b, c, d })
export const PELE = {
  clara: { S: "#efb484", s: "#d98f69", t: "#b7645a", T: "#7d3f49", M: "#96504f" },
  rosada: { S: "#f4c3a0", s: "#e09f83", t: "#bd7069", T: "#83454f", M: "#a84f58" },
  bronze: { S: "#d29566", s: "#b4724f", t: "#8c4c44", T: "#5c2f3a", M: "#7a3b3f" },
  escura: { S: "#a06b50", s: "#825042", t: "#613739", T: "#3d2230", M: "#5a2c34" },
}
const DOBRA = [0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 0, 0, 0, -1, -1, 0, 0, 0, 1, 1, 0]
/** Grade de letras com conferencia de largura (erro de digitacao aparece aqui). */
export function g(t, x, y, txt, cores, larg) {
  txt.replace(/^\n+|\s+$/g, "").split("\n").forEach((l, j) => { l = l.trim(); if (larg && l.length !== larg) console.log(`largura ${l.length} (esperado ${larg}) linha ${j}: ${l}`)
    ;[...l].forEach((c, i) => { if (c === ".") return; if (!cores[c]) throw Error(`letra ${c} sem cor em ${l}`); t.p(x + i, y + j, cores[c]) }) })
}
export const caixa = (t, x, y, w, h, c) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) t.p(x + i, y + j, c) }
/** Peca de pano entre x0 e x1: luz a esquerda, sombra a direita, dobras em blocos. */
export function faixa(t, y, x0, x1, R, j, o = {}) {
  const n = x1 - x0 + 1, d = DOBRA[(j + (o.fase || 0)) % DOBRA.length], a = Math.round(n * (o.a ?? 0.34) + d), b = Math.round(n * (o.b ?? 0.7) + d * (n > 8 ? 1 : 0))
  for (let i = 0; i < n; i++) t.p(t.esp ? x1 - i : x0 + i, y, R[i < a ? 4 : i < b ? 3 : 2])
}
export function perna(t, y0, R, o = {}) { const d = t.dy; t.chao(() => pernas(t, y0 + (t.senta ? d : 0), R, { ...o, sobe: d < 0 ? 1 : 0 })) }
function pernas(t, y0, R, o) {
  const g6 = o.grossa || 0, L = 6 + g6, ab = o.abre || 0, xe = 25 - g6 - ab, xd = 34 + ab, fim = o.fim ?? 80
  for (let y = y0 - o.sobe; y < fim; y++) { const j = Math.max(0, y - y0), joelho = j === 13 || j === 14, vai = [y < fim - t.pe[0], y < fim - t.pe[1]]
    for (let i = 0; i < L; i++) {
      const e = i === L - 1 ? 1 : i === L - 2 ? 2 : j > 3 && j < 9 && i === 0 ? 5 : i < 2 + (DOBRA[j % 30] > 0) ? 4 : 3
      if (vai[0]) t.p(xe + i, y, t.senta && !t.costas && j < 9 ? R[j === 8 ? 1 : j < 2 ? 5 : i < 4 ? 4 : 3] : j === 13 ? R[i < 2 ? 3 : 2] : R[e])
      const r = i === 0 ? (j > 3 ? 1 : 3) : i >= L - 2 ? 2 : i < 3 + (DOBRA[(j + 5) % 30] > 0) ? 4 : 3
      if (vai[1]) t.p(xd + i, y, t.senta && !t.costas && j < 9 ? R[j === 8 ? 1 : j < 2 ? 4 : i < 3 ? 4 : 3] : j === 13 ? R[2] : R[r]) }
    if (j < 4) for (let x = xe + L; x < xd; x++) t.p(x, y, j < 3 ? R[2] : K)
    if (joelho && !o.liso && vai[0] && !t.senta) t.p(xe, y, R[5]) }
}
/** Sapato baixo (cano 0) ou bota, da linha y0 ate a sola. */
export function sapato(t, y0, R, o = {}) { t.chao(() => sapatos(t, y0, R, o)) }
function sapatos(t, y0, R, o) {
  const g6 = o.grossa || 0, ab = o.abre || 0, sola = o.sola
  for (const [x, lado] of [[24 - g6 - ab, 0], [33 + ab, 1]]) { const L = 7 + g6
    for (let y = y0; y <= SOLA; y++) { const pe = y >= SOLA - 3, x0 = x - (pe && !lado ? 1 : 0) + (y === SOLA - 3 && !lado ? 1 : 0), x1 = x + L - 1 + (pe && lado ? 1 : 0)
      for (let i = x0; i <= x1; i++) { const u = (i - x0) / (x1 - x0)
        t.p(i, y - t.pe[lado], y === SOLA || i === x0 && y !== SOLA - 1 || i === x1 ? K : y === SOLA - 1 && sola ? sola[u < 0.6 ? 0 : 1] : y === y0 && SOLA - y0 > 5 ? R[u < 0.6 ? 5 : 3] : (y === SOLA - 4 || y === SOLA - 9) && u > 0.2 ? R[2] : R[u < 0.38 ? 4 : u < 0.66 ? 3 : 2]) } } }
}
/** Tronco sem os bracos, de y0 a y1; w = meia largura. */
export function tronco(t, y0, y1, w, R, o = {}) {
  for (let y = y0; y <= y1; y++) { const j = y - y0, a = o.acintura ? Math.round(o.acintura * Math.sin(Math.min(1, j / (y1 - y0)) * Math.PI)) : 0
    faixa(t, y, 32 - w + a, 31 + w - a, R, j, o) }
}
/** Bracos soltos; manga = linhas de pano (o resto e' pele). */
export function bracos(t, y0, w, R, P, o = {}) {
  if (t.semBraco) return
  const L = o.larg || 5, n = o.n ?? 22, m = o.manga ?? n, pe = [null, P.T, P.t, P.s, P.S, P.S]
  if (t.colo) return bracosColo(t, y0, w, R, P, o)
  const nn = [n + (o.fixo === 'e' ? 0 : t.br[0]), n + (o.fixo === 'd' ? 0 : t.br[1])]
  for (const l of [0, 1]) { const n = nn[l]; for (let j = 0; j < n; j++) { const y = y0 + j, corta = Math.max(0, L - 1 - Math.floor(j * 1.1)), fora = j > 6 ? 1 : 0, Q = j < m ? R : pe, fino = j >= m && L > 4 ? 1 : 0
    const xe = 32 - w - L - fora, xd = 32 + w + fora
    if (l === 0) for (let i = corta; i < L + fora; i++) { if (i < fino) continue
      const x = xe + i, dentro = L + fora - 1 - i
      t.p(x, y, j === m - 1 && m < n ? Q[2] : dentro === 0 && j > 3 ? (j < m ? Q[1] : P.T) : i < 2 + (DOBRA[(j + 4) % 30] > 0 ? 1 : 0) ? Q[j > 1 && j < 5 && i === corta && j < m ? 5 : 4] : dentro > 1 ? Q[3] : Q[2]) }
    if (j > 2) for (let q = 0; q < 4; q++) for (const x of [31 - w + q, 32 + w - q]) if (q === 0 && fora || !t.tem(x, y)) t.p(x, y, R[1])
    if (l === 1) for (let i = corta; i < L + fora; i++) { if (i < fino) continue
      const x = xd + L + fora - 1 - i, dentro = L + fora - 1 - i
      t.p(x, y, j === m - 1 && m < n ? Q[1] : dentro === 0 && j > 3 ? (j < m ? Q[1] : P.T) : j >= m ? (dentro < 3 ? Q[3] : Q[2]) : dentro < 2 + (DOBRA[(j + 9) % 30] > 0 ? 1 : 0) ? Q[3] : Q[2]) } } }
  const ye = y0 + nn[0], yd = y0 + nn[1], xe = 32 - w - L - 1, xd = 32 + w + 1
  if (o.punho) for (const [x, l] of [[xe - 0, 0], [xd, 1]]) { const yp = l ? yd : ye; caixa(t, x, yp - 3, L + 1, 1, K); for (let i = 0; i <= L; i++) for (let j = 0; j < 2; j++) t.p(x + i, yp - 2 + j, o.punho[l ? (i < 2 ? 3 : 2) : i < 2 ? 4 : i < 4 ? 3 : 2]) }
  const ce = { S: P.S, s: P.s, t: P.t, T: P.T }
  g(t, xe + (L > 4 ? 1 : 0), ye, "SSst.\nSsstT\ntsst.\n.TT..", ce); g(t, xd + (L > 4 ? 0 : 0), yd, ".SSst\nTSsst\n.tsst\n..TT.", ce)
  return { e: [xe + 2, ye + 1], d: [xd + 3, yd + 1] }
}
/** Bracos dobrados com as maos juntas na frente (sentado, ou segurando a vara): desenhados
 *  por cima do corpo com `maosColo`, depois da roupa. */
function bracosColo(t, y0, w, R, P, o) { t.fimBraco = () => {
    const L = o.larg || 5, meio = Math.round((o.n ?? 22) * 0.58), m = o.manga ?? 99, pe = [null, P.T, P.t, P.s, P.S, P.S]
    for (const l of [0, 1]) { const X = (i) => l ? 63 - i : i, x0 = 32 - w - L - 1
      for (let j = 0; j < meio + 2; j++) { const corta = Math.max(0, L - 1 - Math.floor(j * 1.1)), Q = j < m ? R : pe
        for (let i = corta; i < L + 1; i++) t.p(X(x0 + i), y0 + j, Q[i === L && j > 2 ? 1 : l ? (i > 2 ? 3 : 2) : i < 3 ? 4 : 3]) }
      const x1 = 28 - x0
      for (let k = 0; k <= x1; k++) { const Q = meio + k * 0.5 < m ? R : pe, yy = y0 + meio - 1 + Math.round(k * 0.22); for (let j = 0; j < 4; j++) t.p(X(x0 + k), yy + j, k > x1 - 4 ? (j < 2 ? P.S : j < 3 ? P.s : P.t) : Q[j === 0 ? (l ? 3 : 4) : j < 3 ? (l ? 2 : 3) : 1]) } }
    t.maos = [32, y0 + meio + 3] }
  return { e: [32 - w - 4, y0 + 20], d: [32 + w + 4, y0 + 20] } }
/** Saia/barra de y0 a y1 abrindo de w0 a w1, com pregas. */
export function saia(t, y0, y1, w0, w1, R, o = {}) {
  const N = o.pregas || 5; if (t.senta) y1 = Math.min(y1, o.fimSenta ?? 68)
  for (let y = y0; y <= y1; y++) { const u = (y - y0) / (y1 - y0), w = Math.round(w0 + (w1 - w0) * Math.sqrt(u))
    for (let i = -w; i < w; i++) { const v = (i + w) / (2 * w), f = (v * N) % 1, sombra = v > 0.66 ? 1 : 0
      let k = v < 0.24 ? 4 : v < 0.6 ? 3 + (f < 0.45 ? 1 : 0) : 3 - (f > 0.5 ? 1 : 0) - (sombra && f > 0.75 ? 0 : 0); if (f > 0.84 && u > 0.12) k = Math.max(1, k - 1); if (v < 0.07 && u > 0.2 && u < 0.6) k = 5
      t.p(t.esp ? 31 - i : 32 + i, y, y > y1 - (o.barraN || 1) ? (o.barra || R)[Math.max(1, k - (o.barra ? 0 : 1))] : R[k]) } }
}
/** Casaco aberto: dois lados com vao no meio. */
export function casaco(t, y0, y1, w, vao, R, o = {}) { if (t.senta) y1 = Math.min(y1, 66)
  for (let y = y0; y <= y1; y++) { const j = y - y0, a = y > (o.abreEm ?? 99) ? Math.round((y - o.abreEm) * (o.abre || 0)) : 0, e = 0, v = vao + (y > (o.abreEm ?? 99) ? Math.round((y - o.abreEm) * (o.fenda ?? 0.12)) : 0), W2 = w + a
    faixa(t, y, 32 - W2 + e, 31 - v, R, j, { a: 0.45, b: 0.86 }); faixa(t, y, 32 + v, 31 + W2 - e, R, j + 6, { a: 0, b: 0.5 })
    t.p(31 - v, y, (o.borda || R)[o.borda ? 4 : 1]); t.p(32 + v, y, (o.borda || R)[o.borda ? 3 : 1]) }
  if (o.barra) for (const y of [y1]) for (let x = 0; x < W; x++) if (t.tem(x, y) && (x < 32 - vao || x >= 32 + vao) && x >= 32 - w - 6 && x < 32 + w + 6 && Math.abs(x - 31.5) <= w + (y - (o.abreEm ?? y)) * (o.abre || 0)) t.p(x, y, o.barra[x < 32 ? 4 : 2])
}
export function pescoco(t, y, P) { g(t, 28, y, `
  .TTTTTT.
  .tSSstT.
  .tSSstT.
  .TsstTT.`, P) }
/** Rosto do modelo (23 de largura, linhas 11 a 22 da cabeca). `y` = topo da cabeca. */
export function rosto(t, y, P, C, o = {}) {
  const c = { ...P, k: C.K, e: "#231d33", w: "#f8f4f0", i: o.olho || "#4b6272", g: "#cfc8ca", M: o.boca || P.M }
  g(t, 21, y + 8, `
    .....SSSSSSSSSSSSs.....
    .....SSSSSSSSSSSSs.....
    .....SSSSSSSSSSSSs.....
    .....SSSSSSSSSSSss.....
    .....SSSSSSSSSSSss.....
    .....SSSSSSSSSSSss.....
    .kkSkSeeeSSSseeetkstkk.
    ..kSsSweiSSSsweiststk..
    ..kstSwegSSSswegsttTk..
    ..kkTSSSSSttssssstTkk..
    ....kSSSSSSSsssstk.....
    ....kSSSSSMMMssstk.....
    ....kksSSSSSssstkk.....
    .....kkksSSssttkkk.....
    .......kttttttk........`, c, 23)
  if (o.rugas) { for (const [i, j] of [[7, 17], [15, 17], [8, 18], [14, 18]]) t.p(21 + i, y + j, j === 17 ? P.t : P.s) }
  if (o.cilios) { t.p(26, y + 14, "#231d33"); t.p(37, y + 14, "#231d33") }
  if (o.oculos) { const G = o.oculos, q = (i, j, cor) => t.p(21 + i, y + j, cor); for (const x of [5, 12]) { for (let j = 14; j < 17; j++) { q(x, j, G); q(x + 4, j, G) } for (let i = 1; i < 4; i++) { q(x + i, 17, G); q(x + i, 13, G) } } q(10, 15, G); q(11, 15, G) }
}
/** Cabelo solto dos dois lados, por cima dos ombros, da linha 14 ate `fim`. */
export function solto(t, y, C, fim, o = {}) {
  const E = ["Kccb", "Kdcb", "Kdcb", "Kcbb", "Kcba", "Kccb", "Kdcb", "Kccb", "Kcba"], D = ["bbaaK", "cbbaK", "cbaaK", "bbaaK", "bbaaK", "bbaaK", "cbbaK", "bbaaK", "bbaaK"], n = fim - 14
  for (let j = 0; j <= n; j++) { const s = j > 5 ? Math.round(Math.sin(j * (o.onda || 0.5)) * (o.amp ?? 0.6)) : 0, f = n - j, c = f < 2 ? 2 - f : 0, larg = o.larg || 0
    let a = E[j % E.length], b = D[j % D.length]; for (let q = 0; q < larg; q++) { a = a.slice(0, 2) + (j % 6 < 3 ? "c" : "b") + a.slice(2); b = b.slice(0, 1) + "b" + b.slice(1) }
    ;[...a].forEach((k, i) => { if (i >= c) t.p(22 + i + s - (j > 8 ? larg : 0), y + 14 + j, C[f === 0 ? "K" : k]) });[...b].forEach((k, i) => { if (i < b.length - c) t.p(38 + i + s + (j > 8 ? 0 : 0), y + 14 + j, C[f === 0 ? "K" : k]) }) }
}
/** Fecha os vazios entre o cabelo comprido e o pescoco com a sombra do cabelo. */
export function nuca(t, y, C) { for (let j = 18; j < 27; j++) for (let x = 24; x < 40; x++) if (!t.tem(x, y + j)) t.p(x, y + j, C.K) }
