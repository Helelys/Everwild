// Boneco articulado em PIXEL FINO (2026-12-26): 2 pixels por pixel do mundo.
// Cada personagem e' uma ficha (povo.mjs); aqui ficam corpo, cabelo, roupa e poses.
// Quadro 52x68, sola na linha 65, luz de cima-esquerda. Vistas: f (frente), s (lado,
// olhando para a direita) e b (costas). A esquerda e' o espelho da direita.
import { deflateSync } from "node:zlib"
import { writeFileSync } from "node:fs"

export const W = 52, H = 68, K = "#1a1220"
const CX = 26, SOLA = 65
const cl = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v))
const h2 = (c) => [1, 3, 5].map((i) => parseInt(c.slice(i, i + 2), 16))
const x2 = (a) => "#" + a.map((v) => Math.round(cl(v, 0, 255)).toString(16).padStart(2, "0")).join("")
export const mix = (a, b, t) => { a = h2(a); b = h2(b); return x2(a.map((v, i) => v + (b[i] - v) * t)) }
/** Rampa de 4 tons (escuro -> claro): sombra fria, luz quente. */
export const rampa = (c, f = 1) => [mix(c, "#1d1236", 0.6 * f), mix(c, "#33204c", 0.32 * f), c, mix(c, "#ffeec4", 0.34 * f)]

// ------------------------------------------------ tela e camadas
export function tela(w = W, h = H, ox = 0, oy = 0) { return { w, h, ox, oy, px: Array(w * h).fill(null) } }
const poe = (d, x, y, c) => { x += d.ox; y += d.oy; if (x >= 0 && y >= 0 && x < d.w && y < d.h) d.px[y * d.w + x] = c }
const id = (x, y) => (y + 200) * 1000 + x + 200, dex = (k) => [k % 1000 - 200, Math.floor(k / 1000) - 200]
class Camada extends Map {
  p(x, y, c) { this.set(id(Math.round(x), Math.round(y)), c); return this }
  g(x, y) { return this.get(id(x, y)) }
  tira(x, y) { this.delete(id(x, y)) }
  /** Repinta so' o que ja' existe. */
  em(x, y, c) { const k = id(x, y); if (this.has(k)) this.set(k, c) }
  grade(x, y, linhas, cores) { linhas.replace(/^\n/, "").split("\n").forEach((l, j) => [...l].forEach((c, i) => { if (c !== "." && c !== " ") this.p(x + i, y + j, cores[c] ?? c) })); return this }
}
export const camada = (fn) => { const c = new Camada(); fn(c); return c }
export function cola(d, c, borda = K) {
  if (borda) for (const k of c.keys()) { const [x, y] = dex(k); for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (!c.has(id(x + i, y + j))) poe(d, x + i, y + j, borda) }
  for (const [k, v] of c) { const [x, y] = dex(k); poe(d, x, y, v) }
}
export const espelha = (d) => { const o = tela(d.w, d.h); for (let y = 0; y < d.h; y++) for (let x = 0; x < d.w; x++) o.px[y * d.w + d.w - 1 - x] = d.px[y * d.w + x]; return o }

// ------------------------------------------------ formas
const tomU = (u, v = 0.3) => (u < 0.2 && v < 0.75 ? 3 : u < 0.6 ? 2 : u < 0.86 ? 1 : 0)
/** Membro: capsula de (x0,y0) a (x1,y1), raios r0 -> r1. */
export function membro(c, x0, y0, x1, y1, r0, r1, cor, escuro = 0) {
  const dx = x1 - x0, dy = y1 - y0, l2 = dx * dx + dy * dy || 1e-6, R = Math.max(r0, r1) + 1
  for (let y = Math.floor(Math.min(y0, y1) - R); y <= Math.max(y0, y1) + R; y++) for (let x = Math.floor(Math.min(x0, x1) - R); x <= Math.max(x0, x1) + R; x++) {
    const t = cl(((x - x0) * dx + (y - y0) * dy) / l2), ex = x - x0 - dx * t, ey = y - y0 - dy * t, r = r0 + (r1 - r0) * t
    if (Math.hypot(ex, ey) > r) continue
    const v = -(ex * 0.8 + ey * 0.45) / r; c.p(x, y, cor[Math.max(0, (v > 0.42 ? 3 : v > -0.25 ? 2 : v > -0.7 ? 1 : 0) - escuro)]) } }
/** Bloco por linhas: bordas(y) -> [x0, x1]. */
function bloco(c, y0, y1, bordas, cor, tom = tomU) { for (let y = y0; y <= y1; y++) { const [a, b] = bordas(y).map(Math.round); for (let x = a; x <= b; x++) c.p(x, y, cor[tom((x - a + 0.5) / (b - a + 1), (y - y0) / (y1 - y0 + 1))]) } }

/** Braco com cotovelo: ombro (sx,sy) -> mao (hx,hy). */
function braco(d, f, sx, sy, hx, hy, { dobra = 1, longe = 0, mao = true } = {}) {
  const L = f.braco ?? 7.6; let dx = hx - sx, dy = hy - sy, D = Math.hypot(dx, dy)
  if (D > 2 * L - 0.3) { const k = (2 * L - 0.3) / D; hx = sx + dx * k; hy = sy + dy * k; dx *= k; dy *= k; D = 2 * L - 0.3 }
  const m = Math.sqrt(Math.max(0, L * L - D * D / 4)) * dobra, ex = (sx + hx) / 2 + dy / (D || 1) * m, ey = (sy + hy) / 2 - dx / (D || 1) * m
  const manga = f.manga ?? 1, g = f.grosso ?? 2.6, r = f.mangaCor ?? f.camisa
  cola(d, camada((c) => {
    // antebraco (pele ou manga) e mao
    membro(c, ex, ey, hx, hy, g - 0.5, g - 0.8, manga > 0.75 ? r : f.pele, longe)
    if (manga > 0.75 && f.punho) membro(c, hx - (hx - ex) * 0.32, hy - (hy - ey) * 0.32, hx - (hx - ex) * 0.2, hy - (hy - ey) * 0.2, g - 0.4, g - 0.4, f.punho, longe)
    if (mao) membro(c, hx, hy, hx + (hx - ex) * 0.16, hy + (hy - ey) * 0.16, 2, 1.7, f.luva ?? f.pele, longe)
    if (manga > 0) membro(c, sx, sy, sx + (ex - sx) * Math.min(1, manga * 2), sy + (ey - sy) * Math.min(1, manga * 2), g, g - 0.2, r, longe)
    else membro(c, sx, sy, ex, ey, g - 0.2, g - 0.4, f.pele, longe) }))
  return [hx, hy]
}

// ------------------------------------------------ pernas e pes
const alt = (f) => ({ quadril: 42 + (f.baixo ?? 0), ombro: 27 + (f.baixo ?? 0) + (f.curto ?? 0), topo: 9 + (f.baixo ?? 0) + (f.curto ?? 0) })
function pernasFrente(d, f, e, r, tras, y0 = alt(f).quadril - 1) {
  const q = f.quadril ?? 8, bh = f.bota ?? 7, lp = f.perna ?? 6
  for (const [lado, sobe] of [[-1, e], [1, r]]) {
    const topo = SOLA - bh - sobe, dentro = CX - 0.5 + lado * 1, fora = CX - 0.5 + lado * q
    cola(d, camada((c) => bloco(c, y0, topo, (y) => { const t = (y - y0) / Math.max(1, topo - y0), a = dentro + lado * t * (q - lp) * 0.6, b = fora - lado * t * (q - lp) * 0.4; return lado < 0 ? [b, a] : [a, b] },
      f.meia && f.saia ? f.meia : f.calca, (u, v) => (lado > 0 && u < 0.2 ? 2 : u < 0.22 ? 3 : u < 0.6 ? 2 : u < 0.85 ? 1 : 0)))) 
    const xa = Math.round(lado < 0 ? CX - 0.5 - (q + lp) * 0.52 : CX + 0.5 + (q - lp) * 0.6)
    cola(d, camada((c) => { const w = lp + 1
      bloco(c, topo, SOLA - sobe - 1, (y) => { const n = SOLA - sobe - 1 - y; return [xa - (n < 3 ? 1 : 0), xa + w - 1 + (n < 3 ? 1 : 0)] }, f.sapato, (u, v) => (u < 0.24 ? 3 : u < 0.55 ? 2 : u < 0.8 ? 1 : 0))
      if (bh > 5) for (let x = xa - 1; x <= xa + w; x++) c.em(x, topo, f.sapato[3])
      if (!tras) { c.em(xa + 2, SOLA - sobe - 3, f.sapato[3]); c.em(xa + 3, SOLA - sobe - 3, f.sapato[3]) }
      for (let x = xa - 1; x <= xa + w; x++) c.em(x, SOLA - sobe - 1, f.sola ?? f.sapato[0]) })) }
}
function pernaLado(d, f, qx, y0, px, sobe, longe, incl = 0) {
  const bh = f.bota ?? 7, topo = SOLA - bh - sobe, lp = f.perna ?? 6, cor = f.meia && f.saia ? f.meia : f.calca
  cola(d, camada((c) => bloco(c, y0, topo, (y) => { const t = (y - y0) / Math.max(1, topo - y0), larg = lp + 1.4 - t * 1.4, joelho = Math.sin(t * Math.PI) * incl, x = qx + (px - qx) * t + joelho; return [x - larg / 2, x + larg / 2] }, cor,
    (u, v) => Math.max(0, tomU(u, v) - longe))))
  cola(d, camada((c) => { const x0 = Math.round(px - lp / 2 - 0.4), y1 = SOLA - sobe - 1
    bloco(c, topo, y1, (y) => { const n = y1 - y; return [x0, x0 + lp + (n < 3 ? 3 : n < 4 ? 1.6 : 0)] }, f.sapato, (u) => Math.max(0, (u < 0.2 ? 3 : u < 0.6 ? 2 : u < 0.85 ? 1 : 0) - longe))
    if (bh > 5) for (let x = x0; x <= x0 + lp; x++) c.em(x, topo, f.sapato[longe ? 2 : 3])
    c.em(x0 + lp + 1, y1 - 2, f.sapato[longe ? 2 : 3])
    for (let x = x0; x <= x0 + lp + 3; x++) c.em(x, y1, f.sola ?? f.sapato[0]) }))
}

// ------------------------------------------------ tronco, saia, casaco e avental
function perfilTronco(f, vista) { const { ombro, quadril } = alt(f), s = f.ombros ?? 9, ci = f.cintura ?? 7.5, q = f.quadril ?? 8, n = quadril - ombro
  return (y, dy = 0) => { const t = cl((y - dy - ombro) / n), l = t < 0.14 ? s - (0.14 - t) * 22 : t < 0.62 ? s + (ci - s) * (t - 0.14) / 0.48 : ci + (q - ci) * (t - 0.62) / 0.38
    if (vista !== "s") return [CX - 0.5 - l + 0.5, CX - 0.5 + l - 0.5]
    const k = f.fundo ?? 0.62, barriga = (f.barriga ?? 0) * Math.sin(cl((t - 0.2) / 0.8) * Math.PI); return [CX - 0.5 - l * k + (t < 0.2 ? 0.6 : 0), CX - 0.5 + l * k + barriga + (f.busto && t > 0.2 && t < 0.5 ? 1 : 0)] } }
function tronco(d, f, vista, dy, extra) { const { ombro, quadril } = alt(f), b = perfilTronco(f, vista)
  cola(d, camada((c) => { bloco(c, ombro + dy, quadril + dy, (y) => b(y, dy), f.camisa)
    const pinta = (fn) => { for (let y = ombro + dy; y <= quadril + dy; y++) { const [x0, x1] = b(y, dy).map(Math.round); for (let x = x0; x <= x1; x++) { const u = (x - x0 + 0.5) / (x1 - x0 + 1), cor = fn(u, y - ombro - dy, x, quadril - ombro); if (cor) c.em(x, y, Array.isArray(cor) ? cor[tomU(u)] : cor) } } }
    for (const r of f.roupa ?? []) pinta((u, v, x, n) => r[vista]?.(u, v, x, n))
    extra?.(c) })) }
/** Pano que desce do quadril: saia, aba do casaco ou avental. */
function pano(d, f, vista, dy, p, sway = 0, sentado = false) { const { quadril } = alt(f), b = perfilTronco(f, vista)(quadril, 0), y0 = quadril + dy - 2, len = sentado ? Math.min(p.len, 9) : p.len
  if (p.vistas && !p.vistas.includes(vista)) return
  cola(d, camada((c) => { const [a0, b0] = b, w = b0 - a0, i0 = a0 + w * (p[vista + 0] ?? 0) - (p.sobra ?? 0.6), i1 = b0 - w * (p[vista + 1] ?? 0) + (p.sobra ?? 0.6)
    for (let j = 0; j <= len; j++) { const t = j / len, sw = sway * t, x0 = Math.round(i0 - p.abre * t + sw), x1 = Math.round(i1 + p.abre * t + sw)
      for (let x = x0; x <= x1; x++) { const u = (x - x0 + 0.5) / (x1 - x0 + 1)
        if (p.fenda && vista === "f" && Math.abs(u - 0.5) < 0.09 + t * 0.1) continue
        let tom = tomU(u, 0.3); const prega = (u * (p.pregas ?? 5) + 0.15) % 1; if (j > 2 && prega < 0.2) tom = Math.max(0, tom - 1); else if (j > 2 && prega > 0.8 && u < 0.7) tom = Math.min(3, tom + 1)
        let cor = p.cor[tom]
        if (p.barra && j >= len - 1) cor = p.barra[j === len ? Math.max(0, tom - 1) : tom]
        if (p.fenda && p.barra && vista === "f" && Math.abs(u - 0.5) < 0.15 + t * 0.1) cor = p.barra[2]
        if (p.pinta) cor = p.pinta(u, j, x, vista, len, tom) ?? cor
        c.p(x, y0 + j, cor) } } })) }

// ------------------------------------------------ cabeca
const ROSTO_F = `
.23444443332.
.23444443332.
2344444433322
2344444433322
2bbb44443bbb2
2344444433332
3jjj44333jjj2
34wi44333iw32
34wi43233iw32
.r4444323332.
.34434222332.
.2344mmm3322.
..23444n332..
...2333322...
....22222....`
const ROSTO_S = `
..2344444433.
..2344444433.
..2344444433.
..2344444433.
..234444bbb3.
..2344444433.
.3234444jjj3.
233234444wi33.
2332344443i333
.323444444332.
..3344r443322
...33444mmm2.
...2234444332
....22333332.
.....22222...`
const topoCab = (y) => [22.4, 20.4, 19.4, 18.6, 18.2][y] ?? 18
/** Cabelo: tom por mecha, claro em cima-esquerda. */
function fio(cor, x, y, x0, x1, y0, cab) { const u = (x - x0) / Math.max(1, x1 - x0), v = y - y0, m = cab.crespo ? (Math.sin(x * 2.1 + y * 0.6) + Math.sin(y * 2.3 - x * 0.8)) * 0.5 : Math.sin(x * 1.55 + v * (cab.onda ?? 0.22) + (cab.fase ?? 0))
  let t = u < 0.12 ? 1.6 : u < 0.48 ? 2.5 - Math.abs(v - 3) * 0.05 : u < 0.78 ? 1.8 : 0.9
  if (!cab.crespo && v > 1 && v < 5 && u > 0.12 && u < 0.62) t += 0.7
  t += m * 0.62; return cor[cl(Math.round(t), 0, 3)] }
function cabeca(d, f, vista, dy, dx = 0, olhos = true) {
  const y0 = alt(f).topo + dy, cab = f.cabelo, cor = cab.cor, X = dx
  const cores = { 1: f.pele[0], 2: f.pele[1], 3: f.pele[2], 4: f.pele[3], b: cab.sobr ?? cor[0], j: f.homem ? f.pele[2] : "#24142a", w: "#fbf3e8", i: olhos ? f.olho ?? "#2b2a4c" : f.pele[1], m: f.boca ?? mix(f.pele[1], "#a02840", 0.45), n: f.pele[1], r: f.blush ?? mix(f.pele[2], "#e0525e", 0.38) }
  if (f.homem) cores.j = cores.i === f.pele[1] ? f.pele[1] : f.pele[1]
  // cabelo que cai por tras (frente) desenhado antes do corpo por quem chama
  if (vista === "b") {
    cola(d, camada((c) => membro(c, CX - 0.5 + X, y0 + 14, CX - 0.5 + X, y0 + 15.6, 2.8, 3, f.pele, 1)), null)
    cola(d, camada((c) => { c.p(18 + X, y0 + 9, f.pele[2]).p(18 + X, y0 + 10, f.pele[1]).p(33 + X, y0 + 9, f.pele[1]).p(33 + X, y0 + 10, f.pele[0])
      const n = cab.nuca ?? 14; for (let j = 0; j <= n; j++) { const e = (j < 5 ? topoCab(j) : 18 + Math.max(0, j - n + 3) * 1.1) - (cab.volume ?? 0) * (j > 1 ? 1 : 0), a = Math.round(e + X), b = Math.round(51 - e + X)
        for (let x = a; x <= b; x++) { if (cab.calvo && j < 8 && x > 19 + X && x < 32 + X) { c.p(x, y0 + j, f.pele[x < 24 ? 3 : x < 29 ? 2 : 1]); continue } if (j === n && (x + (cab.fase ?? 0) * 3 | 0) % 3 === 0) continue; c.p(x, y0 + j, fio(cor, x, y0 + j, a, b, y0, cab)) } } })) }
  if (vista === "f") {
    cola(d, camada((c) => membro(c, CX - 0.5 + X, y0 + 15, CX - 0.5 + X, y0 + 19, 2.8, 3.4, f.pele, 1)), null)
    cola(d, camada((c) => { c.grade(19 + X, y0 + 2, ROSTO_F, cores); for (const [x, q] of [[18, 2], [33, 1]]) if (!cab.lados || cab.lados < 9) c.p(x + X, y0 + 9, f.pele[q]).p(x + X, y0 + 10, f.pele[q - 1]).p(x + X, y0 + 8, f.pele[q]) 
      if (f.rugas) { c.em(20 + X, y0 + 11, f.pele[1]); c.em(30 + X, y0 + 11, f.pele[1]); c.em(22 + X, y0 + 13, f.pele[1]); c.em(29 + X, y0 + 13, f.pele[1]) } }))
    pelosRosto(d, f, "f", y0, X)
    cola(d, camada((c) => { const fr = cab.franja ?? [3, 3, 2, 2, 1, 1, 1, 2, 2, 3, 3, 4]
      for (let j = 0; j < 5; j++) { const e = topoCab(j) - (cab.volume ?? 0) * (j > 1 ? 1 : 0), a = Math.round(e + X), b = Math.round(51 - e + X)
        for (let x = a; x <= b; x++) { const i = x - X - 20; if (cab.calvo && x > 20 + X && x < 31 + X) { c.p(x, y0 + j, f.pele[x < 25 ? 3 : x < 29 ? 2 : 1]); continue } if (j > 2 && i >= 0 && i < 12 && j - 3 >= (fr[i] ?? 0)) continue; c.p(x, y0 + j, fio(cor, x, y0 + j, a, b, y0, cab)) } }
      for (let i = 0; i < 12; i++) for (let j = 5; j < 3 + (fr[i] ?? 0); j++) c.p(20 + i + X, y0 + j, fio(cor, 20 + i, y0 + j, 18, 33, y0, cab))
      const ld = cab.lados ?? 5; for (let j = 5; j < 5 + ld; j++) for (const x of [18, 19, 32, 33]) { if ((x === 19 || x === 32) && j > 4 + ld * 0.7) continue; c.p(x + X - (x < 25 ? cab.volume ?? 0 : -(cab.volume ?? 0)), y0 + j, fio(cor, x, y0 + j, 18, 33, y0, cab)); if (cab.volume) c.p(x + X, y0 + j, fio(cor, x + 1, y0 + j, 18, 33, y0, cab)) } }))
  }
  if (vista === "s") {
    cola(d, camada((c) => membro(c, CX - 1.5 + X, y0 + 14, CX - 1.5 + X, y0 + 19, 2.8, 3.2, f.pele, 1)), null)
    cola(d, camada((c) => { c.grade(20 + X, y0 + 2, ROSTO_S, cores); if (f.rugas) { c.em(29 + X, y0 + 13, f.pele[1]); c.em(27 + X, y0 + 9, f.pele[1]) } }))
    pelosRosto(d, f, "s", y0, X)
    cola(d, camada((c) => { const n = cab.nuca ?? 14, fr = cab.franjaLado ?? [2, 2, 3, 3, 2, 1], v = cab.volume ?? 0
      for (let j = 0; j <= n; j++) { const a = Math.round([21, 19, 18, 17.4, 17][j] ?? 17 + Math.max(0, j - n + 4) * 0.9) - v + X
        const frente = j < 5 ? [29, 31, 32, 33, 33][j] : (j < 7 + (cab.costeleta ?? 0) ? 24 : j < 11 ? 21 : 22) + (cab.cobre ?? 0)
        for (let x = a; x <= frente + X; x++) { const i = x - X - 28; if (j > 2 && j < 5 && i >= 0 && j - 3 >= (fr[i] ?? 0)) continue
          if (cab.calvo && j < 7 && x > 19 + X) { if (j < 5) c.p(x, y0 + j, f.pele[x < 24 ? 3 : x < 30 ? 2 : 1]); continue }
          if (j === n && x % 3 === 0) continue; c.p(x, y0 + j, fio(cor, x, y0 + j, a, 33 + X, y0, cab)) } }
      for (let i = 0; i < 6; i++) for (let j = 5; j < 3 + (fr[i] ?? 0); j++) c.p(28 + i + X, y0 + j, fio(cor, 28 + i, y0 + j, 17, 33, y0, cab)) }), cab.calvo ? f.pele[1] : K)
  }
  f.enfeite?.(d, vista, y0, X, { camada, cola, fio, membro }, cor)
}
function pelosRosto(d, f, vista, y0, X) { const cor = f.pelo ?? f.cabelo.cor
  if (f.barba) cola(d, camada((c) => { const b = f.barba
    if (vista === "f") for (let j = 9; j <= 15 + b; j++) for (let x = 19; x <= 32; x++) { const lado = Math.min(x - 19, 32 - x); if (j < 12 && lado > (j - 8) * 0.8) continue; if (j > 14 && lado < (j - 14) * 1.6) continue; if (j === 13 && x > 23 && x < 28) { c.p(x + X, y0 + j, f.boca ?? "#8a3440"); continue } c.p(x + X, y0 + j, fio(cor, x, y0 + j, 19, 32, y0 + 6, { onda: 0.5, fase: 1 })) }
    else for (let j = 9; j <= 15 + b; j++) for (let x = 23; x <= 33; x++) { if (j < 12 && x > 24 + (j - 9) * 1.5) continue; if (j > 14 && (x < 23 + (j - 14) || x > 33 - (j - 14) * 0.9)) continue; if (j === 13 && x > 30) { c.p(x + X, y0 + j, f.boca ?? "#8a3440"); continue } c.p(x + X, y0 + j, fio(cor, x, y0 + j, 21, 33, y0 + 6, { onda: 0.5 })) } }), null)
  if (f.bigode) cola(d, camada((c) => c.grade((vista === "f" ? 21 : 28) + X, y0 + 11, vista === "f" ? (f.bigode > 1 ? "..322221..\n3322122211\n33.....111" : ".32222211.\n32211.2211") : (f.bigode > 1 ? ".3222.\n322221\n331..." : "3222\n2211"), { 1: cor[1], 2: cor[2], 3: cor[3] })), null)
  if (f.oculos) { const o = f.oculos; cola(d, camada((c) => { if (vista === "f") c.grade(19 + X, y0 + 7, ".ggg...ggg.\ng...g.g...g\ng...ggg...g\n.ggg...ggg.".split("\n").map((l) => " " + l).join("\n"), { g: o }); else c.grade(23 + X, y0 + 7, "......ggg\ngggggg...g\n.....g...g\n......ggg", { g: o }) }), null) } }

// ------------------------------------------------ poses
const cabeloSolto = (d, f, vista, dy, dx, sway) => { const s = f.cabelo.solto; if (!s) return; const y0 = alt(f).topo + dy
  cola(d, camada((c) => { for (let j = 6; j <= s; j++) { const t = (j - 6) / (s - 6), aba = (f.cabelo.volume ?? 0) + Math.sin(t * 2.6) * 1.6, sw = sway * t
    const [a, b] = vista === "s" ? [17 - aba * 1.2 + sw - t, 24.5 + sw - t * 2] : [18 - aba + sw + t * 1.5, 33 + aba + sw - t * 1.5]
    for (let x = Math.round(a); x <= Math.round(b); x++) { if (j === s && x % 3 === 0) continue; c.p(x + dx, y0 + j, fio(f.cabelo.cor, x, y0 + j, a, b, y0, f.cabelo)) } } })) }
const paineis = (d, f, v, dy, sway, sent) => (f.panos ?? []).forEach((p) => pano(d, f, v, dy, p, sway, sent))

/** Desenha uma pose. bracos: [[x,y],[x,y]] (mao esq/dir na tela), relativos ao quadro. */
export function pose(f, v, { dy = 0, dx = 0, e = 0, r = 0, perto = [0, 0], longe = [2, 0], maos, sway = 0, sentado = false, item, dobra = [1, -1], inclina = 0, semItem = false } = {}, d = tela()) {
  const a = alt(f), so = f.ombros ?? 9, desce = sentado ? 9 - Math.min(6, f.baixo ?? 0) : 0, D = dy + desce, y = a.ombro + 2.6 + D, balde = f.item && !semItem && !sentado ? f.item : null
  const hx = inclina
  if (v === "f" || v === "b") {
    const X = dx, m = maos ?? [[CX - 0.5 - so - 0.6 + X, a.quadril + 2 + D], [CX - 0.5 + so + 0.6 + X, a.quadril + 2 + D]]
    if (sentado) sentaFrente(d, f, v); else pernasFrente(d, f, e, r, v === "b")
    d.ox += X
    if (v === "f") cabeloSolto(d, f, v, D, hx, sway)
    if (v === "b" && balde) balde(d, v, [m[0], m[1]].map(([p, q]) => [p - X, q]), D, { camada, cola, membro }, sway)
    if (f.costas && v === "f") f.costas(d, v, D, { camada, cola, membro })
    if (v === "f" && !maos) { braco(d, f, CX - 0.5 - so + 1.6, y, m[0][0] - X, m[0][1], { dobra: -0.6 }); braco(d, f, CX - 0.5 + so - 1.6, y, m[1][0] - X, m[1][1], { dobra: 0.6, longe: 0 }) }
    if (v === "b" && maos) { item?.(d, 0); braco(d, f, CX - 0.5 - so + 1.6, y, m[0][0] - X, m[0][1], { dobra: dobra[0] }); braco(d, f, CX - 0.5 + so - 1.6, y, m[1][0] - X, m[1][1], { dobra: dobra[1] }) }
    if (v === "b" && !maos) { braco(d, f, CX - 0.5 - so + 1.6, y, m[0][0] - X, m[0][1], { dobra: -0.6 }); braco(d, f, CX - 0.5 + so - 1.6, y, m[1][0] - X, m[1][1], { dobra: 0.6 }) }
    tronco(d, f, v, D); paineis(d, f, v, D, sway, sentado)
    if (f.costas && v === "b") f.costas(d, v, D, { camada, cola, membro })
    cabeca(d, f, v, D, hx)
    if (v === "b") cabeloSolto(d, f, v, D, hx, sway)
    if (v === "f" && maos) { if (!maos.atras) item?.(d, 0); braco(d, f, CX - 0.5 - so + 1.6, y, m[0][0] - X, m[0][1], { dobra: dobra[0] }); braco(d, f, CX - 0.5 + so - 1.6, y, m[1][0] - X, m[1][1], { dobra: dobra[1] }); item?.(d, 1) }
    if (v === "b" && maos) item?.(d, 1)
    if (v === "f" && balde) balde(d, v, m.map(([p, q]) => [p - X, q]), D, { camada, cola, membro }, sway)
    d.ox -= X
  } else {
    const X = dx, sx = CX - 1 + hx * 0.6, leva = balde ? f.itemFrente ?? 0 : 0, m = maos ?? [[leva ? sx + leva + perto[0] * -0.2 : sx + perto[0] * -0.75 + 1, a.quadril + 1.6 + D - Math.abs(perto[0]) * 0.18], [sx + longe[0] * -0.75 + 1, a.quadril + 1.6 + D - Math.abs(longe[0]) * 0.18]]
    d.ox += X
    if (!maos || maos.length > 1) braco(d, f, sx + 1, y, m[1][0], m[1][1], { dobra: -0.7, longe: 1 })
    if (balde && f.itemLonge) balde(d, "s", [m[1], m[0]], D, { camada, cola, membro }, sway)
    d.ox -= X
    if (sentado) sentaLado(d, f); else { pernaLado(d, f, CX - 0.5 + X * 0.6 + 0.6, a.quadril - 1, CX - 0.5 + longe[0], longe[1], 1, longe[1] ? 1.6 : 0); pernaLado(d, f, CX - 1 + X * 0.6, a.quadril - 1, CX - 1 + perto[0], perto[1], 0, perto[1] ? 1.6 : 0) }
    d.ox += X
    if (f.costas) f.costas(d, "s", D, { camada, cola, membro })
    tronco(d, f, "s", D); paineis(d, f, "s", D, sway, sentado)
    cabeca(d, f, "s", D, hx + 0)
    cabeloSolto(d, f, "s", D, hx, sway)
    item?.(d, 0)
    if (balde && !f.itemLonge) balde(d, "s", m, D, { camada, cola, membro }, sway)
    braco(d, f, sx, y, m[0][0], m[0][1], { dobra: maos ? dobra[0] : -0.7 })
    item?.(d, 1)
    d.ox -= X
  }
  return d
}
function sentaFrente(d, f, v) { const g = { ...f, baixo: 0 }; pernasFrente(d, g, 0, 0, v === "b", 48) }
function sentaLado(d, f) { const lp = f.perna ?? 6, cor = f.saia ? f.saia : f.calca
  pernaLado(d, f, CX + 9, 50, CX + 9, 0, 0)
  cola(d, camada((c) => { membro(c, CX - 1, 51, CX + 9, 51, lp / 2 + 0.6, lp / 2 + 0.2, cor); if (f.saia) membro(c, CX + 9, 51, CX + 9, 55, lp / 2 + 1, lp / 2 + 1.4, cor) })) }

// ------------------------------------------------ folha de andar
const PASSO = [7, 4, -1, -6, -4, 2], SOBE = [0, 0, 0, 1, 4, 3], BOB = [1, 0, -1, 1, 0, -1], FL = [0, 2, 4, 1, 0, 0], FR = [1, 0, 0, 0, 2, 4], SW = [0, 1, 0.6, 0, -1, -0.6]
export function folha(f, extras = []) {
  const pas = f.passo ?? 1, a = alt(f), so = f.ombros ?? 9
  const anda = (v) => [pose(f, v), pose(f, v, { dy: 1 }), ...[0, 1, 2, 3, 4, 5].map((i) => { const k = [2, 0, -2, -2, 0, 2][i] * pas
    return pose(f, v, { dy: BOB[i], e: Math.round(FL[i] * pas), r: Math.round(FR[i] * pas), sway: SW[i], maos: undefined, ...(v === "s" ? { perto: [PASSO[i] * pas, Math.round(SOBE[i] * pas)], longe: [PASSO[(i + 3) % 6] * pas, Math.round(SOBE[(i + 3) % 6] * pas)], sway: -1.2 } : {}) }) })]
  const lado = anda("s"), sl = pose(f, "s", { sentado: true, maos: [[CX + 7, 48], [CX + 8, 48]], dobra: [-0.8, -0.8] })
  const sent = (v) => pose(f, v, { sentado: true, ...(v === "f" ? { maos: [[CX - 5, 48], [CX + 4, 48]], dobra: [-1, 1] } : {}) })
  return [anda("f"), lado.map(espelha), lado, anda("b"), [sent("f"), espelha(sl), sl, sent("b"), ...extras]]
}
export function salva(arq, linhas, cols = 8, w = W, h = H) {
  const ow = cols * w, oh = linhas.length * h, raw = Buffer.alloc((ow * 4 + 1) * oh)
  linhas.forEach((l, j) => l.forEach((q, i) => q.px.forEach((c, k) => { if (!c) return; const x = i * w + k % q.w, y = j * h + Math.floor(k / q.w), o = y * (ow * 4 + 1) + 1 + x * 4; h2(c).forEach((v, e) => (raw[o + e] = v)); raw[o + 3] = c.length > 7 ? parseInt(c.slice(7), 16) : 255 })))
  const T = Array.from({ length: 256 }, (_, i) => { for (let k = 0; k < 8; k++) i = i & 1 ? 0xedb88320 ^ (i >>> 1) : i >>> 1; return i >>> 0 })
  const bl = (t, dd) => { const b = Buffer.concat([Buffer.from(t), dd]); let c = ~0 >>> 0; for (const v of b) c = T[(c ^ v) & 255] ^ (c >>> 8); const o = Buffer.alloc(b.length + 8); o.writeUInt32BE(dd.length); b.copy(o, 4); o.writeUInt32BE(~c >>> 0, b.length + 4); return o }
  const ih = Buffer.alloc(13); ih.writeUInt32BE(ow); ih.writeUInt32BE(oh, 4); ih.set([8, 6, 0, 0, 0], 8)
  writeFileSync(arq, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), bl("IHDR", ih), bl("IDAT", deflateSync(raw)), bl("IEND", Buffer.alloc(0))]))
}

// ------------------------------------------------ pecas de roupa (decoram o tronco)
const faixa = (u, a, b) => u >= a && u < b
export const R = {
  macacao: (cor, metal = "#f3d67c") => ({ f: (u, v, x, n) => v >= 6 && faixa(u, 0.17, 0.85) || v > n - 5 ? (v === 6 && (faixa(u, 0.2, 0.28) || faixa(u, 0.74, 0.8)) ? metal : v === 7 && faixa(u, 0.2, 0.82) ? cor[1] : v === 9 && faixa(u, 0.38, 0.64) ? cor[1] : cor) : faixa(u, 0.19, 0.31) || faixa(u, 0.71, 0.83) ? cor : null,
    s: (u, v, x, n) => v > n - 5 || (v >= 7 && u > 0.35) || (v < 7 && faixa(u, 0.42, 0.62)) ? cor : null, b: (u, v, x, n) => v > n - 5 ? cor : Math.abs(Math.abs(u - 0.5) - 0.32 + v * 0.03) < 0.075 ? cor : null }),
  gola: (cor) => ({ f: (u, v) => v < 1 || (v < 4 && Math.abs(Math.abs(u - 0.5) - 0.2 + v * 0.045) < 0.055) ? cor : null, s: (u, v) => v < 2 && u > 0.35 ? cor : null, b: (u, v) => v < 2 && Math.abs(u - 0.5) < 0.26 ? cor : null }),
  decote: (pele) => ({ f: (u, v) => v < 4 && Math.abs(u - 0.5) < 0.17 - v * 0.04 ? pele : null, s: (u, v) => v < 3 && u > 0.78 ? pele : null }),
  botoes: (cor, cada = 3) => ({ f: (u, v, x) => x === CX - 1 && v > 2 && v % cada === 0 ? cor : null }),
  colete: (cor, abre = 0.17) => ({ f: (u, v) => Math.abs(u - 0.5) > abre - (v > 7 ? 0.1 : 0) ? cor : null, s: (u, v) => u < 0.86 ? cor : null, b: () => cor }),
  cinto: (cor, fivela = "#f3d67c") => ({ f: (u, v, x, n) => v === n - 3 || v === n - 4 ? (Math.abs(x - CX + 0.5) < 2 ? fivela : cor) : null, s: (u, v, x, n) => v === n - 3 || v === n - 4 ? cor : null, b: (u, v, x, n) => v === n - 3 || v === n - 4 ? cor : null }),
  peitilho: (cor, laco = true) => ({ f: (u, v) => v >= 4 && faixa(u, 0.15, 0.86) ? cor : v < 4 && (faixa(u, 0.24, 0.32) || faixa(u, 0.7, 0.78)) ? cor[1] : null, s: (u, v, x, n) => u > 0.5 && v >= 4 ? cor : v === n - 4 || (v < 4 && faixa(u, 0.5, 0.62)) ? cor[1] : null, b: (u, v, x, n) => v === n - 4 || (laco && v > n - 7 && v < n && Math.abs(Math.abs(u - 0.5) - 0.1) < 0.06) ? cor : v < 3 && Math.abs(Math.abs(u - 0.5) - 0.2) < 0.05 ? cor[1] : null }),
  casaco: (cor, barra) => ({ f: (u, v) => Math.abs(u - 0.5) > 0.22 ? cor : barra && Math.abs(u - 0.5) > 0.14 ? barra : null, s: (u) => u < 0.72 ? cor : barra && u < 0.83 ? barra : null, b: () => cor }),
  lista: (cor, cada = 4) => ({ f: (u, v) => v % cada === 1 ? cor : null, s: (u, v) => v % cada === 1 ? cor : null, b: (u, v) => v % cada === 1 ? cor : null }),
}
