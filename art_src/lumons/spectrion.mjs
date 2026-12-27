// Spectrion, o espirito de mascara: flutua, com a cabeleira e o corpo de chama sempre ondulando.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "spectrion", pasta: "out_spectrion/sprites", prefixo: "sp_", quadro: 256, pes: 240, voo: 14, ataqueDx: -2, relevo: 14,
  ...receita(["11085a"], {
    veu: ["bcabfa d5c7fc e6e0fc f8f5ff", TEX.agua(0.5), { sombra: "#4a34b0", brilho: "#ffffff" }],
    chama: ["5135bd 704ae7 8f6cf7 a78ffa", TEX.agua(0.8), { sombra: "#1c0c70", brilho: "#dccffe" }],
    manto: ["211660 2e2280 43369c", TEX.pena(0.5), { sombra: "#0a0438", brilho: "#7468cc" }],
    olho: ["0a0533", null, { brilho: "#1c1058" }],
    gema: ["8a24c8 c05cf4 f2b4ff", null, { brilho: "#ffffff" }] }, {}, ["gema"]),
  poses: {
    front: { brasasOlhos: [{ x: 28.2, y: 43.5, rx: 1.5, ry: 2.2, forma: [[34, 32], [35.5, 34], [36, 40], [33, 46], [29, 48.5], [23.5, 48.5], [23, 41], [27, 35], [31, 32]] }, { x: 13.4, y: 46.2, rx: 0.8, ry: 1.6, forma: [[9.5, 37], [12, 39], [15, 45], [16, 49.5], [13, 49], [10, 45], [9, 40]] }],
      ondas: [{ area: caixa(0, 0, 80, 26), base: 62, alcance: 60, forca: 0.8 }, { area: caixa(62, 24, 100, 80), base: 170, alcance: 130, forca: 0.7 }] },
    back: { ondas: [{ area: caixa(0, 0, 72, 40), base: 96, alcance: 80, forca: 0.9 }, { area: caixa(0, 60, 72, 86), base: 130, alcance: 44, forca: 0.7, baixo: true }] },
    attack: { brasasOlhos: [{ x: 47, y: 39, rx: 1.5, ry: 1.7, forma: [[54.5, 31], [54.5, 36], [50, 41], [44, 43], [40.5, 42.5], [40, 39.5], [44, 36], [49, 31.5]] }, { x: 29.6, y: 39.5, rx: 0.7, ry: 1.2, forma: [[26, 33], [29, 36], [32.5, 40], [32.5, 43], [29.5, 41.5], [27, 38], [25, 35]] }],
      ondas: [{ area: caixa(24, 0, 80, 20), base: 50, alcance: 50, forca: 0.8 }, { area: caixa(74, 0, 104, 72), base: 150, alcance: 120, forca: 0.7 }] },
    sit: {} } }
