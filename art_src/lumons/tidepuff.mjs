// Tidepuff, o baiacu.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#101c5c", "#2458c0", "#78c0ff"], k = "#040820", pele = ["azul", 0.6], boca = ["#6c2440", "#e88898"]
export default { id: "tidepuff", pasta: "out_tidepuff/sprites", prefixo: "tp_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["040925", "101c48"], { azul: ["1f3573 244baa 3569d0 4288f1 62b2f5 8ad1e7", TEX.agua(0.5), { brilho: "#ffffff" }], creme: ["8094cc 93a6ce babad2 d0d5da f9eedd", TEX.agua(0.35), { brilho: "#ffffff", luz: 0.9 }], boca: ["ab5f73", null] }, { "47597d": ["creme", 0.2], "5782b6": ["azul", 0.45] }, ["boca"]),
  poses: {
    front: { olhos: [{ x: 22.3, y: 31.4, rx: 3.2, ry: 6, iris, k, pele }, { x: 43.5, y: 30.6, rx: 4.8, ry: 6.8, iris, k, pele }, { x: 30, y: 35.6, rx: 3, ry: 4.2, boca, k, pele: ["creme", 0.85] }], ondas: [{ area: caixa(70, 40, 88, 68), base: 100, baixo: true, alcance: 40, forca: 0.6 }] },
    back: {},
    attack: { olhos: [{ x: 18, y: 38, rx: 3.6, ry: 5, iris, k, pele, bravo: 0.45, abre: 0.5 }, { x: 42.2, y: 33.6, rx: 5.4, ry: 6.4, iris, k, pele, bravo: -0.45, abre: 0.45 }, { x: 30, y: 43.4, rx: 4.6, ry: 5, boca, k, pele: ["creme", 0.85] }] },
    sit: { olhos: [{ x: 35.3, y: 44.2, rx: 4, ry: 3.6, boca, k, pele: ["creme", 0.8] }] } } }
