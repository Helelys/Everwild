// Construcao e compra de Lumons de criacao (2026-12-22): canteiros de obra,
// plantas da Dalva e o sitio do fazendeiro na floresta. Cores do celeiro.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  y: "#d9ae4c", Y: "#f0d072", o: "#b18533", O: "#9a8442", n: "#7d5f30",
  f: "#a56e48", F: "#b98350", h: "#d2a05c", H: "#e6bd74",
  s: "#424c60", S: "#6d737b", z: "#8d939b", b: "#3d6aad", B: "#7cc8ff",
  r: "#c8324a", R: "#a34a56", p: "#fff3d6", P: "#f2dfb4", q: "#d9bf8c",
  g: "#57964a", G: "#74bd5c", v: "#2b1f1a", c: "#e86a5c", x: "#74324a",
})
sprite("_straw_a", "Y..\n.y.\n..o")
sprite("_straw_b", ".Y.y\ny..o")
sprite("_straw_c", "..Y\n.Y.\ny..")

// ------------------------------------------------------- canteiros de obra
// Base de pedra, esqueleto de madeira e escada; w/h sem o contorno.
const post = (x, y, h) => [rect(x, y, 4, h, "m"), vline(x, y, h, "l"), vline(x + 3, y, h, "w")]
const beam = (x, y, w) => [rect(x, y, w, 4, "m"), hline(x, y, w, "l"), hline(x, y + 3, w, "w")]
const site = (name, w, h, posts) => sprite(name, { w, h, outline: "k" },
  // chao de terra batida e parede baixa de pedra
  rect(0, h - 22, w, 22, "f"), scatter("_chip", 2, h - 20, w - 4, 10, 18, { clip: true }),
  // travessas de tras
  ...beam(4, h - 40, w - 8),
  ...posts.map((x) => post(x, 8, h - 14)).flat(),
  ...beam(0, 6, w), ...beam(4, 22, w - 8),
  // escoras em diagonal
  line(6, 24, 18, 10, "l", 2), line(w - 8, 24, w - 20, 10, "w", 2),
  rect(0, h - 9, w, 9, "S"), hline(0, h - 9, w, "z"), hline(0, h - 1, w, "s"),
  (c) => { for (let x = 9; x < w - 2; x += 12) c.vline(x, h - 8, 7, "s") },
  // escada encostada
  vline(Math.round(w * 0.62), 2, h - 6, "y"), vline(Math.round(w * 0.62) + 8, 2, h - 6, "o"),
  (c) => { for (let y = 6; y < h - 6; y += 6) c.hline(Math.round(w * 0.62) + 1, y, 7, "Y") },
  // pilha de tabuas na frente
  ...[0, 1, 2].map((i) => [rect(7 + i * 2, h - 6 - i * 4, 26 - i * 4, 4, "H"), hline(7 + i * 2, h - 3 - i * 4, 26 - i * 4, "f"), rect(7 + i * 2, h - 6 - i * 4, 2, 4, "h")]).flat())
sprite("_chip", "hF")
site("site_coop", 76, 56, [0, 24, 48, 72])
site("site_barn", 104, 68, [0, 33, 67, 100])

// ------------------------------------------------- plantas (icones 16x16)
const plan = (name, ...art) => sprite(name, { w: 14, h: 14, outline: "k" },
  rect(1, 1, 12, 12, "b"), rect(0, 0, 3, 14, "P"), rect(1, 0, 1, 14, "p"), hline(3, 1, 10, "B"), ...art)
plan("plan_coop", line(4, 6, 8, 3, "p"), line(8, 3, 12, 6, "p"), box(5, 6, 7, 6, "p"), rect(8, 8, 1, 2, "p"), rect(7, 9, 3, 2, "p"))
plan("plan_barn", px(8, 3, "p"), line(7, 3, 5, 4, "p"), line(9, 3, 11, 4, "p"), box(4, 5, 9, 7, "p"), line(6, 7, 10, 11, "p"), line(10, 7, 6, 11, "p"))

// ------------------------------------------------------- sitio na floresta
const fpost = (x, y, h) => [rect(x, y, 4, h, "m"), vline(x, y, h, "l"), vline(x + 3, y, h, "w"), hline(x, y, 4, "H")]
sprite("fence_h", { w: 128, h: 18, outline: "k" },
  ...[5, 11].map((y) => [rect(2, y, 124, 3, "m"), hline(2, y, 124, "l"), hline(2, y + 2, 124, "w")]).flat(),
  ...[0, 31, 62, 93, 124].map((x) => fpost(x, 0, 18)).flat())
sprite("fence_v", { w: 4, h: 62, outline: "k" },
  rect(1, 2, 2, 58, "m"), vline(1, 2, 58, "l"), ...[0, 22, 44].map((y) => fpost(0, y, 18)).flat())

const wheel = (x, y) => [circ(x, y, 7, "w"), circ(x, y, 5, "v"), line(x - 5, y, x + 5, y, "m"), line(x, y - 5, x, y + 5, "m"),
  line(x - 3, y - 3, x + 3, y + 3, "m"), line(x - 3, y + 3, x + 3, y - 3, "m"), circ(x, y, 1, "H")]
sprite("cart", { w: 56, h: 36, outline: "k" },
  // feno empilhado
  poly([5, 17, 9, 7, 19, 2, 30, 1, 39, 6, 43, 17], "y"), scatter("_straw_*", 5, 2, 38, 15, 40, { on: "y", clip: true, rflip: "xy" }),
  // caixa de tabuas e varal
  rect(2, 16, 43, 11, "m"), hline(2, 16, 43, "H"), hline(2, 17, 43, "l"), hline(2, 21, 43, "w"), hline(2, 26, 43, "d"),
  ...[2, 16, 30, 42].map((x) => vline(x, 16, 11, "w")), line(45, 24, 55, 31, "m", 2),
  ...wheel(13, 28), ...wheel(35, 28))

// Placa com um ovo e uma leiteira.
sprite("yard_sign", { w: 30, h: 30, outline: "k" },
  ...fpost(5, 12, 18), ...fpost(21, 12, 18),
  rect(0, 1, 30, 17, "l"), box(0, 1, 30, 17, "w"), hline(1, 2, 28, "H"),
  ellipse(9, 9.5, 3.5, 5, "p"), px(8, 9, "c"), px(10, 12, "c"), px(10, 7, "c"),
  rect(18, 8, 8, 8, "z"), rect(20, 5, 4, 3, "S"), rect(19, 4, 6, 2, "p"), vline(19, 9, 6, "p"), vline(25, 8, 8, "S"))
