// Seu Joca: retrato pintado. node joca.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, nariz, rugas, poros } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, abas, face, sobrancelhas, bigode } from "./busto.mjs"
seed(127)
const P = { osso: "#ffe6cc", luz: "#fbcbaa", base: "#efae8e", meio: "#d98a74", sombra: "#b65f5c", fundo: "#803040", linha: "#46142a", rubor: "#ea6a62" }
const CAB = ["#6e6480", "#a6a4ba", "#dcdce2", "#f8f8f4", "#ffffff"], CAB_M = ["#5c5274", "#8c8aa6", "#c2c2d0", "#e6e6e8", "#fdfdfa"], CAB_S = ["#4a4066", "#6e6a8c", "#9e9cb6", "#c8c8d4", "#ececf0"], CAR = tons("#5c7cc0"), VER = tons("#cc4040")
pergaminho(); bola(262, 340, 180, 220, "#8a4f30", 0.27, 30)
pescoco(P, 1.05, 6); tronco(CAR, { larg: 0.98, y: 8, decote: 530 })
const cam = [184, 454, 200, 500, 241, 530, 282, 500, 298, 454, 318, 500, 300, 604, 182, 604, 164, 500]; enche(forma(cam), "#f4ecdf"); dentro(forma(cam), () => { mancha([160, 480, 200, 490, 224, 604, 170, 604], "#ffffff", 0.8, 9); mancha([270, 520, 310, 480, 320, 604, 256, 604], "#a796b2", 0.7, 12); traco([241, 530, 242, 604], 2.6, "#8a7a98", { ini: 1, fim: 1 }) })
abas(CAR, 8, 0.98)
for (const d of [-1, 1]) for (let i = 0; i < 9; i++) { const y = 476 + i * 14; traco([241 + d * (40 - Math.min(10, i * 2)), y, 241 + d * (54 - Math.min(10, i * 2)), y + 3], 2.4, d < 0 ? CAR[4] : CAR[2], { alfa: 0.55 }) }
for (const y of [540, 574]) { bola(222, y, 6.6, 6.6, "#4a2020", 1, 0.8); bola(222, y - 0.5, 5, 5, "#e0a848", 1, 1); bola(220, y - 2, 1.8, 1.6, "#fff6cc", 1, 0.6) }
colarinho(tons("#f8f0e4", "#ffffff"), 6)
// gravatinha vermelha
for (const d of [-1, 1]) { const X = (x) => 241 + d * x, g = [X(6), 520, X(26), 502, X(52), 500, X(56), 520, X(50), 542, X(26), 538], m = forma(g); enche(m, d < 0 ? VER[2] : VER[1]); dentro(m, () => { mancha([X(20), 504, X(52), 500, X(50), 516, X(22), 518], d < 0 ? VER[3] : VER[2], 0.8, 5); traco([X(8), 521, X(28), 516, X(42), 520], 3, VER[0], { alfa: 0.6 }) }); contorno(g, 3.4, VER[0]) } bola(241, 520, 12, 13, VER[0], 1, 0.8); bola(240.5, 519.5, 9.4, 10.4, VER[2], 1, 1); bola(237, 515, 4, 4, VER[4], 0.8, 2)
posiciona(-6, 1.06, 240, 430, -2, 22)
// calva
for (const d of [-1, 1]) for (let i = 0; i < 6; i++) { const X = (x) => 241 + d * x; mecha([X(80 + i % 2 * 4), 212 + i * 13, X(102 + i % 3 * 4), 214 + i * 14, X(112 - i % 2 * 5), 238 + i * 14, X(96 + i % 3 * 7), 262 + i * 14], 22, d < 0 ? CAB : CAB_S, { fios: 6, luz: 0.9 }) }
orelhas(P, 241, 88, 262, 1.1)
const cal = [152, 260, 146, 200, 160, 146, 198, 112, 241, 102, 286, 112, 324, 146, 338, 200, 331, 260, 241, 290], mC = forma(cal); enche(mC, P.base)
traco([151, 250, 146, 200, 160, 146, 198, 112, 241, 102, 286, 112, 324, 146, 338, 200, 333, 250], 3.4, P.linha, { ini: 0.4, fim: 0.4 })
face(P, { hw: 86, q: 414, j: 0.45, oy: 284, bochecha: 0.65 })
// a calva cobre a emenda com o rosto
dentro(mC, () => { mancha([140, 90, 344, 90, 340, 216, 241, 226, 144, 216], P.base, 1, 9); mancha([148, 250, 150, 160, 200, 108, 246, 104, 236, 180, 220, 250], P.luz, 0.9, 18); mancha([290, 104, 344, 150, 344, 260, 292, 260, 306, 180], P.meio, 0.85, 16); mancha([320, 140, 346, 180, 340, 260, 318, 250], P.sombra, 0.6, 9); bola(208, 146, 34, 18, P.osso, 0.95, 12); bola(202, 140, 15, 7, "#fffdf4", 0.9, 5); for (const [x, y] of [[276, 146], [290, 160], [262, 132], [298, 142]]) bola(x, y, 4.4, 3, P.meio, 0.6, 2) })
poros(P, 40, 168, 190, 312, 350)
rugas(P, [[[184, 208, 212, 200, 241, 205, 272, 199, 300, 207], 2.2], [[190, 224, 214, 217, 241, 221, 270, 216, 294, 223], 2.2], [[200, 192, 224, 186, 246, 189, 268, 185, 286, 191], 1.8], [[156, 288, 165, 293, 173, 292], 1.8], [[157, 300, 166, 302, 174, 299], 1.7], [[326, 288, 317, 293, 309, 292], 1.8], [[325, 300, 316, 302, 308, 299], 1.7], [[178, 312, 198, 320, 218, 312], 2.2], [[182, 322, 200, 329, 216, 322], 1.7], [[264, 312, 284, 320, 304, 312], 2.2], [[266, 322, 284, 329, 300, 322], 1.7], [[206, 340, 188, 354, 180, 378], 2.8], [[277, 340, 296, 354, 303, 378], 2.8]])
olhos(P, [199, 284], 286, { iris: ["#26304a", "#5a7698", "#b8d4e0"], olha: -1, abre: 0.84, feliz: 0.9 })
nariz(P, 241, 282, 338, 36, "#f0705e"); bigode(P, [CAB, CAB_M], 374, { t: 0.98, dentes: 1 })
sobrancelhas([199, 284], 252, [CAB, CAB_M], { grossa: 1.12 })
for (const p of [[236, 104, 232, 88, 240, 76, 252, 74], [246, 103, 250, 90, 262, 84, 270, 88]]) mecha(p, 5, CAB_M, { fios: 0, luz: 1 })
acabamento(11000, [[...onde(199, 286), 34], [...onde(284, 286), 34], [...onde(241, 385), 24]]); salva(process.argv[2] ?? "joca.png")
