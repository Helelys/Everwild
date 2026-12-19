// Sylvarn a partir da arte de referencia do usuario (ref/sylvarn/sylvarn_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente.
use(["#040405", "#090a09", "#161613", "#272a22", "#493638", "#274c2c", "#2c6238", "#6f4d49", "#417b3e", "#837363", "#669a47", "#b19882", "#80b847", "#a9cd52", "#cdc19d", "#f0e3b8"])
const S = 0.153
sprite("sy_front", { w: 62, h: 71 }, image("ref/sylvarn/ref_front.png", 0, 0, { scale: S }))
sprite("sy_back", { w: 56, h: 70 }, image("ref/sylvarn/ref_back.png", 0, 0, { scale: S }))
sprite("sy_attack", { w: 97, h: 63 }, image("ref/sylvarn/ref_attack.png", 0, 0, { scale: S }))
sprite("sy_sit", { w: 66, h: 55 }, image("ref/sylvarn/ref_sit.png", 0, 0, { scale: S }))
scene("review_sylvarn", { w: 180, h: 140, bg: "#f8f0e8" },
  stamp("sy_front", 4, 2), stamp("sy_back", 100, 2), stamp("sy_attack", 2, 76), stamp("sy_sit", 104, 82))
