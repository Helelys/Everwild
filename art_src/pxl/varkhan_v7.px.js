// Varkhan V7 (pxl): raposa de fogo estilizada, menos "bebe" e mais anatomica, pose 3/4
// de pe' olhando para a direita. 4 tons por material, luz do alto a esquerda,
// contorno seletivo (selout). So' cores da ficha do Varkhan V5.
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
// Sombreado cel por volume: 2 degraus de sombra, 1 de luz, conforme a normal da elipse.
function vol(cx, cy, rx, ry, keys, t = [-0.15, -0.6, 0.55]) {
  return (c) => {
    for (let y = Math.floor(cy - ry) - 1; y <= cy + ry + 1; y++)
      for (let x = Math.floor(cx - rx) - 1; x <= cx + rx + 1; x++) {
        if (!c.is(x, y, keys)) continue
        const nx = (x + 0.5 - cx) / rx, ny = (y + 0.5 - cy) / ry, r2 = nx * nx + ny * ny
        if (r2 > 1.2) continue
        const dot = (nx * LX + ny * LY) / Math.max(0.35, Math.sqrt(r2))
        const k = c.key(x, y)
        if (dot < t[1]) c.shade([x, y, 1, 1], 2)
        else if (dot < t[0]) c.shade([x, y, 1, 1], 1)
        else if (dot > t[2] && r2 > 0.3) c.light([x, y, 1, 1], 1)
      }
  }
}

sprite("_eye", `
  ..kkkk.
  .kkkkkk
  kWWkkkk
  kWWkkkk
  kkkkkkk
  kkkkkFk
  .kkkFFk
  ..kkkk.`)

sprite("varkhan", { w: 74, h: 74, outline: "k" },
  // ---------- cauda: pincel grosso que sobe atras, ponta creme em chama
  poly([29, 48, 22, 50, 14, 47, 8, 40, 5, 31, 6, 23, 10, 18, 16, 17, 19, 23, 18, 30, 20, 37, 25, 42, 31, 45], "o"),
  vol(13, 34, 10, 17, "o", [-0.3, -0.85, 0.6]),
  clip((x, y) => y < 25, poly([4, 27, 7, 19, 12, 16, 18, 18, 19, 26], "w")),
  clip((x, y) => y < 25, vol(11, 22, 8, 6, "w", [-0.4, -2, 2])),
  // chama de tres linguas, inclinada para tras
  poly([6, 21, 2, 14, 5, 15, 4, 7, 8, 12, 10, 1, 13, 9, 17, 5, 17, 12, 21, 10, 19, 18, 16, 21], "L"),
  poly([8, 20, 6, 15, 8, 15, 8, 10, 10, 13, 12, 7, 13, 13, 16, 11, 15, 17, 14, 20], "Y"),
  poly([9, 19, 10, 15, 12, 16, 13, 14, 13, 19], "y"),

  // ---------- patas do lado de longe (mais escuras)
  poly([35, 56, 39, 56, 40, 69, 35, 69], "r"),
  poly([47, 54, 51, 54, 51, 69, 47, 69], "r"),
  rect(35, 66, 5, 4, "B"), rect(47, 66, 5, 4, "B"),

  // ---------- tronco
  ellipse(38, 49, 15, 9, "o"),
  vol(38, 47, 15, 10, "o", [-0.4, -0.9, 0.65]),
  // barriga creme (so' a borda de baixo aparece)
  clip((x, y) => y > 53, ellipse(40, 51, 11, 6, "C")),

  // ---------- coxa e canela de tras (perto)
  ellipse(26, 54, 8, 8, "o"), vol(26, 53, 8, 8, "o", [-0.45, -0.95, 0.6]),
  poly([22, 58, 29, 58, 31, 66, 32, 70, 25, 70, 25, 64], "o"),
  vol(27, 64, 5, 8, "o"),
  rect(25, 66, 7, 4, "b"), vol(28, 68, 4, 3, "b"),

  // ---------- pata da frente (perto)
  poly([53, 50, 59, 50, 59, 63, 60, 70, 53, 70, 53, 62], "o"),
  vol(56, 58, 4, 12, "o"),
  rect(53, 66, 7, 4, "b"), vol(56, 68, 4, 3, "b"),

  // ---------- pescoco e peito creme em tufo
  poly([42, 34, 55, 33, 58, 44, 54, 52, 44, 50], "o"),
  vol(49, 42, 8, 10, "o"),
  poly([51, 35, 62, 37, 61, 41, 59, 45, 60, 47, 56, 52, 55, 48, 52, 50, 50, 45], "w"),
  vol(55, 42, 6, 9, "w"),

  // ---------- orelhas (grandes, de raposa)
  poly([38, 22, 35, 1, 49, 15], "o"), vol(41, 13, 7, 11, "o"),
  poly([40, 18, 38, 6, 46, 15], "p"),
  poly([35, 1, 36, 7, 40, 5], "Y"),
  poly([51, 15, 60, 0, 62, 20], "o"), vol(57, 11, 6, 10, "o"),
  poly([54, 15, 59, 5, 60, 17], "p"),
  poly([60, 0, 58, 5, 61, 6], "Y"),

  // ---------- cabeca: cranio + focinho comprido
  ellipse(51, 25, 14, 12, "o"),
  vol(51, 24, 14, 12, "o", [-0.55, -0.95, 0.62]),
  // focinho: volume proprio, so' a parte de baixo escurece
  poly([58, 22, 65, 25, 69, 28, 69, 31, 64, 34, 57, 35], "o"),
  vol(62, 27, 8, 6, "o", [-0.6, -2, 0.5]),
  // tufos da bochecha apontando para tras
  poly([38, 28, 34, 33, 39, 33, 36, 37, 42, 36, 41, 40, 46, 37], "o"),
  // mascara creme: bochecha e focinho de baixo
  poly([39, 31, 46, 30, 57, 31, 64, 31, 69, 31, 64, 35, 57, 37, 50, 37, 46, 40, 44, 36, 38, 38, 41, 34], "w"),
  vol(54, 33, 15, 6, "w", [-0.4, -2, 2]),
  // nariz e boca sorrindo
  rect(68, 27, 2, 2, "k"), px(67, 27, "k"),
  line(61, 33, 66, 33, "D"), px(67, 32, "D"), px(60, 32, "D"),
  // olho grande olhando para a direita
  stamp("_eye", 52, 18),
  px(47, 29, "p"), px(48, 29, "p"), px(49, 29, "p"),
  // marca de chama na testa
  poly([47, 18, 49, 12, 51, 18, 49, 20], "Y"), px(49, 16, "y"),
)

// Comparacao V5 x V7 no fundo da batalha (so' revisao).
scene("compare_v5_v7", { w: 160, h: 80, bg: "C" },
  rect(0, 60, 160, 20, "b"),
  image("../../docs/art_v5/varkhan_v5_idle.png", 6, 12, { w: 64, palette: "kKDdroOLBbnCwYypFW", dither: 0 }),
  stamp("varkhan", 80, 2))
