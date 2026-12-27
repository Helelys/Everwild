// Marionyx (Lumon Fantasma: marionete de capuz roxo, mascara de porcelana rachada e membros de madeira)
// a partir da folha do usuario (ref/marionyx/fantasmas_ref.webp); ataque espelhado para olhar para a esquerda.
use(["#0e0726", "#2c1658", "#41237c", "#5a329c", "#7244b8", "#8f66d4", "#8c7c94", "#b8a8ac", "#ddd2c8", "#f6eee0", "#3c241c", "#66452f", "#96704a", "#d8a440", "#9a34ec", "#c8a4ff"])
sprite("mr_front", { w: 87, h: 80 }, image("ref/marionyx/mr_front.png", 0, 0, { scale: 0.225 }))
sprite("mr_back", { w: 58, h: 84 }, image("ref/marionyx/mr_back.png", 0, 0, { scale: 0.5 }))
sprite("mr_attack", { w: 97, h: 85, flip: "x" }, image("ref/marionyx/mr_attack.png", 0, 0, { scale: 0.48 }))
sprite("mr_sit", { w: 101, h: 32 }, image("ref/marionyx/mr_sit.png", 0, 0, { scale: 0.27 }))
scene("review_marionyx", { w: 210, h: 180, bg: "#6a8a6a" }, stamp("mr_front", 4, 4), stamp("mr_back", 110, 2), stamp("mr_attack", 4, 90), stamp("mr_sit", 106, 142))
