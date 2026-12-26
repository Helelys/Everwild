// Pincel digital dos retratos (2026-12-26): pintura por codigo, sem dependencias.
// Coordenadas em 480x576; pinta no dobro e reduz no fim (bordas suaves).
import { deflateSync } from "node:zlib"
import { writeFileSync } from "node:fs"

export const W = 480, H = 576, K = 2
const w = W * K, h = H * K
const buf = new Float32Array(w * h * 3)
let clipMask = null

let s = 7
export const seed = (n) => (s = n)
export const rnd = (a = 0, b = 1) => { s = (s * 1664525 + 1013904223) >>> 0; return a + (b - a) * (s / 4294967296) }
export const hex = (c) => typeof c === "string" ? [1, 3, 5].map((i) => parseInt(c.slice(i, i + 2), 16)) : c
export const mix = (a, b, t) => { a = hex(a); b = hex(b); return a.map((v, i) => v + (b[i] - v) * t) }
export const ramp = (cores, t) => { t = Math.max(0, Math.min(0.9999, t)) * (cores.length - 1); return mix(cores[t | 0], cores[(t | 0) + 1], t % 1) }

// posicao da cabeca: gira (graus), aumenta e desloca tudo que for pintado depois
let pose = null
export function posiciona(graus = 0, escala = 1, cx = 240, cy = 420, dx = 0, dy = 0) { const a = graus * Math.PI / 180
  pose = graus || escala !== 1 || dx || dy ? { c: Math.cos(a) * escala, s: Math.sin(a) * escala, e: escala, cx, cy, dx, dy } : null }
const leva = ([x, y]) => pose ? [pose.cx + pose.dx + (x - pose.cx) * pose.c - (y - pose.cy) * pose.s, pose.cy + pose.dy + (x - pose.cx) * pose.s + (y - pose.cy) * pose.c] : [x, y]

// curva Catmull-Rom por pontos [x, y, x, y, ...]
export function curva(p, fechada = false, passo = 12) {
  const n = p.length / 2, r = []
  const P = (i) => { i = fechada ? (i + n) % n : Math.max(0, Math.min(n - 1, i)); return [p[2 * i], p[2 * i + 1]] }
  for (let i = 0; i < (fechada ? n : n - 1); i++) {
    const [a, b, c, d] = [P(i - 1), P(i), P(i + 1), P(i + 2)]
    for (let k = 0; k < passo; k++) { const t = k / passo
      r.push([0, 1].map((e) => 0.5 * (2 * b[e] + (c[e] - a[e]) * t + (2 * a[e] - 5 * b[e] + 4 * c[e] - d[e]) * t * t + (3 * b[e] - a[e] - 3 * c[e] + d[e]) * t ** 3))) }
  }
  if (!fechada) r.push(P(n - 1))
  return r.map(leva)
}

// mascara de uma forma fechada, com desfoque opcional
export function forma(p, blur = 0) {
  const q = curva(p, true).map(([x, y]) => [x * K, y * K]), m = blur * K, xs = q.map((v) => v[0]), ys = q.map((v) => v[1])
  const x0 = Math.max(0, Math.floor(Math.min(...xs) - 2 * m)), y0 = Math.max(0, Math.floor(Math.min(...ys) - 2 * m))
  const x1 = Math.min(w, Math.ceil(Math.max(...xs) + 2 * m) + 1), y1 = Math.min(h, Math.ceil(Math.max(...ys) + 2 * m) + 1)
  const mw = Math.max(1, x1 - x0), mh = Math.max(1, y1 - y0); let a = new Float32Array(mw * mh)
  for (let y = 0; y < mh; y++) {
    const c = [], yy = y + y0 + 0.5
    for (let i = 0; i < q.length; i++) { const [ax, ay] = q[i], [bx, by] = q[(i + 1) % q.length]
      if (ay <= yy !== by <= yy) c.push(ax + (yy - ay) / (by - ay) * (bx - ax)) }
    c.sort((u, v) => u - v)
    for (let i = 0; i + 1 < c.length; i += 2) for (let x = Math.max(0, Math.round(c[i] - x0)); x < Math.min(mw, Math.round(c[i + 1] - x0)); x++) a[y * mw + x] = 1
  }
  if (m >= 1) for (let k = 0; k < 2; k++) a = borra(a, mw, mh, Math.round(m / 1.4))
  return { x: x0, y: y0, w: mw, h: mh, a }
}
function borra(a, mw, mh, r) {
  const t = new Float32Array(a.length), o = new Float32Array(a.length), n = 2 * r + 1
  for (let y = 0; y < mh; y++) { let v = 0
    for (let x = -r; x < mw; x++) { if (x + r < mw) v += a[y * mw + x + r]; if (x - r - 1 >= 0) v -= a[y * mw + x - r - 1]; if (x >= 0) t[y * mw + x] = v / n } }
  for (let x = 0; x < mw; x++) { let v = 0
    for (let y = -r; y < mh; y++) { if (y + r < mh) v += t[(y + r) * mw + x]; if (y - r - 1 >= 0) v -= t[(y - r - 1) * mw + x]; if (y >= 0) o[y * mw + x] = v / n } }
  return o
}
const clipEm = (x, y) => { if (!clipMask) return 1; const c = clipMask, i = x - c.x, j = y - c.y; return i < 0 || j < 0 || i >= c.w || j >= c.h ? 0 : c.a[j * c.w + i] }
const poe = (x, y, c, a) => { a *= clipEm(x, y); if (a <= 0.002) return; const i = (y * w + x) * 3; for (let e = 0; e < 3; e++) buf[i + e] += (c[e] - buf[i + e]) * a }

// tudo que `fn` pinta fica dentro de `m`
export function dentro(m, fn) { const antes = clipMask; clipMask = m; fn(); clipMask = antes }
export function enche(m, cor, alfa = 1) { const c = typeof cor === "function" ? null : hex(cor)
  for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) { const a = m.a[y * m.w + x]; if (a) poe(x + m.x, y + m.y, c ?? cor((x + m.x) / K, (y + m.y) / K), a * alfa) } }
// mancha macia: forma desfocada
export const mancha = (p, cor, alfa = 1, blur = 8) => enche(forma(p, blur), cor, alfa)
export const bola = (x, y, rx, ry, cor, alfa = 1, blur = 6) => mancha([x - rx, y, x - rx * 0.7, y - ry * 0.7, x, y - ry, x + rx * 0.7, y - ry * 0.7, x + rx, y, x + rx * 0.7, y + ry * 0.7, x, y + ry, x - rx * 0.7, y + ry * 0.7], cor, alfa, blur)

// pincelada: afina nas pontas; `seco` deixa falhas de cerda
export function traco(p, larg, cor, { alfa = 1, ini = 0, fim = 0, seco = 0, passo = 10, meio = 0.5 } = {}) {
  const q = Array.isArray(p[0]) ? p : curva(p, false, passo), c = hex(cor), L = [0]
  larg *= pose?.e ?? 1
  for (let i = 1; i < q.length; i++) L.push(L[i - 1] + Math.hypot(q[i][0] - q[i - 1][0], q[i][1] - q[i - 1][1]))
  const T = L.at(-1) || 1, cerda = Array.from({ length: 9 }, () => rnd()), feito = new Map()
  for (let i = 1; i < q.length; i++) {
    const [ax, ay] = q[i - 1].map((v) => v * K), [bx, by] = q[i].map((v) => v * K), dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy || 1e-6, R = larg * K / 2 + 1.5
    for (let y = Math.max(0, Math.floor(Math.min(ay, by) - R)); y <= Math.min(h - 1, Math.max(ay, by) + R); y++)
      for (let x = Math.max(0, Math.floor(Math.min(ax, bx) - R)); x <= Math.min(w - 1, Math.max(ax, bx) + R); x++) {
        const u = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / l2)), t = (L[i - 1] + (L[i] - L[i - 1]) * u) / T
        const g = t < meio ? ini + (1 - ini) * Math.sin(t / meio * Math.PI / 2) : fim + (1 - fim) * Math.cos((t - meio) / (1 - meio) * Math.PI / 2)
        const r = larg * K / 2 * g, d = Math.hypot(x - ax - dx * u, y - ay - dy * u); let a = Math.max(0, Math.min(1, r - d + 0.5))
        if (!a) continue
        if (seco) { const lado = Math.sign(dx * (y - ay) - dy * (x - ax)) * d / (r + 0.01), b = cerda[Math.min(8, Math.floor((lado + 1) * 4.5))]; a *= 1 - seco * Math.max(0, Math.min(1, (t * 1.3 - 0.35 + b * 0.7 - 0.35) * 2)) }
        const k = y * w + x; if (a > (feito.get(k) ?? 0)) feito.set(k, a)
      } }
  for (const [k, a] of feito) poe(k % w, (k / w) | 0, c, a * alfa)
}
// curva paralela, deslocada `d` para a esquerda do caminho
export const ao_lado = (p, d) => { d *= pose?.e ?? 1; const q = curva(p, false, 10); return q.map(([x, y], i) => { const a = q[Math.max(0, i - 1)], b = q[Math.min(q.length - 1, i + 1)], n = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1
  const t = Math.sin(Math.PI * Math.min(1, i / (q.length - 1) * 0.9 + 0.1)); return [x + (b[1] - a[1]) / n * d * t, y - (b[0] - a[0]) / n * d * t] }) }
// mecha de cabelo: contorno, sombra de um lado, luz do outro e fios
// cores = [linha, sombra, base, luz, brilho]
export function mecha(p, larg, cores, { luz = 0.6, fios = 3, ini = 0.35, fim = 0.02, meio = 0.4 } = {}) {
  const o = { ini, fim, meio }
  traco(p, larg + 2.6, cores[0], { ...o, alfa: 0.85 })
  traco(p, larg, cores[1], o)
  traco(ao_lado(p, larg * 0.1), larg * 0.74, cores[2], { ...o, seco: 0.25 })
  traco(ao_lado(p, larg * 0.2), larg * 0.42, cores[3], { ...o, alfa: luz, seco: 0.5 })
  const q = ao_lado(p, larg * 0.24), n = q.length
  traco(q.slice(Math.floor(n * 0.14), Math.ceil(n * 0.52)), larg * 0.2, cores[4], { alfa: luz, seco: 0.3 })
  for (let i = 0; i < fios; i++) { const d = rnd(-0.36, 0.36) * larg, r = ao_lado(p, d), a = Math.floor(rnd(0, 0.35) * n)
    traco(r.slice(a, Math.ceil(n * rnd(0.6, 0.95))), rnd(0.7, 1.3), d < 0 ? cores[0] : i % 2 ? cores[4] : cores[1], { alfa: rnd(0.3, 0.6) }) }
}

// acabamento: pinceladas curtas que seguem as formas, com a cor que ja' esta' la'
export function acabamento(n = 9000, poupa = []) { const cor = (x, y) => { const i = ((Math.max(0, Math.min(h - 1, y | 0))) * w + Math.max(0, Math.min(w - 1, x | 0))) * 3; return [buf[i], buf[i + 1], buf[i + 2]] }, lum = (x, y) => { const c = cor(x, y); return c[0] * 0.3 + c[1] * 0.6 + c[2] * 0.1 }
  pose = null
  for (let i = 0; i < n; i++) { const x = rnd(4, W - 4), y = rnd(4, H - 4)
    if (poupa.some(([a, b, r]) => Math.hypot(x - a, y - b) < r)) continue
    // direcao dominante em volta do ponto (vale tambem em cima de linhas finas)
    const X = x * K, Y = y * K; let xx = 0, yy = 0, xy = 0
    for (const [u, v] of [[0, 0], [5, 0], [-5, 0], [0, 5], [0, -5], [4, 4], [-4, 4], [4, -4], [-4, -4]]) { const gx = lum(X + u + 2, Y + v) - lum(X + u - 2, Y + v), gy = lum(X + u, Y + v + 2) - lum(X + u, Y + v - 2); xx += gx * gx; yy += gy * gy; xy += gx * gy }
    const forca = Math.hypot(xx - yy, 2 * xy); if (xx + yy > 1500 && forca < 0.75 * (xx + yy)) continue
    const a = xx + yy < 150 ? 0.7 + rnd(-0.5, 0.5) : Math.atan2(2 * xy, xx - yy) / 2 + Math.PI / 2, l = xx + yy > 1500 ? rnd(2, 4) : rnd(3, 8), j = rnd(-9, 9)
    traco([x - Math.cos(a) * l, y - Math.sin(a) * l, x, y, x + Math.cos(a) * l, y + Math.sin(a) * l], rnd(1.4, 3.2), cor(X, Y).map((v, e) => v + j * [1.2, 1, 0.7][e]), { alfa: 0.6, seco: 0.5, passo: 3 }) } }
// pinta `fn` aumentado `t` vezes em volta de (cx, cy), respeitando a posicao da cabeca
export function amplia(t, cx, cy, fn) { const antes = pose, [x, y] = leva([cx, cy]), p = pose ?? { c: 1, s: 0, e: 1 }
  pose = { c: p.c * t, s: p.s * t, e: p.e * t, cx, cy, dx: x - cx, dy: y - cy }; fn(); pose = antes }
export const onde = (x, y) => leva([x, y])

export function salva(arq, escala = 1) {
  const ow = W * escala, oh = H * escala, n = K / escala, raw = Buffer.alloc((ow * 3 + 1) * oh)
  for (let y = 0; y < oh; y++) for (let x = 0; x < ow; x++) for (let e = 0; e < 3; e++) { let v = 0
    for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) v += buf[((y * n + j) * w + x * n + i) * 3 + e]
    raw[y * (ow * 3 + 1) + 1 + x * 3 + e] = Math.max(0, Math.min(255, Math.round(v / n / n))) }
  const crcT = Array.from({ length: 256 }, (_, i) => { for (let k = 0; k < 8; k++) i = i & 1 ? 0xedb88320 ^ (i >>> 1) : i >>> 1; return i >>> 0 })
  const bloco = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]); let c = ~0 >>> 0; for (const v of b) c = crcT[(c ^ v) & 255] ^ (c >>> 8); const o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE(~c >>> 0, b.length + 4); return o }
  const ih = Buffer.alloc(13); ih.writeUInt32BE(ow); ih.writeUInt32BE(oh, 4); ih.set([8, 2, 0, 0, 0], 8)
  writeFileSync(arq, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), bloco("IHDR", ih), bloco("IDAT", deflateSync(raw)), bloco("IEND", Buffer.alloc(0))]))
}

// fundo de pergaminho com cantos trabalhados, igual para todos os retratos
export function pergaminho() {
  enche({ x: 0, y: 0, w, h, a: new Float32Array(w * h).fill(1) }, (x, y) => mix("#e2ba80", "#c68f58", Math.min(1, (Math.hypot((x - 200) / 300, (y - 230) / 360)) ** 2.2 * 0.8)))
  for (let i = 0; i < 26; i++) bola(rnd(0, W), rnd(0, H), rnd(20, 70), rnd(14, 50), i % 2 ? "#efcd95" : "#b87f4c", rnd(0.05, 0.13), 16)
  for (let i = 0; i < 60; i++) { const x = rnd(0, W), y = rnd(0, H), a = rnd(-0.5, 0.3), l = rnd(12, 50); traco([x, y, x + l * Math.cos(a) / 2, y + l * Math.sin(a) / 2 + 1, x + l * Math.cos(a), y + l * Math.sin(a)], rnd(1, 3), i % 2 ? "#efd09c" : "#b07a48", { alfa: 0.14, seco: 0.7 }) }
  for (const [sx, sy] of [[0, 0], [1, 0], [0, 1], [1, 1]]) { const X = (v) => sx ? W - v : v, Y = (v) => sy ? H - v : v, P = (...p) => p.map((v, i) => i % 2 ? Y(v) : X(v))
    for (const [l, c] of [[4.5, "#8f5530"], [2, "#f3d9a4"]]) { traco(P(14, 120, 13, 60, 20, 26, 60, 13, 130, 14), l, c, { alfa: 0.75 }); traco(P(20, 74, 40, 62, 46, 44, 34, 38, 30, 48), l * 0.8, c, { alfa: 0.75 }); traco(P(74, 20, 62, 40, 46, 46, 38, 36, 47, 30), l * 0.8, c, { alfa: 0.75 }) } }
}
