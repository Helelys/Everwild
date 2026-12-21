extends RefCounted
## Trilha da montanha (2026-12-21): a escada de pedra que vence cada faixa de
## pedra (tools/cliff_art.gd, "ridges"). 3 celulas de largura por 3 de altura;
## luz de cima-esquerda e so' as cores da pedra dos paredoes.

const Palette := preload("res://scripts/art/palette.gd")

const STAIRS_SIZE := Vector2i(48, 48)
const STEP := 8


static func stairs() -> Image:
	var w := STAIRS_SIZE.x
	var h := STAIRS_SIZE.y
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Degraus: piso claro, beirada iluminada e o espelho escuro embaixo.
	var curb := 6
	for i in h / STEP:
		var y := i * STEP
		img.fill_rect(Rect2i(curb, y, w - curb * 2, STEP), Palette.CLIFF_LIGHT)
		img.fill_rect(Rect2i(curb, y, w - curb * 2, 1), Palette.ROCK_WARM_LIGHT)
		img.fill_rect(Rect2i(curb, y + STEP - 3, w - curb * 2, 2), Palette.CLIFF_MID)
		img.fill_rect(Rect2i(curb, y + STEP - 1, w - curb * 2, 1), Palette.CLIFF_DARK)
		# Juntas das lajes, desencontradas de um degrau para o outro.
		var jx := curb + 10 + (i % 2) * 8
		while jx < w - curb - 2:
			img.fill_rect(Rect2i(jx, y + 1, 1, STEP - 3), Palette.CLIFF_MID)
			jx += 16
		# Sombra da mureta da direita no piso.
		img.fill_rect(Rect2i(w - curb - 3, y, 3, STEP - 1), Palette.CLIFF_MID)
	# Muretas dos lados, com o contorno de fora e musgo no pe'.
	for side in [0, 1]:
		var x0: int = 0 if side == 0 else w - curb
		img.fill_rect(Rect2i(x0, 0, curb, h), Palette.CLIFF_DARK if side == 1 else Palette.CLIFF_MID)
		img.fill_rect(Rect2i(x0 + (1 if side == 0 else 0), 0, 2, h), Palette.CLIFF_LIGHT if side == 0 else Palette.CLIFF_MID)
		img.fill_rect(Rect2i(x0 if side == 0 else w - 1, 0, 1, h), Palette.CLIFF_OUTLINE)
		img.fill_rect(Rect2i(x0 + (curb - 1 if side == 0 else 0), 0, 1, h), Palette.CLIFF_DEEP)
		for y in range(5, h, 11):
			img.fill_rect(Rect2i(x0 + 1, y, curb - 2, 1), Palette.CLIFF_DEEP)
		img.fill_rect(Rect2i(x0 + 1, h - 3, curb - 2, 2), Palette.MOSS_LIGHT)
		img.fill_rect(Rect2i(x0 + 2, h - 1, curb - 3, 1), Palette.LEAF_DARK)
	return img
