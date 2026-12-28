// Os 8 jovens da vila (todos adultos, da idade do fazendeiro) e o Valentim, dono do atelie. Conceito de frente:
// node jovens.mjs <pasta de saida> [nome...]   Historias: design/personagens/jovens-da-vila.md
import { Tela, W, H, SOLA, K, PELE, tons, cabelo, g, caixa, perna, sapato, tronco, bracos, saia, casaco, pescoco, rosto, solto, faixa, nuca, Quadro } from "./base.mjs"
import * as C from "./cabelos.mjs"
import { LINHO, COURO, BOTA, OURO, ACO, MADEIRA, BRANCO, pano, cab, frente, cinto, cabo, dedos, item, ITENS } from "./povo.mjs"
export const PALIDA = { S: "#f7e0d8", s: "#dcb9bd", t: "#ab8399", T: "#664a68", M: "#6e3352" }
const CLARINHA = { S: "#f8d3b8", s: "#e4a98f", t: "#bf7a70", T: "#83454f", M: "#b05c60" }
const PRETO = ["", "#17141f", "#221e2e", "#2f2a3d", "#3e394e", "#5c6079"]
/** Detalhe na perna ou no calcado: sobe junto com o pe'. */
const noPe = (t, l, c) => t.chao(() => { for (const [x, y] of l) t.p(x, y - t.pe[x < 32 ? 0 : 1], c) })
const linhaDe = (x, n, y) => Array.from({ length: n }, (_, i) => [x + i, y])
export const pts = (t, l, c) => { for (const [x, y] of l) t.p(x, y, c) }
/** Franja reta, com as laterais descendo lisas. */
const RETA = `
  .......KKKKKKKKK.......
  .....KKcccbbbbbbKK.....
  ....KccddccbbbbbbbK....
  ...KccdddccbbbbbbbaK...
  ..KccdddccbbbbbbbbbaK..
  ..KcdddccbbbbbbbbbbaaK.
  .KccddccbbcbbbbabbbaaK.
  .KccdccbbccbbbabbbbaaK.
  .KcccccbbcbbbbabbbbaaK.
  .KccccbbbcbbabbbbbaaaK.
  .KccbbabbbbbabbbabbaaK.
  .KccbaaabaaabaaaaabaaK.
  .KccbaSSSSSSSSSSSsabaaK`
/** Ondas soltas, bagunçadas, com a risca torta. */
const SOLTA = `
  .........KKKK.KK.......
  ......KKKccccKbbKK.....
  ....KKccddccKbbbbbKK...
  ...KccdddccKcbbbbbbaK..
  ..KccddccbbKccbbbbbbaK.
  .KccddccbbaaccbbabbbaK.
  .KcddccbaabbacbbbabbaaK
  KccdcbbaSaabaacbbbabbaK
  KccccbaSSSSaSSaccbbbaaK
  KbccbaSSSSSSSSSSacbbaaK
  .KcccbaSSSSSSSSSSabbaaK
  KccbaSSSSSSSSSSSsabbaaK
  .KcbaSSSSSSSSSSSsabaaK.`
/** Curto em cima, puxado para tras. */
const PRESO_ALTO = `
  .......KKKKKKKKK.......
  .....KKccccbbbbbKK.....
  ....KccddccbcbbbbbK....
  ...KccdddcbccbbabbaK...
  ..KccdddcbcbbbabbbbaK..
  ..KcdddcbccbbabbbbaaK..
  ..KcddcbbcbaabbbbbaaK..
  ..KccccbaaSSSaabbbaaK..
  ..KccbbaSSSSSSSaabbaK..
  ..KcbbaSSSSSSSSSsabaK..
  ..KcbaSSSSSSSSSSSsaaK..
  ..KbaSSSSSSSSSSSSsaaK..`
const CACHOS = `
  ........KKK.KKK........
  .....KKKcccKbbbKKK.....
  ....KccddcbKcbbbbbK....
  ..KKcddcbbccdcbbabbKK..
  ..KccdcbbccddcbbbabbaK.
  .KccccbbabcccbbabbbbaK.
  .KcdccbabbbbbacccbbaaK.
  .KccbbabccbbaaccbbbbaK.
  ..KccbaabbabbabbbabaK..
  ..KccbaSabaSSabaabbaK..
  ..KcbaSSSaSSSSaSsabaK..
  ..KbbaSSSSSSSSSSsabaK..
  ..KbaSSSSSSSSSSSSsaaK..`

/** Capa da Emily e poncho do Ravi: iguais de frente e de costas. */
export const capa = (t, fim) => { const A = tons("#5f6aa3"); for (let j = 36; j <= fim; j++) { const w = Math.min(15, 9 + Math.round((j - 36) * 0.5)) - (j === fim ? 1 : 0); faixa(t, j, 32 - w, 31 + w, A, j) } for (let x = 17; x < 47; x++) if (t.tem(x, fim)) t.p(x, fim, OURO[x < 32 ? 4 : 2]) }
export const poncho = (t) => { const J = tons("#4f8580"), V = tons("#8a4058"); for (let j = 34; j < 53; j++) { const w = Math.min(13, 8 + Math.round((j - 34) * 0.7)) - Math.max(0, j - 46) * 2; if (w > 0) { const f = j === 41 || j === 42 ? V : j === 44 ? OURO : J; faixa(t, j, 32 - w, 31 + w, f, j - 34, { a: 0.4, b: 0.75 }); t.p(32 - w, j, f[2]); t.p(31 + w, j, f[1]) } } }
ITENS.alana = (t, [x, z], P) => { g(t, x - 5, z - 6, "kkkkkkkkkk\nk5w4w4w43k\nk544443wwk\nk54cc43wwk\nk5c44c3wwk\nk54cc43wwk\nk544443wwk\nk433332wwk\nkkkkkkkkkk", { k: K, ...pano(tons("#8c5a78")), w: BRANCO[0], c: OURO[5] }); dedos(t, [x, z], P) }
ITENS.davi = (t, [x, z], P) => { g(t, x - 6, z - 1, "..kkkkkkk..\n.kbBbbBbbk.\nkbBbbBbbBck\n44444433332\n54545432322\n.454543232.\n.333332221.", { k: "#6b3f2c", b: "#dba45c", B: "#f2cd8a", c: "#a86a3c", ...pano(tons("#b08a55")) }); dedos(t, [x - 1, z], P) }

export const JOVENS = {
  // Sandy: gotica, filha do Nilo. Cabelo azul-escuro, jaqueta de couro, camiseta de banda, meia rasgada.
  sandy(t) { const P = PALIDA, L = cabelo("#12162c", "#1b2547", "#28396a", "#3b558f", "#6583ba"), y = 10, V = tons("#7a3550")
    solto(t, y, L, 38, { onda: 0.25, larg: 1 }); perna(t, 57, PRETO, { liso: 1 }); noPe(t, [[27, 66], [28, 66], [29, 66], [26, 67], [27, 67], [36, 70], [37, 70], [38, 70], [37, 71], [38, 71]], P.s); sapato(t, 69, PRETO, { sola: ["#5c6079", "#3e394e"] }); for (const z of [72, 75, 78]) { noPe(t, [[26, z]], ACO[4]); noPe(t, [[37, z]], ACO[3]) }
    tronco(t, 35, 56, 7, tons("#4a4358"), { acintura: 1 }); saia(t, 55, 65, 7, 10, V, { pregas: 6, barra: PRETO }); for (let x = 22; x < 42; x++) if (t.tem(x, 60)) t.p(x, 60, V[1])
    g(t, 29, 41, ".rrrr.\nrkrrkr\nrrrrRr\n.rRrR.\n.r.R.r", { r: "#d8d2dc", R: "#a79fb2", k: K }); casaco(t, 35, 53, 7, 4, PRETO, { borda: ACO }); bracos(t, 35, 7, PRETO, P, { larg: 4, punho: ACO }); cinto(t, 54, 7, PRETO, ACO)
    pescoco(t, y + 21, P); caixa(t, 29, y + 23, 6, 1, K); t.p(31, y + 24, ACO[5]); rosto(t, y, P, L, { olho: "#5d7fb0", cilios: 1, boca: "#6b2b4c" }); pts(t, [[25, y + 14], [38, y + 14], [25, y + 15], [38, y + 15]], K); cab(t, y + 1, RETA, P, L); solto(t, y, L, 30, { onda: 0.2 }); nuca(t, y, L); g(t, 25, 34, "54..........32\n.4..........2.", pano(PRETO)) },
  // Emily: cosplayer, filha da Clara. Rosa-claro, coques altos, capa de heroina e luvas.
  emily(t) { const P = CLARINHA, L = cabelo("#74355f", "#ad5a87", "#d983a8", "#eda9c0", "#fbd2da"), y = 11, J = tons("#8f86bd"), A = tons("#5f6aa3"), B = LINHO
    capa(t, t.senta ? 64 : 69)
    perna(t, 58, tons("#4c4a63")); sapato(t, 69, B); noPe(t, linhaDe(24, 6, 71), OURO[4]); noPe(t, linhaDe(34, 6, 71), OURO[3]); tronco(t, 36, 57, 7, J, { acintura: 1 }); saia(t, 56, 66, 7, 9, J, { pregas: 4, barra: OURO, barraN: 1 }); for (let j = 38; j < 56; j++) { t.p(31, j, B[4]); t.p(32, j, B[3]) }
    bracos(t, 36, 7, J, P, { larg: 4, punho: B }); cinto(t, 55, 7, COURO, OURO); pescoco(t, y + 21, P); for (let j = 35; j < 40; j++) { const w = 11 - (j < 37 ? 37 - j : 0) - Math.max(0, j - 38) * 2; faixa(t, j, 32 - w, 31 + w, A, j) } g(t, 30, 37, ".yy.\nyyyo\n.yo.", { y: OURO[5], o: OURO[3] })
    rosto(t, y, P, L, { olho: "#5a8fb0", cilios: 1, boca: "#c05f74" }); pts(t, [[25, y + 18], [26, y + 18], [37, y + 18]], "#ee9f9a"); cab(t, y + 1, C.FRANJA, P, L); solto(t, y, L, 31, { onda: 0.6 }); nuca(t, y, L)
    for (const [x, e] of [[19, 1], [37, 0]]) g(t, x, y - 2, e ? "..KKK...\n.KddcK..\nKdccbbK.\nKccbbbK.\nKcbbaaK.\n.KbaaK.." : "...KKK..\n..KccbK.\n.KccbbaK\n.KcbbbaK\n.KbbaaaK\n..KaaaK.", L); g(t, 24, y + 8, ".y.\nyyy\n.y.", { y: OURO[5] }) },
  // Jheny: filha do Valentim. Morena, alta e magra; cabelo ondulado comprido, blazer nos ombros.
  jheny(t) { const P = { S: "#c98a62", s: "#a96748", t: "#814343", T: "#532a37", M: "#8a3b42" }, L = cabelo("#1f1420", "#3a2229", "#573236", "#7a4a42", "#a26c55"), y = 7, B = tons("#d8c8ae", 0.4), S = tons("#a5563f"), V = tons("#5a3a4e")
    solto(t, y, L, 40, { onda: 0.5, larg: 1 }); sapato(t, 78, V); perna(t, 54, S, { liso: 1, abre: 1, grossa: 1, fim: 82 }); tronco(t, 32, 54, 6, B, { acintura: 1 }); casaco(t, 32, 60, 7, 4, V); bracos(t, 32, 7, V, P, { larg: 4 }); cinto(t, 53, 5, COURO, OURO)
    pescoco(t, y + 21, P); faixa(t, y + 23, 28, 35, B, 0); faixa(t, y + 24, 28, 35, B, 1); g(t, 30, 36, "y..y\n.yo.\n..o.", { y: OURO[5], o: OURO[3] }); rosto(t, y, P, L, { olho: "#6d4a34", cilios: 1, boca: "#a0404a" }); cab(t, y + 1, C.LADO, P, L); solto(t, y, L, 33, { onda: 0.6 }); nuca(t, y, L); for (const x of [24, 39]) { t.p(x, y + 19, OURO[5]); t.p(x, y + 20, OURO[4]) } },
  // Jheny no desfile (ultima cena dela): vestido azul-noite que ela mesma desenhou, com barra dourada.
  jheny_desfile(t) { const P = { S: "#c98a62", s: "#a96748", t: "#814343", T: "#532a37", M: "#8a3b42" }, L = cabelo("#1f1420", "#3a2229", "#573236", "#7a4a42", "#a26c55"), y = 7, N = tons("#3f5590")
    solto(t, y, L, 40, { onda: 0.5, larg: 1 }); perna(t, 60, [0, P.T, P.t, P.s, P.S, P.S], { liso: 1 }); sapato(t, 80, OURO); tronco(t, 32, 54, 6, N, { acintura: 1 }); bracos(t, 32, 7, N, P, { larg: 4, manga: 7 }); saia(t, 53, 78, 6, 11, N, { pregas: 6, barra: OURO, barraN: 2 }); cinto(t, 52, 5, OURO)
    pescoco(t, y + 21, P); g(t, 28, 32, "o......o\n.o....o.\n..oyyo..", { y: OURO[5], o: OURO[4] }); pts(t, [[27, 60], [35, 63], [30, 67], [38, 69], [25, 70], [33, 72]], OURO[5]); rosto(t, y, P, L, { olho: "#6d4a34", cilios: 1, boca: "#a0404a" }); cab(t, y + 1, C.LADO, P, L); solto(t, y, L, 33, { onda: 0.6 }); nuca(t, y, L); for (const x of [24, 39]) { t.p(x, y + 19, OURO[5]); t.p(x, y + 20, OURO[4]) } },
  // Alana: filha do Bras. Ruiva, sardas, abafador de som, casaco grande manchado de tinta e o caderno.
  alana(t) { const P = CLARINHA, L = cabelo("#5c2422", "#94402a", "#c26234", "#de8748", "#f3b375"), y = 11, J = tons("#c79a4c"), M = tons("#5f7f86"), V = tons("#4f7f78")
    solto(t, y, L, 34, { onda: 0.9, amp: 1.2, larg: 1 }); perna(t, 57, M); sapato(t, 78, tons("#a8584a"), { sola: BRANCO }); tronco(t, 35, 57, 7, LINHO); frente(t, 27, 36, 43, 57, M); caixa(t, 27, 36, 2, 7, M[4]); caixa(t, 35, 36, 2, 7, M[2]); t.p(27, 43, OURO[5]); t.p(36, 43, OURO[4])
    casaco(t, 35, 64, 8, 4, J, { barra: tons("#a87c3c") }); const m = bracos(t, 35, 8, J, P, { larg: 5, n: 23 }); if (!t.colo) { pts(t, [[23, 57], [24, 57], [23, 58]], "#5f9fa0"); pts(t, [[25, 48], [26, 48]], "#7b9a62") } pts(t, [[38, 60], [39, 60], [39, 61]], "#b8584f")
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#5d8f62", cilios: 1 }); pts(t, [[26, y + 18], [28, y + 17], [27, y + 19], [35, y + 18], [37, y + 17], [37, y + 19], [31, y + 16]], "#cf8464"); cab(t, y + 1, SOLTA, P, L); solto(t, y, L, 26, { onda: 0.9 }); nuca(t, y, L)
    for (let i = 0; i < 23; i++) { const u = (i - 11) / 11.5, z = y + 10 - Math.round(Math.sqrt(1 - u * u) * 10); t.p(21 + i, z, V[i < 12 ? 5 : 3]); t.p(21 + i, z + 1, V[i < 12 ? 4 : 2]) } for (const [x, e] of [[19, 1], [40, 0]]) g(t, x, y + 11, e ? ".kkk.\nk554k\nk543k\nk443k\nk443k\nk432k\n.kkk." : ".kkk.\nk433k\nk432k\nk332k\nk322k\nk221k\n.kkk.", { k: K, ...pano(V) })
    item(t, "alana", m.d, P) },
  // Martim: filho do Anselmo. Loiro-queimado preso, barba curta, sueter do mar.
  martim(t) { const P = PELE.clara, L = cabelo("#3f2a28", "#6d4a35", "#96693f", "#bd8f52", "#dfbb7c"), y = 8, J = tons("#486a80"), M = tons("#7a6a58")
    g(t, 27, y - 3, "..KKKKK..\n.KccdbbK.\n.KcdcbbK.\n.KccbbaK.\n..KbbaK..", L); perna(t, 55, M, { abre: 0 }); sapato(t, 71, tons("#4c5264")); tronco(t, 33, 56, 8, J); for (const j of [39, 40]) for (let x = 24; x < 40; x++) t.p(x, j, (x + j) % 3 ? LINHO[x < 32 ? 4 : 3] : J[2]); bracos(t, 33, 8, J, P, { larg: 5, manga: 15 }); faixa(t, 55, 24, 39, J, 0); caixa(t, 24, 56, 16, 1, J[1])
    pescoco(t, y + 21, P); faixa(t, y + 23, 27, 36, J, 2); faixa(t, y + 24, 27, 36, J, 3); rosto(t, y, P, L, { olho: "#4d8290" }); const b = "#b98058", b2 = "#96604c"; for (let i = 25; i < 39; i++) { t.p(i, y + 20, i < 33 ? b : b2); if (i > 26 && i < 37) t.p(i, y + 21, i < 33 ? b : b2) } pts(t, [[25, y + 18], [25, y + 19], [26, y + 19]], b); pts(t, [[38, y + 18], [38, y + 19], [37, y + 19]], b2); caixa(t, 30, y + 17, 4, 1, b); t.p(30, y + 18, P.S); caixa(t, 30, y + 19, 3, 1, P.M); cab(t, y + 2, PRESO_ALTO, P, L) },
  // Caique: filho do Tiao. Forte, sorriso facil, cabelo escuro curto, xadrez aberto e lenco.
  caique(t) { const P = PELE.bronze, L = cabelo("#1d1520", "#33222a", "#4e3233", "#704a3e", "#946651"), y = 9, X = tons("#a8504a"), J = tons("#54698c")
    perna(t, 56, J, { grossa: 1 }); sapato(t, 71, COURO, { grossa: 1 }); tronco(t, 34, 56, 9, LINHO); casaco(t, 34, 58, 9, 4, X); bracos(t, 34, 9, X, P, { larg: 6, manga: 12 }); for (const j of [38, 43, 48, 53]) for (let x = 14; x < 50; x++) if (t.tem(x, j) && (x < 27 || x > 37) && (j < 46 || x > 22 && x < 41)) t.p(x, j, X[x < 32 ? 2 : 1]); for (const x of [25, 39]) for (let j = 35; j < 58; j++) if (j % 5) t.p(x, j, X[2])
    cinto(t, 56, 5, COURO, OURO); pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#5e4030", boca: "#7a3b3f" }); caixa(t, 29, y + 19, 5, 1, "#f4ece4"); t.p(28, y + 18, P.M); t.p(34, y + 18, P.M); caixa(t, 30, y + 20, 3, 1, P.M); caixa(t, 30, y + 18, 3, 1, P.S); cab(t, y + 2, C.CURTO, P, L); g(t, 26, y + 23, "554443332221\n.5444333221.\n..54433221..\n....4332....\n.....32.....", pano(tons("#c39a4a"))) },
  // Davi: filho da Dona Rosa. Cachos loiros, oculos, sueter verde e avental sujo de farinha.
  davi(t) { const P = PELE.rosada, L = cabelo("#5f3b2c", "#8f6338", "#b98a4a", "#d8b26a", "#efd79c"), y = 10, J = tons("#6d8a68"), A = tons("#cbb79a", 0.4)
    perna(t, 57, tons("#5f5a70")); sapato(t, 79, COURO); tronco(t, 35, 56, 7, J); const m = bracos(t, 35, 7, J, P, { larg: 5, manga: 14 }); frente(t, 27, 36, 41, 55, A); caixa(t, 27, 35, 1, 6, A[4]); caixa(t, 36, 35, 1, 6, A[2]); saia(t, 55, 70, 7, 7.6, A, { pregas: 3 }); cinto(t, 55, 7, A); pts(t, [[28, 47], [29, 48], [28, 48], [34, 51], [35, 51], [29, 62], [30, 62], [30, 63]], BRANCO[0])
    pescoco(t, y + 21, P); g(t, 27, y + 23, "55......33\n.544..332.", pano(LINHO)); rosto(t, y, P, L, { olho: "#6a7f58", oculos: "#6b4a3c" }); cab(t, y + 1, CACHOS, P, L)
    item(t, "davi", m.e, P) },
  // Ravi: filho da Zuri. Dreads presos, poncho e o violao nas costas.
  ravi(t) { const P = PELE.escura, L = cabelo("#150f1c", "#2a1c26", "#44302f", "#68483c", "#8f6a4e"), y = 9, J = tons("#4f8580"), V = tons("#8a4058"), M = tons("#6b5a4c")
    for (let k = 0; k < 26; k++) { const x = 40 + Math.round(k * 0.36), z = 42 - k; caixa(t, x - 1, z, 5, 1, K); caixa(t, x, z, 3, 1, MADEIRA[2]); t.p(x, z, MADEIRA[4]); if (k % 4 === 0) t.p(x + 1, z, OURO[4]) } g(t, 48, 11, "..kkk.\nok44ko\nk443k.\nok43ko\nk433k.\nkkkk..", { k: K, o: ACO[5], ...pano(COURO) }); g(t, 11, 44, "....kkkkkk\n..kk555444\n.k55544444\n.k55444444\nk554444443\nk554444433\nk544444433\n.k54444333\n.k44444333\n..k4444333\n..k4443333\n.k44443333\nk444433332\nk444333332\nk443333322\n.k43333222\n..kk333222\n....kkkkkk", { k: K, ...pano(tons("#b87a44")) })
    perna(t, 56, M); sapato(t, 73, COURO); tronco(t, 34, 57, 7, LINHO); bracos(t, 34, 7, LINHO, P, { larg: 5, manga: 14 }); if (t.fimBraco) { t.fimBraco(); t.fimBraco = null }
    poncho(t)
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#7a5a34" }); cab(t, y + 2, PRESO_ALTO, P, L)
    const D = (x, z, n, l) => { for (let j = 0; j < n; j++) { t.p(x, z + j, L.K); t.p(x + 1, z + j, L[l ? (j % 3 ? "c" : "b") : j % 3 ? "b" : "a"]); t.p(x + 2, z + j, L[j % 3 ? "a" : "K"]); t.p(x + 3, z + j, L.K) } }; for (const [x, z, n, l] of [[20, y + 9, 17, 1], [22, y + 11, 18, 1], [38, y + 11, 18, 0], [40, y + 9, 16, 0]]) D(x, z, n, l); g(t, 25, y - 3, "..K.KK.KK..\n.KcKcbKbaK.\nKcdcKcbbKaK\nKccbKbbaKaK\n.KbbKbaaKK.", L); caixa(t, 27, y + 2, 9, 1, V[4]); caixa(t, 27, y + 3, 9, 1, V[2]); pts(t, [[21, y + 21], [41, y + 20], [39, y + 26]], OURO[5]) },
  // Valentim, pai da Jheny: alfaiate, colete, fita metrica no pescoco.
  valentim(t) { const P = { S: "#b57a56", s: "#965a42", t: "#713c3c", T: "#482531", M: "#6a3237" }, L = cabelo("#272230", "#454052", "#676473", "#908f99", "#c1c1c4"), y = 8, V = tons("#4f5f7c"), A = tons("#d8bd72")
    perna(t, 55, tons("#4a4659")); sapato(t, 79, COURO); tronco(t, 33, 56, 8, LINHO); bracos(t, 33, 8, LINHO, P, { larg: 5, punho: V }); casaco(t, 34, 57, 8, 2, V); for (const j of [44, 48, 52]) t.p(29, j, OURO[5]); caixa(t, 25, 49, 4, 1, V[1])
    pescoco(t, y + 21, P); g(t, 27, y + 23, "555....333\n.544..332.\n...rrR....\n...rRR....\n....rR....\n....rR....", { ...pano(LINHO), r: "#9a4552", R: "#6f2f42" }); rosto(t, y, P, L, { olho: "#5b4030", rugas: 1 }); cab(t, y + 1, C.PRA_TRAS, P, L); g(t, 21, y + 18, ".........caabb.........\n.......................\n.........cbba..........\n..........ba...........", { ...L, c: L.c }, 23)
    for (const [x, n, k] of [[25, 21, 5], [37, 16, 4]]) for (let j = 0; j < n; j++) { t.p(x, 33 + j, A[k]); t.p(x + 1, 33 + j, j % 4 === 2 ? V[1] : A[k - 1]) } },
}
export const desenha = (n, pose) => { const t = new Quadro(pose); JOVENS[n](t); if (t.fimBraco) t.fimBraco(); return t.plano() }
const [saida, ...so] = process.argv.slice(2)
if (saida && process.argv[1].endsWith("jovens.mjs")) { const ns = so.length ? so : Object.keys(JOVENS), col = Math.min(5, ns.length), z = +(process.env.ZOOM || 6), v = new Tela(W * col, H * Math.ceil(ns.length / col))
  for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#ece7da")
  ns.forEach((n, i) => { const t = desenha(n); t.salva(`${saida}/${n}.png`); v.cola(t, i % col * W, (i / col | 0) * H) }); v.ampliada(z).salva(`${saida}/_todos.png`) }
