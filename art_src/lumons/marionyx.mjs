// Marionyx, a marionete esquecida: capuz de pano, mascara de porcelana rachada e membros de madeira.
import { receita, TEX, caixa } from "./materiais.mjs"
const cores = ["#140628", "#2a1250", "#7426d8", "#b478ff", "#fff4ff"]
export default { id: "marionyx", pasta: "out_marionyx/sprites", prefixo: "mr_", quadro: 256, pes: 240, voo: 10, ataqueDx: -4, relevo: 14,
  ...receita(["0e0726"], {
    pano: ["2c1658 41237c 5a329c 7244b8 8f66d4", TEX.couro(0.75), { sombra: "#0c0430", brilho: "#c8a4f4" }],
    porcelana: ["8c7c94 b8a8ac ddd2c8 f6eee0", TEX.couro(0.3), { sombra: "#4c3c5c", brilho: "#ffffff" }],
    madeira: ["3c241c 66452f 96704a", TEX.madeira(1.4), { brilho: "#d8a878" }],
    ouro: ["d8a440", null, { brilho: "#fff0a0" }],
    fulgor: ["9a34ec c8a4ff", null, { brilho: "#ffffff" }] }, {}, ["ouro", "fulgor", "madeira"]),
  poses: {
    front: { brasasOlhos: [{ x: 32.5, y: 40.6, rx: 1.6, ry: 1.9, cores, forma: [[40, 35], [40.5, 39], [37, 44], [32, 46], [28, 45], [27, 40], [31, 36], [36, 35]] }, { x: 18.6, y: 38.2, rx: 1, ry: 1.8, cores, forma: [[15.5, 31], [19, 33], [21.5, 38], [21, 43.5], [18, 43], [15.5, 39], [14.8, 35]] }],
      ondas: [{ area: caixa(58, 46, 90, 80), base: 120, alcance: 90, forca: 0.8, baixo: true }] },
    back: { ondas: [{ area: caixa(0, 50, 60, 72), base: 110, alcance: 60, forca: 0.4, baixo: true }] },
    attack: { brasasOlhos: [{ x: 50.4, y: 49.4, rx: 1.5, ry: 1.8, cores, forma: [[53, 44], [55.5, 44], [55.5, 49], [54, 53], [50, 55], [46.5, 53], [46, 49], [49, 45]] }],
      ondas: [{ area: caixa(72, 44, 100, 86), base: 96, alcance: 90, forca: 0.6, baixo: true }] },
    sit: {} } }
