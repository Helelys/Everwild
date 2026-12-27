// Salas em pixel fino: casa (sala, quarto, cozinha), galinheiro e celeiro, de dia e de noite.
// node rooms.mjs <raiz do projeto> [previa.png]. Medidas em px do mundo x2; fora das paredes fica transparente.
import { Tela, ruido } from "./tela.mjs"
import * as P from "./house_parts.mjs"
import { CORT, VERM, escurece, assoalho, janela, sol, casca, papel, quadro, paisagem, tapete, redondo, palha, fiapos, PISO, CLARO, lim, TOM, AZUL, VERMT, OURO } from "./room_parts.mjs"
const R = process.argv[2]
function sala(noite) { const t = new Tela(640, 384); casca(t, [128, 8, 512, 96, 320], (a, b, c, d) => assoalho(t, a, b, c, d, 3), (a, b, c, d) => papel(t, a, b, c, d, ["#f8ecce", "#eedcb4", "#e0c898", ["#e8909c", "#fff0c0", "#8aa868"]], 5), [[288, 320, 352, 384, "baixo"]])
  for (const x of [156, 300, 448]) { janela(t, x, 24, 40, 34, noite, CORT); if (!noite) sol(t, x + 2, 104, 40, 110, 318) }
  P.caixa(t, 231, 8, 15, 62, (i, j) => { const F = TOM.ferro; return i === 0 || i === 14 ? F[0] : j < 4 || (j > 30 && j < 34) ? F[i < 5 ? 5 : 2] : F[[0, 3, 5, 5, 4, 4, 3, 3, 3, 2, 2, 2, 1, 1][i]] }) // cano do fogao
  quadro(t, 254, 26, 32, 26, (u, v, i, j) => v > 0.45 && v < 0.75 && Math.abs(u - 0.35) < 0.16 ? "#f8ecce" : v > 0.25 && v <= 0.45 && Math.abs(u - 0.35) < (v - 0.2) * 0.9 ? "#c43d3f" : paisagem(u, v))
  for (let j = -11; j <= 11; j++) for (let i = -11; i <= 11; i++) { const d = Math.hypot(i, j); if (d < 11.4) t.p(370 + i, 38 + j, d > 10.3 ? "#3a1c16" : d > 8 ? (i + j < 0 ? "#d99c6c" : "#a9633c") : d > 7.2 ? "#8c6a4c" : (i === 0 && j <= 0 && j > -7) || (j === 0 && i >= 0 && i < 5) ? "#3a2030" : (Math.abs(i) === 6 && j === 0) || (Math.abs(j) === 6 && i === 0) ? "#a08868" : "#fff8e4") }
  tapete(t, 244, 168, 152, 86, VERMT); redondo(t, 192, 268, 52, 28, AZUL)
  P.caixa(t, 294, 302, 52, 14, (i, j) => i === 0 || j === 0 || i === 51 || j === 13 ? "#4a2e1c" : i < 3 || j < 3 || i > 48 || j > 10 ? "#7a5232" : (i + j) % 3 === 0 ? "#a88050" : "#c8a068"); return t }
function quarto(noite) { const t = new Tela(448, 384); casca(t, [64, 8, 384, 96, 320], (a, b, c, d) => assoalho(t, a, b, c, d, 8), (a, b, c, d) => papel(t, a, b, c, d, ["#dce6f8", "#c0d0f0", "#a4b8e4", ["#f8f4e4", "#f0cc7c", "#7a94cc"]], 7), [[0, 192, 66, 256, "lado"]])
  janela(t, 194, 24, 40, 34, noite, CORT); if (!noite) sol(t, 196, 104, 40, 110, 318); quadro(t, 104, 28, 40, 30, paisagem)
  quadro(t, 288, 26, 26, 32, (u, v) => Math.hypot(u - 0.5, (v - 0.36) * 1.3) < 0.2 ? (v < 0.27 ? "#6a4028" : "#f0c09c") : v > 0.6 && Math.abs(u - 0.5) < 0.18 + (v - 0.6) * 0.8 ? "#c43d3f" : "#b8d0c0")
  redondo(t, 214, 224, 68, 36, AZUL); return t }
function cozinha(noite) { const t = new Tela(448, 384); const lajota = (x0, y0, x1, y1) => { if (y1 - y0 < 80 && x0 > 300) return assoalho(t, x0, y0, x1, y1, 11); for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) { const u = x % 32, v = y % 32, par = (x >> 5) + (y >> 5) & 1, C = par ? ["#8a5838", "#b87c50", "#c88c5c", "#d49c6a"] : ["#8a5838", "#dcb888", "#e8c898", "#f0d6ac"]; const n = ruido(x, y, 7, 3 + (x >> 5) + (y >> 5) * 9); t.p(x, y, u === 31 || v === 31 ? C[0] : u === 0 || v === 0 ? C[3] : u === 30 || v === 30 ? C[1] : n > 0.7 ? C[3] : n < 0.25 ? C[1] : C[2]) } }
  casca(t, [64, 8, 384, 96, 320], lajota, (a, b, c, d) => papel(t, a, b, c, d, ["#fbf4e0", "", "#dccca4", ["#7a94cc", "#a4b8e4", "#43509a"]], 9, true), [[382, 192, 448, 256, "lado"]])
  janela(t, 274, 16, 40, 30, noite, OURO); if (!noite) sol(t, 280, 104, 40, 84, 318)
  P.caixa(t, 119, 8, 15, 34, (i, j) => { const F = TOM.ferro; return i === 0 || i === 14 ? F[0] : j < 4 ? F[i < 5 ? 5 : 2] : F[[0, 3, 5, 5, 4, 4, 3, 3, 3, 2, 2, 2, 1, 1][i]] }) // cano do fogao
  // panelas penduradas e prateleira de temperos
  const F = TOM.ferro; for (const [x, n] of [[150, 5], [163, 9]]) { for (let y = 16; y < 28 + n; y++) t.p(x, y, F[1]); P.caixa(t, x - 6, 28 + n, 13, 11, (i, j) => j > 8 && (i < 2 || i > 10) ? null : i === 0 || j === 0 || i === 12 || j === 10 ? F[0] : F[lim(5 - i / 3 - j / 6)]) }
  P.viga(t, 334, 44, 44, 5, 4); [["#c43d3f", 0], ["#e8b848", 10], ["#4f8f46", 20], ["#e87430", 30]].forEach(([c, x]) => P.caixa(t, 336 + x, 30, 9, 14, (i, j) => j < 3 ? "#8a5838" : i === 0 || i === 8 || j === 13 ? "#3a2030" : i < 3 ? "#ffffff" : c)); for (let x = 334; x < 380; x++) for (let k = 0; k < 3; k++) escurece(t, x, 49 + k, 0.78)
  tapete(t, 164, 194, 120, 60, OURO, "liso"); return t }
function galinheiro(noite) { const t = new Tela(640, 384); casca(t, [128, 8, 512, 96, 320], (a, b, c, d) => assoalho(t, a, b, c, d, 13, PISO, 16), (a, b, c, d) => { P.troncos(t, a, c - 1, b, d - 4, 6); P.viga(t, a, d - 5, c - a, 5, 1); P.viga(t, a, b, c - a, 9, 2); P.sombraEm(t, a, c, b + 9, 7, 0.75); for (const x of [a, 312, c - 15]) P.viga(t, x, b + 8, 15, d - b - 12, x) }, [[288, 320, 352, 384, "baixo"]])
  for (const x of [204, 404]) { janela(t, x, 28, 40, 36, noite); if (!noite) sol(t, x + 4, 104, 40, 100, 318) }
  palha(t, 226, 238, 64, 41, 4); palha(t, 422, 260, 60, 35, 9); fiapos(t, 140, 120, 500, 312, 46, 5); fiapos(t, 294, 322, 346, 350, 5, 8); return t }
function celeiro(noite) { const t = new Tela(704, 384); casca(t, [48, 8, 656, 128, 336], (a, b, c, d) => P.pedras(t, a, c - 1, b, d, 9, { h: 20, w: 46, C: CLARO }), (a, b, c, d) => { P.tabuas(t, a, c - 1, b, d - 5, 6, VERM, 13); P.viga(t, a, 70, c - a, 8, 3, TOM.tabua); P.sombraEm(t, a, c, 78, 5, 0.75); P.viga(t, a, d - 8, c - a, 8, 1); P.viga(t, a, b, c - a, 9, 2); P.sombraEm(t, a, c, b + 9, 7, 0.75); for (const x of [a, 244, 444, c - 16]) P.viga(t, x, b + 8, 16, d - b - 14, x, TOM.tabua) }, [[320, 336, 384, 384, "baixo"]])
  for (const x of [132, 524]) { janela(t, x, 22, 48, 38, noite); if (!noite) sol(t, x + 4, 136, 48, 96, 334) }
  for (const x of [247, 447]) { for (let y = 22; y < 32; y++) t.p(x + 5, y, TOM.ferro[1]); P.lampiao(t, x, 32) }
  palha(t, 192, 256, 102, 46, 14); palha(t, 516, 250, 102, 46, 19); fiapos(t, 60, 150, 645, 330, 80, 7); return t }
const L = { cabin_room: sala, cabin_room_east: quarto, cabin_room_west: cozinha, coop_room: galinheiro, barn_room: celeiro }, feitas = []
for (const [n, f] of Object.entries(L)) { const d = f(false), q = f(true); d.salva(`${R}/art/farm/rooms/${n}.png`); q.salva(n.startsWith("cabin") ? `${R}/art/night_rooms/${n}.png` : `${R}/art/farm/rooms/${n}_night.png`); feitas.push(d) }
if (process.argv[3]) { const v = new Tela(1370, 780); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#2a201c"); v.cola(feitas[2], 0, 0); v.cola(feitas[0], 320, 0); v.cola(feitas[1], 832, 0); v.cola(feitas[3], 0, 392); v.cola(feitas[4], 640, 392); v.salva(process.argv[3]) }
