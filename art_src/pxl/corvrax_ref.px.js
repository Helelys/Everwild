// Corvrax (Lumon Dark: corvo de penas negras e pontas roxas) a partir da folha do usuario
// (ref/corvrax/sombrios_ref.webp, com o Varkoth e a Nyxune), recortada por pose. Cores escolhidas a mao.
use(["#08040e", "#1c1828", "#2a2438", "#3a334a", "#51486a", "#40287e", "#5a3cac", "#7752cc", "#9a7cea", "#45435c", "#66647e", "#908ea8", "#7a0c20", "#d42438", "#ff6c6c"])
sprite("co_front", { w: 93, h: 77 }, image("ref/corvrax/co_front.png", 0, 0, { scale: 0.212 }))
sprite("co_back", { w: 56, h: 80 }, image("ref/corvrax/co_back.png", 0, 0, { scale: 0.52 }))
sprite("co_attack", { w: 95, h: 88 }, image("ref/corvrax/co_attack.png", 0, 0, { scale: 0.466 }))
sprite("co_sit", { w: 103, h: 40 }, image("ref/corvrax/co_sit.png", 0, 0, { scale: 0.35 }))
scene("review_corvrax", { w: 210, h: 180, bg: "#6a8a6a" }, stamp("co_front", 4, 4), stamp("co_back", 110, 2), stamp("co_attack", 4, 88), stamp("co_sit", 106, 134))
