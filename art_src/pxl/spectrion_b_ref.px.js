// Spectrion, segunda aparencia (mesma especie; so' muda o desenho): espirito de corpo azulado e cabeca em chama,
// a partir da folha do usuario (ref/marionyx/fantasmas_ref.webp), recortada por pose.
use(["#1a1070", "#12084a", "#3c2a9c", "#5540c0", "#6c54dc", "#836cf0", "#9c8af6", "#b4a8fa", "#ccc6fc", "#e2e0fe", "#f6f6ff", "#7a22d0", "#b858f4", "#f4bcff"])
sprite("sb_front", { w: 70, h: 82 }, image("ref/spectrion_b/sb_front.png", 0, 0, { scale: 0.235 }))
sprite("sb_back", { w: 52, h: 84 }, image("ref/spectrion_b/sb_back.png", 0, 0, { scale: 0.54 }))
sprite("sb_attack", { w: 64, h: 88 }, image("ref/spectrion_b/sb_attack.png", 0, 0, { scale: 0.5 }))
sprite("sb_sit", { w: 90, h: 29 }, image("ref/spectrion_b/sb_sit.png", 0, 0, { scale: 0.3 }))
scene("review_spectrion_b", { w: 170, h: 180, bg: "#6a8a6a" }, stamp("sb_front", 4, 4), stamp("sb_back", 90, 2), stamp("sb_attack", 4, 90), stamp("sb_sit", 76, 146))
