// Galinheiro (2026-12-22): a casinha na fazenda, a sala por dentro, os ninhos,
// o comedouro, o bebedouro, a palha e o ovo de Haxe. Cores da paleta do jogo.
pal({
  k: "#3a2238", d: "#5c2c34", w: "#7d4038", m: "#a05a3c", l: "#c07c48",
  y: "#d9ae4c", Y: "#f0d072", o: "#b18533", O: "#9a8442", n: "#7d5f30",
  f: "#a56e48", F: "#b98350", h: "#d2a05c", H: "#e6bd74",
  s: "#424c60", S: "#6d737b", z: "#8d939b", b: "#3d6aad", B: "#7cc8ff",
  r: "#c8324a", R: "#a34a56", p: "#fff3d6", P: "#f2dfb4", q: "#d9bf8c",
  g: "#57964a", G: "#74bd5c", v: "#2b1f1a", c: "#e86a5c", x: "#74324a",
})

// Elipse cheia dentro do retangulo x, y, w, h.
const fillEl = (x, y, w, h, color) => (c) => {
  for (let j = 0; j < h; j++) {
    const t = (j + 0.5 - h / 2) / (h / 2), half = (w / 2) * Math.sqrt(1 - t * t)
    const a = Math.round(x + w / 2 - half), b = Math.round(x + w / 2 + half)
    if (b > a) c.hline(a, y + j, b - a, color)
  }
}

// Palha: tufos curtos, usados na cama do chao, nos ninhos e nos fardos.
sprite("_straw_a", "Y..\n.y.\n..o")
sprite("_straw_b", ".Y.y\ny..o")
sprite("_straw_c", "..Y\n.Y.\ny..")

// ---------------------------------------------------------------- por fora
sprite("coop_exterior", { w: 92, h: 84, outline: "k" },
  // parede de tabuas em pe'
  rect(10, 40, 72, 40, "m"),
  (c) => { for (let x = 10; x < 82; x += 6) { c.vline(x, 40, 40, "w"); c.vline(x + 1, 40, 40, "l") } },
  hline(10, 40, 72, "d"), hline(10, 41, 72, "d"), hline(10, 42, 72, "w"),
  // base de pedra
  rect(8, 77, 76, 6, "S"), hline(8, 77, 76, "z"), hline(8, 82, 76, "s"),
  (c) => { for (let x = 16; x < 84; x += 11) c.vline(x, 78, 4, "s") },
  // cantos
  rect(8, 40, 4, 37, "w"), vline(8, 40, 37, "l"), rect(80, 40, 4, 37, "w"), vline(83, 40, 37, "d"),
  // telhado de palha em camadas
  poly([14, 6, 78, 6, 91, 42, 0, 42], "y"),
  clip([[14, 6], [78, 6], [91, 42], [0, 42]].flat().length ? (x, y) => y >= 6 && y <= 42 && x >= 14 - (y - 6) * 0.39 && x <= 78 + (y - 6) * 0.36 : [0, 0, 1, 1],
    (c) => {
      for (let row = 0; row < 4; row++) {
        const y = 6 + row * 9
        for (let x = 0; x < 92; x++) {
          const dip = [0, 1, 2, 1, 0, 2, 1][(x + row * 3) % 7]
          c.px(x, y + 8 + (dip > 1 ? 1 : 0), "o")
          if (dip === 2) c.px(x, y + 7, "n")
          if ((x + row * 2) % 4 === 0) c.vline(x, y + 1 + (x % 3), 4, "Y")
          if ((x + row * 5) % 7 === 3) c.vline(x, y + 3, 4, "o")
        }
      }
    }),
  // cumeeira e fresta de ventilacao
  rect(12, 3, 68, 5, "o"), hline(12, 3, 68, "Y"), hline(12, 7, 68, "n"),
  (c) => { for (let x = 18; x < 80; x += 12) c.vline(x, 3, 5, "d") },
  hline(1, 42, 90, "n"),
  // porta do jogador, no meio
  rect(35, 50, 22, 30, "d"), rect(37, 52, 18, 28, "w"), vline(42, 52, 28, "d"), vline(48, 52, 28, "d"),
  hline(37, 56, 18, "l"), hline(37, 72, 18, "l"), rect(52, 64, 2, 2, "Y"), hline(33, 80, 26, "z"), hline(33, 81, 26, "S"),
  // placa com ovo sobre a porta
  rect(37, 38, 18, 12, "w"), box(37, 38, 18, 12, "n"), fillEl(42, 39, 8, 10, "P"), fillEl(43, 40, 5, 6, "p"), px(44, 43, "c"), px(47, 41, "c"), px(47, 45, "c"),
  // janelas com tela
  ...[17, 65].map((x) => [rect(x, 52, 12, 11, "d"), rect(x + 1, 53, 10, 9, "v"),
    (c) => { for (let i = 0; i < 10; i += 3) { c.vline(x + 1 + i, 53, 9, "S") } c.hline(x + 1, 57, 10, "S") },
    hline(x - 1, 63, 14, "l")]).flat(),
  // portinhola dos bichos e rampa
  rect(16, 67, 13, 10, "v"), box(15, 66, 15, 12, "l"))
sprite("egg", { w: 14, h: 14, outline: "k" }, layer("e", { x: 2, y: 1 }, fillEl(0, 0, 10, 12, "P"), fillEl(1, 0, 7, 9, "p"),
  px(3, 4, "c"), px(6, 3, "c"), px(5, 7, "c"), px(2, 7, "R"), px(7, 8, "R"), hline(3, 11, 4, "q")))
sprite("egg_small", { w: 5, h: 6, outline: "k" }, `
  .pp..
  pppP.
  pcpPP
  ppPcP
  pPPPq
  .Pqq.`)

// ---------------------------------------------------------------- por dentro
// A sala de dia e de noite (janela escura, sem a luz no chao).
for (const night of [false, true]) sprite(night ? "coop_room_night" : "coop_room", { w: 320, h: 192 },
  rect(0, 0, 320, 192, "v"),
  // contorno da sala e da saida
  rect(59, 1, 202, 152 + 0, "x"), rect(60, 2, 200, 150, "k"), rect(59, 150, 202, 4, "x"),
  rect(59, 1, 202, 163, "x"), rect(60, 2, 200, 161, "k"),
  rect(139, 160, 42, 32, "x"), rect(140, 160, 40, 32, "k"),
  // parede de tabuas deitadas
  rect(64, 4, 192, 44, "m"),
  (c) => { for (let y = 4; y < 46; y += 7) { c.hline(64, y, 192, "l"); c.hline(64, y + 6, 192, "w")
    for (let x = 64 + ((y * 5) % 46); x < 256; x += 46) c.vline(x, y + 1, 5, "w") } },
  // vigas
  rect(64, 3, 192, 4, "d"), hline(64, 6, 192, "k"),
  ...[64, 156, 248].map((x) => [rect(x, 4, 8, 44, "w"), vline(x, 7, 41, "l"), vline(x + 7, 7, 41, "d")]).flat(),
  rect(64, 45, 192, 3, "d"),
  // janelas com sol
  ...[100, 200].map((x) => [rect(x, 13, 20, 19, "d"), rect(x + 2, 15, 16, 15, night ? "k" : "B"), rect(x + 2, 24, 16, 6, night ? "s" : "G"),
    vline(x + 9, 15, 15, "w"), vline(x + 10, 15, 15, "w"), hline(x + 2, 22, 16, "w"), night ? rect(x + 13, 17, 2, 2, "p") : rect(x + 3, 16, 4, 3, "p"), hline(x - 1, 32, 22, "l")]).flat(),
  // piso de tabuas
  rect(64, 48, 192, 112, "F"),
  (c) => { for (let y = 48; y < 160; y += 8) { c.hline(64, y + 7, 192, "f")
    for (let x = 64 + ((y * 7) % 52); x < 256; x += 52) c.vline(x, y, 7, "f") } },
  rect(144, 160, 32, 32, "F"),
  (c) => { for (let y = 160; y < 192; y += 8) c.hline(144, y + 7, 32, "f") },
  hline(64, 48, 192, "f"), hline(64, 49, 192, "f"),
  // luz das janelas
  ...(night ? [] : [poly([96, 54, 116, 54, 104, 96, 84, 96], "h"), poly([196, 54, 216, 54, 204, 96, 184, 96], "h")]),
  // cama de palha
  fillEl(80, 98, 66, 44, "o"), fillEl(82, 98, 62, 41, "y"),
  fillEl(180, 112, 62, 38, "o"), fillEl(182, 112, 58, 35, "y"),
  scatter("_straw_*", 80, 98, 66, 44, 110, { on: "y", clip: true, rflip: "xy" }),
  scatter("_straw_*", 180, 112, 62, 38, 95, { on: "y", clip: true, rflip: "xy", seed: 7 }),
  // fiapos espalhados perto da palha
  scatter("_straw_b", 70, 90, 178, 66, 16, { on: "F", clip: true, rflip: "xy", seed: 3 }))

// Ninhos: caixa de madeira com 6 vaos (3 em cima, 3 embaixo).
sprite("nest_box", { w: 64, h: 38, outline: "k" },
  rect(0, 0, 64, 38, "w"), hline(0, 0, 64, "l"), hline(0, 1, 64, "l"), hline(0, 37, 64, "d"),
  (c) => { for (let row = 0; row < 2; row++) for (let i = 0; i < 3; i++) {
    const x = 2 + i * 21, y = 4 + row * 17
    c.rect(x, y, 18, 13, "v"); c.rect(x, y + 9, 18, 4, "y"); c.hline(x + 1, y + 8, 6, "Y"); c.hline(x + 10, y + 8, 6, "Y")
    c.px(x + 3, y + 10, "o"); c.px(x + 8, y + 11, "o"); c.px(x + 13, y + 10, "o"); c.hline(x, y + 13, 18, "l") } })
sprite("feeder", { w: 38, h: 15, outline: "k" },
  rect(0, 4, 38, 8, "m"), hline(0, 4, 38, "l"), hline(0, 11, 38, "w"), rect(2, 3, 34, 4, "d"), rect(3, 2, 32, 4, "y"),
  (c) => { for (let x = 4; x < 34; x += 5) { c.px(x, 2, "Y"); c.px(x + 2, 4, "o"); c.px(x + 3, 3, "Y") } },
  rect(3, 12, 4, 3, "w"), rect(31, 12, 4, 3, "w"))
sprite("waterer", { w: 18, h: 20, outline: "k" },
  rect(4, 0, 10, 13, "z"), vline(4, 0, 13, "p"), vline(13, 0, 13, "S"), rect(6, 0, 6, 2, "S"), rect(7, 5, 4, 5, "B"),
  fillEl(0, 12, 18, 8, "S"), fillEl(2, 12, 14, 5, "b"), hline(5, 14, 5, "B"))
sprite("hay_bale", { w: 28, h: 22, outline: "k" },
  rect(0, 0, 28, 22, "y"), rect(0, 0, 28, 8, "Y"), hline(0, 8, 28, "o"), hline(0, 21, 28, "n"),
  scatter("_straw_*", 0, 0, 28, 22, 34, { clip: true, rflip: "xy" }), vline(8, 0, 22, "R"), vline(19, 0, 22, "R"))
