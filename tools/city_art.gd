extends RefCounted
## Cidade grande da abertura (2026-12-21): fim de tarde cinzento, predios com
## janelas, calcada, meio-fio, rua com faixa e a parada de onibus; e o onibus
## (de lado, virado para a esquerda). Luz de cima-esquerda; so' tokens da
## paleta que ja' existem nas artes do jogo.

const Palette := preload("res://scripts/art/palette.gd")

const SIZE := Vector2i(400, 180)
const SIDEWALK_TOP := 104
const CURB_TOP := 140
const ROAD_TOP := 144
const STOP_X := 250
const BUS_SIZE := Vector2i(88, 40)

## Predios da frente: [x, largura, topo, cor da fachada, sombra].
const BUILDINGS: Array = [
	[0, 58, 44, "CLIFF_MID", "CLIFF_DARK"], [58, 70, 30, "ROCK_DARK", "CLIFF_MID"],
	[128, 54, 52, "CLIFF_LIGHT", "CLIFF_MID"], [182, 64, 36, "CLIFF_MID", "CLIFF_DARK"],
	[246, 62, 58, "ROCK_DARK", "CLIFF_MID"], [308, 52, 40, "CLIFF_LIGHT", "CLIFF_MID"],
	[360, 40, 48, "CLIFF_MID", "CLIFF_DARK"],
]
## Silhueta do fundo: [x, largura, topo].
const SKYLINE: Array = [
	[10, 30, 18], [44, 22, 10], [90, 40, 22], [140, 26, 6], [176, 34, 16], [222, 20, 12],
	[262, 44, 20], [318, 24, 8], [350, 40, 14],
]


static func _c(name: String) -> Color:
	return (load("res://scripts/art/palette.gd") as Script).get_script_constant_map()[name]


static func city() -> Image:
	var img := _image(SIZE)
	# Ceu de fim de tarde em faixas.
	_rect(img, 0, 0, SIZE.x, 14, Palette.TITLE_MOUNT_FAR)
	_rect(img, 0, 14, SIZE.x, 12, Palette.TITLE_MOUNT_FAR_LIGHT)
	_rect(img, 0, 26, SIZE.x, 24, Palette.TITLE_HORIZON)
	for b: Array in SKYLINE:
		_rect(img, b[0], b[2], b[1], 60 - b[2], Palette.CLIFF_DARK)
		for wy in range(b[2] + 4, 54, 6):
			for wx in range(b[0] + 3, b[0] + b[1] - 3, 6):
				if (wx + wy) % 4 == 0:
					_rect(img, wx, wy, 2, 2, Palette.GOLD_SHADE)
	for b: Array in BUILDINGS:
		_building(img, b[0], b[1], b[2], _c(b[3]), _c(b[4]))
	# Calcada: placas de 16 px e a sombra dos predios no alto.
	_rect(img, 0, SIDEWALK_TOP, SIZE.x, CURB_TOP - SIDEWALK_TOP, Palette.ROCK_LIGHT)
	_rect(img, 0, SIDEWALK_TOP, SIZE.x, 2, Palette.ROCK_MID)
	_rect(img, 0, 122, SIZE.x, 1, Palette.ROCK_MID)
	for x in range(8, SIZE.x, 16):
		_rect(img, x, SIDEWALK_TOP + 2, 1, 20, Palette.ROCK_MID)
		_rect(img, x + 8, 123, 1, CURB_TOP - 123, Palette.ROCK_MID)
	# Meio-fio e rua com a faixa tracejada.
	_rect(img, 0, CURB_TOP, SIZE.x, 1, Palette.TITLE_SNOW)
	_rect(img, 0, CURB_TOP + 1, SIZE.x, 3, Palette.ROCK_DARK)
	_rect(img, 0, ROAD_TOP, SIZE.x, SIZE.y - ROAD_TOP, Palette.CLIFF_DARK)
	_rect(img, 0, ROAD_TOP, SIZE.x, 2, Palette.CLIFF_OUTLINE)
	for x in range(4, SIZE.x, 28):
		_rect(img, x, 163, 14, 2, Palette.ROCK_LIGHT)
	# Postes de luz.
	for x in [40, 186, 356]:
		_rect(img, x, 70, 2, 64, Palette.CLIFF_OUTLINE)
		_rect(img, x - 3, 68, 8, 3, Palette.CLIFF_OUTLINE)
		_rect(img, x - 2, 71, 6, 2, Palette.GOLD_LIGHT)
	_bus_stop(img)
	return img


static func _building(img: Image, x: int, w: int, top: int, face: Color, shade: Color) -> void:
	_rect(img, x, top, w, SIDEWALK_TOP - top, face)
	_rect(img, x, top, w, 3, Palette.ROCK_LIGHT)
	_rect(img, x, top + 3, w, 1, shade)
	_rect(img, x + w - 3, top + 4, 3, SIDEWALK_TOP - top - 4, shade)
	# Janelas em grade: as acesas (azuladas) e as apagadas.
	var row := 0
	for wy in range(top + 9, SIDEWALK_TOP - 24, 14):
		var col := 0
		for wx in range(x + 6, x + w - 12, 12):
			var lit := (row * 3 + col + x) % 5 < 2
			_rect(img, wx - 1, wy - 1, 8, 10, Palette.CLIFF_OUTLINE)
			_rect(img, wx, wy, 6, 8, Palette.BLUEBELL_LIGHT if lit else Palette.CLIFF_DARK)
			_rect(img, wx, wy, 6, 1, Palette.TITLE_SNOW if lit else Palette.CLIFF_MID)
			col += 1
		row += 1
	# Porta.
	var door_x := x + w / 2 - 6
	_rect(img, door_x - 1, SIDEWALK_TOP - 19, 14, 19, Palette.CLIFF_OUTLINE)
	_rect(img, door_x, SIDEWALK_TOP - 18, 12, 18, Palette.CLIFF_DARK)
	_rect(img, door_x + 2, SIDEWALK_TOP - 16, 3, 12, Palette.BLUEBELL_DARK)
	_rect(img, door_x + 7, SIDEWALK_TOP - 16, 3, 12, Palette.BLUEBELL_DARK)


static func _bus_stop(img: Image) -> void:
	var x := STOP_X
	# Vidro do fundo, banco, colunas e o teto.
	_rect(img, x + 2, 94, 50, 26, Palette.CLIFF_OUTLINE)
	_rect(img, x + 3, 95, 48, 24, Palette.BLUEBELL_DARK)
	_rect(img, x + 3, 95, 48, 2, Palette.BLUEBELL_LIGHT)
	_rect(img, x + 8, 112, 38, 3, Palette.WOOD_MID)
	_rect(img, x + 8, 115, 38, 1, Palette.WOOD_SHADE)
	_rect(img, x + 10, 116, 2, 6, Palette.CLIFF_OUTLINE)
	_rect(img, x + 42, 116, 2, 6, Palette.CLIFF_OUTLINE)
	for post in [x, x + 52]:
		_rect(img, post, 90, 3, 40, Palette.CLIFF_OUTLINE)
	_rect(img, x - 4, 86, 62, 5, Palette.CLIFF_OUTLINE)
	_rect(img, x - 3, 87, 60, 2, Palette.CLIFF_LIGHT)
	# Placa da parada.
	_rect(img, x + 64, 84, 2, 50, Palette.ROCK_DARK)
	_rect(img, x + 58, 82, 14, 14, Palette.CLIFF_OUTLINE)
	_rect(img, x + 59, 83, 12, 12, Palette.BERRY)
	_rect(img, x + 61, 86, 8, 5, Palette.TEXT_LIGHT)
	_rect(img, x + 62, 91, 2, 2, Palette.TEXT_LIGHT)
	_rect(img, x + 66, 91, 2, 2, Palette.TEXT_LIGHT)


## Onibus de lado, virado para a esquerda: amarelo com faixa, janelas e rodas.
static func bus() -> Image:
	var img := _image(BUS_SIZE)
	var w := BUS_SIZE.x
	_rect(img, 1, 2, w - 2, 32, Palette.CLIFF_OUTLINE)
	_rect(img, 2, 3, w - 4, 30, Palette.GOLD)
	_rect(img, 2, 3, w - 4, 2, Palette.GOLD_BRIGHT)
	_rect(img, 2, 26, w - 4, 7, Palette.GOLD_SHADE)
	_rect(img, 2, 22, w - 4, 3, Palette.BERRY)
	# Para-brisa na frente (esquerda) e as janelas.
	_rect(img, 3, 7, 10, 12, Palette.CLIFF_OUTLINE)
	_rect(img, 4, 8, 8, 10, Palette.BLUEBELL_LIGHT)
	for wx in range(18, w - 8, 14):
		_rect(img, wx, 7, 12, 10, Palette.CLIFF_OUTLINE)
		_rect(img, wx + 1, 8, 10, 8, Palette.BLUEBELL_DARK)
		_rect(img, wx + 1, 8, 10, 2, Palette.BLUEBELL_LIGHT)
	# Porta da frente.
	_rect(img, 14, 7, 3, 25, Palette.CLIFF_OUTLINE)
	# Farol e rodas.
	_rect(img, 2, 27, 3, 3, Palette.TEXT_LIGHT)
	for cx in [18, w - 18]:
		_rect(img, cx - 6, 30, 12, 8, Palette.CLIFF_OUTLINE)
		_rect(img, cx - 5, 31, 10, 7, Palette.INK_DARK)
		_rect(img, cx - 2, 33, 4, 3, Palette.ROCK_MID)
	return img


static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)
