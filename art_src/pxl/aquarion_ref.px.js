// Aquarion (Lumon de Agua: serpente marinha de crista e cauda em leque) a partir da folha do usuario com os
// tres Lumons de Agua (ref/water_trio/water_trio_ref.webp), recortada por pose.
// Paleta unica de 16 cores tirada da pose de frente (pxl trace). As poses pequenas
// da folha usam outra escala, para ficarem do tamanho da pose de frente.
use(["#060c25", "#132247", "#133888", "#314257", "#1e51af", "#4a6682", "#256cd6", "#6088a6", "#3189ec", "#9b9aad", "#48a7f2", "#bab0b9", "#65c5f1", "#d0ccca", "#88e5f7", "#f3eada"])
sprite("aq_front", { w: 98, h: 90 }, image("ref/water_trio/aq_front.png", 0, 0, { scale: 0.2432 }))
sprite("aq_back", { w: 57, h: 96 }, image("ref/water_trio/aq_back.png", 0, 0, { scale: 0.6000 }))
sprite("aq_attack", { w: 118, h: 98 }, image("ref/water_trio/aq_attack.png", 0, 0, { scale: 0.6000 }))
sprite("aq_sit", { w: 116, h: 55 }, image("ref/water_trio/aq_sit.png", 0, 0, { scale: 0.6000 }))
scene("review_aquarion", { w: 240, h: 220, bg: "#f0d8a0" },
  stamp("aq_front", 4, 2), stamp("aq_back", 120, 2), stamp("aq_attack", 4, 112), stamp("aq_sit", 130, 130))
