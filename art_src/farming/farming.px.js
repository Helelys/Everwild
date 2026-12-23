// Fazenda, fase 4 (2026-12-23): sacos de adubo e de racao, a terra adubada, os
// cochos vazios (os cheios sao de coop.px.js e barn.px.js) e as estrelas de
// qualidade, que tools/generate_quality_icons.gd poe em cima das colheitas.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  y: "#d9ae4c", Y: "#f0d072", o: "#b18533", n: "#7d5f30",
  s: "#424c60", S: "#6d737b", z: "#8d939b", Z: "#b0b6bd", W: "#fff3d6", L: "#ffe680",
  p: "#fff3d6", P: "#f2dfb4", q: "#d9bf8c", g: "#57964a", G: "#74bd5c",
  e: "#5b3c22", E: "#7d5f30", v: "#715d73", V: "#bba6b5",
})
const I = { w: 14, h: 14, outline: "k" }
// Saco de pano, boca amarrada; `a`/`b`/`c` = luz, meio e sombra do pano.
const sack = (a, b, c) => [
  rect(2, 5, 10, 9, b), rect(1, 7, 12, 6, b), vline(1, 7, 6, a), vline(2, 5, 8, a), vline(12, 7, 6, c), vline(11, 5, 9, c),
  hline(2, 13, 10, c), rect(4, 3, 6, 2, b), hline(4, 4, 6, "o"), rect(3, 1, 8, 2, a), hline(5, 1, 4, b)]
// Folha: adubo simples. Folha com cristal roxo: adubo forte. Espiga: racao.
sprite("fertilizer", I, ...sack("P", "q", "o"), rect(5, 8, 4, 3, "g"), px(5, 7, "G"), px(6, 7, "G"), px(9, 7, "g"), line(5, 11, 8, 8, "G"))
sprite("fertilizer_rich", I, ...sack("V", "v", "k"), rect(5, 8, 4, 3, "g"), px(5, 7, "G"), px(6, 7, "G"), px(9, 7, "g"), line(5, 11, 8, 8, "G"), px(3, 6, "W"), px(10, 11, "V"), px(9, 5, "L"))
sprite("feed", I, ...sack("Y", "y", "o"), rect(5, 7, 4, 5, "m"), px(6, 7, "l"), px(8, 8, "l"), px(5, 9, "l"), px(7, 10, "l"), px(6, 11, "d"), px(6, 6, "g"), px(7, 6, "G"))

// Graos na terra do lote (16x16, quadro 0 = simples, 1 = forte).
sprite("soil_fertilizer", { w: 32, h: 16 }, (c) => {
  const at = [[3, 3], [8, 2], [12, 4], [5, 6], [10, 7], [2, 9], [7, 10], [13, 10], [4, 13], [10, 13]]
  for (const [x, y] of at) { c.px(x, y, "q"); c.px(x + 1, y, "E"); c.px(x + 16, y, "V"); c.px(x + 17, y, "v") }
})

sprite("feeder_empty", { w: 38, h: 15, outline: "k" },
  rect(0, 4, 38, 8, "m"), hline(0, 4, 38, "l"), hline(0, 11, 38, "w"), rect(2, 3, 34, 4, "d"), rect(3, 2, 32, 4, "w"),
  hline(3, 2, 32, "d"), px(9, 4, "y"), px(22, 5, "o"), px(29, 4, "y"),
  rect(3, 12, 4, 3, "w"), rect(31, 12, 4, 3, "w"))
// O celeiro ja' tem um cocho de agua; este e' o de racao, de madeira.
const manger = (full) => [
  rect(0, 5, 50, 10, "m"), hline(0, 5, 50, "l"), hline(0, 10, 50, "w"), hline(0, 14, 50, "w"), rect(3, 2, 44, 5, "d"),
  ...(full ? [rect(4, 1, 42, 5, "y"), hline(6, 1, 36, "Y"), (c) => { for (let x = 6; x < 45; x += 5) { c.px(x, 2, "Y"); c.px(x + 2, 4, "o"); c.px(x + 3, 3, "Y") } }]
    : [rect(4, 3, 42, 3, "w"), px(11, 4, "y"), px(27, 5, "o"), px(38, 4, "y")]),
  rect(4, 15, 5, 3, "w"), rect(41, 15, 5, 3, "w")]
sprite("manger", { w: 50, h: 18, outline: "k" }, ...manger(true))
sprite("manger_empty", { w: 50, h: 18, outline: "k" }, ...manger(false))

const star = (a, b, c) => [(x) => {
  x.px(3, 0, a); x.hline(2, 1, 3, a); x.hline(0, 2, 7, b); x.px(1, 2, a); x.px(2, 2, a); x.hline(1, 3, 5, b); x.px(1, 4, b); x.px(2, 4, b); x.px(4, 4, c); x.px(5, 4, c)
}]
sprite("star_silver", { w: 7, h: 5, outline: "k" }, ...star("W", "Z", "z"))
sprite("star_gold", { w: 7, h: 5, outline: "k" }, ...star("L", "y", "o"))
