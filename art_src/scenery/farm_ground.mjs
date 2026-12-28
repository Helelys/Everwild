// Chao da fazenda e da vila em pixel fino. node farm_ground.mjs <raiz do projeto> [pasta de previa ou -] [farm|town|beach|mountain]
// O contorno vem da grama antiga (assets/environment/grass/farm_grass.png): trilhas e clareiras
// continuam no mesmo lugar. As flores saem das celulas da camada Decor da cena.
import { readFileSync } from "node:fs"
import { Tela, abre, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
const R = process.argv[2], LUGAR = process.argv[4] ?? "farm", PRAIA = LUGAR === "beach", SERRA = LUGAR === "mountain", S = SERRA ? 20261230 : PRAIA ? 20261229 : LUGAR === "town" ? 20261228 : 20261226
const velha = abre(R + (PRAIA ? "/art/beach/beach_grass.png" : `/assets/environment/grass/${LUGAR}_grass.png`)), W = velha.w * 2, H = velha.h * 2
// Verdes do projeto (Palette GRASS_*, LEAF_*, TALL_GRASS_*) e tons intermediarios
const G = { fundo: "#2b5a30", lapela: "#357038", escura: "#3f7a38", sombra: "#498240", base: "#57964a", clara: "#61a251", luz: "#6fb35a", ponta: "#86c866" }
const D = { fundo: "#8a6444", escura: "#9e7550", media: "#ac835a", base: "#b98f63", clara: "#c3996d", luz: "#cba277", brilho: "#dbb88e" }

// ---------------------------------------------------------------- contorno
const m0 = new Float32Array(velha.w * velha.h)
{ // so' o corpo da grama conta: as pontas e sombras antigas (1 a 3 px) somem no borrao
  const w = velha.w, h = velha.h, a = new Float32Array(w * h), sombra = "138,100,68"
  for (let i = 0; i < w * h; i++) a[i] = velha.d[i * 4 + 3] > 0 && [velha.d[i * 4], velha.d[i * 4 + 1], velha.d[i * 4 + 2]].join() !== sombra ? 1 : 0
  const g = (x, y) => a[Math.max(0, Math.min(h - 1, y)) * w + Math.max(0, Math.min(w - 1, x))]
  const K = [1, 4, 7, 8, 7, 4, 1], t = new Float32Array(w * h)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let s = 0; for (let k = -3; k <= 3; k++) s += K[k + 3] * g(x + k, y); t[y * w + x] = s / 32 }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let s = 0; for (let k = -3; k <= 3; k++) s += K[k + 3] * t[Math.max(0, Math.min(h - 1, y + k)) * w + x]; m0[y * w + x] = s / 32 } }
const forca = (x, y) => { const w = velha.w, h = velha.h, u = Math.max(0, Math.min(w - 1.001, x / 2 - 0.25)), v = Math.max(0, Math.min(h - 1.001, y / 2 - 0.25)), a = u | 0, b = v | 0, f = u - a, g = v - b; return (m0[b * w + a] * (1 - f) + m0[b * w + a + 1] * f) * (1 - g) + (m0[(b + 1) * w + a] * (1 - f) + m0[(b + 1) * w + a + 1] * f) * g }
const M = new Uint8Array(W * H)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) M[y * W + x] = forca(x, y) + (ruido(x, y, 9, S) - 0.5) * 0.24 + (ruido(x, y, 4, S + 1) - 0.5) * 0.14 > 0.5 ? 1 : 0
// na vila so' ficam os caminhos: buracos soltos de terra no gramado pareciam defeito
// montanha: a escada de cima chega ate' o largo da caverna
if (SERRA) for (let y = 256; y < 352; y++) for (let x = 868; x < 926; x++) if (x + ruido(x, y, 9, S + 3) * 8 > 872 && x + ruido(y, x, 9, S + 4) * 8 < 926) M[y * W + x] = 0
// praia: a trilha leste agora chega a' borda, a passagem para o cemiterio (2026-12-27)
if (PRAIA) for (let y = 280; y < 360; y++) for (let x = 2120; x < W; x++) if (y > 288 + ruido(x, 1, 9, S + 5) * 6 - 3 && y < 350 + ruido(x, 2, 9, S + 5) * 6 - 3) M[y * W + x] = 0
// vila: da rua de baixo ate' o atelie (2026-12-27); as mesmas duas faixas estao em road_rects
if (LUGAR === "town") for (let y = 1140; y < 1290; y++) for (let x = 1560; x < 1960; x++) { const e = (n, s) => ruido(x, y, 9, S + s) * n - n / 2; if ((x < 1728 + e(10, 6) && y > 1156 + e(8, 7) && y < 1220) || (x > 1666 + e(10, 6) && x < 1950 + e(10, 6) && y > 1214 + e(8, 8) && y < 1280 + e(8, 9))) M[y * W + x] = 0 }
if (LUGAR !== "farm") { const visto = new Uint8Array(W * H); for (let i = 0; i < W * H; i++) if (!M[i] && !visto[i]) { const ilha = [i]; visto[i] = 1; for (let k = 0; k < ilha.length; k++) { const j = ilha[k], x = j % W; for (const n of [x ? j - 1 : -1, x < W - 1 ? j + 1 : -1, j - W, j + W]) if (n >= 0 && n < W * H && !M[n] && !visto[n]) { visto[n] = 1; ilha.push(n) } } if (ilha.length < (SERRA ? 6000 : 40000)) for (const j of ilha) M[j] = 1 }
  // praia: trilhas da vila, da floresta e da placa, e a areia para baixo (tools/generate_beach.gd)
  const ruas = SERRA ? [[19, 43, 2, 9], [19, 43, 11, 2], [28, 36, 2, 9], [9, 30, 21, 2], [28, 30, 2, 7], [9, 23, 2, 9], [9, 17, 20, 2], [9, 17, 2, 7], [27, 8, 2, 11], [19, 7, 10, 2], [17, 5, 6, 4]].map((r) => r.map((n) => n * 32)) : PRAIA ? [[1632, 0, 64, 416], [0, 256, 768, 64], [704, 256, 64, 160], [1696, 288, 544, 64], [0, 380, W, H]] : [...readFileSync(R + "/scenes/world/regions/town.tscn", "utf8").split("metadata/road_rects")[1].split("\n")[0].matchAll(/Rect2i\((\d+), (\d+), (\d+), (\d+)\)/g)].map((m) => m.slice(1).map((n) => n * 32))
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!M[y * W + x] && !ruas.some(([a, b, w, h]) => x > a - 14 && x < a + w + 14 && y > b - 14 && y < b + h + 14)) M[y * W + x] = 1 }
if (PRAIA) M.fill(0, 420 * W) // moitas antigas nas laterais da areia
const grama = (x, y) => x < 0 || y < 0 || x >= W || y >= H || M[y * W + x] === 1
// distancia (ate' 24) da grama ate' a terra e da terra ate' a grama
const dist = (alvo) => { const d = new Uint8Array(W * H).fill(24); for (let i = 0; i < W * H; i++) if (M[i] === alvo) d[i] = 0
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const i = y * W + x; if (x) d[i] = Math.min(d[i], d[i - 1] + 1); if (y) d[i] = Math.min(d[i], d[i - W] + 1) }
  for (let y = H - 1; y >= 0; y--) for (let x = W - 1; x >= 0; x--) { const i = y * W + x; if (x < W - 1) d[i] = Math.min(d[i], d[i + 1] + 1); if (y < H - 1) d[i] = Math.min(d[i], d[i + W] + 1) } return d }
const daTerra = dist(0), daGrama = dist(1)

// ------------------------------------------------------------------ terra
const terra = new Tela(W, H), rt = sorte(S + 50)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
  const e = daGrama[y * W + x], n = ruido(x, y * 1.7, 46, S + 2) * 0.55 + ruido(x, y * 2, 15, S + 3) * 0.33 + ruido(x, y * 1.6, 5, S + 4) * 0.12
  // o meio da trilha, mais pisado, e' mais claro
  const v = n + Math.min(e, 24) / 24 * 0.2 - 0.1
  terra.p(x, y, v < 0.33 ? D.media : v < 0.6 ? D.base : v < 0.7 ? D.clara : D.luz) }
const vazio = (x, y, r) => { for (let j = -r; j <= r; j++) for (let i = -r - 1; i <= r + 1; i++) if (grama(x + i, y + j)) return false; return true }
for (let y = 6; y < H - 6; y += 11) for (let x = 6; x < W - 6; x += 13) {
  const a = x + (rt() * 12 | 0), b = y + (rt() * 10 | 0), q = rt(); if (!vazio(a, b, 3)) continue
  if (q < 0.34) { const n = 3 + (rt() * 5 | 0); for (let i = 0; i < n; i++) terra.p(a + i, b + (i > n / 2 ? 1 : 0), D.media); for (let i = 1; i < n; i++) terra.p(a + i, b + 1 + (i > n / 2 ? 1 : 0), D.luz) } // sulco
  else if (q < 0.42) terra.grade(a, b, ".ab.\nabbc\nccc.", { a: "#d8d0c4", b: "#b0a79c", c: "#7c7068" })
  else if (q < 0.47) terra.grade(a, b, "..aab.\n.aabbc\nabbbcc\n.dcccd\n..ddd.", { a: "#d8d0c4", b: "#b0a79c", c: "#857a72", d: D.fundo })
  else if (q < 0.62) { terra.p(a, b, D.brilho); terra.p(a + 1, b, D.clara); terra.p(a + 1, b + 1, D.escura) }
  else if (q < 0.7) { terra.p(a, b, D.escura); terra.p(a + 3, b + 1, D.escura); terra.p(a + 1, b + 3, D.media) } }

// ------------------------------------------------------------------ grama
const g = new Tela(W, H), r = sorte(S + 90)
// sombra da grama na terra (na praia, na areia)
const areia = (y) => PRAIA && y > 366
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!grama(x, y)) { let k = 0; for (let j = 1; j <= 5 && !k; j++) if (grama(x, y - j)) k = j
  if (k && k <= 3 + (acaso(x >> 1, 0, S + 6) * 2.4 | 0)) g.p(x, y, areia(y) ? (k <= 3 ? "#b48c58" : "#cba772") : k <= 3 ? D.fundo : D.escura); else if (!k && (grama(x - 1, y) || grama(x - 2, y))) g.p(x, y, areia(y) ? "#cba772" : D.escura) }
const T = [G.sombra, G.base, G.clara]
const tomEm = (x, y) => { const n = ruido(x, y * 1.25, 74, S + 7) * 0.62 + ruido(x, y * 1.3, 21, S + 8) * 0.28 + ruido(x, y, 5, S + 9) * 0.1; return n < 0.36 ? 0 : n < 0.62 ? 1 : 2 }
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (grama(x, y)) {
  let baixo = 9; for (let j = 1; j <= 8; j++) if (!grama(x, y + j)) { baixo = j; break }
  const corte = acaso(x >> 1, y >> 4, S + 10) * 3
  g.p(x, y, baixo <= 2 ? G.fundo : baixo <= 3 + corte ? G.lapela : baixo <= 5 + corte ? G.escura : daTerra[y * W + x] <= 2 ? G.sombra : T[tomEm(x, y)]) }
/** Folha de grama: sobe `n` pixels a partir de (x, y), curvando para `lado`. */
const folha = (x, y, n, lado, cores) => { for (let j = 0; j < n; j++) { const t = j / Math.max(1, n - 1); g.p(x + lado * t * t, y - j, cores[Math.min(cores.length - 1, t * cores.length | 0)]) } }
// tufos: cada um tem raiz escura e pontas claras; ha' trechos fechados e trechos lisos
const tufos = []
for (let y = 4; y < H; y += 7) for (let x = 2; x < W; x += 9) { const a = x + (r() * 9 | 0), b = y + (r() * 7 | 0), d = ruido(a, b, 52, S + 11), k = r(), f = r(), l = r(), n = r(); if (a < W && b < H && daTerra[b * W + a] > 6 && k < 0.12 + Math.max(0, d - 0.3) * 1.3) tufos.push([a, b, d, f, l, n]) }
for (const [x, y, d, f, l, n] of tufos) {
  const t = tomEm(x, y), c = t === 0 ? [G.escura, G.escura, G.base] : t === 1 ? [G.escura, G.sombra, G.clara, G.luz] : [G.sombra, G.sombra, G.luz, G.luz]
  if (f < 0.45) { folha(x, y, 3 + (l * 2 | 0), -1, c); folha(x + 2, y, 3 + (n * 2 | 0), 1, c) }
  else if (f < 0.82 || d < 0.5) { folha(x - 1, y, 3 + (l * 2 | 0), -2, c); folha(x + 1, y, 4 + (n * 2 | 0), l < 0.5 ? 0 : 1, c); folha(x + 3, y, 3, 2, c) }
  else { const cc = [...c, G.ponta]; g.p(x - 2, y + 1, G.escura); for (let i = -2; i <= 4; i++) g.p(x + i, y, G.escura); folha(x - 2, y, 4, -2, c); folha(x, y, 6 + (l * 2 | 0), -1, cc); folha(x + 2, y, 7, 1, cc); folha(x + 4, y, 4, 2, c) } }
// beiradas: folhas que sobem sobre a terra e folhas que pendem da lapela
for (let y = 1; y < H - 1; y++) for (let x = 1; x < W - 1; x++) if (grama(x, y)) {
  const k = acaso(x, y, S + 12), q = acaso(x, y, S + 13)
  if (!grama(x, y - 1) && k < 0.5) folha(x, y, 3 + (q * 4 | 0), q < 0.35 ? -1.4 : q > 0.65 ? 1.4 : 0, [G.sombra, G.base, G.clara, G.luz])
  else if (!grama(x - 1, y) && k < 0.3) folha(x, y, 3 + (q * 2 | 0), -3, [G.sombra, G.base, G.clara])
  else if (!grama(x + 1, y) && k < 0.3) folha(x, y, 3 + (q * 2 | 0), 3, [G.escura, G.sombra, G.base])
  if (!grama(x, y + 1) && k < 0.34) { const n = 1 + (q * 3 | 0); for (let j = 1; j <= n; j++) g.p(x, y + j, j === n ? G.lapela : G.fundo) } }
// brotinhos soltos na terra, perto da beirada
for (let i = 0; i < 2600; i++) { const x = 4 + (r() * (W - 8) | 0), y = 6 + (r() * (H - 10) | 0), e = daGrama[y * W + x]; if (e > 5 && e < 15 && r() < 0.6) { g.p(x + 1, y + 1, areia(y) ? "#b48c58" : D.fundo); g.p(x, y + 1, areia(y) ? "#b48c58" : D.fundo); folha(x, y, 3 + (r() * 2 | 0), -1.4, [G.escura, G.base]); folha(x + 1, y, 3 + (r() * 3 | 0), 1.4, [G.sombra, G.luz]) } }

// ----------------------------------------------------------------- flores
const cena = readFileSync(R + (LUGAR === "town" ? "/scenes/world/regions/town.tscn" : PRAIA ? "/scenes/world/regions/beach.tscn" : SERRA ? "/scenes/world/regions/mountain.tscn" : "/scenes/world/demo_world.tscn"), "utf8"), b64 = cena.split('name="Decor"')[1].match(/PackedByteArray\("([^"]+)"\)/)[1], cel = Buffer.from(b64, "base64")
const FL = { rosa: { a: "#f7b3cd", b: "#e87ba6", c: "#b94f80", m: "#ffd95e" }, sol: { a: "#fff0a4", b: "#f5d75c", c: "#c8963a", m: "#e08a2c" }, branca: { a: "#ffffff", b: "#e9ecf2", c: "#a9b6c8", m: "#f2cf5b" } }
const flor = (x, y, c, alta) => { for (let j = 1; j <= alta; j++) g.p(x + 2, y + 4 + j, j < 2 ? G.fundo : G.escura); g.p(x + 1, y + 4 + alta, G.escura); g.p(x + 3, y + 3 + alta, G.clara); g.p(x + 4, y + 2 + alta, G.luz)
  g.grade(x, y, ".aa..\naabbb\nabmbc\n.bbcc\n..cc.", { a: c.a, b: c.b, c: c.c, m: c.m }) }
let nf = 0
for (let i = 2; i + 12 <= cel.length; i += 12) {
  const cx = cel.readInt16LE(i) * 32, cy = cel.readInt16LE(i + 2) * 32, t = cel.readInt16LE(i + 6), q = sorte(S + i); if (cel.readInt16LE(i + 4) < 0) continue; nf++ // celula apagada
  if (t < 3) { const c = [FL.rosa, FL.sol, FL.branca][t]; for (const [x, y] of [[4, 6], [16, 3], [10, 15], [21, 14]].slice(0, 3 + (q() * 2 | 0))) flor(cx + x + (q() * 4 | 0), cy + y + (q() * 4 | 0), c, 3 + (q() * 2 | 0)) }
  else if (t < 5) for (let k = 0; k < 9; k++) folha(cx + 7 + k * 2, cy + 25 + (k % 2), 9 + (q() * 8 | 0), (k - 4) * 1.1, [G.fundo, G.escura, G.base, G.luz, G.ponta])
  else if (t < 7) for (const [x, y] of [[6, 14], [15, 18], [19, 10]]) { g.grade(cx + x, cy + y, "..aab.\n.aabbc\nabbbcc\n.dcccd\n..ddd.", { a: "#cfcac2", b: "#99948c", c: "#736e67", d: G.fundo }) }
  else { for (let k = 0; k < 15; k++) { g.p(cx + 8 + k, cy + 18 - (k >> 2), "#8a6644"); g.p(cx + 8 + k, cy + 19 - (k >> 2), "#4f3520") } for (let k = 0; k < 5; k++) g.p(cx + 14 + k, cy + 15 - k, "#6b4a2f") } }
if (SERRA) { // cada patamar que sobe e' mais frio e pedregoso; a troca de cor fica escondida nos paredoes
  const FAIXAS = [400, 816, 1232], alvo = [96, 134, 128], velho2 = abre(R + "/assets/environment/cliffs/mountain_cliffs.png"), rp = sorte(S + 77), pedra = (x, y, q) => { const n = q < 0.5 ? ".ab.\nabbc\nkccc" : q < 0.85 ? "..aab.\n.aabbc\nabbbcc\nkccckk" : "..aaab..\n.aaabbbc\naabbbbcc\nabbbcccc\nkkccckk."; g.grade(x, y, n, { a: "#b6babd", b: "#8891a0", c: "#636d84", k: "#2c4a44" }) }
  for (let y = 0; y < H; y++) { const nivel = FAIXAS.filter((f) => y < f).length, k = nivel * 0.13; if (k) for (let x = 0; x < W; x++) for (const t of [g, terra]) { const i = (y * W + x) * 4; if (t.d[i + 3]) for (let c = 0; c < 3; c++) t.d[i + c] = Math.round(t.d[i + c] * (1 - k) + (t === g ? alvo[c] : [150, 132, 120][c]) * k * (t.d[i + 1] / 150)) } }
  // cascalho caido no pe' dos paredoes, que rareia para longe
  for (let i = 0; i < 26000; i++) { const x = rp() * (W - 8) | 0, y = 20 + rp() * (H - 40) | 0, q = rp(), s = rp(); let d = 0; for (; d < 34; d += 2) if (velho2.tem(x >> 1, y - d >> 1)) break; if (velho2.tem(x >> 1, y >> 1) || !grama(x, y) || !grama(x + 6, y)) continue
    if (d < 34 ? s < 0.2 * (1 - d / 34) ** 2 * (0.3 + ruido(x, y, 40, S + 78) * 1.4) : s < 0.0022) pedra(x, y, q) } }
const saida = R + (SERRA ? "/art/farm/mountain" : PRAIA ? "/art/farm/beach" : `/art/${LUGAR}`); g.salva(saida + "/grass.png"); terra.salva(saida + "/dirt.png"); console.log("grama", W, H, "tufos", tufos.length, "flores", nf)
if (process.argv[3] && process.argv[3] !== "-") { const v = new Tela(W, H); terra.d.copy(v.d); v.cola(g, 0, 0); v.recorte(640, 480, 640, 360).ampliada(2).salva(process.argv[3] + "/chao.png") }
