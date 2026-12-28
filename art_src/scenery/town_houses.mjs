// Os 10 predios da vila em pixel fino. node town_houses.mjs <raiz do projeto> [previa.png]
// Medidas dos desenhos antigos em dobro: porta e placa ficam onde a cena espera (Door e SignLabel). G = folga dos lados.
import { Tela, ruido, sorte } from "./tela.mjs"
import * as P from "./house_parts.mjs"
const R = process.argv[2], G = 12, { TOM, caixa } = P, D = TOM.escura, F = TOM.ferro, K = TOM.pedra, g = G
/** Quanto as paredes e portas cresceram (2026-12-27) para os personagens de 76 px; em pixels do mundo e' a metade: SignLabel e fumaca das cenas subiram 14. */
const E = 28
const COR = {
  verde: ["#12301f", "#1f5230", "#2c6e3a", "#3d8b46", "#58a656", "#86c878"], mata: ["#0f2620", "#193f30", "#23543a", "#306b45", "#458656", "#6ea878"], ardosia: ["#161a28", "#28304a", "#38435f", "#4b5977", "#637490", "#8a9ab0"],
  rosa: ["#4a1026", "#821f3a", "#b02f4a", "#d1445a", "#e8687a", "#f79ca4"], laranja: ["#4a1f10", "#87401a", "#b15a22", "#d1762e", "#e79648", "#f8c07c"], palha: ["#3f2a12", "#7a5420", "#a0742c", "#c0923c", "#d8ae58", "#f0d088"],
  azul: ["#12203f", "#213c6c", "#2f5590", "#416fb0", "#5e8fca", "#90b8e2"], lilas: ["#2a2350", "#4a4186", "#6459a8", "#7f77c6", "#9f9bdc", "#c6c6f0"], marinho: ["#10182f", "#1f3054", "#2c4470", "#3c5b8c", "#5479aa", "#84a4cc"],
  vinho: ["#33101c", "#5e1f30", "#7e2f42", "#9c4354", "#b86068", "#d68a88"], ceu: ["#4a6072", "#7a97aa", "#97b3c4", "#b2cbd8", "#cde0e8", "#e8f4f8"], roxa: ["#231c30", "#463d58", "#5e546f", "#776d86", "#92899c", "#b5adb8"],
  agua: ["#0c2c34", "#17505a", "#227078", "#32909a", "#52b0b4", "#8cd4d0"], creme: ["#7c7280", "#c4bcc0", "#dcd6d4", "#eeeae2", "#f9f6ee", "#ffffff"], branca: ["#7c7280", "#b9b4bc", "#d6d2d4", "#ebe8e4", "#f7f4ee", "#ffffff"],
}
const nova = (w, h) => new Tela(w + G * 2, h)
const reboco = (t, x, y, w, h, s, C = TOM.reboco) => caixa(t, x, y, w, h, (i, j) => { const k = ruido(x + i, (y + j) * 1.6, 9, s); return k < 0.24 ? C[3] : k > 0.8 ? C[5] : C[4] })
/** Placa de madeira clara onde a cena escreve o nome (SignLabel); cx, cy = centro do texto. */
function placa(t, cx, cy, w, { C = TOM.palha, h = 18 } = {}) { const M = ["#5a3318", "#9a6a38", "#c89a5c", "#e2bb7e", "#efcf98", "#fbe6bc"], x = cx - (w >> 1), y = cy - (h >> 1)
  caixa(t, x, y, w, h, (i, j) => { const c = (i === 0 || i === w - 1) && (j === 0 || j === h - 1); if (c) return null; if (i === 0 || j === 0 || i === w - 1 || j === h - 1) return M[0]; if (j === 1) return M[5]; if (j === h - 2 || i === w - 2) return M[1]; return ruido((x + i), (y + j) * 6, 12, 5) > 0.66 ? M[3] : M[4] })
  for (const i of [4, w - 6]) for (const j of [4, h - 6]) { t.p(x + i, y + j, F[3]); t.p(x + i + 1, y + j, F[1]); t.p(x + i, y + j + 1, F[1]) } P.sombraEm(t, x + 1, x + w, y + h, 3, 0.7) }
/** Toldo listrado com babado. */
function toldo(t, x, y, w, h, A, B = COR.creme, L = 12) { for (let j = 0; j < h + 6; j++) { const f = Math.min(1, j / h), a = 5 * (1 - f); for (let i = Math.round(a); i < w - Math.round(a); i++) { const u = (i - w / 2) / (w / 2 - a) * w / 2 + w / 2, q = Math.floor(u / L), v = (u % L + L) % L, C = q & 1 ? B : A; if (j >= h) { if (Math.hypot(v - L / 2 + 0.5, (j - h) * 1.05) > L / 2 + 0.2) continue; t.p(x + i, y + j, C[j === h ? 2 : j > h + 3 ? 2 : 3]); continue }
  t.p(x + i, y + j, C[j < 2 ? 5 : v < 1.4 ? 2 : j > h - 3 ? 2 : j > h * 0.6 ? 3 : 4]) } } P.sombraEm(t, x + 3, x + w - 4, y + h + 6, 4, 0.72) }
/** Caixilho de vitrine com fundo aceso; `dentro(i, j)` pinta o que se ve. */
function vitrine(t, x, y, w, h, dentro, C = D) { caixa(t, x, y, w, h, (i, j) => { if (i === 0 || j === 0 || i === w - 1 || j === h - 1) return C[0]; if (i === 1 || j === 1) return C[4]; if (i === w - 2 || j === h - 2) return C[2]; if (i === 2 || j === 2) return "#a8702f"; const q = (i + j) % 46; return q < 3 ? "#fff3c0" : j < h * 0.34 ? "#fbe09a" : j > h * 0.8 ? "#dca050" : "#f3c86c" }); dentro(x + 3, y + 3, w - 6, h - 6); caixa(t, x - 3, y + h, w + 6, 4, (i, j) => C[j === 0 ? 5 : j === 3 ? 0 : 3]) }
const lenha = (t, x, y, r = 5) => { for (let j = -r; j <= r; j++) for (let i = -r; i <= r; i++) { const d = Math.hypot(i, j); if (d > r + 0.3) continue; t.p(x + i, y + j, d > r - 0.8 ? TOM.tronco[1] : d > r - 1.8 ? TOM.tronco[i + j < 0 ? 4 : 2] : Math.abs(d - r * 0.4) < 0.6 ? "#b98a54" : i + j < 0 ? "#f0cf98" : "#d9b078") } }
function barril(t, x, y, w = 20, h = 24, C = TOM.tabua) { for (let j = 0; j < h; j++) { const b = Math.round(Math.sin(j / (h - 1) * Math.PI) * 2); for (let i = -b; i < w + b; i++) { const u = (i + b) / (w + b * 2 - 1), aro = [3, 4, h - 5, h - 4].includes(j); let l = u < 0.12 ? 2 : u < 0.4 ? 5 : u < 0.7 ? 3 : 2; if (u > 0.9) l = 1; if (!aro && Math.floor(u * 6) !== Math.floor((u + 1 / (w + b * 2)) * 6)) l = 1; t.p(x + i, y + j, aro ? F[j % 2 ? l : Math.max(1, l - 1)] : j === 0 ? C[5] : C[l]) } } }
const caixote = (t, x, y, w, h, frutas) => { frutas(x, y); caixa(t, x, y, w, h, (i, j) => { const C = TOM.tabua; if (i === 0 || i === w - 1 || j === h - 1) return C[0]; if (i < 3 || i > w - 4) return C[i < 3 ? 4 : 2]; return j % 6 === 0 ? C[5] : j % 6 === 5 ? C[0] : C[3] }) }
const fruta = (t, x, y, C) => t.grade(x, y, "..v...\n.abb..\nabbbbc\nbbbbcc\nbbbbcc\n.bccc.", { v: "#3f7a38", a: C[0], b: C[1], c: C[2] })
const VERM = ["#ff9c86", "#d8433f", "#982c3c"], LAR = ["#ffd08a", "#ee8a36", "#b0561e"], VERD = ["#c8ec98", "#6fb35a", "#3f7a38"], AMAR = ["#fff3b0", "#f2c84c", "#b98430"]
const pote = (t, x, y, c, h = 9) => caixa(t, x, y - h, 6, h, (i, j) => j < 2 ? (i === 0 || i === 5 ? null : "#8a5a34") : i === 0 || i === 5 || j === h - 1 ? c[2] : i === 1 ? c[0] : c[1])

function venda() { const t = nova(224, 176 + E), W = COR.vinho
  t.oy = E; reboco(t, g + 10, 94 - E, 204, 46 + E, 4); P.tabuas(t, g + 10, g + 213, 140, 168, 3, W); P.viga(t, g + 8, 137, 208, 5, 2)
  for (const x of [6, 116, 210]) P.viga(t, g + x, 94 - E, 8, 74 + E, x); P.base(t, g + 4, g + 219, 168, 176, 5); P.sombraEm(t, g + 2, g + 221, 96 - E, 10)
  vitrine(t, g + 20, 98, 90, 56, (x, y, w, h) => { caixa(t, x, y + 20, w, 3, (i, j) => D[j ? 2 : 5]); [VERM, VERD, AMAR, ["#a8d0ff", "#4a7fc8", "#2c4a8a"], LAR, VERM, VERD, ["#ecc6ff", "#a068c8", "#643a90"], AMAR].forEach((c, k) => pote(t, x + 4 + k * 9, y + 20, c, 8 + (k * 5) % 4))
    for (let k = 0; k < 13; k++) fruta(t, x + 1 + k * 6.3, y + h - 9 - (k % 3 === 1 ? 2 : 0), [LAR, LAR, VERM, VERM, AMAR, VERD][Math.floor(k / 2.2) % 6]) }, TOM.tabua)
  P.floreira(t, g + 18, 149, 94, 21); toldo(t, g + 14, 84, 102, 14, COR.rosa)
  P.porta(t, g + 145, 124 - E, 34, 44 + E, TOM.tabua, { vidro: true, s: 5 }); placa(t, g + 166, 108 - E, 84); P.degrau(t, g + 138, g + 188, 169, 7); P.lampiao(t, g + 187, 110)
  // guirlanda
  for (let a = 0; a < 40; a++) { const u = a / 40 * 6.283, r = 5 + (a % 3 === 0 ? 1 : 0); t.p(g + 162 + Math.cos(u) * r, 129 + Math.sin(u) * r, ["#2f6b35", "#6fb35a", "#3f7a38"][a % 3]) } t.grade(g + 160, 133, "aa.aa\n.aba.\nb...b", { a: "#e0504a", b: "#982c3c" })
  caixote(t, g + 186, 152, 24, 16, (x, y) => { for (let k = 0; k < 4; k++) fruta(t, x + 1 + k * 5, y - 4 - (k % 2) * 2, VERM) })
  t.oy = 0; P.telhado(t, [g + 26, g + 198, 14], [g, g + 223, 90], COR.verde, 7); t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 234, 160 + E, 184 + E); return t }

function ferraria() { const t = nova(208, 180 + E), C = COR.roxa
  t.oy = E; P.pedras(t, g + 8, g + 199, 98 - E, 172, 9, { C }); for (const x of [4, 196]) P.viga(t, g + x, 98 - E, 8, 74 + E, x); P.base(t, g + 2, g + 205, 172, 180, 4); P.sombraEm(t, g + 2, g + 205, 100 - E, 9)
  // boca da forja
  P.pedras(t, g + 14, g + 79, 98, 172, 22, { C: K, h: 10, w: 16 }); caixa(t, g + 22, 118, 50, 40, (i, j) => { const cx = Math.abs(i - 24.5), arco = j < 14 && Math.hypot(cx / 25, (14 - j) / 14) > 1; if (arco) return null; if (cx > 22.5 || (j < 14 && Math.hypot(cx / 22.5, (14 - j) / 11.5) > 1)) return "#17121a"; const n = ruido(i, j * 0.6, 7, 3) * 20 + ruido(i * 2, j, 5, 4) * 8 - cx * 0.35, h = 40 - j; return j > 35 ? (ruido(i, j, 3, 8) > 0.5 ? "#ffb04a" : "#8a2a1c") : h < n * 0.55 ? "#fff0a4" : h < n * 0.9 ? "#ffcf56" : h < n * 1.25 ? "#f58f2c" : h < n * 1.6 ? "#c84c20" : j < 8 ? "#38161a" : "#5c201c" })
  P.degrau(t, g + 12, g + 82, 158, 7); caixa(t, g + 18, 112, 58, 4, (i, j) => F[j === 0 ? 5 : j === 3 ? 0 : 3])
  P.porta(t, g + 115, 128 - E, 34, 44 + E, COR.vinho, { s: 7 }); placa(t, g + 132, 110 - E, 96); P.lampiao(t, g + 95, 114); P.degrau(t, g + 106, g + 158, 173, 7)
  // bigorna no cepo
  caixa(t, g + 166, 154, 20, 18, (i, j) => { const T = TOM.tronco; return i === 0 || i === 19 || j === 17 ? T[0] : j < 3 ? "#d9b078" : ruido((i) * 5, j, 9, 3) > 0.6 ? T[2] : T[i < 7 ? 4 : i > 14 ? 2 : 3] })
  t.grade(g + 158, 139, "......kkkkkkkkkkkkkkkkkkkkkkkk\nkkkkkkeeeeeeeeeeeeeeeeeeeeeeek\nkeeeeedddddddddddddddddddddddk\n.kkddddddddddddddddddddddcccck\n...kkccccccccccccccccccccbbkk.\n.....kkbbbbbbbbbbbbbbbbbkkk...\n.......kkkbccccccccbbkkk......\n.........kbccccccccbbk........\n.........kbcddccccbbbk........\n........kbccddcccccbbbk.......\n......kkbccddddcccccbbbkk.....\n.....kbccccccccccccccbbbbk....\n.....kaaaaaaaaaaaaaaaaaaak....\n.....kkkkkkkkkkkkkkkkkkkkk....", { k: F[0], a: F[1], b: F[2], c: F[3], d: F[4], e: "#e2e6ee" })
  t.oy = 0; P.telhado(t, [g + 24, g + 184, 26], [g, g + 207, 92], COR.ardosia, 17, { musgo: 0.06 }); P.chamine(t, g + 26, 0, 40, 64, 12); caixa(t, g + 32, 0, 28, 3, () => "#17121a")
  t.contorno("#1f1420"); P.sombraChao(t, g - 8, g + 218, 164 + E, 188 + E); return t }

function hospital() { const t = nova(224, 208 + E), B = COR.branca, Z = COR.rosa
  t.oy = E; reboco(t, g + 10, 114 - E, 204, 66 + E, 6, B); P.tabuas(t, g + 10, g + 213, 178, 200, 5, COR.ceu); caixa(t, g + 10, 174, 204, 4, (i, j) => Z[j === 0 ? 5 : j === 3 ? 1 : 4])
  for (const x of [6, 210]) P.viga(t, g + x, 114 - E, 8, 86 + E, x, B); P.base(t, g + 4, g + 219, 200, 208, 5); P.sombraEm(t, g + 2, g + 221, 118 - E, 9)
  t.oy = 0; P.telhado(t, [g + 24, g + 200, 22], [g, g + 223, 112], Z, 11)
  // frontao
  for (let y = 6; y < 122; y++) { const m = y < 46 ? 12 + (y - 6) * 1.35 : 66; for (let x = Math.round(112 - m); x <= 112 + m - 1; x++) { const e = Math.min(x - (112 - m), 112 + m - 1 - x), v = y % 10; t.p(g + x, y, e < 1 ? Z[0] : e < 5 || (y < 46 && e < 8) ? Z[x < 112 ? 4 : 2] : v === 9 ? B[1] : v === 0 ? B[5] : x > 160 ? B[3] : B[4]) } }
  caixa(t, g + 98, 2, 28, 7, (i, j) => Z[j === 0 ? 5 : j === 6 ? 0 : 3]); P.viga(t, g + 44, 116, 136, 6, 3, Z)
  for (let j = -21; j <= 21; j++) for (let i = -21; i <= 21; i++) { const d = Math.hypot(i, j); if (d > 21) continue; t.p(g + 112 + i, 50 + j, d > 20 ? Z[0] : d > 17 ? Z[i + j < 0 ? 5 : 3] : d > 16 ? Z[1] : i + j < -9 ? "#ffffff" : "#fff4dc") }
  for (let j = -9; j <= 10; j++) for (let i = -11; i <= 11; i++) { const u = Math.abs(i), d = j < 0 ? Math.hypot(u - 5, j + 3) - 5.8 : u + j - 10.4; if (d > 0 && !(j < 0 && j > -4 && u < 10.6)) continue; t.p(g + 112 + i, 51 + j, d > -1.2 ? Z[1] : i < -3 && j < -2 ? "#ffc4c4" : i > 5 || j > 5 ? Z[2] : Z[3]) }
  placa(t, g + 112, 88, 104)
  t.oy = E; for (const x of [26, 162]) { P.janela(t, g + x, 120, 36, 32, { C: ["#5a2438", "#8a3a50", "#c87a88", "#e8a8ae", "#f8d0d0", "#ffecea"], flores: x }); caixa(t, g + x + 3, 123, 30, 12, (i, j) => { const e = Math.min(i, 29 - i); return e < 10 - j * 0.6 ? (i % 4 === 0 ? "#d87898" : "#f4a8c0") : null }) }
  // portas de vidro
  P.degrau(t, g + 70, g + 154, 201, 7); caixa(t, g + 80, 142 - E, 64, 58 + E, (i, j) => { if (i === 0 || j === 0 || i === 63) return F[0]; if (i < 4 || i > 59 || j < 4) return B[i > 59 ? 2 : 4]; if (i === 31 || i === 32) return F[i - 30]; const u = i < 32 ? i - 4 : i - 33; if (j > 44 + E) return j === 45 + E ? F[3] : u < 2 ? B[5] : B[3]; if (u === 0 || u === 26 || j === 4) return F[3]; const q = (u + j) % 34; return q < 4 ? "#eafaff" : q > 8 && q < 10 ? "#c8ecfa" : j < 36 ? "#8fd0ee" : "#6fb8e0" })
  for (const x of [106, 114]) caixa(t, g + x, 156, 3, 14, (i, j) => j === 0 || j === 13 ? "#8a5a24" : ["#fff0a4", "#e8b848", "#a87028"][i]); toldo(t, g + 72, 122 - E, 80, 14, COR.rosa, B, 10)
  P.floreira(t, g + 14, 196, 54, 21, true); P.floreira(t, g + 156, 196, 54, 34, true)
  t.oy = 0; t.contorno("#3a1426"); P.sombraChao(t, g - 8, g + 234, 192 + E, 216 + E); return t }

function moveis() { const t = nova(192, 180 + E), L = COR.laranja
  t.oy = E; reboco(t, g + 8, 98 - E, 176, 50 + E, 12); P.tabuas(t, g + 8, g + 183, 146, 172, 6); P.viga(t, g + 6, 143, 180, 5, 4); for (const x of [4, 88, 180]) P.viga(t, g + x, 98 - E, 8, 74 + E, x); P.base(t, g + 2, g + 189, 172, 180, 5); P.sombraEm(t, g + 2, g + 189, 100 - E, 9)
  vitrine(t, g + 18, 104, 66, 58, (x, y, w, h) => { // cama arrumada e abajur
    caixa(t, x + 4, y + h - 27, 5, 26, (i) => D[[5, 3, 3, 2, 0][i]]); caixa(t, x + 38, y + h - 18, 5, 17, (i) => D[[5, 3, 3, 2, 0][i]]); caixa(t, x + 9, y + h - 15, 29, 10, (i, j) => j < 2 ? COR.azul[5] : i % 7 === 0 ? COR.azul[2] : COR.azul[j > 7 ? 2 : 3]); caixa(t, x + 9, y + h - 19, 10, 6, (i, j) => j === 5 || i === 9 ? "#c8c4d0" : "#ffffff"); caixa(t, x + 9, y + h - 5, 29, 3, (i, j) => D[j ? 2 : 4])
    caixa(t, x + 47, y + h - 13, 11, 12, (i, j) => j === 0 ? TOM.tabua[5] : i === 0 || i === 10 || j === 6 ? TOM.tabua[0] : TOM.tabua[3]); t.grade(x + 47, y + h - 26, "...aaaa...\n..aabbbb..\n..abbbbb..\n.aabbbbbc.\n.abbbbbbc.\naabbbbbbcc\n....kk....\n....kk....\n....kk....\n...kkkk...\n..kkkkkk..", { a: "#fffbe0", b: "#ffd97a", c: "#d89a3c", k: D[1] }) }, TOM.tabua)
  toldo(t, g + 12, 88, 78, 14, L, COR.creme, 11); P.porta(t, g + 103, 126 - E, 34, 46 + E, TOM.porta, { vidro: true, s: 5 }); placa(t, g + 136, 109 - E, 84); P.degrau(t, g + 96, g + 146, 173, 7); P.lampiao(t, g + 144, 112)
  // banquinho
  caixa(t, g + 152, 152, 26, 7, (i, j) => (i === 0 || i === 25) && (j === 0 || j === 6) ? null : COR.rosa[j === 0 ? 5 : j < 4 ? 3 : 1]); for (const x of [155, 172]) caixa(t, g + x, 159, 4, 13, (i) => D[[4, 3, 2, 0][i]]); caixa(t, g + 159, 164, 13, 2, (i, j) => D[j ? 1 : 3])
  t.oy = 0; P.telhado(t, [g + 24, g + 168, 18], [g, g + 191, 92], L, 19); P.mansarda(t, g + 74, 42, 44, 34, L, 5); t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 202, 164 + E, 188 + E); return t }

function marcenaria() { const t = nova(192, 184 + E), T = TOM.tronco, V2 = (50 + E) / 24
  t.oy = E; P.tabuas(t, g + 8, g + 183, 100 - E, 176, 21, T, 11); P.viga(t, g + 4, 100 - E, 184, 6, 2); for (const x of [4, 180]) P.viga(t, g + x, 100 - E, 8, 76 + E, x); P.base(t, g + 2, g + 189, 176, 184, 6); P.sombraEm(t, g + 2, g + 189, 102 - E, 9)
  P.janela(t, g + 16, 114, 34, 30, {}); // serrote pendurado
  t.grade(g + 56, 114, "..kkkk..\n.kabbck.\n.kakkck.\n.kakkck.\n.kabbck.\n..kddk..\n.kedddk.\n.kedddk.\n.kedddkk\n.kedddk.\n.kedddkk\n.kedddk.\n.kedddkk\n.kedddk.\n.kedddkk\n.kedddk.\n.kedddkk\n.kedddk.\n.kedddkk\n.kkkkkk.", { k: F[0], a: TOM.tabua[5], b: TOM.tabua[3], c: TOM.tabua[2], d: F[4], e: "#e2e6ee" })
  // portas de celeiro com X
  caixa(t, g + 68, 122 - E, 56, 54 + E, (i, j) => i < 4 || i > 51 || j < 4 ? D[i === 0 || j === 0 || i === 55 ? 0 : i < 4 || j < 4 ? 4 : 2] : null); for (const f of [0, 1]) caixa(t, g + 72 + f * 24, 126 - E, 24, 50 + E, (i, j) => { const C = TOM.tabua; if (i === 0 || i === 23 || j === 0) return C[0]; if (i < 4 || i > 19 || j < 4 || j > 45 + E) return C[i < 2 || j < 2 ? 5 : i === 19 || j === 45 + E ? 1 : 4]; const d = Math.min(Math.abs(i * V2 - j), Math.abs((23 - i) * V2 - j)); return d < 2 ? C[5] : d < 4 ? C[3] : d < 5 ? C[0] : i % 6 === 0 ? C[0] : C[2] })
  for (const x of [91, 97]) caixa(t, g + x, 138, 4, 9, (i, j) => j === 0 || j === 8 || i === 3 ? "#8a5a24" : i ? "#e8b848" : "#fff0a4")
  placa(t, g + 96, 107 - E, 112); P.degrau(t, g + 64, g + 128, 177, 7); P.lampiao(t, g + 128, 110)
  for (const [n, y] of [[3, 170], [2, 160], [1, 150]]) for (let k = 0; k < n; k++) lenha(t, g + 150 - n * 5.5 + k * 11 | 0, y); for (let k = 0; k < 3; k++) for (let j = 0; j < 62 - k * 7; j++) for (let i = 0; i < 6; i++) t.p(g + 166 + k * 6 + i + (62 - j) * 0.06, 175 - j, i === 0 ? "#f0cf98" : i === 5 ? "#8a5a34" : ruido(i * 5, j + k * 40, 9, 3) > 0.62 ? "#c08a54" : "#d9a86c")
  t.oy = 0; P.telhado(t, [g + 22, g + 170, 18], [g, g + 191, 94], COR.mata, 23, { musgo: 0.1 })
  // serra circular na empena
  caixa(t, g + 78, 36, 36, 36, (i, j) => i === 0 || j === 0 || i === 35 || j === 35 ? D[0] : i < 3 || j < 3 ? D[5] : i > 32 || j > 32 ? D[2] : TOM.reboco[ruido(i, j * 3, 8, 2) > 0.6 ? 3 : 4]); for (let j = -14; j <= 14; j++) for (let i = -14; i <= 14; i++) { const d = Math.hypot(i, j), a = (Math.atan2(j, i) / 6.283 + 1) * 14 % 1; if (d > 11 + a * 2.6) continue; t.p(g + 96 + i, 54 + j, d > 10.4 + a * 2 ? F[1] : d < 1.6 ? F[0] : d < 4 ? F[2] : d < 5 ? F[1] : i + j < -5 ? "#e2e6ee" : i + j > 8 ? F[3] : F[4]) }
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 202, 168 + E, 192 + E); return t }

function taverna() { const t = nova(224, 208 + E), V = COR.vinho
  t.oy = E; reboco(t, g + 10, 116 - E, 204, 84 + E, 14); P.viga(t, g + 6, 176, 212, 7, 2, V); P.viga(t, g + 6, 114 - E, 212, 6, 3, V); for (const x of [6, 74, 142, 210]) P.viga(t, g + x, 116 - E, 8, 84 + E, x, V)
  for (const [a, b] of [[16, 1], [190, -1]]) for (let k = 0; k < 17; k++) for (let i = 0; i < 6; i++) t.p(g + a + (b > 0 ? k : 17 - k) + i, 183 + k, V[[1, 5, 4, 3, 2, 0][i]]); P.base(t, g + 4, g + 219, 200, 208, 5); P.sombraEm(t, g + 2, g + 221, 120 - E, 9)
  for (const x of [22, 158]) P.janela(t, g + x, 120, 44, 34, { flores: x, C: V })
  P.porta(t, g + 92, 146 - E, 40, 54 + E, V, { vidro: true, dupla: true, s: 8 }); placa(t, g + 112, 127 - E, 96, { h: 20 }); P.lampiao(t, g + 78, 134); P.lampiao(t, g + 136, 134); P.degrau(t, g + 82, g + 142, 201, 7); barril(t, g + 154, 176); barril(t, g + 178, 180, 16, 20); barril(t, g + 34, 180, 16, 20)
  t.oy = 0; P.telhado(t, [g + 26, g + 198, 24], [g, g + 223, 110], COR.palha, 29, { musgo: 0.08 }); P.chamine(t, g + 164, 2, 32, 48, 14); P.mansarda(t, g + 84, 60, 56, 38, COR.palha, 7)
  // caneca pendurada na ponta da viga
  t.grade(g + 199, 126, "kkkkkkkkkk....\n....k..k......\n....k..k......\n.kwwwwwwwwk...\nkwwwwwwwwwwkkk\nkawwbwwbwwckck\nkabbbbbbbbck.k\nkabbbbbbbbck.k\nkabbbbbbbbck.k\nkabbbbbbbbckck\nkabbbbbbbbckk.\nkabbbbbbbbck..\nkcccccccccck..\n.kkkkkkkkkk...", { k: D[0], w: "#fff8e4", a: "#ffe08a", b: "#e8a838", c: "#a86a24" })
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 234, 192 + E, 216 + E); return t }

function pesquisa() { const t = nova(224, 208 + E), A = COR.agua
  t.oy = E; reboco(t, g + 10, 112 - E, 204, 62 + E, 16); P.tabuas(t, g + 10, g + 213, 172, 200, 9); P.viga(t, g + 6, 169, 212, 5, 4); for (const x of [6, 74, 142, 210]) P.viga(t, g + x, 112 - E, 8, 88 + E, x, TOM.tabua); P.base(t, g + 4, g + 219, 200, 208, 5); P.sombraEm(t, g + 2, g + 221, 112 - E, 9)
  const vid = (x, f) => { caixa(t, g + x, 118, 40, 52, (i, j) => { const C = COR.vinho; if (i === 0 || j === 0 || i === 39 || j === 51) return C[0]; if (i < 3 || j < 3) return C[4]; if (i > 36 || j > 48) return C[2]; if (i === 19 || i === 20) return C[i === 19 ? 4 : 1]; const q = (i + j) % 30; return q < 3 ? "#d8fff4" : j < 24 ? "#7ce4d4" : "#4cbcb8" }); f(g + x, 166); caixa(t, g + x - 3, 170, 46, 4, (i, j) => TOM.tabua[j === 0 ? 5 : j === 3 ? 0 : 3]) }
  const frasco = (x, y, c) => t.grade(x, y - 15, "...kk....\n...ww....\n...ww....\n...ww....\n..wwww...\n.wwwwww..\n.waaaac..\nwabbbbbc.\nwabbbbbc.\nwabbbbbc.\nwbbbbbcc.\n.ccccc...", { k: "#8a5a34", w: "#eafffa", a: c[0], b: c[1], c: c[2] })
  vid(24, (x, y) => { frasco(x + 6, y + 3, VERM); frasco(x + 24, y + 3, AMAR) }); vid(160, (x, y) => { const r = sorte(6); for (const a of [6, 13, 24, 31]) for (let k = 0; k < 5; k++) { const h = 10 + r() * 9, l = (k - 2) * 1.8; for (let j = 0; j < h; j++) { const u = x + a + l * (j / h) ** 2; if (Math.abs(u - x - 19.5) > 1.4 && u < x + 36 && u > x + 3) t.p(u, y - j, ["#1f4a2a", "#2f6b35", "#4a8f42", "#86c866"][Math.min(3, j / h * 4 | 0)]) } } })
  P.porta(t, g + 94, 146 - E, 36, 54 + E, A, { vidro: true, s: 6 }); placa(t, g + 112, 130 - E, 92); P.lampiao(t, g + 80, 132); P.lampiao(t, g + 134, 132); P.degrau(t, g + 84, g + 140, 201, 7)
  t.oy = 0; P.telhado(t, [g + 22, g + 202, 40], [g, g + 223, 106], COR.marinho, 31)
  // cupula de latao com luneta
  const O = ["#4a2c12", "#8a5a24", "#b9812f", "#dca744", "#f2cb6a", "#fff0a8"], cx = g + 112, cy = 62; for (let y = 10; y < 66; y++) for (let x = -44; x <= 44; x++) { const v = (y - cy) / 50, u = x / 43; if (y < cy && u * u + v * v > 1) continue; if (y >= cy && Math.abs(u) > 1) continue; const lon = u / Math.sqrt(Math.max(0.02, 1 - Math.min(0.98, v * v))), k = (Math.asin(Math.max(-1, Math.min(1, lon))) / 3.14 + 0.5) * 9, e = k - Math.floor(k), luz = -u * 0.62 - v * 0.75 + 0.1; let l = luz > 0.66 ? 5 : luz > 0.36 ? 4 : luz > -0.02 ? 3 : 2; if (e < 0.08) l = Math.max(1, l - 2); if (Math.abs(x - 4) < 9) { t.p(cx + x, y, Math.abs(x - 4) > 7 ? O[1] : y < 30 ? "#2c4470" : "#1a2a4c"); if (Math.abs(x - 4) < 7 && ruido(x * 9, y * 9, 3, 6) > 0.94) t.p(cx + x, y, "#dce8ff"); continue } t.p(cx + x, y, O[l]) }
  P.caixa(t, cx - 48, 64, 96, 20, (i, j) => { if (i === 0 || i === 95 || j === 19) return D[0]; if (j < 3) return TOM.tabua[5 - j]; if (j > 16) return TOM.tabua[2]; const u = (i - 5) % 18; if (u > 3 && u < 14 && j > 5 && j < 15 && i > 6 && i < 90) return u === 4 || u === 13 || j === 6 ? D[1] : (u + j) % 11 < 2 ? "#fffbe0" : "#f7cf62"; return TOM.reboco[j > 14 ? 3 : 4] })
  // luneta
  for (let k = -6; k < 40; k++) { const x = cx + 8 + k * 0.86, y = 48 - k * 0.94, m = k > 30 ? 6 : k > 12 ? 4.6 : 3.4; for (let q = -m; q <= m; q += 0.5) t.p(x + q * 0.74, y + q * 0.68, Math.abs(q) > m - 0.7 ? F[0] : k === 12 || k === 30 || k === 31 ? "#e8b848" : q < -m * 0.3 ? "#e2e6ee" : q < m * 0.35 ? F[4] : F[2]) } for (let j = -5; j <= 5; j++) for (let i = -5; i <= 5; i++) { const a = (i * 0.74 + j * 0.68) / 6, b = (i * 0.68 - j * 0.74) / 3; if (a * a + b * b < 1) t.p(cx + 42 + i, 11 + j, a < -0.2 ? "#eafaff" : "#7cc4ee") }
  t.contorno("#1a1424"); P.sombraChao(t, g - 8, g + 234, 192 + E, 216 + E); return t }

/** Casa de toras (Rosa e Lia) ou de pedra e reboco (Tito e Joca). */
function casa(tipo) { const t = nova(192, 176 + E)
  t.oy = E; if (tipo === "a") { P.viga(t, g + 10, 95 - E, 172, 6, 2); P.troncos(t, g + 10, g + 181, 96 - E + 4, 168, 13); P.pontas(t, g + 4, 97 - 24, 168, -1); P.pontas(t, g + 177, 97 - 24, 168, 1) }
  else { reboco(t, g + 8, 96 - E, 176, 48 + E, 18); P.pedras(t, g + 8, g + 183, 140, 168, 15, { h: 9, w: 18 }); P.viga(t, g + 6, 137, 180, 5, 3); for (const x of [4, 62, 122, 180]) P.viga(t, g + x, 96 - E, 8, (x === 4 || x === 180 ? 72 : 44) + E, x) }
  P.base(t, g + 4, g + 187, 168, 176, 6); P.sombraEm(t, g + 2, g + 189, 96 - E, 11); const o = tipo === "a" ? {} : { venezianas: true }
  P.janela(t, g + (tipo === "a" ? 26 : 20), 102, 32, 30, { flores: tipo === "a" ? 5 : 11, ...o }); P.janela(t, g + (tipo === "a" ? 134 : 140), 102, 32, 30, { flores: tipo === "a" ? 8 : 14, ...o })
  P.porta(t, g + 78, 116 - E, 36, 54 + E, tipo === "a" ? TOM.tabua : COR.marinho, { vidro: tipo !== "a", s: 5 }); P.lampiao(t, g + 118, 108); P.degrau(t, g + 68, g + 124, 169, 7)
  if (tipo === "a") { P.floreira(t, g + 12, 170, 44, 41, true); P.floreira(t, g + 138, 170, 42, 52, true) } else { P.floreira(t, g + 132, 170, 46, 71, true); P.floreira(t, g + 14, 170, 46, 63, true) }
  t.oy = 0; P.telhado(t, [g + 22, g + 168, 12], [g, g + 191, 90], tipo === "a" ? COR.azul : COR.lilas, tipo === "a" ? 37 : 41, { musgo: tipo === "a" ? 0.1 : 0 }); P.chamine(t, g + 130, 0, 26, 38, tipo === "a" ? 16 : 18); if (tipo !== "a") P.mansarda(t, g + 52, 44, 44, 32, COR.lilas, 9)
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 202, 160 + E, 184 + E); return t }

/** Atelie do Valentim (2026-12-27): vitrine com manequins, varal de tecidos e a placa da tesoura. */
function atelie() { const t = nova(192, 180 + E), L = COR.vinho, Q = COR.creme, A = COR.agua, V = TOM.vermelha
  t.oy = E; reboco(t, g + 8, 98 - E, 176, 50 + E, 27, COR.branca); P.tabuas(t, g + 8, g + 183, 146, 172, 8, A); P.viga(t, g + 6, 143, 180, 5, 4, L); for (const x of [4, 92, 180]) P.viga(t, g + x, 98 - E, 8, 74 + E, x, L); P.base(t, g + 2, g + 189, 172, 180, 5); P.sombraEm(t, g + 2, g + 189, 100 - E, 9)
  vitrine(t, g + 16, 98, 72, 64, (x, y, w, h) => { // dois manequins vestidos e um chapeu no cabide
    const manequim = (cx, B, saia) => { const y0 = y + 12; caixa(t, cx - 1, y0 + 30, 3, h - 44, (i) => D[[4, 3, 1][i]]); caixa(t, cx - 6, y + h - 4, 13, 3, (i, j) => D[[5, 3, 1][j]]); caixa(t, cx - 2, y0 - 6, 5, 7, (i, j) => j < 2 && (i === 0 || i === 4) ? null : COR.palha[[5, 4, 4, 3, 2][i]])
      for (let j = 0; j < 38; j++) { const m = j < 3 ? 5 + j : j < 14 ? 8 - (j - 3) * 0.3 : saia ? 5 + (j - 14) * 0.36 : 6 + (j - 14) * 0.1; if (!saia && j > 30) break; for (let i = -Math.round(m); i <= Math.round(m); i++) { const u = (i + m) / (2 * m), dob = saia && j > 15 && (i + 40) % 5 === 0; t.p(cx + i, y0 + j, j === 14 || j === 15 ? (saia ? "#7a3a14" : B[1]) : B[dob ? 2 : u < 0.3 ? 5 : u < 0.68 ? 4 : 2]) } }
      if (!saia) { for (let j = 2; j < 30; j++) t.p(cx, y0 + j, B[1]); for (const j of [6, 11, 20, 25]) t.p(cx + 1, y0 + j, "#fff0a8") } }
    manequim(x + 14, COR.rosa, true); manequim(x + 38, COR.azul, false)
    caixa(t, x + 53, y + 22, 9, 6, (i, j) => j === 0 && (i < 1 || i > 7) ? null : V[j === 5 ? 1 : i < 4 ? 4 : 3]); caixa(t, x + 49, y + 28, 17, 3, (i, j) => V[[5, 3, 1][j]]); caixa(t, x + 57, y + 31, 2, h - 34, (i) => D[4 - i * 2]); caixa(t, x + 53, y + h - 4, 10, 3, (i, j) => D[[5, 3, 1][j]]) }, L)
  toldo(t, g + 10, 82, 84, 14, A, Q, 12)
  P.porta(t, g + 107, 126 - E, 34, 46 + E, L, { vidro: true, s: 5 }); placa(t, g + 136, 109 - E, 84); P.degrau(t, g + 100, g + 150, 173, 7); P.lampiao(t, g + 148, 112)
  // rolos de tecido num cesto
  for (const [x, h, C] of [[157, 26, COR.rosa], [164, 32, COR.lilas], [171, 23, COR.palha]]) caixa(t, g + x, 162 - h, 7, h + 4, (i, j) => j === 0 ? (i === 0 || i === 6 ? null : C[5]) : j < 3 ? (i === 3 ? D[1] : C[4]) : C[[4, 5, 4, 3, 3, 2, 1][i]])
  caixa(t, g + 154, 158, 27, 14, (i, j) => (i === 0 || i === 26) && j > 11 ? null : j === 0 ? COR.palha[5] : j === 13 ? COR.palha[0] : COR.palha[((i >> 2) + (j >> 1)) & 1 ? 3 : i > 20 ? 1 : 2]); P.floreira(t, g + 14, 170, 78, 33, true)
  t.oy = 0; P.telhado(t, [g + 24, g + 168, 18], [g, g + 191, 92], L, 47); P.mansarda(t, g + 28, 44, 44, 34, L, 5)
  // tesoura dourada na empena
  caixa(t, g + 112, 40, 40, 36, (i, j) => { const b = Math.min(i, j, 39 - i, 35 - j); return b === 0 ? D[0] : b < 3 ? D[i + j < 38 ? 5 : 2] : Q[4] }); const O = ["#6a3c14", "#a86a24", "#dca744", "#fff0a8"]
  for (const s of [-1, 1]) { for (let k = 0; k < 19; k++) for (let q = 0; q < 3; q++) if (k < 17 || q === 1) t.p(g + 132 + s * (k * 0.42 - 3.4) + q - 1, 62 - k, F[q === 0 ? 5 : q === 1 ? 4 : 2]); for (let j = -5; j <= 5; j++) for (let i = -5; i <= 5; i++) { const d = Math.hypot(i, j); if (d < 4.6 && d > 2.3) t.p(g + 132 + s * 5 + i, 66 + j, O[i + j < -2 ? 3 : i + j > 3 ? 1 : 2]) } } t.p(g + 132, 57, O[3])
  t.contorno("#2b1712"); P.sombraChao(t, g - 8, g + 202, 164 + E, 188 + E); return t }

const cs = { shop: venda(), smithy: ferraria(), hospital: hospital(), furniture_shop: moveis(), carpentry: marcenaria(), tavern: taverna(), lab: pesquisa(), house_a: casa("a"), house_b: casa("b"), atelier: atelie() }
for (const [n, t] of Object.entries(cs)) t.salva(`${R}/art/farm/buildings/${n}.png`)
if (process.argv[3]) { const v = new Tela(740, 964), L = Object.values(cs); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); L.forEach((t, i) => v.cola(t, 4 + (i % 3) * 246, 236 + Math.floor(i / 3) * 240 - t.h)); v.ampliada(2).salva(process.argv[3] + "/casas.png"); [0, 1, 2, 3].forEach((k) => v.recorte(0, k * 240, 740, 240).ampliada(3).salva(`${process.argv[3]}/casas${k}.png`)) }
