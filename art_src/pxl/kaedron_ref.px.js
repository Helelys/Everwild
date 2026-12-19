// Kaedron a partir da arte de referencia do usuario (ref/kaedron/kaedron_ref.png).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#0b0807", "#1c140f", "#2f2018", "#4b2c1b", "#393533", "#633a23", "#594f47", "#7c4628", "#905531", "#ba3a35", "#a7673d", "#c9763e", "#c89673", "#e38f4b", "#e8b88c", "#f8d7ab"])
const S = 0.14
sprite("ka_front", { w: 49, h: 78 }, image("ref/kaedron/ref_front.png", 0, 0, { scale: S }))
sprite("ka_back", { w: 50, h: 78 }, image("ref/kaedron/ref_back.png", 0, 0, { scale: S }))
sprite("ka_attack", { w: 72, h: 69 }, image("ref/kaedron/ref_attack.png", 0, 0, { scale: S }))
sprite("ka_sit", { w: 76, h: 40 }, image("ref/kaedron/ref_sit.png", 0, 0, { scale: S }))
scene("review_kaedron", { w: 160, h: 166, bg: "#f8f0e8" },
  stamp("ka_front", 8, 2), stamp("ka_back", 96, 2), stamp("ka_attack", 2, 90), stamp("ka_sit", 80, 120))
