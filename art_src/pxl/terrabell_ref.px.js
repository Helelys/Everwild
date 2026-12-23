// Terrabell (Lumon Normal e Pedra de criacao) a partir da folha do usuario
// (ref/terrabell/terrabell_ref.webp), recortada em pecas (parts/pNN.png).
// Paleta unica de 16 cores; as mesmas da folha do mapa (terrabell_walk.px.js).
const PALETTE = ["#0b0a0f", "#262833", "#3b404c", "#555b66", "#7b808a", "#6f7a2a", "#3f1f1a", "#6b3222", "#8c4a30", "#a9684c", "#b89c84", "#dcc3a4", "#f3e2c8", "#c65f62", "#f0918d", "#fffaf0"]
use(PALETTE)
const S = 0.42
const pose = (name, part, w, h) => sprite(name, { w: Math.round(w * S), h: Math.round(h * S) }, image("ref/terrabell/parts/" + part + ".png", 0, 0, { scale: S }))
pose("tb_front", "p04", 195, 185)
pose("tb_back", "p03", 189, 186)
pose("tb_attack", "p26", 227, 159)
pose("tb_sit", "p25", 229, 100)
scene("review_terrabell", { w: 200, h: 164, bg: "#7fae5a" },
  stamp("tb_front", 4, 2), stamp("tb_back", 100, 2), stamp("tb_attack", 2, 88), stamp("tb_sit", 102, 112))
