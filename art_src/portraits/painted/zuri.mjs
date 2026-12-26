// Mascate Zuri: retrato pintado. node zuri.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, narizinho, sorriso, sombreia, fioDeOuro } from "./rosto.mjs"
import { tons, pescoco, tronco, face, sobrancelhas, chapeu } from "./busto.mjs"
seed(163)
const P = { osso: "#dca070", luz: "#b67a50", base: "#925a40", meio: "#754236", sombra: "#542a32", fundo: "#361626", linha: "#1e0a1a", rubor: "#b84a44" }
const CAB = ["#160a18", "#3c2030", "#663a3e", "#96604e", "#cc9470"], CAB_M = ["#140a18", "#2e1a28", "#4e2c34", "#764844", "#a87460"], CAB_S = ["#100816", "#241424", "#3c222c", "#5a3638", "#84564c"], OUR = tons("#ecb840"), VIN = tons("#93304e"), TUR = tons("#4aa49a"), COU = tons("#8a5836")
pergaminho(); bola(264, 330, 200, 235, "#8a4f30", 0.27, 30)
// rolo de manta e mochila nas costas
const mo = [70, 440, 90, 400, 160, 386, 322, 386, 392, 400, 412, 440, 414, 604, 68, 604]; enche(forma(mo), COU[2]); dentro(forma(mo), () => { mancha([60, 440, 90, 392, 170, 384, 150, 604, 60, 604], COU[3], 0.6, 14); mancha([330, 384, 420, 410, 420, 604, 340, 604], COU[1], 0.8, 14) }); contorno(mo, 4.4, COU[0])
const ro = [30, 386, 40, 350, 80, 340, 241, 334, 402, 340, 442, 350, 452, 386, 440, 424, 400, 434, 241, 428, 82, 434, 42, 424]; enche(forma(ro), TUR[2]); dentro(forma(ro), () => { mancha([26, 380, 50, 338, 241, 330, 210, 372, 60, 380], TUR[3], 0.8, 10); mancha([30, 410, 241, 404, 456, 410, 440, 444, 40, 444], TUR[1], 0.8, 10); for (const x of [104, 122, 362, 380]) traco([x, 334, x - 5, 384, x, 438], 7, x % 4 ? OUR[2] : VIN[2], { alfa: 0.9, ini: 1, fim: 1 }) }); contorno(ro, 4.4, TUR[0])
for (const d of [-1, 1]) { const x = 241 + d * 200; bola(x, 387, 17, 34, TUR[0], 1, 0.8); bola(x, 387, 14, 30, TUR[d < 0 ? 3 : 1], 1, 1); for (const r of [0.66, 0.34]) { bola(x, 387, 14 * r + 1.6, 30 * r + 1.6, TUR[0], 0.7, 0.8); bola(x, 387, 14 * r, 30 * r, TUR[d < 0 ? 2 : 1], 1, 0.8) } }
const cabe = () => posiciona(5, 1.03, 240, 420, 0, 16)
cabe()
for (const d of [-1, 1]) for (let i = 4; i >= 0; i--) { const X = (x) => 241 + d * x; mecha([X(62 + i * 6), 250, X(82 + i * 7), 316, X(68 + i * 9), 376, X(88 + i * 9), 424, X(76 + i * 11), 470 - i * 4], 30, d < 0 ? CAB_M : CAB_S, { fios: 7, luz: 0.8 }) }
posiciona()
pescoco(P, 1)
tronco(OUR, { decote: 540, fn: () => { for (let i = 0; i < 8; i++) for (const d of [-1, 1]) { const x = 241 + d * (110 + i * 14), y = 500 + (i % 2) * 34; traco([x - 6, y, x, y - 8, x + 6, y, x, y + 8, x - 6, y], 2.4, VIN[2], { alfa: 0.75, ini: 1, fim: 1 }) } } })
// gola vinho bordada
const go = [172, 446, 190, 446, 212, 500, 241, 540, 270, 500, 292, 446, 312, 448, 300, 512, 241, 578, 182, 512]; enche(forma(go), VIN[2]); dentro(forma(go), () => { mancha([168, 444, 188, 444, 226, 560, 190, 530], VIN[3], 0.7, 7); mancha([256, 540, 290, 470, 320, 446, 310, 520, 250, 580], VIN[1], 0.8, 8); for (let i = 0; i < 9; i++) for (const d of [-1, 1]) { const t = i / 9, x = 241 + d * (58 - t * 50), y = 462 + t * 92; bola(x, y, 3.2, 3.2, OUR[d < 0 ? 3 : 2], 1, 0.7) } }); contorno(go, 3.4, VIN[0])
for (const d of [-1, 1]) { const p = [241 + d * 128, 462, 241 + d * 100, 456, 241 + d * 96, 530, 241 + d * 104, 604, 241 + d * 132, 604, 241 + d * 126, 530]; enche(forma(p), d < 0 ? COU[2] : COU[1]); dentro(forma(p), () => mancha([p[0], p[1], p[2] + d * 12, p[3], p[4] + d * 12, p[5], p[10], p[11]], d < 0 ? COU[3] : COU[2], 0.7, 5)); contorno(p, 3.6, COU[0]) }
fioDeOuro([198, 452, 214, 482, 241, 498, 268, 482, 284, 452], 3); bola(241, 508, 10, 11, "#5e2a1c", 1, 0.8); bola(240.5, 507.5, 8, 9, "#4ab4a4", 1, 1); bola(238, 504, 3, 3, "#eafff4", 0.95, 1)
cabe()
enche(forma([148, 330, 140, 250, 160, 190, 241, 170, 322, 190, 342, 250, 334, 330]), sombreia("#4a2a34", "#1a0c1c", 150, 180))
orelhas(P, 241, 81, 266, 0.85)
face(P, { hw: 83, q: 410, j: 0.25, oy: 286, bochecha: 0.45, sombraTopo: 0.75 })
olhos(P, [200, 282], 286, { iris: ["#1c0c14", "#6a3a22", "#dc9c4e"], olha: -3, abre: 1.04, feliz: 0.45, cilios: 1, t: 1.08 })
sobrancelhas([200, 282], 258, [CAB_M, CAB_S], { larg: 9, arco: 11 })
narizinho(P, 241, 330, 1.15); sorriso(P, 242, 365, 34, ["#4e142c", "#a43c4a", "#e88880"], { abre: 0.95, batom: 1.2 })
// cabelo ondulado dos lados
for (const d of [1, -1]) { const X = (x) => 241 + d * x, c = d < 0 ? CAB : CAB_S; for (const [a, l] of [[0, 34], [1, 32], [2, 26]]) mecha([X(52 - a * 6), 204, X(86 - a * 3), 236 + a * 4, X(100 - a * 6), 300, X(86 - a * 2), 354, X(104 - a * 8), 406, X(92 - a * 5), 452 - a * 8], l, a === 2 && d > 0 ? CAB_M : c, { fios: 9, ini: 0.4, fim: 0.04, luz: d < 0 ? 1 : 0.9, meio: 0.42 }) }
mecha([230, 214, 206, 226, 184, 244, 172, 272], 18, CAB, { fios: 5, luz: 1 }); mecha([252, 214, 276, 226, 296, 242, 310, 268], 17, CAB_M, { fios: 5 })
for (const d of [-1, 1]) { const x = 241 + d * 84; fioDeOuro([x, 328, x - 13, 342, x - 9, 360, x + 4, 364, x + 14, 352, x + 11, 336], 4.4, true) }
chapeu(tons("#b8623e"), OUR, { y: 206, aba: 184, copa: 92 })
// pena na fita
mecha([326, 206, 348, 164, 354, 124, 340, 88], 24, TUR, { fios: 9, luz: 1, ini: 0.3 }); traco([326, 208, 347, 164, 352, 126, 341, 92], 2, "#fff6dc", { alfa: 0.85 })
acabamento(11000, [[...onde(200, 286), 36], [...onde(282, 286), 36], [...onde(242, 373), 28]]); salva(process.argv[2] ?? "zuri.png")
