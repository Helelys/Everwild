// Rokthar, o gigante de pedra.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "rokthar", pasta: "out_rokthar/sprites", prefixo: "rk_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["070708", "191920"], { pedra: ["2c2c3d 3f3e4d 5c5864 716c77 837c82 9d9394 baafaa", TEX.pedra(1.2), { brilho: "#f4ecdc" }], musgo: ["383c24 4d6236 63823e 7b9b41 96b540", TEX.musgo(), { brilho: "#e4f890", sombra: "#081828" }], luz: ["a9a555 f9f18f", null, { luz: 0.2, traco: "#5c4c10", brilho: "#ffffff" }] }, {}, ["luz"]),
  poses: {
    front: { fiel: [[24.3, 27.2, 4.5, 4]] },
    back: {},
    attack: { fiel: [[37.8, 41, 5, 5.5]] },
    sit: { fiel: [[37.5, 42, 4, 4]] } } }
