// Zarveth a partir da arte de referencia do usuario (ref/zarveth/zarveth_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (dois cinzas do corpo apagado
// da derrota no lugar de dois tons escuros parecidos).
use(["#080404", "#160c0c", "#251516", "#4a4749", "#3d2627", "#601718", "#6f6a6c", "#861f1e", "#6c483a", "#b01c18", "#95643e", "#d41c17", "#ed541b", "#be8c60", "#f59027", "#f7c863"])
const S = 88 / 703
sprite("zv_front", { w: 88, h: 59 }, image("ref/zarveth/ref_front.png", 0, 0, { scale: S }))
sprite("zv_back", { w: 84, h: 60 }, image("ref/zarveth/ref_back.png", 0, 0, { scale: S }))
sprite("zv_attack", { w: 111, h: 61 }, image("ref/zarveth/ref_attack.png", 0, 0, { scale: S }))
sprite("zv_sit", { w: 89, h: 32 }, image("ref/zarveth/ref_sit.png", 0, 0, { scale: S }))
scene("review_zarveth", { w: 220, h: 130, bg: "#f8f0e8" },
  stamp("zv_front", 4, 2), stamp("zv_back", 120, 2), stamp("zv_attack", 2, 66), stamp("zv_sit", 120, 92))
