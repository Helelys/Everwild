extends RefCounted
## Arte da Professora Iara (2026-12-21), redesenhada a partir da imagem do
## usuario (art_src/pxl/ref/iara/iara_ref.webp): senhora de cabelo branco
## preso num coque alto, oculos de aro dourado, casaco roxo comprido aberto, com
## barra dourada, sobre um vestido roxo mais claro, e sapatos escuros.
##
## Mesma folha do protagonista (tools/player_art.gd): quadros 16x24, 6 poses x
## 4 direcoes (parada A/B e caminhada) e a linha das poses sentadas. O casaco
## cobre as pernas: na caminhada so' os sapatos se alternam, o corpo balanca e
## as maos vao e voltam. Luz de cima-esquerda. So' cores que ja' existem.

const Palette := preload("res://scripts/art/palette.gd")
const PlayerArt := preload("res://tools/player_art.gd")

const FRAME_SIZE := PlayerArt.FRAME_SIZE
const SIT_DROP := PlayerArt.SIT_DROP

# Cabeca: linhas 1..11. Corpo: 12..22. Sapatos: 23.
const HEAD_FRONT := [1, [
	"......lWWl......",
	".....lWWWWl.....",
	"......lmml......",
	"....lWWWWWWl....",
	"...lWWWWWWWll...",
	"..lWWWWWWWlllm..",
	"..WWlSSSSSSlmm..",
	"..lSgegSSgegSm..",
	"..mSSSSSSSSSSm..",
	"...sSpSSSSpSs...",
	"....sSSssSSs....",
]]

const HEAD_BACK := [1, [
	"......lWWl......",
	".....lWWWWl.....",
	"......lmml......",
	"....lWWWWWWl....",
	"...lWWWWWWWll...",
	"..lWWWWWWWWllm..",
	"..WWWWWWWWlllm..",
	"..lWWWWWWlllmm..",
	"..mllWWWlllmmm..",
	"...mmlllllmmm...",
	"....mmmmmmmm....",
]]

const HEAD_SIDE := [1, [
	"........lWWl....",
	".......lWWWWl...",
	".......lmmml....",
	"....lWWWWWWl....",
	"...lWWWWWWWll...",
	"..lWWWWWWWlllm..",
	"..WlSSSWWWlllm..",
	".SgegSSlWWllmm..",
	".SSSSSSSlWlmmm..",
	"..sSpSSSSlmmm...",
	"...sSSSSs.m.....",
]]

const BODY_FRONT := [12, [
	"....TDgPPgDT....",
	"...LDDgPPgDDT...",
	"...LDDgPPgDDT...",
	"...LDDgkkgDDT...",
	"...LDDgPPgDDT...",
	"...LDgPPPPgDT...",
	"...LDgPPPPgDT...",
	"...LDgPPPPgTT...",
	"..LDDgPPPPgTTT..",
	"..gggggPPggggg..",
	"...TTTTTTTTTT...",
]]

const BODY_BACK := [12, [
	"....TDDDDDDT....",
	"...LDDDDDDDDT...",
	"...LDDDDDDDDT...",
	"...LDDDDDDDDT...",
	"...LDDDTDDDDT...",
	"...LDDDTDDDDT...",
	"...LDDDTDDDDT...",
	"...LDDDTDDDTT...",
	"..LDDDDTDDDTTT..",
	"..gggggggggggg..",
	"...TTTTTTTTTT...",
]]

const BODY_SIDE := [12, [
	"....PgLDDDT.....",
	"...PgLDDDDDT....",
	"...PgLDDDDDT....",
	"...PgLDDDDDT....",
	"...PgLDDDDDT....",
	"...PgLDDDDDTT...",
	"..PPgLDDDDDTT...",
	"..PPgLDDDDDTT...",
	"..PPgLDDDDDTTT..",
	"..gggggggggggT..",
	"...TTTTTTTTTT...",
]]
## Maos (com o punho do casaco) dos lados do corpo, de frente e de costas.
const HAND_LEFT := ["L", "S", "s"]
const HAND_RIGHT := ["T", "S", "s"]
## Braco da frente no perfil: manga clara e a mao a frente do casaco.
const ARM_SIDE := ["LD", "LD", "LD", "LD", "SS"]
const ARM_TOP := 14
const SHOE := "bbb"
const SHOE_Y := 23


static func colors() -> Dictionary:
	return {
		"W": Palette.PETAL_WHITE, "l": Palette.ROCK_VIOLET_LIGHT, "m": Palette.ROCK_VIOLET_MID,
		"S": Palette.C_SKIN, "s": Palette.C_SKIN_SHADE, "e": Palette.TITLE_MOUNT_FAR,
		"g": Palette.GOLD_SHADE, "p": Palette.FLOWER_PINK,
		"P": Palette.ORE_VIOLET_DARK, "L": Palette.TITLE_HORIZON, "D": Palette.CLOTH_PURPLE,
		"T": Palette.SHOP_PLUM, "k": Palette.WOOD_DEEP, "b": Palette.C_BOOT_DARK,
	}


## Folha 96x120 no mesmo formato do protagonista.
static func build_sheet() -> Image:
	var sheet := Image.create_empty(FRAME_SIZE.x * PlayerArt.SHEET_COLUMNS, FRAME_SIZE.y * (PlayerArt.SHEET_ROWS + 1),
			false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in PlayerArt.SHEET_ROWS:
		for col in PlayerArt.POSES.size():
			sheet.blit_rect(build_frame(row, PlayerArt.POSES[col]), Rect2i(Vector2i.ZERO, FRAME_SIZE),
					Vector2i(col * FRAME_SIZE.x, row * FRAME_SIZE.y))
		sheet.blit_rect(build_frame(row, {"sit": true}), Rect2i(Vector2i.ZERO, FRAME_SIZE),
				Vector2i(row * FRAME_SIZE.x, PlayerArt.ROW_SIT * FRAME_SIZE.y))
	return sheet


static func build_frame(direction: int, pose: Dictionary) -> Image:
	if direction == PlayerArt.ROW_RIGHT:
		var mirrored := build_frame(PlayerArt.ROW_LEFT, pose)
		mirrored.flip_x()
		return mirrored
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := colors()
	var sit := pose.has("sit")
	var dy: int = SIT_DROP if sit else int(pose["body_dy"])
	var stride: int = 0 if sit else int(pose["stride"])
	var lift: int = 0 if sit else int(pose["lift"])
	var arm: int = 0 if sit else int(pose["arm"])
	var side := direction == PlayerArt.ROW_LEFT
	var front := direction == PlayerArt.ROW_DOWN
	# Sapatos: na passada um vai a frente (desce para fora do casaco) e o outro
	# fica escondido; na passagem o pe' levantado some sob a barra.
	if side:
		if not sit:
			if lift <= 0:
				_row(img, pal, SHOE, 3 + stride, SHOE_Y)
			if lift >= 0:
				_row(img, pal, "bb", 9 - stride, SHOE_Y)
	elif not sit or front:
		if not (lift < 0 or stride > 0):
			_row(img, pal, SHOE, 5, SHOE_Y)
		if not (lift > 0 or stride < 0):
			_row(img, pal, SHOE, 8, SHOE_Y)
	var body: Array = BODY_SIDE if side else (BODY_FRONT if front else BODY_BACK)
	# Sentada, a barra do casaco fica em cima do banco (as ultimas linhas somem).
	var rows: Array = (body[1] as Array).slice(0, 11 - SIT_DROP) if sit else body[1]
	_rows(img, pal, rows, 0, int(body[0]) + dy)
	if sit:
		if side:
			# Colo para a frente e os sapatos no chao.
			_rows(img, pal, ["PPPgLDDDDT", "ggggggggTT"], 1, 20)
			_row(img, pal, "bb", 1, SHOE_Y)
			_rows(img, pal, ["TT"], 1, 22)
		elif front:
			_rows(img, pal, ["..LDDgPPPPgTTT..", "..gggggPPggggg..", "...TTTTTTTTTT..."], 0, 20)
	if side:
		_rows(img, pal, ARM_SIDE, 6 - arm, ARM_TOP - 1 + dy)
	else:
		_rows(img, pal, HAND_LEFT, 2, ARM_TOP + 1 + dy + arm)
		_rows(img, pal, HAND_RIGHT, 13, ARM_TOP + 1 + dy - arm)
	var head: Array = HEAD_SIDE if side else (HEAD_FRONT if front else HEAD_BACK)
	_rows(img, pal, head[1], 0, int(head[0]) + dy)
	PlayerArt._outline(img, Palette.C_OUTLINE)
	return img


static func _rows(img: Image, pal: Dictionary, rows: Array, x: int, y: int) -> void:
	for i in rows.size():
		_row(img, pal, rows[i], x, y + i)


static func _row(img: Image, pal: Dictionary, line: String, x: int, y: int) -> void:
	for j in line.length():
		var key := line[j]
		if key != "." and x + j >= 0 and y >= 0 and x + j < FRAME_SIZE.x and y < FRAME_SIZE.y:
			img.set_pixel(x + j, y, pal[key])
