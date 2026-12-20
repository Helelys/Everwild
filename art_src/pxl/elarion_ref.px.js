// Elarion a partir da arte de referencia do usuario (ref/elarion/elarion_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#0b0b08", "#1d221b", "#513233", "#294532", "#7a4c4c", "#3e6645", "#538149", "#947868", "#be5c6b", "#72a14d", "#f57d85", "#c29f85", "#97ba51", "#c8d357", "#efc77d", "#f9e7c2"])
const S = 76 / 525
sprite("el_front", { w: 76, h: 74 }, image("ref/elarion/ref_front.png", 0, 0, { scale: S }))
sprite("el_back", { w: 68, h: 74 }, image("ref/elarion/ref_back.png", 0, 0, { scale: S }))
sprite("el_attack", { w: 105, h: 61 }, image("ref/elarion/ref_attack.png", 0, 0, { scale: S }))
sprite("el_sit", { w: 79, h: 55 }, image("ref/elarion/ref_sit.png", 0, 0, { scale: S }))
scene("review_elarion", { w: 200, h: 150, bg: "#f8f0e8" },
  stamp("el_front", 4, 2), stamp("el_back", 112, 2), stamp("el_attack", 2, 82), stamp("el_sit", 112, 90))
