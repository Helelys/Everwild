// Kaedron, o boneco de treino de madeira.
import { receita, TEX, caixa, grade } from "./materiais.mjs"
const C = { k: "#160a0c", d: "#2c1614", h: "#ffb870", s: "#8c4c30" }
// Os olhos sao dois entalhes na madeira, com um fio de luz na borda.
const entalhe = (t, x, y, n, v = 0) => { for (let j = 0; j < n; j++) for (let i = 0; i < 6; i++) { const X = Math.round(x * 2 + 8 + i + j * v), Y = Math.round(y * 2 + 8 + j), b = j === 0 || j === n - 1; if (b && (i === 0 || i === 5)) continue; t.p(X, Y, i === 5 ? C.h : i === 0 ? C.s : j > n - 4 ? C.d : C.k) } }
export default { id: "kaedron", pasta: "out_kaedron/sprites", prefixo: "ka_", quadro: 192, pes: 176, ataqueDx: -4, relevo: 12,
  ...receita(["0b0807", "1c140f", "2f2018", "393533"], { madeira: ["4b2c1b 633a23 7c4628 905531 a7673d c9763e e38f4b", TEX.madeira(), { brilho: "#ffe0a0", sombra: "#28081c" }], pano: ["c89673 e8b88c f8d7ab", TEX.couro(0.4)], alvo: ["ba3a35", TEX.couro(0.4)] }, { "594f47": ["madeira", 0.2] }),
  poses: {
    front: { olhos: [{ x: 12, y: 23, rx: 1.6, ry: 4, pele: ["madeira", 0.7], fora: 1 }, { x: 23, y: 23, rx: 1.6, ry: 4, pele: ["madeira", 0.7], fora: 1 }], retoque: (t) => { entalhe(t, 10.8, 19, 16); entalhe(t, 21.6, 19, 16) } },
    back: {},
    attack: { olhos: [{ x: 30, y: 24, rx: 2, ry: 3.4, pele: ["madeira", 0.65], fora: 1 }, { x: 39.5, y: 22, rx: 1.8, ry: 3.4, pele: ["madeira", 0.65], fora: 1 }], retoque: (t) => { entalhe(t, 28, 20.6, 13, 0.3); entalhe(t, 38, 18.8, 13, 0.3) } },
    sit: { olhos: [{ x: 18, y: 26, rx: 2.4, ry: 4, pele: ["madeira", 0.6], fora: 1 }, { x: 25, y: 21, rx: 2.4, ry: 4, pele: ["madeira", 0.6], fora: 1 }], retoque: (t) => { entalhe(t, 15.6, 22.8, 13, 0.45); entalhe(t, 22.6, 18, 13, 0.45) } } } }
