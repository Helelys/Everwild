// Taverneiro Nilo: retrato pintado. node nilo.mjs <saida.png>
import { seed, rnd, forma, dentro, enche, mancha, bola, traco, mecha, salva, pergaminho, posiciona, acabamento, onde } from "./paint.mjs"
import { contorno, orelhas, olhos, nariz, rugas, poros, sombreia } from "./rosto.mjs"
import { tons, pescoco, tronco, colarinho, abas, face, sobrancelhas, bigode } from "./busto.mjs"
seed(139)
const P = { osso: "#ffd8ac", luz: "#f4b888", base: "#e09a6c", meio: "#c47650", sombra: "#9c4a46", fundo: "#6a2234", linha: "#3a1024", rubor: "#e05a4c" }
const CAB = ["#2a101e", "#54262c", "#82443c", "#b0705a", "#e0a686"], CAB_M = ["#220e1c", "#421e2a", "#6a3434", "#925848", "#c08a70"], CAB_S = ["#1a0a1a", "#321628", "#50262e", "#74423c", "#a06c5a"], VIN = tons("#983048")
pergaminho(); bola(264, 330, 200, 235, "#8a4f30", 0.28, 30)
pescoco(P, 1.25); tronco(tons("#f0e6d8", "#ffffff"), { larg: 1.08, decote: 530 }); 
const cam = [180, 460, 241, 520, 302, 460, 320, 604, 162, 604]; enche(forma(cam), "#f4eadc"); dentro(forma(cam), () => mancha([262, 500, 320, 470, 326, 604, 250, 604], "#a08ea8", 0.7, 12))
abas(VIN, 0, 1.1); for (const y of [548, 578]) { bola(212, y, 6.6, 6.6, "#4a1a20", 1, 0.8); bola(212, y - 0.5, 5, 5, "#e8b04a", 1, 1); bola(210, y - 2, 1.8, 1.6, "#fff6cc", 1, 0.6) }
colarinho(tons("#fbf4e8", "#ffffff"), 0, 1.12)
for (const d of [-1, 1]) { const X = (x) => 241 + d * x, g = [X(6), 514, X(28), 494, X(58), 490, X(62), 512, X(56), 538, X(28), 534], m = forma(g); enche(m, d < 0 ? "#3a3048" : "#221a30"); dentro(m, () => mancha([X(20), 498, X(58), 492, X(54), 508, X(24), 512], d < 0 ? "#7a6c90" : "#443858", 0.8, 5)); contorno(g, 3.4, "#120a1c") } bola(241, 514, 13, 14, "#120a1c", 1, 0.8); bola(240.5, 513.5, 10.4, 11.2, "#3a3048", 1, 1); bola(237, 508, 4.4, 4, "#8a7ca0", 0.85, 2)
// pano de prato no ombro
const pano = [66, 484, 100, 464, 136, 452, 150, 470, 146, 530, 150, 604, 78, 604, 74, 540], mP = forma(pano); mancha(pano.map((v, i) => i % 2 ? v + 5 : v + 5), "#2a1030", 0.4, 7); enche(mP, "#efe4cc"); dentro(mP, () => { mancha([64, 484, 110, 462, 110, 604, 72, 604], "#fffaf0", 0.85, 9); mancha([126, 470, 156, 470, 156, 604, 122, 604], "#b4a0ae", 0.7, 9); for (const x of [92, 102, 124]) traco([x + 6, 456, x, 520, x + 2, 604], 4, "#c84a4a", { alfa: 0.75, ini: 1, fim: 1 }) }); contorno(pano, 3.6, "#4a2a3c")
posiciona(3, 1.09, 240, 425, 0, 12)
enche(forma([148, 290, 140, 236, 150, 170, 194, 118, 241, 104, 290, 118, 332, 170, 342, 236, 334, 290]), sombreia("#6a3434", "#261222", 150, 180))
orelhas(P, 241, 90, 258, 1.05)
face(P, { hw: 91, q: 418, j: 0.75, oy: 282, bochecha: 0.65 }); poros(P, 40, 164, 210, 318, 340)
dentro(forma([152, 330, 160, 380, 200, 412, 241, 420, 282, 412, 322, 380, 332, 330, 300, 356, 241, 372, 184, 356]), () => { mancha([148, 340, 180, 372, 241, 386, 302, 372, 336, 340, 320, 410, 241, 430, 160, 410], "#6a3a48", 0.4, 10); for (let i = 0; i < 260; i++) { const x = rnd(156, 328), y = rnd(340, 418); traco([x, y, x + rnd(-1, 1), y + 3], 1.2, "#4a2030", { alfa: 0.4 }) } })
rugas(P, [[[196, 218, 220, 212, 241, 215, 264, 211, 288, 217], 1.7], [[156, 288, 165, 292, 173, 291], 1.7], [[326, 288, 317, 292, 309, 291], 1.7], [[182, 308, 200, 314, 218, 308], 1.7], [[264, 308, 284, 314, 302, 308], 1.7], [[204, 336, 187, 350, 178, 370], 2.5], [[279, 336, 297, 350, 305, 370], 2.5]])
olhos(P, [199, 284], 282, { iris: ["#24101a", "#6a3c34", "#cc946a"], olha: 2, abre: 0.92, feliz: 0.7 })
nariz(P, 241, 278, 334, 36, "#ea6a54"); bigode(P, [CAB, CAB_M], 372, { t: 1.1, sobe: 16 })
sobrancelhas([199, 284], 250, [CAB, CAB_S], { grossa: 1.08 })
// cabelo penteado para tras
mancha([152, 262, 162, 212, 200, 196, 241, 206, 284, 196, 322, 212, 332, 262, 340, 180, 241, 130, 142, 180], P.fundo, 0.42, 7)
enche(forma([146, 290, 152, 236, 166, 206, 200, 186, 241, 196, 284, 186, 318, 206, 332, 236, 337, 290, 348, 230, 338, 158, 296, 110, 241, 94, 186, 110, 144, 158, 134, 230]), sombreia("#7a4038", "#2c1424", 150, 180))
for (let i = 5; i >= 0; i--) mecha([200 - i * 5, 118 + i * 9, 178 - i * 4, 130 + i * 13, 155 - i * 1.6, 164 + i * 14, 149 - i % 2 * 4, 204 + i * 13], 24, CAB, { fios: 7, luz: 1, ini: 0.3 })
for (const [x, y, dx, dy, sobe, l, c] of [[204, 112, 124, 60, 16, 34, CAB_M], [202, 122, 134, 82, 16, 36, CAB_S], [200, 138, 136, 98, 18, 36, CAB_M], [196, 164, 138, 62, 24, 34, CAB_M], [196, 148, 132, 60, 24, 38, CAB], [194, 172, 118, 26, 22, 30, CAB], [196, 176, 84, 14, 14, 20, CAB]])
  mecha([x, y, x + dx * 0.25, y - sobe, x + dx * 0.55, y - sobe * 0.8 + dy * 0.12, x + dx * 0.85, y + dy * 0.5, x + dx, y + dy], l, c, { fios: 12, ini: 0.35, fim: 0.04, luz: 1, meio: 0.42 })
for (let i = 0; i < 7; i++) mecha([318 + i * 3, 142 + i * 12, 334 + i % 2 * 3, 168 + i * 13, 338 + i % 2 * 3, 202 + i * 12, 331 + i % 3 * 2, 230 + i * 10], 17, i < 2 ? CAB_M : CAB_S, { fios: 6, luz: 0.85 })
acabamento(11000, [[...onde(199, 282), 34], [...onde(284, 282), 34], [...onde(241, 384), 24]]); salva(process.argv[2] ?? "nilo.png")
