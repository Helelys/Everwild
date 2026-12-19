// Varkhan GBA: refeito do zero no estilo dos sprites de batalha de GBA.
// 64x64, ate' 15 cores, contorno colorido (selout), 3 tons + brilho por material,
// luz do alto a esquerda. Frente olha para a esquerda (lado do jogador);
// costas para a criatura do jogador. Criatura original: raposa com cauda em chamas.
pal({
  k: "#24141a",                                         // contorno mais escuro
  a: "#7c2216", b: "#c2431c", c: "#ee7428", d: "#ffaa52", // pelo laranja
  j: "#4a281c", l: "#8a5636",                           // marrom (meias, ponta da orelha)
  e: "#d79a6c", f: "#f6d9ae", g: "#fffaf0",             // creme
  h: "#ffd23c", i: "#fff6b4",                           // chama clara
  p: "#ea7898", w: "#ffffff",                           // miolo da orelha, brilho
})
ramps("kabcd", "kjlefg", "kbchi")

const LX = -0.6, LY = -0.8
// Sombreado cel por volume: t = [1 degrau, 2 degraus, luz].
function vol(cx, cy, rx, ry, keys, t = [-0.25, -0.8, 0.55]) {
  return (c) => {
    for (let y = Math.floor(cy - ry) - 2; y <= cy + ry + 2; y++)
      for (let x = Math.floor(cx - rx) - 2; x <= cx + rx + 2; x++) {
        if (!c.is(x, y, keys)) continue
        const nx = (x + 0.5 - cx) / rx, ny = (y + 0.5 - cy) / ry, r2 = nx * nx + ny * ny
        if (r2 > 1.5) continue
        const dot = (nx * LX + ny * LY) / Math.max(0.3, Math.sqrt(r2))
        if (dot < t[1]) c.shade([x, y, 1, 1], 2)
        else if (dot < t[0]) c.shade([x, y, 1, 1], 1)
        else if (dot > t[2] && r2 > 0.35) c.light([x, y, 1, 1], 1)
      }
  }
}
// Borda de pelo em pontas.
function fluff(cx, cy, rx, ry, a0, a1, n, len, col) {
  const pts = [cx, cy]
  for (let i = 0; i <= n * 2; i++) {
    const a = (a0 + (a1 - a0) * i / (n * 2)) * Math.PI / 180, f = i % 2 ? 1 + len : 1
    pts.push(Math.round(cx + Math.cos(a) * rx * f), Math.round(cy + Math.sin(a) * ry * f))
  }
  return poly(pts, col)
}

// Olho grande de GBA: oval escuro, brilho grande em cima, reflexo pequeno embaixo.
sprite("_eye", `
  .kkk.
  kwwkk
  kwkkk
  kkkkk
  kkkwk
  .kkk.`)
sprite("_eye_far", `
  .kk.
  kwkk
  kkkk
  kkwk
  .kk.`)

sprite("varkhan_front", { w: 62, h: 62, selout: "k" },
  // ---------- cauda atras, a direita, subindo em S; ponta creme e chama
  poly([38, 50, 46, 50, 52, 46, 55, 39, 55, 32, 52, 27, 56, 24, 60, 30, 61, 39, 58, 48, 52, 54, 44, 57, 38, 56], "c"),
  fluff(55, 38, 5, 11, -70, 60, 3, 0.2, "c"),
  vol(54, 42, 7, 13, "c"),
  clip((x, y) => y < 31, fluff(56, 28, 5, 5, 180, 400, 4, 0.3, "f")),
  clip((x, y) => y < 31, vol(56, 28, 5, 5, "f", [-0.3, -2, 2])),
  poly([51, 26, 49, 18, 52, 20, 52, 11, 55, 17, 57, 6, 59, 16, 61, 12, 61, 22, 58, 27], "c"),
  poly([53, 25, 52, 20, 54, 21, 55, 13, 57, 19, 59, 16, 59, 23, 57, 26], "h"),
  poly([55, 24, 55, 20, 57, 21, 57, 24], "i"),
  // ---------- corpo sentado e quadril
  ellipse(38, 46, 12, 11, "c"),
  ellipse(44, 52, 9, 8, "c"),
  vol(38, 44, 15, 14, "c", [-0.35, -0.95, 0.5]),
  // pata de tras (marrom)
  ellipse(46, 58, 6, 3, "l"),
  vol(46, 58, 6, 3, "l"),
  // ---------- patas da frente (a de longe mais escura)
  rect(31, 46, 5, 12, "b"), rect(31, 55, 5, 5, "j"),
  rect(23, 45, 6, 13, "c"), rect(23, 54, 6, 6, "l"),
  vol(26, 52, 4, 9, "cl", [-0.2, -2, 0.6]),
  px(23, 59, "f"), px(25, 59, "f"), px(27, 59, "f"),
  // ---------- juba creme no peito, em pontas
  ellipse(28, 38, 9, 7, "f"),
  fluff(28, 39, 8, 6, 20, 160, 4, 0.35, "f"),
  vol(24, 34, 11, 10, "f", [-0.45, -2, 0.6]),
  // ---------- orelhas: grandes, pontudas, miolo rosa e ponta marrom
  poly([13, 18, 9, 1, 22, 12], "c"), poly([13, 15, 11, 5, 19, 12], "p"), poly([9, 1, 10, 6, 13, 4], "j"),
  poly([28, 11, 38, 0, 38, 15], "c"), poly([31, 11, 37, 4, 37, 13], "p"), poly([38, 0, 35, 3, 38, 5], "j"),
  // ---------- cabeca
  ellipse(25, 20, 13, 11, "c"),
  fluff(14, 26, 6, 5, 90, 200, 3, 0.35, "f"),   // tufo da bochecha de perto
  vol(24, 19, 14, 12, "c", [-0.4, -1.1, 0.5]),
  // focinho creme apontando para a esquerda
  ellipse(14, 25, 7, 4, "f"),
  ellipse(21, 28, 8, 3, "f"),
  vol(14, 23, 9, 6, "f", [-0.35, -2, 0.7]),
  px(7, 24, "k"), px(8, 24, "k"), px(7, 25, "k"), px(8, 23, "w"),
  // boca sorrindo
  px(9, 28, "a"), px(10, 29, "a"), px(11, 29, "a"), px(12, 28, "a"),
  // olhos
  stamp("_eye", 15, 15), stamp("_eye_far", 27, 16),
  // marca de brasa na testa
  poly([21, 9, 23, 12, 25, 9, 24, 14, 22, 14], "h"),
  // brilhos de GBA nas formas redondas
  px(19, 11, "d"), px(20, 11, "d"), px(18, 12, "d"),
)

// ---------- costas: a criatura do jogador, vista de tras e um pouco de cima
sprite("varkhan_back", { w: 62, h: 62, selout: "k" },
  // cauda grande a direita, em primeiro plano lateral, com a chama no alto
  poly([40, 61, 50, 58, 57, 50, 60, 40, 59, 30, 55, 24, 51, 28, 54, 36, 52, 46, 46, 52, 38, 54], "c"),
  fluff(56, 42, 6, 12, -80, 70, 3, 0.2, "c"),
  vol(54, 44, 8, 14, "c"),
  clip((x, y) => y < 29, fluff(55, 25, 6, 6, 180, 400, 4, 0.3, "f")),
  clip((x, y) => y < 29, vol(55, 25, 6, 6, "f", [-0.3, -2, 2])),
  poly([49, 23, 46, 14, 50, 16, 49, 6, 53, 13, 55, 1, 58, 12, 61, 8, 61, 19, 57, 25], "c"),
  poly([51, 22, 50, 16, 52, 17, 53, 8, 55, 15, 58, 12, 58, 20, 55, 23], "h"),
  poly([53, 21, 53, 17, 55, 18, 55, 21], "i"),
  // corpo de costas, sentado (largo embaixo)
  ellipse(30, 47, 17, 14, "c"),
  vol(28, 44, 19, 16, "c", [-0.35, -0.95, 0.5]),
  // patas de tras saindo dos lados, marrons
  ellipse(14, 59, 6, 3, "l"), ellipse(44, 60, 5, 2, "j"),
  // orelhas vistas por tras: so' a parte de fora, ponta marrom
  poly([12, 20, 9, 2, 22, 13], "c"), poly([9, 2, 10, 7, 13, 5], "j"),
  poly([30, 12, 40, 1, 39, 17], "c"), poly([40, 1, 37, 4, 40, 6], "j"),
  // cabeca de costas (nuca), tufos da bochecha aparecendo dos lados
  ellipse(25, 22, 14, 12, "c"),
  vol(24, 20, 15, 13, "c", [-0.4, -1.1, 0.5]),
  // brilhos de GBA
  px(18, 13, "d"), px(19, 13, "d"), px(17, 14, "d"),
  px(20, 36, "d"), px(21, 36, "d"),
)

scene("review_gba", { w: 150, h: 92, bg: "#8ccf63" },
  rect(0, 70, 150, 22, "#4c8a44"),
  ellipse(40, 70, 26, 5, "#3d7a38"), ellipse(110, 70, 26, 5, "#3d7a38"),
  stamp("varkhan_front", 80, 8),
  stamp("varkhan_back", 8, 8),
)
