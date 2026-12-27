// Areia, pocas e mar da praia em pixel fino. node beach_ground.mjs <raiz do projeto> [pasta de previa]
// As pocas vem das antigas (art/beach/puddle_N.png): os encontros continuam nas mesmas celulas.
// O mar tem 8 quadros que fecham o ciclo; a grama e as trilhas saem de farm_ground.mjs (beach).
import { readFileSync } from "node:fs"
import { Tela, abre, acaso, ruido, sorte } from "./tela.mjs"
import { amostra, borrao } from "./ground.mjs"
const R = process.argv[2], SAI = R + "/art/farm/beach", cena = readFileSync(R + "/scenes/world/regions/beach.tscn", "utf8")
const A = ["#b48c58", "#c9a56f", "#d9b983", "#e4c997", "#ecd6aa", "#f5e5c1", "#fff5de"], U = ["#7c5e44", "#94734f", "#ab8860", "#c09c70", "#cfae80"]
const AG = ["#143f6a", "#1b5684", "#236f9f", "#2e8ab4", "#46a8c4", "#74c8d0", "#a8e2dc", "#e2f8f0", "#ffffff"]
const TOPO = 352, W = 2240, H = 784 // a areia comeca em y = 176 do mundo
const lugar = (nome) => [...cena.matchAll(new RegExp(`name="${nome}[^\\n]*\\nposition = Vector2\\((-?[\\d.]+), (-?[\\d.]+)\\)`, "g"))].map((m) => [m[1] * 2, m[2] * 2])

// ---------------------------------------------------------------- pocas
const pocas = lugar("Puddle_").map(([px, py], n) => { const v = abre(`${R}/art/beach/puddle_${n}.png`), a = new Float32Array(v.w * v.h); for (let i = 0; i < a.length; i++) a[i] = v.d[i * 4 + 3] > 0 ? 1 : 0
  const f = amostra(borrao(a, v.w, v.h), v.w, v.h), w = v.w * 2, h = v.h * 2, dentro = (x, y) => x >= 0 && y >= 0 && x < w && y < h && f(x, y) + (ruido(x, y, 11, n + 3) - 0.5) * 0.12 > 0.46
  const d = new Uint8Array(w * h); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (dentro(x, y)) d[y * w + x] = Math.min(60, Math.min(x ? d[y * w + x - 1] : 0, y ? d[(y - 1) * w + x] : 0) + 1)
  for (let y = h - 1; y >= 0; y--) for (let x = w - 1; x >= 0; x--) { const i = y * w + x; if (d[i]) d[i] = Math.min(d[i], (x < w - 1 ? d[i + 1] : 0) + 1, (y < h - 1 ? d[i + w] : 0) + 1) }
  return { n, x: px, y: py - TOPO, w, h, d, dentro } })
for (const { n, w, h, d, dentro } of pocas) { const t = new Tela(w, h)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = d[y * w + x]; if (!k) continue; const beira = 4 + ruido(x, y, 13, n + 20) * 4, sul = !dentro(x, y + 7)
    if (k <= beira) { t.p(x, y, k <= 1 ? U[sul ? 4 : 1] : sul ? U[3] : k < beira - 1.6 ? U[2] : U[1]); continue }
    const e = k - beira, n1 = ruido(x + Math.sin(y * 0.09) * 3, y * 1.9, 19, n + 8), n2 = ruido(x + 60, y * 2.1, 9, n + 9), teia = Math.abs(n1 - 0.5) + Math.abs(n2 - 0.5) * 0.35
    let l = e < 5 ? 5 : e < 13 ? 4 : ruido(x, y * 1.6, 36, n + 12) > 0.55 && e > 24 ? 2 : 3
    if (e < 1.2) l = sul ? 7 : 2; else if (teia < 0.022 && e > 4) l += 3; else if (teia < 0.055) l += 2; else if (teia < 0.1) l += 1
    t.p(x, y, AG[Math.min(8, l)]) }
  const r = sorte(n + 40); for (let k = 0; k < 9; k++) { const x = r() * w | 0, y = r() * h | 0, q = d[y * w + x]; if (q > 9 && q < 26) t.grade(x, y, k % 3 ? ".ab.\nabbc\n.cc." : "..aab.\n.aabbc\nabbbcc\n.cccc.", { a: "#8fc0b8", b: "#5c98a0", c: "#2f6f88" }) } // pedras no fundo
  for (let k = 0; k < 7; k++) { const x = r() * w | 0, y = r() * h | 0; if (d[y * w + x] > 14) { t.p(x, y, AG[8]); t.p(x + 1, y, AG[7]); t.p(x - 1, y, AG[7]) } }
  t.salva(`${SAI}/puddle_${n}.png`) }

// ---------------------------------------------------------------- areia
const s = new Tela(W, H), rs = sorte(77), palmas = lugar("Palm_")
const mare = (x) => 694 + ruido(x, 0, 110, 5) * 22 + ruido(x, 0, 37, 6) * 7, topo = (x, y) => y > 14 + ruido(x, 0, 16, 2) * 12 + ruido(x, y, 4, 3) * 5
const poca = (x, y) => { for (const p of pocas) if (x > p.x - 14 && y > p.y - 14 && x < p.x + p.w + 14 && y < p.y + p.h + 14) { let m = 99; for (let j = -10; j <= 10; j += 2) for (let i = -12; i <= 12; i += 2) { const a = x - p.x + i, b = y - p.y + j; if (a >= 0 && b >= 0 && a < p.w && b < p.h && p.d[b * p.w + a]) m = Math.min(m, Math.hypot(i, j * 1.2)) } return m } return 99 }
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { if (!topo(x, y)) continue
  const n = ruido(x, y * 1.8, 88, 11) * 0.6 + ruido(x, y * 2, 27, 12) * 0.3 + ruido(x, y * 1.5, 6, 13) * 0.1, m = mare(x) - y, q = poca(x, y); let c = n < 0.33 ? A[2] : n < 0.63 ? A[3] : A[4]
  if (m < 0) { const f = -m; c = f < 2 ? A[1] : f < 16 ? U[4] : f < 34 + ruido(x, 0, 24, 8) * 10 ? U[3] : U[2]; if (f > 2 && ruido(x, y * 3.4, 22, 14) > 0.72) c = f < 16 ? A[1] : U[4] }
  else if (m < 3) c = A[5]; else if (q < 3.5) c = U[4]; else if (q < 8 + ruido(x, y, 9, 15) * 4) c = A[1]
  s.p(x, y, c) }
/** Marca do vento: fio escuro com a luz logo embaixo. */
const vento = (x, y, n, arco) => { for (let i = 0; i < n; i++) { const v = Math.sin(i / n * 3.14), yy = y - Math.round(v * arco); if (!s.tem(x + i, yy)) continue; if (v > 0.12) s.p(x + i, yy, v > 0.5 ? A[1] : A[2]); if (v > 0.35) s.p(x + i, yy + 1, A[5]) } }
const livre = (x, y, f = 4) => y > 34 && y < mare(x) - f && poca(x, y) > 13
for (let y = 20; y < H; y += 9) for (let x = 0; x < W; x += 30) { const a = x + rs() * 26 | 0, b = y + rs() * 9 | 0, k = rs(), l = rs(), d = ruido(a, b, 120, 16); if (livre(a, b, 10) && livre(a + 24, b, 10) && k < (d - 0.32) * 1.9) vento(a, b, 12 + l * 24 | 0, 1 + l * 2) }
// sombra dos coqueiros, caida para a direita
for (const [px, py] of palmas) for (let j = -9; j <= 11; j++) for (let i = -20; i <= 46; i++) { const d = Math.hypot((i - 13) / 32, j / 9.5), x = px + i, y = py - TOPO + j; if (d < 1 && s.tem(x, y) && (d < 0.8 || (x + y) & 1) && poca(x, y) > 0) s.p(x, y, y > mare(x) ? U[1] : d < 0.55 ? A[0] : A[1]) }
// conchas, estrelas-do-mar, pedrinhas, algas e gravetos: mais perto da mare'
const COISAS = [["..ab..\n.abab.\nabbabc\nbabbac\n.bcbc.\n..cc..", { a: "#fff0e4", b: "#f0b8a4", c: "#b8705c" }], [".aab.\naabbc\nabcbc\n.bbc.", { a: "#fffaf0", b: "#e0ccb4", c: "#a88c74" }], ["...a...\n...ab..\naaabbbb\n.aabbc.\n.aabbc.\n.ab.bc.\n.b...c.", { a: "#f8a070", b: "#e07048", c: "#a84830" }], [".ab.\nabbc\nccc.", { a: "#d8d0c4", b: "#a8a098", c: "#746c68" }], ["..aab.\n.aabbc\nabbbcc\n.dddd.", { a: "#d8d0c4", b: "#a8a098", c: "#746c68", d: A[0] }]]
for (let k = 0; k < 250; k++) { const x = rs() * (W - 12) | 0, y = 30 + (1 - rs() ** 2.2) * 655 | 0, q = rs(); if (!livre(x, y, 2)) continue; const [g, c] = COISAS[q < 0.24 ? 0 : q < 0.5 ? 1 : q < 0.6 ? 2 : q < 0.84 ? 3 : 4]; s.grade(x + 1, y + 1, g.replace(/[a-z]/g, "s"), { s: A[1] }); s.grade(x, y, g, c) }
const alga = (x, y, n) => { for (let k = 0; k < n; k++) for (let i = 0; i < 11; i++) { const a = x + k * 5 + i, b = y + Math.sin((i + k * 4) * 0.62) * 2.2 + (k & 1); s.p(a, b + 1, U[1]); s.p(a, b, ["#2f5a34", "#4a7a3c", "#6f9c48"][(i + k) % 3]) } }
for (let k = 0; k < 13; k++) { const x = 60 + k * 168 + rs() * 90 | 0; alga(x, mare(x) + 1 + rs() * 5 | 0, 2 + rs() * 4 | 0) }
for (const [x, y, n] of [[430, 640, 46], [1180, 250, 38], [1960, 400, 54], [2010, 520, 40], [620, 200, 34]]) if (livre(x, y) && livre(x + n, y)) for (let i = 0; i < n; i++) { const b = y - i * 0.16 + Math.sin(i * 0.2) * 1.3, g = 2.2 + Math.sin(i / n * 3.1) * 1.6; for (let j = -g; j <= g + 2; j++) s.p(x + i, b + j, j > g ? A[0] : ["#c8b8a0", "#a8947c", "#84705c", "#5c4a3e"][Math.min(3, (j + g) / (g * 2) * 4 | 0)]); if (i === (n * 0.6 | 0)) for (let j = 0; j < 9; j++) { s.p(x + i + j * 0.7, b - g - j, "#a8947c"); s.p(x + i + j * 0.7 + 1, b - g - j, "#5c4a3e") } }
s.salva(SAI + "/sand.png")

// ------------------------------------------------------------------ mar
const N = 8, MH = 320, mares = [], margem = new Float32Array(W); for (let x = 0; x < W; x++) margem[x] = 11 + ruido(x, 0, 92, 31) * 13 + ruido(x, 0, 23, 32) * 4
for (let q = 0; q < N; q++) { const t = new Tela(W, MH), u = q / N, f = u * 6.2832
  for (let x = 0; x < W; x++) { const e = margem[x] + Math.sin(f + x * 0.011) * 4.5 + Math.sin(f * 2 + x * 0.045) * 1.2, bol = ruido(x, q * 0, 7, 33) * 4
    for (let y = 0; y < MH; y++) { const d = y - e; if (d < 0) continue
      const renda = ruido(x + Math.sin(f) * 3, y * 1.4 - Math.cos(f) * 3, 7, 34)
      if (d < 2.5 + bol) { t.p(x, y, d < 1 ? AG[6] : renda > 0.74 ? AG[7] : AG[8]); continue }
      const fundo = d + (ruido(x, y * 1.7, 60, 35) - 0.5) * 46 * Math.min(1, d / 50) + (ruido(x, y * 2, 13, 36) - 0.5) * 9
      let l = fundo < 13 ? 5 : fundo < 34 ? 4 : fundo < 82 ? 3 : fundo < 165 ? 2 : fundo < 262 ? 1 : 0
      if (d < 26 + bol * 2 && renda + d * 0.013 < 0.44) { t.p(x, y, d < 14 ? AG[8] : AG[7]); continue } // renda de espuma que fica para tras
      // malha de luz, em volta de um circulo para fechar o ciclo
      const wx = x + Math.sin(f + y * 0.07) * 3.6, wy = y + Math.cos(f + x * 0.05) * 2.4, teia = Math.abs(ruido(wx, wy * 2.3, 23, 38) - 0.5) + Math.abs(ruido(wx + 60, wy * 2.5, 10, 39) - 0.5) * 0.35, solta = ruido(x, y * 2, 70, 40)
      if (teia < 0.02 && solta > 0.34) l += 3; else if (teia < 0.05) l += 2; else if (teia < 0.1) l += 1
      // tres cristas que andam ate' a praia e quebram
      for (let k = 0; k < 3; k++) { const v = (u + k) / 3, yk = 8 + 168 * (1 - v), dy = d - yk - (ruido(x + yk * 0.8, yk * 0.3, 74, 41) - 0.5) * 22, forca = ruido(x + yk * 0.5, yk * 0.22, 96, 42) - 0.62 + v * 0.42; if (forca < 0) continue
        const fina = Math.min(1, forca * 9); if (dy >= 1 - fina * 2.6 - forca * 7 && dy < 1) l = forca > 0.07 ? (renda > 0.66 ? 7 : 8) : 6; else if (dy >= 1 && dy < 1 + fina * 4 + forca * 10) l = Math.max(l, renda < 0.36 && forca > 0.16 ? 8 : 5); else if (dy < 0 && dy > -fina * 7 - forca * 9) l = Math.min(l, Math.max(0, l - 1)) }
      t.p(x, y, AG[Math.min(8, l)]) } }
  const r = sorte(61); for (let k = 0; k < 90; k++) { const x = r() * W | 0, y = 90 + r() * 226 | 0, fase = r() * N | 0, m = (q + fase) % N; if (m < 3) { t.p(x, y, AG[8]); if (m === 1) { t.p(x - 1, y, AG[6]); t.p(x + 1, y, AG[6]); t.p(x, y - 1, AG[6]) } } }
  t.salva(`${SAI}/sea_${q}.png`); mares.push(t) }

if (process.argv[3]) { const g = abre(SAI + "/grass.png"), te = abre(SAI + "/dirt.png"), v = new Tela(W, 1408); v.cola(te, 0, 0); v.cola(s, 0, TOPO); v.cola(g, 0, 0); for (const p of pocas) v.cola(abre(`${SAI}/puddle_${p.n}.png`), p.x, p.y + TOPO); v.cola(mares[0], 0, 1088)
  v.salva(process.argv[3] + "/praia.png"); v.recorte(0, 480, 1000, 700).salva(process.argv[3] + "/praia_a.png"); const o = new Tela(700, 960); for (const [i, q] of [0, 2, 4, 6].entries()) { o.cola(s.recorte(900, H - 48 - 40, 700, 88), 0, i * 240); o.cola(mares[q].recorte(900, 0, 700, 200), 0, i * 240 + 40) } o.salva(process.argv[3] + "/mar.png") }
