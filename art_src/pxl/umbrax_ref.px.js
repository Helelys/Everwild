// Umbrax (Lumon Dark: fera de pelo carvao, laminas claras no ombro e cauda roxa) a partir da mesma folha
// do Spectrion (ref/spectrion/spectrion_umbrax_ref.webp), recortada por pose. Cores escolhidas a mao.
use(["#05030c", "#1e1a32", "#2e2942", "#453e5a", "#635c7c", "#4d358f", "#64489c", "#7b4dc5", "#9f72e4", "#a190ad", "#c3b3c7", "#ece2ea", "#6c1030", "#c02c54", "#ff5c84"])
sprite("um_front", { w: 104, h: 66 }, image("ref/umbrax/um_front.png", 0, 0, { scale: 0.186 }))
sprite("um_back", { w: 70, h: 78 }, image("ref/umbrax/um_back.png", 0, 0, { scale: 0.48 }))
sprite("um_attack", { w: 100, h: 76 }, image("ref/umbrax/um_attack.png", 0, 0, { scale: 0.415 }))
sprite("um_sit", { w: 102, h: 35 }, image("ref/umbrax/um_sit.png", 0, 0, { scale: 0.327 }))
scene("review_umbrax", { w: 214, h: 164, bg: "#6a8a6a" },
  stamp("um_front", 4, 4), stamp("um_back", 116, 2), stamp("um_attack", 4, 80), stamp("um_sit", 110, 120))
