// Zarveth, o lagarto do vulcao.
import { receita, TEX, caixa } from "./materiais.mjs"
// No chao, garras claras; caido, o corpo apaga e fica cinza.
const garras = (area) => (x, y, m, t) => m === "chama" && t > 0.6 && area(x, y) ? ["ventre", 0.95] : null
export default { id: "zarveth", pasta: "out_zarveth/sprites", prefixo: "zv_", quadro: 256, pes: 240, ataqueDx: -6, relevo: 12,
  ...receita(["080404", "160c0c"], { corpo: ["251516 3d2627 4a4749 6f6a6c", TEX.couro(0.9), { brilho: "#b8a8a4" }], chama: ["601718 861f1e b01c18 d41c17 ed541b f59027 f7c863", TEX.agua(0.7), { luz: 0.6, traco: "#40080c", brilho: "#fffbd0" }], ventre: ["6c483a 95643e be8c60", TEX.couro(0.6)] }),
  poses: {
    front: { troca: garras(caixa(0, 47, 90, 60)), fiel: [[13.8, 23.8, 3.6, 2.2]], fogo: { area: caixa(66, 0, 90, 22), base: 54, alcance: 44, brasas: [[160, 20], [150, 40], [176, 50]] } },
    back: { troca: garras(caixa(0, 48, 52, 60)), fogo: { area: caixa(60, 0, 86, 27), base: 64, alcance: 50, brasas: [[150, 20], [140, 50], [168, 60]] } },
    attack: { troca: garras(caixa(24, 44, 111, 62)), fiel: [[30.5, 27.3, 4, 2.4]], ondas: [{ area: caixa(0, 0, 20, 50), base: 110, alcance: 90 }], brasas: [[40, 30], [130, 20], [220, 50]] },
    sit: { troca: (x, y, m, t) => m === "ventre" && t < 0.7 ? ["corpo", 0.5] : m === "corpo" && t > 0.6 ? ["corpo", 0.62] : null, fiel: [[17, 21.5, 3, 2]], brasas: [[160, 60]] } } }
