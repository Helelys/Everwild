// Elarion, a raposa das petalas.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#5a1c34", "#c04868", "#ffa8b0"], pele = ["creme", 0.85]
export default { id: "elarion", pasta: "out_elarion/sprites", prefixo: "el_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12, faisca: ["#ffe0dc", "#f57d85", "#f57d85", "#be5c6b"],
  ...receita(["0b0b08", "1d221b"], { folha: ["294532 3e6645 538149 72a14d 97ba51 c8d357", TEX.folha(), { brilho: "#fbffb0", sombra: "#101840" }], creme: ["947868 c29f85 f9e7c2", TEX.pelo(0.5), { peso: 0.9 }], petala: ["513233 7a4c4c be5c6b f57d85", TEX.agua(0.4), { brilho: "#ffe0dc", sombra: "#300c38" }], mel: ["efc77d", TEX.pelo(0.4)] }),
  poses: {
    front: { olhos: [{ x: 12.7, y: 30.4, rx: 2.8, ry: 3.8, iris, pele }], fiel: [[5.8, 34, 3, 3]], ondas: [{ area: caixa(4, 0, 52, 26), base: 62, alcance: 60, forca: 0.6 }, { area: caixa(50, 24, 76, 54), base: 118, alcance: 60, forca: 0.7 }], brasas: [[150, 60], [110, 100]] },
    back: { olhos: [{ x: 5.6, y: 31.8, rx: 2, ry: 3.6, iris, pele }], ondas: [{ area: caixa(36, 34, 68, 64), base: 136, alcance: 60, forca: 0.6 }] },
    attack: { olhos: [{ x: 20.2, y: 27.2, rx: 3, ry: 3.8, iris, pele }], fiel: [[13.8, 32, 3, 3]] },
    sit: { fiel: [[20.7, 38.2, 4, 2.6]] } } }
