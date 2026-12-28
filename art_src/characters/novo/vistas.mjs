// Costas e perfil dos moradores, a partir de uma ficha por pessoa. O perfil e' desenhado
// olhando para a direita; `esp` espelha a forma e a luz continua vindo da esquerda.
import { Tela, Quadro, W, H, SOLA, K, PELE, tons, cabelo, g, caixa, perna, sapato, tronco, bracos, saia, casaco, pescoco, nuca } from "./base.mjs"
import * as C from "./cabelos.mjs"
import { LINHO, pano, cinto, dedos, item, vara, garfo, ITENS } from "./povo.mjs"

const COURO = tons("#8a5a3e"), BOTA = tons("#5b5668"), OURO = tons("#cf9f4c"), ACO = tons("#93a0ae", 0.5)
const cor = { lauro: cabelo("#454a5e", "#6b7186", "#949bab", "#b8bec8", "#dadddd") }
const pernaNua = (P) => [0, P.T, P.t, P.s, P.S, P.S]
// w meia largura; y topo da cabeca; o ombro; c cintura; pe [linha do cano, cor]; manga em linhas
export const FICHAS = {
  anselmo: { P: PELE.clara, L: cabelo("#4d5266", "#8c93a4", "#bcc1c8", "#dfe0de", "#f8f6f0"), olho: "#49708f", y: 9, o: 34, c: 55, w: 8, J: tons("#5d7f9c"), M: tons("#8d7355"), pe: [71, tons("#4c5264")], manga: 11, roupa: "macacao", cab: "gorro", pano: tons("#a8433f"), barba: "longa", vara: 1 },
  lauro: { P: PELE.clara, L: cor.lauro, olho: "#4a6a86", y: 9, o: 34, c: 55, w: 8, J: LINHO, M: tons("#6d5648"), pe: [79, BOTA], manga: 13, roupa: "avental", A: tons("#4c7a55"), fimA: 70, cab: "curto", barba: "bigode", oculos: OURO[4] },
  bras: { P: PELE.bronze, L: cabelo("#3d1a24", "#66302c", "#944530", "#b85f37", "#d58449"), olho: "#3f3a4c", y: 10, o: 33, c: 56, w: 10, larg: 6, grossa: 1, abre: 1, J: tons("#8b8a92"), M: tons("#5a5164"), pe: [72, BOTA], manga: 9, roupa: "avental", A: tons("#7e5340"), fimA: 73, cab: "curto", barba: "cheia" },
  clara: { P: PELE.rosada, L: cabelo("#4d2140", "#7d3557", "#a94f70", "#cc7089", "#e59aa4"), olho: "#5b8a72", cilios: 1, y: 10, o: 35, c: 57, w: 7, larg: 4, J: LINHO, M: tons("#5b6885"), pe: [79, LINHO], roupa: "jaleco", V: tons("#c4625f"), fimA: 71, cab: "solto", fimC: 28 },
  lena: { P: PELE.rosada, L: cabelo("#5a2826", "#8f452d", "#bd6a38", "#db9050", "#efb878"), olho: "#64855a", cilios: 1, y: 10, o: 35, c: 57, w: 7, larg: 4, J: tons("#7b9a62"), M: tons("#94584a"), pe: [74, COURO], manga: 10, roupa: "macacao", cab: "trancas" },
  dalva: { P: PELE.bronze, L: cabelo("#2c1826", "#4a2632", "#6d3a3c", "#8d5147", "#ab6e58"), olho: "#6a4a38", cilios: 1, y: 9, o: 34, c: 55, w: 8, J: tons("#8199b4"), M: tons("#5a7f5c"), pe: [73, COURO], manga: 9, roupa: "macacao", cinto: [COURO, OURO], cab: "lenco", pano: tons("#b0483f") },
  rosa: { P: PELE.rosada, L: cabelo("#5f3b2c", "#94683a", "#bf9450", "#dbb972", "#f0dca4"), olho: "#5f86a8", y: 10, o: 35, c: 54, w: 8, J: tons("#b8687c"), pe: [80, COURO], manga: 10, roupa: "vestido", S: tons("#6f87ae"), barra: tons("#4f638c"), fimS: 74, wS: 12, A: LINHO, fimA: 70, cab: "coque", M: pernaNua(PELE.rosada), boca: "#a8424e" },
  tito: { P: PELE.escura, L: cabelo("#1b1423", "#2f2029", "#4b3133", "#69463f", "#8a6352"), olho: "#5b3f34", y: 8, o: 33, c: 54, w: 7, J: tons("#c98148"), M: tons("#4f7563"), pe: [78, COURO], manga: 10, roupa: "camisa", cinto: [COURO, OURO], cab: "crespo", lencoP: tons("#4f8f8c") },
  iara: { P: PELE.rosada, L: cabelo("#4f3d58", "#81718f", "#aba0b4", "#cec5cf", "#ece6e8"), olho: "#6f5fa0", y: 10, o: 35, c: 56, w: 7, larg: 4, J: tons("#5f4788"), M: tons("#8d6db0"), pe: [79, COURO], punho: OURO, roupa: "casacao", V: tons("#8d6db0"), fimA: 78, cab: "coqueAlto", oculos: OURO[4], boca: "#a0454f" },
  lia: { P: PELE.bronze, L: cabelo("#3d1a26", "#6d2f30", "#984a38", "#b96a48", "#d6915f"), olho: "#5a3b30", cilios: 1, y: 26, o: 50, c: 66, w: 6, larg: 4, n: 15, abre: -1, J: LINHO, M: tons("#cb8448"), pe: [79, tons("#a8483f")], manga: 6, roupa: "macacao", cab: "chuquinhas" },
  joca: { P: PELE.rosada, L: cabelo("#5a6076", "#8c92a2", "#b9bec6", "#dcdedd", "#f6f4ef"), olho: "#5a7088", y: 15, o: 40, c: 60, w: 8, n: 20, J: tons("#61789f"), M: tons("#6d5648"), pe: [79, BOTA], roupa: "cardiga", V: LINHO, barra: tons("#4c5f82"), cab: "calvo", barba: "bigode" },
  nilo: { P: PELE.clara, L: cabelo("#231825", "#3a2630", "#59393b", "#784f49", "#976c5c"), olho: "#4e3a42", y: 9, o: 33, c: 55, w: 9, barriga: 1, grossa: 1, J: LINHO, M: tons("#544c62"), pe: [79, BOTA], manga: 14, roupa: "avental", colete: tons("#83404f"), A: tons("#c9bb9f", 0.4), fimA: 72, cab: "curto", barba: "bigode" },
  tiao: { P: PELE.bronze, L: cabelo("#454a5c", "#6e7484", "#979ca8", "#bcbfc4", "#dcdcd8"), olho: "#4a4250", y: 9, o: 34, c: 55, w: 9, grossa: 1, J: tons("#6f9159"), listra: 1, M: tons("#5a7096"), pe: [69, COURO], manga: 14, roupa: "macacao", cab: "chapeu", chapeu: [tons("#cdaa66"), "#b8534c", "#8c3a40", "#5f2836"], barba: "cheia", garfo: 1 },
  mascate: { P: PELE.escura, L: cabelo("#1b1423", "#2f2029", "#48303a", "#654650", "#866470"), olho: "#5b3f34", cilios: 1, y: 10, o: 35, c: 56, w: 7, J: tons("#cc9f52"), M: tons("#80405a"), pe: [75, COURO], punho: tons("#80405a"), roupa: "tunica", S: tons("#cc9f52"), barra: tons("#80405a"), fimS: 66, wS: 9, cinto: [tons("#80405a"), OURO], cab: "chapeuSolto", fimC: 28, chapeu: [tons("#a5604a"), OURO[4], OURO[3], OURO[2]], mochila: 1, boca: "#7c3a40" },
  aurora: { P: PELE.rosada, L: cabelo("#23463f", "#38664d", "#568a59", "#7fae70", "#b2d197"), olho: "#4f9484", cilios: 1, y: 9, o: 34, c: 54, w: 7, larg: 4, J: tons("#dadfe6", 0.5), M: LINHO, pe: [81, LINHO], roupa: "tunica", longo: 1, S: tons("#a5b4d6", 0.45), barra: tons("#dadfe6", 0.5), fimS: 81, wS: 12, cinto: [OURO, 0], cab: "solto", fimC: 44, coroa: 1 },
}
const NUCA = `
  .......KKKKKKKKK.......
  .....KKccccccbbbKK.....
  ....KccddcccbbbbbbK....
  ...KccdddcccbbbbbbaK...
  ..KccdddcccbbbbbbbbaK..
  ..KcdddccccbbbbbbbaaK..
  ..KcddccccbbcbbbbbaaK..
  ..KcddccccbbccbbbbaaK..
  ..KcdcccccbbcbbbbbaaK..
  ..KccccccbbbbbbbabaaK..
  ..KccccccbbbbbbbabaaK..
  ..KcccccbbbbbbbbabaaK..
  ..KccccbbbbcbbbbabaaK..
  ..KccccbbbbcbbbbabaaK..
  ..KccccbbbbcbbbabbaaK..
  .SkcccbbbbbcbbbabaakS..
  .SSkccbbbbbbbbbabakst..
  ..skKcbbcbbbbbabaKkt...
  ....KcbbbcbbbabaaK.....
  ....KbcbbbbabbabaK.....
  .....KbabbabbabaK......
  ......KKaKKaKKKK.......`
const linha = (t, x0, x1, y, c) => { for (let x = x0; x <= x1; x++) t.p(x, y, c) }
/** Pinta uma silhueta ("h") como cabelo: brilho em cima a esquerda, sombra a direita,
 *  mechas em diagonal e contorno so' do lado de fora. */
export function massa(t, x, y, txt, L, o = {}) {
  const ls = txt.replace(/^\n+|\s+$/g, "").split("\n").map((l) => l.replace(/^ {2}/, "")), ha = (i, j) => ls[j]?.[i] === "h", fora = []
  let a = 99, b = 0; ls.forEach((l) => { const i = l.indexOf("h"); if (i >= 0) { a = Math.min(a, i); b = Math.max(b, l.lastIndexOf("h")) } })
  for (let j = 0; j < ls.length; j++) for (let i = a; i <= b; i++) if (ha(i, j) && [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([u, v]) => !ha(i + u, j + v) && !t.tem(x + i + u, y + j + v))) fora.push(i + "," + j)
  for (let j = 0; j < ls.length; j++) for (let i = a; i <= b; i++) { if (!ha(i, j)) continue
    const u = (i - a) / (b - a), v = (j + (o.desce || 0)), s = t.esp ? 1 - u : u, dobra = ((i * (t.esp ? -1 : 1) + Math.floor(v * 0.6) + 60) % 7)
    let k = s < 0.2 ? "c" : s < 0.45 ? (v > 1 && v < 7 ? "d" : "c") : s < 0.8 ? "b" : "a"
    if (k === "c" && v > 8 && dobra === 0) k = "b"; else if (k === "b" && dobra === 0) k = v < 9 ? "c" : "a"
    if (!ha(i, j + 1) && t.tem(x + i, y + j + 1)) k = "a"
    t.p(x + i, y + j, fora.includes(i + "," + j) && !o.semLinha ? L.K : L[k]) }
}
const FLOR = (t, x, y, i, L) => { t.p(x, y, i % 2 ? "#e8b0ba" : "#f4efe6"); t.p(x + 1, y, i % 2 ? "#c4708a" : "#ddc284"); t.p(x, y + 1, L.a); t.p(x + 1, y + 1, L.a) }
const chapeu = (t, y, f) => { const e = t.esp; t.esp = false; g(t, 17, y, C.CHAPEU, { ...pano(f.chapeu[0]), A: f.chapeu[1], B: f.chapeu[2], C: f.chapeu[3] }, 31); t.esp = e }

// ---------------------------------------------------------------- costas
export function costas(nome, pose) {
  const f = nome.P ? nome : FICHAS[nome], t = new Quadro({ ...pose, costas: true }), { P, L, w, o, c, y } = f, op = { grossa: f.grossa, abre: f.abre }, larg = f.larg || 5, n = f.n ?? 22
  const mao = (e) => [e ? 32 - w - larg + 1 : 32 + w + larg - 1, o + n + 1 + (e ? t.br[0] : t.br[1])]
  const leva = !t.colo && ITENS[nome], ladoItem = ["bras", "iara", "aurora"].includes(nome) || f.itemE ? 0 : 1
  if (!t.colo && f.vara) { t.esp = true; vara(t); t.esp = false }
  if (!t.colo && f.garfo) { t.esp = true; garfo(t); t.esp = false }
  if (leva) { t.esp = nome === "lia" || nome === "dalva"; const m = mao(ladoItem); ITENS[nome](t, t.esp ? [W - 1 - m[0], m[1]] : m, P); t.esp = false }
  if (f.roupa !== "casacao" && !f.longo) perna(t, f.perna0 ?? (f.roupa === "vestido" ? 70 : c + 1), f.M, { ...op, liso: 1, abre: f.abre })
  sapato(t, f.pe[0], f.pe[1], op); if (f.dobra) barraDobrada(t, f.M)
  tronco(t, o, c, w, f.J, { acintura: larg === 4 && nome !== "lia" ? 1 : 0 })
  const colo = t.colo; t.colo = false
  bracos(t, o, w, f.J, P, { larg: f.larg, manga: f.manga, n: colo ? n - 3 : f.n, punho: f.punho, fixo: f.vara || f.garfo ? "d" : undefined }); t.colo = colo
  if (f.listra) for (const j of [38, 42, 46]) linha(t, 17, 46, j, f.J[2])
  if (f.colete) { for (let j = 34; j < 54; j++) for (let x = 24; x < 40; x++) t.p(x, j, f.colete[x < 29 ? 4 : x < 35 ? 3 : 2]); linha(t, 27, 36, 46, f.colete[1]) }
  const M = f.B || f.M, A = f.A
  if (f.roupa === "macacao") { const h = nome === "lia" ? 59 : 47, x0 = 33 - w, x1 = 30 + w
    for (let j = h; j <= c; j++) for (let x = x0; x <= x1; x++) { const u = (x - x0) / (x1 - x0); t.p(x, j, M[j === h ? (u < 0.5 ? 5 : 3) : u < 0.36 ? 4 : u < 0.72 ? 3 : 2]) }
    for (let j = o + 1; j < h; j++) { const u = (j - o) / (h - o), a = Math.round(x0 + 1 + (30 - x0 - 1) * u); caixa(t, a, j, 2, 1, M[4]); caixa(t, 62 - a, j, 2, 1, M[2]) }
    linha(t, 31, 32, h, OURO[4]); if (!f.cinto) { caixa(t, x0 + 2, c - 2, 4, 1, M[1]); caixa(t, x1 - 5, c - 2, 4, 1, M[1]) } }
  if (f.S) { saia(t, c - 1, f.fimS, w, f.wS, f.S, { pregas: 5, barra: f.barra, barraN: 2 })
    if (nome === "rosa" && !t.senta) for (const [a, b] of [[23, 62], [28, 66], [25, 70], [33, 68], [37, 62], [41, 69], [38, 71]]) t.p(a, b, "#e8d6d8")
    if (nome === "aurora" && !t.senta) for (const [a, b] of [[24, 68], [28, 73], [35, 65], [39, 74], [32, 77], [22, 76]]) t.p(a, b, "#eef2f6") }
  if (f.roupa === "avental") { // so' as beiradas e o laco aparecem
    const fim = t.senta ? 66 : f.fimA; for (let j = c; j <= fim; j++) { caixa(t, 32 - w, j, 2, 1, A[4]); caixa(t, 30 + w, j, 2, 1, A[2]) }
    if (!f.colete) for (let j = o + 1; j < c; j++) { const a = Math.round(33 - w + (2 * w - 4) * (j - o) / (c - o)); caixa(t, a, j, 2, 1, A[3]); caixa(t, 62 - a, j, 2, 1, A[a > 30 ? 3 : 2]) } }
  if (A && f.roupa !== "camisa") { cinto(t, c - 1, w, A); g(t, 27, c - 3, ".44...32..\n4334.3223.\n.443.332..\n..3444....\n..43.32...\n..4...2...\n..3...2...", pano(A)) }
  if (f.roupa === "jaleco") { casaco(t, o, f.fimA, w, 0, f.J, { abreEm: 53, abre: 0.09, fenda: 0 }); for (let j = o; j < (t.senta ? 66 : f.fimA); j++) { t.p(31, j, f.J[3]); t.p(32, j, f.J[j > 58 ? 2 : 3]) } linha(t, 27, 36, 53, f.J[2]); linha(t, 27, 36, 54, f.J[1]) }
  if (f.roupa === "casacao") { casaco(t, o, f.fimA, w, 0, f.J, { abreEm: 54, abre: 0.17, barra: OURO, fenda: 0 }); for (let j = o; j < (t.senta ? 66 : f.fimA - 1); j++) { t.p(31, j, f.J[3]); t.p(32, j, f.J[j > 60 ? 2 : 3]) } linha(t, 27, 36, 40, OURO[4]) }
  if (f.roupa === "cardiga") { linha(t, 32 - w, 31 + w, c, f.barra[3]); linha(t, 32 - w, 31 + w, c - 1, f.J[1]); linha(t, 26, 37, 43, f.J[2]) }
  if (f.cinto) cinto(t, c - 1, f.wS ? w : w, f.cinto[0])
  f.nasCostas?.(t, y)
  pescoco(t, y + 21, P)
  if (f.mochila) mochila(t)
  // cabeca
  const pal = { ...P, ...L, k: L.K }
  if (f.cab === "crespo") { g(t, 21, y + 1, NUCA, pal, 23); g(t, 21, y, C.CRESPO.replace(/S|s/g, "b"), { ...P, ...L }, 23) }
  else if (f.cab === "calvo") { g(t, 21, y + 3, C.CALVO.replace(/ScbbS|Sccs|cbb(?=ssab)|cc(?=SSSS)/g, (m) => "S".repeat(m.length)), { ...P, ...L, w: "#fbe3cd" }, 23); g(t, 21, y + 12, NUCA.split("\n").slice(12).join("\n"), pal, 23) }
  else g(t, 21, y + 1, NUCA, pal, 23)
  if (f.cab === "gorro") { g(t, 21, y, C.GORRO, pano(f.pano), 23) }
  if (f.cab === "lenco") { g(t, 21, y + 1, C.LENCO, pano(f.pano), 23); for (const [i, j] of [[7, 4], [12, 3], [9, 6], [15, 5]]) t.p(21 + i, y + j, "#efd9c8"); g(t, 28, y + 9, "4432\n3321\n.43.\n.32.", pano(f.pano)); g(t, 27, y + 17, ".KKKKKK.\nKccbbbaK\nKcdcbbaK\nKccbbaaK\nKcbbbaaK\n.KKKKKK.", L) }
  if (f.cab === "coque") g(t, 21, y - 2, C.COQUE, L, 23)
  if (f.cab === "bun") { g(t, 21, y - 4, C.COQUE, L, 23); g(t, 28, y + 1, "45444332", OURO) }
  if (f.cab === "spiky") g(t, 21, y, f.topo.split("\n").slice(0, 13).join("\n"), { ...P, ...L }, 23)
  if (f.cab === "coqueAlto") { g(t, 23, y - 5, "..kr.................\n...44................\n.....34..............", { k: K, r: "#c4655a", ...pano(OURO) }); g(t, 21, y - 4, C.COQUE, L, 23); g(t, 28, y + 2, "44443322", pano(OURO)) }
  if (f.fimC) comprido(t, y, L, f.fimC, nome === "aurora" ? 10 : 9)
  if (f.cab === "ponytail") { massa(t, 21, y + 9, RABO_COSTAS, L); g(t, 29, y + 8, "45432\n.332.", OURO) }
  if (f.cab === "trancas") { nuca(t, y, L); for (let j = 1; j < 16; j++) t.p(31, y + j, L.a); for (const [x, l] of [[22, 0], [37, 1]]) { for (let k = 0; k < 6; k++) g(t, x, y + 14 + k * 3, l ? ".bbbaK\nbbbaaK\n.baaKK" : "Kdccb.\nKccbba\nKKbba.", L); g(t, x + 1, y + 32, l ? ".433.\n.332.\n.KbaK\n..KK." : ".554.\n.443.\n.KcbK\n..KK.", { ...L, ...pano(tons("#5f9490")) }) } }
  if (f.cab === "chuquinhas") { for (let j = 1; j < 18; j++) t.p(31, y + j, L.a); const lac = { ...L, L: "#7fb0a8", l: "#4f8080" }; g(t, 16, y + 8, C.CHUQUINHA_E, lac); g(t, 40, y + 8, C.CHUQUINHA_D, lac) }
  if (f.coroa) for (let i = 0; i < 9; i++) FLOR(t, 23 + i * 2, y + 7 - (i > 0 && i < 8 ? 1 : 0) - (i > 2 && i < 6 ? 1 : 0), i, L)
  if (f.chapeu) chapeu(t, y, f)
  if (f.lencoP) { caixa(t, 27, y + 22, 10, 1, f.lencoP[4]); caixa(t, 27, y + 23, 10, 1, f.lencoP[2]) }
  f.cabecaCostas?.(t, y)
  if (!t.colo && f.vara) dedos(t, [W - 1 - 16, 56], P); if (!t.colo && f.garfo) dedos(t, [W - 1 - 15, 56], P)
  return t.plano()
}
/** Cabelo solto visto de tras: uma massa ate' `fim`, com mechas e pontas. */
function comprido(t, y, L, fim, m) {
  for (let j = 9; j <= fim; j++) { const q = fim - j, s = j > 16 ? Math.round(Math.sin(j * 0.34) * 0.6) : 0, x0 = 32 - m + s, x1 = 31 + m + s - 1
    for (let x = x0; x <= x1; x++) { const u = (x - x0) / (x1 - x0), v = (x + Math.floor(j * 0.4)) % 5; if (q < 3 && (x + (q === 0 ? 1 : 0)) % 5 < 3 - q) continue
      t.p(x, y + j, x === x0 || x === x1 || q === 0 ? L.K : u < 0.3 ? L[v === 0 ? "b" : j < 20 && v < 3 ? "d" : "c"] : u < 0.66 ? L[v === 0 ? "a" : v === 1 ? "c" : "b"] : L[v < 2 ? "b" : "a"]) } }
}
/** Barra da calca virada, por cima da bota (frente e costas). */
export function barraDobrada(t, M) { t.chao(() => { for (const [x, l] of [[24, 0], [33, 1]]) for (let i = 0; i < 8; i++) for (let j = 0; j < 3; j++) t.p(x + i, 72 + j - t.pe[l], j === 2 ? M[1] : M[i < 3 ? 5 - l : i < 6 ? 4 - l : 2]) }) }
const RABO_COSTAS = `
  .......hhhh
  ......hhhhhh
  ......hhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhhh
  .....hhhhhhh
  ......hhhhhh
  ......hhhhhh
  ......hhhhh
  .......hhhh
  .......hhh
  ........hh`, RABO_LADO = `
  ....hhh
  ..hhhhhh
  .hhhhhhh
  .hhhhhhh
  hhhhhhh
  hhhhhhh
  hhhhhh
  hhhhhh
  hhhhhh
  hhhhhh
  hhhhhh
  .hhhhh
  .hhhhh
  .hhhh
  ..hhh
  ..hh`
function mochila(t) { const Q = tons("#8a5a3e"), T = tons("#4f8f8c")
  for (let j = 36; j < 62; j++) for (let x = 18; x < 46; x++) { const u = (x - 18) / 27; t.p(x, j, x === 45 || j === 61 ? Q[1] : Q[u < 0.3 ? 4 : u < 0.72 ? 3 : 2]) }
  for (let j = 38; j < 47; j++) for (let x = 20; x < 44; x++) t.p(x, j, Q[j === 46 ? 1 : x < 28 ? 5 : x < 36 ? 4 : 3])
  for (const x of [24, 37]) { caixa(t, x, 38, 2, 15, Q[1]); caixa(t, x, 47, 2, 2, OURO[4]) } caixa(t, 23, 52, 18, 7, Q[3]); linha(t, 23, 40, 52, Q[1]); linha(t, 23, 40, 58, Q[1])
  for (let j = 28; j < 36; j++) { const e = j === 28 || j === 35 ? 2 : j === 29 || j === 34 ? 1 : 0; for (let x = 14 + e; x < 50 - e; x++) t.p(x, j, T[x < 25 ? 4 : x < 38 ? 3 : 2]) } for (const x of [20, 42]) caixa(t, x, 28, 2, 8, Q[2]) }

// ---------------------------------------------------------------- perfil
const ROSTO = `
  .......SSSSSSSSSSS.....
  .......SSSSSSSSSSS.....
  .......SSSSSSSSSSS.....
  .......SSSSSSSSSSS.....
  .......SSSSSSSSSSS.....
  .......SSSSSSSSSSS.....
  .......SssSSSSeeeS.....
  .......tSSsSSSSweS.....
  .......tSsSSSSSwiSS....
  .......TtsSSSSSSSSSs...
  ........TsSSSSSSSst....
  ........TsSSSSSSMM.....
  .........TsSSSSSSs.....
  .........kTssSSSSt.....
  ..........kkTttttk.....`
const LADO = {
  spiky: `
  ...........h
  ......hh..hhh..h
  .....hhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  hhhhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhh.hhh
  hhhhhhhhhhhhhh...h
  ..hhhhhhhhhh.h
  ..hhhhhhhhh
  .hhhhhhhhhh
  ..hhhhh..hh
  .hhhhhh...h
  ..hhhhhh
  ...hhhhhh
  ....hhhhh
  ....h.hh`,
  curto: `
  .......hhhhhhhhh
  .....hhhhhhhhhhhhh
  ....hhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhh.hhh
  ..hhhhhhhhhhh...h
  ..hhhhhhhhhh
  ..hhhhhhhhh
  ..hhhhhhhhh
  ..hhhhhhhhh
  ..hhhhh..hh
  ..hhhhh...h
  ...hhhh
  ...hhhhh
  ....hhhhh
  .....hhhh
  ......hh`,
  preso: `
  .......hhhhhhhhh
  .....hhhhhhhhhhhhh
  ....hhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhh
  ..hhhhhhhhhhhhh
  ..hhhhhhhhhhhh
  ..hhhhhhhhhhh
  ..hhhhhhhhhh
  ..hhhhhhhhh
  ..hhhhhh
  ..hhhhh
  ...hhhh
  ...hhhhh
  ....hhhhh
  .....hhh`,
  solto: `
  .......hhhhhhhhh
  .....hhhhhhhhhhhhh
  ....hhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhh
  ..hhhhhhhhhhhhh
  ..hhhhhhhhhhhhh
  ..hhhhhhhhhhhh
  ..hhhhhhhhhhhh
  ..hhhhhhhhhhhh
  ..hhhhhhhhhhh
  ..hhhhhhhhhhh
  ..hhhhhhhhhhh
  ..hhhhhhhhhh`,
  crespo: `
  .......hh.hhh.hhh
  .....hhhhhhhhhhhhhh
  ....hhhhhhhhhhhhhhhhh
  ...hhhhhhhhhhhhhhhhhh
  ..hhhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhhhhhh
  hhhhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhhhhh
  .hhhhhhhhhhhhhhhh.h
  .hhhhhhhhhhhhh
  ..hhhhhhhhhhh
  ..hhhhhhhhhh
  ..hhhhhhhhh
  ..hhhhh..hh
  ..hhhhh
  ...hhhhh
  ....hhhhh
  .....hhhh`,
  calvo: `
  .
  .
  .
  .
  .
  .
  .
  .
  ..hh
  ..hhhhhh
  ..hhhhhhhh
  ..hhhhhhhhh
  ..hhhhhhhhh
  ..hhhhhhhhh
  ..hhhhh
  ..hhhhh
  ...hhhh
  ...hhhhh
  ....hhhhh
  .....hhh`,
}
const BARBAS = {
  cheia: `
  .........hh
  .........hhh
  .........hhhhhhhhh
  .........hhhhhhhhhh
  ..........hhhhhhhh
  ..........hhhhhhhhh
  ...........hhhhhhh
  ............hhhhh`,
  longa: `
  .........hh
  .........hhh
  .........hhhhhhhhh
  .........hhhhhhhhhh
  .........hhhhhhhhh
  ..........hhhhhhhhh
  ..........hhhhhhhhh
  ...........hhhhhhhh
  ............hhhhhhh
  .............hhhhh
  ..............hhh`,
  bigode: `
  .
  .
  ..............hhhhh
  .............hhhhh`,
}
/** Perna de perfil: quadril (x), pe' deslocado `dx`, levantado `lv`. */
function pernaLado(t, x, y0, dx, lv, f, longe) {
  const L = 7 + (f.grossa || 0), R = f.M, S = f.pe[1], fim = SOLA - lv, topo = f.pe[0] - lv, e = longe ? 1 : 0
  const desl = (y) => { const u = (y - y0) / (SOLA - y0); return Math.round(dx * u + (lv > 1 ? 3 : dx > 0 ? 1 : 0) * Math.sin(u * Math.PI)) }
  const pinta = (i, n, Q, y, base = 0) => { const s = t.esp ? n - 1 - i : i; return Q[Math.max(1, (s === n - 1 ? 2 : s < n * 0.36 ? 4 : s < n * 0.7 ? 3 : 2) - e - base)] }
  for (let y = y0; y < Math.min(topo + 2, 81 - lv); y++) for (let i = 0; i < L; i++) t.p(x + desl(y) + i, y, y - y0 === 13 ? pinta(i, L, R, y, 1) : pinta(i, L, R, y))
  for (let y = topo; y <= fim; y++) { const q = fim - y, a = x + desl(Math.min(y, fim - 4)) - (q < 3 ? 1 : 0), b = a + L - 1 + (q < 3 ? 1 : 0) + (q === 0 ? 4 : q === 1 ? 4 : q === 2 ? 3 : q === 3 ? 2 : 0)
    for (let i = a; i <= b; i++) t.p(i, y, q === 0 || i === (t.esp ? a : b) && q < 4 ? K : (q === 4 || q === 9) && f.pe[0] < 77 && !(f.dobra && q === 9) ? pinta(i - a, b - a + 1, S, y, 1) : pinta(i - a, b - a + 1, S, y)) }
  if (f.dobra) for (let j = 0; j < 3; j++) { const y = topo - 2 + j, a = x + desl(y); for (let i = -1; i <= L; i++) t.p(a + i, y, j === 2 ? R[1] : pinta(i + 1, L + 2, R, y)) }
}
/** Braco de perfil balancando `sw` px na mao. Devolve a mao. */
function bracoLado(t, x, y0, f, sw, longe) {
  const L = (f.larg || 5), n = (f.n ?? 22) - (Math.abs(sw) > 4 ? 1 : 0), m = f.manga ?? n, P = f.P, pe = pernaNua(P), e = longe ? 1 : 0
  const X = (j) => x + Math.round(sw * j / n + (sw > 0 ? 0 : 0))
  for (let j = 0; j < n; j++) { const Q = j < m ? f.J : pe, fino = j >= m && L > 4 ? 1 : 0
    for (let i = j === 0 ? 1 : 0; i < L - (j === 0 ? 1 : 0) - fino; i++) { const s = t.esp ? L - fino - 1 - i : i, borda = s === L - fino - 1
      t.p(X(j) + i, y0 + j, Q[Math.max(1, (j === m - 1 && m < n ? 2 : borda ? (j < m ? 1 : 2) : s === 0 ? (j < m ? 4 : 4) : s < 3 ? (j < 6 && s < 2 && !longe ? 4 : 3) : 2) - e)]) } }
  if (f.punho) for (let j = n - 3; j < n; j++) for (let i = 0; i <= L; i++) t.p(X(j) + i - 0, y0 + j, j === n - 3 ? K : f.punho[(t.esp ? L - i : i) < 2 ? 4 : 3])
  const h = X(n), cm = longe ? { S: P.s, s: P.t, t: P.T, T: P.T } : { S: P.S, s: P.s, t: P.t, T: P.T }
  g(t, h, y0 + n, ".SSs\nSSst\n.sst\n.TT.", cm)
  return [h + 2, y0 + n + 1]
}
const JOELHO = 44
/** Sentado de perfil: a canela e o pe' no chao. */
function canela(t, f, longe) { const h = f.c + t.dy; t.chao(() => { const R = f.M, S = f.pe[1], topo = Math.max(h + 5, f.pe[0]), x1 = JOELHO + longe * 2, s = (i) => (t.esp ? 5 - i : i)
    for (let j = h; j < 81; j++) for (let i = 0; i < 6; i++) t.p(x1 - 5 + i, j, R[Math.max(1, (s(i) < 2 ? 4 : s(i) < 4 ? 3 : 2) - longe)])
    for (let j = topo; j <= SOLA; j++) { const z = SOLA - j, x2 = x1 + 1 + (z < 2 ? 4 : z === 2 ? 3 : z === 3 ? 2 : 0), x0 = x1 - 6; for (let x = x0; x <= x2; x++) { const u = (t.esp ? x2 - x : x - x0) / (x2 - x0); t.p(x, j, z === 0 || x === x2 && z < 4 ? K : S[Math.max(1, (u < 0.36 ? 4 : u < 0.7 ? 3 : 2) - longe)]) } } }) }
/** Coxa deitada no assento, com a saia ou o avental por cima. */
function coxa(t, f, a) { const R = f.S || (f.roupa === "casacao" ? f.J : f.A) || f.M, c = f.c, x1 = JOELHO
  for (let j = c - 5; j <= c + 2; j++) { const q = j - c + 5, x0 = a + (q < 4 ? 5 - q : 0); for (let x = x0; x <= x1 - (q === 0 ? 1 : 0); x++) t.p(x, j, R[q === 7 ? 1 : q < 2 ? 4 : q < 5 ? 3 : 2]) }
  if (R === f.M) return
  const fim = f.S || f.roupa === "casacao" ? c + (f.longo || f.roupa === "casacao" ? 12 : 8) : c + 5, B = f.barra || (f.roupa === "casacao" ? OURO : R)
  for (let j = c + 2; j <= fim; j++) for (let i = -1; i < 6; i++) { const s = t.esp ? 4 - i : i; t.p(x1 - 5 + i + (i === 5 ? 0 : 0), j, (j >= fim - 1 ? B : R)[s < 2 ? 4 : s < 4 ? 3 : 2]) } }
const PASSO = [[8, 0, -7, 1], [4, 0, -5, 4], [0, 0, 1, 5], [-7, 1, 8, 0], [-5, 4, 4, 0], [1, 5, 0, 0]]
export function lado(nome, pose = {}) {
  const f = nome.P ? nome : FICHAS[nome], t = new Quadro(pose), { P, L, o, c, y, J } = f, M = f.B || f.M, q = pose.pes || (pose.passo === undefined ? [1, 0, -1, 0] : PASSO[pose.passo])
  const curto = nome === "lia" ? 0.6 : nome === "joca" || nome === "rosa" ? 0.75 : f.longo || f.roupa === "casacao" ? 0.7 : 1
  const wl = f.wl ?? (f.w >= 10 ? 8 : f.w >= 9 ? 7 : f.w >= 8 ? 6 : 5), a = 32 - wl, b = 31 + wl, L0 = 7 + (f.grossa || 0), bx = 32 - Math.floor((f.larg || 5) / 2) - 1
  const u = (x, x0 = a, x1 = b) => { const v = (x - x0) / Math.max(1, x1 - x0); return t.esp ? 1 - v : v }
  const tom = (R, x, x0, x1) => R[u(x, x0, x1) < 0.36 ? 4 : u(x, x0, x1) < 0.74 ? 3 : 2]
  const bloco = (y0, y1, x0, x1, R) => { for (let j = y0; j <= y1; j++) for (let x = x0; x <= x1; x++) t.p(x, j, tom(R, x + (j % 9 < 4 ? 0 : 1), x0, x1)) }
  const sw = pose.passo === undefined ? 0 : -q[0] * 0.75 * curto, parado = f.vara || f.garfo || nome === "nilo" || nome === "joca" || nome === "lia" || f.itemE
  f.ladoAtras?.(t, y, a, b)
  // braco de tras e pernas
  if (!t.colo && !t.semBraco) bracoLado(t, bx + 1, o + 1, f, pose.passo === undefined ? 2 : -sw, true)
  const hip = c + 1
  if (t.senta) canela(t, f, 1)
  else t.chao(() => { const h = hip - 2; pernaLado(t, 32 - Math.ceil(L0 / 2), h, Math.round(q[2] * curto), q[3], f, true); pernaLado(t, 32 - Math.ceil(L0 / 2), h, Math.round(q[0] * curto), q[1], f, false) })
  // tronco
  const barr = (j) => f.barriga && j > o + 8 ? 1 : 0
  for (let j = o; j <= c; j++) { const e = j === o ? 2 : j === o + 1 ? 1 : 0; for (let x = a + e; x <= b - e + barr(j); x++) t.p(x, j, tom(J, x + (j % 11 < 5 ? 0 : 1), a, b)) }
  if (f.listra) for (const j of [38, 42, 46]) linha(t, a, b, j, J[2])
  if (f.mochila) { const Q = tons("#8a5a3e"), T = tons("#4f8f8c"); bloco(36, 61, a - 12, a + 1, Q); linha(t, a - 12, a + 1, 61, Q[1]); bloco(39, 46, a - 13, a - 4, [0, Q[2], Q[3], Q[4], Q[5], Q[5]]); linha(t, a - 13, a - 4, 47, Q[1]); bloco(52, 58, a - 13, a - 5, Q); linha(t, a - 13, a - 5, 51, Q[1])
    g(t, a - 13, 27, "..TTTTTT..\n.TaaaabbT.\nTaaaabbbbT\nTaaccbbbbT\nTaacTcbbbT\nTaabccbbbT\nTabbbbbbbT\n.TbbbbbbT.\n..TTTTTT..", { T: T[1], a: T[t.esp ? 2 : 4], b: T[t.esp ? 4 : 3], c: T[2] }) }
  if (f.colete) bloco(o + 1, c - 1, a, b - 1, f.colete)
  if (f.roupa === "macacao") { const h = nome === "lia" ? 57 : 45; for (let j = h; j <= c; j++) for (let x = a + (j < h + 3 ? 3 - (j - h) : 0); x <= b; x++) t.p(x, j, tom(M, x + (j % 9 < 4 ? 0 : 1), a, b))
    bloco(h - 4, h, b - 3, b, M); for (let j = o + 1; j < h; j++) { t.p(b - 2, j, M[3]); t.p(b - 3, j, M[2]) } t.p(b - 2, h - 4, OURO[4]) }
  if (f.roupa === "jaleco" || f.roupa === "cardiga" || f.roupa === "casacao") { const fim = t.senta ? c : f.fimA ?? c + 1
    for (let j = o + 1; j <= fim; j++) { const r = Math.round(Math.max(0, j - c) * (f.roupa === "casacao" ? 0.16 : 0.08)); if (f.roupa === "casacao") for (let x = a - r; x <= b + r; x++) t.p(x, j, tom(f.V, x, a, b)); for (let x = a - r; x <= b - (j > c ? 1 : 0) + (f.roupa === "casacao" ? r - 1 : 0); x++) t.p(x, j, tom(J, x + (j % 11 < 5 ? 0 : 1), a - r, b))
      if (j <= c || f.roupa === "casacao") { t.p(b + r, j, f.V[3]); t.p(b + r - 1, j, f.roupa === "casacao" ? OURO[4] : j <= c ? f.V[2] : J[1]) } if (j === fim) for (let x = a - r; x < b + r - 1; x++) t.p(x, j, (f.roupa === "casacao" ? OURO : J)[f.roupa === "casacao" ? 3 : 1]) } }
  if (f.S && !t.senta) { const e = 0; saia(t, c - 1, f.fimS, wl, Math.round(f.wS * 0.8), f.S, { pregas: 4, barra: f.barra, barraN: 2, fimSenta: 66 })
    if (nome === "rosa" && !e) for (const [i, j] of [[25, 64], [28, 69], [24, 70], [31, 66]]) t.p(i, j, "#e8d6d8")
    if (nome === "aurora" && !e) for (const [i, j] of [[26, 68], [30, 73], [35, 66], [38, 75], [33, 78]]) t.p(i, j, "#eef2f6") }
  if (f.A) { const A = f.A, fim = t.senta ? c : f.fimA; for (let j = c - 1; j <= fim; j++) { const x0 = f.S ? 34 : 32 - 2, x1 = (t.senta ? b : b + 1) + (f.S ? Math.round((j - c) * 0.16) : 0); for (let x = x0; x <= x1; x++) t.p(x, j, j === fim ? A[1] : tom(A, x + (j % 11 < 5 ? 0 : 1), x0, x1)) }
    if (!f.colete) { bloco(o + 5, c - 1, b - 3, b, A); t.p(b - 3, o + 4, A[3]) } for (let x = a; x <= b; x++) { t.p(x, c - 1, A[3]); t.p(x, c, A[1]) } g(t, a - 2, c - 1, ".43\n4.2\n.3.\n.2.", pano(A)) }
  if (f.cinto) for (let x = a; x <= b; x++) { t.p(x, c - 1, tom(f.cinto[0], x, a, b)); t.p(x, c, f.cinto[0][1]) }
  if (f.cinto?.[1]) caixa(t, b - 1, c - 1, 2, 2, f.cinto[1][4])
  if (t.senta) { canela(t, f, 0); coxa(t, f, a) }
  f.ladoCorpo?.(t, y, a, b)
  // pescoco e cabeca
  for (let j = y + 19; j <= o; j++) for (let x = 28; x < 34; x++) t.p(x, j, x === 28 ? P.T : j < y + 22 ? P.t : x < 32 ? P.s : P.S)
  if (f.V && f.roupa !== "casacao" || f.colete || f.roupa === "avental") { const G = f.gola || LINHO; linha(t, 28, 34, o, G[3]); linha(t, 29, 35, o + 1, G[4]) }
  if (f.lencoP) g(t, 27, y + 22, "44433332.\n54443332.\n.4433322.\n.....432.\n......2..", pano(f.lencoP))
  const cf = { ...P, k: L.K, e: "#231d33", w: "#f8f4f0", i: f.olho, M: f.boca || P.M }
  let fr = ROSTO; if (!t.esp) fr = fr.replace(/S(\.+)$/gm, "s$1").replace(/S(\.+)\n/g, "s$1\n")
  g(t, 21, y + 8, fr, cf, 23); if (f.cilios) t.p(38, y + 14, "#231d33")
  if (f.cab === "ponytail") { massa(t, 15, y + 6, RABO_LADO, L) }
  const base = { bun: "preso", ponytail: "preso", gorro: "curto", trancas: "preso", lenco: "preso", coque: "preso", coqueAlto: "preso", chuquinhas: "curto", chapeu: "curto", chapeuSolto: "solto" }[f.cab] || f.cab
  if (f.cab === "calvo") for (let j = 3; j < 10; j++) for (let x = [27, 25, 24, 23, 23, 23, 23][j - 3]; x <= [33, 35, 36, 37, 37, 38, 38][j - 3]; x++) t.p(x, y + j, u(x, 23, 39) < 0.35 && j < 6 && j > 3 && u(x, 23, 39) > 0.2 ? "#fbe3cd" : u(x, 23, 39) > 0.82 ? P.s : P.S)
  const coqueX = 21 - 4
  if (f.cab === "lenco") massa(t, 21, y + 13, "  .hhhh\n  hhhhhh\n  hhhhhh\n  hhhhhh\n  .hhhh", L)
  let forma = LADO[base]
  if (f.fimC) { const ls = forma.replace(/^\n/, "").split("\n"); for (let j = ls.length; j <= f.fimC; j++) { const d = Math.round(Math.sin(j * 0.4) * 0.7) + (j > 26 ? 1 : 0), z = f.fimC - j
      let l = "  " + ".".repeat(2 + d) + "h".repeat(j < 24 ? 9 : 8); if (z < 4) l = [...l].map((q, i) => q === "h" && (i + 1) % 4 >= z + 0.5 && (i + 1) % 4 > 0 ? "." : q).join(""); ls.push(l) } forma = ls.join("\n") }
  massa(t, 21, y + (f.cab === "spiky" ? 0 : 1), forma, L)
  if (f.cab === "ponytail") g(t, 21, y + 7, ".5\n44\n33\n.2", OURO)
  if (f.cab === "bun") { g(t, 21 - 4, y - 3, C.COQUE, L, 23); g(t, 24, y + 3, "44443322", OURO) }
  if (f.cab === "coque") g(t, 21 - 4, y - 1, C.COQUE, L, 23)
  if (f.cab === "coqueAlto") { g(t, 20, y - 4, "..........kr\n........44..\n......43....".split("\n").map((l) => l).join("\n"), { k: K, r: "#c4655a", ...pano(OURO) }); g(t, 21 - 4, y - 3, C.COQUE, L, 23); g(t, 24, y + 3, "44443322", pano(OURO)) }
  if (f.cab === "trancas") { for (let k = 0; k < 6; k++) g(t, 25, y + 15 + k * 3, "Kdccb.\nKccbba\nKKbbaK", L); g(t, 26, y + 33, ".554.\n.443.\n.KcbK\n..KK.", { ...L, ...pano(tons("#5f9490")) }) }
  if (f.cab === "chuquinhas") g(t, 17, y + 9, C.CHUQUINHA_E, { ...L, L: "#7fb0a8", l: "#4f8080" })
  if (f.barba) massa(t, 21, y + 15 + (f.barba === "bigode" ? 1 : 0), BARBAS[f.barba], L, { semLinha: f.barba === "bigode" }); if (f.barba && f.barba !== "bigode") { t.p(37, y + 19, cf.M); t.p(38, y + 19, cf.M) }
  if (f.oculos) { const G = f.oculos; for (let j = 14; j < 17; j++) t.p(34, y + j, G); for (let x = 35; x < 39; x++) { t.p(x, y + 17, G); t.p(x, y + 13, G) } linha(t, 30, 33, y + 15, G) }
  if (f.coroa) for (let i = 0; i < 8; i++) FLOR(t, 23 + i * 2, y + 7 - (i > 0 && i < 7 ? 1 : 0), i, L)
  if (f.cab === "gorro") { const e = t.esp; t.esp = false; g(t, 21, y, C.GORRO, pano(f.pano), 23); t.esp = e }
  if (f.cab === "lenco") { { const e = t.esp; t.esp = false; g(t, 21, y + 1, C.GORRO.split("\n").slice(0, 10).concat("  ..11111111111111111111.").join("\n"), pano(f.pano), 23); t.esp = e; g(t, 18, y + 9, ".111\n1431\n1321\n.1431\n.131\n..1", pano(f.pano)) } for (const [i, j] of [[7, 4], [12, 3], [9, 6], [15, 5]]) t.p(21 + i, y + j, "#efd9c8") }
  if (f.chapeu) chapeu(t, y, f)
  f.ladoCabeca?.(t, y)
  // braco da frente e o que ele leva
  if (t.semBraco) return t.plano()
  if (t.colo) { const Q = f.J, x0 = bx, m = f.manga ?? 99, pe = pernaNua(P); for (let j = 0; j < 14; j++) for (let i = j ? 0 : 1; i < 5; i++) { const s = t.esp ? 4 - i : i; t.p(x0 + i, o + 1 + j, (j < m ? Q : pe)[s === 4 ? 1 : s < 2 ? 4 : 3]) } for (let k = 0; k < 10; k++) for (let j = 0; j < 4; j++) t.p(x0 + 2 + k, o + 12 + j + Math.round(k * 0.25), k > 6 ? (j < 2 ? P.S : j < 3 ? P.s : P.t) : (13 + k * 0.4 < m ? Q : pe)[j === 0 ? 4 : j < 3 ? 3 : 1]) }
  else { const poste = f.vara || f.garfo
    if (poste) { const dx = 29; const p0 = t.p.bind(t); t.p = (x, yy, k) => p0(x + dx + (f.garfo ? 1 : 0), yy, k); (f.vara ? vara : garfo)(t); delete t.p
      const m = bracoLado(t, bx, o + 1, { ...f, n: 18 }, 10, false); caixa(t, 41, m[1], 3, 2, P.S); dedos(t, [45, m[1]], P) }
    else { const m = bracoLado(t, bx, o + 1, f, parado ? (nome === "nilo" || f.itemE ? 7 : nome === "lia" ? 9 : 5) : sw, false); if (ITENS[nome]) ITENS[nome](t, m, P) } }
  f.ladoFim?.(t, y, a, b)
  return t.plano()
}

// ---------------------------------------------------------------- folha
/** Linhas: baixo, esquerda, direita, cima (2 parado + 6 andando); a 5a tem sentado
 *  (baixo, esquerda, direita, cima) e, no Anselmo, a pesca (2 quadros). */
export function folha(nome, frente) {
  const R = [], sobe = (i) => (i % 3 === 2 ? -1 : 0), pe = [[0, 2], [0, 4], [0, 1], [2, 0], [4, 0], [1, 0]], br = [[-2, 0], [-3, 0], [-1, 0], [0, -2], [0, -3], [0, -1]], bate = [0, -1, 0, 0, -1, 0], S = { senta: true, colo: true, dy: 9 }
  const anda = (fn) => [fn({}), fn({ dy: 1 }), ...pe.map((p, i) => fn({ pe: p, br: br[i], dy: bate[i] }))]
  R.push(anda((p) => frente(nome, p)))
  for (const esp of [true, false]) R.push([lado(nome, { esp }), lado(nome, { esp, dy: 1 }), ...pe.map((_, i) => lado(nome, { esp, passo: i, dy: sobe(i) }))])
  R.push(anda((p) => costas(nome, p)))
  R.push([frente(nome, S), lado(nome, { ...S, esp: true }), lado(nome, S), costas(nome, S)])
  if (nome === "anselmo") R[4].push(...[0, 1].map((dy) => { const t = frente(nome, { colo: true, dy }); const cabo = tons("#96683f"); for (let j = 0; j < 9; j++) { t.p(31, 46 + j + dy, cabo[4]); t.p(32, 46 + j + dy, cabo[2]) } caixa(t, 29, 49 + dy, 6, 2, PELE.clara.S); caixa(t, 29, 51 + dy, 6, 1, PELE.clara.t); return t }))
  const v = new Tela(W * 8, H * 5); R.forEach((l, j) => l.forEach((o, i) => v.cola(o, i * W, j * H))); return v
}
const [saida, ...so] = process.argv.slice(2)
if (saida && /[\\/]vistas\.mjs$/.test(process.argv[1]) && process.env.FOLHAS) { const { desenha } = await import("./povo.mjs"); for (const n of so.length ? so : Object.keys(FICHAS)) folha(n, desenha).salva(`${saida}/${n}_sheet.png`) }
