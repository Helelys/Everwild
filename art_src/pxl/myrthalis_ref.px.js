// Myrthalis a partir da arte de referencia do usuario (ref/myrthalis/myrthalis_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (com o rosa das flores no
// lugar de um verde escuro repetido).
use(["#0a1213", "#142a31", "#ee8996", "#10425a", "#415b4c", "#175c79", "#677163", "#237c8d", "#449474", "#a38d89", "#33abe1", "#6bb779", "#d0b4ab", "#70d1ed", "#9dd673", "#e4e2d3"])
const S = 82 / 666
sprite("my_front", { w: 82, h: 62 }, image("ref/myrthalis/ref_front.png", 0, 0, { scale: S }))
sprite("my_back", { w: 71, h: 60 }, image("ref/myrthalis/ref_back.png", 0, 0, { scale: S }))
sprite("my_attack", { w: 99, h: 60 }, image("ref/myrthalis/ref_attack.png", 0, 0, { scale: S }))
sprite("my_sit", { w: 83, h: 40 }, image("ref/myrthalis/ref_sit.png", 0, 0, { scale: S }))
scene("review_myrthalis", { w: 200, h: 136, bg: "#f8f0e8" },
  stamp("my_front", 4, 2), stamp("my_back", 112, 2), stamp("my_attack", 2, 70), stamp("my_sit", 112, 90))
