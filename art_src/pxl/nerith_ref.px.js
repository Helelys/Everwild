// Nerith a partir da arte de referencia do usuario (ref/nerith/nerith_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel (~7,6 px no original) e
// quantizadas numa paleta unica de 16 cores, tirada da pose de frente.
use(["#050b4f", "#0e1f70", "#193897", "#1d48cd", "#365da5", "#3665ef", "#3d87ca", "#317ff9", "#747ef6", "#4098f7", "#4ba9fa", "#9b96f4", "#52cff7", "#bbb7f7", "#7bf2fc", "#d8fbfd"])
const S = 64 / 487   // mesma escala para as quatro poses
sprite("ne_front",  { w: 64, h: 59 }, image("ref/nerith/ref_front.png", 0, 0, { scale: S }))
sprite("ne_back",   { w: 55, h: 62 }, image("ref/nerith/ref_back.png", 0, 0, { scale: S }))
sprite("ne_attack", { w: 97, h: 59 }, image("ref/nerith/ref_attack.png", 0, 0, { scale: S }))
sprite("ne_sit",    { w: 69, h: 48 }, image("ref/nerith/ref_sit.png", 0, 0, { scale: S }))
scene("review_nerith", { w: 200, h: 130, bg: "#f8f0e8" },
  stamp("ne_front", 4, 4), stamp("ne_back", 110, 4),
  stamp("ne_attack", 2, 68), stamp("ne_sit", 110, 78))
