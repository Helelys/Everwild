// Caldrak a partir da arte de referencia do usuario (ref/caldrak/caldrak_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (com dois cinzas da fumaca da
// pose de derrota no lugar de dois tons repetidos).
use(["#0a0506", "#1d1011", "#351c1f", "#482c32", "#772b22", "#6b494e", "#943124", "#7f5754", "#b83c1c", "#cd6534", "#ec400a", "#f76a06", "#f79d18", "#fbd537", "#847273", "#9b8e8f"])
const S = 78 / 656
sprite("cd_front", { w: 78, h: 52 }, image("ref/caldrak/ref_front.png", 0, 0, { scale: S }))
sprite("cd_back", { w: 73, h: 46 }, image("ref/caldrak/ref_back.png", 0, 0, { scale: S }))
sprite("cd_attack", { w: 95, h: 51 }, image("ref/caldrak/ref_attack.png", 0, 0, { scale: S }))
sprite("cd_sit", { w: 78, h: 48 }, image("ref/caldrak/ref_sit.png", 0, 0, { scale: S }))
scene("review_caldrak", { w: 200, h: 120, bg: "#f8f0e8" },
  stamp("cd_front", 4, 4), stamp("cd_back", 110, 8), stamp("cd_attack", 2, 64), stamp("cd_sit", 112, 68))
