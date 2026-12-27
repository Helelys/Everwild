// Varkoth, o javali das sombras: crina de espinhos, presas em lua e cauda de chama roxa.
import { receita, TEX, caixa } from "./materiais.mjs"
export default { id: "varkoth", pasta: "out_varkoth/sprites", prefixo: "va_", quadro: 256, pes: 240, ataqueDx: -2, relevo: 14,
  ...receita(["08040e"], {
    couro: ["1e1928 2c2538 3c344a 564c68", TEX.pelo(0.8), { sombra: "#08041c", brilho: "#a098bc" }],
    roxo: ["40287e 5e3aae 7c4ed4 a27cf0", TEX.pelo(0.55), { sombra: "#180a48", brilho: "#dcc4ff" }],
    presa: ["a094a4 d0c6cc f4eeee", TEX.couro(0.2), { sombra: "#4c3c5c", brilho: "#ffffff" }],
    focinho: ["7a4850 dca6a0", TEX.couro(0.3), { sombra: "#38182c", brilho: "#ffe0d4" }],
    po: ["8a7a6a", TEX.couro(0.6), { sombra: "#38302c", brilho: "#dcd0bc" }],
    rubro: ["8a0c1c e0202c ff6a5c", null, { brilho: "#ffe0c0" }] }, { "b47a7c": ["focinho", 0.55] }, ["rubro", "presa"]),
  poses: {
    front: { ondas: [{ area: caixa(75, 0, 102, 38), base: 78, alcance: 76, forca: 0.9 }] },
    back: { ondas: [{ area: caixa(0, 0, 48, 34), base: 70, alcance: 70, forca: 0.4 }] },
    // a poeira da corrida fica toda de terra (a folha mistura nela tons do focinho e das presas)
    attack: { troca: (x, y, m, t) => y >= 66 && (m === "focinho" || m === "presa" || m === "po") ? ["po", m === "presa" ? 0.8 : t * 0.7] : null, ondas: [{ area: caixa(58, 0, 92, 26), base: 60, alcance: 60, forca: 0.6 }] },
    sit: {} } }
