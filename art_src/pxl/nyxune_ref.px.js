// Nyxune (Lumon Dark: raposa negra de duas caudas com fogo roxo em volta) a partir da folha do usuario
// (ref/corvrax/sombrios_ref.webp), recortada por pose. Cores escolhidas a mao.
use(["#08040e", "#1b1526", "#292034", "#392e48", "#50436a", "#4c26a0", "#6c3cd0", "#8c58f0", "#b088fc", "#d6bcff", "#a89cb8", "#d8d0e0", "#fbf8ff", "#8c0c44", "#e02c74", "#ff84b0"])
sprite("ny_front", { w: 91, h: 78 }, image("ref/nyxune/ny_front.png", 0, 0, { scale: 0.219 }))
sprite("ny_back", { w: 62, h: 80 }, image("ref/nyxune/ny_back.png", 0, 0, { scale: 0.52 }))
sprite("ny_attack", { w: 86, h: 88 }, image("ref/nyxune/ny_attack.png", 0, 0, { scale: 0.506 }))
sprite("ny_sit", { w: 102, h: 38 }, image("ref/nyxune/ny_sit.png", 0, 0, { scale: 0.316 }))
scene("review_nyxune", { w: 210, h: 180, bg: "#6a8a6a" }, stamp("ny_front", 4, 4), stamp("ny_back", 110, 2), stamp("ny_attack", 4, 88), stamp("ny_sit", 104, 134))
