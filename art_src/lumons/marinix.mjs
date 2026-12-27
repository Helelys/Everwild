// Marinix, a medusa de chapeu.
import { receita, TEX, caixa } from "./materiais.mjs"
const iris = ["#101c6c", "#2c5cd8", "#80c8ff"], k = "#040824", pele = ["agua", 0.75]
export default { id: "marinix", pasta: "out_marinix/sprites", prefixo: "mx_", quadro: 256, pes: 240, ataqueDx: -2, relevo: 12, faisca: ["#ffffff", "#e6fafd", "#87e1f8", "#44a5f5"],
  ...receita(["040b2c", "0a1a48", "2b486a"], { agua: ["112b70 183fa0 306fd6 3c89e6 44a5f5 50b9f7 6ccdf5 87e1f8 a1f1fa e6fafd", TEX.agua(0.5), { brilho: "#ffffff" }], anil: ["3952da", TEX.agua(0.4), { sombra: "#100c60" }] }, { "467293": ["agua", 0.35], "6a9fb8": ["agua", 0.6] }),
  poses: {
    front: { olhos: [{ x: 24.8, y: 37.4, rx: 3.3, ry: 5.6, iris, k, pele }, { x: 43.4, y: 35, rx: 5, ry: 6.8, iris, k, pele }], ondas: [{ area: caixa(0, 49, 80, 86), base: 108, baixo: true, alcance: 70 }] },
    back: { ondas: [{ area: caixa(0, 46, 73, 80), base: 102, baixo: true, alcance: 60 }] },
    attack: { olhos: [{ x: 41.4, y: 43.4, rx: 2.2, ry: 3, iris, k, pele: ["agua", 0.45], bravo: 0.3, abre: 0.6 }, { x: 53.3, y: 42.2, rx: 3.8, ry: 3.8, iris, k, pele }],  brasas: [[36, 100], [200, 110], [60, 140]] },
    sit: {} } }
