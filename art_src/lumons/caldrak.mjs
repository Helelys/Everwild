// Caldrak, o tatu de lava.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "caldrak", pasta: "out_caldrak/sprites", prefixo: "cd_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12,
  ...receita(["0a0506", "1d1011"], { pedra: ["351c1f 482c32 6b494e 7f5754", TEX.pedra(), { brilho: "#c8a098" }], ventre: ["772b22 943124 cd6534", TEX.couro(0.6)], lava: ["b83c1c ec400a f76a06 f79d18 fbd537", TEX.agua(0.5), { luz: 0.3, traco: "#5c1410" }], garra: ["847273 9b8e8f", null, { brilho: "#fff4ec" }] }),
  poses: {
    front: { fiel: [[13.5, 14, 3, 2.5]], fogo: { area: caixa(62, 12, 80, 30), base: 68, alcance: 34, brasas: [[146, 40], [138, 60], [152, 56]] } },
    back: { fogo: { area: caixa(54, 1, 74, 22), base: 52, alcance: 34, brasas: [[136, 24], [126, 44], [142, 40]] } },
    attack: { fiel: [[29.3, 21.7, 3, 2.5]], fogo: { area: caixa(79, 0, 96, 11), base: 30, alcance: 24, brasas: [[184, 20], [170, 30], [60, 90], [180, 86]] } },
    sit: {} } }
