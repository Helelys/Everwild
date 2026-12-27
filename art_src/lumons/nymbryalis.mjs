// Nymbryalis, o caranguejo azul.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#0c2060", "#1c5cc8", "#60c8ff"], branco = "#e8fafa", k = "#04081c", pele = ["casco", 0.25]
export default { id: "nymbryalis", pasta: "out_nymbryalis/sprites", prefixo: "ny_", quadro: 256, pes: 240, ataqueDx: -6, relevo: 12, faisca: ["#ffffff", "#c8f8ff", "#49d8f8", "#129df4"],
  ...receita(["030508", "050d1a", "283c49", "091a34"], { casco: ["062756 063476 08499a 085ec7 0b78e4 129df4 49d8f8", TEX.couro(0.5), { brilho: "#e8ffff" }], branco: ["587d92 b1b7c0 d6f0f1", TEX.couro(0.3), { brilho: "#ffffff" }] }, { "405e74": ["casco", 0.3], "5fa2bb": ["casco", 0.7] }),
  poses: {
    front: { olhos: [{ x: 25.2, y: 15.3, rx: 4.6, ry: 5.6, iris, branco, k, pele, lado: 0.4 }, { x: 46, y: 16.7, rx: 5.6, ry: 5.2, iris, branco, k, pele }], brasas: [[48, 16], [64, 12], [44, 30]] },
    back: { brasas: [[116, 14]] },
    attack: { olhos: [{ x: 45, y: 16, rx: 4.4, ry: 5.2, iris, branco, k, pele, lado: 0.2 }, { x: 64.2, y: 16.6, rx: 5.6, ry: 5.4, iris, branco, k, pele }], ondas: [{ area: caixa(0, 0, 38, 17), base: 44, alcance: 40 }], brasas: [[90, 20], [182, 26]] },
    sit: { brasas: [[40, 24], [70, 16]] } } }
