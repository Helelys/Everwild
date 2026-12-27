// Noctalis, a coruja da meia-noite: asas de chama fria que nunca fazem barulho.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "noctalis", pasta: "out_noctalis/sprites", prefixo: "no_", quadro: 256, pes: 240, voo: 18, ataqueDx: -4, relevo: 12,
  ...receita(["160c5c", "0c0630"], {
    pluma: ["33268c 4c38b0 6048d0 775ee8 9080f4", TEX.pena(0.75), { sombra: "#140a58", brilho: "#c8bcff" }],
    claro: ["aea2fa cac4fc e4e0fe f8f8ff", TEX.pena(0.45), { sombra: "#4a38b0", brilho: "#ffffff" }],
    bico: ["28243c", null, { brilho: "#6c6488" }],
    gema: ["7a22d0 b858f4 f4bcff", null, { brilho: "#ffffff" }] }, {}, ["gema", "bico"]),
  poses: {
    front: { brasasOlhos: [{ x: 43.8, y: 43.2, rx: 1.4, ry: 1.7, forma: [[49.5, 35], [50, 40], [46, 46], [41, 48.5], [40, 45], [41, 41], [45, 37]] }, { x: 33.2, y: 45.2, rx: 0.7, ry: 1.1, forma: [[31, 40.5], [34, 44], [35.5, 47], [34.5, 49], [31.5, 46]] }],
      ondas: [{ area: caixa(0, 0, 27, 60), base: 128, alcance: 120, forca: 0.9 }, { area: caixa(66, 0, 100, 60), base: 128, alcance: 120, forca: 0.9 }, { area: caixa(42, 64, 74, 86), base: 136, alcance: 44, forca: 0.7, baixo: true }] },
    back: { ondas: [{ area: caixa(0, 0, 42, 40), base: 88, alcance: 90, forca: 0.9 }, { area: caixa(18, 66, 50, 86), base: 140, alcance: 40, forca: 0.7, baixo: true }] },
    attack: { brasasOlhos: [{ x: 20.6, y: 48.6, rx: 1.5, ry: 1.8, forma: [[27, 40], [27.5, 44], [24, 51], [18.5, 54.5], [15.5, 53], [15.5, 50], [19, 46], [24, 41.5]] }],
      ondas: [{ area: caixa(42, 0, 88, 40), base: 88, alcance: 90, forca: 0.8 }] },
    sit: {} } }
