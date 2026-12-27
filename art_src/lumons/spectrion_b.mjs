// Spectrion, segunda aparencia (mesma especie): espirito de corpo inteiro com a cabeca em chama.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "spectrion_b", pasta: "out_spectrion_b/sprites", prefixo: "sb_", quadro: 256, pes: 240, voo: 14, afunda: 0.6, ataqueDx: -6, relevo: 14,
  ...receita(["1a1070", "12084a"], {
    veu: ["b4a8fa ccc6fc e2e0fe f6f6ff", TEX.agua(0.5), { sombra: "#4a34b0", brilho: "#ffffff" }],
    chama: ["3c2a9c 5540c0 6c54dc 836cf0 9c8af6", TEX.agua(0.7), { sombra: "#180c68", brilho: "#dcd4ff" }],
    gema: ["7a22d0 b858f4 f4bcff", null, { brilho: "#ffffff" }] }, {}, ["gema"]),
  poses: {
    front: { brasasOlhos: [{ x: 30, y: 40.4, rx: 1.9, ry: 2.6, forma: [[35.5, 30], [37.5, 36], [36.5, 42], [33, 47], [28, 48], [24.5, 45], [24, 39], [27, 34], [32, 31.5]] }, { x: 16.2, y: 43, rx: 1.1, ry: 1.8, forma: [[11, 36], [14, 37.5], [17.5, 41], [19, 46], [17, 48.5], [13.5, 46], [11, 42]] }],
      ondas: [{ area: caixa(0, 0, 70, 28), base: 64, alcance: 60, forca: 0.9 }, { area: caixa(0, 44, 14, 70), base: 134, alcance: 40, forca: 0.5 }, { area: caixa(26, 70, 60, 84), base: 146, alcance: 30, forca: 0.6, baixo: true }] },
    back: { ondas: [{ area: caixa(0, 0, 54, 26), base: 62, alcance: 60, forca: 0.9 }, { area: caixa(0, 70, 54, 86), base: 148, alcance: 30, forca: 0.7, baixo: true }] },
    attack: { brasasOlhos: [{ x: 16.8, y: 47.5, rx: 1.7, ry: 2.5, forma: [[19.5, 37], [23, 41], [24, 46], [22.5, 51], [18, 55], [14, 54], [11, 50], [11, 45], [15, 40]] }],
      ondas: [{ area: caixa(0, 0, 66, 24), base: 58, alcance: 60, forca: 0.9 }] },
    sit: { brasasOlhos: [{ x: 35.6, y: 21, rx: 1.7, ry: 1.2, forma: [[29, 21], [33, 17], [39, 17], [44, 21], [42, 24.5], [36, 25.5], [31, 24.5]] }] } } }
