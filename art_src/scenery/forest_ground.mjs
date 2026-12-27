// Chao da floresta em pixel fino: terra, grama, musgo, folhas secas e mato alto.
// node forest_ground.mjs <raiz do projeto> [pasta de previa]
// Contorno da grama antiga; manchas de musgo e folhas das celulas guardadas no GrassOverlay;
// mato alto exatamente nas celulas de encontro (GrassEncounters.patch_cells).
import { Tela, abre, acaso, ruido, sorte } from "./tela.mjs"
import { amostra, borrao, celulas, distancia, folha as risco, lista, mascara, terra as chao } from "./ground.mjs"
const R = process.argv[2], S = 20261227, CENA = R + "/scenes/world/regions/forest.tscn"
const velha = abre(R + "/assets/environment/grass/forest_grass.png"), W = velha.w * 2, H = velha.h * 2, CW = W / 32, CH = H / 32
const G = { fundo: "#1a3d28", lapela: "#1f4529", escura: "#2a5e35", sombra: "#326c3b", base: "#3b7a42", clara: "#448648", luz: "#549a50", ponta: "#74b45c" }
const MUSGO = { escura: "#235440", sombra: "#29603f", base: "#2e6a45", clara: "#36764b", luz: "#458a55", ponta: "#7dba6c" }
const SECA = { escura: "#454f28", sombra: "#53602d", base: "#606d33", clara: "#6c793a", luz: "#838c48", ponta: "#a3a35c" }
const D = { fundo: "#6b4a34", escura: "#855e40", media: "#94694a", base: "#a27654", clara: "#ad8160", luz: "#b88c6a", brilho: "#cfa884" }
const M = mascara(velha, S, ["138,100,68"]), grama = (x, y) => x < 0 || y < 0 || x >= W || y >= H || M[y * W + x] === 1
// buracos de terra menores que uma casa e meia somem (pareciam defeito no gramado)
{ const visto = new Uint8Array(W * H); for (let i = 0; i < W * H; i++) if (!M[i] && !visto[i]) { const ilha = [i]; visto[i] = 1; for (let k = 0; k < ilha.length; k++) { const j = ilha[k], x = j % W; for (const n of [x ? j - 1 : -1, x < W - 1 ? j + 1 : -1, j - W, j + W]) if (n >= 0 && n < W * H && !M[n] && !visto[n]) { visto[n] = 1; ilha.push(n) } } if (ilha.length < 1500) for (const j of ilha) M[j] = 1 } }
const daTerra = distancia(M, W, H, 0), daGrama = distancia(M, W, H, 1)

// zonas: um campo liso por tipo, com a borda quebrada por ruido
const campo = (cel) => { const w = CW * 4, h = CH * 4, a = new Float32Array(w * h); for (const [x, y] of cel) for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) a[(y * 4 + j) * w + x * 4 + i] = 1; return amostra(borrao(a, w, h), w, h, 8) }
const musgo = campo(lista(CENA, "metadata/moss_cells")), seca = campo(lista(CENA, "metadata/litter_cells")), Z = new Uint8Array(W * H)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (grama(x, y)) { const n = (ruido(x, y, 26, S + 20) - 0.5) * 0.5 + (ruido(x, y, 7, S + 21) - 0.5) * 0.34 + (acaso(x >> 1, y >> 1, S + 22) - 0.5) * 0.16, a = musgo(x, y) + n, b = seca(x, y) + n; if (Math.max(a, b) > 0.5) Z[y * W + x] = a > b ? 1 : 2 }
const CZ = [G, MUSGO, SECA], cores = (x, y) => CZ[Z[Math.max(0, Math.min(H - 1, Math.round(y))) * W + Math.max(0, Math.min(W - 1, Math.round(x)))]]

const terra = chao(W, H, S, D, daGrama), g = new Tela(W, H), r = sorte(S + 90), folha = (...a) => risco(g, ...a)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!grama(x, y)) { let k = 0; for (let j = 1; j <= 6 && !k; j++) if (grama(x, y - j)) k = j
  if (k && k <= 4 + (acaso(x >> 1, 0, S + 6) * 2.4 | 0)) g.p(x, y, k <= 3 ? D.fundo : D.escura); else if (!k && (grama(x - 1, y) || grama(x - 2, y))) g.p(x, y, D.escura) }
const tomEm = (x, y) => { const n = ruido(x, y * 1.25, 74, S + 7) * 0.62 + ruido(x, y * 1.3, 21, S + 8) * 0.28 + ruido(x, y, 5, S + 9) * 0.1; return n < 0.37 ? 0 : n < 0.63 ? 1 : 2 }
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (grama(x, y)) { let baixo = 9; for (let j = 1; j <= 8; j++) if (!grama(x, y + j)) { baixo = j; break }
  const corte = acaso(x >> 1, y >> 4, S + 10) * 3, C = cores(x, y); g.p(x, y, baixo <= 2 ? G.fundo : baixo <= 3 + corte ? G.lapela : baixo <= 5 + corte ? C.escura : daTerra[y * W + x] <= 2 ? C.sombra : [C.sombra, C.base, C.clara][tomEm(x, y)]) }
// musgo: almofadas redondas; folhas secas: caidas em grupos, com sombra
const FO = [["#b9813f", "#8f5c2e", "#5f3d22"], ["#a8603a", "#80442c", "#532c20"], ["#a99348", "#827035", "#564a26"], ["#8a663f", "#68482d", "#45311f"]]
const caida = (x, y, k, v) => { const [a, b, c] = FO[k]; g.grade(x, y, ["..aa..\n.aabbc\naabcb.\n.bcd..", "...a.\n..aab\n.aacb\naacb.\ncbd..", "aa...\n.aab.\n.bcbb\n..bcd", ".aab\nabcb\n.cd."][v], { a, b, c, d: SECA.escura }) }
for (let y = 6; y < H - 8; y += 9) for (let x = 6; x < W - 10; x += 11) { const a = x + (r() * 10 | 0), b = y + (r() * 8 | 0), q = r(), v = r(), u = r(); if (a >= W - 8 || b >= H - 6 || daTerra[b * W + a] < 7) continue; const z = Z[b * W + a]
  if (z === 1 && q < 0.42) { const m = 2.5 + v * 3.5, C = MUSGO // almofada baixa: so' o alto claro e o pe' escuro, com a borda desfeita
    for (let j = -m; j <= m; j++) for (let i = -m * 1.5; i <= m * 1.5; i++) { const d = (i / m / 1.5) ** 2 + (j / m) ** 2 + (acaso(a + i | 0, b + j | 0, S + 23) - 0.5) * 0.5; if (d > 1) continue; const l = i / 1.5 + j * 1.3; if (d > 0.6 && j > m * 0.4) g.p(a + i, b + j, C.escura); else if (l < -m * 0.5) g.p(a + i, b + j, acaso(a + i | 0, b + j | 0, S + 24) < 0.3 ? C.luz : C.clara) }
    if (u < 0.3) for (let k = 0; k < 4; k++) { const i = (acaso(a, k, S + 25) - 0.5) * m * 2.4, h = 3 + (acaso(b, k, S + 26) * 3 | 0); folha(a + i, b, h, 0.6, [C.escura, C.luz]); g.p(a + i + 0.6, b - h, "#c98a4a") } } // hastes com esporos
  else if (z === 2 && q < 0.25 + ruido(a, b, 40, S + 27) * 0.8) { caida(a, b, v * 4 | 0, u * 4 | 0); if (u < 0.4) caida(a + 5, b + 3, u * 9 % 4 | 0, v * 4 | 0) }
  else if (z === 0 && q < 0.022) caida(a, b, v * 4 | 0, u * 4 | 0) }
// tufos
for (let y = 4; y < H; y += 7) for (let x = 2; x < W; x += 9) { const a = x + (r() * 9 | 0), b = y + (r() * 7 | 0), d = ruido(a, b, 52, S + 11), k = r(), f = r(), l = r(), n = r(); if (a >= W || b >= H || daTerra[b * W + a] < 7) continue
  const z = Z[b * W + a]; if (k > (0.12 + Math.max(0, d - 0.3) * 1.3) * (z ? 0.45 : 1)) continue
  const C = CZ[z], t = tomEm(a, b), c = t === 0 ? [C.escura, C.escura, C.base] : t === 1 ? [C.escura, C.sombra, C.clara, C.luz] : [C.sombra, C.sombra, C.luz, C.luz]
  if (f < 0.45) { folha(a, b, 3 + (l * 2 | 0), -1, c); folha(a + 2, b, 3 + (n * 2 | 0), 1, c) }
  else if (f < 0.82 || d < 0.5) { folha(a - 1, b, 3 + (l * 2 | 0), -2, c); folha(a + 1, b, 4 + (n * 2 | 0), l < 0.5 ? 0 : 1, c); folha(a + 3, b, 3, 2, c) }
  else { const cc = [...c, C.ponta]; g.p(a - 2, b + 1, C.escura); for (let i = -2; i <= 4; i++) g.p(a + i, b, C.escura); folha(a - 2, b, 4, -2, c); folha(a, b, 6 + (l * 2 | 0), -1, cc); folha(a + 2, b, 7, 1, cc); folha(a + 4, b, 4, 2, c) } }
// beiradas
for (let y = 1; y < H - 1; y++) for (let x = 1; x < W - 1; x++) if (grama(x, y)) { const k = acaso(x, y, S + 12), q = acaso(x, y, S + 13), C = cores(x, y)
  if (!grama(x, y - 1) && k < 0.5) folha(x, y, 3 + (q * 4 | 0), q < 0.35 ? -1.4 : q > 0.65 ? 1.4 : 0, [C.sombra, C.base, C.clara, C.luz])
  else if (!grama(x - 1, y) && k < 0.3) folha(x, y, 3 + (q * 2 | 0), -3, [C.sombra, C.base, C.clara])
  else if (!grama(x + 1, y) && k < 0.3) folha(x, y, 3 + (q * 2 | 0), 3, [C.escura, C.sombra, C.base])
  if (!grama(x, y + 1) && k < 0.34) { const n = 1 + (q * 3 | 0); for (let j = 1; j <= n; j++) g.p(x, y + j, j === n ? G.lapela : G.fundo) } }
for (let i = 0; i < 5200; i++) { const x = 4 + (r() * (W - 8) | 0), y = 6 + (r() * (H - 10) | 0), e = daGrama[y * W + x], q = r(), l = r(), n = r(); if (e > 5 && e < 15 && q < 0.6) { g.p(x + 1, y + 1, D.fundo); g.p(x, y + 1, D.fundo); folha(x, y, 3 + (l * 2 | 0), -1.4, [G.escura, G.base]); folha(x + 1, y, 3 + (n * 3 | 0), 1.4, [G.sombra, G.luz]) } }

// enfeites, nas celulas da camada Decor (0 e 1 samambaias, 2 e 3 cogumelos, 4 e 5 moitas, 6 flores, 7 gravetos)
const sam = (x, y, n, lado) => { let u = x, v = y; for (let i = 0; i < n; i++) { const t = i / n, l = Math.max(1, Math.round(Math.sin(t * 2.6 + 0.4) * 5)); u += lado * (0.35 + t * 0.95); v -= 1.05 - t * 0.7; g.p(u, v, G.fundo); if (i % 2 === 0) for (let j = 1; j <= l; j++) { const c = j === l ? G.ponta : j > l / 2 ? G.luz : G.sombra; g.p(u - j * 0.55 - lado * 0.3 * j, v - j * 0.5, c); g.p(u + j * 0.45 + lado * 0.35 * j, v + j * 0.6, j > l / 2 ? G.clara : G.escura) } } }
const cogu = (x, y, w, C) => { const h = Math.round(w * 0.62); for (let j = 0; j < h * 0.75 + 1; j++) for (let i = -Math.max(1, w * 0.16 | 0); i <= Math.max(1, w * 0.16 | 0); i++) g.p(x + i, y - j, i < 0 ? "#fff6e0" : i > 0 ? "#b9a68c" : "#e6d8bf")
  const y0 = y - h * 0.6, a = w / 2; for (let j = 0; j <= h; j++) for (let i = -Math.floor(a); i <= a; i++) { const d = (i / a) ** 2 + ((h - j) / h) ** 2; if (d > 1.02) continue; g.p(x + i, y0 - h + j, j === h ? C[0] : d > 0.8 && (i > 0 || j > h * 0.8) ? C[1] : i + j < 0 ? C[3] : C[2]) }
  for (const [i, j] of C[4] ? [[-0.25, 0.45], [0.2, 0.25], [0.28, 0.72], [-0.55, 0.8]] : []) { g.p(x + i * w, y0 - h + j * h, C[4]); g.p(x + i * w + 1, y0 - h + j * h, C[4]) } }
const VERM = ["#5f1820", "#9c2830", "#cc3f3f", "#ee7a62", "#fff3e0"], MARR = ["#3f2418", "#6e4428", "#94623a", "#c08e58"]
const sombraDe = (x, y, l) => { for (let j = 0; j < 4; j++) for (let i = -l; i <= l; i++) if ((i / l) ** 2 + ((j - 1.4) / 2) ** 2 < 1) g.p(x + i, y + j - 1, cores(x + i, y + j).escura) }
const dec = celulas(CENA, "Decor"); let nd = 0
for (const [cx, cy, t] of dec) { const x = cx * 32, y = cy * 32, q = sorte(S + cx * 97 + cy * 131), m = (n) => q() * n | 0; nd++
  if (t < 2) { const u = x + 13 + m(6), v = y + 27; sombraDe(u, v, 8); for (const [n, l] of t ? [[13, -1], [13, 1], [9, -0.4]] : [[16, -0.9], [17, 0.8], [15, 0.15], [9, 1.5], [8, -1.5]]) sam(u + l * 2, v, n + m(3), l) }
  else if (t < 4) { const C = t === 2 ? VERM : MARR; for (const [a, b, w] of [[11, 24, 13], [22, 27, 9], [5, 28, 6]].slice(0, 2 + m(2))) { sombraDe(x + a, y + b, w >> 1); cogu(x + a, y + b, w, C) } }
  else if (t < 6) { sombraDe(x + 16, y + 26, 10); for (let k = 0; k < 11; k++) folha(x + 7 + k * 1.8, y + 26 + (k % 2), 9 + m(9), (k - 5) * 1.1, [G.fundo, G.escura, G.base, G.luz, G.ponta]) }
  else if (t === 6) for (const [a, b] of [[4, 8], [17, 5], [11, 14]]) { const u = x + a + m(4), v = y + b + m(3); for (let j = 0; j < 9; j++) g.p(u + 3, v + 6 + j, j > 6 ? G.fundo : G.sombra); folha(u + 3, v + 14, 5, -3, [G.escura, G.clara]); folha(u + 3, v + 14, 6, 3, [G.escura, G.luz]); g.grade(u, v, "..ab...\n.aabac.\nabbabbc\n.bmmbc.\nabbbbcc\n.bc.cc.", { a: "#c5d4ff", b: "#8ea6f0", c: "#5a6cc0", m: "#ffe48a" }) }
  else { for (let k = 0; k < 16; k++) { g.p(x + 7 + k, y + 21 - (k >> 2), "#8a6644"); g.p(x + 7 + k, y + 22 - (k >> 2), "#4f3520") } for (let k = 0; k < 6; k++) g.p(x + 13 + k, y + 18 - k, "#6b4a2f"); for (let k = 0; k < 4; k++) caida(x + 4 + m(20), y + 11 + m(15), m(4), m(4)) } }

// ------------------------------------------------------------- mato alto
const alto = new Tela(W, H), pc = lista(CENA, "patch_cells"), mato = campo(pc), T = ["#17351f", "#1f4a27", "#2c6430", "#3f8038", "#57a044", "#7cc058", "#a8dc78"], dentro = (x, y) => x >= 0 && y >= 0 && x < W && y < H && mato(x, y) + (ruido(x, y, 11, S + 30) - 0.5) * 0.3 > 0.5
const conj = new Set(pc.map(([x, y]) => x + "," + y)), perto = (x, y) => { for (let j = -1; j <= 1; j++) for (let i = -1; i <= 1; i++) if (conj.has((x >> 5) + i + "," + ((y >> 5) + j))) return true; return false }
const E = new Uint8Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (perto(x, y) && dentro(x, y)) E[y * W + x] = 1
const em = (x, y) => x >= 0 && y >= 0 && x < W && y < H && E[y * W + x] === 1
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (em(x, y)) alto.p(x, y, T[1])
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!em(x, y) && (em(x, y - 1) || em(x, y - 2) || em(x, y - 3) && acaso(x >> 1, y, S) < 0.6)) alto.p(x, y, T[0])
// fileiras de tras para a frente; cada moita clareia nas pontas e cobre a raiz da de tras
for (let y = 0; y < H; y += 5) for (let x = (y / 5 & 1) * 3; x < W; x += 6) { const a = x + (acaso(x, y, S + 31) * 5 | 0), b = y + (acaso(x, y, S + 32) * 4 | 0); if (!em(a, b)) continue
  const n = ruido(a, b, 34, S + 33), base = n < 0.4 ? 0 : 1, vento = (ruido(a, b, 60, S + 34) - 0.5) * 5, k = 3 + (acaso(x, y, S + 35) * 3 | 0)
  for (let i = 0; i < k; i++) { const q = acaso(x + i, y, S + 36), h = 11 + (q * 8 | 0), l = (i - (k - 1) / 2) * 2.6 + vento, cs = [T[1], T[1], T[2], T[2 + base], T[3 + base], T[q > 0.62 ? 5 + (q > 0.9 && base ? 1 : 0) : 4]]; risco(alto, a + i * 1.6 - k * 0.8, b, h, l, cs); if (q < 0.4) risco(alto, a + i * 1.6 - k * 0.8 + 1, b, h - 5, l, [T[1], T[1], T[2]]) }
  if (acaso(x, y, S + 37) < 0.05) { const h = 21; risco(alto, a, b, h, vento * 0.8, [T[1], T[2], T[3], T[4]]); for (let j = 0; j < 6; j++) { alto.p(a + vento * 0.8, b - h - j + 2, j % 2 ? "#d8bc6c" : "#b0904a"); alto.p(a + vento * 0.8 + (j % 2 ? 1 : -1), b - h - j + 2, "#8f7434") } } }
// frente: fileira escura na raiz
for (let x = 0; x < W; x++) for (let y = 1; y < H - 1; y++) if (em(x, y) && !em(x, y + 1) && acaso(x, y, S + 38) < 0.5) { const q = acaso(x, y, S + 39); risco(alto, x, y + 1, 6 + (q * 7 | 0), (q - 0.5) * 5, [T[0], T[1], T[2], T[3]]) }

g.salva(R + "/art/forest/grass.png"); terra.salva(R + "/art/forest/dirt.png"); alto.salva(R + "/art/forest/tall_grass.png"); console.log("grama", W, H, "enfeites", nd, "mato", pc.length)
if (process.argv[3]) { const v = new Tela(W, H); terra.d.copy(v.d); v.cola(g, 0, 0); v.cola(alto, 0, 0); v.recorte(760, 720, 720, 480).ampliada(2).salva(process.argv[3] + "/f1.png"); v.recorte(80, 1000, 720, 480).ampliada(2).salva(process.argv[3] + "/f2.png"); v.recorte(1080, 760, 240, 160).ampliada(5).salva(process.argv[3] + "/f3.png") }
