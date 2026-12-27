// Nerith, a agua-viva.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#1a2478", "#5a54d8", "#bcb8ff"], pele = ["agua", 0.62], boca = ["#141a58", "#9b96f4"]
export default { id: "nerith", pasta: "out_nerith/sprites", prefixo: "ne_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 14, faisca: ["#ffffff", "#bff6ff", "#52cff7", "#3665ef"],
  ...receita(["050b4f", "0e1f70"], { agua: ["193897 1d48cd 3665ef 317ff9 4098f7 4ba9fa 52cff7 7bf2fc d8fbfd", TEX.agua(0.7), { brilho: "#ffffff", sombra: "#100a50" }], lilas: ["747ef6 9b96f4 bbb7f7", TEX.agua(0.5)], fundo: ["365da5 3d87ca", TEX.agua(0.4)] }),
  poses: {
    front: { olhos: [{ x: 18, y: 16.5, rx: 2.7, ry: 4.6, iris, pele }, { x: 31.3, y: 19.2, rx: 2.9, ry: 4.7, iris, pele }, { x: 23, y: 22, rx: 3, ry: 2, pele, fora: 1 }, { x: 23.8, y: 23, rx: 2, ry: 1.7, boca, pele, k: "#101648" }], ondas: [{ area: caixa(0, 29, 64, 60), base: 68, baixo: true, alcance: 50 }], brasas: [[20, 60], [112, 50]] },
    back: { ondas: [{ area: caixa(0, 32, 64, 64), base: 74, baixo: true, alcance: 50 }] },
    attack: { olhos: [{ x: 48.2, y: 18.5, rx: 2, ry: 4, iris, pele, bravo: 0.3, abre: 0.75 }, { x: 60.3, y: 22.4, rx: 3, ry: 4.2, iris, pele, bravo: -0.35, abre: 0.6 }, { x: 64, y: 17.5, rx: 1, ry: 1, pele, fora: 1 }, { x: 53, y: 26.2, rx: 2.2, ry: 2.4, boca, pele, k: "#101648" }], ondas: [{ area: caixa(40, 32, 97, 60), base: 74, baixo: true, alcance: 50 }, { area: caixa(0, 0, 38, 50), base: 130, alcance: 60, forca: 0.8 }] },
    sit: { olhos: [{ x: 16, y: 29, rx: 3, ry: 2, fechado: 1, pele }, { x: 28.5, y: 28, rx: 3, ry: 2, fechado: 1, pele }, { x: 25.5, y: 20.5, rx: 1, ry: 1, pele, fora: 1 }] } } }
