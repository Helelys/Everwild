// Rokthar a partir da arte de referencia do usuario (ref/rokthar/rokthar_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (pxl trace): pedra, musgo e o
// olho aceso.
use(["#070708", "#191920", "#2c2c3d", "#383c24", "#3f3e4d", "#4d6236", "#5c5864", "#716c77", "#63823e", "#837c82", "#7b9b41", "#9d9394", "#a9a555", "#96b540", "#baafaa", "#f9f18f"])
const S = 120 / 798
sprite("rk_front", { w: 87, h: 69 }, image("ref/rokthar/ref_front.png", 0, 0, { scale: S }))
sprite("rk_back", { w: 83, h: 70 }, image("ref/rokthar/ref_back.png", 0, 0, { scale: S }))
sprite("rk_attack", { w: 120, h: 73 }, image("ref/rokthar/ref_attack.png", 0, 0, { scale: S }))
sprite("rk_sit", { w: 100, h: 54 }, image("ref/rokthar/ref_sit.png", 0, 0, { scale: S }))
scene("review_rokthar", { w: 240, h: 150, bg: "#f8f0e8" },
  stamp("rk_front", 4, 2), stamp("rk_back", 130, 2), stamp("rk_attack", 2, 76), stamp("rk_sit", 130, 94))
