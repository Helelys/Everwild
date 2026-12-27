// Cemiterio em pixel fino. node cemetery.mjs <raiz do projeto> [previa.png]
// Pinta art/farm/cemetery/*.png e escreve cemetery.json (o mesmo mapa que tools/generate_cemetery.gd monta):
// mudou um lugar aqui, rode os dois. Medidas do mapa em px do jogo; a arte tem o dobro.
import { mkdirSync, writeFileSync } from "node:fs"
import { Tela, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
import { bloco, PEDRA } from "./rocks.mjs"
const R = process.argv[2], PARA = R + "/art/farm/cemetery/", S = 20271031
mkdirSync(PARA, { recursive: true })
// galhos dos arbustos: mais claros que as arvores, para aparecerem na noite
const GA = ["#2a2026", "#4c3e40", "#6e5c58", "#94806f", "#bba68a"]
const LW = 1024, LH = 832, W = LW * 2, H = LH * 2
// contorno, sombra funda, sombra, meio, claro, brilho
const PE = ["#1c1a28", "#393848", "#565767", "#777a86", "#9c9fa6", "#c6c8c6"], PM = ["#1d1c26", "#3a3a40", "#575a58", "#767a70", "#999c8a", "#c0c1a8"]
const FE = ["#14141e", "#262834", "#3c404e", "#5c6272", "#8c94a4"], MA = ["#1e161c", "#352a30", "#4e4044", "#6c5a58", "#8e7a70", "#b3a08e"]
const SECO = ["#2c2628", "#4a4138", "#6e634c", "#948763", "#b9ab7e", "#dccfa0"], MUSGO = ["#2f3a34", "#46543f", "#64724f"]

// ================================================================= o mapa
const CERCA = { l: 56, t: 104, r: 968, b: 752 }, PORTAO = [480, 544], PRACA = [512, 440, 74], CRIPTA = [512, 192]
/** Moitas de capim morto: [centro x, y, raio x, raio y]. */
const MOITAS = [[176, 212, 82, 50], [354, 322, 72, 48], [716, 200, 88, 46], [874, 330, 68, 60], [660, 344, 46, 36], [160, 604, 76, 68], [374, 640, 76, 48], [678, 616, 86, 54], [872, 676, 70, 46]]
const naMoita = (x, y, k = 1) => MOITAS.some(([a, b, c, d], i) => { const an = Math.atan2(y - b, x - a); return Math.hypot((x - a) / c, (y - b) / d) < k * (1 + 0.13 * Math.sin(an * 3 + i) + 0.08 * Math.sin(an * 5 - i * 2)) })
const celulas = []; for (let y = 0; y < LH / 16; y++) for (let x = 0; x < LW / 16; x++) if (naMoita(x * 16 + 8, y * 16 + 8)) celulas.push([x, y])
const naCelula = new Set(celulas.map((c) => c.join())), dentroCel = (x, y) => naCelula.has(`${x >> 4},${y >> 4}`)
/** Caminhos de laje: distancia (px do jogo) ate' o eixo menos a meia largura; negativo = no caminho. */
const TRILHAS = [[512, 196, 512, 840, 25], [112, 446, 912, 446, 18], [262, 446, 262, 720, 12], [262, 250, 262, 446, 12], [770, 270, 770, 446, 12], [770, 446, 770, 712, 12]]
const caminho = (x, y) => Math.min(Math.hypot(x - PRACA[0], y - PRACA[1]) - PRACA[2], ...TRILHAS.map(([a, b, c, d, m]) => { const vx = c - a, vy = d - b, u = Math.max(0, Math.min(1, ((x - a) * vx + (y - b) * vy) / (vx * vx + vy * vy))); return Math.hypot(x - a - vx * u, y - b - vy * u) - m }))
const itens = [], r0 = sorte(S), poe = (art, x, y, mais = {}) => itens.push({ art, x: Math.round(x), y: Math.round(y), ...mais })
poe("crypt", ...CRIPTA, { body: [142, 58], light: { at: [0, -26], size: 190, color: "ghost", energy: 0.95 } })
poe("angel", PRACA[0], PRACA[1] + 12, { body: [40, 18] })
for (const [x, y] of [[434, 736], [590, 736], [446, 396], [578, 396], [446, 494], [578, 494], [262, 250], [770, 270], [120, 430], [904, 430]]) poe("lantern", x, y, { body: [8, 6], light: { at: [0, -31], size: 150, color: "candle", energy: 0.85 } })
for (const [x, y, n] of [[104, 318, 0], [420, 204, 1], [620, 266, 2], [932, 236, 3], [96, 508, 2], [330, 536, 3], [446, 690, 0], [600, 704, 1], [930, 556, 0], [700, 520, 3]]) poe("tree_" + n, x, y, { body: [16, 9] })
for (const [x, y] of [[312, 226], [830, 508], [214, 520]]) poe("grave_open", x, y, { body: [26, 26] })
poe("mausoleum", 860, 250, { body: [58, 26] }); poe("mausoleum", 196, 424, { body: [58, 26], flip: true })
const livre = (x, y, d) => itens.every((i) => Math.hypot(i.x - x, (i.y - y) * 1.15) > d + (i.body ? i.body[0] * 0.5 : 0))
let nt = 0
for (let y = 158; y < 742; y += 58) for (let x = 92; x < 944; x += 45) { const a = x + (r0() - 0.5) * 7, b = y + (r0() - 0.5) * 9, q = r0(); if (caminho(a, b) < 17 || caminho(a, b - 14) < 13 || naMoita(a, b - 6, 1.2) || !livre(a, b, 21) || Math.hypot(a - 512, (b - 160) * 1.2) < 100 || q < 0.12) continue; poe("tomb_" + (r0() * 9 | 0), a, b, { body: [16, 7] }); nt++ }
// mata morta por fora da grade (sem colisao propria: a grade e os muros seguram o jogador)
for (let x = 18; x < LW; x += 52) { poe("tree_" + (r0() * 4 | 0), x + (r0() - 0.5) * 18, 88 + r0() * 8, { flip: r0() < 0.5, far: true }); if (Math.abs(x - 512) > 80) poe("tree_" + (r0() * 4 | 0), x + (r0() - 0.5) * 20, 806 + r0() * 22, { flip: r0() < 0.5 }) }
for (let y = 170; y < 780; y += 74) for (const x of [16, 1008]) poe("tree_" + (r0() * 4 | 0), x + (r0() - 0.5) * 14, y + r0() * 20, { flip: r0() < 0.5 })
// grade: trechos de 32 px; pilares nos cantos, no portao e a cada 6 trechos
const pilar = (x, y) => poe("pillar", x, y), faixas = [[CERCA.l, 440], [584, CERCA.r]]
for (const [a, b] of faixas) for (let x = a; x < b - 4; x += 32) poe("fence", x + 16, CERCA.t)
for (const [a, b] of [[CERCA.l, PORTAO[0] - 8], [PORTAO[1] + 8, CERCA.r]]) for (let x = a; x < b - 4; x += 32) poe("fence", x + 16, CERCA.b)
for (const x of [CERCA.l, CERCA.r]) for (let y = CERCA.t; y < CERCA.b; y += 24) poe("fence_side", x, y + 24)
for (const x of [CERCA.l, 248, 440, 584, 776, CERCA.r]) pilar(x, CERCA.t + 3); for (const x of [CERCA.l, 248, 776, CERCA.r]) pilar(x, CERCA.b + 3)
poe("gate", 512, CERCA.b + 4)
const muros = [[0, 0, LW, CERCA.t + 2], [0, 0, CERCA.l + 5, LH], [CERCA.r - 5, 0, LW - CERCA.r + 5, LH], [0, CERCA.b - 5, PORTAO[0] - 1, LH - CERCA.b + 5], [PORTAO[1] + 1, CERCA.b - 5, LW - PORTAO[1] - 1, LH - CERCA.b + 5]]
writeFileSync(R + "/art_src/scenery/cemetery.json", JSON.stringify({ size: [LW, LH], patch_cells: celulas, walls: muros, items: itens }, null, 0).replaceAll('},{', '},\n{'))

// ================================================================= pecas
const salva = (n, t) => { t.salva(PARA + n + ".png"); return t }
const poli = (V) => (x, y) => { let d = false; for (let i = 0, j = V.length - 1; i < V.length; j = i++) { const [a, b] = V[i], [c, e] = V[j]; if (b > y !== e > y && x < (c - a) * (y - b) / (e - b) + a) d = !d } return d }
/** Pedra lavrada: `f(x, y)` diz onde ha' pedra; `prof` = grossura vista `a direita. A luz vem de cima e da esquerda. */
function lavra(t, f, cor, s, prof = 5, x0 = 0, y0 = 0, x1 = t.w, y1 = t.h) {
  const b = new Tela(t.w, t.h)
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) if (f(x, y)) for (let k = prof; k > 0; k--) b.p(x + k, y - (k >> 1), cor[k > prof - 1 ? 2 : 1])
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) if (f(x, y)) { const n = ruido(x, y, 11, s) * 0.6 + ruido(x, y * 1.6, 4, s + 1) * 0.4; let k = n < 0.36 ? 2 : n < 0.72 ? 3 : 4
    if (!f(x - 1, y) || !f(x, y - 1)) k = 5; else if (!f(x - 2, y) || !f(x, y - 2)) k = 4; else if (!f(x + 2, y) || !f(x, y + 2)) k = 2; b.p(x, y, cor[k]) }
  b.contorno(cor[0]); for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (b.tem(x, y)) { const i = (y * t.w + x) * 4; t.p(x, y, [b.d[i], b.d[i + 1], b.d[i + 2]]) } }
const rachadura = (t, x, y, n, s, cor) => { const r = sorte(s); for (let i = 0; i < n; i++) { if (t.tem(x, y)) { t.p(x, y, cor[1]); if (t.tem(x + 1, y)) t.p(x + 1, y, cor[4]) } y++; x += r() < 0.4 ? -1 : r() < 0.5 ? 1 : 0; if (r() < 0.12 && t.tem(x - 2, y)) { t.p(x - 1, y, cor[1]); t.p(x - 2, y + 1, cor[1]) } } }
/** Capim seco no pe' e musgo escorrido. */
function pe(t, x0, x1, y, s) { const r = sorte(s); for (let x = x0; x < x1; x += 2) { if (r() < 0.25) continue; const n = 3 + r() * 6, l = (r() - 0.5) * 5; for (let k = 0; k < n; k++) t.p(x + l * (k / n) ** 2, y - k, SECO[k < 1 ? 1 : k < n * 0.6 ? 2 : r() < 0.5 ? 3 : 4]) } }
const musgo = (t, s, forca = 0.7) => { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) if (t.tem(x, y) && t.tem(x, y + 1) && t.tem(x, y - 1) && ruido(x, y * 0.7, 9, s) > forca) t.p(x, y, MUSGO[ruido(x, y, 3, s + 1) * 3 | 0]) }
const TX = 20 // meio da lapide (tela 44x64, pe' em 60)
const FORMAS = [
  (x, y) => y < 58 && Math.abs(x - TX) <= 12 && (y >= 26 || Math.hypot(x - TX, y - 26) <= 12.5),
  (x, y) => y < 58 && ((Math.abs(x - TX) <= 4 && y >= 10) || (Math.abs(x - TX) <= 13 && y >= 20 && y < 29)),
  (x, y) => y < 58 && y >= 6 && (y >= 50 ? Math.abs(x - TX) <= 11 : Math.abs(x - TX) <= 4 + (y - 14) * 0.09 && y >= 14 || (y < 14 && Math.abs(x - TX) <= (y - 6) * 0.55)),
  (x, y) => y < 58 && Math.abs(x - TX) <= 13 && y > 32 + (x - TX) * 0.7 + Math.sin(x * 1.3) * 2 + (x > 26 ? 4 : 0),
  (x, y) => y < 58 && Math.abs(x - TX) <= 12 && y >= 18 + Math.abs(x - TX) * 0.75,
  (x, y) => y < 58 && ((Math.abs(x - TX) <= 4 && y >= 8) || (Math.abs(x - TX) <= 14 && y >= 20 && y < 28) || (Math.hypot(x - TX, y - 24) <= 11.5 && Math.hypot(x - TX, y - 24) >= 7.5) || (y > 50 && Math.abs(x - TX) <= 10)),
  (x, y) => y < 58 && Math.abs(x - TX) <= 14 && (y >= 24 || Math.hypot(x - TX + 7, y - 24) <= 7 || Math.hypot(x - TX - 7, y - 24) <= 7),
  (x, y) => { const u = x - (y - 58) * -0.2; return y < 58 && Math.abs(u - TX) <= 11 && (y >= 28 || Math.hypot(u - TX, y - 28) <= 11.5) },
  (x, y) => y < 58 && y >= 40 && Math.abs(x - TX) <= 14 - (y < 44 ? 2 : 0),
]
FORMAS.forEach((f, i) => { const t = new Tela(44, 64), cor = i % 3 === 1 ? PM : PE
  lavra(t, f, cor, S + i * 9, i === 1 || i === 5 ? 4 : 6)
  if (i !== 1 && i !== 5 && i !== 2) { const y0 = i === 3 ? 44 : i === 8 ? 47 : 34, dx = i === 7 ? 3 : 0; for (let l = 0; l < (i === 8 ? 2 : 4); l++) { const m = 7 - (l * 3 % 4); for (let x = -m; x <= m; x++) if (acaso(x >> 1, l, S + i) < 0.82 && t.tem(TX + dx + x, y0 + l * 4)) { t.p(TX + dx + x, y0 + l * 4, cor[1]); t.p(TX + dx + x, y0 + l * 4 + 1, cor[5]) } } }
  if (i === 0 || i === 4) { for (let k = -4; k <= 4; k++) { t.p(TX, 24 + k, cor[1]); if (Math.abs(k) < 4) t.p(TX + k, 23, cor[1]) } }
  if (i === 6) for (let y = 22; y < 57; y++) { t.p(TX, y, cor[1]); t.p(TX + 1, y, cor[5]) }
  if (i === 8) { for (const [x, h] of [[12, 8], [19, 11], [25, 6]]) { for (let k = 0; k < h; k++) for (let a = 0; a < 4; a++) t.p(x + a, 40 - k, a === 0 ? "#fff6dc" : a === 3 ? "#a8967c" : "#dccfae"); t.p(x + 1, 39 - h, "#2c2628"); for (const [a, b, c] of [[1, 2, "#ff9a3c"], [2, 2, "#ff9a3c"], [1, 3, "#ffd76a"], [2, 3, "#ffd76a"], [1, 4, "#fff6dc"], [1, 5, "#ffd76a"]]) t.p(x + a, 38 - h - b + 1, c) } }
  rachadura(t, TX - 5 + (i * 5 % 9), 26 + i, 14 + i, S + i, cor); musgo(t, S + 40 + i, 0.72); pe(t, 4, 40, 61, S + 60 + i); salva("tomb_" + i, t) })

/** Galho retorcido: anda curvando, afina e se divide. */
function galho(t, x, y, ang, n, w, r, fundo = 0) { const vira = (r() - 0.5) * 0.09, f = r() * 6, w0 = w; let dividiu = 0
  for (let i = 0; i < n; i++) { const u = i / n; w = w0 * (1 - u * 0.62); ang += vira * (fundo ? 1 : 0.35) + Math.sin(i * 0.17 + f) * 0.075; if (fundo < 9) { const up = Math.atan2(Math.sin(ang + Math.PI / 2), Math.cos(ang + Math.PI / 2)), lim = fundo ? 1.45 : 0.4; if (Math.abs(up) > lim) ang -= Math.sign(up) * 0.12 } x += Math.cos(ang); y += Math.sin(ang)
    const nx = -Math.sin(ang), ny = Math.cos(ang), lado = nx < 0 ? 1 : -1; for (let k = -w; k <= w; k += 0.5) { const c = w < 0.8 ? 2 : (k * lado) / w; t.p(x + nx * k, y + ny * k, MA[w < 0.8 ? 3 : c > 0.5 ? 4 : c > 0 ? 3 : c > -0.5 ? 2 : 1]) }
    if (w > 0.9 && u > 0.28 && r() < 0.05 + dividiu * -0.004) { dividiu++; const l = r() < 0.5 ? -1 : 1; galho(t, x, y, ang + l * (0.55 + r() * 0.6), n * (0.42 + r() * 0.3) * (1 - u * 0.35), w * 0.68, r, fundo + 1) } }
  if (w0 > 1.1 && fundo < 5) for (const l of [-1, 1]) galho(t, x, y, ang + l * (0.35 + r() * 0.4), n * 0.55, w * 0.9, r, fundo + 1) }
for (let i = 0; i < 4; i++) { const t = new Tela(192, 208), r = sorte([S + 311, S + 322, S + 337, S + 341][i]), cx = 96, cy = 200
  for (const l of [-1, -0.45, 0.5, 1]) galho(t, cx + l * 6, cy - 9, l < 0 ? Math.PI - 0.5 - (1 + l) * 0.5 : 0.5 + (1 - l) * 0.5, 15, 3, r, 9)
  galho(t, cx, cy - 2, -Math.PI / 2 + (i % 2 ? 0.16 : -0.16), 84, 9.5, r)
  // casca: sulcos que acompanham o tronco; um oco no meio
  for (let y = 110; y < 200; y++) for (let x = 60; x < 132; x++) if (t.tem(x, y) && t.tem(x - 2, y) && t.tem(x + 2, y) && Math.sin(x * 1.5 + Math.sin(y * 0.13 + i) * 3) > 0.72) t.p(x, y, MA[1])
  let ox = cx, n0 = 0, sx = 0; for (let x = 70; x < 122; x++) if (t.tem(x, 158)) { n0++; sx += x } if (n0) ox = Math.round(sx / n0)
  for (let y = -7; y <= 7; y++) for (let x = -4; x <= 4; x++) if ((x / 4) ** 2 + (y / 7) ** 2 < 1) t.p(ox + x, 158 + y, x < -1 && y < 2 ? "#0e0a10" : MA[0])
  t.contorno(MA[0]); pe(t, 74, 120, 203, S + i); salva("tree_" + i, t) }

/** Tufo de capim morto, caido para os lados. */
function capim(t, x, y, k, r) { for (let i = 0; i < 8; i++) { const px = x + (r() - 0.5) * 20 * k, n = (6 + r() * 9) * k, l = (r() - 0.5) * 13, c = r() < 0.5 ? [1, 2, 3] : r() < 0.75 ? [1, 2, 4] : [1, 3, 5], b = y + r() * 4; for (let j = 0; j < n; j++) { const u = j / n; t.p(px + l * u * u, b - j * (1 - 0.25 * u), SECO[c[Math.min(2, u * 3 | 0)]]) } } }
/** Arbusto retorcido e sem vida: galhos grossos que se torcem e se enrolam na ponta, com poucas folhas secas. */
function arbusto(t, x, y, k, r) { const b = new Tela(t.w > 200 ? 76 : t.w, t.w > 200 ? 64 : t.h), ox = t.w > 200 ? Math.round(x) - 38 : 0, oy = t.w > 200 ? Math.round(y) - 56 : 0, bx = x - ox, by = y - oy, n = 6 + (r() * 3 | 0), ordem = [...Array(n).keys()].sort((p, q) => Math.abs(q - n / 2) - Math.abs(p - n / 2))
  for (const i of ordem) { const v = (i + 0.5) / n * 2 - 1, l = v < 0 ? -1 : 1; let a = -Math.PI / 2 + v * 1.25 + (r() - 0.5) * 0.3, px = bx + v * 6, py = by; const c = (30 + r() * 12) * k, f = r() * 6
    for (let j = 0; j < c; j++) { const u = j / c, w = 1.9 * k * (1 - u * 0.75); a += Math.sin(j * 0.33 + f) * 0.19 + l * (u > 0.62 ? 0.42 * (u - 0.4) : 0.008); px += Math.cos(a) * 0.95; py += Math.sin(a) * 0.95; if (py > by) py = by
      for (let q = -w; q <= w; q += 0.5) b.p(px - Math.sin(a) * q, py + Math.cos(a) * q, GA[q * (Math.sin(a) > 0 ? -1 : 1) > w * 0.2 ? 2 : u > 0.7 ? 4 : 3]); if (w > 1 && j % 2) b.p(px - 0.5, py - w * 0.8, GA[4])
      if (j > 6 && r() < 0.1) { let e = a + (r() < 0.5 ? -1 : 1) * 0.9, gx = px, gy = py; for (let h = 0; h < 8 * k; h++) { e += 0.16 * l; gx += Math.cos(e); gy += Math.sin(e); b.p(gx, gy, GA[h > 5 ? 4 : 3]) } } // graveto
      if (u > 0.35 && r() < 0.13) { b.p(px + 2, py - 1, SECO[4]); b.p(px + 3, py - 1, SECO[3]); b.p(px + 3, py, SECO[2]); b.p(px + 2, py, SECO[3]) } } } // folha seca
  b.contorno(GA[0]); for (let j = 0; j < b.h; j++) for (let i = 0; i < b.w; i++) if (b.tem(i, j)) { const q = (j * b.w + i) * 4; t.p(ox + i, oy + j, [b.d[q], b.d[q + 1], b.d[q + 2]]) }
  capim(t, x, y + 2, 1.2 * k, r) }
for (let i = 0; i < 3; i++) { const t = new Tela(64, 56); arbusto(t, 31, 50, 0.95, sorte(S + 500 + i)); salva("bush_" + i, t) }

// ---- ferro: grade, lado da grade, pilar, portao, lampiao
const barra = (t, x, y0, y1, w = 3) => { for (let y = y0; y <= y1; y++) for (let a = 0; a < w; a++) t.p(x + a, y, FE[a === 0 ? 3 : a === w - 1 ? 1 : 2]) }
const lanca = (t, x, y) => t.grade(x - 2, y, "...a...\n..aba..\n..abc..\n.abbcc.\n.abbcc.\n..bcc..\n...c...", { a: FE[4], b: FE[3], c: FE[1] })
const trave = (t, x0, x1, y) => { for (let x = x0; x <= x1; x++) { t.p(x, y, FE[4]); t.p(x, y + 1, FE[2]); t.p(x, y + 2, FE[0]) } }
{ const t = new Tela(64, 64); for (let i = 0; i < 6; i++) { const x = 3 + i * 11 - (i > 3 ? 1 : 0), falta = i === 4; barra(t, x, falta ? 30 : 13, 60); if (!falta) lanca(t, x, 6) } trave(t, 0, 63, 20); trave(t, 0, 63, 50); for (let x = 0; x < 64; x++) if (ruido(x, 1, 6, S) > 0.66) t.p(x, 21, "#7a4a34"); pe(t, 0, 64, 63, S + 9); salva("fence", t) }
{ const t = new Tela(16, 112); for (let i = 0; i < 4; i++) { const y = 50 + i * 12; barra(t, 6, y - 34, y + 12); lanca(t, 6, y - 41) } for (let y = 26; y < 108; y++) { t.p(5, y, FE[2]); t.p(9, y, FE[1]) } t.contorno(FE[0]); salva("fence_side", t) }
const pilarEm = (t, cx, base, alt, l) => { const cor = PE; lavra(t, (x, y) => Math.abs(x - cx) <= l && y >= base - alt && y < base, cor, S + 70, 5)
  for (let y = base - alt + 6, j = 0; y < base; y += 11, j++) for (let x = cx - l + 1; x <= cx + l; x++) { t.p(x, y, cor[1]); if (y + 1 < base) t.p(x, y + 1, cor[4]); if (x === cx - 3 + (j % 2) * 6) for (let k = 1; k < 11 && y + k < base; k++) t.p(x, y + k, cor[1]) }
  lavra(t, (x, y) => Math.abs(x - cx) <= l + 3 && y >= base - alt - 6 && y < base - alt + 1, cor, S + 71, 5); lavra(t, (x, y) => Math.abs(x - cx) <= l + 3 && y >= base - 8 && y < base, cor, S + 72, 5) }
{ const t = new Tela(40, 92); pilarEm(t, 17, 88, 60, 10); lavra(t, (x, y) => Math.hypot(x - 18, y - 15) <= 7, PE, S + 73, 0); musgo(t, S + 74, 0.74); pe(t, 2, 38, 90, S + 75); salva("pillar", t) }
{ // portao: dois pilares, arco de ferro com nome apagado e folhas abertas (vao livre de 64 px do jogo)
  const t = new Tela(208, 176), b = 172; for (const x of [22, 180]) { pilarEm(t, x, b, 108, 14); lavra(t, poli([[x - 9, b - 114], [x, b - 134], [x + 9, b - 114]]), PE, S + 80 + x, 4) }
  const y0 = (x) => 62 - Math.sqrt(Math.max(0, 1 - ((x - 102) / 70) ** 2)) * 44
  for (let x = 36; x < 169; x++) { for (const [d, c] of [[0, 4], [1, 3], [2, 2], [3, 0]]) t.p(x, y0(x) + d, FE[c]); for (const [d, c] of [[17, 3], [18, 2], [19, 0]]) if (y0(x) + d < 74) t.p(x, y0(x) + d, FE[c]) }
  for (let x = 44; x < 162; x += 9) { const a = y0(x); for (let y = a + 3; y < Math.min(73, a + 18); y++) { t.p(x, y, FE[2]); t.p(x + 1, y, FE[1]) } if (x % 2) { t.p(x + 4, a + 9, FE[4]); t.p(x + 5, a + 10, FE[3]); t.p(x + 3, a + 10, FE[3]); t.p(x + 4, a + 11, FE[2]) } }
  for (let y = 0; y < 20; y++) for (let a = 0; a < 3; a++) t.p(101 + a, y, FE[a ? 2 : 4]); for (let x = 95; x < 110; x++) for (let a = 0; a < 3; a++) t.p(x, 6 + a, FE[a ? 2 : 4])
  for (const l of [0, 1]) for (let i = 0; i < 4; i++) { const x = l ? 164 - i * 5 : 38 + i * 5, y = 90 + i * 2; barra(t, x, y, b - 2 + i, 2); t.p(x, y - 1, FE[4]); t.p(x, y - 2, FE[3]) } // folhas abertas, vistas de lado
  for (const [a, c] of [[38, 56], [149, 167]]) for (const y of [102, 150]) for (let x = a; x < c; x++) { t.p(x, y, FE[3]); t.p(x, y + 1, FE[1]) }
  musgo(t, S + 85, 0.76); pe(t, 4, 40, 174, S + 86); pe(t, 164, 202, 174, S + 87); salva("gate", t) }
{ const t = new Tela(32, 84), cx = 15; barra(t, cx - 1, 34, 78, 4); for (let y = 0; y < 6; y++) for (let x = -5 + (5 - y) * 0.6; x <= 5 - (5 - y) * 0.6; x++) t.p(cx + x + 1, 76 + y, FE[x < -1 ? 3 : 1])
  t.grade(cx - 8, 6, "........kk........\n.......k33k.......\n.......k..k.......\n......kkkkkk......\n.....k433221k.....\n...kk43332221kk...\n..k4433332222211k.\n..kkkkkkkkkkkkkkk.\n...ka1bbccbb1ak...\n...ka1bccccb1ak...\n...ka1cddddc1ak...\n...ka1cdeedc1ak...\n...ka1cdeedc1ak...\n...ka1cdeedc1ak...\n...ka1bcddcb1ak...\n...ka1bccccb1ak...\n...ka1bbccbb1ak...\n..kkkkkkkkkkkkkkk.\n..k4333332222211k.\n...kkk43322211kk..\n......k43321k.....\n.......k421k......\n........kkk.......", { k: FE[0], 1: FE[1], 2: FE[2], 3: FE[3], 4: FE[4], a: "#c8863c", b: "#e0963c", c: "#ffc45a", d: "#ffe89a", e: "#fffbe6" }); pe(t, 6, 26, 82, S + 90); salva("lantern", t) }

// ---- cova aberta com monte de terra e pa'
{ const t = new Tela(96, 84), T = ["#1c161c", "#33282c", "#4a3c3c", "#64524c", "#7e6a5e", "#9a8674"]
  for (let y = 14; y < 78; y++) for (let x = 6; x < 58; x++) { const b = ruido(x, y, 7, S + 95) * 5; if (x < 8 + b * 0.5 || x > 55 - b * 0.4 || y < 17 + b * 0.5 || y > 75 - b * 0.5) continue; const borda = x < 13 + b * 0.5 || x > 50 - b * 0.4 || y > 71 - b * 0.5; t.p(x, y, borda ? T[y > 60 || x < 12 ? 4 : 3] : y < 30 ? T[ruido(x * 2, y, 6, S) > 0.5 ? 2 : 1] : y < 34 ? T[1] : "#0e0a12") }
  for (const [cx, cy, rx, ry] of [[76, 66, 18, 24]]) for (let y = cy - ry; y < cy + 10; y++) for (let x = cx - rx; x <= cx + rx; x++) { const v = (cy - y) / ry, m = rx * Math.sqrt(Math.max(0, 1 - Math.max(0, v) ** 1.6)) * (y > cy ? Math.sqrt(Math.max(0, 1 - ((y - cy) / 10) ** 2)) : 1); if (Math.abs(x - cx) > m + ruido(x, y, 4, S) * 2) continue; const n = ruido(x, y, 5, S + 96) - (x - cx) / rx * 0.35 + v * 0.3; t.p(x, y, T[n < 0.25 ? 1 : n < 0.5 ? 2 : n < 0.8 ? 3 : n < 1 ? 4 : 5]) }
  t.contorno(T[0]); for (let i = 0; i < 40; i++) { const x = 70 + i * 0.32, y = 50 - i; t.p(x, y, "#8e6e48"); t.p(x + 1, y, "#5c4430"); t.p(x - 1, y, "#2c2024"); t.p(x + 2, y, "#2c2024") } for (let x = 78; x < 88; x++) { t.p(x, 10, "#8e6e48"); t.p(x, 11, "#5c4430"); t.p(x, 12, "#2c2024") }
  pe(t, 4, 60, 80, S + 97); salva("grave_open", t) }

/** Predio de pedra: fachada com fiadas, colunas, frontao, porta. */
function tumulo({ w, h, meia, alto, porta, colunas, brilho, s, cruz }) { const t = new Tela(w, h), cx = w / 2 - 4, b = h - 8, cor = PE, y1 = b - alto
  const fiadas = (x0, x1, a, c, k) => { for (let y = a, j = 0; y < c; y += k, j++) for (let x = x0; x <= x1; x++) if (t.tem(x, y)) { t.p(x, y, cor[1]); if (acaso(x >> 1, j, s) < 0.8) t.p(x, y + 1, cor[4]); if ((x + (j & 1) * k) % (k * 2) === 0) for (let q = 1; q < k && y + q < c; q++) { t.p(x, y + q, cor[1]); if (acaso(x, y + q, s) < 0.6) t.p(x + 1, y + q, cor[4]) } } }
  lavra(t, (x, y) => Math.abs(x - cx) <= meia && y >= y1 && y < b, cor, s, 9); fiadas(cx - meia + 1, cx + meia - 1, y1 + 10, b, 12)
  // blocos soltos mais claros ou mais escuros
  for (let y = y1 + 11, j = 0; y < b - 12; y += 12, j++) for (let x = cx - meia; x < cx + meia; x += 24) { const q = acaso(x, j, s + 3), o = (24 - (x + (j & 1) * 12) % 24) % 24; if (q < 0.28) for (let v = 2; v < 11; v++) for (let u = 2; u < 23; u++) { const X = x + o + u, Y = y + v; if (X < cx + meia - 2 && t.tem(X, Y)) { const i = (Y * w + X) * 4, f = q < 0.14 ? 0.8 : 1.12; for (let c = 0; c < 3; c++) t.d[i + c] = Math.min(255, t.d[i + c] * f) } } }
  // porta
  const [pw, ph] = porta, arco = (m) => (x, y) => y < b - 6 && Math.abs(x - cx) <= m && (y >= b - ph || Math.hypot(x - cx, y - (b - ph)) <= m)
  lavra(t, arco(pw + 7), PM, s + 5, 0); const vao = arco(pw)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (vao(x, y)) { const v = (b - y) / (ph + pw), u = Math.abs(x - cx) / pw, n = ruido(x, y, 7, s + 6) * 0.25; const k = 1 - v * 0.75 - u * 0.35 + n; t.p(x, y, !brilho ? (k > 0.8 ? "#1c1a28" : "#0e0c16") : k > 0.95 ? "#c2fbf4" : k > 0.72 ? "#5fd4dc" : k > 0.48 ? "#2b8fb0" : k > 0.25 ? "#1d4a66" : "#122438") }
  for (let x = cx - pw; x <= cx + pw; x += 8) { for (let y = b - ph - pw; y < b - 6; y++) if (vao(x, y)) { t.p(x, y, FE[3]); t.p(x + 1, y, FE[1]); t.p(x + 2, y, FE[0]) } } for (const q of [0.3, 0.75]) for (let x = cx - pw; x <= cx + pw; x++) { const y = b - 6 - ph * q | 0; t.p(x, y, FE[3]); t.p(x, y + 1, FE[1]); t.p(x, y + 2, FE[0]) }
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
salva("crypt", tumulo({ w: 312, h: 276, meia: 132, alto: 128, porta: [22, 58], colunas: [-110, -52, 52, 110], brilho: true, s: S + 600, cruz: true }))
salva("mausoleum", tumulo({ w: 140, h: 148, meia: 52, alto: 76, porta: [13, 34], colunas: [-42, 42], brilho: false, s: S + 700, cruz: true }))

// ---- anjo que chora, no meio da praca
{ const t = new Tela(140, 176), cx = 66, b = 170, c = PE
  lavra(t, (x, y) => Math.abs(x - cx) <= 38 && y >= b - 14 && y < b, PM, S + 800, 7); lavra(t, (x, y) => Math.abs(x - cx) <= 29 && y >= b - 44 && y < b - 12, PM, S + 801, 7); lavra(t, (x, y) => Math.abs(x - cx) <= 33 && y >= b - 50 && y < b - 43, PM, S + 802, 7)
  for (let l = 0; l < 3; l++) for (let x = -18 + l * 3; x <= 18 - l * 4; x++) if (acaso(x >> 1, l, S) < 0.8) { t.p(cx + x, b - 36 + l * 6, PM[1]); t.p(cx + x, b - 35 + l * 6, PM[5]) }
  for (const l of [-1, 1]) for (let i = 7; i >= 0; i--) { const a0 = 1.9 - i * 0.2, L = 34 + i * 4.2, x0 = cx + l * 6, y0 = 58, ex = x0 + l * Math.sin(a0) * L * 0.86, ey = y0 + 6 - Math.cos(a0) * L * 0.95 + 14; const m = Math.hypot(ex - x0, ey - y0) // asas: penas da mais alta para a mais baixa
    lavra(t, (x, y) => { const u = ((x - x0) * (ex - x0) + (y - y0) * (ey - y0)) / m / m, d = Math.abs((x - x0) * (ey - y0) - (y - y0) * (ex - x0)) / m; return u >= 0 && u <= 1 && d <= 5.5 * Math.sqrt(Math.max(0, 1 - u ** 4)) }, c, S + 810 + i, 0) }
  lavra(t, (x, y) => { const v = (y - 52) / 70; return v >= 0 && y < b - 48 && Math.abs(x - cx - Math.sin(v * 2) * 2) <= 10 + v * v * 14 }, c, S + 820, 4)
  for (let i = -3; i <= 3; i++) for (let y = 78; y < b - 50; y++) { const v = (y - 52) / 70, x = cx + i * (2.6 + v * v * 4) + Math.sin(y * 0.12 + i) * 1.2; t.p(x, y, c[1]); t.p(x - 1, y, c[5]) }
  lavra(t, (x, y) => Math.hypot((x - cx) / 1, (y - 41) / 1.15) <= 11 , c, S + 821, 3) // capuz
  for (let y = 36; y < 52; y++) for (let x = cx - 6; x <= cx + 6; x++) if (Math.hypot(x - cx, (y - 44) / 1.2) < 6.4) t.p(x, y, c[y < 40 ? 0 : 1])
  for (const l of [-1, 1]) lavra(t, (x, y) => { const u = (y - 46) / 24, X = cx + l * (13 - (1 - u) * 9); return u >= 0 && u <= 1 && Math.abs(x - X) <= 4 }, c, S + 822 + l, 0) // bracos que cobrem o rosto
  lavra(t, (x, y) => Math.hypot((x - cx) / 1.3, y - 47) <= 5, c, S + 825, 0); for (let k = -1; k <= 1; k++) for (let y = 44; y < 51; y++) t.p(cx + k * 3, y, c[2])
  for (const l of [-3, 3]) for (let y = 53; y < 74; y++) if (acaso(l, y, S) < 0.85) t.p(cx + l, y, "#23222e") // lagrimas escuras
  rachadura(t, cx + 18, b - 46, 30, S + 830, c); musgo(t, S + 831, 0.76); pe(t, 18, 116, 173, S + 832); salva("angel", t) }

// ================================================================= chao
const g = new Tela(W, H), rg = sorte(S + 900), TE = ["#3c363e", "#4c454b", "#5a5254", "#69605e", "#7a7069"], GR = ["#454840", "#555849", "#666753", "#79775d"], LA = ["#33323e", "#54545f", "#6e6e78", "#858690", "#9fa0a4"]
const gramado = (x, y) => ruido(x, y * 1.2, 130, S + 901) * 0.6 + ruido(x, y, 40, S + 902) * 0.28 + ruido(x, y, 9, S + 903) * 0.12
const cam = new Float32Array(W * H); for (let y = 0; y < H; y += 2) for (let x = 0; x < W; x += 2) { const v = caminho(x / 2, y / 2); cam[y * W + x] = cam[y * W + x + 1] = cam[(y + 1) * W + x] = cam[(y + 1) * W + x + 1] = v }
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const m = gramado(x, y) + Math.min(0, cam[y * W + x] - 7) * 0.05, n = ruido(x, y * 1.6, 34, S + 904) * 0.6 + ruido(x, y * 1.4, 8, S + 905) * 0.4
  if (m > 0.47) g.p(x, y, m < 0.482 ? GR[0] : GR[n < 0.4 ? 1 : n < 0.68 ? 2 : 3]); else g.p(x, y, m > 0.455 ? TE[0] : TE[n < 0.34 ? 1 : n < 0.6 ? 2 : n < 0.74 ? 3 : 4]) }
// tufos secos do gramado, folhas caidas, pedrinhas e ossos
for (let y = 6; y < H; y += 9) for (let x = 3; x < W - 8; x += 11) { const a = x + (rg() * 10 | 0), b = y + (rg() * 8 | 0), q = rg(), m = gramado(a, b); if (b >= H || a >= W || cam[b * W + a] < 2) continue
  if (m > 0.5 && q < 0.42) { for (let k = 0; k < 3 + rg() * 3; k++) { const n = 4 + rg() * 6, l = (k - 2) * 2; for (let j = 0; j < n; j++) g.p(a + k * 2 + l * (j / n) ** 2, b - j, j < 1 ? GR[0] : j < n * 0.6 ? SECO[2] : SECO[3]) } }
  else if (m < 0.45 && q < 0.05) g.grade(a, b, ".ab.\nabbc\nkccc", { a: "#a9a6a4", b: "#83808a", c: "#5c5966", k: TE[0] })
  else if (q > 0.965) g.grade(a, b, ".a..\nabb.\n.bbc\n..c.", { a: "#a0744c", b: "#7c5640", c: "#54403a" })
  else if (q > 0.9635) g.grade(a, b, "aa.....aa\nabbbbbbbb\n.bccccccb\nbb.....bb", { a: "#e6dfcc", b: "#c2b9a6", c: "#7e766e" }) }
// lajes gastas: celulas de pedra com junta de terra (camada propria: o passo soa como pedra)
const laje = new Tela(W, H)
{ const FX = 19, FY = 14, sem = (i, j) => [(i + 0.5 + (j & 1) * 0.5) * FX + (acaso(i, j, S + 910) - 0.5) * 7, (j + 0.5) * FY + (acaso(i, j, S + 911) - 0.5) * 5]
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const d = cam[y * W + x]; if (d > 5) continue; const J = Math.floor(y / FY), I = Math.floor(x / FX); let a = 1e9, b2 = 1e9, k, u, v; for (let j = J - 1; j <= J + 1; j++) for (let i = I - 2; i <= I + 1; i++) { const [p, q] = sem(i, j), e = Math.max(Math.abs(x - p) / FX, Math.abs(y - q) / FY) + Math.hypot((x - p) / FX, (y - q) / FY) * 0.4; if (e < a) { b2 = a; a = e; k = [i, j]; u = p; v = q } else if (e < b2) b2 = e }
    const cd = caminho(u / 2, v / 2), q = acaso(k[0], k[1], S + 912); if (cd > 0 || q < 0.07 + Math.max(0, cd + 9) * 0.045) { if (d < 0) g.p(x, y, TE[ruido(x, y, 6, S + 913) > 0.5 ? 2 : 1]); continue }
    if (b2 - a < 0.13) { laje.p(x, y, LA[0]); continue } const tom = q > 0.75 ? 3 : q > 0.35 ? 2 : 1, n = ruido(x, y, 7, S + 914); let c = tom + (n > 0.7 ? 1 : n < 0.25 ? -1 : 0); if (b2 - a < 0.24) c = y < v ? tom + 1 : tom - 1; laje.p(x, y, LA[Math.max(1, Math.min(4, c))]); if (ruido(x, y, 10, S + 915) > 0.77) laje.p(x, y, MUSGO[n * 3 | 0]) } }
// raizes que rasgam o chao perto das arvores e sombra dos objetos
const escuro = (x, y, f) => { if (!g.dentro(x, y)) return; const i = ((y | 0) * W + (x | 0)) * 4; for (let c = 0; c < 3; c++) { g.d[i + c] *= f; laje.d[i + c] *= f } }
for (const it of itens) { const X = it.x * 2, Y = it.y * 2, rx = it.art.startsWith("tree") ? 44 : it.art === "crypt" ? 156 : it.art === "mausoleum" ? 64 : it.art === "angel" ? 48 : it.art.startsWith("tomb") ? 20 : it.art === "gate" ? 0 : it.art.startsWith("fence") ? 0 : 14, ry = rx > 100 ? 26 : rx * 0.36
  for (let y = -ry; y <= ry; y++) for (let x = -rx; x <= rx; x++) { const d = (x / rx) ** 2 + (y / ry) ** 2; if (d < 1) escuro(X + x + 5, Y + y - 1, d < 0.55 ? 0.62 : 0.8) }
  if (it.art.startsWith("tree")) for (let k = 0; k < 5; k++) { let a = k * 1.3 + rg() * 0.8, x = X, y = Y; for (let j = 0; j < 34 + rg() * 26; j++) { a += (rg() - 0.5) * 0.4; x += Math.cos(a); y += Math.sin(a) * 0.55; if (j > 9 && cam[(y | 0) * W + (x | 0)] > 0) { g.p(x, y, MA[j < 28 ? 3 : 2]); g.p(x, y + 1, MA[1]) } } }
  if (it.art.startsWith("tomb") && it.art !== "tomb_8") for (let y = 3; y < 34; y++) for (let x = -15; x <= 15; x++) if (Math.hypot(x / 15, Math.max(0, y - 20) / 14) < 1) { const n = ruido(X + x, Y + y, 6, S + 920), e = Math.abs(x) > 12 || y > 31; g.p(X + x, Y + y, e ? TE[0] : TE[n < 0.4 ? 2 : n < 0.7 ? 3 : 4]) } } // terra da cova
// mata de fora: o chao afunda no escuro
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const X = x / 2, Y = y / 2, f = Math.max(CERCA.l - X, X - CERCA.r, CERCA.t - Y, Math.min(Y - CERCA.b, (Math.abs(X - 512) - 30) * 0.8)); if (f > 0) escuro(x, y, 1 - Math.min(0.62, Math.floor(f / 9 + ruido(x, y, 8, S + 930)) * 0.12)) }
salva("ground", g); salva("paving", laje)

// ---- moitas de encontro: arbustos retorcidos em cima de capim morto
const m = new Tela(W, H), rm = sorte(S + 950)
const beira = (x, y) => { let d = 40; for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1], [0.7, 0.7], [-0.7, 0.7], [0.7, -0.7], [-0.7, -0.7]]) for (let k = 2; k < d; k += 3) if (!dentroCel((x + i * k) / 2, (y + j * k) / 2)) { d = k; break } return d }
for (const [cx, cy] of celulas) for (let y = cy * 32; y < cy * 32 + 32; y++) for (let x = cx * 32; x < cx * 32 + 32; x++) if (beira(x, y) > 3 + ruido(x, y, 13, S + 951) * 24) m.p(x, y, ruido(x, y, 7, S + 952) > 0.55 ? "#665b4c" : "#544a45")
// capim em toda a moita; um arbusto a cada celula e meia, os da frente cobrem os de tras
const pes = []; for (const [cx, cy] of celulas) { for (let k = 0; k < 5; k++) pes.push([cx * 32 + rm() * 32, cy * 32 + 6 + rm() * 26, 0.8 + rm() * 0.45, 0]); if (rm() < 0.66) pes.push([cx * 32 + 8 + rm() * 16, cy * 32 + 18 + rm() * 12, 0.72 + rm() * 0.36, 1]) }
for (const [x, y, k, tipo] of pes.sort((a, b) => a[1] - b[1])) (tipo ? arbusto : capim)(m, x, y, k, rm)
salva("dead_grass", m)

// ---- desenho da nevoa: ruido de 256x256 que se repete, em tons de cinza
{ const N = 256, t = new Tela(N, N), v = (x, y, p, s) => { const c = N / p, X = x / c, Y = y / c, i = Math.floor(X), j = Math.floor(Y), f = X - i, h = Y - j, u = f * f * (3 - 2 * f), w = h * h * (3 - 2 * h), a = (q, z) => acaso(((q % p) + p) % p, ((z % p) + p) % p, s); return (a(i, j) * (1 - u) + a(i + 1, j) * u) * (1 - w) + (a(i, j + 1) * (1 - u) + a(i + 1, j + 1) * u) * w }
  for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const n = v(x, y, 4, 1) * 0.5 + v(x, y, 8, 2) * 0.28 + v(x, y, 16, 3) * 0.15 + v(x, y, 32, 4) * 0.07, c = Math.round(Math.max(0, Math.min(1, (n - 0.2) / 0.6)) * 255); t.p(x, y, [c, c, c]) } salva("fog", t) }

console.log("celulas", celulas.length, "lapides", nt, "itens", itens.length)
if (process.argv[3]) { // previa do mapa inteiro, ainda sem noite nem nevoa
  const { abre } = await import("./tela.mjs"), v = new Tela(W, H); g.d.copy(v.d); v.cola(laje, 0, 0); v.cola(m, 0, 0); const c = {}
  for (const i of [...itens].sort((a, b) => a.y - b.y)) { const o = c[i.art] ??= abre(PARA + i.art + ".png"); for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) { const q = (y * o.w + (i.flip ? o.w - 1 - x : x)) * 4; if (o.d[q + 3]) v.p(i.x * 2 - (o.w >> 1) + x, i.y * 2 - o.h + 4 + y, [o.d[q], o.d[q + 1], o.d[q + 2]]) } }
  v.salva(process.argv[3]) }
