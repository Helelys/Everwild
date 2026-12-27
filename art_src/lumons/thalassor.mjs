// Thalassor, a orca.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "thalassor", pasta: "out_thalassor/sprites", prefixo: "th_", quadro: 256, pes: 240, ataqueDx: -6, relevo: 12, faisca: ["#ffffff", "#d8f6ff", "#a9e6fb", "#5fc2f2"],
  ...receita(["040507", "0d131e"], { couro: ["142039 1d2b48 27375a 31446b 3f5685 4f6da1", TEX.agua(0.45), { brilho: "#90b0e8" }], branco: ["8392a9 9ca6b5 b2bbcc d8dae0 f7f7f7", TEX.agua(0.3), { brilho: "#ffffff" }], agua: ["2b7ee0 5fc2f2 a9e6fb", TEX.agua(0.9), { brilho: "#ffffff", sombra: "#0c1c80", luz: 0.6 }] }),
  poses: {
    front: { fiel: [[14.7, 33.5, 3, 2.8]], ondas: [{ area: caixa(60, 0, 96, 24), base: 60, alcance: 54, forca: 0.6 }] },
    back: { ondas: [{ area: caixa(39, 4, 77, 30), base: 70, alcance: 54, forca: 0.6 }] },
    attack: { fiel: [[33, 35.7, 3, 2.8]], ondas: [{ area: caixa(0, 0, 18, 50), base: 112, alcance: 90 }, { area: caixa(57, 0, 78, 17), base: 44, alcance: 40 }], brasas: [[40, 20], [190, 90], [20, 40]] },
    sit: {} } }
