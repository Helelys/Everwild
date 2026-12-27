// Varkoth (Lumon Dark: javali de crina espinhosa, presas claras e cauda em chama roxa) a partir da folha
// do usuario (ref/corvrax/sombrios_ref.webp), recortada por pose. Cores escolhidas a mao.
use(["#08040e", "#1e1928", "#2c2538", "#3c344a", "#564c68", "#40287e", "#5e3aae", "#7c4ed4", "#a27cf0", "#a094a4", "#d0c6cc", "#f4eeee", "#7a4850", "#b47a7c", "#dca6a0", "#8a0c1c", "#e0202c", "#ff6a5c", "#6a5c50", "#a09080"])
sprite("va_front", { w: 100, h: 76 }, image("ref/varkoth/va_front.png", 0, 0, { scale: 0.229 }))
sprite("va_back", { w: 46, h: 78 }, image("ref/varkoth/va_back.png", 0, 0, { scale: 0.53 }))
sprite("va_attack", { w: 91, h: 82 }, image("ref/varkoth/va_attack.png", 0, 0, { scale: 0.54 }))
sprite("va_sit", { w: 99, h: 52 }, image("ref/varkoth/va_sit.png", 0, 0, { scale: 0.41 }))
scene("review_varkoth", { w: 210, h: 170, bg: "#6a8a6a" }, stamp("va_front", 4, 4), stamp("va_back", 120, 2), stamp("va_attack", 4, 84), stamp("va_sit", 106, 110))
