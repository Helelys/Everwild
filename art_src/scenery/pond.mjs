// Lago em pixel fino, 5 quadros. node pond.mjs <raiz do projeto> [previa.png] [farm|forest]
// A margem vem do lago antigo (art/fishing/ponds/<lugar>_0.png): colisao e lugar de pescar nao mudam.
import { Tela, abre, acaso, ruido, sorte } from "./tela.mjs"
import { PEDRA, bloco } from "./rocks.mjs"
const R = process.argv[2], G = 10, N = 5, LUGAR = process.argv[4] || "farm", MATA = LUGAR === "forest", velho = abre(`${R}/art/fishing/ponds/${LUGAR}_0.png`), W = velho.w * 2 + G * 2, H = velho.h * 2 + G * 2
const AG = MATA ? ["#123a48", "#1a5260", "#226a74", "#2f8488", "#4fa69e", "#8accb8", "#d2f0dc"] : ["#1a4468", "#235f8c", "#2a77a6", "#3690bd", "#55abd0", "#8dd0e4", "#d2f0f4"], TE = MATA ? ["#3a281e", "#573d2b", "#74533a", "#8f6a4a", "#a88560"] : ["#4a2f20", "#6e4a30", "#8f6642", "#ac835a", "#c9a273"], V = MATA ? ["#1a3d28", "#2a5e35", "#3b7a42", "#549a50", "#7cc058"] : ["#2b5a30", "#3f7a38", "#57964a", "#6fb35a", "#8fd06e"]
// mascara lisa: borrao da antiga, cortado no meio
const cru = (x, y) => (velho.tem(Math.floor((x - G) / 2), Math.floor((y - G) / 2)) ? 1 : 0), m = new Float32Array(W * H)
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let s = 0; for (let j = -4; j <= 4; j += 2) for (let i = -4; i <= 4; i += 2) s += cru(x + i, y + j); m[y * W + x] = s / 25 + (ruido(x, y, 7, 3) - 0.5) * 0.3 }
const cova = (x, y) => x >= 0 && y >= 0 && x < W && y < H && m[y * W + x] > 0.5
// distancia ate' fora da cova (para baixo da margem de cima a terra aparece mais: e' o barranco)
const dist = new Uint8Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (cova(x, y)) dist[y * W + x] = Math.min(60, (y && x ? Math.min(dist[(y - 1) * W + x], dist[y * W + x - 1]) : 0) + 1)
for (let y = H - 1; y >= 0; y--) for (let x = W - 1; x >= 0; x--) { const i = y * W + x; if (dist[i]) dist[i] = Math.min(dist[i], (y < H - 1 ? dist[i + W] : 0) + 1, (x < W - 1 ? dist[i + 1] : 0) + 1) }
const acima = new Uint8Array(W * H); for (let y = 1; y < H; y++) for (let x = 0; x < W; x++) { const i = y * W + x; acima[i] = cova(x, y) ? Math.min(60, acima[i - W] + 1) : 0 }
const agua = (x, y) => { const i = y * W + x; return x >= 0 && y >= 0 && x < W && y < H && dist[i] > 5 && acima[i] > 13 }
const prof = (x, y) => { let k = 1; for (; k < 12; k++) if (!agua(x, y - k) || !agua(x - k, y) || !agua(x + k, y) || !agua(x, y + k)) break; return k }
const P = new Uint8Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (agua(x, y)) P[y * W + x] = prof(x, y)
const qs = []
for (let q = 0; q < N; q++) {
  const t = new Tela(W, H), f = q / N * 6.2832
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { if (!cova(x, y)) continue; const i = y * W + x
    if (!P[i]) { // terra da beira; no alto, o barranco cai ate' a agua
      const a = acima[i], n = ruido(x, y * 2, 6, 5), barranco = a > 5 && agua(x, y + Math.max(1, 14 - a)); let l = barranco ? (a > 11 ? 0 : a > 8 ? 1 : 2) : a <= 2 ? 1 : dist[i] <= 1 ? 1 : 3; if (n > 0.66) l++; else if (n < 0.3 && l) l--; t.p(x, y, TE[l]); continue }
    // agua: funda no meio, rasa na beira; a malha de luz balanca em volta de um circulo e fecha o ciclo
    const wx = x + Math.sin(f + y * 0.09) * 3.2, wy = y + Math.cos(f + x * 0.07) * 2.2, n1 = ruido(wx, wy * 1.9, 17, 8), n2 = ruido(wx + 60, wy * 2.1, 9, 9), d = Math.min(P[i], 12)
    let l = d <= 2 ? 3 : d < 6 ? 2 : ruido(x, y * 1.6, 34, 12) > 0.52 ? 1 : 2; const teia = Math.abs(n1 - 0.5) + Math.abs(n2 - 0.5) * 0.35
    if (teia < 0.035) l = 5; else if (teia < 0.075) l = 4; else if (teia < 0.13) l = Math.max(l, 3)
    if (!agua(x, y - 1) || !agua(x, y - 2) || !agua(x, y - 3)) l = 0; else if (!agua(x, y - 5)) l = Math.min(l, 1)
    if (!agua(x, y + 1)) l = 6; else if (!agua(x, y + 2 + Math.round(Math.sin(f + x * 0.2)))) l = 5
    t.p(x, y, AG[l]) }
  // brilhos que piscam
  const r = sorte(31); for (let k = 0; k < 16; k++) { const x = r() * W | 0, y = r() * H | 0, fase = r() * N | 0; if (P[y * W + x] > 5 && (q + fase) % N < 2) { t.p(x, y, "#ffffff"); if ((q + fase) % N === 0) { t.p(x - 1, y, AG[6]); t.p(x + 1, y, AG[6]) } } }
  // vitorias-regias, uma com flor; sobem e descem meio passo
  const folha = (x, y, rx, flor, fase) => { y += Math.sin(f + fase) > 0.3 ? 1 : 0; const ry = rx * 0.55
    for (let j = -ry; j <= ry + 1.5; j++) for (let i = -rx; i <= rx; i++) if ((i / rx) ** 2 + ((j - 1.5) / ry) ** 2 <= 1) t.p(x + i, y + j, AG[0])
    for (let j = -ry; j <= ry; j++) for (let i = -rx; i <= rx; i++) { const d = (i / rx) ** 2 + (j / ry) ** 2; if (d > 1 || (i > 1 && Math.abs(j - i * 0.12) < i * 0.24)) continue; const veio = Math.abs(((Math.atan2(j * 1.8, i) / 6.283 + 1) * 8) % 1 - 0.5) < 0.09; t.p(x + i, y + j, V[d > 0.78 ? (j < 0 ? 4 : 1) : veio ? 1 : i + j < -1 ? 4 : i + j < rx * 0.6 ? 3 : 2]) }
    if (flor) t.grade(x - 6, y - 8, "....ab.....\n.a.abbc.a..\nabbabbcabc.\n.abbaabbbcc\n.abbmmbbcc.\n..bbmmbcc..\n...bccc....", { a: "#ffe6f0", b: "#f7b0cc", c: "#cf6e9c", m: "#ffd95e" }) }
  const LISTA = MATA ? [[52, 54, 10, true, 0], [72, 66, 8, false, 2], [64, 44, 6, false, 1], [150, 88, 10, true, 4], [168, 78, 7, false, 1], [134, 98, 7, false, 3]] : [[44, 50, 9, true, 0], [62, 64, 8, false, 2], [120, 88, 9, false, 4], [134, 80, 6, false, 1]]
  for (const [x, y, ...o] of LISTA) folha(G + x, G + y, ...o)
  // capim que cai da beira de cima e sobe na de baixo
  for (let x = 0; x < W; x++) for (let y = 1; y < H - 1; y++) if (cova(x, y) && !t.tem(x, y - 1) && !cova(x, y - 1) && y < H * 0.62) { const n = 1 + acaso(x, 1, 5) * 4 | 0; for (let j = 0; j < n; j++) t.p(x, y + j, V[j === n - 1 ? 1 : 0]) }
    else if (cova(x, y) && !cova(x, y + 1)) { const n = 1 + acaso(x, 2, 6) * 5 | 0; for (let j = 0; j < n; j++) t.p(x, y + 1 - j, V[j === 0 ? 0 : j === n - 1 ? 3 : 1]) }
  // pedras e juncos na margem
  const pedra = (x, y, w, h, s) => { const b = new Tela(W, H); bloco(b, [x, y, w, h], PEDRA.cinza, s); b.contorno(PEDRA.cinza[0]); t.cola(b, 0, 0) }
  const PD = MATA ? [[44, 26, 20, 16, 3], [58, 22, 13, 11, 4], [196, 60, 18, 15, 5], [208, 66, 12, 10, 8], [60, 122, 18, 13, 6], [76, 126, 12, 9, 7]] : [[154, 38, 18, 15, 3], [166, 45, 13, 11, 4], [16, 98, 15, 12, 5], [62, 121, 20, 13, 6], [80, 124, 12, 9, 7]]
  for (const [x, y, ...o] of PD) pedra(G + x, G + y, ...o)
  if (MATA) for (const [x, y, w] of PD) for (let k = 0; k < w * 3; k++) { const a = G + x + (acaso(k, x, 3) - 0.5) * w * 0.8 | 0, b = G + y - w * 0.62 + acaso(k, y, 4) * 4 | 0; if (t.tem(a, b)) t.p(a, b, V[1 + k % 3]) } // musgo no alto
  const junco = (x, y, n, s) => { const r = sorte(s); for (let k = 0; k < n; k++) { const x0 = x + k * 2.6, h = 15 + r() * 13, l = (k - n / 2) * 0.9 + Math.sin(f + k) * 0.6; for (let j = 0; j < h; j++) { const u = j / h; t.p(x0 + l * u * u, y - j, ["#1f4a2a", "#2b5a30", "#35702f", "#9ad876"][u < 0.25 ? 0 : u < 0.6 ? 1 : u < 0.88 ? 2 : 3]); if (u < 0.7) t.p(x0 + 1 + l * u * u, y - j, V[0]) } if (k % 3 === 1) for (let j = 0; j < 8; j++) for (let i = 0; i < 3; i++) t.p(x0 - 1 + l + i, y - h - 3 + j, ["#a5673a", "#7a4526", "#4f2c1a"][i]) } }
  for (const [x, y, n, s] of MATA ? [[96, 22, 7, 3], [20, 84, 8, 9], [170, 110, 9, 14], [148, 30, 5, 21]] : [[38, 32, 8, 3], [172, 90, 7, 9], [104, 24, 5, 14]]) junco(G + x, G + y, n, s)
  t.salva(MATA ? `${R}/art/forest/pond_${q}.png` : `${R}/art/farm/pond/pond_${q}.png`); qs.push(t) }
if (process.argv[3]) { const v = new Tela(W * 2, H); for (let y = 0; y < H; y++) for (let x = 0; x < W * 2; x++) v.p(x, y, "#57964a"); v.cola(qs[0], 0, 0); v.cola(qs[2], W, 0); v.ampliada(4).salva(process.argv[3]) }
