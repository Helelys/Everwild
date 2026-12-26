// Tidepuff (Lumon de Agua: baiacu de espinhos azuis) a partir da folha do usuario com os
// tres Lumons de Agua (ref/water_trio/water_trio_ref.webp), recortada por pose.
// Paleta unica de 16 cores tirada da pose de frente (pxl trace). As poses pequenas
// da folha usam outra escala, para ficarem do tamanho da pose de frente.
use(["#040925", "#101c48", "#1f3573", "#244baa", "#47597d", "#3569d0", "#ab5f73", "#5782b6", "#4288f1", "#8094cc", "#93a6ce", "#62b2f5", "#babad2", "#8ad1e7", "#d0d5da", "#f9eedd"])
sprite("tp_front", { w: 88, h: 76 }, image("ref/water_trio/tp_front.png", 0, 0, { scale: 0.2604 }))
sprite("tp_back", { w: 79, h: 81 }, image("ref/water_trio/tp_back.png", 0, 0, { scale: 0.6800 }))
sprite("tp_attack", { w: 89, h: 86 }, image("ref/water_trio/tp_attack.png", 0, 0, { scale: 0.5800 }))
sprite("tp_sit", { w: 86, h: 53 }, image("ref/water_trio/tp_sit.png", 0, 0, { scale: 0.6200 }))
scene("review_tidepuff", { w: 240, h: 220, bg: "#f0d8a0" },
  stamp("tp_front", 4, 2), stamp("tp_back", 120, 2), stamp("tp_attack", 4, 112), stamp("tp_sit", 130, 130))
