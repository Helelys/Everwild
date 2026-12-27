// Terrabell, a bezerra de pedra.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#14141e", "#2c3448", "#7084a0"], k = "#0c0a10", pele = ["marrom", 0.5]
// Perto do pelo claro a conversao deixou o contorno acinzentado: volta a ser traco.
const firme = (area) => (x, y, m) => m === "pedra" && area(x, y) ? ["traco", 0] : null
export default { id: "terrabell", pasta: "out_terrabell/sprites", prefixo: "tb_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["0b0a0f"], { marrom: ["3f1f1a 6b3222 8c4a30 a9684c", TEX.pelo(0.65, 1.2), { brilho: "#e8a47c" }], creme: ["b89c84 dcc3a4 f3e2c8 fffaf0", TEX.pelo(0.5, 1.2), { sombra: "#5c3c44" }], pedra: ["262833 3b404c 555b66 7b808a", TEX.pedra(1), { brilho: "#c8d0d8" }], focinho: ["c65f62 f0918d", TEX.couro(0.3), { brilho: "#ffd8cc" }], musgo: ["6f7a2a", TEX.musgo()] }),
  poses: {
    front: { troca: firme((x, y) => y < 43 && x < 60), olhos: [{ x: 33.4, y: 33.8, rx: 4.8, ry: 5.2, iris, k, pele, bravo: -0.25, abre: 0.6 }, { x: 11.2, y: 33.4, rx: 2.6, ry: 4.6, iris, k, pele, bravo: 0.25, abre: 0.7 }] },
    back: { troca: firme((x, y) => y < 50) },
    attack: { troca: firme((x, y) => y < 36 && x < 74 && x > 4), olhos: [{ x: 36.2, y: 43.8, rx: 3.8, ry: 4.4, iris, k, pele, bravo: -0.25, abre: 0.6 }], fiel: [[17.5, 48.3, 3, 3]] },
    sit: { troca: firme((x, y) => y < 21 && x < 72) } } }
