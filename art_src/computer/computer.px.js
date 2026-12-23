// Computador dos Lumons (2026-12-22): gabinete de madeira e latao com tela
// verde, teclado e um rubi na tela. Guarda os Lumons fora da equipe. Fica na
// cabana e no centro de pesquisa. Cores da paleta do jogo.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  g: "#d9ae4c", G: "#f0d072", s: "#424c60", S: "#6d737b", z: "#8d939b",
  t: "#143a31", T: "#1d5044", c: "#3a8a6e", C: "#66e6c8",
  r: "#c8324a", R: "#ff6b7a", x: "#7e1c36", p: "#f2dfb4",
})
sprite("lumon_computer", { w: 28, h: 40, outline: "k" },
  // antena de latao com rubi
  vline(22, 1, 4, "g"), rect(21, 0, 3, 2, "r"), px(21, 0, "R"),
  // monitor
  rect(2, 4, 24, 20, "m"), hline(2, 4, 24, "l"), vline(2, 4, 20, "l"), vline(25, 5, 19, "w"), hline(3, 23, 23, "w"),
  rect(4, 6, 20, 14, "s"), rect(5, 7, 18, 12, "t"), hline(5, 7, 18, "T"),
  // na tela: rubi e linhas de texto
  grid(7, 9, `
    .rr.
    rRrr
    rrrx
    .rx.`),
  hline(13, 9, 8, "C"), hline(13, 11, 6, "c"), hline(13, 13, 7, "c"), hline(7, 16, 14, "T"), hline(7, 16, 9, "C"),
  // botoes do monitor
  px(5, 21, "R"), px(7, 21, "G"), px(9, 21, "C"), hline(17, 21, 6, "g"),
  // mesa com teclado
  rect(0, 24, 28, 5, "l"), hline(0, 24, 28, "G"), hline(0, 28, 28, "w"),
  rect(5, 25, 18, 3, "S"), hline(6, 25, 16, "p"), hline(6, 26, 16, "z"), px(10, 26, "S"), px(15, 26, "S"), px(19, 25, "r"),
  // gabinete
  rect(1, 29, 26, 11, "w"), rect(3, 31, 10, 7, "m"), rect(15, 31, 10, 7, "m"),
  hline(3, 31, 10, "l"), hline(15, 31, 10, "l"), hline(3, 37, 10, "d"), hline(15, 37, 10, "d"),
  hline(7, 34, 2, "g"), hline(17, 33, 6, "d"), hline(17, 35, 6, "d"), hline(1, 39, 26, "d"))
