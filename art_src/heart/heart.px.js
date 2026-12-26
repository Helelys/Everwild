// Missao principal "O Coracao do Vale" (2026-12-23): a arvore de pedra (um galho
// floresce por Guardiao), os altares e a pagina do diario.
pal({
  k: "#3a2238", s: "#424c60", S: "#6d737b", z: "#8d939b", Z: "#b9c0c6", v: "#2b1f1a",
  d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  D: "#33643e", g: "#57964a", G: "#74bd5c", h: "#a5d67a",
  n: "#2f4f8f", b: "#3d6aad", B: "#7cc8ff", c: "#bfe8ff",
  o: "#b18533", y: "#d9ae4c", Y: "#f0d072", p: "#fff3d6",
  R: "#8f2440", r: "#c8324a", e: "#e86a5c", f: "#f2a65a",
  P: "#f2dfb4", q: "#d9bf8c", u: "#d97ba6", U: "#f4b6d2",
})
const STONE = ["s", "S", "z", "Z"]
const LEAF = [["D", "g", "G", "h"], ["n", "b", "B", "c"], ["o", "y", "Y", "p"], ["R", "r", "e", "f"]]
// Copa: [centro x, y, raio x, raio y]. Uma massa por Guardiao e a do meio.
const CROWNS = [[20, 50, 18, 13], [76, 48, 18, 13], [28, 26, 19, 14], [68, 25, 19, 14]]
const MIDDLE = [48, 16, 19, 14]
const rnd = (n) => { const x = Math.sin(n * 91.7) * 43758.5; return x - Math.floor(x) }
// Massa de folhas: bolas com luz de cima a' esquerda; pedra = as mesmas bolas, com rachas.
const crown = ([x, y, rx, ry], t, alive, seed) => (c) => {
  const balls = []
  for (let i = 0; i < 9; i++) { const a = i / 9 * 6.283; balls.push([x + Math.cos(a) * rx * 0.62, y + Math.sin(a) * ry * 0.58, 6 + rnd(seed + i) * 2]) }
  balls.push([x, y, 9]); balls.sort((a, b) => a[1] - b[1])
  for (const [bx, by, r] of balls) c.ellipse(Math.round(bx), Math.round(by + 1), Math.round(r), Math.round(r * 0.85), t[0])
  for (const [bx, by, r] of balls) { c.ellipse(Math.round(bx), Math.round(by), Math.round(r - 1), Math.round(r * 0.72), t[1])
    c.ellipse(Math.round(bx - 1), Math.round(by - 2), Math.round(r * 0.6), Math.round(r * 0.42), t[2]) }
  for (const [i, [bx, by, r]] of balls.entries()) { const px = Math.round(bx - r * 0.4), py = Math.round(by - r * 0.5)
    c.px(px, py, t[3]); c.px(px + 1, py, t[3]); if (i % 2) c.px(px + 2, py + 1, t[3])
    if (alive && i % 2 === 0) { c.px(px + 4, py + 4, "U"); c.px(px + 5, py + 4, "u"); c.px(px + 4, py + 5, "u") } }
  if (!alive) { c.line(x - 6, y - 5, x - 2, y, "s"); c.line(x - 2, y, x - 5, y + 5, "s"); c.line(x + 6, y - 2, x + 9, y + 4, "s") }
}
const trunk = (t) => [
  // galhos por tras da copa
  line(46, 62, 24, 50, t[0], 5), line(46, 61, 24, 49, t[1], 3), line(51, 60, 72, 48, t[0], 5), line(51, 59, 72, 47, t[1], 3),
  line(46, 54, 32, 30, t[0], 5), line(46, 54, 32, 30, t[1], 3), line(51, 54, 65, 30, t[0], 5), line(51, 54, 65, 30, t[1], 3),
  // tronco e raizes
  poly([40, 50, 57, 50, 58, 78, 64, 90, 74, 97, 60, 98, 52, 95, 47, 99, 40, 95, 30, 98, 22, 96, 33, 89, 39, 78], t[1]),
  poly([52, 50, 57, 50, 58, 78, 64, 90, 74, 97, 60, 98, 54, 90, 52, 76], t[0]),
  line(42, 56, 41, 80, t[2]), line(43, 54, 43, 76, t[2]), line(41, 80, 32, 93, t[2]), line(47, 82, 46, 95, t[0]), line(49, 56, 50, 70, t[0]),
]
const heart = (n) => (c) => {
  // oco em forma de coracao, com o brilho crescendo
  c.poly([43, 68, 45, 65, 48, 67, 51, 65, 53, 68, 53, 71, 48, 77, 43, 71], "k")
  if (n > 0) { c.poly([45, 69, 46, 68, 48, 69, 50, 68, 51, 69, 51, 71, 48, 74, 45, 71], n > 3 ? "e" : n > 1 ? "r" : "R") }
  if (n > 2) { c.px(46, 69, "f"); c.px(47, 70, "f") } if (n > 4) { c.px(47, 69, "p"); c.px(48, 71, "Y") }
}
for (let n = 0; n <= 5; n++) sprite("tree_" + n, { w: 96, h: 100, outline: "k" },
  ...trunk(n === 5 ? ["w", "m", "l", "f"] : STONE),
  crown(MIDDLE, n === 5 ? ["u", "U", "p", "p"] : STONE, n === 5, 5),
  ...[2, 3, 0, 1].map((i) => crown(CROWNS[i], n > i ? LEAF[i] : STONE, n > i, i * 10)),
  heart(n), ...(n === 5 ? [] : [line(54, 58, 51, 63, "s"), line(56, 80, 53, 86, "s")]))

// ------------------------------------------------------------------- altares
const altar = (name, a, b, c2, extra) => sprite(name, { w: 34, h: 34, outline: "k" },
  rect(2, 26, 30, 7, "S"), hline(2, 26, 30, "Z"), hline(2, 32, 30, "s"), vline(12, 27, 5, "s"), vline(22, 27, 5, "s"),
  rect(6, 18, 22, 8, "z"), hline(6, 18, 22, "Z"), rect(22, 19, 6, 7, "S"), line(10, 20, 12, 24, "s"),
  rect(4, 14, 26, 4, "Z"), hline(4, 17, 26, "S"),
  poly([17, 0, 23, 6, 17, 13, 11, 6], b), poly([17, 0, 23, 6, 17, 13], a), poly([17, 2, 14, 6, 17, 7], c2), ...extra)
altar("altar_grass", "D", "g", "h", [px(5, 25, "g"), px(6, 26, "G"), px(4, 27, "g"), line(27, 19, 28, 25, "g"), px(26, 21, "G"), px(29, 24, "G")])
altar("altar_stone", "o", "y", "p", [px(8, 30, "y"), px(9, 29, "Y"), px(26, 30, "y"), px(25, 22, "y")])
altar("altar_fire", "R", "e", "Y", [line(9, 32, 11, 28, "e"), line(24, 32, 22, 29, "e"), px(11, 27, "f"), px(16, 23, "e"), px(17, 22, "f")])

// ------------------------------------------------------------------- pagina
sprite("page", { w: 14, h: 15, outline: "k" },
  poly([1, 2, 11, 0, 13, 11, 3, 14], "p"), line(1, 2, 3, 13, "P"), line(3, 13, 12, 11, "q"),
  line(4, 4, 9, 3, "w"), line(4, 6, 10, 5, "w"), line(5, 8, 10, 7, "w"), line(5, 10, 8, 9, "w"), px(10, 9, "r"))
