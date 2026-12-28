// Ferramentas dos retratos no estilo novo (regra: .claude/rules/estilo-personagens.md): 120x144, um pixel de
// arte por pixel da interface, o mesmo tamanho de pixel dos personagens no mundo. Manchas chapadas, luz da esquerda.
import { Tela, mix } from "../../scenery/tela.mjs"
export { mix }
export const W = 120, H = 144, K = "#1f1a2e"
/** Cor base -> 5 tons, a mesma conta dos personagens (1 fundo .. 5 luz fria). */
export const tons = (c, luz = 0.26) => [null, mix(c, K, 0.74), mix(c, "#2a2540", 0.5), mix(c, "#34314a", 0.24), c, mix(c, "#cfe0da", luz)]
/** Curva fechada que passa pelos pontos (Catmull-Rom). */
export const curva = (P, n = 10) => P.flatMap((_, i) => { const [a, b, c, d] = [-1, 0, 1, 2].map((k) => P[(i + k + P.length) % P.length]); return Array.from({ length: n }, (_, j) => { const t = j / n; return [0, 1].map((q) => 0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t ** 3)) }) })
const dentro = (P, x, y) => { let d = false; for (let i = 0, j = P.length - 1; i < P.length; j = i++) if (P[i][1] > y !== P[j][1] > y && x < (P[j][0] - P[i][0]) * (y - P[i][1]) / (P[j][1] - P[i][1]) + P[i][0]) d = !d; return d }
export class Retrato extends Tela {
  constructor() { super(W, H) }
  /** Mancha chapada; devolve a mascara para as sombras ficarem dentro da peca. `em` limita a outra mascara. */
  peca(P, c, em) { const m = new Uint8Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (dentro(P, x + 0.5, y + 0.5) && (!em || em[y * W + x])) { m[y * W + x] = 1; if (c) this.p(x, y, c) } return m }
  mole(P, c, em) { return this.peca(curva(P), c, em) }
  /** Linha por dentro da borda da mascara, so' nos lados pedidos: "e" "d" "c" "b". */
  borda(m, c, lados = "edcb") { const V = { e: [-1, 0], d: [1, 0], c: [0, -1], b: [0, 1] }; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (m[y * W + x] && [...lados].some((l) => { const [a, b] = V[l], X = x + a, Y = y + b; return X >= 0 && X < W && Y >= 0 && Y < H && !m[Y * W + X] })) this.p(x, y, c) }
  /** Traco que segue pontos; `g` e' a grossura no meio (afina nas pontas). */
  traco(P, c, g = 1, em) { const C = []; for (let i = 0; i < P.length - 1; i++) { const a = P[Math.max(0, i - 1)], b = P[i], q = P[i + 1], d = P[Math.min(P.length - 1, i + 2)]; const n = Math.max(12, Math.hypot(q[0] - b[0], q[1] - b[1]) * 2); for (let t = 0; t < 1; t += 1 / n) C.push([0, 1].map((k) => 0.5 * (2 * b[k] + (q[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * q[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * q[k] + d[k]) * t ** 3))) }
    C.forEach(([x, y], i) => { const r = Math.max(0.5, g / 2 * Math.sin(Math.PI * (i + 1) / (C.length + 1)) ** 0.6); for (let j = Math.floor(y - r); j <= y + r; j++) for (let k = Math.floor(x - r); k <= x + r; k++) if (Math.hypot(k + 0.5 - x, j + 0.5 - y) <= r + 0.2 && this.dentro(k, j) && (!em || em[j * W + k])) this.p(k, j, c) }) }
  linhas(x, y, txt, cores) { txt.trim().split("\n").forEach((l, j) => [...l.trim()].forEach((c, i) => { if (c !== ".") this.p(x + i, y + j, cores[c]) })) }
}
/** Fundo de papel comum a todos: liso, com a sombra do busto a direita e a beirada mais funda. */
export function fundo(t) { const P = ["#cdb990", "#dccba4", "#e6d9b8"]; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const e = Math.min(x, y, W - 1 - x, H - 1 - y); t.p(x, y, e < 2 ? P[0] : x > 84 + (y - 40) * 0.25 ? P[1] : P[2]) } }
