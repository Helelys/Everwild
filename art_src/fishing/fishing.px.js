// Pesca (2026-12-23): vara, 12 peixes e 4 pratos, icones 16x16 (14x14 +
// contorno). Mesmo contorno e mesma luz (de cima, esquerda) dos pratos.
pal({
  k: "#2b1a14", w: "#f6f0e0", W: "#d8cfb8", x: "#b3a78e",
  b: "#5f7fb8", B: "#3d568c", c: "#8fb0dc", a: "#c9dcef",
  y: "#f4d45a", Y: "#c9922c", p: "#d9ad6a", P: "#9c6b3a", t: "#6e4a2c",
  r: "#e8473e", R: "#a2263a", o: "#f39a35", O: "#b85d1f",
  g: "#7cc75a", G: "#4c9a3e", d: "#2f6a33", v: "#8a4ab0", V: "#52286e",
  q: "#e58cb0", Q: "#b85a82", s: "#8a8452", S: "#5e5a30", n: "#59677a", N: "#39424f", i: "#aab6c4",
})
const I = { w: 14, h: 14, outline: "k" }
// Peixe de lado, cabeca a' esquerda: dorso, corpo, barriga, cauda e olho.
const fish = (back, body, belly, { h = 3, tail = back, fin = back } = {}) => [
  poly([9, 7, 13, 3, 12, 7, 13, 11], tail),
  ellipse(5, 7, 5, h, body), clip([0, 0, 11, 7 - h + 2], ellipse(5, 7, 5, h, back)),
  clip([0, 7 + h - 1, 11, 4], ellipse(5, 7, 5, h, belly)),
  line(4, 7 - h - 1, 7, 7 - h, fin), px(6, 8, fin), px(7, 8, fin), px(2, 6, "k"), px(2, 5, "w")]

sprite("fishing_rod", I, line(1, 12, 10, 2, "P"), line(1, 13, 4, 10, "t", 2), px(3, 12, "i"), px(4, 11, "i"), line(10, 2, 12, 1, "p"),
  vline(12, 2, 7, "w"), rect(11, 9, 3, 2, "r"), rect(11, 11, 3, 1, "w"))
sprite("bobber", { w: 4, h: 5, outline: "k" }, rect(0, 1, 4, 2, "r"), rect(1, 0, 2, 1, "r"), rect(0, 3, 4, 1, "w"), rect(1, 4, 2, 1, "W"), px(1, 1, "q"))
// Praia
sprite("sardine", I, ...fish("b", "a", "w", { h: 2 }), hline(3, 7, 5, "c"), px(5, 6, "B"), px(7, 6, "B"))
sprite("flounder", I, poly([8, 7, 13, 2, 12, 7, 13, 12], "O"), ellipse(5, 7, 5, 4, "P"), ellipse(5, 7, 3.5, 2.5, "p"), line(3, 2, 7, 2, "O"), line(3, 12, 7, 12, "O"), px(2, 5, "k"), px(4, 4, "k"), px(2, 4, "w"), px(4, 3, "w"), px(6, 6, "t"), px(7, 9, "t"), px(4, 8, "t"))
sprite("squid", I, poly([7, 0, 11, 5, 9, 7, 5, 7, 3, 5], "q"), rect(5, 3, 5, 5, "q"), vline(9, 3, 5, "Q"), px(6, 2, "w"), px(5, 7, "k"), px(8, 7, "k"), vline(4, 9, 4, "Q"), vline(6, 9, 5, "q"), vline(8, 9, 5, "Q"), vline(10, 8, 4, "q"), rect(5, 8, 5, 1, "Q"))
sprite("swordfish", I, line(0, 8, 4, 7, "i"), poly([10, 6, 13, 2, 12, 6, 13, 11], "B"), ellipse(7, 7, 4, 2.5, "b"), rect(4, 8, 6, 2, "a"), poly([6, 5, 7, 1, 10, 5], "V"), px(5, 6, "k"), hline(6, 6, 4, "c"))
// Lago da fazenda
sprite("carp", I, ...fish("Y", "p", "w"), px(5, 7, "Y"), px(7, 6, "P"), px(4, 8, "P"), px(0, 9, "t"))
sprite("tilapia", I, ...fish("n", "i", "a", { h: 4 }), vline(5, 4, 6, "n"), vline(8, 5, 5, "n"), px(4, 9, "q"))
sprite("catfish", I, ...fish("N", "n", "i"), line(0, 9, 0, 12, "N"), line(2, 10, 3, 12, "N"), px(0, 5, "N"))
sprite("golden_koi", I, ...fish("o", "y", "w", { tail: "r", fin: "r" }), rect(4, 5, 2, 2, "r"), rect(7, 6, 2, 2, "o"), px(3, 4, "w"), px(11, 1, "w"), px(12, 0, "y"), px(12, 1, "y"))
// Lago da floresta
sprite("trout", I, ...fish("G", "g", "w", { h: 3 }), hline(3, 7, 6, "q"), px(4, 5, "d"), px(6, 5, "d"), px(8, 6, "d"))
sprite("peacock_bass", I, ...fish("s", "y", "o", { h: 4 }), vline(4, 4, 4, "S"), vline(6, 4, 4, "S"), vline(8, 5, 3, "S"), px(11, 7, "k"))
sprite("eel", I, line(1, 4, 4, 3, "d", 3), line(4, 3, 7, 7, "d", 3), line(7, 7, 10, 10, "d", 3), line(10, 10, 13, 8, "d", 2), line(1, 5, 4, 5, "y"), line(4, 5, 7, 9, "y"), px(1, 3, "w"), px(2, 3, "k"))
sprite("moonfish", I, circ(6, 7, 5, "c"), circ(6, 6, 4, "a"), poly([10, 7, 13, 3, 13, 11], "v"), poly([5, 2, 8, 0, 8, 3], "v"), poly([5, 12, 8, 13, 8, 11], "v"), px(3, 5, "k"), px(3, 4, "w"), px(6, 6, "w"), px(8, 8, "b"), px(5, 9, "b"), px(8, 4, "w"))
// Pratos
const plate = [ellipse(7, 10, 6, 3, "W"), ellipse(7, 9, 6, 3, "w"), ellipse(7, 9, 4, 1.5, "W")]
const bowl = (a, b) => [ellipse(7, 9, 6, 4, "b"), rect(0, 3, 14, 5, "."), (c) => { c.rect(1, 8, 12, 2, "b"); c.rect(2, 10, 10, 2, "b"); c.rect(4, 12, 6, 1, "B"); c.rect(9, 9, 3, 2, "B"); c.vline(2, 8, 2, "c") },
  ellipse(7, 7, 6, 2, "c"), ellipse(7, 7, 5, 1.5, a), hline(5, 6, 4, b)]
sprite("grilled_sardine", I, line(0, 13, 13, 0, "P"), line(3, 10, 10, 3, "i", 4), line(4, 11, 10, 5, "O", 2), px(5, 6, "t"), px(7, 5, "t"), px(6, 9, "t"), px(9, 6, "t"), px(9, 3, "k"))
sprite("trout_potatoes", I, ...plate, ellipse(6, 6, 5, 2, "g"), hline(2, 7, 8, "w"), poly([10, 6, 13, 3, 13, 8], "G"), hline(4, 6, 4, "q"), px(3, 5, "k"), rect(4, 9, 2, 2, "y"), rect(7, 9, 2, 2, "y"), rect(10, 9, 2, 1, "Y"))
sprite("catfish_broth", I, ...bowl("p", "y"), poly([8, 6, 10, 2, 12, 4, 10, 7], "n"), px(4, 7, "o"), px(6, 8, "y"), px(3, 6, "o"))
sprite("fish_stew", I, rect(1, 6, 12, 6, "R"), rect(2, 11, 10, 2, "t"), rect(0, 7, 14, 1, "r"), ellipse(7, 6, 6, 2, "o"), ellipse(5, 5, 2, 1, "w"), ellipse(9, 6, 2, 1, "w"), px(7, 5, "g"), px(3, 6, "r"), px(11, 5, "g"), px(7, 7, "r"))
// Pier novo da praia (projetos da vila)
sprite("tuna", I, ...fish("B", "b", "a", { h: 4 }), poly([5, 3, 8, 0, 8, 4], "B"), px(9, 4, "y"), px(9, 10, "y"), px(10, 5, "y"), hline(3, 6, 5, "c"))
sprite("lionfish", I, line(3, 4, 1, 0, "r"), line(5, 4, 4, 0, "r"), line(7, 4, 8, 0, "r"), line(8, 5, 11, 1, "r"), line(4, 10, 2, 13, "r"), line(7, 10, 8, 13, "r"),
  poly([9, 7, 13, 4, 12, 7, 13, 11], "o"), ellipse(5, 7, 5, 3, "r"), vline(3, 5, 5, "w"), vline(5, 4, 7, "w"), vline(7, 5, 5, "w"), px(1, 6, "k"), px(9, 7, "w"))
sprite("moon_ray", I, poly([6, 1, 13, 6, 6, 11, 0, 6], "V"), poly([6, 2, 11, 6, 6, 9, 2, 6], "v"), circ(6, 6, 2, "y"), px(7, 5, "v"), px(7, 6, "v"), line(6, 11, 9, 13, "V"), px(4, 3, "w"), px(8, 3, "w"), px(3, 7, "q"), px(9, 7, "q"))
