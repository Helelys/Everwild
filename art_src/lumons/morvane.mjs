// Morvane, a fera noturna.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "morvane", pasta: "out_morvane/sprites", prefixo: "mv_", quadro: 256, pes: 240, ataqueDx: -8, relevo: 12,
  ...receita(["050505"], { pelo: ["211d21 30282f 3c3136 4a3d40 635150 736463", TEX.pelo(0.8), { sombra: "#0a0624", brilho: "#b0a0a8" }], creme: ["866c5d 927c71 ab9383 c3ad9c d8c5b4", TEX.pelo(0.5)], ouro: ["775945 b67f44", TEX.pelo(0.4), { brilho: "#ffd890" }], roxo: ["3a3150 5f5679", TEX.pelo(0.4), { brilho: "#a898e0" }] }),
  poses: {
    front: { fiel: [[16.3, 31.8, 3.4, 2.4]], ondas: [{ area: caixa(56, 0, 84, 33), base: 74, alcance: 60, forca: 0.7 }] },
    back: { ondas: [{ area: caixa(58, 24, 75, 50), base: 110, alcance: 50, forca: 0.6 }] },
    attack: { fiel: [[39.7, 34.3, 3, 2.4]], ondas: [{ area: caixa(71, 0, 97, 24), base: 56, alcance: 50, forca: 0.6 }] },
    sit: { fiel: [[22, 31.8, 5, 2.6]] } } }
