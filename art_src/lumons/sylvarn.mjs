// Sylvarn, o besouro de folhas.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#1c4a2c", "#3c9a48", "#a8ec7c"]
export default { id: "sylvarn", pasta: "out_sylvarn/sprites", prefixo: "sy_", quadro: 256, pes: 240, ataqueDx: -6, relevo: 12, faisca: ["#e4f49c", "#a9cd52", "#80b847", "#417b3e"],
  ...receita(["040405", "090a09", "161613"], { folha: ["274c2c 2c6238 417b3e 669a47 80b847 a9cd52", TEX.folha(), { brilho: "#f4ffb0", sombra: "#0c1c38" }], casca: ["272a22 493638 6f4d49", TEX.couro(0.8), { brilho: "#c88a70" }], creme: ["837363 b19882 cdc19d f0e3b8", TEX.couro(0.4)] }),
  poses: {
    front: { olhos: [{ x: 5, y: 37.5, rx: 1.6, ry: 3.6, iris, pele: ["casca", 0.6] }, { x: 19.6, y: 37.3, rx: 2.9, ry: 4.2, iris, pele: ["casca", 0.6] }], ondas: [{ area: caixa(0, 0, 39, 28), base: 66, alcance: 70, forca: 0.6 }, { area: caixa(32, 12, 54, 30), base: 66, alcance: 44, forca: 0.5 }] },
    back: { ondas: [{ area: caixa(0, 0, 50, 22), base: 54, alcance: 60, forca: 0.6 }] },
    attack: { olhos: [{ x: 23, y: 44.5, rx: 1.4, ry: 3, iris, pele: ["casca", 0.6] }, { x: 36.3, y: 43.5, rx: 2.9, ry: 3.8, iris, pele: ["casca", 0.6], bravo: -0.25, abre: 0.6 }], ondas: [{ area: caixa(18, 0, 68, 26), base: 62, alcance: 60, forca: 0.6 }] },
    sit: { olhos: [{ x: 11, y: 47.5, rx: 2.4, ry: 1.6, fechado: 1, pele: ["casca", 0.6] }, { x: 26, y: 46.5, rx: 2.8, ry: 1.6, fechado: 1, pele: ["casca", 0.6] }] } } }
