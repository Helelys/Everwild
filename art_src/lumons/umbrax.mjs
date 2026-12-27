// Umbrax, a fera das sombras.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "umbrax", pasta: "out_umbrax/sprites", prefixo: "um_", quadro: 256, pes: 240, ataqueDx: -2, relevo: 12,
  ...receita(["05030c"], {
    pelo: ["1e1a32 2e2942 453e5a 635c7c", TEX.pelo(0.75), { sombra: "#08041c", brilho: "#a8a0c4" }],
    roxo: ["4d358f 64489c 7b4dc5 9f72e4", TEX.pelo(0.6), { sombra: "#1c0c4c", brilho: "#d8b8ff" }],
    lamina: ["a190ad c3b3c7 ece2ea", TEX.pena(0.35), { sombra: "#4c3c68", brilho: "#ffffff" }],
    rubro: ["6c1030 c02c54 ff5c84", null, { brilho: "#ffd0dc" }] }, {}, ["rubro", "lamina"]),
  poses: {
    front: { ondas: [{ area: caixa(66, 0, 106, 54), base: 100, alcance: 100, forca: 0.55 }] },
    back: { ondas: [{ area: caixa(40, 40, 72, 78), base: 150, alcance: 90, forca: 0.4 }] },
    attack: { ondas: [{ area: caixa(68, 0, 102, 50), base: 110, alcance: 100, forca: 0.6 }] },
    sit: {} } }
