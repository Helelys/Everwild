// Pinta um Lumon em PIXEL FINO (2 pixels de arte por pixel da tela) a partir das poses de referencia:
// refaz os contornos no dobro do tamanho, da' volume com luz de cima e da esquerda e aplica a textura de cada material.
import { inflateSync } from "node:zlib"
import { readFileSync } from "node:fs"
import { Tela, h2, ruido, acaso } from "../scenery/tela.mjs"

/** Le um PNG de paleta ou RGBA e devolve as cores por pixel (null = vazio). */
export function poses(arq) {
  const b = readFileSync(arq); let i = 8, w, h, t, bits, pal, tr = []; const z = []
  while (i < b.length) { const n = b.readUInt32BE(i), k = b.toString("latin1", i + 4, i + 8), d = b.subarray(i + 8, i + 8 + n); if (k === "IHDR") { w = d.readUInt32BE(0); h = d.readUInt32BE(4); bits = d[8]; t = d[9] } else if (k === "PLTE") pal = d; else if (k === "tRNS") tr = d; else if (k === "IDAT") z.push(d); i += n + 12 }
  const c = t === 6 ? 4 : 1, L = Math.ceil(w * c * bits / 8), r = inflateSync(Buffer.concat(z)), cor = []; let ant = Buffer.alloc(L)
  for (let y = 0; y < h; y++) { const f = r[y * (L + 1)], l = Buffer.from(r.subarray(y * (L + 1) + 1, (y + 1) * (L + 1)))
    for (let x = 0; x < L; x++) { const e = x >= c ? l[x - c] : 0, u = ant[x], q = x >= c ? ant[x - c] : 0, p = e + u - q, pe = Math.abs(p - e), pu = Math.abs(p - u), pq = Math.abs(p - q); l[x] = (l[x] + [0, e, u, (e + u) >> 1, pe <= pu && pe <= pq ? e : pu <= pq ? u : q][f]) & 255 }
    for (let x = 0; x < w; x++) { if (c === 4) cor.push(l[x * 4 + 3] ? [l[x * 4], l[x * 4 + 1], l[x * 4 + 2]] : null); else { const k = (l[x * bits >> 3] >> (8 - bits - (x * bits & 7))) & ((1 << bits) - 1); cor.push((tr[k] ?? 255) ? [pal[k * 3], pal[k * 3 + 1], pal[k * 3 + 2]] : null) } } ant = l }
  return { w, h, cor } }

const dobra = (g) => { const { w, h, v } = g, o = new Array(w * h * 4), at = (x, y) => x < 0 || y < 0 || x >= w || y >= h ? 0 : v[y * w + x] // Scale2x: diagonais lisas sem borrar
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const p = at(x, y), a = at(x, y - 1), b = at(x + 1, y), c = at(x - 1, y), d = at(x, y + 1), k = y * 2 * w * 2 + x * 2
    o[k] = c === a && c !== d && a !== b ? a : p; o[k + 1] = a === b && a !== c && b !== d ? b : p; o[k + w * 2] = d === c && d !== b && c !== a ? c : p; o[k + w * 2 + 1] = b === d && b !== a && d !== c ? d : p }
  return { w: w * 2, h: h * 2, v: o } }
const metade = (g) => { const w = g.w / 2, h = g.h / 2, v = []; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const q = [0, 1, g.w, g.w + 1].map((k) => g.v[y * 2 * g.w + x * 2 + k]); v.push(q.reduce((m, a) => q.filter((b) => b === a).length > q.filter((b) => b === m).length ? a : m, q[0])) } return { w, h, v } }
const borra = (a, w, h, r) => { for (const [dx, dy] of [[1, 0], [0, 1], [1, 0], [0, 1]]) { const o = new Float32Array(a.length); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let s = 0, n = 0; for (let k = -r; k <= r; k++) { const X = x + k * dx, Y = y + k * dy; if (X >= 0 && Y >= 0 && X < w && Y < h) { s += a[Y * w + X]; n++ } } o[y * w + x] = s / n } a = o } return a }

/**
 * cfg.cores: { "#hex": [material, tom 0..1] }; cfg.materiais: { nome: { rampa, textura, base, luz } };
 * cfg.troca(x, y, material, tom) corrige por posicao (pixels da pose); cfg.traco: cor do contorno.
 * Devolve o mapa pronto para pintar: assim cada quadro pode ondular o fogo antes da pintura.
 */
export function prepara(arq, cfg) {
  const o = poses(arq), M = 4, w = o.w + M * 2, h = o.h + M * 2, chaves = [null], idx = new Map(), v = new Array(w * h).fill(0), pal = Object.entries(cfg.cores).map(([c, q]) => [h2(c), q])
  for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) { const c = o.cor[y * o.w + x]; if (!c) continue; let m = 1e9, q; for (const [p, k] of pal) { const d = (p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 + (p[2] - c[2]) ** 2; if (d < m) { m = d; q = k } }
    const orig = q; q = cfg.troca?.(x, y, q[0], q[1]) ?? q; if (!q[0]) continue
    const f = cfg.fiel?.findIndex(([X, Y, rx, ry]) => ((x - X) / rx) ** 2 + ((y - Y) / ry) ** 2 <= 1) ?? -1; if (f >= 0) q = ["fiel", cfg.fielCor?.(c, f) ?? c]; else if (cfg.olhos) for (const e of cfg.olhos) if (e.pele && ((x - e.x) / (e.rx + (e.bravo ? 1.6 : 1))) ** 2 + ((y - e.y) / (e.ry + (e.bravo ? 2.6 : 1))) ** 2 <= 1 && !(orig[0] === "traco" && [-1, 1, -o.w, o.w].some((d) => !o.cor[y * o.w + x + d]))) q = e.pele
    const n = q.join(); if (!idx.has(n)) { idx.set(n, chaves.length); chaves.push(q) } v[(y + M) * w + x + M] = idx.get(n) }
  // pixel solto de outro material (sobra da conversao) vira o do lado; `miudo` protege detalhes de um pixel
  if (cfg.miudo) for (let k = 0; k < 2; k++) { const a = v.slice(), M8 = [-w - 1, -w, -w + 1, -1, 1, w - 1, w, w + 1]; for (let i = w; i < w * h - w; i++) { const m = chaves[a[i]]?.[0]; if (!m || m === "traco" || m === "fiel" || cfg.miudo.includes(m) || M8.some((d) => a[i + d] !== a[i] && chaves[a[i + d]]?.[0] === m) || M8.filter((d) => a[i + d] === a[i]).length > 1) continue; const n = {}; for (const d of M8) if (a[i + d]) n[a[i + d]] = (n[a[i + d]] ?? 0) + 1; const q = Object.entries(n).filter(([c]) => chaves[c][0] !== m && chaves[c][0] !== "fiel").sort((p, q) => q[1] - p[1])[0]; if (q) v[i] = +q[0] } }
  const g = metade(dobra(dobra({ w, h, v }))); return { w: g.w, h: g.h, v: g.v, chaves, margem: M * 2 } }

/** `onda(x, y)` devolve de onde copiar cada pixel (para o fogo se mexer) ou null para deixar como esta'. */
export function pinta(g, cfg, onda = null, semente = 0) {
  const { w, h, chaves } = g, v = onda ? g.v.slice() : g.v, N = w * h, t = new Tela(w, h)
  if (onda) for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const q = onda(x, y); if (!q) continue; const X = Math.round(q[0]), Y = Math.round(q[1]); v[y * w + x] = X < 0 || Y < 0 || X >= w || Y >= h ? 0 : g.v[Y * w + X] }
  const mat = v.map((k) => chaves[k]?.[0]), tom = Float32Array.from(v, (k) => +chaves[k]?.[1] || 0), nomes = Object.keys(cfg.materiais)
  // contorno firme: falha de cor clara no meio do contorno de fora vira traco (efeitos sem contorno ficam como estao)
  if (cfg.miudo) for (let r = 0; r < 2; r++) { const a = mat.slice(), beira = (i) => a[i] && [-1, 1, -w, w].some((d) => !a[i + d]); for (let i = 0; i < N; i++) if (a[i] && a[i] !== "traco" && a[i] !== "fiel" && beira(i)) { let n = 0; for (let y = -3; y <= 3; y++) for (let x = -3; x <= 3; x++) { const j = i + y * w + x; if (a[j] === "traco" && beira(j)) n++ } if (n > 2) mat[i] = "traco" } }
  // material vizinho de cada traco: a linha de dentro usa o tom escuro dele
  const perto = mat.slice(); for (let r = 0; r < 4; r++) { const a = perto.slice(); for (let i = 0; i < N; i++) if (a[i] === "traco") for (const d of [-w, -1, 1, w]) if (a[i + d] && a[i + d] !== "traco") { perto[i] = a[i + d]; break } }
  // altura: distancia ate' a borda do material, borrada; o declive da' a luz
  let dist = new Float32Array(N); for (let i = 0; i < N; i++) dist[i] = mat[i] && mat[i] !== "traco" ? 99 : 0
  for (const s of [1, -1]) for (let k = 0; k < N; k++) { const i = s > 0 ? k : N - 1 - k; if (dist[i]) for (const [d, c] of [[-s, 1], [-w * s, 1], [-w * s - s, 1.4], [-w * s + s, 1.4]]) { const a = dist[i + d]; if (a !== undefined && a + c < dist[i]) dist[i] = a + c } }
  const alt = borra(dist.map((d) => Math.sqrt(Math.min(d, cfg.relevo ?? 16)) * 4), w, h, 2)
  // tom de origem suavizado so' dentro do proprio material
  const suave = {}; for (const n of nomes) { const a = new Float32Array(N), p = new Float32Array(N); for (let i = 0; i < N; i++) if (mat[i] === n) { a[i] = tom[i]; p[i] = 1 } const r = cfg.materiais[n].borra ?? 1, A = borra(a, w, h, r), P = borra(p, w, h, r); suave[n] = A.map((q, i) => P[i] ? q / P[i] : 0) }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const i = y * w + x, m = mat[i]; if (!m) continue
    if (m === "fiel") { t.p(x, y, chaves[v[i]][1]); continue }
    if (m === "traco") { const fora = [-1, 1, -w, w].some((d) => !mat[i + d]), R = cfg.materiais[perto[i]]?.rampa; const largo = cfg.miudo && [-2, 2, -w * 2, w * 2, -3, 3, -w * 3, w * 3].some((d) => !mat[i + d]); t.p(x, y, fora || largo || !R ? (cfg.materiais[perto[i]]?.traco ?? cfg.traco) : cfg.materiais[perto[i]].linha ?? R[0]); continue }
    const q = cfg.materiais[m], R = q.rampa, gx = (alt[i + 1] ?? 0) - (alt[i - 1] ?? 0), gy = (alt[i + w] ?? 0) - (alt[i - w] ?? 0)
    const luz = Math.max(-1, Math.min(1, (gx * 0.55 + gy * 0.85) * 0.75)), tex = q.textura ? q.textura(x, y, semente) : 0
    let k = (q.base ?? 0) + suave[m][i] * (q.peso ?? 0.6) * (R.length - 1) + luz * (q.luz ?? 1.2) + tex
    t.p(x, y, R[Math.max(0, Math.min(R.length - 1, Math.round(k)))]) }
  // contorno de fora: um pixel so', na cor escura do material (some a linha dupla)
  return t }

/** Pelo: mechas curtas e finas que seguem a direcao `ang(x, y)`. */
export const pelo = (forca, ang, s = 7) => (x, y) => { const a = ang(x, y), c = Math.cos(a), d = Math.sin(a), u = x * c + y * d, v = -x * d + y * c; const linha = ruido(u / 7, v / 1.6, 1, s), tufo = ruido(u / 11, v / 5, 1, s + 1); return ((linha - 0.5) * 1.5 + (tufo - 0.5) * 1.3) * forca }
export { Tela, ruido, acaso }
