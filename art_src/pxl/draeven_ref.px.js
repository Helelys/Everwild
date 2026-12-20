// Draeven a partir da arte de referencia do usuario (ref/draeven/draeven_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#0b0505", "#1b0e0d", "#2c191b", "#402425", "#572f2e", "#6d4340", "#a5382d", "#81594f", "#ce4333", "#a67961", "#f65633", "#ce9a80", "#fa893a", "#e7bb99", "#fcbd53", "#fad7ad"])
const S = 82 / 654
sprite("dv_front", { w: 82, h: 65 }, image("ref/draeven/ref_front.png", 0, 0, { scale: S }))
sprite("dv_back", { w: 72, h: 65 }, image("ref/draeven/ref_back.png", 0, 0, { scale: S }))
sprite("dv_attack", { w: 101, h: 59 }, image("ref/draeven/ref_attack.png", 0, 0, { scale: S }))
sprite("dv_sit", { w: 82, h: 40 }, image("ref/draeven/ref_sit.png", 0, 0, { scale: S }))
scene("review_draeven", { w: 200, h: 140, bg: "#f8f0e8" },
  stamp("dv_front", 4, 2), stamp("dv_back", 112, 2), stamp("dv_attack", 2, 74), stamp("dv_sit", 112, 94))
