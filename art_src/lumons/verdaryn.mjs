// Verdaryn, o cervo guardiao da floresta.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "verdaryn", pasta: "out_verdaryn/sprites", prefixo: "vd_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12, faisca: ["#f0ffa0", "#a7c93c", "#7cac32", "#376c2d"],
  ...receita(["090a06"], { tronco: ["2c251d 4a362c 69493b 865c44 a6714f", TEX.madeira(1.3)], folha: ["18361f 244f27 376c2d 5a8b2f 7cac32 a7c93c", TEX.folha(), { brilho: "#f0ffa0", sombra: "#081c38" }], creme: ["c1a178 efd5a7", TEX.pelo(0.5)], flor: ["ec727a", TEX.couro(0.3)], ouro: ["e3a41f", null] }, {}, ["ouro", "flor"]),
  poses: {
    front: { fiel: [[14.2, 32.7, 3, 2.6]], ondas: [{ area: caixa(53, 31, 76, 57), base: 122, alcance: 60, forca: 0.7 }], brasas: [[40, 20], [120, 70]] },
    back: { ondas: [{ area: caixa(36, 33, 64, 62), base: 132, alcance: 60, forca: 0.6 }] },
    attack: { fiel: [[32.5, 40.5, 3, 3]], brasas: [[170, 50], [30, 100]] },
    sit: { fiel: [[26.3, 38, 4, 3.5]] } } }
