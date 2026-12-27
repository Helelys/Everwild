// Draknid, a aranha de pedra.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "draknid", pasta: "out_draknid/sprites", prefixo: "dk_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["040405", "0e0d11"], { pedra: ["1c1b23 2c2933 3d394e 4d485d 635c70 797082 918796 b2a5aa dcd1bc", TEX.pedra(1.2), { brilho: "#fffaf0" }], musgo: ["3a451f 5a7029 839f2e b3c73b", TEX.musgo(), { brilho: "#f0ff98", sombra: "#081828" }], olho: ["f2b33a", null] }, {}, ["olho"]),
  poses: {
    front: { fiel: [[50.5, 36, 7, 4.5], [40, 35, 3.4, 3.6]] },
    back: {},
    attack: { fiel: [[61.5, 32.8, 6, 5], [49, 32.5, 4.4, 4.4]] },
    sit: { fiel: [[33, 33.4, 5, 2.6], [27, 32, 2.4, 2.4]] } } }
