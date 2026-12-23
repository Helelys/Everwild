// Haxe (Lumon Normal de criacao) a partir da arte do usuario (ref/haxe/haxe_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores (pxl trace da pose de frente), com o amarelo do bico e dos
// pes e o cinza dos chifres acrescentados no lugar de dois tons escuros repetidos.
use(["#060202", "#e8a733", "#291212", "#421d1e", "#b9ada0", "#773835", "#97313b", "#b04a43", "#8f685b", "#d43f47", "#c16448", "#b68477", "#d19f8f", "#dcb290", "#e9c9ae", "#f6dbbe"])
const S = 0.15
sprite("hx_front", { w: 83, h: 76 }, image("ref/haxe/ref_front.png", 0, 0, { scale: S }))
sprite("hx_back", { w: 73, h: 76 }, image("ref/haxe/ref_back.png", 0, 0, { scale: S }))
sprite("hx_attack", { w: 85, h: 74 }, image("ref/haxe/ref_attack.png", 0, 0, { scale: S }))
sprite("hx_sit", { w: 82, h: 40 }, image("ref/haxe/ref_sit.png", 0, 0, { scale: S }))
scene("review_haxe", { w: 190, h: 160, bg: "#f8f0e8" },
  stamp("hx_front", 4, 2), stamp("hx_back", 110, 2), stamp("hx_attack", 2, 82), stamp("hx_sit", 104, 116))
