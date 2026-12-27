// Spectrion (Lumon Fantasma: mascara branca, cabeleira e corpo de chama lilas, manto e gema) a partir
// da folha do usuario (ref/spectrion/spectrion_umbrax_ref.webp), recortada por pose. 16 cores escolhidas a mao.
// As poses pequenas da folha usam outra escala, para ficarem do tamanho da pose de frente.
use(["#11085a", "#211660", "#2e2280", "#43369c", "#0a0533", "#5135bd", "#704ae7", "#8f6cf7", "#a78ffa", "#bcabfa", "#d5c7fc", "#e6e0fc", "#f8f5ff", "#8a24c8", "#c05cf4", "#f2b4ff"])
sprite("sp_front", { w: 96, h: 78 }, image("ref/spectrion/sp_front.png", 0, 0, { scale: 0.205 }))
sprite("sp_back", { w: 70, h: 84 }, image("ref/spectrion/sp_back.png", 0, 0, { scale: 0.46 }))
sprite("sp_attack", { w: 102, h: 70 }, image("ref/spectrion/sp_attack.png", 0, 0, { scale: 0.46 }))
sprite("sp_sit", { w: 102, h: 36 }, image("ref/spectrion/sp_sit.png", 0, 0, { scale: 0.3 }))
scene("review_spectrion", { w: 210, h: 170, bg: "#6a8a6a" },
  stamp("sp_front", 4, 4), stamp("sp_back", 110, 2), stamp("sp_attack", 4, 92), stamp("sp_sit", 108, 124))
