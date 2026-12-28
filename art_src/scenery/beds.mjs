// As 16 camas da loja em pixel fino: tira com frente, lado (cabeceira a' esquerda) e costas.
// Uso: node art_src/scenery/beds.mjs <pasta do jogo> [previa.png]
import { ruido } from "./tela.mjs"
import { AZUL, CREME, E, F, NOITE, OURO, ROXO, VERDE, VERM, W, Z, almofada, bola, caixa, grava, lim, madeira, poste, tira } from "./furniture_parts.mjs"
const O = {}
// ---- cobertores: (coluna, linha, tom, largura, altura) -> cor
const liso = (C) => (i, j, l) => C[lim(l + ((i * 2 + j) % 17 === 0 ? 0.8 : 0) - ((i * 2 + j) % 17 === 1 ? 0.7 : 0))]
const losango = (C, n = 10) => (i, j, l) => { const d = Math.abs((i + n * 4) % n - n / 2) + Math.abs((j + n * 4) % n - n / 2); return d < 2 ? C[5] : d === n / 2 ? C[lim(l - 1)] : C[lim(l)] }
const quadros = (C) => (i, j, l) => { const u = i % 7, v = j % 7; return C[lim(u === 0 || v === 0 ? l - 1.4 : u === 1 || v === 1 ? l + 1 : l)] }
const listras = (C, D) => (i, j, l) => { const u = j % 9; return u > 3 && u < 7 ? D[lim(l)] : u === 3 || u === 7 ? C[lim(l - 1.4)] : C[lim(l + 0.4)] }
/** Desenhinhos repetidos, alternando a cada fileira. */
const estampa = (C, D, des, pw = 10, ph = 9) => { const m = des.trim().split("\n").map((s) => s.trim()); return (i, j, l) => { const f = Math.floor((j + 1) / ph), u = (i + 1 + (f & 1) * (pw >> 1)) % pw, v = (j + 1) % ph, c = m[v]?.[u]; return c === "x" ? D[4] : c === "o" ? D[5] : c === "v" ? D[2] : C[lim(l)] } }
/** Um emblema dourado no meio, com barra em volta. */
const emblema = (C, D, forma) => (i, j, l, w, h) => { const x = Math.abs(i - (w - 1) / 2), y = Math.abs(j - (h - 1) / 2), b = Math.min(i, w - 1 - i, h - 1 - j); if (b === 2) return D[lim(l)]; const d = forma(x, y); return d < 1 ? D[lim(l + (d < 0.5 ? 1.4 : 0.4))] : C[lim(l)] }
const FLOR = ".x...\nxox..\n.x.v.\n..v..", FOLHA = "...xx\n.xxo.\n.xox.\nvxx..\nv....", PINHO = "..o..\n.xxx.\n..x..\n.xxx.\nxxxxx\n..v..", CRUZ = "..x..\n.xox.\n..x.."
/** Cama. o: C moldura, B bolas, q cobertor, L[argura], K comprimento a mais, D fundo a mais (de lado), tipo da cabeceira, pano do dossel. */
function cama(o) { const { C, B = C, q, L = 36, K = 28, D = 0, tipo = "tabua", pano, lencol = CREME } = o, H = 66 + K + (pano ? 26 : D ? 16 : 0), cw = 102, S = 36, Y = H - 64
  const arco = (i, w) => tipo === "real" || tipo === "casal" ? Math.round(9 * (1 - Math.cos((i / (w - 1) - 0.5) * 5.4)) / 2) : Math.round((Math.abs(i - (w - 1) / 2) * 20 / w) ** 2 * 0.03)
  return tira(cw, H, (t, v) => { const X = v === 1 ? 17 : (cw - L) >> 1, w = L - 10
    /** Cabeceira ou peseira vista de frente. */
    const cab = (y, n) => { if (tipo === "ferro") { for (let i = 4; i < w; i += 5) caixa(t, X + 5 + i, y + 3, 2, n - 6, (a) => C[a ? 2 : 4]); for (const j of [2, n - 7]) caixa(t, X + 4, y + j, w + 2, 3, (i, k) => C[[5, 3, 1][k]]); bola(t, X + L / 2 - 0.5, y + 2, 3, 3, B) } else caixa(t, X + 5, y + 1, w, n - 4, (i, j) => { const a = arco(i, w) - (tipo === "tabua" ? 0 : 6), k = j - Math.max(0, a); if (k < 0) return null; if (k === 0) return B[5]; if (k === 1) return B[3]; if (tipo !== "tabua" && k === 4 && i > 3 && i < w - 4) return C[1]; return C[lim(j === n - 5 ? 1 : i % 6 === 5 ? 1.6 : 3 + (ruido(i * 5, j, 9, 5) - 0.5) * 1.6)] })
      if (tipo === "real" || tipo === "casal") { const c = X + L / 2 - 0.5; if (tipo === "real") for (let i = -8; i <= 8; i++) for (let j = 0; j < 5; j++) if (j > Math.abs(i % 6 - (i < 0 ? -3 : 3)) - 1) t.p(c + i, y - 6 + j, B[lim(5 - j * 0.6 - i / 12)]); bola(t, c, y + 2, 3.2, 3.2, tipo === "real" ? VERM : B) } for (const x of [X, X + L - 5]) poste(t, x, y, 5, n, C, B) }
    const roupa = (x, y, a, b, f) => caixa(t, x, y, a, b, (i, j) => q(i, j, f(i, j), a, b))
    const cortina = (x, y, a, b, f = 0) => caixa(t, x, y, a, b, (i, j) => pano[lim(3.2 + Math.sin((i + f) * 1.25 + j * 0.03) * 1.5 - i / a * 0.8 - (j < 3 ? 1 : 0))]), sanefa = (x, y, a) => { caixa(t, x, y, a, 4, (i, j) => C[[5, 4, 3, 1][j]]); caixa(t, x + 1, y + 4, a - 2, 8, (i, j) => j > 4 + Math.abs((i % 8) - 3.5) * -0.8 + 3 ? null : pano[lim(j === 0 ? 1 : 4 - i / a - (i % 8 === 7 ? 2 : 0))]) }
    if (v === 1) { const f = D; madeira(t, X - 8, H - 14, 48 + S, 9, C, 4, 3); const topo = H - 48 - f
      madeira(t, X - 9, topo, 6, 46 + f, C, 5, 3); caixa(t, X - 10, topo - 3, 8, 4, (i, j) => B[j ? 4 : 5])
      caixa(t, X - 3, H - 36 - f, 39 + S, 23 + f, (i, j) => j > 17 + f ? lencol[j === 22 + f ? 1 : 3] : lencol[lim(4.6 - j / 30)]); caixa(t, X + 17, H - 38 - f, 19 + S, 27 + f, (i, j) => i < 5 ? lencol[lim(j < 16 + f ? 5 : 3)] : i === 5 ? q(0, 0, 1, 27, 19 + S) : q(j, i, j < 2 ? 5 : j < 17 + f ? 3.6 : 2.4, 27 + f, 19 + S))
      if (D) for (const j of [0, 24]) almofada(t, X - 1, H - 39 - f + j, 15, 21, CREME); else almofada(t, X - 1, H - 40, 15, 19, CREME)
      madeira(t, X + 36 + S, H - 32 - f, 6, 30 + f, C, 50, 3); caixa(t, X + 35 + S, H - 35 - f, 8, 4, (i, j) => B[j ? 4 : 5])
      if (pano) { madeira(t, X - 9, 6, 6, H - 10, C, 5, 3); cortina(X - 4, 12, 10, H - 24); caixa(t, X - 4, H - 34, 9, 2, () => OURO[4]); sanefa(X - 10, 2, 24) } return }
    if (v === 0) { const y = Y - K; if (pano) { cortina(X + 1, 10, L - 2, 34); caixa(t, X + 7, 20, L - 14, 26, (i, j) => pano[lim(1.4 + (i % 5 === 0 ? 0.8 : 0))]) } cab(y + (tipo === "real" ? 3 : 1), tipo === "real" ? 28 : 22)
      caixa(t, X + 2, y + 14, L - 4, 40 + K, (i) => lencol[lim(4.4 - i / 20)]); if (L > 40) for (const k of [0, 1]) almofada(t, X + 5 + k * 27, y + 14, 25, 14, CREME); else almofada(t, X + 5, y + 13, 26, 15, CREME)
      roupa(X + 1, y + 32, L - 2, 24 + K, (i) => 3.8 - i / L * 1.2 - (i > L - 5 ? 1 : 0)); caixa(t, X + 1, y + 27, L - 2, 5, (i, j) => lencol[lim(j === 4 ? 2 : 5 - i / 22)])
      if (tipo === "ferro") { for (let i = 4; i < w; i += 5) caixa(t, X + 5 + i, H - 14, 2, 10, (a) => C[a ? 2 : 4]); for (const j of [-15, -6]) caixa(t, X + 2, H + j, L - 4, 3, (i, k) => C[[5, 3, 1][k]]) } else caixa(t, X, H - 14, L, 11, (i, j) => j === 0 ? B[5] : C[lim(j === 10 ? 1 : 3.4 + (ruido(i, j * 5, 9, 4) - 0.5) * 2 - i / 40)]); if (tipo === "real") bola(t, X + L / 2 - 0.5, H - 9, 4, 3, B)
      for (const x of [X - 1, X + L - 4]) poste(t, x, H - 17, 5, 15, C, B)
      if (pano) { for (const k of [0, 1]) { const a = k ? X + L - 8 : X; cortina(a, 10, 8, 30, k * 2); caixa(t, a, 34, 8, 2, () => OURO[4]) } sanefa(X - 2, 2, L + 4) } return }
    // de costas: a peseira fica longe e a cabeceira na nossa frente
    const y = Y - K; roupa(X + 1, y + 10, L - 2, 28 + K, (i) => 3.8 - i / L * 1.2); caixa(t, X, y + 9, L, 5, (i, j) => C[lim(j === 0 ? 5 : j === 4 ? 1 : 3)]); for (const x of [X, X + L - 5]) bola(t, x + 2, y + 9, 2.6, 2.4, B); caixa(t, X + 1, H - 31, L - 2, 5, (i, j) => lencol[lim(j === 0 ? 5 : 4 - i / 22)]); caixa(t, X + 2, H - 26, L - 4, 8, () => lencol[3]); if (L > 40) for (const k of [0, 1]) almofada(t, X + 5 + k * 27, H - 27, 25, 11, CREME); else almofada(t, X + 5, H - 27, 26, 10, CREME)
    if (pano) { cortina(X, 12, L, H - 17); caixa(t, X, H - 24, L, 2, () => OURO[4]); for (const x of [X, X + L - 5]) caixa(t, x, H - 9, 5, 7, (i) => C[i ? 2 : 4]); sanefa(X - 2, 4, L + 4) } else cab(H - 22 - (tipo === "real" || tipo === "casal" ? 2 : 0), 19 + (tipo === "real" || tipo === "casal" ? 2 : 0)) }) }
const P = [...Array(6).keys()], OC = P.map((k) => ["#6a4430", "#8a5c3c", "#a87850", "#c49468", "#dcb084", "#f0cca4"][k])
for (const [n, o] of Object.entries({
  blue_diamond: { C: E, q: losango(AZUL) }, green: { C: E, q: liso(VERDE) }, red: { C: W, q: quadros(VERM) }, cream: { C: W, q: quadros(CREME) },
  iron_blue: { C: Z, q: estampa(AZUL, AZUL, CRUZ), tipo: "ferro" }, iron_purple: { C: F, q: liso(ROXO), tipo: "ferro" }, iron_violet: { C: F, B: OURO, q: estampa(ROXO, ROXO, FLOR), tipo: "ferro" },
  double_blue: { C: E, q: losango(AZUL, 16), L: 62, D: 26, tipo: "casal" }, royal: { C: E, B: OURO, q: emblema(VERM, OURO, (x, y) => { const d = x * 0.8 + y; return d < 6 ? 0 : d > 9 && d < 11 ? 0.8 : x > 13 && x < 24 && Math.abs(y - Math.abs(Math.sin(x / 3)) * 5) < 1.2 ? 0.8 : 2 }), L: 62, D: 26, tipo: "real" },
  leaf: { C: OC, q: estampa(VERDE, VERDE, FOLHA) }, cream_stripe: { C: W, q: listras(CREME, AZUL) }, pine: { C: OC, q: estampa([...VERDE.slice(0, 1), ...VERDE.slice(0, 5)], VERDE, PINHO, 10, 10) },
  canopy_cream: { C: W, q: estampa(ROXO, ROXO, CRUZ), pano: CREME }, canopy_dark: { C: F, B: OURO, q: liso(NOITE), pano: VERM },
  gold_green: { C: E, B: OURO, q: emblema(VERDE, OURO, (x, y) => (x + y) / 5) }, gold_star: { C: E, B: OURO, q: emblema(ROXO, OURO, (x, y) => (Math.sqrt(x) + Math.sqrt(y)) ** 2 / 8) },
})) O["furniture/bed_" + n] = cama(o)
grava(O, process.argv[2], process.argv[3])
