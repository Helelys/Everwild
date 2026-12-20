// Morvane a partir da arte de referencia do usuario (ref/morvane/morvane_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (dois roxos da juba no lugar
// de dois tons escuros repetidos).
use(["#050505", "#3a3150", "#211d21", "#30282f", "#3c3136", "#4a3d40", "#5f5679", "#635150", "#775945", "#736463", "#866c5d", "#927c71", "#b67f44", "#ab9383", "#c3ad9c", "#d8c5b4"])
const S = 84 / 667
sprite("mv_front", { w: 84, h: 58 }, image("ref/morvane/ref_front.png", 0, 0, { scale: S }))
sprite("mv_back", { w: 75, h: 60 }, image("ref/morvane/ref_back.png", 0, 0, { scale: S }))
sprite("mv_attack", { w: 97, h: 55 }, image("ref/morvane/ref_attack.png", 0, 0, { scale: S }))
sprite("mv_sit", { w: 89, h: 42 }, image("ref/morvane/ref_sit.png", 0, 0, { scale: S }))
scene("review_morvane", { w: 200, h: 130, bg: "#f8f0e8" },
  stamp("mv_front", 4, 4), stamp("mv_back", 110, 2), stamp("mv_attack", 2, 70), stamp("mv_sit", 106, 82))
