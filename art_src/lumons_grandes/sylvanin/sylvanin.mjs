// Sylvanin, o cervo do musgo.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#143c3c", "#2c7c74", "#88e4c8"], k = "#0c1c20", pele = ["creme", 0.85]
export default { id: "sylvanin", pasta: "out_sylvanin/sprites", prefixo: "sv_", quadro: 256, pes: 240, ataqueDx: -4, relevo: 12,
  ...receita(["16302b", "2c4a40"], { teal: ["2f6b66 4b9687 66c4a6 93dcc0", TEX.pelo(0.55, 1.3), { brilho: "#e8fff0", sombra: "#0c1c48" }], folha: ["3f6b34 5f9440 86bb4f", TEX.musgo(), { brilho: "#e8f890" }], creme: ["b9bf8e eef0cf", TEX.pelo(0.4, 1.4), { brilho: "#ffffff", sombra: "#5c6c68" }], galho: ["5a3226 9d5f43 c08a66", TEX.madeira(1.2)], flor: ["ef86a8", null], ouro: ["f2b84a", null] }, {}, ["flor", "ouro"]),
  poses: {
    front: { olhos: [{ x: 21.8, y: 38, rx: 4.6, ry: 4.6, iris, k, pele }, { x: 4.4, y: 35.6, rx: 1.7, ry: 4, iris, k, pele }] },
    back: {},
    attack: { olhos: [{ x: 14.3, y: 33, rx: 3.4, ry: 3.8, iris, k, pele }] },
    sit: { fiel: [[17.5, 26.7, 2.6, 4.6]] } } }
