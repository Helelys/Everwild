// Partes comuns dos chaos em pixel fino: contorno tirado da grama antiga, distancias, terra e folhas.
import { readFileSync } from "node:fs"
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
/** Borrao 7x7 de um campo w x h. */
export function borrao(a, w, h) { const K = [1, 4, 7, 8, 7, 4, 1], t = new Float32Array(w * h), o = new Float32Array(w * h), lim = (v, n) => Math.max(0, Math.min(n - 1, v))
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let s = 0; for (let k = -3; k <= 3; k++) s += K[k + 3] * a[y * w + lim(x + k, w)]; t[y * w + x] = s / 32 }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let s = 0; for (let k = -3; k <= 3; k++) s += K[k + 3] * t[lim(y + k, h) * w + x]; o[y * w + x] = s / 32 } return o }
/** Le o campo com metade da resolucao no ponto (x, y) da arte nova. */
export const amostra = (m, w, h, k = 2) => (x, y) => { const u = Math.max(0, Math.min(w - 1.001, (x + 0.5) / k - 0.5)), v = Math.max(0, Math.min(h - 1.001, (y + 0.5) / k - 0.5)), a = u | 0, b = v | 0, f = u - a, g = v - b; return (m[b * w + a] * (1 - f) + m[b * w + a + 1] * f) * (1 - g) + (m[(b + 1) * w + a] * (1 - f) + m[(b + 1) * w + a + 1] * f) * g }
/** Mascara lisa da grama: so' o corpo conta (as pontas antigas, de 1 a 3 px, somem no borrao). */
export function mascara(velha, S, ignora = []) { const w = velha.w, h = velha.h, W = w * 2, H = h * 2, a = new Float32Array(w * h), M = new Uint8Array(W * H)
  for (let i = 0; i < w * h; i++) a[i] = velha.d[i * 4 + 3] > 0 && !ignora.includes([velha.d[i * 4], velha.d[i * 4 + 1], velha.d[i * 4 + 2]].join()) ? 1 : 0
  const forca = amostra(borrao(a, w, h), w, h); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) M[y * W + x] = forca(x, y) + (ruido(x, y, 9, S) - 0.5) * 0.24 + (ruido(x, y, 4, S + 1) - 0.5) * 0.14 > 0.5 ? 1 : 0
  return M }
/** Distancia (ate' 24) de cada pixel ate' o mais perto com valor `alvo`. */
export function distancia(M, W, H, alvo) { const d = new Uint8Array(W * H).fill(24); for (let i = 0; i < W * H; i++) if (M[i] === alvo) d[i] = 0
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const i = y * W + x; if (x) d[i] = Math.min(d[i], d[i - 1] + 1); if (y) d[i] = Math.min(d[i], d[i - W] + 1) }
  for (let y = H - 1; y >= 0; y--) for (let x = W - 1; x >= 0; x--) { const i = y * W + x; if (x < W - 1) d[i] = Math.min(d[i], d[i + 1] + 1); if (y < H - 1) d[i] = Math.min(d[i], d[i + W] + 1) } return d }
/** Folha de grama: sobe `n` pixels a partir de (x, y), curvando para `lado`; cores da raiz a' ponta. */
export const folha = (g, x, y, n, lado, cores) => { for (let j = 0; j < n; j++) { const t = j / Math.max(1, n - 1); g.p(x + lado * t * t, y - j, cores[Math.min(cores.length - 1, t * cores.length | 0)]) } }
/** Celulas pintadas de uma camada de tiles da cena: [x, y, coluna do atlas]. */
export function celulas(cena, camada) { const b = Buffer.from(readFileSync(cena, "utf8").split(`name="${camada}"`)[1].match(/PackedByteArray\("([^"]+)"\)/)[1], "base64"), o = []; for (let i = 2; i + 12 <= b.length; i += 12) if (b.readInt16LE(i + 4) >= 0) o.push([b.readInt16LE(i), b.readInt16LE(i + 2), b.readInt16LE(i + 6)]); return o }
/** Lista de celulas (PackedVector2Array) guardada na cena com o nome `chave`. */
export function lista(cena, chave) { const n = readFileSync(cena, "utf8").split(chave + " = PackedVector2Array(")[1].split(")")[0].split(",").map(Number), o = []; for (let i = 0; i + 1 < n.length; i += 2) o.push([n[i], n[i + 1]]); return o }
/** Terra pisada: o meio da trilha e' mais claro; sulcos, pedrinhas e torroes longe da beirada. */
export function terra(W, H, S, D, daGrama, solto = () => true) { const t = new Tela(W, H), r = sorte(S + 50)
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = ruido(x, y * 1.7, 46, S + 2) * 0.55 + ruido(x, y * 2, 15, S + 3) * 0.33 + ruido(x, y * 1.6, 5, S + 4) * 0.12 + daGrama[y * W + x] / 24 * 0.2 - 0.1; t.p(x, y, v < 0.33 ? D.media : v < 0.6 ? D.base : v < 0.7 ? D.clara : D.luz) }
  for (let y = 6; y < H - 6; y += 11) for (let x = 6; x < W - 6; x += 13) { const a = x + (r() * 12 | 0), b = y + (r() * 10 | 0), q = r(), n = 3 + (r() * 5 | 0); if (a >= W || b >= H || daGrama[b * W + a] < 7 || !solto(a, b)) continue
    if (q < 0.34) { for (let i = 0; i < n; i++) t.p(a + i, b + (i > n / 2 ? 1 : 0), D.media); for (let i = 1; i < n; i++) t.p(a + i, b + 1 + (i > n / 2 ? 1 : 0), D.luz) }
    else if (q < 0.42) t.grade(a, b, ".ab.\nabbc\nccc.", { a: "#d8d0c4", b: "#b0a79c", c: "#7c7068" })
    else if (q < 0.47) t.grade(a, b, "..aab.\n.aabbc\nabbbcc\n.dcccd\n..ddd.", { a: "#d8d0c4", b: "#b0a79c", c: "#857a72", d: D.fundo })
    else if (q < 0.62) { t.p(a, b, D.brilho); t.p(a + 1, b, D.clara); t.p(a + 1, b + 1, D.escura) }
    else if (q < 0.7) { t.p(a, b, D.escura); t.p(a + 3, b + 1, D.escura); t.p(a + 1, b + 3, D.media) } }
  return t }
