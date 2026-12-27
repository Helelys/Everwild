// Caverna em pixel fino: pecas de parede, chao, rocha macica, sombras, escadas, chave e detalhes do chao.
// node cave.mjs <raiz do projeto>. As pecas tem o dobro do tamanho das antigas (assets/environment/cave/),
// porque o sorteio dos andares (CaveLayout) mede as antigas.
import { Tela, abre, acaso, sorte, mix, h2 } from "./tela.mjs"
import { bloco } from "./rocks.mjs"
const R = process.argv[2], DE = R + "/assets/environment/cave/", PARA = R + "/art/farm/cave/"
const FUNDO = "#0b0d18", C = ["#0d0f1c", "#1f2439", "#2e3550", "#414b67", "#5a6683", "#828da6"], Q = [C[0], "#262138", "#3a334e", "#514964", "#6d647e", "#958ba2"]
const M = ["#24130f", "#3d2418", "#553521", "#6e482c", "#88603c", "#a57c50"], F = ["#17161f", "#33363f", "#4d5260", "#747b8c", "#a6adba"]
const B4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16)
/** Ruido que se repete a cada `n` casas de `e` pixels (texturas sem emenda). */
const ruidoN = (x, y, e, n, s) => { const u = x / e, v = y / e, a = Math.floor(u), b = Math.floor(v); let f = u - a, g = v - b; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); const m = (k) => ((k % n) + n) % n
  const p = acaso(m(a), m(b), s), q = acaso(m(a + 1), m(b), s), r = acaso(m(a), m(b + 1), s), t = acaso(m(a + 1), m(b + 1), s); return (p + (q - p) * f) * (1 - g) + (r + (t - r) * f) * g }
/** Some aos poucos na rocha escura: k(x, y) de 0 (inteiro) a 1 (sumiu), em degraus pontilhados. */
function some(t, k) { for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) { const i = (y * t.w + x) * 4; if (!t.d[i + 3]) continue; const n = Math.max(0, Math.min(5, Math.floor(k(x, y) * 5 + B4[(y & 3) * 4 + (x & 3)] * 0.9))); if (n >= 5) { t.d[i + 3] = 0; continue }
  const f = h2(FUNDO); for (let c = 0; c < 3; c++) t.d[i + c] = Math.round(t.d[i + c] + (f[c] - t.d[i + c]) * n * 0.2) } }
/** Muro de pedras empilhadas, de tras (alto) para a frente (pe'). `alto` = altura das pedras. */
function muro(w, h, s) { const t = new Tela(w, h), r = sorte(s), ps = []; let l = 0
  for (let y = 18; y < 13; y++) for (let x = 12; x < w - 12; x++) t.p(x, y, C[0])
  for (let y = h - 4; y > 22; y -= 17, l++) for (let x = (l & 1 ? 6 : 17); x < w - 4; x += 25) ps.push([x + (r() - 0.5) * 9, l ? y + (r() - 0.5) * 8 : h - 2 - r() * 3, 25 + r() * 14, (l ? 32 : 24) + r() * 16, r() < 0.24 ? Q : C])
  ps.sort((a, b) => a[1] - b[1]); for (let y = 30; y < h - 6; y++) for (let x = 14; x < w - 14; x++) t.p(x, y, C[0])
  ps.forEach(([x, pe, a, b, cor], i) => { a = Math.min(a, 38); x = Math.max(a / 2 + 1, Math.min(w - a / 2 - 2, x)); pe = Math.min(h - 2, Math.round(pe)); b = Math.min(b, pe - 2); const q = new Tela(w, h); bloco(q, [Math.round(x), pe, a, b], cor, s * 31 + i); q.contorno(C[0])
    for (let y = 0; y < h; y++) for (let X = 0; X < w; X++) if (q.tem(X, y)) for (const [dx, dy] of [[2, 0], [3, 1], [0, -2]]) if (t.tem(X + dx, y + dy) && !q.tem(X + dx, y + dy)) { const k = ((y + dy) * w + X + dx) * 4; for (let c = 0; c < 3; c++) t.d[k + c] = Math.max(h2(C[0])[c], t.d[k + c] * 0.8) }
    t.cola(q, 0, 0) })
  return t }
const copia = (t) => { const o = new Tela(t.w, t.h); t.d.copy(o.d); return o }
const nomes = ["1_1", "1_2", "1_3", "1_4", "4_1", "4_2", "4_3", "4_4"], pilares = ["3_1", "3_2", "3_3", "3_4", "3_5"]
nomes.forEach((n, i) => { const v = abre(DE + `walls/wall_${n}.png`), t = muro(v.w * 2, v.h * 2, 910 + i), sul = copia(t), H = t.h
  some(t, (x, y) => 1.15 - y / (H * 0.5) + (ruidoN(x, 0, 9, 99, i) - 0.5) * 0.35); t.salva(PARA + `wall_${n}.png`)
  some(sul, (x, y) => (y - H * 0.42) / (H * 0.46) + (ruidoN(x, 0, 9, 99, i + 40) - 0.5) * 0.35); sul.salva(PARA + `wall_${n}_south.png`) })
pilares.forEach((n, i) => { const v = abre(DE + `walls/wall_${n}.png`), W = v.w * 2
  for (const lado of [0, 1]) { const t = muro(W, v.h * 2, 960 + i * 2 + lado); if (!lado) { const p = copia(t); some(p, (x, y) => (y - t.h * 0.56) / (t.h * 0.34) + (ruidoN(x, 0, 9, 99, i + 60) - 0.5) * 0.3); p.salva(PARA + `wall_${n}_tip.png`) } some(t, (x, y) => 1.1 - (lado ? W - 1 - x : x) / (W * 0.55) + (ruidoN(0, y, 9, 99, i + lado * 9 + 80) - 0.5) * 0.3); t.salva(PARA + `wall_${n}${lado ? "_right" : ""}.png`) } })

// ---------------------------------------------------------------- chao (512 px sem emenda) e rocha macica (256 px)
const CH = ["#2c2a33", "#38353e", "#434047", "#4e4a50", "#5d585c", "#77716f"], N = 512, chao = new Tela(N, N), rc = sorte(77), P = (t, x, y, c) => t.p(((x % t.w) + t.w) % t.w | 0, ((y % t.h) + t.h) % t.h | 0, c)
for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const v = ruidoN(x, y, 64, 8, 1) * 0.6 + ruidoN(x, y, 32, 16, 2) * 0.28 + ruidoN(x, y, 8, 64, 3) * 0.12; chao.p(x, y, CH[v < 0.4 ? 1 : v > 0.6 ? 3 : 2]) }
for (let i = 0; i < 2600; i++) { const x = rc() * N | 0, y = rc() * N | 0, c = rc() < 0.5 ? CH[1] : CH[3], n = 2 + rc() * 4 | 0; for (let k = 0; k < n; k++) P(chao, x + k, y, c) } // marcas rasas do piso
for (let i = 0; i < 26; i++) { let x = rc() * N, y = rc() * N, a = rc() * 6.3; const n = 24 + rc() * 40; for (let k = 0; k < n; k++) { P(chao, x, y, CH[0]); if (k % 3) P(chao, x, y + 1, CH[3]); a += (rc() - 0.5) * 0.9; x += Math.cos(a); y += Math.sin(a) * 0.7 } } // rachaduras
const seixo = [".ab.\nabbc\nkcck", "..aab.\n.aabbc\nabbbcc\nkccckk", ".aabb..\naabbbc.\nabbbbcc\nkbbcccc\n.kkkkk."]
for (let i = 0; i < 330; i++) { const x = rc() * N | 0, y = rc() * N | 0; if (ruidoN(x, y, 64, 8, 9) < 0.42) continue; const g = seixo[rc() < 0.62 ? 0 : rc() < 0.7 ? 1 : 2].split("\n"); g.forEach((l, j) => [...l].forEach((c, k) => { if (c !== ".") P(chao, x + k, y + j, { a: CH[5], b: CH[4], c: CH[1], k: CH[0] }[c]) })) }
chao.salva(PARA + "floor.png")
const rocha = new Tela(256, 256), pts = []; for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) pts.push([(x + 0.2 + rc() * 0.6) * 32, (y + 0.2 + rc() * 0.6) * 32])
for (let y = 0; y < 256; y++) for (let x = 0; x < 256; x++) { let a = 1e9, b = 1e9, dx = 0, dy = 0; for (const [px, py] of pts) { const u = ((x - px + 384) % 256) - 128, v = ((y - py + 384) % 256) - 128, d = Math.hypot(u, v * 1.2); if (d < a) { b = a; a = d; dx = u; dy = v } else if (d < b) b = d }
  rocha.p(x, y, b - a < 1.6 ? "#080a13" : b - a < 3.4 && dx + dy < 0 ? "#161a2a" : dx + dy < -8 ? "#11141f" : FUNDO) }
rocha.salva(PARA + "rock.png")
// sombras no pe' das paredes: preto-azulado com transparencia em degraus
const sombra = (w, h, k, n) => { const t = new Tela(w, h), c = h2("#0b0d18"); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const a = Math.max(0, Math.floor(k(x, y) * 4 + B4[(y & 3) * 4 + (x & 3)] * 0.8)) / 4, i = (y * w + x) * 4; t.d.set([...c, Math.round(Math.min(1, a) * 165)], i) } t.salva(PARA + n + ".png") }
sombra(32, 28, (x, y) => 1 - y / 26, "shade_top"); sombra(20, 32, (x) => 0.8 - x / 20, "shade_side")

// ---------------------------------------------------------------- escadas
const up = abre(DE + "stairs_up.png"), UW = up.w, UH = up.h * 2, duplo = new Tela(UW * 2, UH)
for (const preso of [0, 1]) { const t = muro(UW, UH, 933), cx = UW / 2, pe = UH, alto = 40
  some(t, (x, y) => 1.15 - y / (UH * 0.4) + (ruidoN(x, 0, 9, 99, 5) - 0.5) * 0.3)
  const arco = (x, y, r) => y < pe - alto ? Math.hypot(x - cx, (y - pe + alto) * 1.1) <= r : Math.abs(x - cx) <= r, PC = ["#0d0f1c", "#363d55", "#4b556f", "#66718c", "#8993aa", "#b1b9c8"]
  for (let y = 0; y < pe; y++) for (let x = cx - 46; x <= cx + 46; x++) { if (!arco(x, y, 43)) { if (arco(x, y, 45)) t.p(x, y, PC[0]); continue }
    if (!arco(x, y, 31)) { const cima = y < pe - alto, a = cima ? Math.atan2(y - pe + alto, x - cx) * 7 / Math.PI + 30 : (y - pe + 400) / 13.4, k = a - Math.floor(a), d = cima ? Math.hypot(x - cx, (y - pe + alto) * 1.1) : Math.abs(x - cx), tom = acaso(Math.floor(a), x < cx ? 1 : 2, 19)
      let l = tom < 0.3 ? 2 : tom > 0.75 ? 4 : 3; if (k < 0.1 || d < 32.4) l = 0; else if (k > 0.86 || d > 41) l = Math.max(1, l - 1); else if (k < 0.24) l++; if (x > cx + 14 && l > 1) l--; if (ruidoN(x, y, 5, 99, 12) > 0.78 && l > 1) l--; t.p(x, y, PC[l]); continue }
    // degraus que sobem para dentro: cada um mais estreito, mais baixo e mais escuro
    let base = pe, c = "#07080f"; for (let q = 0; q < 6; q++) { const hq = 10 - q, w = 30 - q * 3; if (y < base && y >= base - hq && Math.abs(x - cx) <= w) { const v = y - base + hq, esc = q / 6; c = mix(v < 1 ? "#c0c7d4" : v < 4 ? "#8791a8" : v < 5 ? "#3a425a" : "#4d566f", "#07080f", esc * 0.86 + (Math.abs(x - cx) > w - 3 ? 0.3 : 0)) } base -= hq }
    t.p(x, y, c) }
  if (preso) { // portao de ferro com cadeado
    for (const dx of [-25, -17, -9, -1, 7, 15, 23]) for (let y = 0; y < pe - 2; y++) if (arco(cx + dx, y, 30) && arco(cx + dx + 2, y, 30)) { t.p(cx + dx, y, F[4]); t.p(cx + dx + 1, y, F[2]); t.p(cx + dx + 2, y, F[0]) }
    for (const y of [pe - 52, pe - 30, pe - 9]) for (let x = cx - 31; x <= cx + 31; x++) if (arco(x, y, 31)) { t.p(x, y - 1, F[0]); t.p(x, y, F[3]); t.p(x, y + 1, F[2]); t.p(x, y + 2, F[1]); t.p(x, y + 3, F[0]) }
    t.grade(cx - 9, pe - 41, "......kkkkkk......\n.....kffffffk.....\n....kfkkkkkkfk....\n....kfk....kfk....\n....kfk....kfk....\n..kkkkkkkkkkkkkk..\n.kaaaaaaaaaaaabbk.\n.kabbbbbbbbbbbbck.\n.kabbbbkkkkbbbbck.\n.kabbbbkkkkbbbbck.\n.kabbbbbkkbbbbbck.\n.kabbbbbkkbbbbbck.\n.kabbbbbkkbbbbbck.\n.kabbbbbbbbbbbcck.\n.kbccccccccccccck.\n..kkkkkkkkkkkkkk..", { k: "#1f1410", f: F[4], a: "#ffe39a", b: "#e2ab45", c: "#9c6528" }) }
  duplo.cola(t, preso * UW, 0) }
duplo.salva(PARA + "stairs_up.png")
{ const t = new Tela(64, 52), PC = [C[0], "#363d55", "#4b556f", "#66718c", "#8993aa", "#b1b9c8"]
  for (let y = 0; y < 52; y++) for (let x = 0; x < 64; x++) { const b = Math.min(x, 63 - x, y, 51 - y); if (b < 0 || (x < 2 || x > 61) && (y < 2 || y > 49)) continue
    if (b < 7 || y > 43) { const h = y < 7 || y > 43, a = (h ? x : y) / 11.4 + (y > 43 ? 0.4 : 0), k = a - Math.floor(a), tom = acaso(Math.floor(a), h ? (y < 7 ? 1 : 2) : x < 32 ? 3 : 4, 8); let l = tom < 0.3 ? 2 : tom > 0.72 ? 4 : 3; if (b < 1 || k < 0.09) l = 0; else if (b < 2) l = 5; else if (b === 6 || y === 44) l = 1; if (x > 57 && l > 1) l--; t.p(x, y, PC[l]); continue }
    const q = (y - 7) / 6.2 | 0, v = (y - 7) - q * 6.2, m = 1 + q * 2.4; t.p(x, y, x < 7 + m || x > 56 - m ? "#07080f" : mix(v < 1 ? "#a9b2c4" : v < 3.6 ? "#737e98" : "#3a425a", "#07080f", q / 6.4)) }
  t.salva(PARA + "stairs_down.png") }
{ const t = new Tela(20, 28); t.grade(0, 0, "......kkkkkkkk......\n....kkaaaaaabbkk....\n...kaaabbbbbbbbck...\n..kaabkkkkkkkkbbck..\n..kabk........kbck..\n..kabk........kbck..\n..kabk........kbck..\n..kaabkkkkkkkkbbck..\n...kabbbbbbbbbbck...\n....kkbbccccbckk....\n......kkkabkkk......\n........kabk........\n........kabk........\n.......kaabbk.......\n........kabk........\n........kabk........\n........kabk........\n........kabkkkk.....\n........kabbbbck....\n........kabkkbck....\n........kabk.kk.....\n........kabkkkk.....\n........kabbbbbck...\n........kabkkkbck...\n........kabk..kk....\n........kbck........\n.........kk.........\n....................", { k: "#2c1a10", a: "#ffeaa8", b: "#e8b44c", c: "#a56c2a" }); t.salva(PARA + "key.png") }

// ---------------------------------------------------------------- detalhes do chao: 10 quadros de 32 x 32
const D = new Tela(320, 32), K = "#1b1922"
const cogu = (x, y, w, c) => { for (let j = 0; j < 5; j++) { D.p(x, y - j, "#b9b3a8"); D.p(x + 1, y - j, "#7d776f") } for (let j = 0; j < 5; j++) { const m = [w, w, w - 1, w - 2, w - 4][j]; for (let i = -m; i <= m; i++) D.p(x + i, y - 5 - j, Math.abs(i) === m || j === 0 ? c[0] : i < -m * 0.2 && j > 1 ? c[3] : i > m * 0.4 ? c[1] : c[2]) } D.p(x - 2, y - 7, "#f1f6ee"); D.p(x + 2, y - 8, "#f1f6ee") }
const AZ = ["#143042", "#23627a", "#3b97a8", "#7fd6d2"], MR = ["#321c1e", "#7a3f36", "#a85d47", "#d28d66"]
cogu(12, 24, 6, AZ); cogu(21, 27, 4, AZ); cogu(20, 18, 4, AZ); cogu(32 + 11, 26, 5, MR); cogu(32 + 20, 23, 7, MR)
// lascas de minerio: cobre, esmeraldite, obsidianita
;[["#4a1d14", "#8c3a22", "#d0643a", "#ffa877"], ["#0f3a2c", "#1f7a54", "#3cbc7c", "#a5f2c0"], ["#160f26", "#3a2a5c", "#67509a", "#b7a2e4"]].forEach((c, k) => { const X = 64 + k * 32; for (const [x, y, h, i] of [[8, 25, 11, -0.3], [14, 27, 16, 0.05], [20, 26, 10, 0.35], [25, 22, 6, 0.2]]) for (let j = 0; j < h; j++) { const w = j > h - 4 ? h - j - 1 : 3, m = x + i * j; for (let a = -w; a <= w; a++) D.p(X + m + a, y - j, Math.abs(a) === w || j === 0 ? c[0] : a < 0 ? c[3] : a === 0 ? c[2] : c[1]) } })
D.grade(160 + 5, 10, "..kk..............kk..\n.kaakk...........kabk.\n.kabbakkkkkkkkkkkabbk.\n..kabbaaaaaaaaaabbbk..\n.kabbkbbbbbbbbbbkkbck.\n.kbckkkkkkkkkkkk.kkk..\n..kk..................", { k: K, a: "#e6decb", b: "#b7ac95", c: "#857b69" })
D.grade(192 + 6, 8, "....kkkkkkkk....\n..kkaaaaaabbkk..\n.kaaaaaaabbbbck.\n.kaaaaaabbbbbck.\nkaakkkabbkkkbbck\nkabkkkabbkkkbcck\nkabbkabbbbkbbcck\n.kabbbkkkbbbbck.\n..kabbkkbbbcck..\n..kbkbkbkbkbck..\n..kbkbkbkbkbk...\n...kkkkkkkkk....", { k: K, a: "#e6decb", b: "#b7ac95", c: "#857b69" })
for (let y = 0; y < 26; y++) for (let x = 0; x < 30; x++) { const v = Math.hypot((x - 15) / 15, (y - 13) / 10) + (ruidoN(x, y, 5, 99, 31) - 0.5) * 0.9; if (v < 0.72) D.p(224 + x, y + 3, v > 0.6 ? "#26382f" : acaso(x, y, 32) < 0.24 ? "#5a7d4c" : acaso(x, y >> 1, 33) < 0.4 ? "#3a5a3e" : "#31493a") } // musgo
for (const [x, y, w, h, s] of [[10, 25, 13, 11, 3], [20, 22, 9, 15, 4], [24, 28, 9, 7, 5]]) { const b = new Tela(32, 32); bloco(b, [x, y, w, h], ["#1d1a22", "#322e38", "#46414a", "#5c565c", "#79726f", "#9a928a"], s); b.contorno("#1d1a22"); D.cola(b, 256, 0) }
for (let y = 0; y < 20; y++) for (let x = 0; x < 30; x++) { const v = Math.hypot((x - 15) / 14, (y - 10) / 8) + (ruidoN(x, y, 6, 99, 41) - 0.5) * 0.4; if (v < 0.9) D.p(288 + x, y + 7, v > 0.78 ? "#221f2a" : y > 4 && v > 0.6 && y < 9 ? "#5e7f9c" : acaso(x >> 2, y, 42) < 0.08 ? "#8fb4c8" : "#2c3c55") } // poca
D.salva(PARA + "details.png")
