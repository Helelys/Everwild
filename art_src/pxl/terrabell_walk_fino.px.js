// Terrabell no mapa (celeiro): folha do usuario em pixel fino, quadros de 80x64,
// com os pes no fundo. Mesma paleta das poses de batalha. Linhas: 0 baixo e
// 2 cima (a folha so' tem uma pose de cada: as patas sobem uma de cada vez e o
// corpo balanca 1 px), 1 lado/esquerda (o direito e' o espelho), 3 corrida,
// 4 pastando, 5 desmaio, 6 dormindo.
use(["#0b0a0f", "#262833", "#3b404c", "#555b66", "#7b808a", "#6f7a2a", "#3f1f1a", "#6b3222", "#8c4a30", "#a9684c", "#b89c84", "#dcc3a4", "#f3e2c8", "#c65f62", "#f0918d", "#fffaf0"])
const S = 0.3, W = 80, H = 64, COLS = 7 // pixel fino: o dobro da folha antiga
const sizes = {
  p00: [184, 187], p03: [189, 186],
  p07: [204, 155], p08: [198, 151], p09: [180, 152], p10: [202, 152], p11: [213, 154], p13: [203, 148], p15: [175, 148],
  p06: [231, 146], p17: [232, 156], p18: [213, 157], p19: [217, 145], p12: [207, 145], p14: [190, 144],
  p21: [238, 145], p23: [242, 147], p20: [225, 148], p22: [216, 150], p25: [229, 100], p27: [211, 87], p29: [199, 85],
}
const fw = (k) => Math.round(sizes[k][0] * S), fh = (k) => Math.round(sizes[k][1] * S)
for (const k in sizes) sprite("_" + k, { w: fw(k), h: fh(k) }, image("ref/terrabell/parts/" + k + ".png", 0, 0, { scale: S }))

const items = []
const put = (k, col, row, dx = 0) => items.push(stamp("_" + k, col * W + dx * 2, row * H + H - fh(k)))
// Frente e costas: 4 quadros a partir de uma pose. LEG = altura das patas.
const LEG = 16
for (const [k, row] of [["p00", 0], ["p03", 2]]) {
  const w = fw(k), h = fh(k), half = Math.round(w / 2)
  ;[[0, 0, 0], [2, 4, 0], [0, 0, 0], [2, 0, 4]].forEach(([bob, left, right], col) => {
    const x = col * W + Math.floor((W - w) / 2), y = row * H + H - h
    items.push(clip([x, y + h - LEG - left, half, LEG], stamp("_" + k, x, y - left)))
    items.push(clip([x + half, y + h - LEG - right, w - half, LEG], stamp("_" + k, x, y - right)))
    items.push(clip([x, y - 2, w, h - LEG + 2], stamp("_" + k, x, y + bob)))
  })
}
// De lado o focinho fica parado, para o corpo nao tremer com o rabo.
;["p07", "p08", "p09", "p10", "p11", "p13", "p15"].forEach((k, c) => put(k, c, 1, 4))
;["p06", "p17", "p18", "p19", "p12", "p14"].forEach((k, c) => put(k, c, 3, 3))
;["p07", "p21", "p23", "p21"].forEach((k, c) => put(k, c, 4, [4, 2, 2, 2][c]))
;["p20", "p22", "p25", "p27"].forEach((k, c) => put(k, c, 5, 3))
put("p25", 0, 6, 3)
put("p29", 1, 6, 5)
sprite("terrabell_world_sheet", { w: W * COLS, h: H * 7 }, ...items)
scene("review_terrabell_walk", { w: W * COLS + 8, h: H * 7 + 8, bg: "#7fae5a" }, stamp("terrabell_world_sheet", 4, 4))
