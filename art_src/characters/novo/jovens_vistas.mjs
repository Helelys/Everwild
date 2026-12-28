// Costas, perfil, caminhada e pose sentada dos 8 jovens e do Valentim (a frente esta' em jovens.mjs).
// FOLHAS=1 node jovens_vistas.mjs <pasta> [nome...]   grava <nome>_sheet.png
// PREVIA=1 node jovens_vistas.mjs <pasta>             grava uma imagem com todos
import { Tela, W, H, K, PELE, tons, cabelo, g, caixa, faixa } from "./base.mjs"
import * as C from "./cabelos.mjs"
import { LINHO, COURO, OURO, ACO, MADEIRA, pano } from "./povo.mjs"
import { FICHAS, folha, massa } from "./vistas.mjs"
import { desenha, JOVENS, PALIDA, pts, capa, poncho } from "./jovens.mjs"

const CLARINHA = { S: "#f8d3b8", s: "#e4a98f", t: "#bf7a70", T: "#83454f", M: "#b05c60" }
const PRETO = ["", "#17141f", "#221e2e", "#2f2a3d", "#3e394e", "#5c6079"]
const CREME = tons("#d8c8ae", 0.4), AMEIXA = tons("#5a3a4e"), NOITE = tons("#3f5590"), MAR = tons("#486a80"), XADREZ = tons("#a8504a"), LILAS = tons("#8f86bd"), CAPA = tons("#5f6aa3")
const ABAFADOR = tons("#4f7f78"), VINHO = tons("#8a4058"), PONCHO = tons("#4f8580"), VIOLAO = tons("#b87a44"), FITA = tons("#d8bd72")
const linha = (t, x0, x1, y, c) => { for (let x = x0; x <= x1; x++) t.p(x, y, c) }
/** Tom que respeita a luz da esquerda mesmo com o quadro espelhado. */
const luz = (t, R, x, x0, x1) => { let u = (x - x0) / Math.max(1, x1 - x0); if (t.esp) u = 1 - u; return R[u < 0.36 ? 4 : u < 0.74 ? 3 : 2] }
/** Os cachinhos de cima (coques da Emily) e o coque do Martim. */
const BOLA = ["..KKK...\n.KddcK..\nKdccbbK.\nKccbbbK.\nKcbbaaK.\n.KbaaK..", "...KKK..\n..KccbK.\n.KccbbaK\n.KcbbbaK\n.KbbaaaK\n..KaaaK."]
const COQUINHO = "..KKKKK..\n.KccdbbK.\n.KcdcbbK.\n.KccbbaK.\n..KbbaK.."
const concha = (t, x, y, e) => g(t, x, y, e ? ".kkk.\nk554k\nk543k\nk443k\nk443k\nk432k\n.kkk." : ".kkk.\nk433k\nk432k\nk332k\nk322k\nk221k\n.kkk.", { k: K, ...pano(ABAFADOR) })
const dread = (t, L, x, z, n, l) => { for (let j = 0; j < n; j++) { t.p(x, z + j, L.K); t.p(x + 1, z + j, L[l ? (j % 3 ? "c" : "b") : j % 3 ? "b" : "a"]); t.p(x + 2, z + j, L[j % 3 ? "a" : "K"]); t.p(x + 3, z + j, L.K) } for (let i = 0; i < 4; i++) t.p(x + i, z + n - 1, L.K) }
const topete = (t, L, x, y) => { g(t, x, y - 3, "..K.KK.KK..\n.KcKcbKbaK.\nKcdcKcbbKaK\nKccbKbbaKaK\n.KbbKbaaKK.", L); caixa(t, x + 2, y + 2, 9, 1, VINHO[4]); caixa(t, x + 2, y + 3, 9, 1, VINHO[2]) }
/** Bojo do violao: dois circulos com contorno. */
const bojo = (t, partes) => { const dentro = (x, y) => partes.some(([a, b, r]) => (x - a) ** 2 + (y - b) ** 2 <= r * r)
  for (let y = 38; y < 66; y++) for (let x = 12; x < 52; x++) if (dentro(x, y)) { const b = !dentro(x - 1, y) || !dentro(x + 1, y) || !dentro(x, y - 1) || !dentro(x, y + 1); t.p(x, y, b ? K : VIOLAO[x + (y - 50) * 0.4 < 25 ? 5 : x + (y - 50) * 0.4 < 31 ? 4 : 3]) } }

Object.assign(FICHAS, {
  sandy: { P: PALIDA, L: cabelo("#12162c", "#1b2547", "#28396a", "#3b558f", "#6583ba"), olho: "#5d7fb0", cilios: 1, boca: "#6b2b4c", y: 10, o: 35, c: 55, w: 7, larg: 4, J: PRETO, M: PRETO, pe: [69, PRETO], punho: ACO, roupa: "cardiga", V: tons("#4a4358"), gola: PRETO, barra: PRETO, fimA: 53, S: tons("#7a3550"), fimS: 65, wS: 10, cinto: [PRETO, ACO], cab: "solto", fimC: 34 },
  emily: { P: CLARINHA, L: cabelo("#74355f", "#ad5a87", "#d983a8", "#eda9c0", "#fbd2da"), olho: "#5a8fb0", cilios: 1, boca: "#c05f74", y: 11, o: 36, c: 56, w: 7, larg: 4, J: LILAS, M: tons("#4c4a63"), pe: [69, LINHO], punho: LINHO, roupa: "tunica", S: LILAS, barra: OURO, fimS: 66, wS: 9, cinto: [COURO, OURO], cab: "solto", fimC: 27,
    nasCostas(t) { capa(t, t.senta ? 64 : 69); for (let j = 35; j < 39; j++) faixa(t, j, 23, 40, CAPA, j) },
    cabecaCostas(t, y) { g(t, 19, y - 2, BOLA[0], this.L); g(t, 37, y - 2, BOLA[1], this.L) },
    ladoAtras(t, y, a) { const fim = t.senta ? 60 : 69, v = t.senta ? 0.12 : 0.2; for (let j = 36; j <= fim; j++) { const x0 = a - 2 - Math.round((j - 36) * v), x1 = a + 6; for (let x = x0; x <= x1; x++) t.p(x, j, j === fim ? OURO[t.esp ? 3 : 4] : luz(t, CAPA, x + (j % 11 < 5 ? 0 : 1), x0, x1)) } },
    ladoCorpo(t, y, a, b) { for (let j = 35; j < 40; j++) for (let x = a - 1; x <= b - (j > 37 ? j - 37 : 0); x++) t.p(x, j, luz(t, CAPA, x, a - 1, b)); caixa(t, b - 1, 37, 2, 2, OURO[5]) },
    ladoCabeca(t, y) { g(t, 23, y - 3, BOLA[t.esp ? 1 : 0], this.L) } },
  jheny: { P: { S: "#c98a62", s: "#a96748", t: "#814343", T: "#532a37", M: "#8a3b42" }, L: cabelo("#1f1420", "#3a2229", "#573236", "#7a4a42", "#a26c55"), olho: "#6d4a34", cilios: 1, boca: "#a0404a", y: 7, o: 32, c: 54, w: 6, larg: 4, J: AMEIXA, M: tons("#a5563f"), grossa: 1, pe: [80, AMEIXA], roupa: "jaleco", V: CREME, gola: CREME, fimA: 60, cab: "solto", fimC: 36,
    ladoCabeca(t, y) { t.p(31, y + 19, OURO[5]); t.p(31, y + 20, OURO[4]) } },
  jheny_desfile: { P: { S: "#c98a62", s: "#a96748", t: "#814343", T: "#532a37", M: "#8a3b42" }, L: cabelo("#1f1420", "#3a2229", "#573236", "#7a4a42", "#a26c55"), olho: "#6d4a34", cilios: 1, boca: "#a0404a", y: 7, o: 32, c: 54, w: 6, larg: 4, J: NOITE, M: [0, "#532a37", "#814343", "#a96748", "#c98a62", "#c98a62"], perna0: 60, pe: [80, OURO], manga: 7, roupa: "tunica", S: NOITE, barra: OURO, fimS: 78, wS: 11, cinto: [OURO, 0], cab: "solto", fimC: 36,
    ladoCabeca(t, y) { t.p(31, y + 19, OURO[5]); t.p(31, y + 20, OURO[4]) } },
  alana: { P: CLARINHA, L: cabelo("#5c2422", "#94402a", "#c26234", "#de8748", "#f3b375"), olho: "#5d8f62", cilios: 1, y: 11, o: 35, c: 57, w: 8, J: tons("#c79a4c"), M: tons("#5f7f86"), pe: [78, tons("#a8584a")], n: 23, roupa: "jaleco", V: tons("#5f7f86"), fimA: 64, cab: "solto", fimC: 24,
    nasCostas(t) { pts(t, [[26, 57], [27, 57], [27, 58]], "#5f9fa0"); pts(t, [[37, 50], [38, 50]], "#b8584f") },
    cabecaCostas(t, y) { for (let i = 0; i < 23; i++) { const u = (i - 11) / 11.5, z = y + 10 - Math.round(Math.sqrt(1 - u * u) * 10); t.p(21 + i, z, ABAFADOR[i < 12 ? 5 : 3]); t.p(21 + i, z + 1, ABAFADOR[i < 12 ? 4 : 2]) } for (const [x, k] of [[21, 5], [42, 3]]) caixa(t, x, y + 9, 2, 3, ABAFADOR[k]); concha(t, 19, y + 11, 1); concha(t, 40, y + 11, 0) },
    ladoCabeca(t, y) { for (let j = 0; j < 12; j++) { t.p(30, y + j, ABAFADOR[t.esp ? 3 : 5]); t.p(31, y + j, ABAFADOR[t.esp ? 4 : 3]) } g(t, 27, y + 11, ".kkkkk.\nk54443k\nk54433k\nk44433k\nk44332k\nk43322k\n.kkkkk.", { k: K, ...pano(ABAFADOR) }); pts(t, [[35, y + 17], [36, y + 18], [37, y + 17]], "#cf8464") } },
  martim: { P: PELE.clara, L: cabelo("#3f2a28", "#6d4a35", "#96693f", "#bd8f52", "#dfbb7c"), olho: "#4d8290", y: 8, o: 33, c: 56, w: 8, J: MAR, M: tons("#7a6a58"), pe: [71, tons("#4c5264")], manga: 15, roupa: "sueter", cab: "preso",
    nasCostas(t) { for (const j of [39, 40]) for (let x = 24; x < 40; x++) t.p(x, j, (x + j) % 3 ? LINHO[x < 32 ? 4 : 3] : MAR[2]); caixa(t, 24, 56, 16, 1, MAR[1]) },
    cabecaCostas(t, y) { faixa(t, y + 23, 27, 36, MAR, 2); faixa(t, y + 24, 27, 36, MAR, 3); g(t, 27, y - 3, COQUINHO, this.L) },
    ladoCorpo(t, y, a, b) { for (const j of [39, 40]) for (let x = a; x <= b; x++) t.p(x, j, (x + j) % 3 ? LINHO[3] : MAR[2]); linha(t, a, b, 56, MAR[1]) },
    ladoCabeca(t, y) { for (const j of [23, 24, 25]) for (let x = 27; x < 36; x++) t.p(x, y + j, luz(t, MAR, x, 27, 35)); g(t, 22, y - 3, COQUINHO, this.L); pts(t, [[33, y + 20], [34, y + 20], [35, y + 21], [36, y + 21], [37, y + 21], [33, y + 19], [35, y + 20], [36, y + 20], [34, y + 21]], "#b98058") } },
  caique: { P: PELE.bronze, L: cabelo("#1d1520", "#33222a", "#4e3233", "#704a3e", "#946651"), olho: "#5e4030", boca: "#7a3b3f", y: 9, o: 34, c: 56, w: 9, larg: 6, grossa: 1, J: XADREZ, M: tons("#54698c"), pe: [71, COURO], manga: 12, roupa: "jaleco", V: LINHO, fimA: 59, cab: "curto", lencoP: tons("#c39a4a"),
    nasCostas(t) { for (const j of [38, 43, 48, 53]) for (let x = 14; x < 50; x++) if (t.tem(x, j) && (j < 46 || x > 22 && x < 41)) t.p(x, j, XADREZ[x < 32 ? 2 : 1]); for (const x of [26, 37]) for (let j = 35; j < 59; j++) if (j % 5) t.p(x, j, XADREZ[2]) },
    ladoCorpo(t, y, a, b) { for (const j of [38, 43, 48, 53]) linha(t, a, b - 2, j, XADREZ[2]) },
    ladoCabeca(t, y) { pts(t, [[36, y + 19], [37, y + 19]], "#f4ece4") } },
  davi: { P: PELE.rosada, L: cabelo("#5f3b2c", "#8f6338", "#b98a4a", "#d8b26a", "#efd79c"), olho: "#6a7f58", y: 10, o: 35, c: 56, w: 7, J: tons("#6d8a68"), M: tons("#5f5a70"), pe: [79, COURO], manga: 14, roupa: "avental", A: tons("#cbb79a", 0.4), fimA: 70, cab: "crespo", oculos: "#6b4a3c", itemE: 1,
    ladoCorpo(t) { if (!t.senta) pts(t, [[35, 62], [36, 62], [36, 63]], "#f8f4f0") } },
  ravi: { P: PELE.escura, L: cabelo("#150f1c", "#2a1c26", "#44302f", "#68483c", "#8f6a4e"), olho: "#7a5a34", y: 9, o: 34, c: 57, w: 7, J: LINHO, M: tons("#6b5a4c"), pe: [73, COURO], manga: 14, roupa: "tunica", cab: "preso",
    nasCostas(t) { poncho(t); const n = 26; for (let k = 0; k < n; k++) { const x = 23 - Math.round(k * 0.36), z = 42 - k; caixa(t, x - 1, z, 5, 1, K); caixa(t, x, z, 3, 1, MADEIRA[2]); t.p(x, z, MADEIRA[4]); if (k % 4 === 0) t.p(x + 1, z, OURO[4]) }
      bojo(t, [[27, 46, 6], [30, 56, 8]]); g(t, 26, 47, ".kkk.\nk111k\nk111k\nk111k\n.kkk.", { k: OURO[3], 1: "#33222a" }); caixa(t, 28, 57, 7, 2, MADEIRA[1]); g(t, 10, 11, "..kkk.\n.k44ko\nok443k\n.k43ko\nok433k\n..kkkk", { k: K, o: ACO[5], ...pano(COURO) }) },
    cabecaCostas(t, y) { const L = this.L; for (const [x, z, n, l] of [[21, 10, 17, 1], [38, 10, 17, 0], [24, 13, 17, 1], [35, 13, 16, 0], [27, 14, 18, 1], [31, 14, 17, 0]]) dread(t, L, x, y + z, n, l); topete(t, L, 25, y); pts(t, [[25, y + 26], [36, y + 24]], OURO[5]) },
    ladoAtras(t, y, a) { for (let k = 0; k < 28; k++) { const x = a - 5 - Math.round(k * 0.22), z = 44 - k; caixa(t, x - 1, z, 4, 1, K); caixa(t, x, z, 2, 1, MADEIRA[t.esp ? 3 : 2]); if (k % 4 === 0) t.p(x, z, OURO[4]) } caixa(t, a - 13, 12, 5, 6, K); caixa(t, a - 12, 13, 3, 4, COURO[4]) },
    ladoCorpo(t, y, a) { for (let j = 42; j < 65; j++) { const cint = j > 48 && j < 53 ? 1 : 0, pt = j === 42 || j === 64 ? 1 : 0, x0 = a - 8 + cint + pt; for (let x = x0; x <= a; x++) t.p(x, j, x === x0 || j === 42 || j === 64 ? K : VIOLAO[x < a - 4 ? (t.esp ? 3 : 5) : 3]) } },
    ladoFim(t, y, a, b) { const L = this.L; for (let j = 34; j < 53; j++) { const v = Math.max(0, j - 44), x0 = a - Math.min(3, 1 + Math.round((j - 34) * 0.4)) + Math.round(v * 0.5), x1 = b + Math.min(4, Math.round((j - 34) * 0.5)) - Math.round(v * 0.7), R = j === 41 || j === 42 ? VINHO : j === 44 ? OURO : PONCHO; for (let x = x0; x <= x1; x++) t.p(x, j, luz(t, R, x + (j % 9 < 4 ? 0 : 1), x0, x1)); t.p(x0, j, R[2]); t.p(x1, j, R[2]) }
      for (const [x, z, n, l] of [[21, 9, 18, 0], [28, 13, 15, 0], [24, 11, 18, 1]]) dread(t, L, x, y + z, n, t.esp ? 1 - l : l); topete(t, L, 20, y); pts(t, [[25, y + 25]], OURO[5]) } },
  valentim: { P: { S: "#b57a56", s: "#965a42", t: "#713c3c", T: "#482531", M: "#6a3237" }, L: cabelo("#272230", "#454052", "#676473", "#908f99", "#c1c1c4"), olho: "#5b4030", y: 8, o: 33, c: 56, w: 8, J: LINHO, colete: tons("#4f5f7c"), punho: tons("#4f5f7c"), M: tons("#4a4659"), pe: [79, COURO], roupa: "colete", cab: "curto",
    cabecaCostas(t, y) { for (let i = 0; i < 12; i++) { const z = 32 + (i === 0 || i === 11 ? 1 : 0); t.p(26 + i, z, FITA[i < 6 ? 5 : 4]); t.p(26 + i, z + 1, i % 4 === 2 ? K : FITA[i < 6 ? 4 : 3]) } },
    ladoCabeca(t, y) { pts(t, [[36, y + 17], [37, y + 17], [38, y + 17], [35, y + 18]], this.L.b); pts(t, [[36, y + 21], [37, y + 21], [36, y + 22]], this.L.c); for (let j = 0; j < 19; j++) { t.p(35, 34 + j, FITA[t.esp ? 3 : 5]); t.p(36, 34 + j, j % 4 === 2 ? K : FITA[t.esp ? 4 : 3]) } } },
})
const [saida, ...so] = process.argv.slice(2)
if (saida && process.argv[1].endsWith("jovens_vistas.mjs")) { const ns = so.length ? so : Object.keys(JOVENS)
  const fs = ns.map((n) => { const f = folha(n, desenha); if (process.env.FOLHAS) f.salva(`${saida}/${n}_sheet.png`); return f })
  if (process.env.PREVIA) { const col = [[0, 0], [0, 1], [0, 2], [0, 3], [3, 1], [6, 2], [4, 3], [0, 4], [2, 4], [3, 4]], v = new Tela(W * col.length, H * ns.length); for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#ece7da")
    fs.forEach((f, j) => col.forEach(([c, l], i) => { for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = (((l * H + y) * f.w) + c * W + x) * 4; if (f.d[k + 3]) v.p(i * W + x, j * H + y, "#" + [0, 1, 2].map((q) => f.d[k + q].toString(16).padStart(2, "0")).join("")) } })); v.ampliada(+(process.env.ZOOM || 3)).salva(`${saida}/_previa.png`) } }
