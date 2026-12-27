// Noctalis (Lumon Fantasma: coruja espectral de asas de chama) a partir da folha do usuario
// (ref/marionyx/fantasmas_ref.webp). A folha nao tem vista de costas: usa o voo para a direita, que e'
// para onde olha o Lumon do jogador. Ataque espelhado para a esquerda.
use(["#160c5c", "#0c0630", "#33268c", "#4c38b0", "#6048d0", "#775ee8", "#9080f4", "#aea2fa", "#cac4fc", "#e4e0fe", "#f8f8ff", "#7a22d0", "#b858f4", "#f4bcff", "#28243c"])
sprite("no_front", { w: 98, h: 84 }, image("ref/noctalis/no_front.png", 0, 0, { scale: 0.205 }))
sprite("no_back", { w: 80, h: 84 }, image("ref/noctalis/no_back.png", 0, 0, { scale: 0.54 }))
sprite("no_attack", { w: 85, h: 92, flip: "x" }, image("ref/noctalis/no_attack.png", 0, 0, { scale: 0.56 }))
sprite("no_sit", { w: 99, h: 35 }, image("ref/noctalis/no_sit.png", 0, 0, { scale: 0.32 }))
scene("review_noctalis", { w: 210, h: 190, bg: "#6a8a6a" }, stamp("no_front", 4, 4), stamp("no_back", 114, 2), stamp("no_attack", 4, 94), stamp("no_sit", 104, 150))
