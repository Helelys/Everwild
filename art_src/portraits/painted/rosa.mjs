// Dona Rosa: retrato pintado. node rosa.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, narizinho, sorriso, sombreia, rugas } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, macacao, face, sobrancelhas, coque } from "./busto.mjs"
seed(103)
const P = { osso: "#fff0dc", luz: "#ffd6b8", base: "#f6b898", meio: "#e2907c", sombra: "#c26466", fundo: "#8a3048", linha: "#48142c", rubor: "#f06468" }
const CAB = ["#7a4a1c", "#c08a34", "#f2ca62", "#ffe79c", "#fffbe0"], CAB_M = ["#6c3c20", "#a8702c", "#dcae4c", "#f6d67c", "#fff2bc"], CAB_S = ["#54281f", "#84502a", "#b4823a", "#d8ac58", "#f4d692"]
pergaminho(); bola(264, 330, 195, 230, "#8a4f30", 0.27, 30)
pescoco(P, 1.1)
tronco(tons("#dc6a84"), { larg: 1.03, decote: 520, fn: () => { for (let i = 0; i < 40; i++) { const x = rnd(20, 460), y = rnd(462, 580); for (let k = 0; k < 5; k++) { const a = k / 5 * 6.28; bola(x + Math.cos(a) * 3.4, y + Math.sin(a) * 3.4, 2.5, 2.5, "#ffe4e4", 0.85, 0.7) } bola(x, y, 1.8, 1.8, "#f2c24c", 1, 0.5) } } })
macacao(tons("#efe4d4", "#ffffff"), { topo: 540, botao: "#e8606c" }); colarinho(tons("#fbf2e4", "#ffffff"))
// camafeu
bola(241, 512, 14, 16, "#5e2a1c", 1, 0.8); bola(240, 511, 12, 14, "#dba040", 1, 1); bola(241, 512, 9, 11, "#4f74c0", 1, 1); bola(238, 507, 4, 4, "#dcecff", 0.9, 1.5)
posiciona(-3, 1.07, 240, 420, 0, 12)
coque(140, 362, 44, 39, CAB_M)
enche(forma([148, 340, 138, 250, 150, 176, 241, 112, 332, 176, 344, 250, 334, 340]), sombreia("#c0903c", "#5c3024", 160, 160))
orelhas(P, 241, 86, 266, 0.85)
face(P, { hw: 90, q: 414, j: 0.5, oy: 284, bochecha: 0.7 })
rugas(P, [[[160, 290, 168, 294, 175, 293], 1.5], [[161, 300, 169, 301, 176, 298], 1.4], [[322, 290, 314, 294, 307, 293], 1.5], [[321, 300, 313, 301, 306, 298], 1.4], [[206, 338, 194, 352, 189, 370], 2.3], [[276, 338, 289, 352, 294, 370], 2.3], [[184, 312, 200, 317, 216, 311], 1.5], [[266, 311, 283, 317, 299, 312], 1.5], [[206, 222, 238, 217, 272, 222], 1.4]])
olhos(P, [198, 284], 284, { iris: ["#20406e", "#4c8cc8", "#b8e6fa"], olha: 0, abre: 0.98, feliz: 0.8, cilios: 0.6, t: 1.02 })
sobrancelhas([198, 284], 255, [CAB_S, CAB_S], { larg: 7, arco: 11 })
narizinho(P, 241, 327, 1.12); sorriso(P, 241, 361, 35, ["#8a1c34", "#cc3248", "#ff948c"], { abre: 1, batom: 1 })
mancha([152, 296, 162, 246, 196, 220, 230, 192, 280, 216, 320, 246, 332, 296, 340, 200, 241, 140, 142, 200], P.sombra, 0.45, 8)
enche(forma([140, 320, 146, 256, 170, 222, 204, 204, 228, 176, 268, 200, 312, 224, 336, 262, 340, 320, 356, 246, 344, 170, 300, 116, 241, 98, 180, 116, 140, 170, 126, 246]), sombreia("#e0b450", "#80502c", 170, 160))
for (const [a, l, c] of [[0, 40, CAB_S], [1, 38, CAB_S], [2, 34, CAB_M], [3, 28, CAB_M]]) mecha([226, 110 + a * 20, 284 - a * 4, 112 + a * 22, 336 - a * 8, 170 + a * 16, 346 - a * 8, 246 + a * 6, 330 - a * 2, 322 - a * 16], l, c, { fios: 11, ini: 0.35, fim: 0.1, luz: 0.95, meio: 0.42 })
for (const [a, l, c] of [[0, 38, CAB_M], [1, 36, CAB], [2, 32, CAB], [3, 26, CAB]]) mecha([228, 110 + a * 20, 180 + a * 4, 118 + a * 22, 142 + a * 7, 176 + a * 15, 136 + a * 7, 250 + a * 4, 152 + a * 2, 324 - a * 16], l, c, { fios: 11, ini: 0.35, fim: 0.1, luz: 1, meio: 0.42 })
mecha([228, 106, 244, 94, 264, 92, 280, 100], 10, CAB, { fios: 3, luz: 1 })
for (const [x, y] of [[148, 338], [334, 338]]) { bola(x, y, 6.6, 6.6, "#5e2a1c", 1, 0.8); bola(x, y, 5, 5, "#f6ead8", 1, 1); bola(x - 1.5, y - 1.8, 1.7, 1.7, "#fff", 1, 0.6) }
// rosa no cabelo
for (const [x, y, r, c] of [[318, 206, 22, "#a82848"], [312, 202, 17, "#d84a62"], [318, 206, 12, "#f07a80"], [316, 204, 6, "#b82e4c"]]) { bola(x, y, r + 1.6, r + 1.6, "#5a1030", 1, 0.8); bola(x, y, r, r, c, 1, 1.4) } traco([302, 200, 310, 190, 324, 190, 334, 202], 3, "#ffb0a8", { alfa: 0.8 }); traco([306, 214, 316, 220, 330, 214], 2.6, "#7a1838", { alfa: 0.8 })
for (const l of [[336, 222, 348, 218, 362, 230, 350, 236], [302, 226, 300, 242, 288, 250, 290, 234]]) { enche(forma(l), "#5ea04c"); contorno(l, 2.8, "#1c3a24") }
acabamento(11000, [[...onde(198, 284), 34], [...onde(284, 284), 34], [...onde(241, 370), 30]]); salva(process.argv[2] ?? "rosa.png")
