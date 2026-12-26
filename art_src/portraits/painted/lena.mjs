// Moveleira Lena: retrato pintado. node lena.mjs <saida.png>
import { seed, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde, rnd } from "./paint.mjs"
import { contorno, orelhas, olhos, narizinho, sorriso, sombreia } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, macacao, face, sobrancelhas, tranca } from "./busto.mjs"
seed(83)
const P = { osso: "#fff0d6", luz: "#ffd8b0", base: "#f8bd94", meio: "#e59674", sombra: "#c46a5c", fundo: "#8a3440", linha: "#48162a", rubor: "#f07a66" }
const CAB = ["#7a2c16", "#c65f22", "#f59a3c", "#ffc26a", "#ffecb4"], CAB_M = ["#6c2418", "#ac4c22", "#e08034", "#f6aa58", "#ffd99a"], CAB_S = ["#541a20", "#863626", "#b85a2c", "#dc8240", "#f6b878"]
pergaminho(); bola(264, 330, 180, 230, "#8a4f30", 0.26, 30)
// regua de medir no ombro
const reg = [404, 604, 372, 604, 400, 300, 432, 303]; enche(forma([404, 604, 388, 604, 372, 604, 386, 452, 400, 302, 416, 297, 432, 304, 419, 452]), "#eab848")
dentro(forma([404, 604, 388, 604, 372, 604, 386, 452, 400, 302, 416, 297, 432, 304, 419, 452]), () => { mancha([370, 604, 398, 296, 410, 296, 384, 604], "#ffe08c", 0.8, 4); for (let i = 0; i < 24; i++) { const y = 308 + i * 13, x = 433 - (y - 303) * 0.093; traco([x, y, x - (i % 4 ? 9 : 17), y - 0.8], 2.2, "#6a3a1c", { ini: 1, fim: 1 }) } }); contorno([404, 604, 388, 604, 372, 604, 386, 452, 400, 302, 416, 297, 432, 304, 419, 452], 4, "#4a2418")
pescoco(P)
tronco(tons("#7eae4c"), { decote: 520 }); colarinho(tons("#a4cc6a")); macacao(tons("#b05a3c"), { topo: 534 })
posiciona(-4, 1.05, 240, 420, 0, 14)
enche(forma([150, 310, 144, 240, 152, 176, 190, 128, 241, 112, 292, 128, 330, 176, 338, 240, 332, 310]), sombreia("#b85a28", "#5c2222", 160, 160))
orelhas(P, 241, 82, 264, 0.85)
face(P, { hw: 83, q: 410, oy: 284 })
for (let i = 0; i < 16; i++) { const d = i % 2 ? 1 : -1; bola(241 + d * rnd(24, 66), rnd(312, 336), 1.9, 1.6, "#c4623e", 0.55, 0.9) }
olhos(P, [200, 282], 284, { iris: ["#2c4a1e", "#64a03c", "#d4f08a"], olha: 2, abre: 1.05, feliz: 0.4, cilios: 0.7, t: 1.08 })
sobrancelhas([200, 282], 256, [CAB_M, CAB_S], { larg: 8 })
narizinho(P, 241, 327, 1); sorriso(P, 242, 361, 31, ["#8a3038", "#d0605a", "#ffb49c"], { abre: 0.95, batom: 0.6 })
mancha([156, 280, 166, 236, 200, 212, 241, 200, 284, 212, 316, 236, 326, 280, 336, 200, 241, 140, 146, 200], P.sombra, 0.45, 8)
enche(forma([146, 300, 152, 250, 172, 218, 206, 198, 241, 186, 278, 198, 310, 218, 330, 250, 336, 300, 346, 240, 334, 172, 296, 122, 241, 104, 186, 122, 148, 172, 136, 240]), sombreia("#e0843a", "#7a2c24", 170, 150))
for (const d of [1, -1]) { const X = (x) => 241 + d * x, c = d < 0 ? CAB : CAB_S
  for (const [a, l] of [[0, 32], [1, 32], [2, 32], [3, 28]]) mecha([X(1), 108 + a * 19, X(44 - a * 3), 118 + a * 21, X(82 - a * 4), 164 + a * 19, X(94 - a * 3), 226 + a * 12, X(92), 300], l, d > 0 && a > 1 ? CAB_M : c, { fios: 10, ini: 0.35, fim: 0.25, luz: d < 0 ? 1 : 0.85, meio: 0.42 }) }
mecha([232, 178, 212, 196, 202, 216, 206, 238], 9, CAB, { fios: 3, luz: 1 }); mecha([250, 178, 270, 194, 282, 212, 280, 232], 9, CAB_M, { fios: 3, luz: 1 })
tranca(148, 318, 130, 474, 6, 44, CAB, tons("#4fb0a8")); tranca(336, 318, 350, 468, 6, 44, CAB_S, tons("#3f948e"))
acabamento(11000, [[...onde(200, 284), 36], [...onde(282, 284), 36], [...onde(242, 370), 28]]); salva(process.argv[2] ?? "lena.png")
