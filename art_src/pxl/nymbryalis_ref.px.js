// Nymbryalis a partir da arte de referencia do usuario (ref/nymbryalis/nymbryalis_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#030508", "#050d1a", "#091a34", "#062756", "#063476", "#283c49", "#08499a", "#405e74", "#085ec7", "#587d92", "#0b78e4", "#129df4", "#5fa2bb", "#b1b7c0", "#49d8f8", "#d6f0f1"])
const S = 90 / 666
sprite("ny_front", { w: 90, h: 60 }, image("ref/nymbryalis/ref_front.png", 0, 0, { scale: S }))
sprite("ny_back", { w: 84, h: 64 }, image("ref/nymbryalis/ref_back.png", 0, 0, { scale: S }))
sprite("ny_attack", { w: 111, h: 61 }, image("ref/nymbryalis/ref_attack.png", 0, 0, { scale: S }))
sprite("ny_sit", { w: 80, h: 46 }, image("ref/nymbryalis/ref_sit.png", 0, 0, { scale: S }))
scene("review_nymbryalis", { w: 220, h: 140, bg: "#f8f0e8" },
  stamp("ny_front", 4, 2), stamp("ny_back", 120, 2), stamp("ny_attack", 2, 72), stamp("ny_sit", 124, 86))
