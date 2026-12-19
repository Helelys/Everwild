// Varkhan a partir da arte de referencia do usuario (ref/varkhan_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel (~6,5 px no original) e
// quantizadas numa paleta unica de 16 cores, tirada da pose de frente.
use(["#321013", "#471b22", "#6d1b1e", "#6e3c3e", "#9b2625", "#c5272a", "#956c5c", "#da2f26", "#e73c28", "#f7432b", "#fb5832", "#f97f31", "#dfa17f", "#fdac2b", "#fcdc95", "#f8f0e8"])
const S = 78 / 507   // mesma escala para as quatro poses
sprite("vk_front",  { w: 78, h: 71 }, image("ref/ref_front.png", 0, 0, { scale: S }))
sprite("vk_back",   { w: 67, h: 63 }, image("ref/ref_back.png", 0, 0, { scale: S }))
sprite("vk_attack", { w: 80, h: 57 }, image("ref/ref_attack.png", 0, 0, { scale: S }))
sprite("vk_sit",    { w: 72, h: 65 }, image("ref/ref_sit.png", 0, 0, { scale: S }))
scene("review_ref", { w: 172, h: 150, bg: "#f8f0e8" },
  stamp("vk_front", 4, 4), stamp("vk_back", 96, 10),
  stamp("vk_attack", 2, 86), stamp("vk_sit", 96, 82))
