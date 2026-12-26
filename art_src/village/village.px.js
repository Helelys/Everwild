// Projetos da vila (2026-12-23): quadro da praca, estufa, pier, cristal do
// centro de pesquisa e a praca em festa. Cores do celeiro e da vila.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  y: "#d9ae4c", Y: "#f0d072", o: "#b18533", n: "#7d5f30",
  f: "#a56e48", F: "#b98350", h: "#d2a05c", H: "#e6bd74",
  s: "#424c60", S: "#6d737b", z: "#8d939b", Z: "#b9c0c6", b: "#3d6aad", B: "#7cc8ff", c: "#bfe8ff",
  r: "#c8324a", R: "#8f2440", p: "#fff3d6", P: "#f2dfb4", q: "#d9bf8c",
  g: "#57964a", G: "#74bd5c", D: "#33643e", v: "#2b1f1a", e: "#e86a5c", u: "#8a4ab0", U: "#c48be0", V: "#52286e", a: "#9fd4d8", A: "#6faab8",
})
const post = (x, y, t, w = 4) => [rect(x, y, w, t, "m"), vline(x, y, t, "l"), vline(x + w - 1, y, t, "w")]

// ------------------------------------------------------------------- quadro
sprite("board", { w: 38, h: 36, outline: "k" },
  ...post(4, 10, 26), ...post(30, 10, 26),
  rect(2, 6, 34, 21, "w"), rect(4, 8, 30, 17, "F"), hline(2, 6, 34, "l"), hline(4, 8, 30, "f"),
  poly([0, 6, 5, 0, 33, 0, 38, 6], "r"), hline(5, 0, 28, "e"), hline(0, 5, 38, "R"),
  // avisos presos: um projeto em cada papel
  rect(6, 10, 8, 7, "p"), hline(7, 13, 6, "b"), hline(8, 14, 4, "B"), px(10, 10, "r"),
  rect(16, 9, 8, 8, "P"), poly([17, 14, 20, 11, 23, 14], "G"), hline(17, 15, 6, "g"), px(20, 9, "b"),
  rect(26, 11, 6, 7, "p"), rect(28, 13, 2, 4, "U"), px(29, 11, "r"),
  rect(8, 18, 9, 6, "p"), hline(9, 20, 7, "q"), hline(9, 22, 5, "q"), px(12, 18, "g"),
  rect(20, 19, 10, 5, "P"), hline(21, 21, 8, "e"), px(25, 19, "r"))

// ------------------------------------------------------------------- canteiros
const site = (name, w, h, posts) => sprite(name, { w, h, outline: "k" },
  rect(0, h - 20, w, 20, "f"),
  ...posts.map((x) => post(x, 6, h - 12)).flat(),
  rect(0, 5, w, 4, "m"), hline(0, 5, w, "l"), hline(0, 8, w, "w"),
  rect(4, 22, w - 8, 3, "m"), hline(4, 22, w - 8, "l"),
  rect(0, h - 8, w, 8, "S"), hline(0, h - 8, w, "z"), (c) => { for (let x = 9; x < w - 2; x += 12) c.vline(x, h - 7, 6, "s") },
  // vidros e tabuas esperando
  rect(w - 26, h - 20, 18, 14, "a"), box(w - 26, h - 20, 18, 14, "Z"), line(w - 22, h - 10, w - 14, h - 18, "c"),
  ...[0, 1, 2].map((i) => [rect(8 + i * 2, h - 6 - i * 4, 22 - i * 4, 4, "H"), hline(8 + i * 2, h - 3 - i * 4, 22 - i * 4, "f")]).flat())
site("site_greenhouse", 88, 54, [0, 28, 56, 84])
// Caixotes cobertos por lona: a obra pequena (pesquisa e praca).
sprite("site_small", { w: 34, h: 26, outline: "k" },
  rect(0, 10, 18, 16, "m"), box(0, 10, 18, 16, "w"), hline(0, 10, 18, "l"), line(2, 24, 15, 12, "l"),
  rect(16, 14, 18, 12, "l"), box(16, 14, 18, 12, "w"), vline(25, 15, 10, "w"),
  poly([3, 10, 7, 3, 20, 1, 26, 6, 30, 14, 14, 13], "b"), line(7, 4, 19, 2, "B"), line(12, 5, 14, 12, "s"))

// ------------------------------------------------------------------- estufa
sprite("greenhouse", { w: 94, h: 64, outline: "k" },
  // frente de vidro com plantas atras
  rect(6, 28, 82, 30, "a"),
  (c) => { for (let x = 10; x < 86; x += 9) { if (x > 34 && x < 56) continue
    c.ellipse(x + 2, 51, 4, 6, "g"); c.ellipse(x + 1, 49, 2, 4, "G"); c.px(x + 3, 47, "r"); c.px(x, 52, "Y"); c.px(x + 4, 53, "e") } },
  (c) => { for (const x of [12, 30, 62, 80]) { c.line(x, 44, x + 7, 31, "c"); c.line(x + 2, 44, x + 9, 31, "c") } },
  // montantes brancos
  (c) => { for (const x of [6, 20, 34, 58, 72, 86]) { c.rect(x, 28, 2, 30, "p"); c.vline(x + 1, 28, 30, "q") } c.hline(6, 40, 82, "p"); c.hline(6, 41, 82, "q") },
  // telhado de vidro em duas aguas
  poly([14, 4, 80, 4, 94, 29, 0, 29], "A"), poly([15, 5, 79, 5, 85, 15, 9, 15], "a"),
  (c) => { for (let i = 0; i <= 6; i++) c.line(15 + i * 10.7, 4, i * 15.6, 29, "p") ; c.hline(7, 16, 80, "p"); c.hline(7, 17, 80, "q")
    for (const x of [22, 50, 70]) { c.line(x, 13, x + 5, 6, "c"); c.line(x + 2, 13, x + 7, 6, "c") } },
  rect(12, 1, 70, 4, "p"), hline(12, 4, 70, "q"), rect(0, 27, 94, 3, "p"), hline(0, 29, 94, "q"),
  // porta e base de tijolo
  rect(36, 32, 22, 28, "q"), rect(38, 34, 18, 26, "c"), rect(38, 50, 18, 10, "p"), vline(46, 34, 26, "q"), vline(47, 34, 26, "q"),
  line(39, 46, 44, 37, "p"), line(49, 46, 54, 37, "p"), rect(44, 49, 2, 3, "o"), rect(48, 49, 2, 3, "o"),
  rect(4, 56, 32, 8, "e"), rect(58, 56, 32, 8, "e"), hline(4, 56, 32, "P"), hline(58, 56, 32, "P"),
  (c) => { for (const x0 of [4, 58]) { c.hline(x0, 60, 32, "R"); for (let i = 0; i < 4; i++) { c.vline(x0 + 5 + i * 8, 57, 3, "R"); c.vline(x0 + 1 + i * 8, 61, 3, "R") } } },
  rect(34, 60, 26, 4, "z"), hline(34, 60, 26, "Z"),
  // plaquinha com broto
  rect(40, 22, 14, 10, "m"), box(40, 22, 14, 10, "w"), vline(47, 26, 4, "G"), px(45, 25, "G"), px(46, 26, "G"), px(48, 25, "G"), px(49, 24, "G"))

for (const night of [false, true]) sprite(night ? "greenhouse_room_night" : "greenhouse_room", { w: 320, h: 192 },
  rect(0, 0, 320, 192, "v"),
  rect(60, 2, 200, 161, "k"), rect(140, 160, 40, 32, "k"),
  // parede do fundo, toda de vidro: jardim (ou ceu) la' fora
  rect(64, 4, 192, 36, night ? "s" : "B"),
  ...(night ? [rect(64, 30, 192, 10, "D")] : [rect(64, 28, 192, 12, "G"), rect(64, 34, 192, 6, "g")]),
  (c) => { for (let x = 70; x < 252; x += 23) { c.ellipse(x + 6, 29, 8, 6, night ? "D" : "g"); if (night) c.px(x + 3, 9 + (x % 13), "p"); else c.ellipse(x + 4, 27, 4, 3, "G") } },
  ...(night ? [circ(222, 13, 4, "p")] : [rect(80, 11, 14, 3, "p"), rect(84, 9, 7, 2, "p"), rect(196, 13, 18, 3, "p"), rect(200, 11, 9, 2, "p")]),
  (c) => { for (let x = 64; x <= 254; x += 27) { c.rect(x, 3, 3, 37, "p"); c.vline(x + 2, 3, 37, "q") } },
  rect(64, 2, 192, 4, "p"), hline(64, 5, 192, "q"), rect(64, 20, 192, 2, "p"),
  // mureta de tijolo
  rect(64, 38, 192, 10, "e"), hline(64, 38, 192, "P"), hline(64, 39, 192, "q"), hline(64, 47, 192, "R"),
  (c) => { c.hline(64, 43, 192, "R"); for (let x = 68; x < 256; x += 10) { c.vline(x, 40, 3, "R"); c.vline(x + 5, 44, 3, "R") } },
  // piso de lajotas e canteiros com borda de madeira
  rect(64, 48, 192, 112, "z"), rect(144, 160, 32, 32, "z"),
  (c) => { for (let y = 48; y < 192; y += 16) for (let x = 64; x < 256; x += 16) { if (y >= 160 && (x < 144 || x >= 176)) continue
    c.box(x, y, 16, 16, "S"); c.hline(x + 1, y + 1, 14, "Z"); c.vline(x + 1, y + 1, 14, "Z") } },
  ...[80, 176].map((x) => [rect(x - 3, 61, 70, 86, "w"), box(x - 3, 61, 70, 86, "d"), hline(x - 2, 62, 68, "l"), rect(x, 64, 64, 80, "n")]).flat(),
  // regador e vasos no canto
  ...[70, 250].map((x) => [ellipse(x, 53, 5, 5, "g"), ellipse(x - 1, 51, 3, 3, "G"), px(x - 2, 50, "r"), px(x + 2, 52, "Y"), rect(x - 4, 56, 9, 6, "e"), hline(x - 4, 56, 9, "P"), hline(x - 3, 62, 7, "R")]).flat())

// ------------------------------------------------------------------- pier
const planks = (x, y, w, t, gap = () => false) => (c) => { for (let j = 0; j < t; j += 6) { if (gap(j)) continue
  const s = (j * 7) % 3; c.rect(x + (s === 1 ? 1 : 0), y + j, w - s, 5, "l"); c.hline(x + (s === 1 ? 1 : 0), y + j, w - s, "h"); c.hline(x + (s === 1 ? 1 : 0), y + j + 4, w - s, "w"); c.hline(x, y + j + 5, w, "d")
  c.px(x + 3, y + j + 2, "d"); c.px(x + w - 5, y + j + 2, "d") } }
const pile = (x, y) => [rect(x, y, 6, 12, "m"), vline(x, y, 12, "l"), vline(x + 5, y, 12, "d"), rect(x, y, 6, 3, "H"), rect(x + 1, y + 1, 4, 1, "h"), hline(x - 1, y + 11, 8, "B")]
sprite("pier_new", { w: 72, h: 148 },
  planks(20, 0, 32, 100), planks(4, 96, 64, 48),
  box(3, 95, 66, 50, "k"), rect(20, 92, 32, 5, "l"), vline(19, 0, 96, "k"), vline(52, 0, 96, "k"), hline(19, 0, 34, "k"),
  ...[14, 44, 74].map((y) => [...pile(15, y), ...pile(51, y)]).flat(), ...[92, 134].map((y) => [...pile(0, y), ...pile(66, y)]).flat(),
  // boia e balde
  ring(60, 126, 4, "p"), px(60, 122, "r"), px(64, 126, "r"), px(56, 126, "r"), px(60, 130, "r"),
  rect(9, 104, 7, 7, "S"), hline(9, 104, 7, "Z"), rect(10, 105, 5, 1, "B"))
sprite("pier_broken", { w: 72, h: 148 },
  planks(20, 0, 32, 36, (j) => j === 18 || j === 30), rect(30, 24, 14, 5, "."),
  ...[14, 44, 74].map((y) => [...pile(15, y), ...(y === 44 ? [] : pile(51, y))]).flat(), ...pile(0, 134), ...pile(66, 92),
  line(24, 60, 44, 66, "m", 4), line(24, 59, 44, 65, "h"), line(30, 108, 40, 100, "m", 4), line(30, 107, 40, 99, "h"))
sprite("pier_site", { w: 72, h: 148 },
  planks(20, 0, 32, 66), ...[14, 44, 74].map((y) => [...pile(15, y), ...pile(51, y)]).flat(), ...[92, 134].map((y) => [...pile(0, y), ...pile(66, y)]).flat(),
  ...[0, 1, 2].map((i) => [rect(25 + i, 14 - i * 4, 22 - i * 2, 4, "H"), hline(25 + i, 17 - i * 4, 22 - i * 2, "f")]).flat())

// ------------------------------------------------- aparelho da Iara (cristal)
sprite("crystal", { w: 30, h: 42, outline: "k" },
  rect(5, 32, 20, 10, "S"), hline(5, 32, 20, "Z"), rect(3, 39, 24, 3, "s"), rect(8, 35, 5, 3, "c"), rect(16, 35, 2, 3, "G"), rect(20, 35, 2, 3, "r"),
  ring(15, 17, 13, "y"), ring(15, 17, 12, "o"), rect(13, 29, 5, 4, "o"),
  poly([15, 3, 21, 13, 18, 28, 12, 28, 9, 13], "u"), poly([15, 3, 9, 13, 12, 28, 14, 14], "U"), poly([15, 3, 21, 13, 14, 14], "c"), line(18, 28, 20, 14, "V"),
  px(4, 6, "c"), px(26, 5, "c"), px(27, 26, "c"))

// ------------------------------------------------------------------- festa
const flags = ["r", "Y", "b", "G", "U"]
const bunting = (name, w, sag) => sprite(name, { w, h: sag + 14 }, (c) => {
  const at = (x) => Math.round(1 + sag * 4 * (x / w) * (1 - x / w))
  for (let x = 0; x < w; x++) c.px(x, at(x), "k")
  for (let i = 0, x = 5; x < w - 9; x += 12, i++) { const col = flags[i % 5]
    for (let j = 0; j < 8; j++) { const half = Math.round((8 - j) / 2); c.hline(x + 4 - half - 1, at(x + 4) + 1 + j, half * 2 + 2, "k"); if (half > 0) c.hline(x + 4 - half, at(x + 4) + 1 + j, half * 2, col) } } })
bunting("bunting", 224, 12)
bunting("bunting_south", 62, 5)
sprite("arch", { w: 68, h: 58, outline: "k" },
  ...post(0, 6, 52), ...post(64, 6, 52), rect(0, 4, 68, 5, "m"), hline(0, 4, 68, "l"), hline(0, 8, 68, "w"),
  (c) => { for (let i = 0; i < 6; i++) { const x = 7 + i * 10; c.poly([x, 9, x + 7, 9, x + 3.5, 17], flags[i % 5]) }
    for (const x of [0, 62]) { c.ellipse(x + 3, 4, 4, 4, "g"); c.px(x + 1, 3, "r"); c.px(x + 4, 1, "Y"); c.px(x + 5, 5, "e"); c.px(x + 2, 6, "p") } },
  ellipse(34, 4, 6, 4, "g"), px(30, 3, "Y"), px(34, 1, "r"), px(37, 4, "p"), px(33, 6, "e"))
sprite("pot", { w: 14, h: 18, outline: "k" },
  ellipse(7, 6, 6, 5, "g"), ellipse(5, 4, 3, 2, "G"), rect(3, 3, 2, 2, "r"), rect(8, 2, 2, 2, "Y"), rect(6, 6, 2, 2, "p"), rect(10, 6, 2, 2, "e"),
  poly([2, 10, 12, 10, 10, 18, 4, 18], "e"), rect(1, 10, 12, 2, "P"), vline(9, 12, 6, "R"))
sprite("stall", { w: 50, h: 44, outline: "k" },
  ...post(2, 12, 32, 3), ...post(45, 12, 32, 3), rect(5, 16, 40, 12, "d"),
  // mercadoria em cima do balcao
  rect(0, 27, 50, 4, "H"), hline(0, 30, 50, "f"), rect(1, 31, 48, 13, "m"), (c) => { for (let x = 7; x < 49; x += 7) c.vline(x, 31, 13, "w") }, hline(1, 43, 48, "d"),
  poly([7, 27, 9, 21, 12, 27], "G"), poly([13, 27, 16, 20, 19, 27], "V"), circ(24, 24, 3, "o"), px(23, 23, "Y"), rect(30, 20, 6, 7, "z"), hline(30, 20, 6, "Z"), rect(38, 22, 6, 5, "e"), px(40, 21, "Y"),
  // toldo listrado
  (c) => { for (let i = 0; i < 7; i++) { const x = Math.round(i * 7.15), col = i % 2 ? "p" : "u"; c.rect(x, 2, 7, 12, col); c.rect(x, 12, 7, 4, col); c.hline(x + 1, 16, 5, col); c.hline(x, 11, 7, i % 2 ? "P" : "V") } },
  hline(0, 2, 50, "U"), rect(4, 0, 42, 2, "u"))

// ------------------------------------------------ desenhos do quadro (44x36)
const sky = [rect(0, 0, 44, 36, "B"), rect(0, 22, 44, 14, "g"), rect(5, 5, 9, 2, "p"), rect(30, 8, 8, 2, "p")]
sprite("pic_pier", { w: 44, h: 36 }, rect(0, 0, 44, 36, "b"), rect(0, 0, 44, 9, "H"), hline(0, 9, 44, "p"), (c) => { for (let i = 0; i < 9; i++) c.hline((i * 17) % 38, 12 + (i * 5) % 22, 5, "B") },
  planks(17, 2, 11, 24), planks(9, 22, 27, 12), box(8, 21, 29, 13, "k"))
sprite("pic_greenhouse", { w: 44, h: 36 }, ...sky, rect(7, 16, 30, 15, "a"), poly([12, 6, 32, 6, 39, 17, 5, 17], "A"), poly([12, 6, 32, 6, 35, 11, 9, 11], "c"),
  (c) => { for (const x of [7, 14, 28, 36]) c.vline(x, 16, 15, "p"); c.line(17, 6, 13, 16, "p"); c.line(27, 6, 30, 16, "p"); for (const x of [10, 24, 32]) { c.ellipse(x, 27, 2, 3, "G"); c.px(x, 25, "r") } }, rect(17, 19, 10, 12, "p"), rect(19, 21, 6, 8, "c"), rect(6, 29, 11, 3, "e"), rect(27, 29, 11, 3, "e"))
sprite("pic_research", { w: 44, h: 36 }, rect(0, 0, 44, 36, "V"), rect(0, 27, 44, 9, "s"), rect(14, 25, 16, 7, "S"), hline(14, 25, 16, "Z"), ring(22, 14, 10, "y"),
  poly([22, 3, 27, 11, 25, 24, 19, 24, 17, 11], "u"), poly([22, 3, 17, 11, 19, 24, 21, 12], "U"), poly([22, 3, 27, 11, 21, 12], "c"), px(6, 6, "c"), px(37, 9, "c"), px(9, 20, "p"), px(36, 22, "p"))
sprite("pic_festival", { w: 44, h: 36 }, ...sky, rect(0, 26, 44, 10, "z"), hline(0, 26, 44, "Z"), (c) => { for (let i = 0; i < 5; i++) c.poly([1 + i * 9, 2 + (i % 2), 8 + i * 9, 2 + (i % 2), 4 + i * 9, 9], flags[i]) },
  rect(12, 24, 20, 8, "m"), hline(12, 24, 20, "H"), rect(13, 17, 1, 8, "w"), rect(30, 17, 1, 8, "w"), (c) => { for (let i = 0; i < 5; i++) c.rect(11 + i * 4.4, 12, 5, 6, i % 2 ? "p" : "r") })
