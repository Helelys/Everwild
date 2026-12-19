// Kaedron a partir da arte de referencia do usuario (ref/kaedron/kaedron_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#060404", "#170e0a", "#2a1910", "#40271a", "#5a3623", "#76472b", "#905430", "#ba3834", "#a86538", "#9d826a", "#c7743e", "#d78448", "#df9d66", "#eabd91", "#fad9af", "#e8e8e9"])
const S = 0.14
sprite("ka_front", { w: 49, h: 78 }, image("ref/kaedron/ref_front.png", 0, 0, { scale: S }))
sprite("ka_back", { w: 50, h: 77 }, image("ref/kaedron/ref_back.png", 0, 0, { scale: S }))
sprite("ka_attack", { w: 71, h: 69 }, image("ref/kaedron/ref_attack.png", 0, 0, { scale: S }))
sprite("ka_sit", { w: 75, h: 40 }, image("ref/kaedron/ref_sit.png", 0, 0, { scale: S }))
scene("review_kaedron", { w: 160, h: 166, bg: "#f8f0e8" },
  stamp("ka_front", 8, 2), stamp("ka_back", 96, 2), stamp("ka_attack", 2, 90), stamp("ka_sit", 80, 120))
