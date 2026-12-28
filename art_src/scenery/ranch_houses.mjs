// Galinheiro e celeiro por fora, prontos e em obra, em pixel fino. node ranch_houses.mjs <raiz do projeto> [previa.png]
// Medidas dos desenhos antigos em dobro (porta no meio da base), com G de folga dos lados para a sombra.
import { Tela, acaso, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const R = process.argv[2], G = 12, { TOM } = P, lim = (k) => Math.max(1, Math.min(5, Math.round(k)))
const PALHA = ["#4a3014", "#80571e", "#a97c2c", "#cda042", "#e8c464", "#f8e49c"], BRANCO = ["#5c4a44", "#a08c78", "#c8b698", "#e6d8b8", "#f8efd4", "#fffbec"], VERM = ["#3a1018", "#6a1e28", "#8c2c32", "#ac3e3e", "#c8584e", "#e27c68"]
/** Telhado de palha: feixes compridos em camadas, com a ponta desfiada. */
function palha(t, a, b, s, camada = 18) { const H = b[2] - a[2]
  for (let q = Math.ceil(H / camada) - 1; q >= 0; q--) { const y0 = a[2] + q * camada, fim = Math.min(b[2], y0 + camada)
    for (let x = b[0]; x <= b[1]; x++) { const pont = acaso(x >> 1, q, s) * 6 | 0, feixe = acaso(Math.floor((x + q * 5) / 7), q, s + 1)
      for (let y = y0; y < fim + pont; y++) { const f = Math.min(1, (y - a[2]) / H), x0 = a[0] + (b[0] - a[0]) * f, x1 = a[1] + (b[1] - a[1]) * f; if (x < x0 || x > x1) continue
        const v = (y - y0) / camada, fio = ruido(x * 3, y + q * 50, 6, s + 2); let l = 4.2 - v * 1.2 + (feixe - 0.5) * 1.2 + (fio > 0.66 ? 0.9 : fio < 0.3 ? -0.9 : 0); if ((x + q * 5) % 7 === 0) l -= 1; if (q && y - y0 < 3) l -= 1; if (y >= fim + pont - 1) l = 2; if (x > x1 - (x1 - x0) * 0.17) l -= 0.9; t.p(x, y, PALHA[lim(l)]) } } }
  // cumeeira amarrada
  for (let x = a[0] - 5; x <= a[1] + 5; x++) for (let k = 0; k < 11; k++) { const m = (x - a[0] + 5) % 24, amarra = m > 9 && m < 13; if ((x < a[0] - 3 || x > a[1] + 3) && (k < 2 || k > 8)) continue; t.p(x, a[2] - 5 + k, amarra ? TOM.escura[m === 10 ? 4 : 2] : PALHA[lim(k < 2 ? 5 : k < 5 ? 4 : k < 8 ? 3 : 1.6 + acaso(x, k, s))]) } }
/** Fardo de feno. */
function fardo(t, x, y, w, h, s) { P.caixa(t, x, y, w, h, (i, j) => i === 0 || j === 0 || i === w - 1 || j === h - 1 ? PALHA[0] : j < h * 0.36 ? PALHA[lim(4.4 + ruido((x + i), (y + j) * 4, 5, s) - 0.5)] : (i === (w * 0.3 | 0) || i === (w * 0.7 | 0)) ? "#8c4a34" : PALHA[lim(3.1 + (ruido(x + i, (y + j) * 4, 5, s) - 0.5) * 3 - i / w)]) }
/** Quanto a parede do galinheiro cresceu (2026-12-27) para a porta dos personagens de 76 px. */
const E = 24
function galinheiro() {
  const t = new Tela(188 + G * 2, 172 + E), g = G
  t.oy = E; P.tabuas(t, g + 18, g + 169, 80 - E, 158, 4); P.viga(t, g + 14, 82 - E, 9, 78 + E, 3); P.viga(t, g + 165, 82 - E, 9, 78 + E, 6)
  P.base(t, g + 14, g + 173, 158, 171, 5)
  for (const x of [34, 128]) { P.caixa(t, g + x, 88, 27, 24, (i, j) => i === 0 || j === 0 || i === 26 || j === 23 ? TOM.escura[0] : i < 3 || j < 3 ? TOM.escura[4] : i > 23 || j > 20 ? TOM.escura[2] : i % 5 === 3 ? TOM.ferro[4] : j === 11 ? TOM.ferro[3] : j < 10 ? "#e8a848" : "#8a5a24"); P.caixa(t, g + x - 3, 112, 33, 4, (i, j) => TOM.escura[[5, 3, 2, 0][j]]) }
  // portinhola com rampa
  P.caixa(t, g + 32, 134, 30, 25, (i, j) => i === 0 || i === 29 || j === 0 ? TOM.escura[0] : i < 4 || j < 4 ? TOM.escura[4] : i > 25 ? TOM.escura[2] : j > 21 ? PALHA[3 + (i % 3 === 0)] : "#1c1210")
  for (let j = 0; j < 15; j++) for (let i = 0; i < 24; i++) t.p(g + 35 + i - j * 0.5, 156 + j, i === 0 || i === 23 ? TOM.tabua[0] : j % 5 === 0 ? TOM.tabua[5] : j % 5 === 1 ? TOM.tabua[1] : TOM.tabua[i < 12 ? 4 : 3])
  P.sombraEm(t, g + 14, g + 173, 80 - E, 14)
  P.porta(t, g + 74, 102 - E, 40, 58 + E, TOM.tabua, { s: 6 }); P.degrau(t, g + 64, g + 124, 162, 9)
  t.oy = 0; palha(t, [g + 26, g + 160, 9], [g, g + 187, 80], 7)
  // placa do ovo, pendurada no beiral
  P.caixa(t, g + 76, 74, 36, 26, (i, j) => (i < 2 || i > 33) && (j < 2 || j > 23) ? null : i === 0 || j === 0 || i === 35 || j === 25 ? TOM.escura[0] : i < 3 || j < 3 ? TOM.escura[5] : i > 32 || j > 22 ? TOM.escura[2] : ruido((g + i), j * 5, 8, 4) > 0.6 ? TOM.escura[4] : TOM.escura[3])
  for (let j = -8; j <= 8; j++) for (let i = -7; i <= 7; i++) { const m = j < 0 ? 5.4 + j * 0.22 : 5.8; const d = (i / m) ** 2 + (j / 8.2) ** 2; if (d <= 1) t.p(g + 94 + i, 87 + j, d > 0.8 ? "#b08c78" : (acaso(i >> 1, j >> 1, 5) < 0.12 && d < 0.6) ? "#e88a6c" : BRANCO[i * 0.6 + j * 0.8 < -2 ? 5 : i + j < 4 ? 4 : 3]) }
  t.contorno("#2b1712"); fardo(t, g + 134, 144 + E, 32, 24, 8); P.sombraChao(t, g - 4, g + 192, 154 + E, 180 + E); return t }
function celeiro() {
  const t = new Tela(236 + G * 2, 224), cx = G + 118, pts = [[0, 0], [50, 20], [92, 60], [118, 112]]
  const larg = (y) => { if (y < 0) return -1; for (let i = 1; i < 4; i++) if (y <= pts[i][1]) { const [a, b] = [pts[i - 1], pts[i]]; return a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) } return -1 }
  const topoEm = (d) => { d = Math.abs(d); for (let i = 1; i < 4; i++) if (d <= pts[i][0]) { const [a, b] = [pts[i - 1], pts[i]]; return a[1] + (b[1] - a[1]) * (d - a[0]) / (b[0] - a[0]) } return 999 }
  // parede de tabuas vermelhas
  const w = new Tela(t.w, t.h); P.tabuas(w, cx - 105, cx + 104, 0, 206, 9, VERM, 11)
  for (let y = 0; y < 206; y++) for (let x = cx - 105; x <= cx + 104; x++) if (y > topoEm(x - cx) + 8) { const i = (y * t.w + x) * 4; t.p(x, y, [w.d[i], w.d[i + 1], w.d[i + 2]]) }
  P.base(t, cx - 108, cx + 107, 204, 222, 6)
  P.viga(t, cx - 105, 100, 211, 9, 3, BRANCO); for (const x of [-107, 98]) P.viga(t, cx + x, 108, 10, 97, 5, BRANCO)
  // portao do palheiro, com feno
  P.caixa(t, cx - 26, 46, 52, 46, (i, j) => i === 0 || j === 0 || i === 51 || j === 45 ? BRANCO[0] : i < 5 || j < 5 ? BRANCO[5] : i > 46 || j > 40 ? BRANCO[3] : j < 22 - Math.sin(i * 0.16) * 5 + acaso(i, 2, 3) * 3 ? "#1c1012" : PALHA[lim(3.6 + (ruido(i * 2, j * 3, 5, 4) - 0.5) * 4 - i / 40)])
  P.viga(t, cx - 30, 92, 60, 5, 7, BRANCO); for (let i = 0; i < 9; i++) for (let k = 0; k < 3 + acaso(i, 1, 9) * 6; k++) t.p(cx - 20 + i * 5, 92 + k, PALHA[k ? 3 : 4])
  // roldana
  const F = TOM.ferro; P.caixa(t, cx - 2, 18, 4, 14, (i) => F[[5, 4, 2, 1][i]]); t.grade(cx - 4, 31, ".kkkk.\nkddddk\nkdkkdk\nkdkkdk\nkddddk\n.kkkk.", { k: F[0], d: F[4] }); for (let y = 37; y < 47; y++) t.p(cx + (y % 2 ? 0 : -1), y, "#c8a468")
  P.janela(t, cx - 92, 132, 28, 30, { C: BRANCO }); P.janela(t, cx + 64, 132, 28, 30, { C: BRANCO })
  // porta dupla em X
  P.caixa(t, cx - 44, 122, 88, 96, (i, j) => { if (i === 0 || j === 0 || i === 87) return BRANCO[0]; if (i < 7) return BRANCO[i < 3 ? 5 : i < 6 ? 4 : 2]; if (i > 80) return BRANCO[i < 83 ? 4 : i < 86 ? 3 : 1]; if (j < 8) return BRANCO[j < 3 ? 5 : j < 6 ? 4 : 1]
    const X = i < 44 ? i - 7 : i - 44, Y = j - 8, L = 37, H = 88; if (X === 0 || X === L - 1 || Y === H - 1) return VERM[0]
    if (X < 5 || X > L - 6 || Y < 5 || Y > H - 6 || Math.abs(Y - H / 2) < 3) return BRANCO[X === 4 || Y === 4 || X === L - 2 || Y === H - 2 || Math.floor(Y - H / 2) === 2 ? 1 : X === 1 || Y === 0 || Math.ceil(Y - H / 2) === -2 ? 5 : 4]
    const h2 = Y < H / 2 ? Y - 5 : Y - H / 2 - 3, n = H / 2 - 8, q = (X - 5) / (L - 11), z = h2 / n; const d = Math.min(Math.abs(q - z), Math.abs(1 - q - z)) * (L - 11); if (d < 2.2) return BRANCO[d < 1 ? 4 : 3]; if (d < 3.4) return VERM[0]
    return VERM[X % 8 === 0 ? 1 : ruido(X * 5, Y, 9, 5) > 0.6 ? 3 : 2] })
  for (const x of [-7, 3]) P.caixa(t, cx + x, 166, 4, 14, (i, j) => i === 0 || i === 3 || j === 0 || j === 13 ? F[0] : F[i === 1 ? 5 : 3])
  P.degrau(t, cx - 50, cx + 50, 216, 7); P.lampiao(t, cx - 61, 128); P.lampiao(t, cx + 51, 128)
  for (let y = 100; y < 124; y++) for (let x = cx - 105; x <= cx + 104; x++) if (Math.abs(x - cx) > 86) { const i = (y * t.w + x) * 4; if (y < topoEm(x - cx) + 24) for (let k = 0; k < 3; k++) t.d[i + k] *= 0.66 } // sombra do beiral
  // telhado: chapas ao longo da curva
  const C = ["#1c1f2c", "#363c50", "#50586e", "#6e788c", "#929cac", "#c4ccd4"]
  for (let x = cx - 118; x <= cx + 117; x++) { const d = x - cx, y0 = Math.round(topoEm(d)), g2 = Math.abs(d) < 50 ? 13 : Math.abs(d) < 92 ? 17 : 24
    for (let k = -2; k < g2; k++) { const y = y0 + k; let l = k < 1 ? 5 : k < g2 * 0.4 ? 4 : k < g2 * 0.7 ? 3 : 2; if (d > 0) l -= 1; const j = ((x - cx + 236 + (k * (d < 0 ? 0.5 : -0.5) | 0)) % 14 + 14) % 14; if (j === 0) l = 1; else if (j === 1 && l < 5) l += 1; if (k >= g2 - 2) l = 0; else if (k === g2 - 3) l = 1; t.p(x, y, C[Math.max(0, l)]) }
    for (let k = g2; k < g2 + 5; k++) if (t.tem(x, y0 + k)) { const i = ((y0 + k) * t.w + x) * 4; for (let c = 0; c < 3; c++) t.d[i + c] *= 0.62 } }
  // cata-vento nao cabe no topo: so' um remate de ferro
  P.caixa(t, cx - 6, 0, 12, 7, (i, j) => i === 0 || i === 11 || j === 6 ? C[0] : C[j < 2 ? 5 : i < 6 ? 4 : 3])
  t.contorno("#2a1016"); fardo(t, cx - 100, 194, 34, 26, 11); fardo(t, cx - 92, 172, 28, 23, 12); fardo(t, cx + 66, 196, 32, 24, 13); P.sombraChao(t, G - 6, G + 242, 206, 232); return t }
/** Obra: alicerce, armacao, tabuas ja' pregadas, escada e material. */
function obra(w, h, s) { const t = new Tela(w + G * 2, h), g = G, C = TOM.tabua, r = sorte(s), y1 = h - 14, vaos = w > 180 ? 3 : 2
  for (let y = y1 - 26; y < y1; y++) for (let x = g + 6; x < g + w - 6; x++) t.p(x, y, ["#5a3b25", "#7a5335", "#946948", "#a97f58"][lim(ruido(x, y * 2, 9, s) * 3 + 0.2) % 4])
  // parede de tras comecada
  P.tabuas(t, g + 10, g + (w / vaos | 0) - 2, 44, y1 - 24, s, C, 9)
  for (let q = 0; q < 3; q++) for (let x = g + 10; x < g + (w / vaos | 0); x += 9) if (acaso(x, q, s) < 0.4) for (let y = 40 + q; y < 44 + q * 8; y++) for (let i = 0; i < 9; i++) t.p(x + i, y, C[i === 0 ? 1 : 3])
  P.viga(t, g + 2, y1 - 30, w - 4, 7, s + 1, C)
  for (let i = 0; i <= vaos; i++) P.viga(t, g + 2 + Math.round((w - 12) * i / vaos), 14, 9, y1 - 12, s + i, C)
  P.viga(t, g - 2, 12, w + 4, 9, s + 5, C); P.viga(t, g + 2, 38 + (h > 130 ? 10 : 0), w - 4, 7, s + 6, C)
  for (const d of [1, -1]) for (let k = 0; k < 30; k++) for (let j = 0; j < 6; j++) t.p((d > 0 ? g + 12 : g + w - 14) + d * k, 50 - k * 0.95 + j, C[j === 0 ? 5 : j === 5 ? 0 : j > 3 ? 1 : 3]) // maos francesas
  P.base(t, g, g + w - 1, y1, h - 1, s + 2)
  // escada
  const ex = g + Math.round(w * 0.62); for (let y = 0; y < y1 + 6; y++) for (const q of [0, 17]) for (let i = 0; i < 4; i++) t.p(ex + q + i - y * 0.04, y, ["#e8c890", "#d0a868", "#a87c44", "#5a3c24"][i]); for (let y = 8; y < y1; y += 11) for (let i = 4; i < 17; i++) for (let j = 0; j < 3; j++) t.p(ex + i - y * 0.04, y + j, ["#f0d49c", "#c89c5c", "#5a3c24"][j])
  t.contorno("#2b1712")
  // pilha de tabuas, cavalete e saco
  for (let q = 0; q < 4; q++) P.caixa(t, g + 14 + q * 3, h - 14 - q * 6, 54 - q * 5, 7, (i, j) => j === 0 ? "#f0d49c" : j === 6 || i === 0 || i === 53 - q * 5 ? "#5a3c24" : i > 48 - q * 5 ? "#e8c890" : (i + q * 9) % 17 === 0 ? "#a87c44" : "#cfa468")
  const sx = g + w - 38; for (let j = 0; j < 20; j++) for (let i = 0; i < 24; i++) { const m = 9 + Math.sin(j / 19 * 3) * 3; if (Math.abs(i - 12) > m || (j < 2 && Math.abs(i - 12) > 5)) continue; t.p(sx + i, h - 22 + j, Math.abs(i - 12) > m - 1 || j === 19 || j === 0 ? "#4c4038" : j === 5 ? "#8a7a68" : i < 9 ? "#e4d8c0" : i < 16 ? "#ccbca0" : "#a8967c") }
  P.sombraChao(t, g - 6, g + w + 6, h - 18, h + 8); return t }
const cs = { coop_exterior: galinheiro(), barn_exterior: celeiro(), site_coop: obra(156, 116, 21), site_barn: obra(212, 140, 34) }
for (const [n, t] of Object.entries(cs)) t.salva(`${R}/art/farm/ranch/${n}.png`)
if (process.argv[3]) { const v = new Tela(900, 230); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); let x = 4; for (const t of Object.values(cs)) { v.cola(t, x, 226 - t.h); x += t.w + 4 } v.ampliada(2).salva(process.argv[3]) }
