// Veydrak, o ceifador de cristal.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "veydrak", pasta: "out_veydrak/sprites", prefixo: "vy_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12, faisca: ["#ffffff", "#8de1f7", "#48baef", "#7f1ecd"],
  ...receita(["04050b", "0f1023"], { pedra: ["1b1b3a 292a53 3d426f 56609e 7184b9", TEX.pedra(1), { brilho: "#b8c8f0" }], cristal: ["27248e 1a43bc 1d6ce4 4090f1 48baef 8de1f7", null, { brilho: "#ffffff", borra: 0, peso: 0.95, luz: 0.7 }], roxo: ["7f1ecd d275f1", null, { brilho: "#ffe8ff", borra: 0, peso: 0.95, luz: 0.8 }], cabo: ["765c59", TEX.madeira(0.8)] }, {}, ["roxo", "cabo"]),
  poses: {
    front: { fiel: [[59, 27, 3.4, 3], [51.3, 28.6, 3, 2.6]], brasas: [[40, 60], [160, 50]] },
    back: {},
    attack: { fiel: [[69.5, 36.5, 5, 3.4]], ondas: [{ area: caixa(0, 0, 17, 62), base: 132, alcance: 110, forca: 0.6 }] },
    sit: { fiel: [[60, 31, 4, 3]] } } }
