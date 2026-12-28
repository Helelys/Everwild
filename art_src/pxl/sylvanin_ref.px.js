// Sylvanin (Lumon de Grama: cervo de galhada com musgo e flores no dorso) a partir da folha
// do usuario (ref/sylvanin/sylvanin_ref.webp), recortada por pose; galope e deitado espelhados
// para olhar para a esquerda, como a frente.
// Paleta unica de 16 cores escolhida a mao (a do pxl trace apagava o contorno e as flores).
// 2026-12-27: 75% do tamanho, para nao passar dos outros Lumons (a grande esta' em art_src/lumons_grandes).
// As poses pequenas da folha usam outra escala, para ficarem do tamanho da pose de frente.
use(["#16302b", "#2c4a40", "#2f6b66", "#4b9687", "#66c4a6", "#93dcc0", "#b9bf8e", "#eef0cf", "#3f6b34", "#5f9440", "#86bb4f", "#5a3226", "#9d5f43", "#c08a66", "#ef86a8", "#f2b84a"])
sprite("sv_front", { w: 45, h: 74, outline: "#16302b" }, image("ref/sylvanin/sv_front.png", 0, 0, { scale: 0.2415 }))
sprite("sv_back", { w: 34, h: 74, outline: "#16302b" }, image("ref/sylvanin/sv_back.png", 0, 0, { scale: 0.279 }))
sprite("sv_attack", { w: 56, h: 73, outline: "#16302b" }, image("ref/sylvanin/sv_attack.png", 0, 0, { scale: 0.345 }))
sprite("sv_sit", { w: 60, h: 30, outline: "#16302b" }, image("ref/sylvanin/sv_sit.png", 0, 0, { scale: 0.375 }), rect(55, 26, 5, 4, "_"))
scene("review_sylvanin", { w: 170, h: 210, bg: "#f0d8a0" },
  stamp("sv_front", 4, 2), stamp("sv_back", 90, 2), stamp("sv_attack", 4, 108), stamp("sv_sit", 86, 160))
