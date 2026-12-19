// Varkhan V8 (pxl): raposa de fogo sentada, pose confiante, peito com juba fofa,
// cauda cheia terminando em chama, patas grossas com garras. Estilo de sprite de
// batalha (contorno escuro, sombra cel em 2 degraus, luz do alto a esquerda).
// Criatura original: sem listras nem topete de nenhum monstro existente.
// So' cores da ficha do Varkhan V5. 74x74 + contorno = 76x76.
pal({
  k: "#2b1f1a", K: "#2b1512",
  D: "#6e1e22", d: "#8f2a1c", r: "#c23c1f", o: "#e8632a", O: "#f07a34", L: "#f79a3c",
  B: "#48301b", b: "#6d4527", n: "#52321c",
  C: "#f3cba3", w: "#fff6e6",
  Y: "#ffc45c", y: "#fff3b0", F: "#ffae80",
  p: "#e87ba6", W: "#ffffff",
})
ramps("kDdroOL", "Cw", "rLYy", "kBnb")

const LX = -0.55, LY = -0.83
// Sombreado por volume (normal de uma elipse): t = [1 degrau, 2 degraus, luz].
function vol(cx, cy, rx, ry, keys, t = [-0.3, -0.85, 0.6]) {
  return (c) => {
    for (let y = Math.floor(cy - ry) - 2; y <= cy + ry + 2; y++)
      for (let x = Math.floor(cx - rx) - 2; x <= cx + rx + 2; x++) {
        if (!c.is(x, y, keys)) continue
        const nx = (x + 0.5 - cx) / rx, ny = (y + 0.5 - cy) / ry, r2 = nx * nx + ny * ny
        if (r2 > 1.4) continue
        const dot = (nx * LX + ny * LY) / Math.max(0.35, Math.sqrt(r2))
        if (dot < t[1]) c.shade([x, y, 1, 1], 2)
        else if (dot < t[0]) c.shade([x, y, 1, 1], 1)
        else if (dot > t[2] && r2 > 0.3) c.light([x, y, 1, 1], 1)
      }
  }
}
// Contorno de pelo em pontas: poligono que alterna raio longo/curto entre dois angulos.
function fluff(cx, cy, rx, ry, a0, a1, n, len, c) {
  const pts = [cx, cy]
  for (let i = 0; i <= n * 2; i++) {
    const a = (a0 + (a1 - a0) * i / (n * 2)) * Math.PI / 180, f = i % 2 ? 1 + len : 1
    pts.push(Math.round(cx + Math.cos(a) * rx * f), Math.round(cy + Math.sin(a) * ry * f))
  }
  return poly(pts, c)
}

// Olho confiante: palpebra de cima reta (olhar de lado), pupila para a direita.
sprite("_eye", `
  kkkkkkk
  .kWWkkk
  .kWkkKk
  .kkkkKk
  ..kkkk.`)

sprite("varkhan", { w: 74, h: 74, outline: "k" },
  // ---------- cauda cheia atras, subindo a esquerda; ponta creme e chama
  // cauda continua: nasce no quadril, sobe em curva, borda de fora em tufos
  poly([29, 58, 20, 62, 12, 60, 7, 54, 5, 46, 6, 38, 9, 33, 14, 31, 17, 35, 16, 42, 18, 49, 23, 53, 30, 55], "o"),
  fluff(10, 47, 6, 14, 130, 240, 3, 0.22, "o"),
  vol(12, 47, 8, 15, "o", [-0.3, -0.95, 0.55]),
  // ponta creme em tufos e a chama saindo dela, linguas curvando para a direita
  clip((x, y) => y < 39, fluff(11, 36, 7, 6, 150, 390, 5, 0.25, "w")),
  clip((x, y) => y < 39, vol(11, 35, 7, 6, "w", [-0.35, -2, 2])),
  poly([4, 34, 1, 27, 4, 27, 3, 19, 8, 23, 9, 13, 12, 19, 13, 5, 16, 15, 19, 11, 19, 20, 22, 18, 20, 27, 17, 33], "L"),
  poly([6, 33, 5, 27, 7, 27, 7, 21, 10, 24, 12, 13, 14, 21, 17, 17, 17, 24, 15, 32], "Y"),
  poly([8, 32, 9, 26, 11, 27, 13, 21, 14, 30, 11, 33], "y"),

  // ---------- quadril sentado (coxa grande) e pata de tras
  ellipse(30, 55, 13, 13, "o"),
  vol(29, 54, 13, 13, "o", [-0.35, -0.97, 0.6]),
  ellipse(33, 70, 7, 3, "o"), vol(33, 69, 7, 3, "o", [-0.2, -2, 2]),
  clip((x, y) => x > 34, ellipse(33, 70, 7, 3, "b")),
  px(38, 72, "w"), px(40, 72, "w"),

  // ---------- tronco erguido
  poly([30, 42, 42, 30, 56, 32, 62, 46, 60, 60, 40, 64, 30, 56], "o"),
  vol(46, 46, 15, 17, "o", [-0.35, -0.97, 0.6]),

  // ---------- pata da frente de longe (mais escura) e de perto
  poly([46, 54, 52, 54, 52, 68, 53, 72, 45, 72, 46, 66], "r"),
  rect(45, 67, 8, 5, "B"),
  px(47, 72, "C"), px(50, 72, "C"),
  poly([55, 52, 62, 52, 62, 66, 64, 72, 54, 72, 55, 64], "o"),
  vol(58, 60, 5, 13, "o", [-0.15, -0.8, 0.5]),
  rect(54, 67, 10, 5, "b"), vol(58, 69, 5, 3, "b"),
  px(56, 72, "w"), px(59, 72, "w"), px(62, 72, "w"),

  // ---------- juba creme do peito, em pontas, caindo entre as patas
  ellipse(52, 41, 10, 9, "w"),
  fluff(52, 40, 12, 12, 15, 205, 9, 0.3, "w"),
  poly([43, 44, 60, 44, 58, 54, 55, 51, 52, 57, 49, 51, 45, 55], "w"),
  vol(51, 43, 12, 13, "w", [-0.25, -2, 2]),
  recolor({ O: "w", o: "w", L: "w" }, [41, 32, 10, 6]),           // fecha buracos da juba

  // ---------- orelhas grandes de raposa
  poly([40, 21, 37, 1, 50, 13], "o"), vol(42, 12, 7, 11, "o"),
  poly([41, 17, 39, 6, 47, 13], "p"),
  poly([37, 1, 38, 7, 42, 5], "Y"),
  poly([52, 13, 62, 0, 63, 19], "o"), vol(58, 10, 6, 10, "o"),
  poly([55, 13, 60, 5, 61, 16], "p"),
  poly([62, 0, 60, 5, 63, 6], "Y"),

  // ---------- cabeca: cranio, tufos de bochecha, focinho
  ellipse(52, 24, 13, 11, "o"),
  vol(51, 23, 13, 11, "o", [-0.5, -0.95, 0.6]),
  fluff(43, 30, 6, 5, 90, 210, 3, 0.45, "w"),
  poly([58, 21, 65, 24, 69, 27, 69, 30, 64, 33, 57, 34], "o"),
  vol(62, 26, 8, 6, "o", [-0.6, -2, 0.5]),
  poly([42, 30, 48, 29, 57, 30, 64, 30, 69, 30, 64, 34, 57, 36, 50, 36, 46, 38], "w"),
  vol(55, 32, 14, 5, "w", [-0.45, -2, 2]),
  rect(68, 26, 2, 2, "k"), px(67, 26, "k"), px(69, 28, "k"),   // nariz
  line(60, 33, 65, 32, "D"), px(59, 32, "D"),                   // sorriso de canto
  stamp("_eye", 52, 19),
  line(52, 17, 58, 18, "r"), px(59, 18, "d"),                   // sobrancelha confiante
  px(48, 28, "p"), px(49, 28, "p"),
  poly([47, 17, 49, 11, 51, 17, 49, 19], "Y"), px(49, 15, "y"), // marca de brasa
)


