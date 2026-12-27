// Nyxune, a raposa da noite: pelo negro, peito claro e fogo roxo que nao queima.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "nyxune", pasta: "out_nyxune/sprites", prefixo: "ny_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 13,
  ...receita(["08040e"], {
    pelo: ["1b1526 292034 392e48 50436a", TEX.pelo(0.75), { sombra: "#08041c", brilho: "#9c90bc" }],
    fogo: ["4c26a0 6c3cd0 8c58f0 b088fc d6bcff", TEX.agua(0.7), { sombra: "#200c68", brilho: "#f4e8ff" }],
    claro: ["a89cb8 d8d0e0 fbf8ff", TEX.pelo(0.45), { sombra: "#4c3c6c", brilho: "#ffffff" }],
    rubro: ["8c0c44 e02c74 ff84b0", null, { brilho: "#ffe0ec" }] }, {}, ["rubro"]),
  poses: {
    front: { ondas: [{ area: caixa(40, 0, 92, 56), base: 128, alcance: 110, forca: 0.8 }, { area: caixa(0, 24, 14, 80), base: 160, alcance: 90, forca: 0.8 }] },
    back: { ondas: [{ area: caixa(0, 0, 64, 30), base: 72, alcance: 64, forca: 0.7 }] },
    attack: { ondas: [{ area: caixa(46, 0, 88, 44), base: 96, alcance: 90, forca: 0.8 }] },
    sit: { ondas: [{ area: caixa(0, 0, 22, 34), base: 76, alcance: 70, forca: 0.8 }, { area: caixa(72, 0, 104, 34), base: 76, alcance: 70, forca: 0.8 }] } } }
