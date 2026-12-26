// Marceneira Dalva: retrato pintado. node dalva.mjs <saida.png>
import { seed, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, narizinho, sorriso, sombreia, rugas } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, macacao, face, sobrancelhas, coque } from "./busto.mjs"
seed(97)
const P = { osso: "#f8cc98", luz: "#e8a870", base: "#d08a56", meio: "#b26a44", sombra: "#883e3a", fundo: "#5c2030", linha: "#351022", rubor: "#d8604c" }
const CAB = ["#38101f", "#642233", "#943c46", "#be6058", "#eca080"], CAB_S = ["#280c20", "#481a30", "#6c2a3c", "#92444a", "#bc6e60"], LEN = tons("#cc3c3c")
pergaminho(); bola(264, 330, 190, 230, "#8a4f30", 0.27, 30)
pescoco(P, 1.15); tronco(tons("#8cacd8"), { larg: 1.05, decote: 520 }); colarinho(tons("#a8c4e8"), 0, 1.05); macacao(tons("#4c8c50"), { larg: 1.05, topo: 534 })
posiciona(3, 1.07, 240, 420, 0, 12)
// coque baixo e cabelo de tras
coque(340, 356, 38, 34, CAB_S)
enche(forma([150, 330, 144, 250, 154, 180, 241, 120, 328, 180, 338, 250, 334, 340]), sombreia("#742c3a", "#34122a", 160, 160))
orelhas(P, 241, 84, 262, 0.9)
face(P, { hw: 86, q: 411, j: 0.55, oy: 284 })
rugas(P, [[[164, 292, 171, 295, 178, 294], 1.4], [[318, 292, 311, 295, 304, 294], 1.4], [[208, 340, 198, 352, 194, 366], 1.9], [[274, 340, 285, 352, 289, 366], 1.9]])
olhos(P, [200, 283], 284, { iris: ["#33180f", "#844a22", "#eab060"], olha: 3, abre: 0.98, feliz: 0.35, cilios: 0.6, t: 1.04 })
sobrancelhas([200, 283], 256, [CAB, CAB_S], { larg: 10, arco: 9 })
narizinho(P, 241, 328, 1.12); sorriso(P, 242, 364, 32, ["#6a1e30", "#ac4448", "#e88c7c"], { abre: 0.8, batom: 0.8 })
// serragem na bochecha
for (const [x, y] of [[176, 336], [184, 344], [170, 346], [192, 338]]) traco([x, y, x + 5, y - 3], 2.4, "#ffe2a8", { alfa: 0.85 })
// franja e lados
mancha([152, 290, 164, 244, 200, 226, 241, 222, 290, 228, 322, 250, 332, 290, 338, 200, 241, 160, 144, 200], P.fundo, 0.4, 7)
for (const d of [-1, 1]) { const X = (x) => 241 + d * x; for (const [a, l] of [[0, 20], [1, 17]]) mecha([X(84 - a * 6), 200, X(97 - a * 5), 240, X(94 - a * 4), 286, X(86 - a * 3), 326 - a * 14], l, d < 0 ? CAB : CAB_S, { fios: 6, luz: 0.95 }) }
for (const [p, l, c] of [[[262, 182, 210, 184, 172, 208, 152, 256], 32, CAB], [[266, 186, 222, 196, 190, 220, 170, 252], 28, CAB], [[258, 184, 296, 188, 322, 212, 332, 258], 30, CAB_S], [[256, 188, 284, 198, 304, 218, 312, 244], 24, CAB_S], [[264, 190, 240, 206, 224, 224, 222, 240], 17, CAB]]) mecha(p, l, c, { fios: 9, ini: 0.4, fim: 0.03, luz: 1 })
// lenco vermelho de bolinhas
const len = [140, 232, 142, 178, 168, 132, 210, 108, 252, 102, 298, 114, 330, 144, 343, 190, 342, 234, 318, 206, 284, 190, 241, 184, 196, 190, 164, 208], mL = forma(len)
enche(mL, LEN[2]); dentro(mL, () => { mancha([136, 230, 140, 160, 190, 108, 240, 104, 214, 150, 180, 200], LEN[3], 0.8, 14); mancha([290, 100, 350, 150, 350, 240, 300, 210, 292, 160], LEN[1], 0.85, 14)
  for (const [x, y] of [[160, 178], [180, 146], [186, 184], [212, 124], [214, 162], [240, 142], [244, 174], [270, 122], [274, 160], [300, 140], [304, 178], [326, 168], [328, 204], [152, 208]]) { bola(x, y, 5.6, 5, "#fff0d8", 0.95, 0.8) }
  for (const p of [[296, 122, 250, 150, 200, 196], [300, 126, 280, 156, 276, 190], [292, 118, 230, 122, 160, 170], [306, 128, 322, 160, 334, 210]]) traco(p, 4, LEN[1], { alfa: 0.55 }) }); contorno(len, 4.6, LEN[0])
for (const l of [[300, 122, 318, 86, 346, 70, 352, 92, 332, 116], [304, 128, 344, 116, 372, 126, 360, 146, 324, 142]]) { const m = forma(l); enche(m, LEN[2]); dentro(m, () => { mancha([l[0], l[1], l[2], l[3], l[4], l[5], l[0] + 20, l[1]], LEN[3], 0.7, 5); traco([l[0], l[1], (l[4] + l[0]) / 2, (l[5] + l[1]) / 2 + 4, l[4], l[5]], 4, LEN[1], { alfa: 0.8 }); bola(l[6] - 8, l[7] - 4, 4.4, 4, "#fff0d8", 0.9, 0.8) }); contorno(l, 3.8, LEN[0]) }
bola(303, 126, 12, 11, LEN[0], 1, 0.8); bola(302, 125, 9.4, 8.6, LEN[2], 1, 1); bola(299, 121, 4, 3, LEN[4], 0.8, 1.5)
// lapis na orelha
traco([134, 296, 160, 262, 178, 238], 10, "#4a2018", { ini: 1, fim: 1 }); traco([134, 296, 160, 262, 178, 238], 7, "#eaa83a", { ini: 1, fim: 1 }); traco([133, 294, 158, 261, 176, 237], 2.4, "#ffe69a", { ini: 1, fim: 1 }); traco([176, 241, 187, 226], 7, "#f6d6a4", { ini: 1, fim: 0.2 }); traco([183, 232, 188, 225], 3, "#33203a", { ini: 1, fim: 0.4 })
acabamento(11000, [[...onde(200, 284), 34], [...onde(283, 284), 34], [...onde(242, 372), 26]]); salva(process.argv[2] ?? "dalva.png")
