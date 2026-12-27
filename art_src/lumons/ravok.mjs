// Ravok, o urso do bambu.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "ravok", pasta: "out_ravok/sprites", prefixo: "rv_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12,
  ...receita(["050505"], { negro: ["1e1b1e 2a262d 363033 42393f 4c4047 655653", TEX.pelo(0.75, 1.4), { sombra: "#060414", brilho: "#9c8890" }], branco: ["81716a a98f86 c6ae9f decab9 f6e4d1", TEX.pelo(0.6, 1.4), { peso: 0.95, luz: 0.8 }], bambu: ["3d5822 60852a 8bae34", TEX.madeira(1.2), { brilho: "#e8ff90" }], lingua: ["c9545e", null] }, {}, ["lingua"]),
  poses: {
    front: { olhos: [{ x: 29, y: 13.2, rx: 1.9, ry: 2.2, k: "#050308", iris: ["#050308", "#1c1418", "#6c4438"], pele: ["negro", 0.6] }], fiel: [[25.5, 20.5, 5.5, 4], [22.3, 16.5, 2.6, 2]] },
    back: {},
    attack: { fiel: [[45, 21, 3.4, 3], [44.7, 28.5, 6, 4.5]] },
    sit: { fiel: [[17, 23, 4, 4]] } } }
