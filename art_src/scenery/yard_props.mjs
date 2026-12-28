// Poco, caixa de venda e totem de plantacao em pixel fino. node yard_props.mjs <raiz do projeto> [previa.png]
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const R = process.argv[2], { TOM, caixa } = P, D = TOM.escura, A = TOM.tabua, K = TOM.pedra, F = TOM.ferro

function poco() {
  const t = new Tela(88, 88), cx = 44, rx = 28, ry = 8, bocaY = 52, fundo = 77
  // parede redonda de pedra: as juntas apertam para os lados
  for (let y = bocaY; y <= fundo + ry; y++) for (let x = cx - rx; x <= cx + rx; x++) { const u = (x - cx) / rx, arco = Math.sqrt(1 - Math.min(1, u * u)) * ry; if (y > fundo + arco - 0.4 || y < bocaY) continue
    const v = y - bocaY - arco, q = Math.floor(v / 9), k = v - q * 9, g = (Math.asin(u) / 3.14 + 0.5) * 6.4 + (q & 1) * 0.5 + 9, n = Math.floor(g), e = g - n, r = acaso(n, q, 6)
    let l = r < 0.25 ? 2 : r > 0.78 ? 4 : 3; if (k < 1 || e < 0.1) l = 1; else if (k < 2.2 || e < 0.24) l = Math.min(5, l + 1); else if (k > 7.6) l--
    if (u > 0.45) l--; if (u > 0.8) l--; if (u < -0.5 && l > 1 && l < 5) l++; t.p(x, y, K[Math.max(1, l)]) }
  for (const [x, y, n] of [[20, 74, 9], [26, 79, 8], [60, 80, 9], [36, 83, 7]]) for (let i = 0; i < n * 3; i++) { const a = x + acaso(i, n, 3) * n | 0, b = y + acaso(i, n, 4) * 4 | 0; if (t.tem(a, b)) t.p(a, b, ["#2f5a30", "#3f7a38", "#6fb35a"][i % 3]) } // musgo
  // borda e agua la' embaixo
  for (let y = -ry - 3; y <= ry + 3; y++) for (let x = -rx - 2; x <= rx + 2; x++) { const d = (x / (rx + 2)) ** 2 + (y / (ry + 3)) ** 2, i = (x / (rx - 5)) ** 2 + (y / (ry - 2)) ** 2; if (d > 0.985) continue
    let c; if (i > 1) { const g = ((Math.atan2(y * 3, x) / 6.283 + 1) * 14) % 1; c = K[g < 0.1 ? 1 : d > 0.9 && y > 0 ? 2 : i < 1.16 ? 2 : y < 0 && d > 0.9 ? 5 : x < 0 || y > 3 ? 5 : 4] }
    else c = y < -2 ? "#1a2036" : (Math.abs(y - 1 - Math.round(x / 9) % 2) < 1 && x > -14 && x < 6) ? "#8fd0f0" : y < 0 ? "#234a78" : ruido(x + 40, y * 3, 6, 2) > 0.6 ? "#4a94cc" : "#2f6aa4"
    t.p(cx + x, bocaY + y, c) }
  // esteios, travessa, manivela, corda e balde
  P.viga(t, 15, 24, 6, 32, 1); P.viga(t, 67, 24, 6, 32, 2)
  P.viga(t, 20, 30, 48, 6, 3, TOM.tronco); for (let y = 29; y < 37; y++) for (let x = 38; x < 50; x++) t.p(x, y, ["#8a6a3c", "#c8a468", "#e8cc94", "#a8844e"][(x + (y >> 2)) % 4])
  for (const [x, y] of [[73, 32], [74, 32], [75, 32], [76, 32], [76, 33], [76, 34], [76, 35], [76, 36], [76, 37], [77, 37], [78, 37], [79, 37]]) { t.p(x, y, F[4]); t.p(x, y + 1, F[2]) }
  for (let y = 36; y < 42; y++) { t.p(44, y, "#c8a468"); t.p(45, y, "#8a6a3c") }
  t.grade(37, 40, "....ffffffff....\n...f...kk...f...\n..kkkkkkkkkkkk..\n..kdccccccbbak..\n..kffeeeefffgk..\n...kdcbdcbbak...\n...kdcbdcbbak...\n...kffeeeffgk...\n....kcbdcbak....\n....kkkkkkkk....", { k: D[0], a: A[1], b: A[2], c: A[3], d: A[5], e: F[5], f: F[3], g: F[2] })
  P.telhado(t, [22, 66, 5], [7, 81, 21], TOM.telha, 21, { fiada: 6, larg: 9, musgo: 0.16 }); P.sombraEm(t, 14, 74, 27, 4, 0.6)
  t.contorno(D[0]); for (let y = 66; y < 88; y++) for (let x = 12; x < 88; x++) if (!t.tem(x, y) && ((x - 51) / 36) ** 2 + ((y - 77) / 10.5) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * t.w + x) * 4 + 3] = 72 }; return t }

function caixaDeVenda() {
  const t = new Tela(52, 56), x0 = 8, w = 36, y0 = 24, h = 29
  // colheita que aparece por cima: folhas, cenouras, tomate e milho
  const V = ["#1f4a2a", "#2f6b35", "#4a8f42", "#86c866"], r = sorte(5)
  for (const [x, c] of [[13, 0], [20, 1], [36, 0]]) { for (let k = 0; k < 7; k++) { const l = (k - 3) * 0.9; for (let j = 0; j < 9 + r() * 4; j++) t.p(x + 2 + l * (j / 9) ** 1.4, 17 - j, V[j < 3 ? 1 : j < 7 ? 2 : 3]) } caixa(t, x - 1, 15, 7, 12, (i, j) => { const o = c ? ["#8a3a18", "#d8641e", "#f08a36", "#ffb866"] : ["#8a3a18", "#d8641e", "#f08a36", "#ffb866"]; return (i === 0 || i === 6) && j < 2 ? null : i === 0 || i === 6 || j === 0 ? o[0] : j % 4 === 2 && i < 4 ? o[1] : o[i < 3 ? 3 : i < 5 ? 2 : 1] }) }
  t.grade(25, 14, "...vVv....\n..rrvrrr..\n.raarrrrs.\nraarrrrrss\nrarrrrrrss\nrrrrrrrrss\nrrrrrrrsss\n.rrrrrsss.\n..ssssss..", { r: "#d8433f", s: "#982c3c", a: "#ff9c86", v: V[1], V: V[3] })
  caixa(t, x0, y0 + 5, w, h - 5, (i, j) => { const n = ruido(x0 + i, (y0 + j) * 5, 9, 3 + (j / 8 | 0)), v = j % 8; let l = v === 0 ? 4 : v === 7 ? 1 : v === 6 ? 2 : 3; if (v && v < 6) { if (n > 0.66) l++; else if (n < 0.3) l-- } if (i > w - 7) l = Math.max(1, l - 1); return A[l] })
  for (const x of [x0, x0 + w - 6]) { P.viga(t, x, y0 + 5, 6, h - 5, x); for (const y of [y0 + 9, y0 + h - 5]) { t.p(x + 2, y, F[5]); t.p(x + 3, y + 1, D[0]) } }
  P.viga(t, x0 - 3, y0, w + 6, 6, 4); P.sombraEm(t, x0, x0 + w - 1, y0 + 6, 4, 0.6)
  t.grade(20, 33, "....kkkk....\n..kkbbbbkk..\n.kbaabbbbck.\n.kabbkkbbck.\nkbabkaakbbck\nkbabbkkbbbck\nkbbbbbbkbbck\nkbbbkkkkbcck\n.kbbbkkbbck.\n.kbbbbbbcck.\n..kkcccckk..\n....kkkk....", { k: "#7a4a1c", a: "#fff3b8", b: "#f2c84c", c: "#c08a30" })
  t.contorno(D[0]); P.sombraChao(t, 4, 51, 46, 62); return t }

/** tipo: "planta" (tronco, folha e broto), "pedra" (coluna de rocha, picareta e cristais) ou "fogo" (tronco avermelhado, chama). */
function totem(tipo = "planta") {
  const QUENTE = ["#2a0f14", "#4c1a1c", "#7a2c26", "#a4452f", "#c8653c", "#e89058"]
  const t = new Tela(32, 64), T = tipo === "pedra" ? K : tipo === "fogo" ? QUENTE : TOM.tronco, r = sorte(8)
  const O = ["#5c3a14", "#a8742a", "#e0ac44", "#ffe898"], anel = (y) => { for (let x = 7; x <= 24; x++) for (let j = 0; j < 4; j++) t.p(x, y + j, O[j === 3 ? 0 : x < 11 ? 3 : x > 20 ? 1 : j === 0 ? 3 : 2]) }
  for (let y = 10; y < 57; y++) for (let x = 7; x <= 24; x++) { const u = (x - 15.5) / 9, n = ruido(x * 4, y, 8, 5); let l = u < -0.55 ? 4 : u < 0.2 ? 3 : u < 0.65 ? 2 : 1; if (u < -0.35 && u > -0.6) l = 5; if (n > 0.68 && l < 5) l++; else if (n < 0.27 && l > 1) l--; t.p(x, y, T[l]) }
  for (let x = 7; x <= 24; x++) t.p(x, 56, T[1])
  // encaixe do rubi: o buraco fica em x 12..17, y 22..25 (GEM_RECT de farm_totem.gd)
  t.grade(9, 19, "..aaaaaaaaaa..\n.abbbbbbbbbbc.\nabkkkkkkkkkkbc\nabkggggggggkbc\nabkggggggggkbc\nabkggggggggkbc\nabkggggggggkbc\nabkkkkkkkkkkbc\n.abbbbbbbbbbc.\n..cccccccccc..", { a: O[3], b: O[2], c: O[1], k: "#2a1218", g: "#6b1a30" })
  for (let y = 22; y < 26; y++) for (let x = 12; x < 18; x++) t.p(x, y, y === 22 ? "#8f2440" : "#75203a")
  if (tipo === "planta") {
  // folha entalhada
  for (let j = 0; j < 12; j++) { const m = Math.sin((j + 1) / 13 * 3.14) * 4.4; for (let i = -Math.round(m); i <= Math.round(m); i++) t.p(16 + i, 34 + j, Math.abs(i) >= Math.round(m) ? T[0] : i === 0 || (i > 0 ? (j + i) % 4 === 0 : (j - i) % 4 === 0) ? "#2f6b35" : i < 0 ? "#8cc968" : "#57a04b") } for (let j = 45; j < 49; j++) t.p(16, j, T[0])
  } else if (tipo === "pedra") t.grade(10, 33, "...kkkkkk...\n.kkaabbcckk.\nkaakkwwkkcck\nkakk.wk..kck\nkkk.kwwk..kk\n....kwwk....\n....kwvk....\n....kwvk....\n....kwvk....\n....kwvk....\n....kwvk....\n....kvvk....\n.....kk.....", { k: "#1c1a26", a: F[5], b: F[4], c: F[3], w: "#c8965a", v: "#8a5a30" })
  else t.grade(10, 32, "......k.....\n.....kok....\n....koyok...\n.k..koyok...\nkok.koyyok..\nkook.oyyok.k\nkoyokoyyokok\nkoyyoywyyook\nkoyywwwwyyok\nkooywwwwyyok\n.kooywwyyok.\n..kooyyyok..\n...kkkkkk...", { k: "#5a1420", o: "#e8622c", y: "#ffb040", w: "#fff0a8" })
  anel(13); anel(49)
  // cepo da base e broto no alto
  for (let y = 54; y < 63; y++) for (let x = 3; x <= 28; x++) { const c = x < 5 || x > 26; if (c && (y < 56 || y > 61)) continue; t.p(x, y, D[y < 56 ? 5 : x < 7 ? 4 : x > 23 ? 1 : ruido(x, y * 4, 6, 2) > 0.55 ? 3 : 2]) }
  if (tipo === "pedra") for (const [x, h, l, C] of [[10, 7, 3, ["#7a3a1c", "#c86a34", "#f0a060", "#ffd8a8"]], [21, 8, 3, ["#3a2458", "#6a429a", "#a274d8", "#dcc0ff"]], [16, 12, 4, ["#145040", "#1f8a68", "#4cc898", "#b8ffe0"]]]) for (let j = 0; j < h; j++) { const m = Math.min(l, 1 + j); for (let i = -m; i <= m; i++) t.p(x + i, 13 - h + j, C[Math.abs(i) === m ? 0 : i < 0 ? 3 : i === 0 ? 2 : 1]) }
  if (tipo === "fogo") for (let k = 0; k < 13; k++) { const l = k - 6, n = 12 - Math.abs(l) * 1.3 + r() * 3 - (k % 3 === 1 ? 2.5 : 0); for (let j = 0; j < n; j++) { const f = j / 12 + Math.abs(l) / 9; t.p(16 + l * (1 - j / 26), 12 - j, f < 0.3 ? "#fff0a8" : f < 0.55 ? "#ffc24c" : f < 0.85 ? "#f0782c" : "#c03a24") } }
  const V = ["#1f4a2a", "#2f6b35", "#4a8f42", "#74b858", "#b4e088"]; if (tipo === "planta") for (let k = 0; k < 11; k++) { const l = (k - 5) * 1.1, n = 9 - Math.abs(k - 5) * 0.7 + r() * 2; for (let j = 0; j < n; j++) { const f = j / n; t.p(15.5 + l * (0.6 + f * 0.7), 12 - j, V[f < 0.25 ? 1 : f < 0.55 ? 2 : f < 0.8 ? 3 : 4]) } }
  t.contorno(D[0]); return t }

/** Quadro dos Lumons (2026-12-28): ajudantes e expedicoes. */
function quadro() {
  const t = new Tela(60, 60), X = 6, W = 48
  P.viga(t, 10, 14, 5, 43, 1); P.viga(t, 45, 14, 5, 43, 2)
  caixa(t, X, 14, W, 28, (i, j) => { const n = ruido(i, j * 5, 9, 3 + (j / 7 | 0)), v = j % 7; let l = v === 0 ? 4 : v === 6 ? 1 : 3; if (v && v < 6) { if (n > 0.66) l++; else if (n < 0.3) l-- } return A[l] })
  P.viga(t, X - 2, 9, W + 4, 6, 4); P.viga(t, X - 2, 41, W + 4, 5, 5)
  const papel = (x, y, w, h) => caixa(t, x, y, w, h, (i, j) => (i === w - 1 || j === h - 1 ? "#c0a070" : i === 0 || j === 0 ? "#fff8e4" : "#f0dfb8"))
  papel(10, 18, 17, 20); papel(31, 17, 19, 11); papel(33, 30, 16, 9)
  t.grade(13, 22, "..aa..aa...\n..aa..aa...\n...........\naa..aaa..aa\naa.aaaaa.aa\n..aaaaaaa..\n..aaaaaaa..\n..aa...aa..", { a: "#7a4a2c" }) // pegada
  t.grade(34, 20, "..v........r..\n.vvv..b.b.r.r.\nvvvvv.....r...\n..m..b.b.b....\n..m...........", { v: "#4a8f42", m: "#7a4a2c", b: "#8a6a4c", r: "#d8433f" }) // mapa ate' o X
  for (const y of [33, 35]) for (let x = 35; x < 46 - (y % 3); x++) t.p(x, y, "#a08058")
  for (const [x, y] of [[18, 18], [40, 17], [40, 30]]) { t.p(x, y, "#ff9c86"); t.p(x + 1, y, "#d8433f"); t.p(x, y + 1, "#982c3c") }
  t.contorno(D[0]); P.sombraChao(t, 6, 54, 55, 58); return t }

const ps = { well: poco(), sell_box: caixaDeVenda(), farm_totem: totem(), totem_dig: totem("pedra"), totem_battle: totem("fogo"), lumon_board: quadro() }
for (const [n, t] of Object.entries(ps)) t.salva(`${R}/art/farm/buildings/${n}.png`)
if (process.argv[3]) { const v = new Tela(330, 96); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); let x = 6; for (const t of Object.values(ps)) { v.cola(t, x, 92 - t.h); x += t.w + 8 } v.ampliada(6).salva(process.argv[3]) }
