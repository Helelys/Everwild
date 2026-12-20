// Verdaryn a partir da arte de referencia do usuario (ref/verdaryn/verdaryn_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (com o ambar do olho e da
// gema no lugar de um segundo preto).
use(["#090a06", "#2c251d", "#18361f", "#4a362c", "#244f27", "#69493b", "#376c2d", "#865c44", "#5a8b2f", "#a6714f", "#7cac32", "#ec727a", "#c1a178", "#a7c93c", "#efd5a7", "#e3a41f"])
const S = 74 / 498
sprite("vd_front", { w: 74, h: 80 }, image("ref/verdaryn/ref_front.png", 0, 0, { scale: S }))
sprite("vd_back", { w: 63, h: 80 }, image("ref/verdaryn/ref_back.png", 0, 0, { scale: S }))
sprite("vd_attack", { w: 96, h: 64 }, image("ref/verdaryn/ref_attack.png", 0, 0, { scale: S }))
sprite("vd_sit", { w: 92, h: 48 }, image("ref/verdaryn/ref_sit.png", 0, 0, { scale: S }))
scene("review_verdaryn", { w: 200, h: 160, bg: "#f8f0e8" },
  stamp("vd_front", 4, 2), stamp("vd_back", 110, 2), stamp("vd_attack", 2, 92), stamp("vd_sit", 104, 104))
