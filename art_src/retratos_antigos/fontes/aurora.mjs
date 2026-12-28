// Aurora, espirito do vale: retrato pintado. node aurora.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, narizinho, sorriso, sombreia, fioDeOuro } from "./rosto.mjs"
import { tons, pescoco, tronco, face, sobrancelhas } from "./busto.mjs"
seed(179)
const P = { osso: "#fffbee", luz: "#ffe8d4", base: "#f8d2c0", meio: "#dfaeb0", sombra: "#b4849c", fundo: "#6c4470", linha: "#34204c", rubor: "#f490a0" }
const CAB = ["#1e5044", "#3f8a58", "#84c868", "#c4ee94", "#f6ffd8"], CAB_M = ["#1c4644", "#347654", "#68ae60", "#a2d880", "#e0f8b8"], CAB_S = ["#1c3848", "#2c5e56", "#4c8c5e", "#7cb878", "#b8e4a0"], LUA = tons("#c4d2f8", "#ffffff"), FOL = tons("#5cac54")
const folha = (x, y, a, l, T) => { const c = Math.cos(a), s = Math.sin(a), p = [x, y, x + c * l * 0.45 - s * l * 0.26, y + s * l * 0.45 + c * l * 0.26, x + c * l, y + s * l, x + c * l * 0.45 + s * l * 0.26, y + s * l * 0.45 - c * l * 0.26], m = forma(p); enche(m, T[2]); dentro(m, () => mancha([p[0], p[1], p[6], p[7], p[4], p[5], x + c * l * 0.5, y + s * l * 0.5], T[3], 0.8, 2)); contorno(p, 2.2, T[0]); traco([x, y, x + c * l * 0.85, y + s * l * 0.85], 1.4, T[1], { alfa: 0.8 }) }
const flor = (x, y, r, cor, miolo) => { for (const [k, c] of [[1.2, "#4a2a58"], [1, cor]]) for (let i = 0; i < 5; i++) { const a = i / 5 * 6.28 - 1.57; bola(x + Math.cos(a) * r, y + Math.sin(a) * r, r * 0.82 * k, r * 0.82 * k, c, 1, 0.8) } for (let i = 0; i < 5; i++) { const a = i / 5 * 6.28 - 1.57; traco([x + Math.cos(a) * r * 0.5, y + Math.sin(a) * r * 0.5, x + Math.cos(a) * r * 1.2, y + Math.sin(a) * r * 1.2], 1.4, "#b87a9c", { alfa: 0.6 }) } bola(x, y, r * 0.55, r * 0.55, "#7a4420", 1, 0.8); bola(x, y, r * 0.42, r * 0.42, miolo, 1, 0.8) }
pergaminho()
// aura de luar
bola(241, 300, 230, 270, "#e4fbe0", 0.5, 46); bola(241, 280, 170, 210, "#fbfff0", 0.6, 36)
const cabe = () => posiciona(-4, 1.03, 240, 420, 0, 18)
cabe()
enche(forma([150, 180, 122, 280, 118, 380, 96, 470, 120, 560, 360, 560, 386, 470, 364, 380, 360, 280, 332, 180, 241, 120]), sombreia("#3f8458", "#1e4048", 110, 240))
for (const d of [1, -1]) for (let i = 5; i >= 0; i--) { const X = (x) => 241 + d * x; mecha([X(62 + i * 6), 260, X(84 + i * 8), 340, X(70 + i * 10), 410, X(92 + i * 12), 480, X(76 + i * 15), 556], 34, d < 0 ? CAB_M : CAB_S, { fios: 8, luz: 0.85 }) }
posiciona()
pescoco(P, 0.96)
tronco(LUA, { larg: 0.96, decote: 540, fn: () => { for (let i = 0; i < 60; i++) { const x = rnd(20, 460), y = rnd(462, 580); bola(x, y, rnd(1, 2.4), rnd(1, 2.4), "#ffffff", 0.9, 0.6) } } })
const dec = [180, 450, 206, 500, 241, 536, 276, 500, 302, 450]; for (const [l, c] of [[15, LUA[0]], [11, "#f6f8ff"], [4, "#ffffff"]]) traco(dec, l, c, { ini: 1, fim: 1 })
fioDeOuro([204, 446, 218, 482, 241, 500, 264, 482, 278, 446], 3)
// pingente: o coracao do vale
const co = [241, 536, 224, 520, 225, 505, 234, 502, 241, 509, 248, 502, 258, 505, 258, 520]; bola(241, 518, 30, 30, "#ffb0b8", 0.55, 12); enche(forma(co), "#e23a5c"); dentro(forma(co), () => { bola(233, 510, 6, 5, "#ffc4c4", 0.95, 2); bola(250, 524, 8, 7, "#96183c", 0.7, 4) }); contorno(co, 3, "#5c1030")
cabe()
orelhas(P, 241, 78, 262, 0.85)
face(P, { hw: 81, q: 408, j: 0.1, oy: 286, bochecha: 0.5 })
olhos(P, [201, 281], 286, { iris: ["#125a5c", "#34b09c", "#c8fff0"], olha: 0, abre: 1.12, feliz: 0.35, cilios: 1, t: 1.1 })
sobrancelhas([201, 281], 257, [CAB_M, CAB_S], { larg: 6, arco: 10 })
narizinho(P, 241, 327, 0.88); sorriso(P, 241, 361, 25, ["#8a3a5c", "#e07a8c", "#ffd0cc"], { abre: 0.65, batom: 1 })
for (const [x, y] of [[172, 318], [180, 326], [170, 332], [310, 318], [302, 326], [312, 332]]) bola(x, y, 2.2, 2.2, "#f2ffd4", 0.95, 1) // sardas de luz
// cabelo comprido, repartido ao meio
mancha([156, 290, 166, 240, 200, 210, 241, 188, 284, 210, 316, 240, 326, 290, 336, 200, 241, 140, 146, 200], P.sombra, 0.4, 8)
enche(forma([148, 300, 152, 250, 172, 220, 206, 196, 241, 172, 278, 196, 310, 220, 330, 250, 334, 300, 348, 240, 336, 168, 296, 122, 241, 106, 186, 122, 146, 168, 134, 240]), sombreia("#80c468", "#2c5e58", 170, 150))
for (const d of [1, -1]) { const X = (x) => 241 + d * x; for (const [a, l] of [[0, 38], [1, 38], [2, 34], [3, 28]]) mecha([X(1), 112 + a * 15, X(56 - a * 4), 126 + a * 19, X(94 - a * 5), 196 + a * 14, X(98 - a * 5), 280, X(84 - a * 2), 350, X(108 - a * 8), 420, X(92 - a * 6), 490 - a * 10, X(112 - a * 11), 546 - a * 14], l, d < 0 ? (a ? CAB : CAB_M) : (a > 2 ? CAB_M : CAB_S), { fios: 12, ini: 0.35, fim: 0.03, luz: d < 0 ? 1 : 0.9, meio: 0.4 }) }
for (const [x, y, a, l] of [[126, 352, 2.5, 26], [140, 430, 2.2, 28], [118, 494, 2.7, 26], [356, 360, 0.6, 26], [348, 440, 0.9, 28], [364, 500, 0.4, 26]]) folha(x, y, a, l, FOL)
// coroa de flores
for (let i = 0; i < 13; i++) { const u = i / 6 - 1, x = 241 + u * 96, y = 156 + u * u * 46; folha(x, y, (i % 2 ? -1.9 : -1.1) + u * 0.8, 26, i > 7 ? tons("#3f8450") : FOL); folha(x, y, (i % 2 ? 1.2 : 1.9) - u * 0.5, 20, FOL) }
const F = [["#fffaf2", "#f2c24c"], ["#f898b4", "#fff0b0"], ["#ffe07c", "#d8703c"], ["#c8b4f8", "#fff0b0"]]
for (let i = 0; i < 9; i++) { const u = i / 4 - 1; flor(241 + u * 94, 157 + u * u * 46, i % 2 ? 8.4 : 10.6, ...F[i % 4]) }
// vaga-lumes
posiciona(); for (const [x, y, r] of [[66, 180, 5], [410, 140, 5.6], [430, 300, 4.4], [48, 330, 4.6], [92, 90, 4], [376, 70, 4.2], [60, 440, 4], [424, 420, 4.6]]) { bola(x, y, r * 4, r * 4, "#fff8b0", 0.6, 8); bola(x, y, r, r, "#fffde0", 1, 1.6) }
acabamento(11000, [[241, 518, 24], [...onde(201, 286), 36], [...onde(281, 286), 36], [...onde(241, 368), 24]]); salva(process.argv[2] ?? "aurora.png")
