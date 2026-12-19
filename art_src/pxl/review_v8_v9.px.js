// Revisao: V8 (esquerda) x V9 (direita) no tamanho real, sobre o fundo da batalha.
pal({ k: "#2b1f1a", K: "#2b1512", D: "#6e1e22", d: "#8f2a1c", r: "#c23c1f", o: "#e8632a", O: "#f07a34",
  L: "#f79a3c", B: "#48301b", b: "#6d4527", n: "#52321c", C: "#f3cba3", w: "#fff6e6", Y: "#ffc45c",
  y: "#fff3b0", F: "#ffae80", p: "#e87ba6", W: "#ffffff", g: "#8ccf63", G: "#4c8a44" })
scene("review_v8_v9", { w: 168, h: 84, bg: "g" },
  rect(0, 64, 168, 20, "G"),
  image("out8/sprites/varkhan.png", 4, 4, { palette: false }),
  image("out9/sprites/varkhan.png", 88, 4, { palette: false }))
