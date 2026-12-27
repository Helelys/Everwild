// Cenarios de batalha em pixel fino (1280x720, 2 px de arte por pixel da tela).
// node battle.mjs <raiz do projeto> [estilo...]. Junta a arte pronta das regioes (rodar depois dos outros) com pecas grandes proprias.
// Saida em art/battle/: <estilo>.png e, onde ha' agua ou lava, <estilo>_<quadro>.png com a faixa que se mexe.
import { mkdirSync, readFileSync } from "node:fs"
import { Tela, abre, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
import { PEDRA, bloco } from "./rocks.mjs"
const R = process.argv[2], PARA = R + "/art/battle/", F = R + "/art/farm/", W = 1280, H = 720, S = 20270201, QUAIS = process.argv.slice(3)
mkdirSync(PARA, { recursive: true })
// pes das criaturas (BattleField.ENEMY_SPOT / PLAYER_SPOT + FEET_OFFSET, dobrados)
const PES = [[808, 346], [476, 478]]
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16), pont = (x, y) => B4[(y & 3) * 4 + (x & 3)]
const cache = {}, img = (p) => cache[p] ??= abre(p)
/** Mistura a cor `c` (r, g, b) no ponto, com peso `a`. */
const pinta = (t, x, y, c, a) => { if (!t.dentro(x, y) || a <= 0) return; const i = (y * t.w + x) * 4; for (let k = 0; k < 3; k++) t.d[i + k] += (c[k] - t.d[i + k]) * a; t.d[i + 3] = 255 }
/** Cola com transparencia; `tom` = [cor, peso] escurece o que esta' longe. */
function poe(t, o, x0, y0, tom) { const c = tom && h2(tom[0]); x0 = Math.round(x0); y0 = Math.round(y0); for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) { const i = (y * o.w + x) * 4, a = o.d[i + 3] / 255; if (!a) continue; let v = [o.d[i], o.d[i + 1], o.d[i + 2]]; if (tom) v = v.map((q, k) => q + (c[k] - q) * tom[1]); pinta(t, x0 + x, y0 + y, v, a) } }
/** Poe um objeto pelo pe' (centro da base). */
const pe = (t, arq, x, y, tom) => { const o = typeof arq === "string" ? img(arq) : arq; poe(t, o, x - o.w / 2, y - o.h + 4, tom) }
/** Sombra oval no chao, em dois degraus. */
const sombra = (t, cx, cy, rx, ry, cor = "#0b1a16", a = 0.34) => { const c = h2(cor); for (let y = -ry; y <= ry; y++) for (let x = -rx; x <= rx; x++) { const d = (x / rx) ** 2 + (y / ry) ** 2; if (d < 1) pinta(t, Math.round(cx + x), Math.round(cy + y), c, d < 0.6 ? a : a * 0.5) } }
/** Escurece as bordas em degraus pontilhados: o olho fica no meio. */
const borda = (t, cor, forca, rx = 760, ry = 430) => { const c = h2(cor); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const d = Math.hypot((x - 640) / rx, (y - 400) / ry), k = Math.floor(Math.max(0, d - 0.55) * 9 + pont(x, y)); if (k > 0) pinta(t, x, y, c, Math.min(5, k) * forca) } }
/** Distancia (0..) ate' o lugar da luta: uma faixa larga que passa pelos dois pes. */
const luta = (x, y) => { const [[ax, ay], [bx, by]] = PES, u = Math.max(-0.05, Math.min(1.05, ((x - bx) * (ax - bx) + (y - by) * (ay - by) * 3) / ((ax - bx) ** 2 + (ay - by) ** 2 * 3))); return Math.hypot((x - bx - (ax - bx) * u) / 150, (y - by - (ay - by) * u) / 62) }
const quer = (n) => !QUAIS.length || QUAIS.includes(n)

/** Arvore gigante: tronco grosso com raizes e copa de folhas maiores. */
function gigante({ w = 440, h = 470, copa, cor, s, tronco = ["#241620", "#3f2a22", "#5a3d2a", "#775336", "#966f48"], tw = 27 }) {
  const t = new Tela(w, h), cx = w / 2, r = sorte(s), y0 = h * 0.45, y1 = h - 14
  for (let y = y0 | 0; y <= h - 3; y++) { const v = (y - y0) / (y1 - y0), q = Math.max(0, v - 0.68) / 0.32, m = tw + q * q * 40 + (1 - v) * 5, bal = Math.sin(v * 3.1) * 5
    for (let x = Math.ceil(cx + bal - m); x <= cx + bal + m; x++) { const u = (x - cx - bal) / m, dedo = Math.sin(u * 8.4 + 0.6); if (q > 0.45 && dedo < (q - 0.45) * 2.4 - 0.55) continue
      const fib = Math.sin(x * 0.85 + Math.sin(y * 0.07) * 2.6 + ruido(x, y, 14, s) * 4), no = ruido(x, y * 0.35, 7, s + 1); let k = u < -0.62 ? 3 : u < -0.25 ? 3 : u < 0.28 ? 2 : u < 0.66 ? 1 : 1; if (fib > 0.72) k++; else if (fib < -0.6) k--; if (no > 0.74) k--; if (y < y0 + 60) k--; t.p(x, y, tronco[Math.max(0, Math.min(4, k))]) } }
  // musgo do lado da sombra
  for (let y = y1 - 90 | 0; y < h - 3; y++) for (let x = 0; x < w; x++) if (t.tem(x, y) && ruido(x, y, 11, s + 4) > 0.62 && x < cx - 4) t.p(x, y, ["#2f5a34", "#41763c", "#5c9446"][(ruido(x, y, 4, s + 5) * 3) | 0])
  t.contorno(tronco[0])
  const cp = folhagem({ W: w, H: h, CX: cx, s, cor, r, copa, passo: [34, 20], raio: [20, 8], inicio: 20, folha: 1.55 })
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (t.tem(x, y) && !cp.tem(x, y)) for (let k = 1; k < 16; k++) if (cp.tem(x, y - k)) { t.p(x, y, tronco[k < 9 ? 0 : 1]); break }
  t.cola(cp, 0, 0); return t }
/** Moita grande. */
const moita = (w, h, cor, s) => folhagem({ W: w, H: h, CX: w / 2, s, cor, r: sorte(s), copa: [[w * 0.3, h * 0.62, h * 0.33], [w * 0.52, h * 0.46, h * 0.4], [w * 0.74, h * 0.64, h * 0.31]], passo: [22, 13], raio: [13, 5], inicio: 12, folha: 1.2 })
const pedrona = (w, h, cor, s) => { const q = new Tela(w + 8, h + 8), r = sorte(s); for (const [x, y, a, b] of [[0.34, 0.74, 0.5, 0.7], [0.7, 0.8, 0.46, 0.56], [0.5, 1, 0.56, 0.62], [0.2, 1, 0.3, 0.32], [0.86, 1, 0.26, 0.3]]) bloco(q, [4 + w * x | 0, 4 + h * y | 0, w * a | 0, h * b | 0], cor, (r() * 9999) | 0); q.contorno(cor[0]); return q }
/** Tufo de capim alto. */
const tufo = (t, x, y, n, alt, cor, s) => { const r = sorte(s); for (let k = 0; k < n; k++) { const x0 = x + (k - n / 2) * 2.6, h = alt * (0.6 + r() * 0.5), l = (k - n / 2) * 1.1 + (r() - 0.5) * 5; for (let j = 0; j < h; j++) { const u = j / h, c = cor[u < 0.25 ? 0 : u < 0.55 ? 1 : u < 0.85 ? 2 : 3]; t.p(x0 + l * u * u, y - j, c); if (u < 0.65) t.p(x0 + 1 + l * u * u, y - j, cor[0]) } } }

function salva(n, t) { t.salva(PARA + n + ".png"); console.log(n) }

// ================================================================= FLORESTA
if (quer("forest")) { const t = new Tela(W, H), g = R + "/art/forest/"
  poe(t, img(g + "dirt.png").recorte(0, 1500, W, H), 0, 0); poe(t, img(g + "grass.png").recorte(0, 1500, W, H), 0, 0)
  // clareira: grama clara, e terra batida onde se luta
  const TE = ["#4d3a28", "#6b5136", "#836544", "#9a7a54", "#b19268"], LZ = h2("#a6d468")
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const d = Math.hypot((x - 650) / 470, (y - 410) / 200) + (ruido(x, y, 46, S) - 0.5) * 0.4, k = Math.floor((1 - d) * 5 + pont(x, y)); if (k > 0) pinta(t, x, y, LZ, Math.min(4, k) * 0.055)
    const a = luta(x, y) + (ruido(x, y, 30, S + 1) - 0.5) * 0.9 + (ruido(x, y, 7, S + 2) - 0.5) * 0.4; if (a < 0.92) { const n = ruido(x, y * 2, 15, S + 3) * 0.7 + ruido(x, y, 4, S + 4) * 0.3; t.p(x, y, TE[a > 0.84 ? 0 : a > 0.76 ? 1 : n < 0.36 ? 1 : n < 0.6 ? 2 : 3]) } }
  const r = sorte(S + 5), CAP = ["#1f4a2e", "#2f6a38", "#4a9046", "#8cc864"]
  for (let i = 0; i < 240; i++) { const x = r() * W | 0, y = 190 + r() * 520 | 0, a = luta(x, y); if (a < 0.8) continue; tufo(t, x, y, 4 + r() * 4 | 0, a < 1.3 ? 9 : 14, CAP, i) }
  for (let i = 0; i < 90; i++) { const x = 60 + r() * 1160 | 0, y = 210 + r() * 480 | 0; if (luta(x, y) < 1) continue; const c = [["#f8b8cc", "#d4708e"], ["#ffe27a", "#d99a3c"], ["#e4ecff", "#8fa4dc"]][r() * 3 | 0]; t.grade(x, y, ".a.\naya\n.a.\n.g.\n.g.", { a: c[0], y: c[1], g: "#2f6a38" }) }
  // mata do fundo: tres filas, as de tras mais escuras e azuladas
  const AR = ["summer_oak", "summer_oak_b", "spring_birch", "summer_oak"]
  for (const [y, n, tom, e] of [[92, 15, 0.6, 1], [132, 13, 0.38, 2], [178, 9, 0.16, 3]]) for (let i = 0; i <= n; i++) { const x = (i + (e & 1) * 0.5) * W / n + (r() - 0.5) * 34, v = y + r() * 16; pe(t, r() < 0.55 ? F + `props/pine${r() < 0.5 ? "" : "_b"}.png` : F + `trees/${AR[r() * 4 | 0]}.png`, x, v, ["#12323a", tom]) }
  const VM = ["#0e2a20", "#17422c", "#235c36", "#357a40", "#55a04e", "#8cc864"], VE = ["#0c2624", "#14403a", "#1f5a48", "#2f7856", "#4c9c66", "#84c888"]
  const larga = (w) => [[0.5, 0.2, 0.17], [0.3, 0.26, 0.17], [0.7, 0.26, 0.17], [0.2, 0.42, 0.14], [0.8, 0.42, 0.14], [0.5, 0.36, 0.22], [0.34, 0.5, 0.15], [0.66, 0.5, 0.15], [0.5, 0.52, 0.14]].map((b) => b.map((v) => v * w))
  sombra(t, 108, 396, 190, 34); pe(t, gigante({ copa: larga(440), cor: VM, s: S + 9 }), 96, 404)
  sombra(t, 1196, 356, 180, 32); pe(t, gigante({ copa: larga(440).map(([x, y, q]) => [440 - x, y, q]), cor: VE, s: S + 10 }), 1192, 362)
  for (const [x, y, w, h, c, s] of [[262, 372, 96, 66, VM, 1], [318, 250, 84, 58, VE, 2], [1010, 262, 92, 62, VM, 3], [1078, 424, 104, 70, VM, 4], [30, 520, 120, 84, VE, 5], [1240, 480, 116, 80, VE, 6], [640, 208, 80, 54, VM, 7]]) { sombra(t, x + 4, y - 4, w * 0.5, 9); pe(t, moita(w, h, c, S + 20 + s), x, y) }
  for (const [x, y, w, h, s] of [[930, 470, 74, 50, 1], [232, 540, 58, 40, 2], [566, 222, 46, 32, 3]]) { sombra(t, x + 5, y - 3, w * 0.6, 8); pe(t, pedrona(w, h, PEDRA.cinza, S + 30 + s), x, y) }
  // tronco caido com cogumelos
  { const c = ["#2c1c1c", "#4a3226", "#664632", "#845e42", "#a88058"]; sombra(t, 706, 628, 92, 14); for (let x = 0; x < 150; x++) { const y0 = 598 - x * 0.08; for (let y = 0; y < 34; y++) { const u = y / 34, fib = Math.sin(y * 1.1 + Math.sin(x * 0.07) * 1.4); let k = u < 0.12 ? 4 : u < 0.4 ? 3 : u < 0.72 ? 2 : 1; if (fib > 0.75 && k > 1) k--; if (y === 0 || y === 33) k = 0; const m = ruido(x, y, 12, S + 41); t.p(630 + x, y0 + y, u < 0.42 && k && m > 0.52 ? ["#2f6a38", "#4a9046", "#76b858"][(ruido(x, y, 3, S + 42) * 3) | 0] : c[k]) } }
    for (let y = -17; y <= 17; y++) for (let x = -9; x <= 9; x++) { const d = Math.hypot(x / 9, y / 17); if (d < 1) t.p(782 + x, 603 + y, d > 0.88 ? c[0] : Math.sin(d * 17) > 0.3 ? "#b98f62" : "#d8b483") }
    for (const [x, y] of [[668, 590], [684, 586], [676, 598], [742, 584]]) t.grade(x - 5, y - 7, "...rrrr...\n.rrwrrrrr.\nrrrrrrwrrd\ndrrwrrrrdd\n...cccs...\n...cccs...\n...cccs...", { r: "#d8513f", d: "#9c3036", w: "#fbe9d2", c: "#f0dcbc", s: "#c0a284" }) }
  for (let i = 0; i < 26; i++) { const x = r() * W, y = 700 + r() * 20; tufo(t, x, y, 7, 26, ["#123826", "#1d4f30", "#2f6a38", "#4a9046"], 500 + i) }
  // raios de sol entre as copas
  const SOL = h2("#fff2a8"); for (const [x0, l, a] of [[400, 46, 0.1], [500, 26, 0.08], [860, 60, 0.1], [980, 24, 0.07]]) for (let y = 60; y < 520; y++) for (let x = 0; x < l + y * 0.12; x++) { const X = Math.round(x0 - y * 0.42 + x + 120), q = (1 - (y - 60) / 460) * 3 + pont(X, y) * 0.99, k = Math.floor(q); if (k > 0) pinta(t, X, y, SOL, a * k / 3) }
  borda(t, "#0a2222", 0.075); salva("forest", t) }

// ================================================================= PRAIA
if (quer("beach")) { const areia = img(F + "beach/sand.png"), X0 = 420, MAR = 236
  const base = new Tela(W, H)
  // areia sem pocas: faixas limpas do alto da praia, costuradas em zigue-zague; no fundo, a beira molhada (de ponta-cabeca)
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const q = y + (ruido(x, y, 40, S + 50) - 0.5) * 42, b = Math.floor((q + 200) / 118), sy = Math.max(28, Math.min(188, 49 + (y + 200 - b * 118))), sx = x + b * 397 % 900, u = y - (MAR - 40) < 112 ? 783 - Math.max(0, y - (MAR - 40)) : -1, i = ((u >= 0 && u > 700 + ruido(x, 7, 30, S + 51) * 16 ? u * 2240 + x + X0 : sy * 2240 + sx)) * 4; base.p(x, y, areia.d[i + 3] ? [areia.d[i], areia.d[i + 1], areia.d[i + 2]] : "#cfae7d") }
  // marcas da luta na areia
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const a = luta(x, y) + (ruido(x, y, 26, S + 52) - 0.5) * 0.8; if (a < 0.9) { const n = ruido(x, y * 3, 13, S + 53); pinta(base, x, y, h2(n > 0.62 ? "#f4e2b4" : "#b98f62"), a > 0.8 ? 0.16 : n > 0.62 ? 0.3 : n < 0.4 ? 0.26 : 0.1) } }
  const r = sorte(S + 54), objetos = (t) => {
    const q = sorte(S + 55)
    // duna com capim no canto, coqueiros, pedras, tronco, barco
    const CD = ["#4c6a34", "#6f8c42", "#98ae56", "#ccd484"]
    for (const [x, y, n] of [[60, 420, 9], [120, 500, 10], [30, 560, 12], [1190, 420, 10], [1250, 500, 12], [1130, 300, 8], [210, 330, 8], [910, 640, 9], [700, 690, 10], [560, 640, 7]]) { for (let k = 0; k < 4; k++) tufo(t, x + q() * 60 - 30, y + q() * 14, n, 24, CD, x + k) }
    sombra(t, 262, 262, 66, 14, "#6b4a30"); { const b = img(F + "beach/boat.png"), o = new Tela(b.h, b.w); for (let y = 0; y < b.h; y++) for (let x = 0; x < b.w; x++) { const i = (y * b.w + x) * 4; if (b.d[i + 3]) o.p(b.h - 1 - y, x, [b.d[i], b.d[i + 1], b.d[i + 2]]) } poe(t, o, 214, 208) }
    for (const [x, y, w, h, s] of [[1066, 262, 92, 62, 1], [1140, 250, 60, 42, 2], [104, 268, 80, 52, 3], [1010, 500, 54, 34, 4]]) { sombra(t, x + 6, y - 3, w * 0.62, 9, "#6b4a30"); pe(t, pedrona(w, h, PEDRA.areia, S + 60 + s), x, y) }
    for (const [x, y, k] of [[1206, 366, 0], [1120, 400, 5], [70, 380, 2], [156, 440, 6], [1262, 470, 3]]) { sombra(t, x + 34, y - 6, 60, 13, "#6b4a30", 0.3); pe(t, F + `beach/palm_${k}.png`, x, y) }
    // conchas, estrelas e cocos
    const CO = [["#fff0e0", "#d8a48e", "#8d5f5c"], ["#f6d2d0", "#c98898", "#744a5e"], ["#f4f0e4", "#b8b49c", "#77705e"]]
    for (let i = 0; i < 60; i++) { const x = 40 + q() * 1200 | 0, y = 290 + q() * 400 | 0, c = CO[q() * 3 | 0]; if (luta(x, y) < 1.05) { q(); continue } if (q() < 0.72) t.grade(x, y, "..aabb..\n.aabaabc\naabaabac\nabaabaac\n.abbbbc.\n..kkkk..", { a: c[0], b: c[1], c: c[2], k: "#a5824f" }); else t.grade(x, y, "....k....\n...kak...\nkkkkabkkk\nkaaabbbck\n.kaabbck.\n.kabbbck.\n.kabkkbck\nkabk..kck\nkkk....kk", { k: "#8a3a36", a: "#ffb487", b: "#ec7f5e", c: "#b8504a" }) }
    for (const [x, y] of [[352, 604], [372, 612], [1052, 410]]) { sombra(t, x + 3, y + 7, 13, 4, "#6b4a30"); for (let j = -9; j <= 9; j++) for (let i = -10; i <= 10; i++) { const d = Math.hypot(i / 10, j / 9); if (d < 1) t.p(x + i, y + j, d > 0.86 ? "#2e1b14" : i + j < -7 ? "#b07a4a" : i + j < 4 ? "#85522f" : "#5c3522") } } }
  for (let f = 7; f >= 0; f--) { const t = new Tela(W, H); base.d.copy(t.d); const m = img(F + `beach/sea_${f}.png`)
    for (let y = 0; y < MAR; y++) for (let x = 0; x < W; x++) { const i = ((MAR - 1 - y) * m.w + x + X0) * 4; if (y < MAR - 1 && m.d[i + 3]) pinta(t, x, y, [m.d[i], m.d[i + 1], m.d[i + 2]], m.d[i + 3] / 255) }
    // ao longe o mar escurece ate' uma faixa de horizonte azul
    const FU = h2("#1d5f86"); for (let y = 0; y < 170; y++) for (let x = 0; x < W; x++) { const k = Math.floor((1 - y / 170) * 5 + pont(x, y) * 0.99); if (k > 0) pinta(t, x, y, FU, k * 0.09) }
    objetos(t); borda(t, "#5a3a2c", 0.045); t.recorte(0, 0, W, 300).salva(PARA + `beach_${f}.png`); if (!f) salva("beach", t) } }

// ================================================================= CAVERNA e GRUTA
const SALA = JSON.parse(readFileSync(R + "/art_src/scenery/battle_room.json", "utf8")), livre = (x, y) => SALA.rows[y]?.[x] === "."
function sala(t, tinge) { const piso = img(F + "cave/floor.png"), rocha = img(F + "cave/rock.png"), alto = img(F + "cave/shade_top.png"), lado = img(F + "cave/shade_side.png")
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const a = livre(x >> 5, y >> 5), o = a ? piso : rocha, i = ((y % o.h) * o.w + x % o.w) * 4; t.p(x, y, [o.d[i], o.d[i + 1], o.d[i + 2]]); if (a && tinge) tinge(x, y)
    if (a) { const d = luta(x, y) + (ruido(x, y, 26, S + 70) - 0.5) * 0.9; if (d < 1) pinta(t, x, y, h2("#a8a4b4"), d < 0.75 ? 0.13 : 0.07) } }
  for (let y = 0; y < 23; y++) for (let x = 0; x < 40; x++) if (livre(x, y)) { if (!livre(x, y - 1)) poe(t, alto, x * 32, y * 32); if (!livre(x - 1, y)) poe(t, lado, x * 32, y * 32); if (!livre(x + 1, y)) { const o = new Tela(lado.w, lado.h); for (let j = 0; j < o.h; j++) for (let i = 0; i < o.w; i++) lado.d.copy(o.d, (j * o.w + i) * 4, (j * o.w + o.w - 1 - i) * 4, (j * o.w + o.w - i) * 4); poe(t, o, x * 32 + 32 - o.w, y * 32) } } }
/** Paredes da sala, das do fundo para as da frente (peca cortada = as duas pontas do desenho). */
function paredes(t, extras = []) { const l = SALA.walls.map(([p, x, y, w, h, v]) => ({ y: y * 2, faz: () => { const pilar = p[0] === "3", cel = (a, b) => livre(Math.floor(a / 16), Math.floor(b / 16)), side = pilar ? (cel(x + w / 2, y + 4 - h) ? "_tip" : v ? "_right" : "") : cel(x + w / 2, y) ? "" : "_south", o = img(F + `cave/wall_${p}${side}.png`), W2 = Math.min(w * 2, o.w), H2 = Math.min(h * 2, o.h), e = W2 === o.w ? W2 : W2 >> 1
    poe(t, o.recorte(0, 0, e, H2), x * 2, y * 2 - H2); if (e < W2) { poe(t, o.recorte(o.w - (W2 - e), 0, W2 - e, H2), x * 2 + e, y * 2 - H2); for (let k = 14; k < H2; k++) pinta(t, x * 2 + e, y * 2 - k, h2("#0d0f1c"), 0.8) } } }))
  for (const e of [...l, ...extras].sort((a, b) => a.y - b.y)) e.faz() }
/** Cristais com brilho no chao. */
function cristal(t, x, y, k, [esc, m1, m2, m3, luz]) { const c = h2(luz); for (let j = -34 * k; j <= 22 * k; j++) for (let i = -52 * k; i <= 52 * k; i++) { const q = Math.floor((1 - Math.hypot(i / 52 / k, j / 28 / k)) * 4 + pont(x + i | 0, y + j | 0)); if (q > 0) pinta(t, x + i | 0, y + j | 0, c, Math.min(3, q) * 0.09) }
  for (const [dx, h, inc, w] of [[-12, 20, -0.42, 4], [11, 22, 0.36, 4], [-5, 32, -0.12, 5], [4, 40, 0.08, 6], [18, 11, 0.55, 3]]) { const hh = h * k, ww = w * k; for (let j = 0; j < hh; j++) { const l = j > hh - ww * 1.4 ? (hh - j) / 1.4 : ww, m = x + dx * k + inc * j; for (let a = -Math.ceil(l); a <= l; a++) t.p(m + a, y - j, Math.abs(a) >= l - 0.9 || j < 1 ? esc : a < -l * 0.25 ? m3 : a < l * 0.35 ? m2 : m1) } } }
const AZUL = ["#123a5a", "#2b8fb0", "#5fd4dc", "#c2fbf4", "#49d6dc"], ROXO = ["#2c1c52", "#6a48b4", "#9c7ae4", "#e2d2ff", "#9a74f0"], VERD = ["#123f34", "#2a9468", "#5cd898", "#d0fce0", "#48dc94"]
const espinho = (t, x, y, h, w, s) => { sombra(t, x + 4, y - 2, w * 0.8, 7, "#0b0d18", 0.5); const c = PEDRA.lilas.map((v) => mix(v, "#3a4266", 0.45)); const b = new Tela(w + 8, h + 8); for (let j = 0; j < h; j++) { const m = (w / 2) * (1 - j / h) ** 0.75 * (1 + Math.sin(j * 0.45 + s) * 0.08); for (let i = -m; i <= m; i++) { const u = i / Math.max(1, m), anel = Math.sin(j * 0.45 + s) > 0.72; b.p(w / 2 + 4 + i, h + 3 - j, c[Math.max(1, (u < -0.4 ? 5 : u < 0.05 ? 4 : u < 0.55 ? 2 : 1) - (anel ? 1 : 0))]) } } b.contorno(c[0]); poe(t, b, x - w / 2 - 4, y - h - 4) }
if (quer("cave")) { const t = new Tela(W, H); sala(t); const d = img(F + "cave/details.png"), r = sorte(S + 80)
  for (let i = 0; i < 46; i++) { const x = r() * W | 0, y = r() * H | 0, k = [0, 1, 5, 6, 7, 7, 8, 8, 9][r() * 9 | 0]; if (![[0, 0], [31, 0], [0, 31], [31, 31]].every(([a, b]) => livre(x + a >> 5, y + b >> 5)) || luta(x + 16, y + 20) < 1.1) continue; poe(t, d.recorte(k * 32, 0, 32, 32), x, y) }
  const it = [[236, 300, "rock_3_2"], [1080, 428, "rock_2_3"], [352, 536, "rock_1_4"], [1172, 280, "rock_3_4"], [600, 584, "rock_1_3"]].map(([x, y, n]) => ({ y, faz: () => { sombra(t, x + 6, y - 6, 48, 10, "#0b0d18", 0.4); pe(t, F + `rocks/${n}.png`, x, y) } }))
  const cr = [[196, 440, 1.1, ROXO], [1010, 236, 1, AZUL], [1112, 530, 1.1, ROXO], [398, 226, 0.9, VERD]].map(([x, y, k, c]) => ({ y, faz: () => cristal(t, x, y, k, c) })), es = [[300, 268, 74, 32], [1058, 300, 88, 36], [150, 380, 60, 28], [668, 214, 52, 24], [850, 566, 58, 28]].map(([x, y, h, w], i) => ({ y, faz: () => espinho(t, x, y, h, w, i) }))
  paredes(t, [...it, ...cr, ...es]); borda(t, "#080914", 0.085); salva("cave", t) }
if (quer("tidal_grotto")) { const AR = ["#4a4740", "#666052", "#7d7561", "#958b71", "#b3a784"], lx = 640, ly = 250
  for (let f = 5; f >= 0; f--) { const t = new Tela(W, H), lago = (x, y) => Math.hypot((x - lx) / 136, (y - ly) / 68)
    sala(t, (x, y) => { pinta(t, x, y, h2("#23566a"), 0.26); const a = 1.6 - lago(x, y) * 0.62 + (ruido(x, y, 26, S + 90) - 0.5) * 0.5 + (ruido(x, y, 6, S + 91) - 0.5) * 0.2; if (a > 0.3) { const n = ruido(x, y * 2, 14, S + 92) * 0.7 + ruido(x, y, 4, S + 93) * 0.3; t.p(x, y, mix(AR[a < 0.36 ? 0 : n < 0.34 ? 1 : n < 0.62 ? 2 : 3], "#3a5560", 0.28)) } if (lago(x, y) < 1.3) pinta(t, x, y, h2("#123c50"), 0.34); const k = Math.floor((1 - (lago(x, y) - 1) / 1.5) * 4 + pont(x, y)); if (k > 0) pinta(t, x, y, h2("#3fc4c8"), Math.min(4, k) * 0.05) })
    const p = img(F + `grotto/pool_${f}.png`); poe(t, p, lx - p.w / 2, ly - p.h / 2); const q = sorte(S + 94), d = img(F + "cave/details.png")
    for (let i = 0; i < 90; i++) { const x = q() * W | 0, y = q() * H | 0, k = q(); if (![[0, 0], [20, 0], [0, 20], [20, 20]].every(([a, b]) => livre(x + a >> 5, y + b >> 5)) || luta(x + 8, y + 8) < 1 || lago(x + 8, y + 6) < 1.35) continue
      if (k < 0.3) t.grade(x, y, "..aabb..\n.aabaabc\naabaabac\nabaabaac\n.abbbbc.\n..kkkk..", { a: "#f0dcc8", b: "#c9a08a", c: "#7d5a58", k: "#3a4048" }); else if (k < 0.42) t.grade(x, y, "....k....\n...kak...\nkkkkabkkk\nkaaabbbck\n.kaabbck.\n.kabbbck.\n.kabkkbck\nkabk..kck\nkkk....kk", { k: "#6e2f34", a: "#f2a07a", b: "#dc6f58", c: "#a84a4a" }); else if (k < 0.66) tufo(t, x, y + 18, 6, 18, ["#1d4c48", "#2a665a", "#3f8a70", "#74c096"], i); else if (k > 0.86) poe(t, d.recorte(256, 0, 32, 32), x, y) }
    const PM = PEDRA.azul.map((v) => mix(v, "#33406a", 0.35)), ex = [[214, 330, 84, 56], [1108, 300, 96, 64], [1064, 520, 62, 42], [330, 560, 66, 44]].map(([x, y, w, h], i) => ({ y, faz: () => { sombra(t, x + 6, y - 3, w * 0.6, 9, "#0b0d18", 0.45); pe(t, pedrona(w, h, PM, S + 95 + i), x, y) } }))
    for (const [x, y, k] of [[186, 420, 1.2], [386, 228, 1], [1000, 246, 1.2], [1152, 440, 1.1], [830, 590, 0.9]]) ex.push({ y, faz: () => cristal(t, x, y, k, AZUL) })
    ex.push({ y: 386, faz: () => { sombra(t, 296, 380, 30, 8, "#0b0d18", 0.45); pe(t, F + "grotto/pedestal.png", 292, 386) } })
    paredes(t, ex); borda(t, "#060c1a", 0.075); t.recorte(480, 160, 320, 180).salva(PARA + `tidal_grotto_${f}.png`); if (!f) salva("tidal_grotto", t) } }

// ================================================================= VULCAO: um pedaco do mapa de verdade, com pedras grandes
if (quer("volcano")) { const X0 = 330, Y0 = 440, cena = readFileSync(R + "/scenes/world/regions/volcano.tscn", "utf8").replace(/\r/g, ""), ext = Object.fromEntries([...cena.matchAll(/path="res:\/\/([^"]+)" id="([^"]+)"/g)].map((m) => [m[2], m[1]]))
  const quadros = Object.fromEntries([...cena.matchAll(/type="SpriteFrames" id="([^"]+)"\]([\s\S]*?)\n\n/g)].map((m) => [m[1], [...m[2].matchAll(/ExtResource\("([^"]+)"\)/g)].map((e) => ext[e[1]])]))
  const lavas = [...cena.matchAll(/name="(Crater|Lava_\d+)" type="StaticBody2D"[^\n]*\nposition = Vector2\(([\d.]+), ([\d.]+)\)/g)].map((m) => [quadros[cena.split(`parent="Lava/${m[1]}"`)[1].match(/SubResource\("(SpriteFrames[^"]+)"\)/)[1]], m[2] * 2 - X0, m[3] * 2 - Y0])
  const PV = ["#120c12", "#241c26", "#382d38", "#50424c", "#6e5e64", "#94828a"], brasa = h2("#ff7a2c")
  for (let f = 5; f >= 0; f--) { const t = new Tela(W, H); poe(t, img(F + "volcano/ground.png").recorte(X0, Y0, W, H), 0, 0)
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const d = luta(x, y) + (ruido(x, y, 26, S + 100) - 0.5) * 0.9; if (d < 1) pinta(t, x, y, h2("#8a7680"), d < 0.78 ? 0.2 : 0.1) }
    for (const [qs, x, y] of lavas) { const o = img(R + "/" + qs[f]); poe(t, o, x, y); const cx = x + o.w / 2, cy = y + o.h / 2; for (let j = -o.h; j < o.h; j++) for (let i = -o.w; i < o.w; i++) { const a = cx + i | 0, b = cy + j | 0, k = Math.floor((1 - Math.hypot(i / o.w, j / o.h)) * 4 + pont(a, b)); if (k > 0) pinta(t, a, b, brasa, Math.min(3, k) * 0.045) } }
    for (const [x, y, w, h, s] of [[222, 262, 150, 104, 1], [92, 330, 120, 86, 2], [1100, 268, 168, 118, 3], [1212, 352, 110, 80, 4], [60, 560, 130, 90, 5], [980, 520, 64, 44, 6], [670, 640, 74, 48, 7], [350, 236, 64, 46, 8]]) { sombra(t, x + 8, y - 4, w * 0.6, 13, "#08060a", 0.5); const o = pedrona(w, h, PV, S + 110 + s); pe(t, o, x, y); for (let j = 0; j < 12; j++) for (let i = -w / 2 | 0; i < w / 2; i++) { const a = x + i, b = y - j; if (ruido(a, b, 5, S + 120) > 0.72) pinta(t, a, b, h2("#c8441e"), 0.35 - j * 0.025) } }
    // brasas no ar
    const q = sorte(S + 130); for (let i = 0; i < 70; i++) { const x = q() * W + Math.sin(f / 6 * 6.28 + i) * 3 | 0, y = q() * H | 0, k = (f + (q() * 6 | 0)) % 6; if (luta(x, y) < 0.9 || k > 3) continue; t.p(x, y, k ? "#ff9a3c" : "#ffe08a"); if (!k) { t.p(x + 1, y, "#ff7a2c"); t.p(x, y + 1, "#ff7a2c") } }
    borda(t, "#0c0608", 0.075); t.salva(PARA + `volcano_${f}.png`); if (!f) salva("volcano", t) } }

// ================================================================= CEMITERIO: a grade, a cripta ao fundo e a nevoa rente ao chao
if (quer("cemetery")) { const t = new Tela(W, H), C = F + "cemetery/", r = sorte(S + 140), NEV = h2("#8d97b4"), nuvem = img(C + "fog.png")
  poe(t, img(C + "ground.png").recorte(560, 900, W, H), 0, 0)
  for (let y = 0; y < 250; y++) for (let x = 0; x < W; x++) pinta(t, x, y, h2("#14131c"), Math.min(0.78, Math.floor((250 - y) / 26 + pont(x, y)) * 0.1))
  // terra batida onde se luta
  const TE = ["#3c363e", "#565058", "#6a626a", "#7d747a", "#918890"]
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const a = luta(x, y) + (ruido(x, y, 30, S + 141) - 0.5) * 0.9 + (ruido(x, y, 7, S + 142) - 0.5) * 0.4; if (a < 0.96) { const n = ruido(x, y * 2, 15, S + 143) * 0.7 + ruido(x, y, 4, S + 144) * 0.3; t.p(x, y, TE[a > 0.86 ? 0 : a > 0.77 ? 1 : n < 0.34 ? 1 : n < 0.6 ? 2 : n < 0.78 ? 3 : 4]) } }
  const nev = (y0, y1, forca) => { for (let y = y0; y < y1; y++) for (let x = 0; x < W; x++) { const n = nuvem.d[(((y * 1.7 | 0) % 256) * 256 + ((x * 0.55 + y0 * 3 | 0) % 256)) * 4] / 255, v = Math.sin((y - y0) / (y1 - y0) * Math.PI), d = Math.min(1, Math.max(0, luta(x, y) - 0.7) * 1.4), k = Math.floor(n * v * d * 7 + pont(x, y)); if (k > 0) pinta(t, x, y, NEV, k * forca) } }
  // fundo: mata morta, grade, cripta
  for (const [y, n, tom] of [[128, 12, 0.66], [168, 10, 0.4]]) for (let i = 0; i <= n; i++) pe(t, C + `tree_${r() * 4 | 0}.png`, (i + 0.3) * W / n + (r() - 0.5) * 40, y + r() * 12, ["#1c1f30", tom])
  nev(60, 210, 0.07); for (let x = 32; x < W; x += 64) pe(t, C + "fence.png", x, 206, ["#1c1f30", 0.14]); for (const x of [150, 420, 900, 1160]) pe(t, C + "pillar.png", x, 212, ["#1c1f30", 0.1])
  sombra(t, 652, 236, 170, 16, "#0b0a12", 0.45); pe(t, C + "crypt.png", 648, 240, ["#1c1f30", 0.08])
  const luzes = [], coisa = (n, x, y, s = 20) => ({ y, faz: () => { sombra(t, x + 5, y - 3, s, s * 0.3, "#0b0a12", 0.42); pe(t, C + n + ".png", x, y) } })
  const it = [coisa("tree_1", 176, 330, 46), coisa("tree_0", 1140, 316, 46), coisa("tree_3", 60, 560, 46), coisa("tree_2", 1226, 560, 46), coisa("tomb_5", 300, 300), coisa("tomb_0", 398, 282), coisa("tomb_3", 236, 420), coisa("tomb_6", 1010, 330), coisa("tomb_2", 1080, 430), coisa("tomb_8", 960, 540), coisa("tomb_4", 1100, 560), coisa("tomb_7", 210, 588), coisa("tomb_1", 860, 640), coisa("grave_open", 1160, 660, 0), coisa("lantern", 470, 292, 12), coisa("lantern", 1036, 270, 12), coisa("lantern", 330, 600, 12)]
  for (let i = 0; i < 54; i++) { const x = 30 + r() * 1220 | 0, y = 270 + r() * 430 | 0; if (luta(x, y) > 1.25) it.push(coisa("bush_" + (r() * 3 | 0), x, y, 24)) }
  for (const e of it.sort((a, b) => a.y - b.y)) e.faz()
  for (const [cx, cy, c, raio] of [[471, 230, "#e8a850", 120], [1037, 208, "#e8a850", 120], [331, 538, "#e8a850", 120], [644, 200, "#5fd4dc", 150]]) for (let y = -raio; y <= raio; y++) for (let x = -raio; x <= raio; x++) { const k = Math.floor((1 - Math.hypot(x, y * 1.2) / raio) * 5 + pont(cx + x, cy + y)); if (k > 0) pinta(t, cx + x, cy + y, h2(c), Math.min(4, k) * 0.045) }
  nev(190, 360, 0.06); nev(480, 720, 0.07); borda(t, "#0a0a14", 0.085); salva("cemetery", t) }
