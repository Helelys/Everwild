// Draknid a partir da arte de referencia do usuario (ref/draknid/draknid_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (pxl trace): pedra, musgo e os
// olhos acesos (o dourado escuro da conversao virou amarelo vivo, como na arte).
use(["#040405", "#0e0d11", "#1c1b23", "#2c2933", "#3d394e", "#3a451f", "#4d485d", "#635c70", "#5a7029", "#797082", "#f2b33a", "#918796", "#839f2e", "#b2a5aa", "#b3c73b", "#dcd1bc"])
const S = 120 / 788
sprite("dk_front", { w: 108, h: 71 }, image("ref/draknid/ref_front.png", 0, 0, { scale: S }))
sprite("dk_back", { w: 98, h: 62 }, image("ref/draknid/ref_back.png", 0, 0, { scale: S }))
sprite("dk_attack", { w: 120, h: 72 }, image("ref/draknid/ref_attack.png", 0, 0, { scale: S }))
sprite("dk_sit", { w: 102, h: 42 }, image("ref/draknid/ref_sit.png", 0, 0, { scale: S }))
scene("review_draknid", { w: 250, h: 160, bg: "#f8f0e8" },
  stamp("dk_front", 4, 2), stamp("dk_back", 140, 6), stamp("dk_attack", 2, 82), stamp("dk_sit", 140, 112))
