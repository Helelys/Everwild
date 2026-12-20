// Thalassor a partir da arte de referencia do usuario (ref/thalassor/thalassor_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (tres azuis de agua do ataque
// e do olho no lugar de tres cinzas parecidos).
use(["#040507", "#0d131e", "#142039", "#1d2b48", "#27375a", "#31446b", "#2b7ee0", "#3f5685", "#5fc2f2", "#4f6da1", "#a9e6fb", "#8392a9", "#9ca6b5", "#b2bbcc", "#d8dae0", "#f7f7f7"])
const S = 96 / 785
sprite("th_front", { w: 96, h: 58 }, image("ref/thalassor/ref_front.png", 0, 0, { scale: S }))
sprite("th_back", { w: 77, h: 60 }, image("ref/thalassor/ref_back.png", 0, 0, { scale: S }))
sprite("th_attack", { w: 112, h: 59 }, image("ref/thalassor/ref_attack.png", 0, 0, { scale: S }))
sprite("th_sit", { w: 80, h: 44 }, image("ref/thalassor/ref_sit.png", 0, 0, { scale: S }))
scene("review_thalassor", { w: 220, h: 130, bg: "#f8f0e8" },
  stamp("th_front", 4, 2), stamp("th_back", 124, 2), stamp("th_attack", 2, 66), stamp("th_sit", 124, 80))
