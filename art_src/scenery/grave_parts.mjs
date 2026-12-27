// Pecas de pedra e ferro do cemiterio e da cripta (cemetery.mjs e crypt.mjs), em pixel fino.
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
const S = 20271031
export const PE = ["#1c1a28", "#393848", "#565767", "#777a86", "#9c9fa6", "#c6c8c6"], PM = ["#1d1c26", "#3a3a40", "#575a58", "#767a70", "#999c8a", "#c0c1a8"]
export const FE = ["#14141e", "#262834", "#3c404e", "#5c6272", "#8c94a4"], MA = ["#1e161c", "#352a30", "#4e4044", "#6c5a58", "#8e7a70", "#b3a08e"]
export const SECO = ["#2c2628", "#4a4138", "#6e634c", "#948763", "#b9ab7e", "#dccfa0"], MUSGO = ["#2f3a34", "#46543f", "#64724f"]
export const poli = (V) => (x, y) => { let d = false; for (let i = 0, j = V.length - 1; i < V.length; j = i++) { const [a, b] = V[i], [c, e] = V[j]; if (b > y !== e > y && x < (c - a) * (y - b) / (e - b) + a) d = !d } return d }
/** Pedra lavrada: `f(x, y)` diz onde ha' pedra; `prof` = grossura vista `a direita. A luz vem de cima e da esquerda. */
export function lavra(t, f, cor, s, prof = 5, x0 = 0, y0 = 0, x1 = t.w, y1 = t.h) {
  const b = new Tela(t.w, t.h)
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) if (f(x, y)) for (let k = prof; k > 0; k--) b.p(x + k, y - (k >> 1), cor[k > prof - 1 ? 2 : 1])
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) if (f(x, y)) { const n = ruido(x, y, 11, s) * 0.6 + ruido(x, y * 1.6, 4, s + 1) * 0.4; let k = n < 0.36 ? 2 : n < 0.72 ? 3 : 4
    if (!f(x - 1, y) || !f(x, y - 1)) k = 5; else if (!f(x - 2, y) || !f(x, y - 2)) k = 4; else if (!f(x + 2, y) || !f(x, y + 2)) k = 2; b.p(x, y, cor[k]) }
  b.contorno(cor[0]); for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (b.tem(x, y)) { const i = (y * t.w + x) * 4; t.p(x, y, [b.d[i], b.d[i + 1], b.d[i + 2]]) } }
export const rachadura = (t, x, y, n, s, cor) => { const r = sorte(s); for (let i = 0; i < n; i++) { if (t.tem(x, y)) { t.p(x, y, cor[1]); if (t.tem(x + 1, y)) t.p(x + 1, y, cor[4]) } y++; x += r() < 0.4 ? -1 : r() < 0.5 ? 1 : 0; if (r() < 0.12 && t.tem(x - 2, y)) { t.p(x - 1, y, cor[1]); t.p(x - 2, y + 1, cor[1]) } } }
/** Capim seco no pe' e musgo escorrido. */
export function pe(t, x0, x1, y, s) { const r = sorte(s); for (let x = x0; x < x1; x += 2) { if (r() < 0.25) continue; const n = 3 + r() * 6, l = (r() - 0.5) * 5; for (let k = 0; k < n; k++) t.p(x + l * (k / n) ** 2, y - k, SECO[k < 1 ? 1 : k < n * 0.6 ? 2 : r() < 0.5 ? 3 : 4]) } }
export const musgo = (t, s, forca = 0.7) => { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y) && t.tem(x, y + 1) && t.tem(x, y - 1) && ruido(x, y * 0.7, 9, s) > forca) t.p(x, y, MUSGO[ruido(x, y, 3, s + 1) * 3 | 0]) }
export const barra = (t, x, y0, y1, w = 3) => { for (let y = y0; y <= y1; y++) for (let a = 0; a < w; a++) t.p(x + a, y, FE[a === 0 ? 3 : a === w - 1 ? 1 : 2]) }
export const lanca = (t, x, y) => t.grade(x - 2, y, "...a...\n..aba..\n..abc..\n.abbcc.\n.abbcc.\n..bcc..\n...c...", { a: FE[4], b: FE[3], c: FE[1] })
export const trave = (t, x0, x1, y) => { for (let x = x0; x <= x1; x++) { t.p(x, y, FE[4]); t.p(x, y + 1, FE[2]); t.p(x, y + 2, FE[0]) } }
export const pilarEm = (t, cx, base, alt, l) => { const cor = PE; lavra(t, (x, y) => Math.abs(x - cx) <= l && y >= base - alt && y < base, cor, S + 70, 5)
  for (let y = base - alt + 6, j = 0; y < base; y += 11, j++) for (let x = cx - l + 1; x <= cx + l; x++) { t.p(x, y, cor[1]); if (y + 1 < base) t.p(x, y + 1, cor[4]); if (x === cx - 3 + (j % 2) * 6) for (let k = 1; k < 11 && y + k < base; k++) t.p(x, y + k, cor[1]) }
  lavra(t, (x, y) => Math.abs(x - cx) <= l + 3 && y >= base - alt - 6 && y < base - alt + 1, cor, S + 71, 5); lavra(t, (x, y) => Math.abs(x - cx) <= l + 3 && y >= base - 8 && y < base, cor, S + 72, 5) }
/** Predio de pedra: fachada com fiadas, colunas, frontao, porta. */
export function tumulo({ w, h, meia, alto, porta, colunas, brilho, s, cruz, aberta }) { const t = new Tela(w, h), cx = w / 2 - 4, b = h - 8, cor = PE, y1 = b - alto
  const fiadas = (x0, x1, a, c, k) => { for (let y = a, j = 0; y < c; y += k, j++) for (let x = x0; x <= x1; x++) if (t.tem(x, y)) { t.p(x, y, cor[1]); if (acaso(x >> 1, j, s) < 0.8) t.p(x, y + 1, cor[4]); if ((x + (j & 1) * k) % (k * 2) === 0) for (let q = 1; q < k && y + q < c; q++) { t.p(x, y + q, cor[1]); if (acaso(x, y + q, s) < 0.6) t.p(x + 1, y + q, cor[4]) } } }
  lavra(t, (x, y) => Math.abs(x - cx) <= meia && y >= y1 && y < b, cor, s, 9); fiadas(cx - meia + 1, cx + meia - 1, y1 + 10, b, 12)
  // blocos soltos mais claros ou mais escuros
  for (let y = y1 + 11, j = 0; y < b - 12; y += 12, j++) for (let x = cx - meia; x < cx + meia; x += 24) { const q = acaso(x, j, s + 3), o = (24 - (x + (j & 1) * 12) % 24) % 24; if (q < 0.28) for (let v = 2; v < 11; v++) for (let u = 2; u < 23; u++) { const X = x + o + u, Y = y + v; if (X < cx + meia - 2 && t.tem(X, Y)) { const i = (Y * w + X) * 4, f = q < 0.14 ? 0.8 : 1.12; for (let c = 0; c < 3; c++) t.d[i + c] = Math.min(255, t.d[i + c] * f) } } }
  // porta
  const [pw, ph] = porta, arco = (m) => (x, y) => y < b - 6 && Math.abs(x - cx) <= m && (y >= b - ph || Math.hypot(x - cx, y - (b - ph)) <= m)
  lavra(t, arco(pw + 7), PM, s + 5, 0); const vao = arco(pw)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (vao(x, y)) { const v = (b - y) / (ph + pw), u = Math.abs(x - cx) / pw, n = ruido(x, y, 7, s + 6) * 0.25; const k = 1 - v * 0.75 - u * 0.35 + n; t.p(x, y, !brilho ? (k > 0.8 ? "#1c1a28" : "#0e0c16") : k > 0.95 ? "#c2fbf4" : k > 0.72 ? "#5fd4dc" : k > 0.48 ? "#2b8fb0" : k > 0.25 ? "#1d4a66" : "#122438") }
  if (aberta) { for (let k = 0; k < 5; k++) for (let x = cx - pw; x <= cx + pw; x++) for (let q = 0; q < 6; q++) { const y = b - 12 - k * 6 + q; if (vao(x, y) && Math.abs(x - cx) <= pw - k * 1.5) t.p(x, y, q < 1 ? "#c2fbf4" : q < 3 ? ["#5fd4dc", "#4fb8c8", "#3f9ab2", "#317c98", "#26607c"][k] : ["#2c6a86", "#24566f", "#1d4a66", "#183c54", "#142f44"][k]) } }
  else { for (let x = cx - pw; x <= cx + pw; x += 8) { for (let y = b - ph - pw; y < b - 6; y++) if (vao(x, y)) { t.p(x, y, FE[3]); t.p(x + 1, y, FE[1]); t.p(x + 2, y, FE[0]) } } for (const q of [0.3, 0.75]) for (let x = cx - pw; x <= cx + pw; x++) { const y = b - 6 - ph * q | 0; t.p(x, y, FE[3]); t.p(x, y + 1, FE[1]); t.p(x, y + 2, FE[0]) } }
  for (const c of colunas) { lavra(t, (x, y) => Math.abs(x - cx - c) <= 6 && y >= y1 + 4 && y < b - 4, PM, s + 10 + c, 3); for (let y = y1 + 12; y < b - 12; y++) for (const q of [-3, 1]) { t.p(cx + c + q, y, PM[2]); t.p(cx + c + q + 1, y, PM[5]) } lavra(t, (x, y) => Math.abs(x - cx - c) <= 9 && ((y >= y1 + 2 && y < y1 + 10) || (y >= b - 12 && y < b - 3)), PM, s + 20 + c, 3) }
  // cornija e frontao
  lavra(t, (x, y) => Math.abs(x - cx) <= meia + 7 && y >= y1 - 9 && y < y1 + 3, cor, s + 30, 8); const ap = y1 - 9 - meia * 0.44
  lavra(t, poli([[cx - meia - 9, y1 - 9], [cx, ap - 6], [cx + meia + 9, y1 - 9]]), cor, s + 31, 9)
  for (let y = ap + 8; y < y1 - 14; y++) { const m = (y - ap - 8) / 0.44 - 6; for (let x = cx - m; x <= cx + m; x++) t.p(x, y, cor[ruido(x, y, 12, s + 32) > 0.5 ? 2 : 1]) }
  if (meia > 90) { const y = y1 - 27; for (let j = -9; j <= 8; j++) for (let i = -9; i <= 9; i++) if (i * i + j * j * 1.1 < 78 || (j > 3 && Math.abs(i) < 5)) t.p(cx + i, y + j, cor[i < -3 ? 5 : i > 4 ? 3 : 4]); for (const l of [-4, 4]) for (let j = -2; j <= 2; j++) for (let i = -2; i <= 2; i++) if (i * i + j * j < 6) t.p(cx + l + i, y + j, "#14101a"); t.p(cx, y + 4, "#14101a"); t.p(cx, y + 5, "#14101a"); for (const i of [-3, 0, 3]) t.p(cx + i, y + 8, "#14101a") } // caveira do frontao
  if (cruz) lavra(t, (x, y) => (Math.abs(x - cx) <= 3 && y >= ap - 38 && y < ap - 3) || (Math.abs(x - cx) <= 11 && y >= ap - 30 && y < ap - 23), cor, s + 33, 4)
  // degraus
  for (const [k, m] of [[0, pw + 26], [1, pw + 34]]) lavra(t, (x, y) => Math.abs(x - cx) <= m && y >= b - 6 + k * 6 && y < b + 1 + k * 6, PM, s + 40 + k, 3)
  rachadura(t, cx - meia + 24, y1 + 14, 46, s + 50, cor); rachadura(t, cx + meia - 14, y1 + 6, 34, s + 51, cor); musgo(t, s + 52, 0.75)
  if (brilho) for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (vao(x, y)) { /* o musgo nao cobre a luz */ const v = (b - y) / (ph + pw), u = Math.abs(x - cx) / pw, i = (y * w + x) * 4; if (t.d[i + 1] > 60 && t.d[i + 2] < 80) t.p(x, y, v < 0.5 && u < 0.6 ? "#5fd4dc" : "#1d4a66") }
  pe(t, 2, cx - pw - 34, h - 4, s + 53); pe(t, cx + pw + 38, w - 2, h - 4, s + 54); return t }
