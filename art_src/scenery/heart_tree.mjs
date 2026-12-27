// A arvore de pedra da missao principal em pixel fino, nas 6 fases: um galho floresce por
// Guardiao e, na ultima, o tronco vira madeira. node heart_tree.mjs <pasta de saida> [previa.png]
// As medidas seguem art_src/heart/heart.px.js, dobradas.
import { Tela, acaso, sorte } from "./tela.mjs"
import { folhagem } from "./foliage.mjs"
const W = 224, H = 206, CX = 112, PE = 201
const PEDRA = ["#2b2536", "#424c60", "#6d737b", "#8d939b", "#a9b1b8", "#cdd4d8"], MADEIRA = ["#3a1c22", "#5c2c34", "#7d4038", "#a05a3c", "#c07c48", "#e0a266"]
const VIVA = [["#1f3f2a", "#33643e", "#4c8a44", "#6bae56", "#92cc6c", "#c4e88e"], ["#1f2f5c", "#2f4f8f", "#3d74b8", "#5ea6e4", "#8dd0fb", "#cdefff"], ["#5c3a20", "#94692a", "#c4943a", "#e4bc56", "#f5da80", "#fff3c4"], ["#4e1430", "#8f2440", "#bf3548", "#e05c54", "#f48c66", "#ffc890"]]
const FINAL = ["#7a3560", "#c06a98", "#e79ac0", "#f8c6da", "#ffe6ea", "#ffffff"]
// copas: meio x, y e raios x, y (da missao: grama, agua, pedra, fogo); a do meio floresce no fim
const COPAS = [[44, 104, 39, 27], [162, 100, 39, 27], [62, 55, 40, 29], [146, 53, 40, 29]], MEIO = [104, 34, 41, 28]
const copaEm = ([x0, y, rx, ry], cor, s, viva) => { const x = x0 + CX - 104
  const r = sorte(s), bolas = [[x, y, ry * 0.86]]; for (let i = 0; i < 9; i++) { const a = i / 9 * 6.283; bolas.push([x + Math.cos(a) * rx * 0.62, y + Math.sin(a) * ry * 0.42, ry * 0.56]) }
  const c = folhagem({ W, H, CX: x, s, cor, r, copa: bolas, passo: [15, 9], raio: [9.5, 2.5], inicio: 9 })
  if (viva) { const pos = []; for (let i = 0; i < 300 && pos.length < 9; i++) { const u = x + (r() - 0.5) * rx * 1.6 | 0, v = y + (r() - 0.5) * ry * 1.4 | 0; if (c.tem(u, v) && c.tem(u + 4, v + 4) && pos.every(([a, b]) => Math.hypot(a - u, b - v) > 11)) pos.push([u, v]) } // florzinhas
    for (const [u, v] of pos) c.grade(u, v, ".a.\nama\n.b.", { a: "#ffe3ee", b: "#d97ba6", m: "#ffd95e" }) }
  else for (let i = 0; i < 4; i++) { let u = x + (r() - 0.5) * rx * 1.2, v = y + (r() - 0.6) * ry; for (let j = 0; j < 9 + r() * 6; j++) { if (c.tem(u, v) && c.tem(u + 2, v + 2)) c.p(u, v, cor[1]); u += (r() - 0.42) * 2; v += 1 } } // rachas na pedra
  return c }
function tronco(cor, pedra) {
  const t = new Tela(W, H), r = sorte(77)
  // galho = discos que afinam; o tom vem do lado (luz da esquerda)
  const galho = (x0, y0, x1, y1, a, b, curva) => { const c = Math.hypot(x1 - x0, y1 - y0); let nx = -(y1 - y0) / c, ny = (x1 - x0) / c; if (nx * 0.7 + ny * 0.7 < 0) { nx = -nx; ny = -ny }
    for (let i = 0; i <= 90; i++) { const u = i / 90, x = CX - 104 + x0 + (x1 - x0) * u + Math.sin(u * 3.14) * curva, y = y0 + (y1 - y0) * u, m = a + (b - a) * u
    for (let j = -m; j <= m; j++) for (let k = -m; k <= m; k++) if (j * j + k * k <= m * m) { const l = (k * nx + j * ny) / m, f = Math.sin(l * m * 1.3 + u * 2); t.p(x + k, y + j, cor[l < -0.5 ? 4 : l < 0.1 ? (f > 0.8 ? 4 : 3) : l < 0.55 ? (f > 0.8 ? 1 : 2) : 1]) } } }
  galho(99, 144, 50, 108, 6, 4, -5); galho(110, 142, 158, 104, 6, 4, 5)
  for (let y = 116; y <= PE; y++) { const v = (y - 98) / (PE - 98), pe = Math.max(0, v - 0.6) / 0.4, m = 16 - Math.sin(v * 2.6) * 2 + pe ** 2.2 * 34, bal = Math.sin(v * 3.2) * 2
    for (let x = Math.ceil(CX + bal - m); x <= CX + bal + m; x++) { const u = (x - CX - bal) / m, raiz = Math.abs(Math.sin(u * 5.2 + 0.5)); if (pe > 0.72 && raiz < (pe - 0.72) * 1.5) continue
      const fib = Math.sin(u * 15 + Math.sin(y * 0.09 + u * 2) * 1.5) // veios que abrem nas raizes
      let k = u < -0.62 ? 4 : u < -0.1 ? 3 : u < 0.5 ? 2 : 1; if (fib > 0.86 && k < 4) k++; else if (fib < -0.84) k--; t.p(x, y, cor[Math.max(1, k)]) } }
  galho(97, 126, 64, 58, 10, 5, -3); galho(112, 126, 144, 58, 10, 5, 3); galho(104, 122, 104, 66, 6, 4, 2)
  if (pedra) for (const [x, y, n] of [[100, 172, 13], [124, 124, 10], [121, 168, 16]]) { let a = x, b = y; for (let i = 0; i < n; i++) { t.p(a, b, cor[0]); t.p(a + 1, b, cor[4]); a += r() < 0.5 ? 1 : r() < 0.4 ? -1 : 0; b++ } }
  t.contorno(cor[0]); return t }
// oco em forma de coracao: cada Guardiao acorda mais brilho
const CORACAO = "..kkk...kkk..\n.kaaak.kaaak.\nkabbaakaabbak\nkabcbaaabcbak\nkabbbbbbbbbak\nkaabbbbbbbaak\n.kaabbbbbaak.\n..kaabbbaak..\n...kaabaak...\n....kaaak....\n.....kak.....\n......k......"
const BRILHO = [{ a: "#241626", b: "#2f1c30", c: "#3a2238" }, { a: "#3d1526", b: "#5c1a32", c: "#8f2440" }, { a: "#5c1a32", b: "#a02a42", c: "#d8485a" }, { a: "#8f2440", b: "#c8324a", c: "#f08a6a" }, { a: "#b02c46", b: "#e86a5c", c: "#ffd08a" }, { a: "#d8485a", b: "#ffa06a", c: "#fff3d6" }]
const previa = new Tela(W * 3, H * 2)
for (let n = 0; n <= 5; n++) {
  const cor = n === 5 ? MADEIRA : PEDRA, t = tronco(cor, n < 5)
  const copas = [copaEm(MEIO, n === 5 ? FINAL : PEDRA, 5, n === 5), ...[2, 3, 0, 1].map((i) => copaEm(COPAS[i], n > i ? VIVA[i] : PEDRA, 10 + i * 7, n > i))]
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (t.tem(x, y) && copas.some((c) => !c.tem(x, y) && [2, 4, 6].some((k) => c.tem(x, y - k)))) t.p(x, y, cor[1]) // copa escurece os galhos
  copas.forEach((c) => t.cola(c, 0, 0))
  t.grade(CX - 7, 146, CORACAO, { k: cor[0], ...BRILHO[n] })
  if (n > 2) for (const [x, y] of [[-12, 151], [9, 149], [-9, 160], [8, 159]]) t.p(CX + x, y, BRILHO[n].b) // luz que escapa
  for (let y = 180; y < H; y++) for (let x = 0; x < W; x++) if (!t.tem(x, y) && ((x - CX - 4) / 84) ** 2 + ((y - 192) / 13) ** 2 < 1) { t.p(x, y, "#16301f"); t.d[(y * W + x) * 4 + 3] = 72 }
  t.salva(`${process.argv[2]}/tree_${n}.png`); previa.cola(t, (n % 3) * W, (n / 3 | 0) * H) }
if (process.argv[3]) previa.ampliada(2).salva(process.argv[3])
