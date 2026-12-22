// Culturas por estacao (2026-12-22): estagios (semente, broto, madura), icone da
// colheita e pacote de sementes. Mesmo jeito da cenoura: contorno escuro, 16x24.
pal({
  k: "#2b1a14", g: "#7cc75a", G: "#4c9a3e", d: "#2f6a33",
  t: "#a8784a", T: "#6e4a2c", s: "#8a5a34", S: "#5e3a22",
  p: "#d9ad6a", P: "#9c6b3a", r: "#e8473e", R: "#a2263a", y: "#f4d45a", Y: "#c9922c",
  w: "#f6f0e0", W: "#d8cfb8", m: "#a6d86a", M: "#5d9a3e", o: "#f39a35", O: "#b85d1f",
  v: "#8a4ab0", V: "#52286e", u: "#8a5cc4", U: "#4f2e86", q: "#b85aa6", Q: "#7a2e72",
  b: "#6fae8c", B: "#3a7460", c: "#b0569a", C: "#6a2c66", e: "#d58cc2",
  x: "#9a8452", X: "#5e5030",
})
ramps("kdGg", "kTt", "kSs", "kPp", "kRr", "kYy", "WWw", "kMm", "kOo", "kVv", "kUu", "kQq", "kBb", "kCce", "kXx")

const BR = (x, y) => x + y > 20   // lado de baixo/direita na sombra (luz do alto a esquerda)
const M = { w: 14, h: 22, outline: "k" }
const I = { w: 14, h: 14, outline: "k" }

// Estagios comuns a todas.
sprite("seed", M, ellipse(7, 20, 4, 1.5, "s"), px(5, 20, "S"), px(9, 20, "S"), px(7, 19, "t"))
sprite("sprout", M, ellipse(7, 20, 3, 1, "s"), vline(7, 12, 9, "G"), ellipse(4, 12, 3, 1.5, "g"), ellipse(10, 12, 3, 1.5, "g"),
  px(4, 13, "G"), px(10, 13, "G"))
sprite("withered", M, ellipse(7, 20, 3, 1, "S"), line(7, 21, 7, 10, "x", 2), line(7, 12, 2, 15, "X"), line(7, 13, 12, 16, "x"),
  line(7, 10, 4, 8, "X"), shade(BR))

const mature = {
  potato: [circ(7, 13, 5, "G"), circ(4, 11, 3, "g"), circ(10, 11, 3, "g"), circ(7, 9, 3, "g"),
    ellipse(4, 19, 2, 1.5, "p"), ellipse(10, 19, 2, 1.5, "p"), px(3, 19, "P"), px(10, 20, "P"), px(7, 7, "w"), px(4, 9, "w")],
  strawberry: [circ(4, 15, 3, "G"), circ(10, 15, 3, "G"), circ(7, 12, 3, "g"), px(7, 9, "w"),
    rect(2, 18, 2, 3, "r"), rect(6, 17, 3, 3, "r"), rect(11, 18, 2, 3, "r"), px(7, 18, "y"), px(2, 19, "y"), px(12, 19, "y")],
  tomato: [vline(11, 2, 20, "T"), line(6, 21, 6, 4, "G", 2), circ(4, 7, 2, "g"), circ(9, 10, 2, "g"), circ(4, 13, 2, "g"),
    circ(9, 16, 2, "g"), circ(3, 10, 2, "r"), circ(9, 13, 2, "r"), circ(4, 17, 2, "r"), px(3, 9, "y")],
  corn: [line(7, 21, 7, 3, "G", 2), line(7, 15, 1, 10, "g"), line(7, 13, 13, 8, "g"), line(7, 19, 2, 16, "G"), line(7, 18, 13, 15, "G"),
    ellipse(10, 10, 2, 4, "y"), px(9, 7, "Y"), px(10, 12, "Y"), line(8, 13, 10, 15, "g"), px(6, 1, "y"), px(8, 1, "y"), px(7, 0, "Y")],
  melon: [circ(3, 15, 3, "G"), circ(11, 14, 3, "G"), circ(7, 11, 2, "g"), ellipse(7, 17, 5, 4, "m"),
    vline(5, 14, 7, "M"), vline(7, 13, 8, "M"), vline(9, 14, 7, "M")],
  pumpkin: [circ(3, 12, 3, "G"), circ(11, 12, 3, "G"), ellipse(7, 17, 6, 4, "o"), vline(5, 14, 7, "O"), vline(9, 14, 7, "O"),
    rect(6, 11, 2, 3, "T")],
  eggplant: [vline(7, 9, 12, "d"), circ(7, 8, 4, "G"), circ(4, 10, 3, "g"), circ(10, 10, 3, "g"),
    ellipse(4, 16, 2, 3, "v"), ellipse(10, 17, 2, 3, "v"), px(4, 13, "g"), px(10, 14, "g")],
  grape: [vline(1, 2, 20, "T"), vline(12, 2, 20, "T"), hline(1, 3, 12, "T"), circ(4, 5, 2, "g"), circ(9, 5, 2, "G"),
    poly([2, 8, 8, 8, 5, 16], "u"), poly([7, 10, 12, 10, 10, 18], "u"), px(3, 10, "U"), px(5, 12, "U"), px(9, 12, "U"), px(10, 15, "U")],
  turnip: [line(7, 13, 3, 3, "G", 2), line(7, 13, 7, 2, "g", 2), line(7, 13, 11, 3, "G", 2), circ(7, 17, 4, "w"),
    clip((x, y) => y < 16, circ(7, 17, 4, "q")), px(7, 21, "W")],
  kale: [rect(6, 18, 2, 4, "d"), circ(4, 12, 4, "B"), circ(10, 12, 4, "B"), circ(7, 9, 4, "b"), circ(7, 15, 4, "b"),
    px(5, 9, "B"), px(9, 10, "B"), px(6, 15, "B"), px(9, 16, "B")],
  red_cabbage: [circ(7, 15, 6, "C"), circ(7, 14, 4, "c"), line(5, 12, 7, 17, "C"), line(9, 12, 8, 16, "C"), px(6, 12, "e"), px(5, 13, "e")],
}
const icons = {
  potato: [ellipse(7, 7, 6, 5, "p"), px(4, 6, "P"), px(9, 8, "P"), px(7, 4, "P")],
  strawberry: [ellipse(7, 8, 5, 5, "r"), clip((x, y) => y > 10, ellipse(7, 8, 3, 6, "r")), rect(5, 1, 5, 2, "g"), px(7, 0, "G"),
    px(5, 6, "y"), px(9, 6, "y"), px(7, 9, "y"), px(5, 10, "y"), px(9, 10, "y")],
  tomato: [circ(7, 8, 6, "r"), px(7, 2, "G"), hline(5, 3, 5, "g"), px(5, 6, "w")],
  corn: [ellipse(7, 7, 3, 6, "y"), px(6, 4, "Y"), px(8, 7, "Y"), px(6, 10, "Y"), line(3, 13, 1, 4, "G"), line(11, 13, 13, 4, "G"),
    line(4, 13, 3, 6, "g"), line(10, 13, 11, 6, "g")],
  melon: [circ(7, 7, 6, "m"), vline(4, 2, 11, "M"), vline(7, 1, 13, "M"), vline(10, 2, 11, "M")],
  pumpkin: [ellipse(7, 8, 6, 5, "o"), vline(4, 4, 9, "O"), vline(10, 4, 9, "O"), rect(6, 1, 2, 3, "T")],
  eggplant: [ellipse(7, 8, 4, 6, "v"), rect(5, 1, 5, 2, "g"), px(7, 0, "G"), px(5, 6, "u")],
  grape: [circ(4, 4, 2, "u"), circ(9, 4, 2, "u"), circ(7, 7, 2, "u"), circ(4, 8, 2, "u"), circ(10, 8, 2, "u"), circ(7, 11, 2, "u"),
    px(4, 3, "e"), px(7, 6, "e"), hline(5, 0, 4, "g")],
  turnip: [circ(7, 9, 5, "w"), clip((x, y) => y < 8, circ(7, 9, 5, "q")), line(7, 4, 4, 0, "G"), line(7, 4, 10, 0, "g"), px(7, 13, "W")],
  kale: [circ(4, 6, 4, "B"), circ(10, 6, 4, "B"), circ(7, 4, 3, "b"), circ(7, 9, 3, "b"), rect(6, 11, 2, 3, "d")],
  red_cabbage: [circ(7, 7, 6, "C"), circ(7, 7, 4, "c"), line(5, 4, 7, 10, "C"), line(9, 4, 8, 9, "C"), px(5, 5, "e")],
}
const tone = { potato: "p", strawberry: "r", tomato: "r", corn: "y", melon: "m", pumpkin: "o", eggplant: "v", grape: "u",
  turnip: "q", kale: "b", red_cabbage: "c" }

for (const id of Object.keys(mature)) {
  sprite("_" + id + "_m", M, ...mature[id], shade(BR, 1, 1))
  sprite(id + "_stages", { w: 48, h: 24 }, stamp("seed", 0, 0), stamp("sprout", 16, 0), stamp("_" + id + "_m", 32, 0))
  sprite(id + "_icon", I, ...icons[id], shade((x, y) => x + y > 17, 1, 1))
  // Pacote de sementes: papel claro com a fruta pequena no meio.
  sprite(id + "_seeds", I, rect(1, 0, 12, 14, "w"), rect(2, 1, 10, 12, "W"), rect(3, 2, 8, 10, "w"),
    circ(7, 7, 3, tone[id]), px(7, 3, "G"), px(6, 4, "g"), shade([9, 8, 3, 4], 1, 0.7))
}
