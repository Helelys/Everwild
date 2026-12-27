// Haxe, a galinha de chifres.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#421018", "#8c2c34", "#e08060"], k = "#1c060c", pele = ["creme", 0.85]
export default { id: "haxe", pasta: "out_haxe/sprites", prefixo: "hx_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["060202", "291212"], { asa: ["421d1e 773835 b04a43 c16448", TEX.pena(0.45), { brilho: "#f4a878", borra: 0, peso: 0.95 }], crista: ["97313b d43f47", TEX.pena(0.6), { brilho: "#ff9c88", sombra: "#28062c" }], creme: ["8f685b b68477 d19f8f dcb290 e9c9ae f6dbbe", TEX.pena(0.6), { brilho: "#ffffff" }], bico: ["e8a733", TEX.couro(0.3), { brilho: "#fff0a0" }] }, { b9ada0: ["creme", 0.7] }, ["bico"]),
  poses: {
    front: { olhos: [{ x: 13.6, y: 32.4, rx: 2.8, ry: 4.8, iris, k, pele, bravo: 0.4, abre: 0.45 }, { x: 29.6, y: 32.6, rx: 4.6, ry: 5, iris, k, pele, bravo: -0.45, abre: 0.35 }], ondas: [{ area: caixa(56, 21, 83, 56), base: 122, alcance: 80, forca: 0.5 }] },
    back: {},
    attack: { olhos: [{ x: 9.8, y: 38.6, rx: 2.6, ry: 4.6, iris, k, pele, bravo: 0.4, abre: 0.45 }, { x: 27.2, y: 37.6, rx: 4.6, ry: 5, iris, k, pele, bravo: -0.45, abre: 0.35 }] },
    sit: {} } }
