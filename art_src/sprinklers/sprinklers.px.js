// Irrigadores de cobre, esmeralda e obsidiana (2026-12-22), a partir da
// arte de referencia do usuario (sprinklers_ref.webp): cruz com quatro bicos e
// o centro (cobre: encaixe quadrado; esmeralda: gema; obsidiana: gema roxa).
pal({
  k: "#14121c",
  m: "#c8783a", h: "#eaa966", d: "#8a4a24", c: "#6b3519", C: "#b0652f",
  e: "#2f9e5e", E: "#62d18c", f: "#1d6b40", j: "#7fe0a2", J: "#d2f7df",
  o: "#5a5870", O: "#8c8aa6", p: "#3a384c", v: "#8a3fd0", V: "#5c25a0", W: "#d9b8ff",
})

// Corpo da cruz nas cores (meio, luz, sombra).
function body(m, h, d) {
  return [
    rect(6, 2, 2, 10, m), rect(2, 6, 10, 2, m),
    rect(5, 0, 4, 3, m), rect(5, 11, 4, 3, m), rect(0, 5, 3, 4, m), rect(11, 5, 3, 4, m),
    rect(4, 4, 6, 6, m),
    hline(5, 0, 4, h), hline(5, 11, 4, h), vline(0, 5, 4, h), vline(11, 5, 4, h), hline(4, 4, 6, h),
    hline(5, 2, 4, d), hline(5, 13, 4, d), vline(2, 5, 4, d), vline(13, 5, 4, d),
    hline(4, 9, 6, d), vline(9, 4, 6, d),
  ]
}
// Gema em losango no centro.
function gem(base, lit, dark, shine) {
  return [rect(5, 5, 4, 4, base), rect(6, 5, 2, 4, lit), rect(5, 6, 4, 2, lit),
    px(7, 7, dark), px(7, 8, dark), px(8, 7, dark), px(6, 6, shine)]
}

sprite("sprinkler_copper", { w: 14, h: 14, outline: "k" }, ...body("m", "h", "d"),
  rect(5, 5, 4, 4, "c"), rect(6, 6, 2, 2, "C"), hline(5, 5, 4, "d"), vline(5, 5, 4, "d"))
sprite("sprinkler_emerald", { w: 14, h: 14, outline: "k" }, ...body("e", "E", "f"), ...gem("f", "j", "e", "J"))
sprite("sprinkler_obsidian", { w: 14, h: 14, outline: "k" }, ...body("o", "O", "p"), ...gem("p", "v", "V", "W"))
