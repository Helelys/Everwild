// Fazendeiro Tiao: retrato pintado. node tiao.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, nariz, rugas, poros } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, macacao, face, sobrancelhas, bigode, barba, chapeu } from "./busto.mjs"
seed(149)
const P = { osso: "#f2ba84", luz: "#de9a64", base: "#c27a4a", meio: "#a25a3c", sombra: "#7a3634", fundo: "#521e2c", linha: "#321020", rubor: "#cc4e3c" }
const CAB = ["#565068", "#8a8a9e", "#c0c2c8", "#eceee8", "#ffffff"], CAB_M = ["#48405e", "#74728c", "#a4a6b4", "#d2d4d6", "#f6f6f2"], CAB_S = ["#383050", "#585474", "#80809a", "#a8aabc", "#d6d8de"]
const tom = (u) => u < -0.05 ? CAB : u < 0.45 ? CAB_M : CAB_S
pergaminho(); bola(264, 330, 205, 235, "#8a4f30", 0.28, 30)
pescoco(P, 1.2)
tronco(tons("#72ae50"), { larg: 1.06, decote: 520, fn: (x) => { for (let i = 0; i < 9; i++) for (const d of [-1, 1]) { const o = i * 24; traco([241 + d * (80 + o), 446 + o * 0.3, 241 + d * (94 + o * 1.04), 510 + o * 0.2, 241 + d * (90 + o), 604], 7, "#3c7a3c", { alfa: 0.7, ini: 1, fim: 1 }) } for (let i = 0; i < 7; i++) traco([20, 476 + i * 22, 130, 462 + i * 22, 241, 476 + i * 22, 352, 462 + i * 22, 462, 476 + i * 22], 5, "#3c7a3c", { alfa: 0.45, ini: 1, fim: 1 }) } })
colarinho(tons("#8cc266"), 0, 1.15); macacao(tons("#4c6cb4"), { larg: 1.08, topo: 534 })
posiciona(-3, 1.04, 240, 420, 0, 14)
for (const d of [-1, 1]) for (let i = 0; i < 5; i++) { const X = (x) => 241 + d * x; mecha([X(82 + i % 2 * 5), 222 + i * 14, X(100 + i % 3 * 4), 232 + i * 15, X(106 - i % 2 * 4), 256 + i * 14, X(94 + i % 3 * 4), 280 + i * 13], 18, d < 0 ? CAB : CAB_S, { fios: 5, luz: 0.9 }) }
orelhas(P, 241, 90, 262, 1)
face(P, { hw: 90, q: 416, j: 0.6, oy: 286, bochecha: 0.6, sombraTopo: 0.75 }); poros(P, 70, 164, 230, 318, 350)
rugas(P, [[[156, 290, 165, 295, 173, 294], 1.8], [[157, 302, 166, 304, 174, 301], 1.7], [[326, 290, 317, 295, 309, 294], 1.8], [[325, 302, 316, 304, 308, 301], 1.7], [[180, 312, 200, 319, 218, 312], 2], [[264, 312, 284, 319, 302, 312], 2], [[206, 338, 190, 350, 182, 366], 2.6], [[277, 338, 294, 350, 302, 366], 2.6], [[233, 250, 231, 260, 234, 268], 2.2], [[249, 250, 251, 260, 248, 268], 2.2]])
olhos(P, [199, 284], 286, { iris: ["#1c1626", "#5a4a58", "#b8a490"], olha: 3, abre: 0.84, feliz: 0.8 })
nariz(P, 241, 282, 338, 36, "#d4604a")
barba(tom, { topo: 316, comp: 0.92 }); bigode(P, [CAB, CAB_M], 380, { t: 0.98 })
sobrancelhas([199, 284], 256, [CAB, CAB_M], { grossa: 1.05 })
// palhinha no canto da boca
for (const [l, c] of [[6, "#5a3a1c"], [3.4, "#ecc860"]]) traco([268, 394, 308, 402, 356, 392, 394, 370], l, c, { ini: 1, fim: 0.6 })
for (const [x, y, a] of [[376, 382, -14], [386, 376, -15], [396, 368, -13], [382, 380, 10], [392, 374, 12]]) { mecha([x, y, x + 8, y + a * 0.6, x + 16, y + a], 6, ["#6a4420", "#b8862c", "#ecc458", "#ffe898", "#fffbd8"], { fios: 0, luz: 1 }) }
chapeu(tons("#e6bc5c"), tons("#c83e3c"), { y: 206, aba: 186, palha: 1, copa: 96 })
acabamento(11000, [[...onde(199, 286), 34], [...onde(284, 286), 34], [...onde(241, 392), 22]]); salva(process.argv[2] ?? "tiao.png")
