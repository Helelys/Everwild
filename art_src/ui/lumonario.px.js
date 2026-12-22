// Icone da aba Lumonario (2026-12-22): livro de couro com uma gema na capa.
pal({ k: "#2a1a14", b: "#7a3b2a", B: "#a8553a", p: "#efe2c0", P: "#c9b48a", r: "#e2585e", R: "#a63a4c" })
ramps("kbB", "PpP", "Rr")
sprite("lumonario_tab", { w: 14, h: 14, outline: "k" },
  rect(1, 0, 12, 14, "b"), rect(2, 0, 10, 13, "B"), rect(1, 0, 2, 14, "b"),
  rect(11, 1, 2, 12, "p"), vline(12, 1, 12, "P"),
  rect(5, 4, 4, 4, "R"), rect(6, 4, 2, 2, "r"), px(6, 5, "p"),
  hline(4, 10, 6, "P"), hline(4, 11, 6, "b"))
