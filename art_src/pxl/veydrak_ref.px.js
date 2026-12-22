// Veydrak a partir da arte de referencia do usuario (ref/veydrak/veydrak_ref.webp).
// As 4 poses sao reduzidas ao tamanho real do pixel e quantizadas numa paleta
// unica de 16 cores, tirada da pose de frente (pxl trace): rocha escura,
// cristais azuis e roxos e o cabo de madeira da picareta.
use(["#04050b", "#0f1023", "#1b1b3a", "#292a53", "#27248e", "#3d426f", "#1a43bc", "#7f1ecd", "#765c59", "#56609e", "#1d6ce4", "#7184b9", "#4090f1", "#d275f1", "#48baef", "#8de1f7"])
const S = 120 / 786
sprite("vy_front", { w: 103, h: 74 }, image("ref/veydrak/ref_front.png", 0, 0, { scale: S }))
sprite("vy_back", { w: 93, h: 75 }, image("ref/veydrak/ref_back.png", 0, 0, { scale: S }))
sprite("vy_attack", { w: 120, h: 75 }, image("ref/veydrak/ref_attack.png", 0, 0, { scale: S }))
sprite("vy_sit", { w: 115, h: 53 }, image("ref/veydrak/ref_sit.png", 0, 0, { scale: S }),
  // A fumaca (semitransparente) virava pontinhos de madeira: some.
  recolor({ 8: "_" }, [0, 0, 115, 30]))
scene("review_veydrak", { w: 250, h: 160, bg: "#f8f0e8" },
  stamp("vy_front", 4, 2), stamp("vy_back", 140, 2), stamp("vy_attack", 2, 82), stamp("vy_sit", 132, 104))
