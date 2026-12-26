// Marinix (Lumon de Agua: agua-viva azul) a partir da folha do usuario com os
// tres Lumons de Agua (ref/water_trio/water_trio_ref.webp), recortada por pose.
// Paleta unica de 16 cores tirada da pose de frente (pxl trace). As poses pequenas
// da folha usam outra escala, para ficarem do tamanho da pose de frente.
use(["#040b2c", "#0a1a48", "#112b70", "#2b486a", "#183fa0", "#3952da", "#467293", "#306fd6", "#3c89e6", "#6a9fb8", "#44a5f5", "#50b9f7", "#6ccdf5", "#87e1f8", "#a1f1fa", "#e6fafd"])
sprite("mx_front", { w: 80, h: 86 }, image("ref/water_trio/mx_front.png", 0, 0, { scale: 0.2469 }))
sprite("mx_back", { w: 73, h: 80 }, image("ref/water_trio/mx_back.png", 0, 0, { scale: 0.6500 }))
sprite("mx_attack", { w: 118, h: 77 }, image("ref/water_trio/mx_attack.png", 0, 0, { scale: 0.5600 }))
sprite("mx_sit", { w: 85, h: 45 }, image("ref/water_trio/mx_sit.png", 0, 0, { scale: 0.6000 }))
scene("review_marinix", { w: 240, h: 220, bg: "#f0d8a0" },
  stamp("mx_front", 4, 2), stamp("mx_back", 120, 2), stamp("mx_attack", 4, 112), stamp("mx_sit", 130, 130))
