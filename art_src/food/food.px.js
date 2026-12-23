// Pratos do fogao (2026-12-23): icones 16x16 (14x14 + contorno). Mesma luz e
// mesmo contorno das colheitas. Louca reaproveitada: prato, tigela e forma.
pal({
  k: "#2b1a14", w: "#f6f0e0", W: "#d8cfb8", x: "#b3a78e",
  b: "#5f7fb8", B: "#3d568c", c: "#8fb0dc",
  y: "#f4d45a", Y: "#c9922c", p: "#d9ad6a", P: "#9c6b3a", t: "#6e4a2c",
  r: "#e8473e", R: "#a2263a", o: "#f39a35", O: "#b85d1f",
  g: "#7cc75a", G: "#4c9a3e", d: "#2f6a33", v: "#8a4ab0", V: "#52286e",
  q: "#e58cb0", Q: "#b85a82", m: "#a6d86a", M: "#5d9a3e", s: "#8a8452", S: "#5e5a30",
})
const I = { w: 14, h: 14, outline: "k" }
const plate = [ellipse(7, 10, 6, 3, "W"), ellipse(7, 9, 6, 3, "w"), ellipse(7, 9, 4, 1.5, "W")]
const bowl = (a, b) => [ellipse(7, 9, 6, 4, "b"), rect(0, 3, 14, 5, "."), (c) => { c.rect(1, 8, 12, 2, "b"); c.rect(2, 10, 10, 2, "b"); c.rect(4, 12, 6, 1, "B"); c.rect(9, 9, 3, 2, "B"); c.vline(2, 8, 2, "c") },
  ellipse(7, 7, 6, 2, "c"), ellipse(7, 7, 5, 1.5, a), hline(5, 6, 4, b)]
const pie = (a, b) => [ellipse(7, 9, 6, 4, "P"), ellipse(7, 7, 6, 4, "p"), ellipse(7, 7, 4, 2.5, a), px(5, 6, b), px(8, 6, b), px(7, 8, b), px(10, 7, b), px(3, 7, b)]

sprite("baked_potato", I, ...plate, ellipse(7, 7, 5, 3, "p"), hline(4, 9, 7, "P"), line(4, 6, 10, 7, "t"), rect(6, 4, 3, 2, "y"), px(8, 5, "Y"))
sprite("veggie_soup", I, ...bowl("o", "y"), px(4, 7, "g"), px(9, 7, "r"), px(7, 8, "g"))
sprite("omelet", I, ...plate, ellipse(7, 7, 5, 3, "y"), hline(3, 9, 8, "Y"), rect(4, 6, 2, 1, "r"), rect(8, 7, 2, 1, "r"), px(7, 5, "g"), px(6, 8, "g"), px(10, 6, "g"))
sprite("grilled_corn", I, line(1, 12, 4, 9, "t", 2), line(4, 9, 10, 3, "y", 4), line(6, 10, 12, 4, "Y"), px(6, 6, "t"), px(8, 5, "t"), px(8, 7, "t"), px(10, 5, "t"), px(6, 8, "t"), px(10, 3, "w"))
sprite("strawberry_shake", I, rect(3, 4, 8, 9, "q"), vline(3, 4, 9, "w"), vline(10, 4, 9, "Q"), hline(4, 12, 6, "Q"), rect(3, 3, 8, 2, "w"), line(8, 3, 11, 0, "r"), rect(4, 1, 3, 3, "r"), px(5, 0, "g"), px(5, 2, "y"))
sprite("green_salad", I, ...bowl("G", "g"), circ(4, 5, 2, "g"), circ(9, 5, 2, "m"), circ(7, 4, 2, "G"), rect(6, 6, 2, 2, "r"), px(11, 6, "r"), px(3, 4, "m"))
sprite("coconut_candy", I, ...plate, circ(4, 8, 2.5, "P"), circ(10, 8, 2.5, "P"), circ(4, 8, 1.5, "w"), circ(10, 8, 1.5, "w"), circ(7, 4, 2.5, "P"), circ(7, 4, 1.5, "w"), px(4, 9, "W"), px(10, 9, "W"), px(7, 5, "W"))
sprite("fruit_salad", I, ...bowl("q", "w"), rect(3, 4, 3, 3, "r"), px(4, 3, "g"), circ(9, 5, 1.5, "v"), circ(7, 3, 1.5, "v"), px(7, 2, "q"), px(9, 4, "q"), px(4, 5, "y"))
sprite("carrot_cake", I, poly([1, 7, 9, 3, 13, 6, 13, 11, 5, 13, 1, 12], "o"), poly([1, 6, 9, 2, 13, 5, 5, 8], "w"), line(2, 10, 12, 8, "w"), line(5, 13, 13, 10, "O"), rect(7, 3, 2, 2, "o"), px(8, 2, "g"))
sprite("pumpkin_pie", I, ...pie("o", "O"), rect(6, 5, 3, 2, "w"), px(7, 4, "w"))
sprite("corn_chowder", I, ...bowl("y", "w"), px(4, 7, "Y"), px(9, 7, "Y"), px(7, 7, "g"))
sprite("eggplant_lasagna", I, rect(1, 4, 12, 9, "p"), rect(1, 4, 12, 2, "y"), rect(1, 6, 12, 1, "r"), rect(1, 7, 12, 2, "v"), rect(1, 9, 12, 1, "w"), rect(1, 10, 12, 2, "r"), hline(1, 12, 12, "P"), px(3, 5, "Y"), px(8, 4, "Y"), rect(6, 3, 2, 1, "g"), px(4, 6, "y"), px(10, 6, "y"))
sprite("grape_tart", I, ...pie("V", "v"), px(6, 5, "q"), px(9, 6, "q"))
sprite("potato_gratin", I, rect(1, 6, 12, 6, "B"), rect(1, 6, 12, 2, "b"), rect(0, 6, 14, 1, "c"), ellipse(7, 5, 5, 2.5, "y"), px(4, 5, "Y"), px(7, 4, "Y"), px(9, 5, "Y"), px(6, 6, "P"), px(10, 6, "P"), px(5, 4, "w"))
sprite("cabbage_stew", I, ...bowl("v", "q"), px(4, 7, "o"), px(9, 7, "g"), px(7, 8, "V"))
sprite("melon_sorbet", I, rect(6, 9, 2, 3, "c"), rect(4, 12, 6, 1, "c"), poly([2, 7, 12, 7, 9, 10, 5, 10], "c"), circ(5, 5, 2.5, "m"), circ(9, 5, 2.5, "w"), circ(7, 3, 2.5, "m"), px(6, 2, "w"), px(4, 6, "M"), px(8, 5, "M"), px(10, 6, "W"))
sprite("mush", I, ...bowl("s", "m"), px(4, 7, "S"), px(8, 8, "S"), circ(9, 6, 1, "S"), px(6, 5, "s"), px(5, 3, "S"))
