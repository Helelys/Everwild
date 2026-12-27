// Draeven, o lobo em chamas.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "draeven", pasta: "out_draeven/sprites", prefixo: "dv_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12,
  ...receita(["0b0505", "1b0e0d"], { pelo: ["2c191b 402425 572f2e 6d4340 81594f a67961", TEX.pelo(0.8), { sombra: "#10041c" }], creme: ["ce9a80 e7bb99 fad7ad", TEX.pelo(0.6), { sombra: "#5c2038" }], fogo: ["a5382d ce4333 f65633 fa893a fcbd53", TEX.agua(0.7), { luz: 0.4, traco: "#681c20", brilho: "#fffbd0" }] }),
  poses: {
    front: { fiel: [[12.2, 24.2, 3.6, 2.6]], fogo: { area: caixa(56, 0, 82, 34), base: 76, brasas: [[140, 20], [160, 50], [130, 40], [60, 20]] } },
    back: { fogo: { area: caixa(46, 4, 72, 38), base: 84, brasas: [[120, 30], [140, 60], [50, 20]] } },
    attack: { fiel: [[24.3, 27.7, 3.4, 2.6], [25, 35, 4, 4]], fogo: { area: caixa(70, 0, 101, 26), base: 60, alcance: 50, brasas: [[170, 20], [40, 40], [20, 80], [130, 96]] } },
    sit: { fiel: [[20.5, 31, 3, 2.4]], brasas: [[80, 20], [140, 40]] } } }
