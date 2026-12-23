// Haxe no mapa (galinheiro): folha de andar do usuario (ref/haxe/haxe_walk_ref.webp)
// reduzida para quadros de 24x24 com os pes no fundo. Mesma paleta das poses
// de batalha. Linhas: 0 frente/baixo, 1 lado/esquerda (o lado direito e' o
// espelho), 2 costas/cima, 3 asas, 4 bicando, 5 desmaio de frente, 6 deitado.
use(["#060202", "#e8a733", "#291212", "#421d1e", "#b9ada0", "#773835", "#97313b", "#b04a43", "#8f685b", "#d43f47", "#c16448", "#b68477", "#d19f8f", "#dcb290", "#e9c9ae", "#f6dbbe"])
const S = 0.105, C = 24
const sizes = {
  r0_0: [183, 192], r0_1: [177, 192], r0_2: [176, 193], r0_3: [188, 190], r0_4: [169, 197], r0_5: [161, 197], r0_6: [161, 195], r0_7: [153, 200],
  r1_4: [163, 184], r1_5: [163, 182], r1_6: [161, 182], r1_7: [166, 183],
  r2_0: [193, 181], r2_1: [185, 187], r2_2: [180, 169], r2_3: [180, 175], r2_4: [173, 174], r2_5: [170, 172], r2_6: [165, 169], r2_7: [157, 163],
  r3_0: [190, 189], r3_1: [181, 182], r3_2: [175, 163], r3_3: [199, 125], r3_4: [193, 135], r3_5: [217, 118], r3_6: [233, 98],
}
const rows = [
  ["r0_0", "r0_1", "r0_2", "r0_3"],
  ["r0_4", "r0_5", "r0_6", "r0_7"],
  ["r1_4", "r1_5", "r1_6", "r1_7"],
  ["r2_0", "r2_1", "r2_2", "r2_3"],
  ["r2_4", "r2_5", "r2_6", "r2_7"],
  ["r3_0", "r3_1", "r3_2", "r3_3"],
  ["r3_4", "r3_5", "r3_6", "r3_6"],
]
for (const k in sizes) {
  const [w, h] = sizes[k]
  sprite("_" + k, { w: Math.round(w * S), h: Math.round(h * S) }, image("ref/haxe/walk/" + k + ".png", 0, 0, { scale: S }))
}
const items = []
rows.forEach((row, r) => row.forEach((k, c) => {
  const [w, h] = sizes[k]
  const fw = Math.round(w * S), fh = Math.round(h * S)
  items.push(stamp("_" + k, c * C + Math.floor((C - fw) / 2), r * C + C - fh))
}))
sprite("haxe_world_sheet", { w: C * 4, h: C * rows.length }, ...items)
scene("review_haxe_walk", { w: C * 4 + 8, h: C * rows.length + 8, bg: "#7fae5a" }, stamp("haxe_world_sheet", 4, 4))
