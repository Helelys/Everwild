// Ravok a partir da arte de referencia do usuario (ref/ravok/ravok_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (com o rosa da boca no lugar
// de um segundo preto).
use(["#050505", "#1e1b1e", "#2a262d", "#363033", "#42393f", "#4c4047", "#3d5822", "#655653", "#81716a", "#60852a", "#a98f86", "#8bae34", "#c6ae9f", "#decab9", "#f6e4d1", "#c9545e"])
const S = 68 / 526
sprite("rv_front", { w: 68, h: 66 }, image("ref/ravok/ref_front.png", 0, 0, { scale: S }))
sprite("rv_back", { w: 63, h: 65 }, image("ref/ravok/ref_back.png", 0, 0, { scale: S }))
sprite("rv_attack", { w: 90, h: 62 }, image("ref/ravok/ref_attack.png", 0, 0, { scale: S }))
sprite("rv_sit", { w: 92, h: 38 }, image("ref/ravok/ref_sit.png", 0, 0, { scale: S }))
scene("review_ravok", { w: 200, h: 140, bg: "#f8f0e8" },
  stamp("rv_front", 4, 2), stamp("rv_back", 110, 2), stamp("rv_attack", 2, 72), stamp("rv_sit", 104, 96))
