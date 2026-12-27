// Corvrax, o corvo das lapides: penas negras com pontas roxas.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "corvrax", pasta: "out_corvrax/sprites", prefixo: "co_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 13,
  ...receita(["08040e"], {
    pena: ["1c1828 2a2438 3a334a 51486a", TEX.pena(0.7), { sombra: "#08041c", brilho: "#9c94c0" }],
    roxo: ["40287e 5a3cac 7752cc 9a7cea", TEX.pena(0.6), { sombra: "#180a48", brilho: "#d4c0ff" }],
    bico: ["45435c 66647e 908ea8", TEX.couro(0.35), { sombra: "#1c1a34", brilho: "#dcdcf0" }],
    rubro: ["7a0c20 d42438 ff6c6c", null, { brilho: "#ffd8c8" }] }, {}, ["rubro"]),
  poses: {
    front: { ondas: [{ area: caixa(40, 0, 60, 16), base: 40, alcance: 44, forca: 0.35 }] },
    back: { ondas: [{ area: caixa(0, 0, 60, 14), base: 36, alcance: 40, forca: 0.3 }] },
    attack: { ondas: [{ area: caixa(0, 0, 32, 46), base: 100, alcance: 100, forca: 0.7 }, { area: caixa(62, 0, 100, 46), base: 100, alcance: 100, forca: 0.7 }] },
    sit: {} } }
