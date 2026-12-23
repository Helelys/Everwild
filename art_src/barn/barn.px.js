// Celeiro (2026-12-22): o predio vermelho na fazenda, a sala (dia e noite), a
// bancada dos latoes, o cocho e o leite de Terrabell. Mesmas cores do galinheiro.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  y: "#d9ae4c", Y: "#f0d072", o: "#b18533", O: "#9a8442", n: "#7d5f30",
  f: "#a56e48", F: "#b98350", h: "#d2a05c", H: "#e6bd74",
  s: "#424c60", S: "#6d737b", z: "#8d939b", b: "#3d6aad", B: "#7cc8ff",
  r: "#c8324a", R: "#a34a56", p: "#fff3d6", P: "#f2dfb4", q: "#d9bf8c",
  g: "#57964a", G: "#74bd5c", v: "#2b1f1a", c: "#e86a5c", x: "#74324a",
})

// Elipse cheia dentro do retangulo x, y, w, h.
const fillEl = (x, y, w, h, color) => (c) => {
  for (let j = 0; j < h; j++) {
    const t = (j + 0.5 - h / 2) / (h / 2), half = (w / 2) * Math.sqrt(1 - t * t)
    const a = Math.round(x + w / 2 - half), b = Math.round(x + w / 2 + half)
    if (b > a) c.hline(a, y + j, b - a, color)
  }
}

// Palha: tufos curtos, usados na cama do chao, nos ninhos e nos fardos.
sprite("_straw_a", "Y..\n.y.\n..o")
sprite("_straw_b", ".Y.y\ny..o")
sprite("_straw_c", "..Y\n.Y.\ny..")

// ---------------------------------------------------------------- por fora
// Telhado de celeiro (duas inclinacoes de cada lado), tabuas vermelhas e ripas claras.
const EDGE = [[0, 50], [12, 30], [34, 12], [58, 2], [82, 12], [104, 30], [116, 50]]
const top = (x) => {
  for (let i = 1; i < EDGE.length; i++) if (x <= EDGE[i][0]) {
    const [a, b] = [EDGE[i - 1], EDGE[i]]
    return Math.round(a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]))
  }
  return 50
}
// Porta com moldura e travessas em X.
const leaf = (x, y, w, h) => [rect(x, y, w, h, "x"), box(x, y, w, h, "P"),
  line(x + 1, y + 1, x + w - 2, y + h - 2, "q"), line(x + w - 2, y + 1, x + 1, y + h - 2, "q")]
sprite("barn_exterior", { w: 116, h: 110, outline: "k" },
  (c) => { for (let x = 6; x < 110; x++) c.vline(x, top(x), 108 - top(x), (x - 6) % 7 === 0 ? "x" : (x - 6) % 7 === 1 ? "c" : "R") },
  // sombra do beiral
  (c) => { for (let x = 6; x < 110; x++) c.vline(x, top(x) + 8, 3, "x") },
  // cantos e viga
  rect(6, 50, 4, 58, "P"), rect(106, 50, 4, 58, "q"), rect(10, 56, 96, 3, "P"), hline(10, 58, 96, "q"),
  // base de pedra
  rect(6, 101, 104, 8, "S"), hline(6, 101, 104, "z"), hline(6, 108, 104, "s"),
  (c) => { for (let x = 15; x < 108; x += 12) c.vline(x, 102, 6, "s") },
  // telhado
  (c) => { for (let x = 0; x < 116; x++) { const y = top(x); c.vline(x, y, 8, "s"); c.vline(x, y, 2, "z"); c.vline(x, y + 2, 3, "S"); if (x % 8 === 3) c.vline(x, y + 1, 6, "k") } },
  // palheiro: abertura com feno saindo
  rect(46, 25, 24, 22, "P"), rect(48, 27, 20, 18, "v"), rect(48, 36, 20, 9, "y"), hline(50, 35, 6, "y"), hline(58, 34, 7, "y"),
  scatter("_straw_*", 48, 34, 20, 13, 22, { on: "y", clip: true, rflip: "xy" }), hline(44, 47, 28, "q"),
  px(52, 48, "y"), px(53, 49, "o"), px(61, 48, "Y"), px(62, 48, "y"), px(62, 49, "y"),
  rect(55, 14, 6, 6, "d"), rect(57, 13, 2, 9, "l"), // roldana
  // porta dupla
  rect(38, 64, 40, 44, "P"), ...leaf(40, 66, 18, 42), ...leaf(58, 66, 18, 42), rect(56, 85, 1, 4, "Y"), rect(59, 85, 1, 4, "Y"),
  hline(36, 108, 44, "z"), hline(36, 109, 44, "S"),
  // janelas
  ...[18, 86].map((x) => [rect(x, 68, 12, 14, "P"), rect(x + 2, 70, 8, 10, "v"), hline(x + 2, 74, 8, "P"), vline(x + 6, 70, 10, "P"), hline(x - 1, 82, 14, "q")]).flat())

// ---------------------------------------------------------------- por dentro
for (const night of [false, true]) sprite(night ? "barn_room_night" : "barn_room", { w: 352, h: 192 },
  rect(0, 0, 352, 192, "v"),
  rect(19, 1, 314, 171, "x"), rect(20, 2, 312, 169, "k"), rect(155, 168, 42, 24, "x"), rect(156, 168, 40, 24, "k"),
  // parede de tabuas em pe', vermelha
  rect(24, 4, 304, 60, "R"),
  (c) => { for (let x = 24; x < 328; x += 8) { c.vline(x, 4, 60, "x"); c.vline(x + 1, 4, 60, "c") } },
  rect(24, 3, 304, 5, "d"), hline(24, 7, 304, "k"), rect(24, 34, 304, 4, "w"), hline(24, 34, 304, "l"), hline(24, 37, 304, "d"),
  ...[24, 122, 222, 320].map((x) => [rect(x, 4, 8, 60, "w"), vline(x, 8, 56, "l"), vline(x + 7, 8, 56, "d")]).flat(),
  rect(24, 60, 304, 4, "d"),
  // janelas
  ...[66, 262].map((x) => [rect(x, 11, 26, 20, "d"), rect(x + 2, 13, 22, 16, night ? "k" : "B"), rect(x + 2, 23, 22, 6, night ? "s" : "G"),
    night ? rect(x + 18, 15, 2, 2, "p") : rect(x + 4, 15, 5, 3, "p"), rect(x + 12, 13, 2, 16, "w"), hline(x + 2, 21, 22, "w"), hline(x - 1, 31, 28, "l")]).flat(),
  // lampiao na coluna do meio
  ...[126, 226].map((x) => [vline(x, 14, 4, "k"), rect(x - 3, 18, 7, 9, "k"), rect(x - 2, 20, 5, 5, night ? "Y" : "o")]).flat(),
  // piso de pedra batida
  rect(24, 64, 304, 104, "q"),
  (c) => { for (let row = 0; row < 11; row++) { const y = 64 + row * 10
    c.hline(24, Math.min(y + 9, 167), 304, "F")
    for (let x = 24 + (row % 2) * 12; x < 328; x += 24) c.vline(x, y, Math.min(9, 168 - y), "F") } },
  rect(160, 168, 32, 24, "q"), (c) => { for (let y = 173; y < 192; y += 10) c.hline(160, y, 32, "F") },
  hline(24, 64, 304, "f"), hline(24, 65, 304, "F"),
  ...(night ? [] : [poly([64, 70, 90, 70, 74, 116, 48, 116], "P"), poly([260, 70, 286, 70, 270, 116, 244, 116], "P")]),
  // cama de feno
  fillEl(44, 104, 104, 50, "o"), fillEl(46, 104, 100, 47, "y"), fillEl(206, 100, 104, 50, "o"), fillEl(208, 100, 100, 47, "y"),
  scatter("_straw_*", 44, 104, 104, 50, 200, { on: "y", clip: true, rflip: "xy" }),
  scatter("_straw_*", 206, 100, 104, 50, 200, { on: "y", clip: true, rflip: "xy", seed: 7 }),
  scatter("_straw_b", 30, 90, 290, 74, 22, { on: "q", clip: true, rflip: "xy", seed: 3 }))

// Bancada com 6 lugares para os latoes.
sprite("milk_bench", { w: 80, h: 18, outline: "k" },
  rect(0, 0, 80, 7, "m"), hline(0, 0, 80, "l"), hline(0, 3, 80, "w"), hline(0, 6, 80, "d"),
  rect(0, 7, 80, 5, "w"), hline(0, 7, 80, "d"), rect(3, 12, 6, 6, "w"), rect(71, 12, 6, 6, "w"), rect(37, 12, 6, 6, "w"))
sprite("milk_can", { w: 9, h: 13, outline: "k" },
  rect(2, 0, 5, 2, "p"), rect(1, 2, 7, 1, "z"), rect(2, 3, 5, 2, "S"), rect(0, 5, 9, 8, "z"), vline(1, 5, 8, "p"), vline(8, 5, 8, "S"), vline(7, 5, 8, "S"), hline(0, 9, 9, "S"), hline(0, 12, 9, "s"))
// Leite de Terrabell (icone 16x16): garrafa com rotulo de pedra.
sprite("milk", { w: 14, h: 14, outline: "k" },
  rect(5, 0, 4, 2, "R"), rect(5, 2, 4, 2, "P"), rect(4, 4, 6, 1, "p"), rect(3, 5, 8, 9, "p"), vline(10, 5, 9, "q"), vline(9, 5, 9, "P"), hline(3, 13, 8, "q"),
  rect(4, 8, 5, 3, "S"), px(5, 8, "z"), px(7, 9, "g"))
sprite("trough", { w: 54, h: 18, outline: "k" },
  rect(0, 4, 54, 11, "S"), hline(0, 4, 54, "z"), hline(0, 14, 54, "s"), rect(3, 1, 48, 6, "s"), rect(4, 2, 46, 5, "b"), hline(8, 3, 14, "B"), hline(30, 4, 9, "B"),
  (c) => { for (let x = 9; x < 54; x += 11) c.vline(x, 8, 6, "s") }, px(20, 9, "g"), px(21, 9, "G"), px(43, 11, "g"), rect(4, 15, 6, 3, "s"), rect(44, 15, 6, 3, "s"))
