// Varkhan (inicial de fogo) desenhado no pxl - piloto V6.
// So' cores que o Varkhan V5 ja usa (mesma ficha de paleta), luz do alto a esquerda,
// olhando para a direita (o adversario). 62x62 + contorno = 64x64.
pal({
  k: "#2b1f1a",                                   // contorno (INK_DARK)
  D: "#8f2a1c", d: "#c23c1f", o: "#e8632a", O: "#f79a3c", L: "#ffae80", // pelo laranja
  B: "#48301b", b: "#6d4527",                     // meias marrons
  C: "#f3cba3", w: "#fff6e6",                     // creme
  Y: "#ffc45c", y: "#fff3b0",                     // brasa / miolo da chama
  p: "#e87ba6", m: "#6e1e22", W: "#ffffff",       // bochecha, boca, brilho do olho
})
ramps("kDdoO", "BbCw", "dOYy")

// Luz de cima a esquerda: sombra cel no lado de baixo/direita de cada volume e um
// pouco de luz no alto/esquerda. Cada volume usa o proprio centro (nada de "almofada").
const LX = -0.55, LY = -0.83
function cel(cx, cy, rx, ry, from, dark, lite, cut = -0.12, hi = 0.62) {
  return (c) => {
    for (let y = Math.floor(cy - ry); y <= cy + ry; y++)
      for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        const nx = (x + 0.5 - cx) / rx, ny = (y + 0.5 - cy) / ry
        if (nx * nx + ny * ny > 1.05 || !c.is(x, y, from)) continue
        const dot = nx * LX + ny * LY
        if (dot < cut) c.px(x, y, dark)
        else if (lite && dot > hi && nx * nx + ny * ny > 0.25) c.px(x, y, lite)
      }
  }
}

sprite("_eye", `
  .kkkk.
  kWWkkk
  kWWkkk
  kWkkkk
  kkkkkk
  kkkkLk
  kkkLLk
  .kkkk.`)

sprite("varkhan", { w: 62, h: 62, outline: "k" },
  // --- cauda (atras de tudo): pincel que sobe a esquerda, ponta creme e chama
  poly([22, 50, 13, 47, 7, 40, 5, 31, 8, 24, 13, 22, 15, 29, 17, 37, 24, 44], "o"),
  cel(12, 36, 9, 14, "o", "d", "O"),
  clip((x, y) => y < 30 && x < 17, poly([4, 31, 6, 23, 12, 20, 16, 27, 15, 31], "w")),
  clip((x, y) => y < 30 && x < 17, rect(4, 28, 13, 3, "C")),
  poly([6, 25, 3, 16, 7, 19, 9, 8, 12, 17, 16, 12, 16, 24, 12, 22], "O"),
  poly([8, 23, 7, 17, 9, 19, 10, 13, 12, 19, 14, 17, 14, 23], "Y"),
  poly([9, 22, 10, 18, 12, 21, 12, 23], "y"),

  // --- corpo e patas (as de tras ficam mais escuras, do lado da sombra)
  rect(20, 50, 5, 10, "d"), rect(28, 51, 5, 9, "d"),
  rect(20, 57, 5, 3, "B"), rect(28, 57, 5, 3, "B"),
  ellipse(33, 47, 14, 8, "o"),
  cel(33, 47, 14, 8, "o", "d", "O", -0.3, 0.8),
  rect(36, 50, 5, 10, "o"), rect(44, 50, 5, 10, "o"),
  rect(40, 51, 1, 6, "d"), rect(48, 51, 1, 6, "d"),
  rect(36, 57, 5, 3, "b"), rect(44, 57, 5, 3, "b"),
  rect(40, 57, 1, 3, "B"), rect(48, 57, 1, 3, "B"),
  ellipse(41, 45, 5, 4, "w"),                           // peito creme
  cel(41, 45, 5, 4, "w", "C", null, -0.3),

  // --- orelhas (a de longe, a direita, um pouco menor)
  poly([21, 20, 19, 2, 33, 13], "o"),
  poly([42, 12, 53, 1, 53, 19], "o"),
  poly([23, 16, 22, 7, 29, 13], "p"),
  poly([45, 12, 51, 6, 51, 16], "p"),
  poly([19, 2, 20, 8, 24, 6], "Y"), poly([53, 1, 50, 5, 53, 7], "Y"),

  // --- cabeca grande
  ellipse(37, 25, 17, 14, "o"),
  cel(37, 25, 17, 14, "o", "d", "O", -0.5, 0.72),
  // juba nas bochechas: tufos creme em ponta
  poly([20, 29, 23, 36, 26, 33, 28, 38, 32, 35, 36, 39, 40, 35, 44, 38, 47, 34, 50, 36, 52, 31, 40, 31, 28, 29], "w"),
  cel(36, 31, 16, 8, "w", "C", null, -0.55),
  // focinho creme projetado para a direita
  ellipse(48, 30, 8, 5, "w"),
  cel(48, 30, 8, 5, "w", "C", null, -0.3),
  px(56, 28, "k"), px(56, 29, "k"), px(55, 28, "k"),    // nariz
  // boca aberta sorrindo
  line(46, 33, 50, 33, "k"), px(51, 32, "k"), px(45, 32, "k"),
  rect(47, 34, 3, 1, "m"), px(48, 35, "p"),

  // --- rosto
  stamp("_eye", 30, 18), stamp("_eye", 42, 18),
  rect(27, 28, 3, 1, "p"), rect(39, 28, 2, 1, "p"),     // bochechas
  // marca de brasa na testa
  poly([36, 15, 38, 10, 40, 15, 38, 17], "Y"), px(38, 13, "y"),
)

// Comparacao lado a lado com o V5 (so' para revisao; nao vai para o jogo).
scene("_compare", { w: 134, h: 68, bg: "k" },
  image("../../docs/art_v5/varkhan_v5_idle.png", 2, 2, { w: 64, palette: "kDdoOLBbCwYypmW", dither: 0 }),
  stamp("varkhan", 68, 2))
scene("compare_v5_v6", { w: 134, h: 68 }, stamp("_compare", 0, 0))
