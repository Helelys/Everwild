// Myrthalis, a guardia das aguas verdes.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "myrthalis", pasta: "out_myrthalis/sprites", prefixo: "my_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12, faisca: ["#ffffff", "#bff0ff", "#70d1ed", "#33abe1"],
  ...receita(["0a1213"], { azul: ["142a31 10425a 175c79 237c8d", TEX.pelo(0.7), { brilho: "#70d8d8" }], folha: ["415b4c 449474 6bb779 9dd673", TEX.folha(), { brilho: "#f0ffb8", sombra: "#0c1c40" }], agua: ["33abe1 70d1ed", TEX.agua(0.6), { brilho: "#ffffff", sombra: "#0c3c90" }], creme: ["677163 a38d89 d0b4ab e4e2d3", TEX.pelo(0.4)], flor: ["ee8996", TEX.couro(0.3)] }, {}, ["flor", "agua"]),
  poses: {
    front: { fiel: [[11.3, 22, 3.4, 2.8]], ondas: [{ area: caixa(56, 18, 82, 50), base: 108, alcance: 64, forca: 0.8 }], brasas: [[140, 50], [160, 80], [70, 16]] },
    back: { ondas: [{ area: caixa(43, 19, 71, 50), base: 108, alcance: 64, forca: 0.8 }] },
    attack: { fiel: [[25.2, 34.8, 3.6, 3]], ondas: [{ area: caixa(0, 4, 18, 58), base: 124, alcance: 90, forca: 0.8 }] },
    sit: {} } }
