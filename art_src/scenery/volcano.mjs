// Vulcao em pixel fino: terra preta, capim cinzento, lava animada, montes, cascatas e erupcao.
// node volcano.mjs <raiz do projeto> [pasta de previa]. As pecas tem o dobro do tamanho das antigas
// (art/volcano/): a silhueta antiga guia a nova, porque as colisoes da cena vieram dela.
import { mkdirSync } from "node:fs"
import { Tela, abre, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
import { bloco } from "./rocks.mjs"
import { amostra, borrao, folha as risco, lista } from "./ground.mjs"
import { readFileSync } from "node:fs"
const R = process.argv[2], DE = R + "/art/volcano/", PARA = R + "/art/farm/volcano/", CENA = R + "/scenes/world/regions/volcano.tscn", S = 20261231, NF = 6
mkdirSync(PARA, { recursive: true })
const RQ = ["#150d10", "#2c1c20", "#432c2f", "#5e3f3f", "#7f5850", "#a87a68"], RF = ["#120f15", "#25202a", "#38313b", "#4f4650", "#6e636b", "#94888c"]
const LV = ["#5a1512", "#93200f", "#cf3a12", "#f3651a", "#ff9a2a", "#ffcb4a", "#fff0a0"]
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16), pont = (x, y) => B4[(y & 3) * 4 + (x & 3)]
const copia = (t) => { const o = new Tela(t.w, t.h); t.d.copy(o.d); return o }
const espelho = (t) => { const o = new Tela(t.w, t.h); for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) t.d.copy(o.d, (y * t.w + t.w - 1 - x) * 4, (y * t.w + x) * 4, (y * t.w + x) * 4 + 4); return o }
/** Uma pedra com contorno proprio, desenhada a' parte (o quadro grande nao cabe em bloco()). */
function pedra(t, x, pe, w, h, cor, s) { w = Math.round(w); h = Math.round(h); const q = new Tela(w + 6, h + 6); bloco(q, [(w + 6) / 2 | 0, h + 3, w, h], cor, s); q.contorno(cor[0]); t.cola(q, Math.round(x - w / 2 - 3), Math.round(pe - h - 3)) }
/** Campos da peca antiga, no dobro do tamanho: cheio (silhueta), quente (lava). */
function campos(v, raio = 2) { const w = v.w * 2, h = v.h * 2, faz = (f) => { const a = new Float32Array(w * h); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let n = 0, q = 0; for (let j = -raio; j <= raio; j++) for (let i = -raio; i <= raio; i++) { q++; const X = x + i * 2 >> 1, Y = y + j * 2 >> 1; if (v.tem(X, Y) && f((Y * v.w + X) * 4)) n++ } a[y * w + x] = n / q } return a }
  return { w, h, cheio: faz(() => true), quente: faz((i) => v.d[i] > 150 && v.d[i] - v.d[i + 2] > 80) } }
/** Placas de lava com frestas claras; os pontos giram devagar e fecham a volta em NF quadros. */
function lava(w, h, s, f) { const e = 31, a = f / NF * Math.PI * 2, o = new Uint8Array(w * h)
  const P = (i, j) => { const g = acaso(i, j, s + 3) * 6.28, r = 3; return [(i + 0.15 + acaso(i, j, s) * 0.7) * e + Math.cos(a + g) * r, ((j + 0.15 + acaso(i, j, s + 1) * 0.7) * e + Math.sin(a + g) * r) * 0.72, acaso(i, j, s + 2), g] }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const ci = Math.floor(x / e), cj = Math.floor(y / 0.72 / e); let d1 = 1e9, d2 = 1e9, k = null
    for (let j = cj - 1; j <= cj + 1; j++) for (let i = ci - 1; i <= ci + 1; i++) { const p = P(i, j), d = Math.hypot(x - p[0], (y - p[1]) * 1.3) + (ruido(x + 500, y + 500, 5, s + 7) - 0.5) * 3; if (d < d1) { d2 = d1; d1 = d; k = p } else if (d < d2) d2 = d }
    const b = (d2 - d1) / (0.35 + ruido(x + 900, y + 900, 38, s + 8) * 1.7), pulso = Math.sin(a + k[3]) * 0.8; let n = b < 1.3 + pulso * 0.5 ? 6 : b < 3 + pulso ? 5 : b < 5.4 + pulso ? 4 : b < 9 + pulso ? 3 : 2; if (k[2] < 0.42 && b > 9) n = b > 13 ? 0 : 1; else if (b > 15 && ruido(x + 700, y + 700, 6, s + 9) > 0.6) n = 1; o[y * w + x] = n }
  return o }
const quente = (c, k) => mix("#" + [c[0], c[1], c[2]].map((v) => v.toString(16).padStart(2, "0")).join(""), "#ff6a1e", k)
/** Pedra a ate' 4 px da lava recebe o clarao dela. */
function clarao(t, ehLava) { const add = []; for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) { if (!t.tem(x, y) || ehLava(x, y)) continue; let d = 9; for (let j = -4; j <= 4; j++) for (let i = -4; i <= 4; i++) if (ehLava(x + i, y + j)) d = Math.min(d, Math.hypot(i, j)); if (d < 4.4) { const i = (y * t.w + x) * 4; add.push([x, y, quente([t.d[i], t.d[i + 1], t.d[i + 2]], d < 1.5 ? 0.5 : d < 2.9 ? 0.3 : 0.14)]) } } add.forEach((a) => t.p(...a)) }

// ------------------------------------------------------------- lava no chao
const POCAS = ["0_crater", "5_flow", "9_flow", "3_lake", "7_flow", "12_pool", "14_pool", "13_pool", "15_pool"], formas = {}
POCAS.forEach((n, z) => { const v = abre(DE + n + "_0.png"), c = campos(v), { w, h } = c, r = sorte(S + z), dentro = (x, y) => x >= 0 && y >= 0 && x < w && y < h && c.cheio[y * w + x] > 0.5
  const rocha = (x, y) => dentro(x, y) && c.quente[y * w + x] < 0.42, base = new Tela(w, h), ps = []; formas[n] = { w, h, dentro }
  for (let y = 10; y < h; y += 13) for (let x = 6; x < w; x += 15) { const a = x + (r() - 0.5) * 9, b = y + (r() - 0.5) * 7; let q = 0; for (let j = -5; j <= 5; j += 5) for (let i = -5; i <= 5; i += 5) if (rocha(a + i | 0, b - 6 + j | 0)) q++; if (q >= 5) ps.push([a, b, 19 + r() * 14, 15 + r() * 11, r() < 0.3 ? RF : RQ]) }
  ps.sort((a, b) => a[1] - b[1])
  // beirada de crosta onde nao ha' pedra
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (dentro(x, y)) { let d = 9; for (let j = -4; j <= 4; j++) for (let i = -4; i <= 4; i++) if (!dentro(x + i, y + j)) d = Math.min(d, Math.hypot(i, j)); if (d < 4.4 + (acaso(x >> 2, y >> 2, S + z) - 0.5) * 2) base.p(x, y, d < 1.5 ? RQ[0] : d < 3 ? "#3a1614" : LV[0]) }
  ps.forEach(([x, b, a, q, cor], i) => { x = Math.max(a / 2 + 2, Math.min(w - a / 2 - 3, x)); b = Math.min(h - 3, Math.max(q + 2, b)); pedra(base, x, b, a, q, cor, S + z * 77 + i) })
  const livre = (x, y) => dentro(x, y) && !base.tem(x, y)
  { const visto = new Uint8Array(w * h); for (let i = 0; i < w * h; i++) if (!visto[i] && livre(i % w, i / w | 0)) { const ilha = [i]; visto[i] = 1; for (let k = 0; k < ilha.length; k++) { const x = ilha[k] % w, y = ilha[k] / w | 0; for (const [a, b] of [[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]]) if (livre(a, b) && !visto[b * w + a]) { visto[b * w + a] = 1; ilha.push(b * w + a) } } if (ilha.length < 260) for (const j of ilha) base.p(j % w, j / w | 0, RQ[0]) } } // frestas de lava soltas entre as pedras somem
  clarao(base, livre)
  const bolhas = Array.from({ length: Math.max(2, w * h / 4500 | 0) }, (_, i) => { for (let k = 0; k < 60; k++) { const x = r() * w | 0, y = r() * h | 0; if ([-7, 0, 7].every((i) => livre(x + i, y) && livre(x, y + i * 0.7 | 0))) return [x, y, i * 2 % NF] } return null }).filter(Boolean)
  for (let f = 0; f < NF; f++) { const t = copia(base), L = lava(w, h, S + z * 9, f)
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (livre(x, y)) { let n = L[y * w + x]; if (base.tem(x, y - 1) || base.tem(x, y - 2)) n = Math.max(0, n - 2); else if (base.tem(x, y + 1)) n = Math.min(6, n + 1); t.p(x, y, LV[n]) }
    for (const [x, y, i] of bolhas) { const k = (f - i + NF) % NF; if (k > 3) continue; const a = [2, 4, 5, 6][k]; for (let j = -a; j <= a; j++) for (let q = -a; q <= a; q++) { const d = Math.hypot(q, j * 1.25); if (d > a || !livre(x + q, y + j)) continue; if (k === 3 ? d > a - 1.4 && (q + j) % 3 : true) t.p(x + q, y + j, k === 3 ? LV[6] : d > a - 1.2 ? LV[j > 0 ? 2 : 5] : q + j < -a * 0.4 ? LV[6] : LV[4]) } }
    t.salva(PARA + `${n}_${f}.png`) } })

// ------------------------------------------------------------- montes com veios de lava (e o par espelhado, com a luz do mesmo lado)
for (const n of ["10_mount", "11_mount"]) for (const lado of ["", "_b"]) { let v = abre(DE + n + ".png"); if (lado) v = espelho(v); const c = campos(v, 1), { w, h } = c, s = S + (n === "10_mount" ? 300 : 400) + (lado ? 50 : 0), r = sorte(s), t = new Tela(w, h), ps = []
  const dentro = (x, y) => x >= 0 && y >= 0 && x < w && y < h && c.cheio[y * w + x] > 0.5
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (dentro(x, y) && dentro(x, y - 16) && dentro(x - 14, y) && dentro(x + 14, y) && dentro(x - 9, y - 11) && dentro(x + 9, y - 11)) t.p(x, y, RQ[0])
  for (let y = 22; y < h + 10; y += 15) for (let x = 8; x < w; x += 19) { const a = x + (r() - 0.5) * 10, b = Math.min(h - 3 - r() * 7, y + (r() - 0.5) * 8), W = 24 + r() * 17, H = 22 + r() * 17; let q = 0, m = 0; for (let j = 0.1; j < 1; j += 0.2) for (let i = -0.4; i <= 0.4; i += 0.2) { m++; if (dentro(a + i * W | 0, b - H * j | 0)) q++ } if (q / m > 0.72) ps.push([a, b, W, H, r() < 0.32 ? RF : RQ]) }
  ps.sort((a, b) => a[1] - b[1]).forEach(([x, b, a, q, cor], i) => pedra(t, Math.max(a / 2 + 2, Math.min(w - a / 2 - 3, x)), b, a, Math.min(q, b - 2), cor, s * 3 + i))
  const veio = new Uint8Array(w * h), escuro = (x, y) => { const i = (y * w + x) * 4; return t.tem(x, y) && t.d[i] < 0x18 }, borda = (x, y) => !t.tem(x - 2, y) || !t.tem(x + 2, y) || !t.tem(x, y - 2) || !t.tem(x, y + 2)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let q = 0; for (let j = -6; j <= 6; j += 3) for (let i = -6; i <= 6; i += 3) if (x + i >= 0 && x + i < w && y + j >= 0 && y + j < h && c.quente[(y + j) * w + x + i] > 0.3) q++; if (q >= 5 && escuro(x, y) && !borda(x, y)) veio[y * w + x] = 1 }
  const V = (x, y) => x >= 0 && y >= 0 && x < w && y < h && veio[y * w + x] > 0, largo = []
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (!V(x, y) && t.tem(x, y) && !borda(x, y) && (V(x - 1, y) || V(x, y - 1))) largo.push([x, y])
  for (const [x, y] of largo) veio[y * w + x] = 2
  clarao(t, V); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (V(x, y)) { const k = ruido(x, y, 14, s + 5) + y / h * 0.25; t.p(x, y, veio[y * w + x] === 1 ? LV[k > 0.72 ? 6 : k > 0.5 ? 5 : 4] : LV[k > 0.6 ? 4 : 3]) }
  t.salva(PARA + n + lado + ".png") }

// ------------------------------------------------------------- cascatas
for (const n of ["16_drip", "20_drip", "18_drip"]) { const v = abre(DE + n + "_0.png"), w = v.w * 2, h = v.h * 2, s = S + 600 + v.w, r = sorte(s), larg = w * 0.17, cx = w / 2
  for (let f = 0; f < NF; f++) { const t = new Tela(w, h), a = f / NF
    for (let y = 8; y < h; y++) { const abre2 = y > h - 12 ? (y - h + 12) * 0.9 : 0, m = larg * (1 - 0.25 * Math.min(1, y / 40)) + abre2 + (ruido(9, y - a * 24 + 900, 8, s) - 0.5) * 2
      for (let x = Math.floor(cx - m - 1); x <= cx + m + 1; x++) { const d = Math.abs(x - cx) / m; if (d > 1.05) continue; const col = Math.floor(x / 2), u = (y / 24 - a + acaso(col, 1, s)) % 1, q = (u + 1) % 1
        let k = d > 0.86 ? 1 : d > 0.66 ? 3 : 4; if (d <= 0.86) k += q < 0.16 ? 2 : q < 0.36 ? 1 : q > 0.86 ? -1 : 0; if (y > h - 7 && (x + y + f) % 4 === 0) k = 6; t.p(x, y, LV[Math.min(6, k)]) } }
    // respingos no pe' e labio de pedra no alto
    for (let i = 0; i < 7; i++) { const k = (a + i / 7) % 1, l = i % 2 ? 1 : -1, x = cx + l * (larg * 0.8 + k * w * 0.26 * (0.6 + acaso(i, 2, s) * 0.5)), y = h - 5 - Math.sin(k * 3.14) * (9 + acaso(i, 3, s) * 9); t.p(x, y, LV[k < 0.5 ? 6 : 4]); t.p(x + 1, y, LV[4]); t.p(x, y + 1, LV[3]) }
    const lb = new Tela(w, h); for (const [i, dx, a2, b2] of [[0, -0.29, 0.4, 20], [1, 0.29, 0.4, 19], [2, 0, 0.36, 14]]) pedra(lb, cx + dx * w, 22 - (i === 2 ? 4 : 0), a2 * w, b2 - 1, i === 1 ? RF : RQ, s + i); clarao(lb, (x, y) => !lb.tem(x, y) && t.tem(x, y)); t.cola(lb, 0, 0)
    t.salva(PARA + `${n}_${f}.png`) } }

// ------------------------------------------------------------- erupcao: um jato de gotas; 8 quadros de 240 x 150 (pe' no meio de baixo)
{ const W = 240, H = 150, N = 8, r = sorte(S + 700), gotas = Array.from({ length: 70 }, () => [(r() - 0.5) * 2, 0.55 + r() * 0.45, r() * 0.28, 1.6 + r() * 3.4])
  for (let f = 0; f < N; f++) { const t = new Tela(W, H), T = (f + 0.6) / N, campo = new Float32Array(W * H)
    const poe = (x, y, a) => { for (let j = -Math.ceil(a) - 3; j <= a + 3; j++) for (let i = -Math.ceil(a) - 3; i <= a + 3; i++) { const X = Math.round(x) + i, Y = Math.round(y) + j; if (X < 1 || Y < 1 || X >= W - 1 || Y >= H - 1) continue; const d = Math.hypot(X - x, Y - y); campo[Y * W + X] += Math.max(0, 1 - d / (a + 3)) } }
    for (const [vx, vy, t0, a] of gotas) { const u = (T - t0) / 0.72; if (u < 0 || u > 1) continue; const alt = 4 * u * (1 - u) * vy * 128 * (1 - Math.abs(vx) * 0.35); poe(W / 2 + vx * u * 104, H - 8 - alt, a * (u > 0.8 ? 0.7 : 1)); if (alt > 12) poe(W / 2 + vx * (u - 0.025) * 104, H - 8 - alt + (u < 0.5 ? 5 : -5), a * 0.6) }
    const jato = Math.max(0, Math.sin(Math.min(1, T / 0.7) * 3.14)); for (let y = 0; y < 92 * jato; y += 2) poe(W / 2 + (ruido(y, f * 40, 12, S + 71) - 0.5) * 10, H - 13 - y, 9 * (1 - y / (100 * jato + 1)) + 2)
    for (let i = -5; i <= 5; i++) poe(W / 2 + i * 7 * (0.4 + jato * 0.7), H - 14 - Math.abs(i) * 0.7, 6 * jato + 1)
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = campo[y * W + x] + (ruido(x, y, 4, S + 72) - 0.5) * 0.16; if (k > 0.34) t.p(x, y, LV[((k) => k > 3 ? 6 : k > 1.8 ? 5 : k > 0.95 ? 4 : k > 0.6 ? 3 : 2)(k * (0.6 + ruido(x * 2, y + f * 23, 7, S + 73) * 0.9))]) } t.contorno("#7a1a10"); t.salva(PARA + `erupt_${f}.png`) } }

// ------------------------------------------------------------- chao
const W = 2048, H = 1280, TR = ["#130e12", "#1e171b", "#272024", "#31292d", "#40363a", "#5a4d4f"], chao = new Tela(W, H), r = sorte(S + 1), cena = readFileSync(CENA, "utf8"), lv = new Uint8Array(W * H)
const DONOS = { Crater: "0_crater", Lava_02: "5_flow", Lava_03: "9_flow", Lava_04: "3_lake", Lava_05: "7_flow", Lava_06: "12_pool", Lava_07: "14_pool", Lava_08: "13_pool", Lava_09: "15_pool", Lava_10: "12_pool" }
for (const [no, n] of Object.entries(DONOS)) { const [, px, py] = cena.match(new RegExp(`\\[node name="${no}" type="StaticBody2D"[^\\]]*\\]\\r?\\nposition = Vector2\\(([\\d.]+), ([\\d.]+)\\)`)), { w, h, dentro } = formas[n]; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (dentro(x, y)) lv[(py * 2 + y) * W + px * 2 + x] = 1 }
const D = new Float32Array(W * H).fill(200); for (let i = 0; i < W * H; i++) if (lv[i]) D[i] = 0
for (let q = 0; q < 2; q++) { for (let y = 1; y < H; y++) for (let x = 1; x < W - 1; x++) { const i = y * W + x; D[i] = Math.min(D[i], D[i - 1] + 1, D[i - W] + 1, D[i - W - 1] + 1.41, D[i - W + 1] + 1.41) } for (let y = H - 2; y >= 0; y--) for (let x = W - 2; x > 0; x--) { const i = y * W + x; D[i] = Math.min(D[i], D[i + 1] + 1, D[i + W] + 1, D[i + W + 1] + 1.41, D[i + W - 1] + 1.41) } }
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const v = ruido(x, y * 1.3, 90, S + 2) * 0.55 + ruido(x, y * 1.3, 30, S + 3) * 0.32 + ruido(x, y, 7, S + 4) * 0.13, d = D[y * W + x], n = v < 0.4 ? 1 : v > 0.6 ? 3 : 2; let c = TR[n]
  const k = Math.floor((1 - (d + (ruido(x, y, 12, S + 5) - 0.5) * 14) / 44) * 5 + pont(x, y) * 0.9); if (k > 0) c = mix(c, "#b32a12", Math.min(5, k) * 0.06)
  const fundo = Math.floor((1 - (y - 96) / 70) * 4 + pont(x, y) * 0.9); if (fundo > 0) c = mix(c, "#080609", Math.min(4, fundo) * 0.22); chao.p(x, y, c) } // atras da crista escurece
for (let i = 0; i < 9000; i++) { const x = r() * W | 0, y = r() * H | 0, n = 2 + r() * 5 | 0, c = r() < 0.5 ? TR[1] : TR[3]; if (D[y * W + x] > 46) for (let k = 0; k < n; k++) chao.p(x + k, y, c) }
// rachaduras: perto da lava brilham, longe ja' esfriaram
const margem = []; for (let y = 4; y < H - 4; y += 3) for (let x = 4; x < W - 4; x += 3) if (D[y * W + x] > 1 && D[y * W + x] < 4) margem.push([x, y])
for (let i = 0; i < 170; i++) { const viva = i < 60; let [x, y] = viva ? margem[r() * margem.length | 0] : [r() * W, r() * H], a = r() * 6.3; if (!viva && D[(y | 0) * W + (x | 0)] < 60) continue
  if (viva) { const g = (u, v) => D[Math.max(0, Math.min(H - 1, y + v)) * W + Math.max(0, Math.min(W - 1, x + u))]; a = Math.atan2(g(0, 6) - g(0, -6), g(6, 0) - g(-6, 0)) }
  const n = viva ? 16 + r() * 34 : 30 + r() * 70; for (let k = 0; k < n; k++) { const X = x | 0, Y = y | 0; if (X < 2 || Y < 2 || X >= W - 2 || Y >= H - 2 || lv[Y * W + X]) break
    const u = viva ? k / n : 1; chao.p(X, Y, u < 0.35 ? LV[4] : u < 0.6 ? LV[2] : u < 0.85 ? LV[0] : TR[0]); chao.p(X, Y + 1, u < 0.3 ? LV[2] : u < 0.6 ? LV[1] : TR[k % 4 ? 4 : 3]); if (u < 0.2) chao.p(X + 1, Y, LV[3]); a += (r() - 0.5) * (viva ? 0.8 : 0.6); x += Math.cos(a); y += Math.sin(a) * 0.8 } }
// cinza acumulada em montinhos e pedrisco
for (let i = 0; i < 90; i++) { const x = 50 + r() * (W - 100), y = 200 + r() * (H - 280), a = 10 + r() * 22; if (D[(y | 0) * W + (x | 0)] < 60) continue; for (let j = -a * 0.4; j <= a * 0.4; j++) for (let q = -a; q <= a; q++) { const d = (q / a) ** 2 + (j / a / 0.4) ** 2 + (ruido(x + q, y + j, 6, S + 8) - 0.5) * 0.7; if (d < 0.8) { if (d < 0.4 + pont(x + q | 0, y + j | 0) * 0.4) chao.p(x + q, y + j, j < -a * 0.08 ? "#4a4245" : "#3b3437") } } }
const sx = [".ab.\nabbc\nkcck", "..aab.\n.aabbc\nabbbcc\nkccckk", ".aabb..\naabbbc.\nabbbbcc\nkbbcccc\n.kkkkk."]
for (let i = 0; i < 1500; i++) { const x = 8 + r() * (W - 20) | 0, y = 8 + r() * (H - 20) | 0, q = r(), z = r(); if (D[y * W + x] < 12 || ruido(x, y, 70, S + 9) < 0.42) continue; const perto = D[y * W + x] < 40; chao.grade(x, y, sx[q < 0.62 ? 0 : q < 0.88 ? 1 : 2], { a: perto ? "#c0603a" : RF[4], b: RF[3], c: RF[2], k: TR[0] }); if (z < 0.06) pedra(chao, x + 14, y + 8, 12 + z * 100, 10 + z * 60, z < 0.03 ? RQ : RF, i) }
const BQ = RQ.map((c) => mix(c, "#0b080b", 0.42)), BF = RF.map((c) => mix(c, "#0b080b", 0.42))
// borda de pedregulhos: lados e embaixo, de tras para a frente
const EB = 44, bs = []; for (let y = 24; y < H + 30; y += 21) for (const l of [0, 1]) for (let x = 4; x < EB; x += 24) { const a = x + (r() - 0.5) * 14; bs.push([l ? W - a : a, y + (r() - 0.5) * 14]) } for (let x = 0; x < W + 20; x += 24) for (const y of [H - 16, H + 8]) bs.push([x + (r() - 0.5) * 14, y + (r() - 0.5) * 10])
bs.sort((a, b) => a[1] - b[1]).forEach(([x, y], i) => { const a = 26 + r() * 18, q = 24 + r() * 16; for (let j = -5; j < 5; j++) for (let k = -a * 0.6; k < a * 0.6; k++) if ((k / a / 0.6) ** 2 + (j / 5) ** 2 < 1 && y + j < H) chao.p(x + k + 2, y + j + 1, TR[0]); pedra(chao, x, y, a, q, r() < 0.4 ? BQ : BF, S + 900 + i) })
chao.salva(PARA + "ground.png")

// ------------------------------------------------------------- capim cinzento, nas mesmas celulas de encontro
const alto = new Tela(W, H), pc = lista(CENA, "patch_cells"), T = ["#17151a", "#221f24", "#353136", "#4b464a", "#686163", "#888080", "#aea5a1"]
const g4 = (() => { const w = 64 * 4, h = 40 * 4, a = new Float32Array(w * h); for (const [x, y] of pc) for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) a[(y * 4 + j) * w + x * 4 + i] = 1; return amostra(borrao(a, w, h), w, h, 8) })(), conj = new Set(pc.map(([x, y]) => x + "," + y))
const perto = (x, y) => { for (let j = -1; j <= 1; j++) for (let i = -1; i <= 1; i++) if (conj.has((x >> 5) + i + "," + ((y >> 5) + j))) return true; return false }, E = new Uint8Array(W * H)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (perto(x, y) && D[y * W + x] > 5 && g4(x, y) + (ruido(x, y, 11, S + 30) - 0.5) * 0.3 > 0.5) E[y * W + x] = 1
const em = (x, y) => x >= 0 && y >= 0 && x < W && y < H && E[y * W + x] === 1
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (em(x, y)) alto.p(x, y, T[1]); else if (em(x, y - 1) || em(x, y - 2) || em(x, y - 3) && acaso(x >> 1, y, S) < 0.6) alto.p(x, y, T[0])
for (let y = 0; y < H; y += 5) for (let x = (y / 5 & 1) * 3; x < W; x += 6) { const a = x + (acaso(x, y, S + 31) * 5 | 0), b = y + (acaso(x, y, S + 32) * 4 | 0); if (!em(a, b)) continue
  const n = ruido(a, b, 34, S + 33), base = n < 0.4 ? 0 : 1, vento = (ruido(a, b, 60, S + 34) - 0.5) * 5, k = 3 + (acaso(x, y, S + 35) * 3 | 0), brasa = D[b * W + a] < 52 && acaso(x, y, S + 40) < 0.5
  for (let i = 0; i < k; i++) { const q = acaso(x + i, y, S + 36), h = 11 + (q * 8 | 0), l = (i - (k - 1) / 2) * 2.6 + vento; risco(alto, a + i * 1.6 - k * 0.8, b, h, l, [T[1], T[1], T[2], T[2 + base], T[3 + base], brasa && q > 0.5 ? "#c8683c" : T[q > 0.62 ? 5 + (q > 0.93 && base ? 1 : 0) : 4]]); if (q < 0.4) risco(alto, a + i * 1.6 - k * 0.8 + 1, b, h - 5, l, [T[1], T[1], T[2]]) }
  if (acaso(x, y, S + 37) < 0.035) { risco(alto, a, b, 21, vento * 0.8, [T[1], T[2], T[3], T[4]]); for (let j = 0; j < 5; j++) { alto.p(a + vento * 0.8, b - 20 - j, j % 2 ? "#d9d0c8" : "#a89e98"); alto.p(a + vento * 0.8 + (j % 2 ? 1 : -1), b - 20 - j, "#7c7470") } } }
for (let x = 0; x < W; x++) for (let y = 1; y < H - 1; y++) if (em(x, y) && !em(x, y + 1) && acaso(x, y, S + 38) < 0.5) { const q = acaso(x, y, S + 39); risco(alto, x, y + 1, 6 + (q * 7 | 0), (q - 0.5) * 5, [T[0], T[1], T[2], T[3]]) }
alto.salva(PARA + "tall_grass.png"); console.log("ok", pc.length)
new Tela(1, 1).salva(PARA + "blank.png")
