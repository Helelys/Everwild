// Moradores no estilo novo, de frente: node povo.mjs <pasta de saida> [nome...]
import { Tela, W, H, SOLA, K, PELE, tons, cabelo, g, caixa, perna, sapato, tronco, bracos, saia, casaco, pescoco, rosto, solto, faixa, nuca, Quadro } from "./base.mjs"
import * as C from "./cabelos.mjs"

export const LINHO = tons("#d9d2c4", 0.5), COURO = tons("#8a5a3e"), BOTA = tons("#5b5668"), OURO = tons("#cf9f4c"), ACO = tons("#93a0ae", 0.5), MADEIRA = tons("#96683f"), BRANCO = ["#f8f4f0", "#cfc8ca"]
export const pano = (R) => ({ 1: R[1], 2: R[2], 3: R[3], 4: R[4], 5: R[5] })
export const cab = (t, y, txt, P, L, extra = {}) => g(t, 21, y, txt, { ...P, ...L, w: "#fbe3cd", ...extra }, 23)
/** Avental ou peitilho: retangulo com luz e sombra. */
export const frente = (t, x0, x1, y0, y1, R, fase = 3) => { for (let y = y0; y <= y1; y++) { faixa(t, y, x0, x1, R, y - y0, { fase, a: 0.45, b: 0.82 }); } }
export const cinto = (t, y, w, R, fivela) => { for (let x = 32 - w; x < 32 + w; x++) { const u = (x - 32 + w) / (2 * w); t.p(x, y, R[u < 0.35 ? 4 : u < 0.7 ? 3 : 2]); t.p(x, y + 1, R[u < 0.5 ? 2 : 1]) } if (fivela) { caixa(t, 30, y, 4, 2, fivela[4]); t.p(31, y, fivela[5]); t.p(33, y + 1, fivela[2]) } }
export const cabo = (t, x, y0, y1, R) => { for (let y = y0; y <= y1; y++) { t.p(x, y, R[4]); t.p(x + 1, y, R[2]) } }
export const dedos = (t, [x, y], P) => { caixa(t, x - 1, y, 4, 1, P.S); caixa(t, x - 1, y + 1, 4, 1, P.s); t.p(x + 2, y, P.s); t.p(x + 2, y + 1, P.t); t.p(x - 1, y + 2, P.t); t.p(x, y + 2, P.t); t.p(x + 1, y + 2, P.t) }

export const vara = (t) => { cabo(t, 15, 6, SOLA, MADEIRA); t.p(15, 5, K); t.p(16, 6, K) }
export const garfo = (t) => { cabo(t, 14, 24, SOLA, MADEIRA); g(t, 9, 8, "5....4....3\n5....4....3\n54...43...3\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54...43..32\n54444433332\n.5444333322\n....4432...\n....4432...", pano(ACO)); }
/** O que cada um leva, a partir da mao [x, z]. */
export const ITENS = {
  anselmo: (t, [x, z], P) => { const A = tons("#7fa3b0", 0.55); t.p(x, z + 3, K); g(t, x - 3, z + 4, "...kk...\n..k43k..\n.k5432k.\n.k5432k.\nk54332k.\nk54332k.\n.k4322k.\n..k32k..\n.k4k2k..\n.kk.kk..", { k: K, ...pano(A) }) },
  bras: (t, [x, z], P) => { cabo(t, x, z - 2, z + 10, MADEIRA); g(t, x - 5, z + 10, "kkkkkkkkkkkk\nk5544444332k\nk5444433332k\nk4444333322k\nk4433333221k\nkkkkkkkkkkkk", { k: K, ...pano(ACO) }); dedos(t, [x, z], P) },
  clara: (t, [x, z], P) => { g(t, x - 4, z - 9, "...444...\nk4444433k\nkwwwwwgk.\nkwbbbwgk.\nkwwwwwgk.\nkwbbbbgk.\nkwwwwwgk.\nkwbbwwgk.\nkwwwwwgk.\nk3333332k", { k: COURO[1], ...pano(COURO), w: BRANCO[0], g: BRANCO[1], b: "#8090a6" }); dedos(t, [x, z], P) },
  lena: (t, [x, z], P) => { for (let j = z - 12; j < z + 15; j++) { t.p(x, j, OURO[4]); t.p(x + 1, j, OURO[3]); t.p(x + 2, j, OURO[2]); if (j % 3 === 0) { t.p(x, j, K); if (j % 2) t.p(x + 1, j, K) } } dedos(t, [x, z], P) },
  dalva: (t, [x, z], P) => { g(t, x - 2, z + 1, ".kkkk.\nk4432k\nk3332k\n.5443.\n.5443k\n.5443.\n.5443k\n.544k.\n.544..\n.544k.\n.54k..\n.54...\n.54k..\n.4k...\n.4....", { k: K, ...pano(ACO), }); g(t, x - 2, z + 1, ".kkkk.\nk4432k\nk3332k", { k: K, ...pano(COURO) }); dedos(t, [x, z], P) },
  rosa: (t, [x, z], P) => { g(t, x - 6, z - 2, "....kkkkk....\n...k.....k...\n..k.......k..\n.krRvrRovrRk.\nkrRRvvRooRRrk\nk5544443333kk\nk5454434332k.\nk4545343322k.\nk4454333232k.\n.k44333322k..\n..kkkkkkkk...", { k: COURO[1], ...pano(tons("#c39a5e")), r: "#c4655a", R: "#a8433f", v: "#7b9a62", o: "#d49a4e" }); dedos(t, [x, z], P) },
  iara: (t, [x, z], P) => { g(t, x - 4, z - 5, "kkkkkkkkk\nk544433wk\nk5oooo3wk\nk544433wk\nk544433wk\nk444333wk\nk444333wk\nk444332wk\nk3333322k\nkkkkkkkkk", { k: K, ...pano(tons("#4f8f86")), w: BRANCO[0], o: OURO[4] }); dedos(t, [x, z], P) },
  lia: (t, [x, z], P) => { for (let j = z - 24; j < z + 9; j++) { const q = x + 1 + Math.round((z - j) * 0.36); t.p(q, j, MADEIRA[4]); t.p(q + 1, j, MADEIRA[2]) } g(t, x + 5, z - 35, "..kkkkkk..\n.k555554k.\nk5w5w5w54k\nk55w5w5w4k\nk5w5w5w54k\nk55w5w5w4k\nk5w5w5w44k\n.k5w5w54k.\n.k55w554k.\n..k5554k..\n...k54k...\n....kk....", { k: OURO[3], 5: "#dfe6e2", 4: "#a9bcbd", w: "#c4d3d1" }); dedos(t, [x, z], P) },
  joca: (t, [x, z], P) => { cabo(t, x + 1, z, SOLA, MADEIRA); g(t, x - 3, z - 2, ".55443.\n5....32", pano(MADEIRA)); dedos(t, [x, z], P) },
  nilo: (t, [x, z], P) => { g(t, x - 4, z - 13, "..wwwwww...\n.wwwwwwww..\n.wwwwwwgkk.\n.k5444g3k3k\n.k544433k.k\n.k544433k.k\n.k544433k3k\n.k444333kk.\n.k444332k..\n.k333322k..\n..kkkkkk...", { k: K, ...pano(OURO), w: BRANCO[0], g: BRANCO[1] }); g(t, x - 5, z - 2, "55544444332221\n.222222211111.", pano(ACO)); dedos(t, [x, z], P) },
  aurora: (t, [x, z], P) => { g(t, x - 4, z + 2, "....kk...\n...k..k..\n.5544433.\n..kkkkk..\n.kyyyyok.\n.kywwyok.\n.kywwyok.\n.kywwyok.\n.kyyyook.\n..kkkkk..\n.4443332.", { k: OURO[1], ...pano(OURO), y: "#f3d687", w: "#fff6d8", o: "#dba85a" }); dedos(t, [x, z], P) },
}
export const item = (t, nome, mao, P) => { if (!t.colo) ITENS[nome](t, mao, P) }

export const POVO = {
  // Seu Anselmo, pescador: gorro de la, barba branca, macacao e o peixe do dia.
  anselmo(t) { const P = PELE.clara, L = cabelo("#4d5266", "#8c93a4", "#bcc1c8", "#dfe0de", "#f8f6f0"), J = tons("#5d7f9c"), M = tons("#8d7355"), y = 9
    if (!t.colo) vara(t)
    perna(t, 56, M); sapato(t, 71, tons("#4c5264"), {})
    tronco(t, 34, 55, 8, J); const m = bracos(t, 34, 8, J, P, { manga: 11, fixo: "e" })
    frente(t, 26, 37, 41, 56, M); caixa(t, 26, 35, 2, 6, M[4]); caixa(t, 36, 35, 2, 6, M[2]); t.p(26, 41, OURO[5]); t.p(37, 41, OURO[4]); caixa(t, 29, 45, 6, 1, M[1]); caixa(t, 29, 46, 6, 4, M[3])
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#49708f", rugas: 1 }); g(t, 21, y + 10, "..Kcb............sbbaK.\n..KcS.............sbaK.\n..KcS.............sbaK.\n..KcSSccSSSSScbbS.sbaK.", { ...P, ...L }, 23)
    g(t, 21, y, C.GORRO, pano(tons("#a8433f")), 23); g(t, 21, y + 17, C.BARBA_LONGA, { ...P, ...L }, 23)
    if (!t.colo) { dedos(t, [16, 56], P); caixa(t, 18, 54, 3, 4, P.s) }
    item(t, "anselmo", m.d, P) },
  // Seu Lauro, da venda: risca de lado, bigode, oculos e avental verde.
  lauro(t) { const P = PELE.clara, L = cabelo("#454a5e", "#6b7186", "#949bab", "#b8bec8", "#dadddd"), y = 9, V = tons("#4c7a55")
    perna(t, 56, tons("#6d5648")); sapato(t, 79, BOTA)
    tronco(t, 34, 55, 8, LINHO); bracos(t, 34, 8, LINHO, P, { manga: 13 }); for (const x of [25, 38]) for (let j = 36; j < 55; j++) t.p(x, j, LINHO[2])
    frente(t, 27, 36, 39, 54, V); caixa(t, 27, 35, 1, 5, V[4]); caixa(t, 36, 35, 1, 5, V[2]); saia(t, 54, 70, 7.6, 8, V, { pregas: 3 }); cinto(t, 54, 8, V); caixa(t, 29, 60, 6, 1, V[1])
    pescoco(t, y + 21, P); g(t, 27, 33, "44.....332\n.544..332.\n..54..32..", pano(LINHO)); rosto(t, y, P, L, { oculos: OURO[4], rugas: 1, olho: "#4a6a86" }); cab(t, y + 1, C.RISCA, P, L); g(t, 21, y + 18, C.BIGODE, { ...P, ...L }, 23) },
  // Mestre Bras, ferreiro: o mais largo, barba ruiva e avental de couro.
  bras(t) { const P = PELE.bronze, L = cabelo("#3d1a24", "#66302c", "#944530", "#b85f37", "#d58449"), y = 9, A = tons("#7e5340"), J = tons("#8b8a92")
    perna(t, 56, tons("#5a5164"), { grossa: 1, abre: 1 }); sapato(t, 72, BOTA, { grossa: 1, abre: 1 })
    tronco(t, 33, 56, 10, J); const m = bracos(t, 33, 10, J, P, { larg: 6, manga: 9 })
    frente(t, 25, 38, 39, 56, A); caixa(t, 26, 34, 2, 5, A[4]); caixa(t, 36, 34, 2, 5, A[2]); saia(t, 55, 73, 9.6, 10, A, { pregas: 2.4 }); cinto(t, 54, 10, COURO, ACO)
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#3f3a4c" }); cab(t, y + 2, C.CURTO, P, L); g(t, 21, y + 17, C.BARBA, { ...P, ...L }, 23)
    item(t, "bras", m.e, P) },
  // Dra. Clara: cabelo rosa no ombro, jaleco e prancheta.
  clara(t) { const P = PELE.rosada, L = cabelo("#4d2140", "#7d3557", "#a94f70", "#cc7089", "#e59aa4"), y = 10, B = tons("#c4625f")
    perna(t, 57, tons("#5b6885")); sapato(t, 79, LINHO); tronco(t, 35, 57, 7, B, { acintura: 1 })
    casaco(t, 35, 71, 7, 2, LINHO, { abreEm: 53, abre: 0.09 }); const m = bracos(t, 35, 7, LINHO, P, { larg: 4 })
    caixa(t, 25, 59, 4, 1, LINHO[2]); caixa(t, 36, 59, 4, 1, LINHO[1])
    pescoco(t, y + 21, P); g(t, 26, 34, "444......333\n.544....332.\n..54....32..\n..44....22..", pano(LINHO)); for (let j = 0; j < 8; j++) { t.p(28 + (j > 5 ? 1 : 0), 36 + j, "#3a4156"); t.p(35 - (j > 5 ? 1 : 0), 36 + j, "#3a4156") } caixa(t, 34, 44, 2, 2, ACO[4])
    rosto(t, y, P, L, { olho: "#5b8a72", cilios: 1 }); cab(t, y + 1, C.LADO, P, L); solto(t, y, L, 28, { onda: 0.7 }); nuca(t, y, L); g(t, 37, y + 8, ".w.\nwrw\n.w.", { w: "#f8f4f0", r: "#b8433f" })
    item(t, "clara", m.d, P) },
  // Lena, dos moveis: trancas laranja, macacao e a regua.
  lena(t) { const P = PELE.rosada, L = cabelo("#5a2826", "#8f452d", "#bd6a38", "#db9050", "#efb878"), y = 10, V = tons("#7b9a62"), M = tons("#94584a")
    perna(t, 57, M); sapato(t, 74, COURO); tronco(t, 35, 56, 7, V, { acintura: 1 }); const m = bracos(t, 35, 7, V, P, { larg: 4, manga: 10 })
    frente(t, 27, 36, 42, 57, M); caixa(t, 27, 36, 2, 7, M[4]); caixa(t, 35, 36, 2, 7, M[2]); t.p(27, 42, OURO[5]); t.p(36, 42, OURO[4]); caixa(t, 29, 46, 6, 1, M[1])
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#64855a", cilios: 1 }); cab(t, y + 1, C.MEIO, P, L)
    for (const [x, l] of [[21, 0], [38, 1]]) { for (let k = 0; k < 6; k++) g(t, x, y + 14 + k * 3, l ? ".bbbaK\nbbbaaK\n.baaKK" : "Kdccb.\nKccbba\nKKbba.", L); g(t, x + 1, y + 32, l ? ".433.\n.332.\n.KbaK\n..KK." : ".554.\n.443.\n.KcbK\n..KK.", { ...L, ...pano(tons("#5f9490")) }) }
    nuca(t, y, L)
    item(t, "lena", m.d, P) },
  // Dalva, marceneira: lenco vermelho, macacao verde, cinto e serrote.
  dalva(t) { const P = PELE.bronze, L = cabelo("#2c1826", "#4a2632", "#6d3a3c", "#8d5147", "#ab6e58"), y = 9, J = tons("#8199b4"), V = tons("#5a7f5c")
    perna(t, 56, V); sapato(t, 73, COURO); tronco(t, 34, 55, 8, J, { acintura: 1 }); const m = bracos(t, 34, 8, J, P, { manga: 9 })
    frente(t, 26, 37, 41, 54, V); caixa(t, 26, 35, 2, 7, V[4]); caixa(t, 36, 35, 2, 7, V[2]); t.p(26, 41, OURO[5]); t.p(37, 41, OURO[4]); caixa(t, 29, 45, 6, 1, V[1]); cinto(t, 54, 8, COURO, OURO); g(t, 24, 56, "4433\n4332\n3322", pano(COURO))
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#6a4a38", cilios: 1 }); cab(t, y + 9, C.FRANJA_LENCO, P, L); g(t, 21, y + 1, C.LENCO, pano(tons("#b0483f")), 23); for (const [i, j] of [[7, 4], [12, 3], [9, 6], [15, 5]]) t.p(21 + i, y + j, "#efd9c8")
    item(t, "dalva", m.d, P) },
  // Dona Rosa: loira de coque, vestido azul florido, avental e cesta.
  rosa(t) { const P = PELE.rosada, L = cabelo("#5f3b2c", "#94683a", "#bf9450", "#dbb972", "#f0dca4"), y = 10, J = tons("#b8687c"), S = tons("#6f87ae")
    perna(t, 70, [0, P.T, P.t, P.s, P.S, P.S], { liso: 1 }); sapato(t, 80, COURO); tronco(t, 35, 54, 8, J, { acintura: 1 }); const m = bracos(t, 35, 8, J, P, { manga: 10 })
    saia(t, 54, 74, 8, 12, S, { pregas: 6, barra: tons("#4f638c"), barraN: 2 }); for (const [x, z] of [[22, 66], [25, 70], [21, 71], [40, 63], [42, 69], [39, 71]]) t.p(x, z, "#e8d6d8")
    frente(t, 27, 36, 40, 54, LINHO); caixa(t, 27, 36, 1, 4, LINHO[4]); caixa(t, 36, 36, 1, 4, LINHO[2]); saia(t, 55, 70, 6, 8, LINHO, { pregas: 3 }); cinto(t, 53, 8, LINHO)
    pescoco(t, y + 21, P); g(t, 27, 34, "444....333\n.544..332.", pano(LINHO)); rosto(t, y, P, L, { olho: "#5f86a8", rugas: 1, boca: "#a8424e" }); g(t, 21, y - 2, C.COQUE, L, 23); cab(t, y + 3, C.PRESO, P, L)
    item(t, "rosa", m.d, P) },
  // Tito: jovem, cabelo crespo, camisa laranja e lenco.
  tito(t) { const P = PELE.escura, L = cabelo("#1b1423", "#2f2029", "#4b3133", "#69463f", "#8a6352"), y = 8, J = tons("#c98148"), V = tons("#4f7563")
    perna(t, 55, V); sapato(t, 78, COURO); tronco(t, 33, 55, 7, J); bracos(t, 33, 7, J, P, { manga: 10 }); cinto(t, 53, 7, COURO, OURO); for (let j = 38; j < 53; j++) t.p(31, j, J[2])
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#5b3f34" }); cab(t, y, C.CRESPO, P, L); g(t, 25, y + 23, ".55444433322..\n.544443333222.\n..5444333322..\n....54332.....\n.....432......\n......2.......", pano(tons("#4f8f8c"))) },
  // Professora Iara: coque alto com lapis, oculos e casaco comprido.
  iara(t) { const P = PELE.rosada, L = cabelo("#4f3d58", "#81718f", "#aba0b4", "#cec5cf", "#ece6e8"), y = 10, V = tons("#8d6db0"), J = tons("#5f4788"), B = OURO
    sapato(t, 79, COURO); tronco(t, 35, 56, 7, V, { acintura: 1 }); saia(t, 55, 78, 7, 9, V, { pregas: 5 })
    casaco(t, 35, 77, 7, 3, J, { borda: B, abreEm: 54, abre: 0.17, barra: B }); const m = bracos(t, 35, 7, J, P, { larg: 4, punho: B })
    pescoco(t, y + 21, P); g(t, 28, 34, "55....33\n.54..32.", pano(LINHO)); g(t, 31, 37, "rR\nRR", { r: "#d0605f", R: "#a03d49" })
    rosto(t, y, P, L, { oculos: OURO[4], rugas: 1, olho: "#6f5fa0", boca: "#a0454f" }); g(t, 23, y - 5, "..................kr\n................44..\n..............43....", { k: K, r: "#c4655a", ...pano(OURO) }); g(t, 21, y - 4, C.COQUE, L, 23); g(t, 23, y - 1, "443...............\n...43.............", pano(OURO)); g(t, 28, y + 2, "44443322", pano(OURO)); cab(t, y + 3, C.PRESO, P, L)
    item(t, "iara", m.e, P) },
  // Lia: crianca, chuquinhas ruivas, macacao laranja e rede de borboleta.
  lia(t) { const P = PELE.bronze, L = cabelo("#3d1a26", "#6d2f30", "#984a38", "#b96a48", "#d6915f"), y = 26, M = tons("#cb8448")
    perna(t, 67, M, { abre: -1, liso: 1 }); sapato(t, 79, tons("#a8483f"), { abre: -1 }); tronco(t, 50, 66, 6, LINHO); const m = bracos(t, 50, 6, LINHO, P, { larg: 4, manga: 6, n: 15 })
    frente(t, 27, 36, 55, 67, M); caixa(t, 27, 51, 2, 5, M[4]); caixa(t, 35, 51, 2, 5, M[2]); t.p(27, 55, OURO[5]); t.p(36, 55, OURO[4]); caixa(t, 29, 58, 6, 1, M[1])
    const lac = { ...L, L: "#7fb0a8", l: "#4f8080" }; g(t, 16, y + 8, C.CHUQUINHA_E, lac); g(t, 40, y + 8, C.CHUQUINHA_D, lac)
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#5a3b30", cilios: 1 }); cab(t, y + 1, C.FRANJA, P, L)
    item(t, "lia", m.d, P) },
  // Seu Joca: calvo, bigode branco, cardiga azul e bengala.
  joca(t) { const P = PELE.rosada, L = cabelo("#5a6076", "#8c92a2", "#b9bec6", "#dcdedd", "#f6f4ef"), y = 15, J = tons("#61789f")
    perna(t, 60, tons("#6d5648")); sapato(t, 79, BOTA); tronco(t, 40, 60, 8, LINHO); casaco(t, 40, 61, 8, 3, J, { barra: tons("#4c5f82") }); const m = bracos(t, 40, 8, J, P, { n: 20 })
    for (const j of [45, 50, 55]) t.p(31, j, OURO[3]); caixa(t, 25, 54, 4, 1, J[1]); caixa(t, 35, 54, 4, 1, J[1])
    pescoco(t, y + 21, P); g(t, 28, 39, "54....32\n.44..32.\n...rR...\n...RR...", { ...pano(LINHO), r: "#b8534c", R: "#8c3a40" }); rosto(t, y, P, L, { rugas: 1, olho: "#5a7088" }); cab(t, y + 3, C.CALVO, P, L); g(t, 21, y + 18, C.BIGODE, { ...P, ...L }, 23)
    item(t, "joca", m.d, P) },
  // Nilo, taverneiro: bigodao, colete vinho, avental e a caneca.
  nilo(t) { const P = PELE.clara, L = cabelo("#231825", "#3a2630", "#59393b", "#784f49", "#976c5c"), y = 9, V = tons("#83404f"), A = tons("#c9bb9f", 0.4)
    perna(t, 56, tons("#544c62"), { grossa: 1 }); sapato(t, 79, BOTA, { grossa: 1 }); tronco(t, 33, 55, 9, LINHO); const m = bracos(t, 33, 9, LINHO, P, { larg: 5, manga: 14 })
    casaco(t, 34, 54, 9, 2, V); for (const j of [42, 46, 50]) t.p(29, j, OURO[4]); saia(t, 54, 72, 9, 9.6, A, { pregas: 3 }); cinto(t, 53, 9, A)
    pescoco(t, y + 21, P); g(t, 27, 32, "554....332\n.544..332.\n...kVVk...\n....VV....", { ...pano(LINHO), k: V[1], V: V[3] }); rosto(t, y, P, L, { olho: "#4e3a42" }); cab(t, y + 1, C.PRA_TRAS, P, L); g(t, 21, y + 18, C.BIGODAO, { ...P, ...L }, 23)
    item(t, "nilo", m.d, P) },
  // Seu Tiao, do sitio: chapeu de palha, barba grisalha, macacao e forcado.
  tiao(t) { const P = PELE.bronze, L = cabelo("#454a5c", "#6e7484", "#979ca8", "#bcbfc4", "#dcdcd8"), y = 9, V = tons("#6f9159"), M = tons("#5a7096")
    perna(t, 56, M, { grossa: 1 }); sapato(t, 69, COURO, { grossa: 1 }); tronco(t, 34, 55, 9, V); bracos(t, 34, 9, V, P, { manga: 14, fixo: "e" }); for (const j of [38, 42, 46]) for (let x = 17; x < 48; x++) if (t.tem(x, j) && (x < 25 || x > 38)) t.p(x, j, V[2])
    frente(t, 25, 38, 41, 56, M); caixa(t, 25, 35, 2, 7, M[4]); caixa(t, 37, 35, 2, 7, M[2]); t.p(25, 41, OURO[5]); t.p(38, 41, OURO[4]); caixa(t, 28, 45, 7, 1, M[1]); caixa(t, 28, 46, 7, 4, M[3])
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#4a4250", rugas: 1 }); cab(t, y + 11, C.NUCA_CHAPEU, P, L); g(t, 21, y + 17, C.BARBA, { ...P, ...L }, 23); g(t, 17, y, C.CHAPEU, { ...pano(tons("#cdaa66")), A: "#b8534c", B: "#8c3a40", C: "#5f2836" }, 31)
    if (!t.colo) { garfo(t); dedos(t, [15, 56], P); caixa(t, 17, 55, 2, 3, P.s) } },
  // Mascate Zuri: chapeu, tunica dourada e a mochila enorme.
  mascate(t) { const P = PELE.escura, L = cabelo("#1b1423", "#2f2029", "#48303a", "#654650", "#866470"), y = 10, J = tons("#cc9f52"), V = tons("#80405a"), Q = tons("#8a5a3e"), T = tons("#4f8f8c")
    for (let j = 36; j < 62; j++) { faixa(t, j, 17, 46, Q, j - 36); t.p(17, j, Q[1]); t.p(46, j, Q[1]) } for (let j = 28; j < 36; j++) { const e = j === 28 || j === 35 ? 2 : j === 29 || j === 34 ? 1 : 0; faixa(t, j, 14 + e, 49 - e, T, j) } for (const x of [18, 44]) caixa(t, x, 28, 2, 8, Q[2])
    perna(t, 57, V); sapato(t, 75, COURO); tronco(t, 35, 56, 7, J, { acintura: 1 }); saia(t, 54, 66, 7, 9, J, { pregas: 5, barra: V, barraN: 2 }); bracos(t, 35, 7, J, P, { larg: 5, punho: V }); cinto(t, 53, 7, V, OURO); for (const [x, k] of [[26, 4], [36, 2]]) caixa(t, x, 35, 2, 18, Q[k])
    pescoco(t, y + 21, P); g(t, 28, 34, "44....22\n.43..32.\n..4332..", pano(V)); rosto(t, y, P, L, { olho: "#5b3f34", cilios: 1, boca: "#7c3a40" }); cab(t, y + 11, C.NUCA_CHAPEU, P, L); solto(t, y, L, 28, { onda: 0.6 }); nuca(t, y, L); g(t, 17, y, C.CHAPEU, { ...pano(tons("#a5604a")), A: OURO[4], B: OURO[3], C: OURO[2] }, 31) },
  // Aurora: espirito; cabelo de folha, vestido de luar, coroa de flores e lanterna.
  aurora(t) { const P = PELE.rosada, L = cabelo("#23463f", "#38664d", "#568a59", "#7fae70", "#b2d197"), y = 9, B = tons("#dadfe6", 0.5), S = tons("#a5b4d6", 0.45)
    sapato(t, 81, LINHO); tronco(t, 34, 54, 7, B, { acintura: 1 }); const m = bracos(t, 34, 7, B, P, { larg: 4 }); saia(t, 53, 81, 7, 12, S, { pregas: 4, barra: B, barraN: 2 }); cinto(t, 52, 7, OURO); t.p(31, 52, "#c4556a"); t.p(32, 52, "#a03d56")
    for (const [x, z] of [[24, 68], [28, 73], [35, 65], [39, 74], [32, 77], [22, 76], [37, 70]]) t.p(x, z, "#eef2f6")
    pescoco(t, y + 21, P); rosto(t, y, P, L, { olho: "#4f9484", cilios: 1 }); cab(t, y + 1, C.MEIO, P, L); solto(t, y, L, 44, { onda: 0.34, amp: 0.9, larg: 1 }); nuca(t, y, L)
    for (let i = 0; i < 9; i++) { const x = 23 + i * 2, z = y + 7 - (i > 0 && i < 8 ? 1 : 0) - (i > 2 && i < 6 ? 1 : 0); t.p(x, z, i % 2 ? "#e8b0ba" : "#f4efe6"); t.p(x + 1, z, i % 2 ? "#c4708a" : "#ddc284"); t.p(x, z + 1, L.a); t.p(x + 1, z + 1, L.a) }
    item(t, "aurora", m.e, P) },
}
export const desenha = (n, pose) => { const t = new Quadro(pose); POVO[n](t); if (t.fimBraco) t.fimBraco(); return t.plano() }
const [saida, ...so] = process.argv.slice(2)
if (saida && process.argv[1].endsWith("povo.mjs")) { const ns = so.length ? so : Object.keys(POVO), col = Math.min(5, ns.length), z = +(process.env.ZOOM || 5), v = new Tela(W * col, H * Math.ceil(ns.length / col))
  for (let y = 0; y < v.h; y++) for (let x = 0; x < v.w; x++) v.p(x, y, "#ece7da")
  ns.forEach((n, i) => { const t = desenha(n); t.salva(`${saida}/${n}.png`); v.cola(t, i % col * W, (i / col | 0) * H) }); v.ampliada(z).salva(`${saida}/_todos.png`) }
