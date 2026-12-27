// Missao "O Quinto Guardiao" em pixel fino. node crypt.mjs <raiz do projeto> [previa.png]
// art/farm/cemetery: crypt_open, vigil_off, vigil_on, aurora_grave, aurora_lamp. art/farm/crypt: a sala e os
// objetos dela. art/battle/crypt.png: o cenario da luta. A cena e' montada por tools/generate_crypt.gd.
import { mkdirSync } from "node:fs"
import { Tela, acaso, ruido, sorte, mix, h2 } from "./tela.mjs"
import { PE, PM, FE, SECO, poli, lavra, rachadura, pe, musgo, barra, pilarEm, tumulo } from "./grave_parts.mjs"
const R = process.argv[2], FORA = R + "/art/farm/cemetery/", DENTRO = R + "/art/farm/crypt/", S = 20281227
mkdirSync(DENTRO, { recursive: true })
const FOGO = ["#16384e", "#256a86", "#43a9bd", "#8fe6e4", "#e4fffa"], OURO = ["#4a2c1c", "#8a5a26", "#c98f3a", "#f0c860", "#fff0b0"]
const BREU = "#0c0b13", ROXO = ["#1d1828", "#2c2440", "#433560", "#6a4f92"]
/** Chama em gota: `h` de altura, base em (x, y). */
const chama = (t, x, y, h, cor, s = 0) => { for (let k = 0; k < h; k++) { const u = k / h, w = h * 0.3 * Math.sin(Math.PI * Math.min(1, 0.22 + u * 0.78)) * (1 - u * 0.35), d = Math.sin(u * 4 + s) * u * h * 0.1; for (let i = -Math.ceil(w); i <= Math.ceil(w); i++) { const e = Math.abs(i) / (w + 0.01); if (e <= 1) t.p(x + i + d, y - k, cor[e > 0.78 || u > 0.88 ? 1 : e > 0.5 || u > 0.66 ? 2 : e > 0.24 || u > 0.42 ? 3 : 4]) } } }

// ---- cripta aberta: a mesma do mapa, sem as grades, com a escada que desce
tumulo({ w: 312, h: 276, meia: 132, alto: 128, porta: [22, 58], colunas: [-110, -52, 52, 110], brilho: true, s: 20271031 + 600, cruz: true, aberta: true }).salva(FORA + "crypt_open.png")

// ---- lampiao da vigilia: pedestal de pedra com casinha de ferro; apagado e aceso
for (const aceso of [false, true]) { const t = new Tela(56, 112), cx = 26, b = 106
  lavra(t, (x, y) => Math.abs(x - cx) <= 17 && y >= b - 9 && y < b, PM, S, 5); lavra(t, (x, y) => Math.abs(x - cx) <= 13 && y >= b - 16 && y < b - 8, PM, S + 1, 5)
  lavra(t, (x, y) => Math.abs(x - cx) <= 6 + Math.abs(y - (b - 34)) * 0.1 && y >= b - 48 && y < b - 15, PE, S + 2, 4); lavra(t, (x, y) => Math.abs(x - cx) <= 14 && y >= b - 54 && y < b - 47, PM, S + 3, 5)
  for (let y = b - 80; y < b - 54; y++) for (let x = cx - 9; x <= cx + 9; x++) t.p(x, y, aceso ? FOGO[Math.abs(x - cx) > 6 || y < b - 76 ? 0 : 1] : Math.abs(x - cx) > 6 ? "#0e0d16" : "#181722")
  if (aceso) chama(t, cx, b - 56, 21, FOGO, 1); else { t.p(cx, b - 56, "#3a3444"); t.p(cx, b - 57, "#3a3444"); t.p(cx + 1, b - 58, "#565060"); for (let x = -3; x <= 3; x++) t.p(cx + x, b - 55, "#2a2632") }
  for (const x of [-10, 9]) barra(t, cx + x, b - 80, b - 54, 3); for (const x of [-3, 4]) for (let y = b - 80; y < b - 54; y += 1) if (!aceso || y < b - 74 || y > b - 58) t.p(cx + x, y, FE[2])
  lavra(t, poli([[cx - 18, b - 79], [cx - 9, b - 92], [cx + 9, b - 92], [cx + 18, b - 79]]), PE, S + 4, 5); lavra(t, (x, y) => Math.hypot(x - cx, y - (b - 95)) <= 4, PE, S + 5, 0)
  rachadura(t, cx + 2, b - 46, 14, S + 6, PE); musgo(t, S + 7, 0.78); pe(t, 4, 52, b + 3, S + 8); if (aceso) for (const [x, y] of [[-13, -53], [-12, -53], [12, -53], [13, -53], [-8, -53], [8, -53], [-5, -46], [-5, -44]]) t.p(cx + x, b + y, FOGO[2])
  t.salva(FORA + (aceso ? "vigil_on" : "vigil_off") + ".png") }

// ---- lapide da Aurora: pedra nova, clara, com a arvore de pedra gravada e flores da lua no pe'
{ const t = new Tela(84, 84), cx = 40, b = 76, C = ["#2a2836", "#5a5866", "#84828c", "#a8a6aa", "#c8c5c2", "#ebe7de"]
  lavra(t, (x, y) => Math.abs(x - cx) <= 24 && y >= b - 8 && y < b, C, S + 20, 6); lavra(t, (x, y) => y < b - 7 && Math.abs(x - cx) <= 18 && (y >= 32 || Math.hypot(x - cx, (y - 32) / 1.05) <= 18.5), C, S + 21, 7)
  const g = (x, y) => { t.p(x, y, C[1]); t.p(x + 1, y + 1, C[5]) }; for (let y = 34; y < 50; y++) { g(cx - 1, y); t.p(cx, y, C[1]); if (y > 46) { g(cx - 3 - (y - 47), y); g(cx + 1 + (y - 47), y) } }
  for (const [x, y] of [[-7, 26], [-3, 22], [3, 22], [7, 26], [-9, 31], [9, 31], [-4, 28], [4, 28], [0, 25], [-6, 34], [6, 34], [0, 31]]) for (let j = -1; j <= 1; j++) for (let i = -2; i <= 1; i++) if (Math.abs(i + 0.5) + Math.abs(j) < 2.4) t.p(cx + x + i, y + j, j < 0 ? C[1] : C[2])
  for (let l = 0; l < 2; l++) for (let x = -11 + l * 3; x <= 10 - l * 3; x++) if (acaso(x >> 1, l, S + 22) < 0.8) { t.p(cx + x, 56 + l * 5, C[1]); t.p(cx + x, 57 + l * 5, C[5]) }
  pe(t, 6, 78, 81, S + 23); const r = sorte(S + 24); for (const [x, y] of [[12, 74], [19, 79], [27, 76], [52, 77], [60, 80], [67, 74], [73, 79], [36, 80]]) { const h = 5 + (r() * 5 | 0); for (let k = 0; k < h; k++) t.p(x, y - k, k < 2 ? "#2c4a40" : "#4c7a5c"); const y0 = y - h; for (const [i, j, c] of [[0, -2, 4], [-1, -1, 4], [1, -1, 3], [-2, 0, 3], [0, -1, 5], [-1, 0, 5], [0, 0, 5], [1, 0, 4], [2, 0, 2], [0, 1, 2]]) t.p(x + i, y0 + j, ["", "", "#5a7ca8", "#8fb4dc", "#c4def4", "#fff6d0"][c]) }
  t.salva(FORA + "aurora_grave.png") }

// ---- Lamparina da Aurora (diario e despedida)
{ const t = new Tela(48, 64), cx = 23
  for (let a = 0; a <= 40; a++) { const q = Math.PI * a / 40; for (const d of [0, 1]) t.p(cx + Math.cos(q) * (11 - d), 16 - Math.sin(q) * (12 - d), OURO[d ? 1 : 3]) }
  const o = (y0, y1, m) => { for (let y = y0; y < y1; y++) for (let x = -m(y); x <= m(y); x++) t.p(cx + x, y, OURO[x < -m(y) * 0.5 ? 3 : x > m(y) * 0.45 ? 1 : 2]) }
  for (let y = 24; y < 50; y++) for (let x = -10; x <= 10; x++) t.p(cx + x, y, Math.abs(x) > 7 ? "#5a3a22" : Math.hypot(x, y - 39) < 9 ? "#d9944a" : "#8a5530")
  chama(t, cx, 48, 21, ["", "#ff9a3c", "#ffc65a", "#ffe79a", "#fffbe0"], 0.6); for (const x of [-11, -10, 10, 11]) for (let y = 24; y < 50; y++) t.p(cx + x, y, OURO[x < -10 ? 3 : x < 0 ? 2 : x > 10 ? 1 : 2])
  o(15, 24, (y) => 3 + (y - 15) * 1.15); o(50, 53, () => 13); o(53, 57, () => 10); o(57, 60, () => 14)
  t.contorno("#2a1810"); t.salva(FORA + "aurora_lamp.png") }
// a mesma, no tamanho do mapa (pousada no chao na despedida)
{ const t = new Tela(22, 32), cx = 10, l = (y, m) => { for (let x = -m; x <= m; x++) t.p(cx + x, y, OURO[x < -m * 0.4 ? 3 : x > m * 0.4 ? 1 : 2]) }
  for (let a = 0; a <= 20; a++) { const q = Math.PI * a / 20; t.p(cx + Math.cos(q) * 5, 7 - Math.sin(q) * 5, OURO[2]) }
  for (let y = 11; y < 24; y++) for (let x = -5; x <= 5; x++) t.p(cx + x, y, Math.abs(x) === 5 ? OURO[x < 0 ? 3 : 1] : Math.hypot(x, y - 18) < 5 ? "#d9944a" : "#8a5530")
  chama(t, cx, 23, 10, ["", "#ff9a3c", "#ffc65a", "#ffe79a", "#fffbe0"], 0.6); l(7, 2); l(8, 3); l(9, 5); l(10, 6); l(24, 6); l(25, 5); l(26, 7); l(27, 7)
  t.contorno("#2a1810"); t.salva(FORA + "aurora_lamp_small.png") }

// ================================================================= a sala
/** Piso de lajes grandes com um caminho e um circulo gravados, e parede de blocos no alto. */
function sala(W, H, { alto, lado, baixo, porta, disco, caminho, nichos, colunas, k = 1 }) { const t = new Tela(W, H), LA = ["#1b1a26", "#2f2e3e", "#414152", "#545467", "#6b6b7c"], DX = 46 * k, DY = 34 * k
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const j = Math.floor(y / DY), X = x + (j & 1) * DX / 2, i = Math.floor(X / DX), u = X - i * DX, v = y - j * DY, q = acaso(i, j, S + 40), n = ruido(x, y, 9, S + 41)
    let c = q > 0.7 ? 3 : q > 0.25 ? 2 : 1; if (u < 2 || v < 2) c = 0; else if (u < 4 || v < 4) c = Math.min(4, c + 1); else if (u > DX - 3 || v > DY - 3) c = Math.max(1, c - 1); else if (n > 0.76) c = Math.min(4, c + 1); else if (n < 0.2) c = Math.max(1, c - 1); t.p(x, y, LA[c])
    // caminho de pedra roxa e circulo em volta do sarcofago
    if (caminho && Math.abs(x - caminho[0]) < caminho[1] && y > caminho[2]) { const e = caminho[1] - Math.abs(x - caminho[0]); if (c) t.p(x, y, e < 3 ? "#8c7a4a" : e < 5 ? BREU : ROXO[Math.min(3, Math.max(1, c - (n < 0.45 ? 1 : 0)))]) }
    if (disco) { const d = Math.hypot(x - disco[0], (y - disco[1]) * 1.5); for (const [r, l, z] of [[disco[2], 3, "#8c7a4a"], [disco[2] - 9 * k, 2, "#4f8fa0"]]) if (Math.abs(d - r) < l && c) t.p(x, y, n < 0.3 ? "#3c3a4c" : z); const a = Math.atan2((y - disco[1]) * 1.5, x - disco[0]), g = ((a / Math.PI * 8) % 1 + 1) % 1; if (c && d < disco[2] - 14 * k && d > disco[2] - 24 * k && Math.abs(g - 0.5) < 0.13) t.p(x, y, "#4f8fa0") } }
  for (let i = 0; i < W * H / 26000; i++) { const x = acaso(i, 1, S + 42) * W | 0, y = alto + acaso(i, 2, S + 42) * (H - alto) | 0; let a = x, b = y; const r = sorte(S + 43 + i); for (let z = 0; z < 26 * k; z++) { t.p(a, b, LA[0]); t.p(a + 1, b, LA[4]); a += r() < 0.4 ? -1 : r() < 0.6 ? 1 : 0; b += r() < 0.8 ? 1 : 0 } }
  // parede do fundo
  const pa = new Tela(W, alto), BX = 34 * k, BY = 20 * k; for (let y = 0; y < alto; y++) for (let x = 0; x < W; x++) { const j = Math.floor((alto - 1 - y) / BY), v = (alto - 1 - y) - j * BY, X = x + (j & 1) * BX / 2, i = Math.floor(X / BX), u = X - i * BX, q = acaso(i, j, S + 50), n = ruido(x, y, 8, S + 51)
    let c = q > 0.75 ? 3 : 2; if (v < 2 || u < 2) c = 0; else if (v > BY - 3 || u < 4) c = Math.min(4, c + 1); else if (v < 4 || u > BX - 3) c = 1; else if (n < 0.24) c = Math.max(1, c - 1); const cor = [PE[0], "#2f2e3d", "#454556", "#585a69", "#767885"][c]; pa.p(x, y, mix(cor, BREU, Math.max(0, Math.floor((1 - y / alto) * 6 + acaso(x, y, 3) * 0.6)) * 0.13)) }
  for (let x = 0; x < W; x++) { for (let z = 0; z < 7 * k; z++) pa.p(x, alto - 1 - z, z > 5 * k ? PM[5] : z > 3 * k ? PM[3] : z > 0 ? PM[2] : PM[0]); for (let z = 0; z < 5 * k; z++) pa.p(x, z, BREU) }
  // nichos com caveira ou vela
  for (const [i, x0] of nichos.entries()) { const w = 13 * k, y1 = alto - 20 * k, y0 = y1 - 26 * k, f = (x, y) => Math.abs(x - x0) <= w && y < y1 && (y >= y0 || Math.hypot(x - x0, y - y0) <= w); for (let y = 0; y < alto; y++) for (let x = x0 - w - 5; x <= x0 + w + 5; x++) if (f(x, y)) pa.p(x, y, y > y1 - 4 ? "#3c3a4a" : "#100f18"); else if (f(x - 3, y) || f(x + 3, y) || f(x, y + 3) || f(x, y - 3)) pa.p(x, y, f(x + 3, y) || f(x, y + 3) ? PM[4] : PM[2])
    if (i % 2) { const v = (a, h) => { for (let y = 0; y < h; y++) for (let q = 0; q < 5; q++) pa.p(x0 + a + q, y1 - 3 - y, q < 1 ? "#fff0d0" : q > 3 ? "#8f8070" : "#cfc0a0"); chama(pa, x0 + a + 2, y1 - 4 - h, 11, FOGO, a) }; v(-9, 13); v(-1, 19); v(6, 9) }
    else pa.grade(x0 - 8, y1 - 17, "....aaaaaaa....\n..aabbbbbbbcc..\n.aabbbbbbbbbcc.\n.abbbbbbbbbbcc.\naabkkkbbbkkkbcc\naabkkkkbkkkkbcc\naabkkkbbbkkkbcc\n.abbbbbkbbbbcc.\n..abbbkkkbbcc..\n...abbbbbbcc...\n...abkbkbkbc...\n...abkbkbkbc...\n....cccccccc...", { a: "#efe8d2", b: "#c9c0aa", c: "#857d74", k: "#17151f" }) }
  for (const x of colunas) { lavra(pa, (a, y) => Math.abs(a - x) <= 11 * k && y > 0, PE, S + 60 + x, 6); for (let y = 0; y < alto; y++) for (const q of [-6, 0, 5]) { pa.p(x + q * k, y, PE[2]); pa.p(x + q * k + 1, y, PE[5]) } for (const [a, b, m] of [[0, 14 * k, 17], [alto - 13 * k, alto, 17]]) lavra(pa, (q, y) => Math.abs(q - x) <= m * k && y >= a && y < b, PM, S + 61 + x, 6) }
  // sombra da parede no chao
  for (let y = alto; y < alto + 22 * k; y++) for (let x = 0; x < W; x++) { const i = (y * W + x) * 4, f = y < alto + 10 * k ? 0.55 : 0.78; for (let c = 0; c < 3; c++) t.d[i + c] *= f }
  t.cola(pa, 0, 0)
  // topo das paredes dos lados e da frente: breu com beirada de pedra
  if (lado) for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const d = Math.min(x - lado, W - 1 - lado - x), e = H - 1 - baixo - y, vao = Math.abs(x - porta[0]) < porta[1], m = vao ? Math.max(d, 0) : Math.min(d, e); if (m >= 0 && !(vao && y > H - baixo)) continue
      if (vao) { const z = porta[1] - Math.abs(x - porta[0]); const s = Math.floor((y - (H - baixo)) / 12); t.p(x, y, z < 4 ? PM[z < 2 ? 1 : 4] : (y - (H - baixo)) % 12 < 2 ? "#b6d8e0" : mix("#6f8fa4", "#a8d4dc", Math.min(1, s / 5))); continue }
      if (y < alto && d < 0 && y < 5) { t.p(x, y, BREU); continue } const p = -m; t.p(x, y, p < 3 ? PM[4] : p < 9 ? PM[((x + y) >> 4) % 3 ? 2 : 3] : p < 11 ? PM[0] : BREU) }
  return t }
// sala do jogo: 416 x 336 px do mundo
sala(832, 672, { alto: 152, lado: 78, baixo: 74, porta: [416, 46], disco: [416, 262, 150], caminho: [416, 34, 330], nichos: [168, 248, 584, 664], colunas: [118, 326, 506, 714] }).salva(DENTRO + "room.png")

// ---- objetos da sala
{ const t = new Tela(72, 188), cx = 32; lavra(t, (x, y) => Math.abs(x - cx) <= 17 && y >= 24 && y < 168, PE, S + 80, 7); for (let y = 26; y < 166; y++) for (const q of [-11, -3, 5, 12]) { t.p(cx + q, y, PE[2]); t.p(cx + q + 1, y, PE[5]) }
  for (let y = 26; y < 166; y++) for (let x = cx + 6; x <= cx + 17; x++) if (acaso(x, y, 7) < (x - cx) / 26) t.p(x, y, PE[2]); for (const [a, b, m] of [[8, 18, 27], [18, 26, 22], [160, 170, 22], [170, 182, 27]]) lavra(t, (x, y) => Math.abs(x - cx) <= m && y >= a && y < b, PM, S + 81 + a, 7)
  rachadura(t, cx - 6, 60, 50, S + 82, PE); rachadura(t, cx + 7, 112, 34, S + 83, PE); t.salva(DENTRO + "column.png") }
{ const t = new Tela(56, 92), cx = 27; for (const l of [-1, 0, 1]) for (let y = 48; y < 88; y++) for (let a = 0; a < 3; a++) t.p(cx + l * (2 + (y - 48) * 0.36) + a - 1, y, FE[a === 0 ? 4 : a === 1 ? 2 : 1]); for (let x = -9; x <= 9; x++) { t.p(cx + x, 70, FE[3]); t.p(cx + x, 71, FE[1]) }
  chama(t, cx - 6, 42, 24, FOGO, 2); chama(t, cx + 7, 42, 20, FOGO, 4); chama(t, cx, 43, 36, FOGO, 0)
  for (let y = 38; y < 52; y++) { const m = 18 - ((y - 38) / 14) ** 2 * 11; for (let x = -m; x <= m; x++) t.p(cx + x, y, y < 40 ? FE[4] : x < -m * 0.5 ? FE[3] : x > m * 0.4 ? FE[1] : FE[2]) } for (let x = -14; x <= 14; x += 4) t.p(cx + x, 41, FOGO[3]); t.contorno(FE[0]); t.salva(DENTRO + "brazier.png") }
// sarcofago fechado e aberto: caixa de pedra com a fera adormecida na tampa
for (const aberto of [false, true]) { const t = new Tela(176, 132), cx = 84, b = 124
  lavra(t, (x, y) => Math.abs(x - cx) <= 76 && y >= b - 12 && y < b, PM, S + 90, 7); lavra(t, (x, y) => Math.abs(x - cx) <= 66 && y >= b - 22 && y < b - 11, PM, S + 91, 7)
  lavra(t, (x, y) => Math.abs(x - cx) <= 56 && y >= b - 62 && y < b - 21, PE, S + 92, 9); for (const x of [-38, 0, 38]) { const f = (a, y) => Math.abs(a - cx - x) <= 13 && y >= b - 54 && y < b - 28; for (let y = b - 56; y < b - 26; y++) for (let a = cx + x - 15; a <= cx + x + 15; a++) if (f(a, y) && !(f(a - 2, y) && f(a + 2, y) && f(a, y - 2) && f(a, y + 2))) t.p(a, y, PE[y < b - 51 || a < cx + x - 11 ? 1 : 5]); for (let k = 0; k < 9; k++) for (const l of [-1, 1]) { t.p(cx + x + l * (8 - Math.abs(k - 4) * 1.2), b - 45 + k, "#6a4f92"); t.p(cx + x + l * (5 - Math.abs(k - 4)), b - 45 + k, "#a487d0") } }
  if (aberto) { for (let y = b - 82; y < b - 58; y++) for (let x = cx - 58; x <= cx + 60; x++) { const e = Math.min(x - cx + 58, cx + 60 - x, y - b + 82, b - 59 - y); t.p(x, y, e < 4 ? PM[e < 1 ? 1 : 4] : y > b - 68 ? FOGO[0] : "#0e1a26") } for (let i = 0; i < 9; i++) chama(t, cx - 44 + i * 11, b - 60, 10 + acaso(i, 1, S) * 9, FOGO, i) }
  else { lavra(t, (x, y) => Math.abs(x - cx) <= 62 && y >= b - 74 && y < b - 61, PM, S + 93, 9); for (let y = b - 92; y < b - 73; y++) { const m = 58 - (b - 74 - y) * 0.5; for (let x = cx - m; x <= cx + m + 6; x++) t.p(x, y, PM[ruido(x, y, 10, S) > 0.55 ? 4 : 3]) }
    // fera deitada, em relevo: corpo, cabeca, orelhas, cauda
    const f = (x, y) => { x -= cx; y -= b - 84; return ((x - 4) / 34) ** 2 + ((y + 5) / 11) ** 2 < 1 || ((x + 32) / 12) ** 2 + ((y + 4) / 9) ** 2 < 1 || (x < -32 && x > -40 && y < -8 && y > -20 + Math.abs(x + 36) * 2.4) || (x < -22 && x > -30 && y < -8 && y > -20 + Math.abs(x + 26) * 2.4) || (Math.abs(Math.hypot(x - 32, (y - 2) * 1.6) - 14) < 3.4 && y > -4) || (((x + 20) / 18) ** 2 + ((y - 5) / 5) ** 2 < 1) }; lavra(t, f, PE, S + 94, 4)
    for (const [x, y] of [[-37, -5], [-36, -4], [-35, -4], [-34, -5], [-30, -5], [-29, -4], [-28, -4], [-27, -5]]) t.p(cx + x, b - 84 + y, PE[0]); for (let k = 0; k < 4; k++) for (let y = -13; y < 3; y++) t.p(cx + 2 + k * 9 + y * 0.4, b - 84 + y, PE[2]) }
  rachadura(t, cx + 40, b - 58, 26, S + 95, PE); t.salva(DENTRO + (aberto ? "sarcophagus_open" : "sarcophagus") + ".png") }

// ---- cenario da batalha (1280 x 720): a mesma sala, vista de perto
{ const { abre } = await import("./tela.mjs"), t = sala(1280, 720, { alto: 236, disco: [642, 420, 380], nichos: [150, 330, 950, 1130], colunas: [60, 240, 430, 850, 1040, 1220], k: 1.5 }), poe = (n, x, y, k) => { const o = abre(DENTRO + n + ".png").ampliada(k); for (let j = -10; j <= 10; j++) for (let i = -o.w * 0.45; i <= o.w * 0.45; i++) if ((i / o.w / 0.45) ** 2 + (j / 10) ** 2 < 1) { const q = ((y + j | 0) * 1280 + (x + i | 0)) * 4; for (let c = 0; c < 3; c++) t.d[q + c] *= 0.55 } t.cola(o, Math.round(x - o.w / 2), Math.round(y - o.h + 8)) }
  poe("sarcophagus", 640, 292, 2); poe("brazier", 470, 300, 1); poe("brazier", 810, 300, 1); poe("column", 110, 470, 2); poe("column", 1180, 470, 2)
  // luz fria dos braseiros e do sarcofago, e o breu nas bordas, em degraus
  const L = [[470, 250, 250], [810, 250, 250], [640, 330, 420]], B = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]; for (let y = 0; y < 720; y++) for (let x = 0; x < 1280; x++) { const q = (y * 1280 + x) * 4, p = (B[(y & 3) * 4 + (x & 3)] + 0.5) / 16; let g = 0; for (const [a, b, r] of L) g = Math.max(g, 1 - Math.hypot(x - a, (y - b) * 1.3) / r); const e = Math.floor(Math.max(0, g) * 5 + p) / 5, d = Math.floor(Math.max(0, Math.hypot((x - 640) / 760, (y - 400) / 430) - 0.5) * 9 + p); for (let c = 0; c < 3; c++) t.d[q + c] = Math.min(255, t.d[q + c] * (0.8 + e * [0.12, 0.3, 0.4][c]) * (1 - Math.min(0.7, d * 0.1))) }
  t.salva(R + "/art/battle/crypt.png") }

if (process.argv[3]) { const { abre } = await import("./tela.mjs"), v = new Tela(1240, 700); for (let y = 0; y < 700; y++) for (let x = 0; x < 1240; x++) v.p(x, y, "#4a5048"); const c = (p, x, y) => v.cola(abre(p), x, y)
  c(DENTRO + "room.png", 0, 0); c(DENTRO + "sarcophagus.png", 332, 150); c(DENTRO + "brazier.png", 268, 170); c(DENTRO + "brazier.png", 516, 170); for (const [x, y] of [[170, 200], [590, 200], [170, 380], [590, 380]]) c(DENTRO + "column.png", x, y)
  c(FORA + "crypt_open.png", 850, 0); c(FORA + "vigil_off.png", 860, 300); c(FORA + "vigil_on.png", 930, 300); c(FORA + "aurora_grave.png", 1010, 320); c(FORA + "aurora_lamp.png", 1120, 330); c(DENTRO + "sarcophagus_open.png", 860, 450); v.salva(process.argv[3]) }
