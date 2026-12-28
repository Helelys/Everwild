// Tito: retrato pintado. node tito.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, nariz, sorriso, sombreia } from "./rosto.mjs"
import { tons, pescoco, tronco, abas, face, sobrancelhas, cacho } from "./busto.mjs"
seed(113)
const P = { osso: "#e8b07c", luz: "#c4895a", base: "#a2694a", meio: "#844e3c", sombra: "#602f34", fundo: "#3e1828", linha: "#230c1c", rubor: "#c25444" }
const CAB = ["#170a18", "#3a2028", "#613a34", "#8e5c46", "#c08c64"], CAB_M = ["#140a18", "#2e1a24", "#4c2c2e", "#70483c", "#a07052"], CAB_S = ["#100816", "#241424", "#3a222a", "#573634", "#7e5646"], LEN = tons("#3f9e98")
const tom = (u) => u < -0.1 ? CAB : u < 0.4 ? CAB_M : CAB_S
pergaminho(); bola(264, 330, 190, 230, "#8a4f30", 0.27, 30)
pescoco(P, 1.15); tronco(tons("#eadfcf", "#ffffff"), { larg: 1.04, decote: 530 }); abas(tons("#ea8c36"), 0, 1.04)
for (const x of [214, 241, 268]) if (x === 241) for (const y of [548, 572]) { bola(x, y, 4.6, 4.6, "#4a2a30", 1, 0.8); bola(x - 1, y - 1, 3, 3, "#d8a868", 1, 0.8) }
// lenco turquesa
const len = [168, 452, 200, 446, 241, 466, 284, 446, 314, 452, 320, 476, 286, 498, 241, 510, 196, 498, 162, 476], mL = forma(len); mancha(len.map((v, i) => i % 2 ? v + 9 : v), "#2a1030", 0.5, 6)
enche(mL, LEN[2]); dentro(mL, () => { mancha([158, 470, 170, 446, 226, 462, 226, 484, 190, 490], LEN[3], 0.85, 7); mancha([270, 452, 326, 446, 326, 490, 250, 516], LEN[1], 0.85, 9); for (const p of [[172, 460, 206, 476, 241, 482], [178, 480, 210, 490, 241, 492], [312, 460, 276, 476, 241, 482], [306, 482, 274, 492, 245, 494]]) traco(p, 3.4, LEN[1], { alfa: 0.7 }); traco([176, 456, 208, 470, 236, 476], 3, LEN[4], { alfa: 0.7 }) }); contorno(len, 4, LEN[0])
for (const l of [[238, 500, 262, 508, 276, 546, 262, 556, 246, 534], [236, 500, 226, 516, 214, 552, 232, 560, 244, 532]]) { enche(forma(l), LEN[2]); dentro(forma(l), () => mancha([l[0] - 6, l[1], l[0] + 6, l[1], l[8], l[9], l[6], l[7]], LEN[3], 0.6, 5)); contorno(l, 3.4, LEN[0]) } bola(241, 500, 14, 12, LEN[0], 1, 0.8); bola(240, 499, 11, 9.4, LEN[2], 1, 1); bola(236, 495, 5, 3.6, LEN[4], 0.8, 1.6)
posiciona(5, 1.07, 240, 420, 0, 14)
enche(forma([146, 280, 134, 220, 146, 154, 190, 108, 241, 94, 294, 108, 338, 154, 350, 220, 336, 280]), sombreia("#4a2a2c", "#1c0e1e", 150, 180))
orelhas(P, 241, 88, 260, 0.95)
face(P, { hw: 86, q: 414, j: 0.7, oy: 282, bochecha: 0.45 })
olhos(P, [199, 284], 282, { iris: ["#1a0c12", "#5a3020", "#c0804a"], olha: 3, abre: 1.02, feliz: 0.45, t: 1.06 })
sobrancelhas([199, 284], 253, [CAB_M, CAB_S], { larg: 12, arco: 9 })
nariz(P, 241, 280, 330, 31, "#c05c48")
sorriso(P, 243, 366, 38, ["#4a1828", "#904a42", "#cc8268"], { abre: 1.12, batom: 0.7 })
traco([200, 344, 190, 356, 188, 372], 2, P.fundo, { alfa: 0.5 }); traco([286, 342, 297, 355, 299, 371], 2, P.fundo, { alfa: 0.6 })
// cabelo cacheado
mancha([150, 260, 162, 216, 200, 200, 241, 196, 286, 200, 322, 216, 334, 260, 340, 180, 241, 130, 142, 180], P.fundo, 0.5, 7)
enche(forma([148, 284, 152, 236, 168, 208, 206, 194, 241, 190, 278, 194, 314, 208, 330, 236, 334, 284, 350, 226, 342, 156, 298, 108, 241, 92, 184, 108, 142, 156, 132, 226]), sombreia("#4a2a2c", "#1c0e1e", 150, 180))
const pos = []; for (const [r, n, cy] of [[100, 15, 206], [82, 13, 200], [62, 10, 194], [40, 7, 186], [18, 4, 176], [50, 6, 178]]) for (let i = 0; i < n; i++) { const a = Math.PI + (i + 0.5) / n * Math.PI, x = 241 + Math.cos(a) * r, y = cy + Math.sin(a) * r * 0.98; pos.push([x, y]) }
for (let i = 0; i < 11; i++) { const u = i / 5 - 1; pos.push([241 + u * 82, 194 + u * u * 24]) } for (const d of [-1, 1]) for (let i = 0; i < 4; i++) pos.push([241 + d * (90 - i % 2 * 6), 222 + i * 17])
for (const [x, y] of pos) cacho(x + rnd(-3, 3), y + rnd(-3, 3), rnd(14, 18), tom((x - 241) / 100), rnd(0, 6.28))
acabamento(11000, [[...onde(199, 282), 36], [...onde(284, 282), 36], [...onde(243, 376), 32]]); salva(process.argv[2] ?? "tito.png")
