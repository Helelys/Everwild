// Aquarion, a serpente do mar.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#101c5c", "#2458c0", "#78c0ff"], k = "#040820", pele = ["creme", 0.85]
export default { id: "aquarion", pasta: "out_aquarion/sprites", prefixo: "aq_", quadro: 256, pes: 240, ataqueDx: -2, relevo: 12, faisca: ["#ffffff", "#c8f8ff", "#65c5f1", "#3189ec"],
  ...receita(["060c25", "132247", "314257"], { azul: ["133888 1e51af 256cd6 3189ec 48a7f2 65c5f1 88e5f7", TEX.agua(0.5), { brilho: "#f0ffff" }], creme: ["9b9aad bab0b9 d0ccca f3eada", TEX.couro(0.3), { brilho: "#ffffff" }] }, { "4a6682": ["azul", 0.25], "6088a6": ["azul", 0.5] }),
  poses: {
    front: { olhos: [{ x: 25, y: 27, rx: 4.6, ry: 5.8, iris, k, pele }], ondas: [{ area: caixa(56, 28, 98, 62), base: 132, alcance: 70, forca: 0.7 }] },
    back: { ondas: [{ area: caixa(0, 0, 57, 44), base: 96, alcance: 80, forca: 0.6 }] },
    attack: { olhos: [{ x: 28, y: 36.4, rx: 6, ry: 7.2, iris, k, pele }], ondas: [{ area: caixa(80, 20, 118, 80), base: 168, alcance: 110, forca: 0.8 }], brasas: [[190, 50], [30, 170], [210, 140]] },
    sit: { fiel: [[42.7, 42.2, 7, 3.4]] } } }
