// Tela comum do cenario em PIXEL FINO: 2 pixels de arte por pixel do mundo.
import { deflateSync, inflateSync } from "node:zlib"
import { readFileSync, writeFileSync } from "node:fs"

export const h2 = (c) => [1, 3, 5].map((i) => parseInt(c.slice(i, i + 2), 16))
export const mix = (a, b, t) => { a = h2(a); b = h2(b); return "#" + a.map((v, i) => Math.round(v + (b[i] - v) * t).toString(16).padStart(2, "0")).join("") }
/** Aleatorio com semente (mulberry32). */
export function sorte(s) { return () => { s = (s + 0x6d2b79f5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296 } }
export const acaso = (x, y, s) => { let n = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(s, 1442695041) | 0; n = Math.imul(n ^ (n >>> 13), 1274126177); return ((n ^ (n >>> 16)) >>> 0) / 4294967296 }
/** Ruido suave (0..1) com grade de `e` pixels. */
export function ruido(x, y, e, s) { const u = x / e, v = y / e, a = Math.floor(u), b = Math.floor(v); let f = u - a, g = v - b; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g)
  const p = acaso(a, b, s), q = acaso(a + 1, b, s), r = acaso(a, b + 1, s), t = acaso(a + 1, b + 1, s); return (p + (q - p) * f) * (1 - g) + (r + (t - r) * f) * g }

/** `oy` desloca para baixo o que se pinta: as fachadas altas usam para descer a parede sem mexer no telhado. */
export class Tela {
  constructor(w, h) { this.w = w; this.h = h; this.oy = 0; this.d = Buffer.alloc(w * h * 4) }
  dentro(x, y) { return x >= 0 && y >= 0 && x < this.w && y < this.h }
  p(x, y, c) { x = Math.round(x); y = Math.round(y) + this.oy; if (!this.dentro(x, y)) return; const v = typeof c === "string" ? h2(c) : c, i = (y * this.w + x) * 4; this.d[i] = v[0]; this.d[i + 1] = v[1]; this.d[i + 2] = v[2]; this.d[i + 3] = 255 }
  tem(x, y) { y += this.oy; return this.dentro(x, y) && this.d[(y * this.w + x) * 4 + 3] > 0 }
  /** Desenho em letras: cada letra e' uma cor de `cores`. */
  grade(x, y, linhas, cores) { linhas.trim().split("\n").forEach((l, j) => [...l.trim()].forEach((c, i) => { if (cores[c]) this.p(x + i, y + j, cores[c]) })) }
  cola(o, ox, oy) { for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) if (o.tem(x, y)) { const i = (y * o.w + x) * 4; this.p(ox + x, oy + y, [o.d[i], o.d[i + 1], o.d[i + 2]]) } }
  contorno(c) { const add = []; for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) if (!this.tem(x, y) && (this.tem(x - 1, y) || this.tem(x + 1, y) || this.tem(x, y - 1) || this.tem(x, y + 1))) add.push([x, y]); for (const [x, y] of add) this.p(x, y, typeof c === "function" ? c(x, y) : c) }
  salva(arq) {
    const T = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0 })
    const crc = (b) => { let c = 0xffffffff; for (const v of b) c = T[(c ^ v) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0 }
    const bl = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(crc(b), b.length + 4); return o }
    const raw = Buffer.alloc((this.w * 4 + 1) * this.h); for (let y = 0; y < this.h; y++) this.d.copy(raw, y * (this.w * 4 + 1) + 1, y * this.w * 4, (y + 1) * this.w * 4)
    const ih = Buffer.alloc(13); ih.writeUInt32BE(this.w); ih.writeUInt32BE(this.h, 4); ih.set([8, 6, 0, 0, 0], 8)
    writeFileSync(arq, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), bl("IHDR", ih), bl("IDAT", deflateSync(raw, { level: 9 })), bl("IEND", Buffer.alloc(0))])) }
  ampliada(k) { const o = new Tela(this.w * k, this.h * k); for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) this.d.copy(o.d, (y * o.w + x) * 4, ((y / k | 0) * this.w + (x / k | 0)) * 4, ((y / k | 0) * this.w + (x / k | 0)) * 4 + 4); return o }
  recorte(x0, y0, w, h) { const o = new Tela(w, h); for (let y = 0; y < h; y++) this.d.copy(o.d, y * w * 4, ((y0 + y) * this.w + x0) * 4, ((y0 + y) * this.w + x0 + w) * 4); return o }
}
/** Le um PNG de 8 bits (RGB ou RGBA, sem entrelacamento). */
export function abre(arq) {
  const b = readFileSync(arq); let i = 8, w, h, c; const z = []
  while (i < b.length) { const n = b.readUInt32BE(i), t = b.toString("latin1", i + 4, i + 8), d = b.subarray(i + 8, i + 8 + n); if (t === "IHDR") { w = d.readUInt32BE(0); h = d.readUInt32BE(4); c = d[9] === 6 ? 4 : d[9] === 2 ? 3 : 0; if (!c || d[8] !== 8) throw new Error("PNG nao suportado: " + arq) } if (t === "IDAT") z.push(d); i += n + 12 }
  const r = inflateSync(Buffer.concat(z)), o = new Tela(w, h), L = w * c; let ant = Buffer.alloc(L)
  for (let y = 0; y < h; y++) { const f = r[y * (L + 1)], l = Buffer.from(r.subarray(y * (L + 1) + 1, (y + 1) * (L + 1)))
    for (let x = 0; x < L; x++) { const e = x >= c ? l[x - c] : 0, u = ant[x], q = x >= c ? ant[x - c] : 0; let v = 0; if (f === 1) v = e; else if (f === 2) v = u; else if (f === 3) v = (e + u) >> 1; else if (f === 4) { const p = e + u - q, A = Math.abs(p - e), B = Math.abs(p - u), C = Math.abs(p - q); v = A <= B && A <= C ? e : B <= C ? u : q } l[x] = l[x] + v }
    for (let x = 0; x < w; x++) { for (let k = 0; k < 3; k++) o.d[(y * w + x) * 4 + k] = l[x * c + k]; o.d[(y * w + x) * 4 + 3] = c === 4 ? l[x * c + 3] : 255 } ant = l }
  return o }
