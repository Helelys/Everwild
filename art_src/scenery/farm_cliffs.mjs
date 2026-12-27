// Paredao da fazenda e da vila em pixel fino. node farm_cliffs.mjs <raiz do projeto> [previa.png ou -] [farm|town|mountain]
// O tamanho e as passagens vem do paredao antigo (assets/environment/cliffs/farm_cliffs.png);
// a colisao continua na camada Cliffs, que fica so' como dado.
import { Tela, abre, acaso, ruido, sorte } from "./tela.mjs"
import { bloco } from "./rocks.mjs"
const R = process.argv[2], LUGAR = process.argv[4] ?? "farm", velho = abre(R + `/assets/environment/cliffs/${LUGAR}_cliffs.png`), W = velho.w * 2, H = velho.h * 2
const t = new Tela(W, H), r = sorte(20261226), C = ["#1a1d2e", "#2d344c", "#444e68", "#636d84", "#8891a0", "#b6babd"], Q = [C[0], "#33324a", "#504f66", "#706d7e", "#948f98", "#bfb6b2"], V = ["#24482a", "#2f6334", "#437f3c", "#5fa24e", "#86c866"]
const dentro = (x, y) => velho.tem(Math.max(0, Math.min(velho.w - 1, x >> 1)), Math.max(0, Math.min(velho.h - 1, y >> 1)))
// fundo escuro, para nenhuma fresta mostrar a grama
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (dentro(x, y) && dentro(x - 13, y) && dentro(x + 13, y) && dentro(x, y - 9) && dentro(x, y + 9)) t.p(x, y, C[0])
// pedras de tras (alto) para a frente (baixo); as do pe' sao maiores
/** Boca da caverna: arco de pedras lavradas, escoras de madeira e trilhos que somem no escuro. (cx, pe) = meio e base. */
function boca(t, cx, pe) { const E = ["#24130f", "#3d2418", "#553521", "#6e482c", "#88603c", "#a57c50"], alto = 66
  const arco = (x, y, r) => y < pe - alto ? Math.hypot(x - cx, (y - (pe - alto)) * 1.12) <= r : Math.abs(x - cx) <= r
  for (let y = pe - 126; y < pe; y++) for (let x = cx - 62; x <= cx + 62; x++) { if (!arco(x, y, 56)) { if (arco(x, y, 58)) t.p(x, y, C[0]); continue }
    if (!arco(x, y, 40)) { const cima = y < pe - alto, a = cima ? Math.atan2((y - pe + alto) * 1.12, x - cx) * 7.2 / Math.PI + 30 : (y - pe + 400) / 16.5, k = a - Math.floor(a), d = cima ? Math.hypot(x - cx, (y - pe + alto) * 1.12) : Math.abs(x - cx), tom = acaso(Math.floor(a), x < cx ? 1 : 2, 9)
      let l = tom < 0.3 ? 3 : tom > 0.75 ? 5 : 4; if (k < 0.09 || d < 41.5) l = 0; else if (k > 0.88 || d > 54) l = 2; else if (k < 0.2) l = Math.min(5, l + 1); if (x > cx + 20 && l > 1) l--; if (ruido(x, y, 5, 12) > 0.75 && l > 1) l--; t.p(x, y, C[l]); continue }
    const v = (y - (pe - 108)) / 108, fundo = Math.hypot((x - cx) / 40, (pe - y) / 110); t.p(x, y, v > 0.82 && fundo < 0.95 ? (ruido(x, y * 2, 9, 13) > 0.5 ? "#1c1a28" : "#232131") : fundo > 0.86 ? "#10101c" : "#0a0a14") }
  for (const l of [-1, 1]) for (let j = 0; j < 20; j++) { const x = cx + l * (13 - j * 0.42); t.p(x, pe - 1 - j, j < 9 ? "#7c8496" : "#3c4256"); t.p(x + 1, pe - 1 - j, j < 9 ? "#3c4256" : "#23273a") } // trilhos
  for (const [j, m] of [[2, 18], [8, 15], [13, 13]]) for (let x = -m; x <= m; x++) if (Math.abs(Math.abs(x) - 13 + j * 0.42) > 1.6) { t.p(cx + x, pe - 1 - j, E[3]); t.p(cx + x, pe - j, E[1]) }
  const madeira = (x, y, w, h) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const a = w > h ? j : i, n = Math.min(w, h), f = w > h ? ruido(x + i, (y + j) * 5, 12, 14) : ruido((x + i) * 5, y + j, 12, 15); t.p(x + i, y + j, E[a === 0 ? 5 : a === n - 1 ? 0 : a > n - 4 ? 1 : f > 0.68 ? 4 : f < 0.28 ? 2 : 3]) } }
  madeira(cx - 40, pe - 74, 9, 74); madeira(cx + 32, pe - 74, 9, 74); madeira(cx - 46, pe - 84, 93, 12)
  for (const l of [-1, 1]) for (let k = 0; k < 18; k++) for (let i = 0; i < 6; i++) t.p(cx + l * (31 - k) + i - 3, pe - 54 - k, E[i === 0 ? 4 : i === 5 ? 0 : 3]) // maos-francesas
  for (const x of [cx - 36, cx + 36]) { t.p(x, pe - 78, E[0]); t.p(x + 1, pe - 78, E[5]) }
  t.grade(cx - 5, pe - 72, "....kk....\n...kffk...\n..kffffk..\n.kkkkkkkk.\n.kabbbbck.\n.kabaabck.\n.kbaaabck.\n.kbaaabck.\n.kbbabbck.\n.kcbbbcck.\n.kkkkkkkk.\n..kffffk..", { k: "#17161f", f: "#666b80", a: "#fffbe0", b: "#ffe08a", c: "#e8a848" })
  for (let x = cx - 58; x <= cx + 58; x++) { const h = Math.abs(x - cx) > 44 && acaso(x, 1, 16) < 0.75 ? 2 + acaso(x, 2, 16) * 8 : 0; for (let k = 0; k < h; k++) t.p(x, pe + 1 - k, V[k < 1 ? 0 : k < h * 0.5 ? 2 : k < h - 1 ? 3 : 4]) }
  for (let x = cx - 40; x < cx + 30; x++) { const h = ruido(x, 2, 11, 17) * 14 - 7 + acaso(x, 3, 17) * 3; for (let k = 0; k < h; k++) t.p(x, pe - 122 + Math.abs(x - cx) * Math.abs(x - cx) / 62 + k, V[k > h - 2 ? 1 : k < 2 ? 4 : 2]) } }
const ps = []; for (let y = -6; y < H + 30; y += 15) for (let x = -10; x < W + 14; x += 22) { const a = x + ((y / 15 & 1) * 11) + (r() - 0.5) * 9, b = y + (r() - 0.5) * 7, g = r(); const parede = b < 116 ? 1.55 : 1; ps.push([a, b, 25 + g * 14, (25 + r() * 18) * parede, r() < 0.28 ? Q : C]) }
if (LUGAR === "mountain") ps.push([38, 1176, 25, 30, C]) // vao na parede oeste
ps.sort((a, b) => a[1] - b[1]); let n = 0
for (const [x, pe, w, h, cor] of ps) { const X = Math.round(x), y = Math.round(pe)
  if (!dentro(X, y - 2) && !(y >= H && dentro(X, H - 1))) continue; if (X > 0 && X < W && (!dentro(X - w * 0.36, y - 6) || !dentro(X + w * 0.36, y - 6)) && y < H) continue
  if (y - h * 0.5 > 0 && y < H && !dentro(X, y - h * 0.5) && y < H - 40) continue
  const L = 78, b = new Tela(L, L); bloco(b, [39, 75, w, h], cor, 700 + n++); b.contorno(C[0]); const lx = X - 39, ly = y - 75
  // sombra que a pedra da frente joga na de tras
  for (let j = 0; j < L; j++) for (let i = 0; i < L; i++) if (b.tem(i, j)) for (const [dx, dy] of [[2, 0], [3, 1], [0, -2]]) { const px = lx + i + dx, py = ly + j + dy; if (t.tem(px, py) && !b.tem(i + dx, j + dy)) { const k = (py * W + px) * 4; if (t.d[k] > 0x2d) for (let q = 0; q < 3; q++) t.d[k + q] = Math.max([0x2d, 0x34, 0x4c][q], t.d[k + q] * 0.82) } }
  t.cola(b, lx, ly)
  // musgo no alto da pedra
  if (ruido(X, y, 70, 5) + r() * 0.5 > 0.86) for (let i = 4; i < L - 4; i++) { let j = 0; while (j < L && !b.tem(i, j)) j++; if (j >= L - 12) continue; const f = 3 + acaso(X + i, y, 6) * 5 - Math.abs(i - 39) * 0.16 | 0; for (let k = -1; k < f; k++) t.p(lx + i, ly + j + k, V[k === f - 1 ? 0 : k < 1 ? (acaso(i, y, 7) < 0.5 ? 4 : 3) : acaso(i, k, n) < 0.4 ? 1 : 2]) } }
// capim no pe' e sombra no chao
const alt = []; for (let x = 0; x < W; x++) for (let y = 1; y < H - 2; y++) if (t.tem(x, y) && !t.tem(x, y + 1) && !t.tem(x, y + 2)) alt.push([x, y])
for (const [x, y] of alt) for (let k = 1; k <= 7; k++) if (t.dentro(x + 1, y + k) && !t.tem(x + 1, y + k)) { t.p(x + 1, y + k, "#16301f"); t.d[((y + k) * W + x + 1) * 4 + 3] = k > 5 ? 40 : 84 }
for (const [x, y] of alt) if (ruido(x, y, 16, 9) > 0.56 && acaso(x, y, 10) < 0.6) { const h = 3 + acaso(x, y, 11) * 6; for (let k = 0; k < h; k++) t.p(x + (acaso(x, y, 12) - 0.5) * 3 * k / h, y + 3 - k, V[k / h < 0.3 ? 1 : k / h < 0.7 ? 2 : 4]) }
if (LUGAR === "mountain") boca(t, 640, 162)
t.salva(R + (LUGAR === "mountain" ? "/art/farm/mountain/cliffs.png" : `/art/${LUGAR}/cliffs.png`)); console.log("pedras do paredao:", n)
if (process.argv[3] && process.argv[3] !== "-") { const v = new Tela(700, 420); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#57964a"); v.cola(t.recorte(660, 0, 700, 200), 0, 0); v.cola(t.recorte(0, 1130, 350, 214), 0, 206); v.cola(t.recorte(1570, 500, 350, 214), 350, 206); v.ampliada(2).salva(process.argv[3]) }
