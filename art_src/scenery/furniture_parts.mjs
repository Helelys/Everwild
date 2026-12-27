// Partes comuns dos moveis em pixel fino: madeiras, tampos, potes, livros, cadeira, poltrona e a tira de 3 vistas.
import { Tela, acaso, ruido } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const { TOM, caixa } = P
export { TOM, caixa }
export const M = 6, lim = (k) => Math.max(1, Math.min(5, Math.round(k))), K = "#24130f"
export const PALHA = ["#6a4a1c", "#8a6424", "#b0842f", "#d0a444", "#e8c468", "#f8e8a4"], W = TOM.tabua, E = TOM.escura, F = TOM.ferro, Z = ["#2a2c3c", "#4c5268", "#6c748a", "#8e98aa", "#b4bec8", "#e4eaee"]
export const VERM = ["#4c1420", "#7c202c", "#a8303a", "#cc4648", "#e46c60", "#f8a08c"], AZUL = ["#1e2a58", "#30468a", "#4664b0", "#6484d0", "#8caae8", "#c0d4f8"], CREME = ["#8c7860", "#b8a484", "#d8c8a8", "#ece0c4", "#f8f0dc", "#fffcf0"], VERDE = ["#173a2a", "#24583a", "#357a48", "#529c54", "#80c068", "#b4e08c"], OURO = ["#5a3418", "#98602a", "#c88c38", "#e8b848", "#f8d878", "#fff4c0"]
export const novo = (w, h) => new Tela(w + M * 2, h)
/** Sombra no chao, dos lados e na frente do que ja' foi pintado. */
export function sombra(t, n = 7) { let a = t.w, b = 0; for (let y = t.h - n - 5; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y)) { a = Math.min(a, x); b = Math.max(b, x) }
  a = Math.max(0, a - 3); b = Math.min(t.w - 1, b + 4); for (let y = t.h - n; y < t.h; y++) for (let x = a; x <= b; x++) if (!t.tem(x, y) && ((x - (a + b) / 2) / ((b - a) / 2)) ** 6 + ((y - t.h + n / 2) / (n / 2 + 0.5)) ** 4 < 1) { t.p(x, y, "#1c1012"); t.d[(y * t.w + x) * 4 + 3] = 84 } return t }
/** Madeira deitada ou em pe', com veio e quina. */
export const madeira = (t, x, y, w, h, C, s, tom = 3) => { const deit = w > h; caixa(t, x, y, w, h, (i, j) => { let l = tom + (ruido(deit ? (x + i) : (x + i) * 5, deit ? (y + j) * 5 : y + j, 10, s) - 0.5) * 2; if (j === 0 || i === 0) l = tom + 1.4; if (j === h - 1 || i === w - 1) l = 1; if (i > w * 0.86) l -= 0.7; return C[lim(l)] }) }
/** Tampo visto de cima: tabuas compridas e a borda da frente. */
export const tampo = (t, x, y, w, d, C, s, borda = 4) => { caixa(t, x, y, w, d, (i, j) => C[lim(j === 0 || i === 0 ? 5 : 4 + (ruido(x + i, (y + j) * 4, 12, s) - 0.5) * 2.2 - (d > 10 && j % 7 === 6 ? 1.4 : 0) - (i > w * 0.85 ? 0.6 : 0))]); caixa(t, x, y + d, w, borda, (i, j) => C[j === 0 ? 5 : j === borda - 1 ? 1 : i > w * 0.85 ? 2 : 3]) }
export const bola = (t, cx, cy, rx, ry, C, f) => { for (let j = -Math.ceil(ry); j <= ry; j++) for (let i = -Math.ceil(rx); i <= rx; i++) { const d = (i / rx) ** 2 + (j / ry) ** 2; if (d <= 1) t.p(cx + i, cy + j, f?.(i, j, d) ?? C[lim(3.4 - (i / rx + j / ry * 1.2) * 1.5)]) } }
export const contorno = (t) => { t.contorno(K); return t }
export const feno = (t, x0, x1, y, h, s) => { for (let x = x0; x <= x1; x++) { const top = Math.round(acaso(x >> 1, 1, s) * 3); for (let j = top; j < h; j++) t.p(x, y + j, PALHA[lim(3.4 + (ruido(x * 2, j * 3 + y, 4, s) - 0.5) * 4 - j / h)]) } for (let x = x0 + 1; x < x1; x += 5) { const d = acaso(x, 2, s) > 0.5 ? 1 : -1; for (let k = 0; k < 4; k++) t.p(x + k * d, y + 1 - k * 0.5 + acaso(x, 3, s) * 3, PALHA[5]) } }
export const pote = (t, x, y, w, h, C, tampa) => { caixa(t, x, y, w, h, (i, j) => j < 3 ? (j === 0 ? tampa[5] : j === 2 ? tampa[1] : tampa[3]) : i === 1 ? "#ffffff" : i === 0 ? C[4] : i > w - 3 ? C[2] : C[3]); caixa(t, x + 2, y + (h >> 1), w - 4, Math.max(2, h * 0.24 | 0), () => CREME[4]) }
export const pes = (t, x, y, w, h, C, l = 5) => { for (const q of [x, x + w - l]) madeira(t, q, y, l, h, C, q, 2.4) }
export const tira = (cw, h, f) => () => { const t = new Tela(cw * 3, h); for (let v = 0; v < 3; v++) { const q = new Tela(cw, h); f(q, v); contorno(q); sombra(q, 5); for (let y = 0; y < h; y++) q.d.copy(t.d, (y * t.w + v * cw) * 4, y * cw * 4, (y + 1) * cw * 4) } return t }
/** Cadeira: 0 de frente, 1 de lado (encosto a esquerda), 2 de costas. */
export const cadeira = (t, x, y, v, C, A) => { if (v === 1) { madeira(t, x + 1, y + 2, 5, 42, C, 3, 3); madeira(t, x + 20, y + 28, 4, 16, C, 4, 2.4); caixa(t, x + 2, y, 4, 3, () => C[5]); caixa(t, x + 3, y + 22, 22, 9, (i, j) => j < 5 ? (A ?? C)[lim(j === 0 ? 5 : 4 - i / 14)] : C[j === 5 ? 4 : j === 8 ? 1 : 3]); madeira(t, x + 5, y + 37, 16, 3, C, 5, 2); return }
  if (v === 0) { for (const q of [1, 22]) { madeira(t, x + q, y + 2, 5, 40, C, q, 3); caixa(t, x + q, y, 5, 3, (i, j) => j === 0 && i % 4 === 0 ? null : C[5]) } for (const j of [4, 11, 18]) caixa(t, x + 6, y + j, 16, 4, (i, k) => C[[5, 4, 3, 1][k]]); caixa(t, x + 1, y + 22, 26, 13, (i, j) => j < 8 ? (A ?? C)[lim(j === 0 ? 5 : 4.2 - i / 16 + (A ? 0 : (ruido(i, j * 5, 9, 4) - 0.5) * 2))] : C[j === 8 ? 5 : j === 12 ? 1 : 3]); for (const q of [2, 21]) madeira(t, x + q, y + 35, 5, 10, C, q, 2.4); madeira(t, x + 7, y + 39, 14, 3, C, 8, 2); return }
  for (const q of [2, 21]) madeira(t, x + q, y + 28, 5, 11, C, q, 2); caixa(t, x + 2, y + 21, 24, 8, (i, j) => (A ?? C)[lim(j === 7 ? 1 : 3 - i / 16)]); for (const q of [1, 22]) { madeira(t, x + q, y + 1, 5, 30, C, q, 2.8); caixa(t, x + q, y, 5, 2, () => C[5]) } for (const j of [3, 10, 17]) caixa(t, x + 6, y + j, 16, 5, (i, k) => C[[4, 3, 3, 2, 0][k]]) }
/** Poltrona de frente. */
export const poltrona = (t, x, y, w, h, C, almofada) => { pes(t, x + 4, y + h - 7, w - 8, 6, E, 5); const o = w * 0.2 | 0; caixa(t, x + 4, y, w - 8, h * 0.66 | 0, (i, j) => j < 4 && Math.min(i, w - 9 - i) < 4 - j ? null : C[lim(j < 2 ? 5 : (i + 2) % 9 === 0 && j < h * 0.5 && j > 5 ? 2.4 : 3.6 - i / w * 1.4)]); for (let q = 0; q < 2; q++) for (let i = 0; i < 3; i++) t.p(x + w * 0.3 + i * w * 0.2, y + 9 + q * 8, C[1])
  caixa(t, x + o, y + h * 0.5, w - o * 2, h * 0.36 | 0, (i, j) => C[lim(j === 0 ? 5 : j < h * 0.17 ? 4 - i / w : j < h * 0.17 + 2 ? 1 : 3 - i / w)]); for (const q of [0, w - o - 1]) caixa(t, x + q, y + h * 0.36, o + 1, h * 0.52 | 0, (i, j) => j === 0 && (i === 0 || i === o) ? null : C[lim(j < 5 ? 5 - (i > o - 2 ? 1 : 0) : (q ? 2.6 : 3.4) - i / o)])
  if (almofada) caixa(t, x + w / 2 - 8, y + h * 0.27, 16, 15, (i, j) => { const b = Math.min(i, j, 15 - i, 14 - j); return b === 0 && (i + j) % 14 < 2 ? null : almofada[lim(b < 2 ? (i + j < 15 ? 5 : 2) : (i + j) % 6 === 0 ? 2 : 4 - i / 10)] }) }
export const PO = { wood: [W, F, OURO], stone: [["#282a36", "#4a4e5e", "#666c7c", "#848a98", "#a4aab4", "#ccd0d4"], F, OURO], copper: [["#3c1a14", "#743420", "#a4502c", "#cc7040", "#e89860", "#fcc894"], F, Z], emerald: [["#0c3428", "#14583e", "#1e8058", "#30a874", "#60d09c", "#acf4cc"], OURO, OURO], obsidian: [["#120c20", "#241a3c", "#382858", "#503c7c", "#745ca8", "#ac94dc"], ["#281430", "#54246c", "#8038a0", "#b058d0", "#d890f0", "#f8d0ff"], OURO] }
export const ROXO = ["#241440", "#3e2566", "#5a388c", "#7850ae", "#9c78ce", "#ccb0f0"], NOITE = ["#14121c", "#24222e", "#343340", "#474654", "#646274", "#928fa2"]
/** Almofada ou travesseiro de cantos redondos. */
export const almofada = (t, x, y, w, h, C) => caixa(t, x, y, w, h, (i, j) => { const a = Math.min(i, w - 1 - i), b = Math.min(j, h - 1 - j); return a + b < 2 ? null : C[lim(Math.min(a, b) < 1 ? (i + j < (w + h) / 2 ? 4 : 2) : 5.2 - (i / w + j / h * 1.4) * 1.3)] })
/** Poste com bolinha no topo. */
export const poste = (t, x, y, l, h, C, B = C) => { madeira(t, x, y, l, h, C, x, 3); bola(t, x + (l - 1) / 2, y, l / 2 + 0.2, l / 2 - 0.1, B) }
/** Salva as tiras e, se pedido, uma folha para conferir. */
export function grava(O, R, previa, larg = 640) { const v = new Tela(larg, 900); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#96603c"); let x = 4, y = 4, a = 0
  for (const [n, f] of Object.entries(O)) { const t = f(); t.salva(`${R}/art/farm/${n}.png`); if (x + t.w > v.w) { x = 4; y += a + 4; a = 0 } v.cola(t, x, y); x += t.w + 4; a = Math.max(a, t.h) }
  if (previa) v.recorte(0, 0, larg, y + a + 4).ampliada(3).salva(previa) }
