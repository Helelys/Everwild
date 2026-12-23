extends RefCounted
## Arte da cabana da fazenda: fachada, moveis (cama, mesa, bau, tapete) e o
## atlas de tiles do interior (piso de tabuas, parede de troncos, viga, vazio
## e porta). Tudo desenhado por codigo com tokens de scripts/art/palette.gd
## (nenhuma cor nova) e luz de cima-esquerda (PX-05). Deterministico.
##
## Gravado por tools/generate_cabin.gd em assets/objects e assets/environment.

const Palette := preload("res://scripts/art/palette.gd")

const CABIN_SIZE := Vector2i(96, 88)
const BED_SIZE := Vector2i(16, 32)
const TABLE_SIZE := Vector2i(32, 24)
## Bau: 2 quadros de 16x16 lado a lado (0 = fechado, 1 = aberto).
const CHEST_SIZE := Vector2i(32, 16)
const RUG_SIZE := Vector2i(48, 32)
const TILE := 16
## Telhado da fachada: linhas do topo e da base do trapezio.
const ROOF_TOP := 9
const ROOF_BOTTOM := 46
## Recuo maximo (px) de cada lado no topo do telhado.
const ROOF_TOP_INSET := 12

## Colunas do atlas do interior (linha 0).
const TILE_FLOOR_A := 0
const TILE_FLOOR_B := 1
const TILE_WALL := 2
const TILE_WALL_WINDOW := 3
const TILE_BEAM := 4
const TILE_VOID := 5
const TILE_DOOR := 6
const ATLAS_COLUMNS := 7


# ---------------------------------------------------------------- fachada

static func cabin() -> Image:
	var img := _image(CABIN_SIZE)
	# Telhado de telhas em trapezio (mais estreito no topo): fileiras de 5 px,
	# emendas alternadas e realce no topo de cada fileira.
	for y in range(ROOF_TOP, ROOF_BOTTOM):
		var inset := _roof_inset(y)
		var x0 := 1 + inset
		var w := 94 - inset * 2
		var band := (y - ROOF_TOP) % 5
		var color := Palette.C_BAND
		if band == 0:
			color = Palette.BERRY
		elif band == 4:
			color = Palette.SOIL_EDGE
		_rect(img, x0, y, w, 1, color)
		if band != 4:
			var shift := 0 if ((y - ROOF_TOP) / 5) % 2 == 0 else 4
			for x in range(x0 + shift, x0 + w, 8):
				_rect(img, x, y, 1, 1, Palette.SOIL_EDGE)
		# Beirada lateral do telhado (tabua de acabamento).
		_rect(img, x0, y, 1, 1, Palette.WOOD_DEEP)
		_rect(img, x0 + w - 1, y, 1, 1, Palette.WOOD_DEEP)
	# Cumeeira de madeira no topo do trapezio.
	var ridge := _roof_inset(ROOF_TOP)
	_rect(img, ridge, ROOF_TOP - 3, 96 - ridge * 2, 3, Palette.WOOD_DEEP)
	_rect(img, ridge + 1, ROOF_TOP - 3, 94 - ridge * 2, 1, Palette.WOOD_MID)
	# Chamine de pedra apoiada no telhado (a direita).
	_rect(img, 68, 1, 10, 16, Palette.ROCK_MID)
	_rect(img, 67, 1, 12, 2, Palette.ROCK_DARK)
	for y in [6, 10, 14]:
		_rect(img, 68, y, 10, 1, Palette.ROCK_DARK)
	_rect(img, 76, 3, 2, 14, Palette.ROCK_DARK)
	_rect(img, 69, 4, 2, 1, Palette.ROCK_LIGHT)
	_rect(img, 72, 8, 2, 1, Palette.ROCK_LIGHT)
	_rect(img, 69, 12, 2, 1, Palette.ROCK_LIGHT)
	# Beiral (sombra do telhado sobre a parede).
	_rect(img, 1, 45, 94, 2, Palette.WOOD_SHADE)
	_rect(img, 6, 47, 84, 3, Palette.WOOD_DEEP)
	# Parede de troncos.
	for y in range(50, 84, 6):
		_rect(img, 6, y, 84, 6, Palette.WOOD_MID)
		_rect(img, 6, y, 84, 1, Palette.WOOD_LIGHT)
		_rect(img, 6, y + 5, 84, 1, Palette.WOOD_SHADE)
	_rect(img, 82, 50, 8, 34, Palette.WOOD_SHADE)   # lado na sombra
	# Pontas dos troncos nos cantos.
	for y in range(50, 84, 6):
		for x in [4, 88]:
			_rect(img, x, y + 1, 4, 4, Palette.TRUNK_LIGHT)
			_rect(img, x + 1, y + 2, 2, 2, Palette.TRUNK_DARK)
	# Janelas acesas (luz quente de dentro).
	for wx in [16, 66]:
		_window(img, wx, 58)
	# Porta de tabuas com macaneta dourada.
	_rect(img, 39, 59, 18, 25, Palette.WOOD_DEEP)
	_rect(img, 40, 60, 16, 24, Palette.WOOD_SHADE)
	for x in [43, 47, 51]:
		_rect(img, x, 60, 1, 24, Palette.WOOD_DEEP)
	_rect(img, 40, 60, 16, 1, Palette.WOOD_MID)
	_rect(img, 40, 66, 16, 1, Palette.WOOD_MID)
	_rect(img, 40, 77, 16, 1, Palette.WOOD_MID)
	_rect(img, 53, 71, 2, 2, Palette.GOLD)
	_rect(img, 53, 71, 1, 1, Palette.GOLD_LIGHT)
	# Alicerce de pedra e degrau na porta.
	_rect(img, 4, 84, 88, 3, Palette.ROCK_MID)
	_rect(img, 4, 84, 88, 1, Palette.ROCK_LIGHT)
	for x in range(10, 92, 12):
		_rect(img, x, 85, 1, 2, Palette.ROCK_DARK)
	_rect(img, 37, 84, 22, 3, Palette.ROCK_LIGHT)
	_rect(img, 37, 86, 22, 1, Palette.ROCK_DARK)
	# Floreira sob a janela esquerda.
	_rect(img, 15, 71, 16, 3, Palette.WOOD_SHADE)
	for x in [16, 19, 22, 25, 28]:
		_rect(img, x, 69, 2, 2, Palette.LEAF_MID)
	for x in [17, 23, 29]:
		_rect(img, x, 68, 1, 1, Palette.FLOWER_PINK)
	for x in [20, 26]:
		_rect(img, x, 68, 1, 1, Palette.FLOWER_YELLOW)
	_outline(img)
	return img


static func _roof_inset(y: int) -> int:
	return int(round(float(ROOF_BOTTOM - 1 - y) * ROOF_TOP_INSET / float(ROOF_BOTTOM - 1 - ROOF_TOP)))


static func _window(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 14, 12, Palette.WOOD_DEEP)
	_rect(img, x + 1, y + 1, 12, 10, Palette.GOLD_LIGHT)
	_rect(img, x + 1, y + 1, 5, 4, Palette.FLOWER_YELLOW)
	_rect(img, x + 7, y + 1, 1, 10, Palette.WOOD_DEEP)
	_rect(img, x + 1, y + 6, 12, 1, Palette.WOOD_DEEP)
	_rect(img, x + 8, y + 7, 5, 4, Palette.GOLD)
	_rect(img, x - 1, y + 12, 16, 1, Palette.WOOD_LIGHT)


# ---------------------------------------------------------------- moveis

static func bed() -> Image:
	var img := _image(BED_SIZE)
	# Cabeceira.
	_rect(img, 1, 1, 14, 5, Palette.WOOD_MID)
	_rect(img, 1, 1, 14, 1, Palette.WOOD_LIGHT)
	_rect(img, 1, 5, 14, 1, Palette.WOOD_SHADE)
	# Estrado (laterais) e pe da cama.
	_rect(img, 1, 6, 14, 24, Palette.WOOD_SHADE)
	_rect(img, 1, 28, 14, 2, Palette.WOOD_MID)
	_rect(img, 1, 30, 14, 1, Palette.WOOD_DEEP)
	# Travesseiro.
	_rect(img, 3, 7, 10, 4, Palette.PETAL_WHITE)
	_rect(img, 3, 10, 10, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 12, 7, 1, 4, Palette.MUSHROOM_STEM_SHADE)
	# Lencol dobrado e cobertor vermelho com faixa dourada.
	_rect(img, 2, 12, 12, 2, Palette.PETAL_WHITE)
	_rect(img, 2, 14, 12, 14, Palette.BERRY)
	_rect(img, 12, 14, 2, 14, Palette.C_BAND)
	_rect(img, 2, 20, 12, 2, Palette.GOLD)
	_rect(img, 12, 20, 2, 2, Palette.GOLD_SHADE)
	_rect(img, 2, 27, 12, 1, Palette.C_BAND)
	_outline(img)
	return img


static func table() -> Image:
	var img := _image(TABLE_SIZE)
	# Pernas.
	for x in [3, 26]:
		_rect(img, x, 15, 3, 8, Palette.WOOD_DEEP)
	# Tampo de tabuas.
	_rect(img, 1, 2, 30, 12, Palette.WOOD_LIGHT)
	for y in [5, 9]:
		_rect(img, 1, y, 30, 1, Palette.WOOD_MID)
	_rect(img, 1, 13, 30, 1, Palette.WOOD_MID)
	_rect(img, 1, 14, 30, 3, Palette.WOOD_SHADE)
	_rect(img, 28, 2, 3, 12, Palette.WOOD_MID)
	# Vela.
	_rect(img, 6, 4, 2, 5, Palette.PETAL_WHITE)
	_rect(img, 6, 8, 2, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 6, 2, 2, 2, Palette.GOLD_LIGHT)
	_rect(img, 6, 1, 1, 1, Palette.FLOWER_YELLOW)
	# Prato com cenouras.
	_rect(img, 16, 5, 9, 6, Palette.PETAL_WHITE)
	_rect(img, 16, 10, 9, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 18, 7, 4, 1, Palette.CARROT_ORANGE)
	_rect(img, 19, 8, 4, 1, Palette.CARROT_DARK)
	_rect(img, 17, 6, 1, 1, Palette.LEAF_MID)
	_rect(img, 22, 7, 1, 1, Palette.LEAF_MID)
	_outline(img)
	return img


static func chest() -> Image:
	var img := _image(CHEST_SIZE)
	_chest_frame(img, 0, false)
	_chest_frame(img, TILE, true)
	return img


static func _chest_frame(img: Image, ox: int, open: bool) -> void:
	var frame := _image(Vector2i(TILE, TILE))
	# Corpo.
	_rect(frame, 2, 7, 12, 7, Palette.WOOD_MID)
	_rect(frame, 2, 10, 12, 1, Palette.WOOD_SHADE)
	_rect(frame, 2, 13, 12, 1, Palette.WOOD_SHADE)
	_rect(frame, 12, 7, 2, 7, Palette.WOOD_SHADE)
	for x in [4, 11]:
		_rect(frame, x, 7, 1, 7, Palette.GOLD_SHADE)
	if open:
		# Tampa aberta para tras e o fundo escuro com um brilho.
		_rect(frame, 2, 1, 12, 3, Palette.WOOD_SHADE)
		_rect(frame, 2, 1, 12, 1, Palette.WOOD_MID)
		_rect(frame, 2, 4, 12, 3, Palette.WOOD_DEEP)
		_rect(frame, 5, 5, 1, 1, Palette.GOLD_BRIGHT)
		_rect(frame, 9, 5, 2, 1, Palette.CARROT_ORANGE)
	else:
		# Tampa fechada e fechadura dourada.
		_rect(frame, 2, 3, 12, 4, Palette.WOOD_LIGHT)
		_rect(frame, 2, 3, 12, 1, Palette.TRUNK_LIGHT)
		_rect(frame, 12, 3, 2, 4, Palette.WOOD_MID)
		for x in [4, 11]:
			_rect(frame, x, 3, 1, 4, Palette.GOLD_SHADE)
		_rect(frame, 7, 6, 2, 3, Palette.GOLD)
		_rect(frame, 7, 7, 1, 1, Palette.INK_DARK)
	_outline(frame)
	img.blit_rect(frame, Rect2i(0, 0, TILE, TILE), Vector2i(ox, 0))


static func rug() -> Image:
	var img := _image(RUG_SIZE)
	_rect(img, 1, 1, 46, 30, Palette.RUBY_SHADE)
	_rect(img, 2, 2, 44, 28, Palette.C_BAND)
	_rect(img, 4, 4, 40, 24, Palette.GOLD_SHADE)
	_rect(img, 5, 5, 38, 22, Palette.BERRY)
	# Losangos dourados no centro.
	for cx in [14, 24, 34]:
		for i in 4:
			_rect(img, cx - i, 12 + i, 1 + i * 2, 1, Palette.GOLD)
			_rect(img, cx - i, 19 - i, 1 + i * 2, 1, Palette.GOLD)
	# Franjas.
	for x in range(3, 46, 3):
		_rect(img, x, 0, 1, 1, Palette.PETAL_WHITE)
		_rect(img, x, 31, 1, 1, Palette.PETAL_WHITE)
	return img


# ---------------------------------------------------------------- interior

static func interior_atlas() -> Image:
	var img := _image(Vector2i(TILE * ATLAS_COLUMNS, TILE))
	_floor_tile(img, TILE_FLOOR_A, [3, 11, 7, 14])
	_floor_tile(img, TILE_FLOOR_B, [9, 2, 13, 5])
	_wall_tile(img, TILE_WALL, false)
	_wall_tile(img, TILE_WALL_WINDOW, true)
	# Viga (topo das paredes visto de cima).
	var bx := TILE_BEAM * TILE
	_rect(img, bx, 0, TILE, TILE, Palette.WOOD_DEEP)
	_rect(img, bx, 0, TILE, 1, Palette.WOOD_SHADE)
	_rect(img, bx, 7, TILE, 1, Palette.WOOD_SHADE)
	_rect(img, bx + 3, 3, 1, 1, Palette.WOOD_MOSS_SHADE)
	_rect(img, bx + 11, 11, 1, 1, Palette.WOOD_MOSS_SHADE)
	# Vazio fora da casa.
	_rect(img, TILE_VOID * TILE, 0, TILE, TILE, Palette.INK_DARK)
	# Porta (vista de dentro, na parede de baixo).
	var dx := TILE_DOOR * TILE
	_rect(img, dx, 0, TILE, TILE, Palette.WOOD_SHADE)
	for x in [3, 7, 11, 15]:
		_rect(img, dx + x, 0, 1, TILE, Palette.WOOD_DEEP)
	_rect(img, dx, 0, TILE, 2, Palette.WOOD_DEEP)
	_rect(img, dx, 6, TILE, 1, Palette.WOOD_MID)
	return img


## Piso de 4 tabuas de 4 px; joints = x da emenda de cada tabua.
static func _floor_tile(img: Image, column: int, joints: Array) -> void:
	var ox := column * TILE
	for board in 4:
		var y := board * 4
		_rect(img, ox, y, TILE, 4, Palette.WOOD_MID)
		_rect(img, ox, y, TILE, 1, Palette.WOOD_LIGHT)
		_rect(img, ox, y + 3, TILE, 1, Palette.WOOD_SHADE)
		_rect(img, ox + int(joints[board]), y, 1, 3, Palette.WOOD_SHADE)
	_rect(img, ox + 5, 5, 1, 1, Palette.WOOD_DEEP)
	_rect(img, ox + 12, 13, 1, 1, Palette.WOOD_DEEP)


static func _wall_tile(img: Image, column: int, with_window: bool) -> void:
	var ox := column * TILE
	for y in [0, 5, 10]:
		_rect(img, ox, y, TILE, 5, Palette.WOOD_MID)
		_rect(img, ox, y, TILE, 1, Palette.WOOD_LIGHT)
		_rect(img, ox, y + 4, TILE, 1, Palette.WOOD_SHADE)
	_rect(img, ox, 15, TILE, 1, Palette.WOOD_DEEP)
	if with_window:
		_rect(img, ox + 2, 2, 12, 10, Palette.WOOD_DEEP)
		if Base.night:
			Base._night_view(img, Rect2i(ox + 3, 3, 10, 8))
		else:
			_rect(img, ox + 3, 3, 10, 8, Palette.BLUEBELL_LIGHT)
			_rect(img, ox + 3, 3, 4, 3, Palette.PETAL_WHITE)
		_rect(img, ox + 8, 3, 1, 8, Palette.WOOD_DEEP)
		_rect(img, ox + 3, 7, 10, 1, Palette.WOOD_DEEP)
		if not Base.night:
			_rect(img, ox + 9, 8, 4, 3, Palette.BLUEBELL_MID)
		_rect(img, ox + 1, 12, 14, 1, Palette.WOOD_LIGHT)


# ---------------------------------------------------------------- helpers

static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)


## Contorno externo de 1 px (PX-03) na cor de tinta.
static func _outline(img: Image) -> void:
	var paint: Array[Vector2i] = []
	var size := img.get_size()
	for y in size.y:
		for x in size.x:
			if img.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + o
				if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and img.get_pixel(n.x, n.y).a > 0.0:
					paint.append(Vector2i(x, y))
					break
	for p in paint:
		img.set_pixel(p.x, p.y, Palette.INK_DARK)


# ---------------------------------------------------------------- sala da casa

const Base := preload("res://tools/interior_art.gd")
const ROOM_SIZE := Vector2i(320, 192)
## Piso livre (o mesmo de CabinLayout.FURNITURE_AREA) e vao da porta.
const ROOM_FLOOR := Rect2i(64, 48, 192, 112)
const ROOM_DOOR := Rect2i(144, 160, 32, 32)
const ROOM_WALL_TOP := 4


## Sala da casa do jogador (2026-12-22): parede alta com papel listrado e
## lambril, vigas, tres janelas com sol no piso, tapetes e capacho. Os moveis,
## o fogao e a estante sao cenas soltas por cima (tools/generate_cabin.gd).
static func room() -> Image:
	var img := _image(ROOM_SIZE)
	img.fill(Palette.INK_DARK)
	var area := ROOM_FLOOR
	var x := area.position.x
	var w := area.size.x
	var windows: Array[int] = [88, 160, 234]
	Base._frame(img, Rect2i(x, ROOM_WALL_TOP, w, area.end.y - ROOM_WALL_TOP), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	Base._frame(img, ROOM_DOOR, Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	var sun: Array = []
	for cx in windows:
		sun.append([cx - 4, 50, 26, 62])
	Base._floor(img, area, sun)
	Base._floor(img, ROOM_DOOR, [])
	# Papel de parede: listras creme com raminhos.
	_rect(img, x, ROOM_WALL_TOP, w, 44, Palette.HUD_PAPER)
	for sx in range(x + 4, x + w, 12):
		_rect(img, sx, 8, 5, 26, Palette.HUD_PAPER_LIGHT)
	for sx in range(x + 11, x + w, 24):
		for sy: int in [13, 25]:
			_rect(img, sx, sy, 2, 2, Palette.SHOP_ROSE)
			_rect(img, sx, sy + 2, 1, 2, Palette.LEAF_MID)
	# Vigas do teto e nos cantos.
	_rect(img, x, ROOM_WALL_TOP, w, 4, Palette.SHOP_WOOD_MID)
	_rect(img, x, ROOM_WALL_TOP, w, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, x, 8, w, 1, Palette.SHOP_WOOD_DARK)
	for bx: int in [x, x + w - 5]:
		_rect(img, bx, 8, 5, 26, Palette.SHOP_WOOD_MID)
		_rect(img, bx, 8, 1, 26, Palette.SHOP_WOOD_LIGHT)
		_rect(img, bx + 4, 8, 1, 26, Palette.SHOP_WOOD_DARK)
	Base._wainscot(img, x, 33, w, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.SHOP_FLOOR_LIGHT)
	for cx in windows:
		Base._window(img, cx - 9, 13, Palette.SHOP_WOOD_DARK)
		for cu: int in [cx - 13, cx + 8]:
			_rect(img, cu, 12, 5, 19, Palette.SHOP_RUG_DARK)
			_rect(img, cu + 1, 12, 2, 18, Palette.SHOP_RUG)
		_rect(img, cx - 15, 11, 30, 1, Palette.SHOP_WOOD_DEEP)
	# Cano do fogao ate' o teto.
	_rect(img, 116, 8, 7, 26, Palette.SHOP_PLUM)
	_rect(img, 117, 8, 5, 26, Palette.ROCK_SLATE_DEEP)
	_rect(img, 117, 8, 2, 26, Palette.ROCK_DARK)
	_rect(img, 115, 8, 9, 2, Palette.SHOP_PLUM)
	# Quadro com a fazenda, entre o fogao e a janela do meio.
	_rect(img, 127, 14, 16, 13, Palette.SHOP_PLUM)
	_rect(img, 128, 15, 14, 11, Palette.GOLD_SHADE)
	_rect(img, 129, 16, 12, 9, Palette.ELEM_WATER)
	_rect(img, 129, 21, 12, 4, Palette.LEAF_HIGHLIGHT)
	_rect(img, 131, 18, 5, 4, Palette.BERRY)
	_rect(img, 131, 20, 5, 3, Palette.HUD_PAPER_LIGHT)
	_rect(img, 138, 17, 2, 2, Palette.GOLD_LIGHT)
	# Relogio de parede.
	_rect(img, 180, 13, 11, 11, Palette.SHOP_PLUM)
	_rect(img, 181, 14, 9, 9, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, 182, 15, 7, 7, Palette.PETAL_WHITE)
	_rect(img, 185, 16, 1, 3, Palette.INK_DARK)
	_rect(img, 185, 18, 3, 1, Palette.INK_DARK)
	# Tapetes: o vermelho sob a mesa e um redondo na frente do fogao.
	Base._long_rug(img, 122, 84, 76, 44)
	Base._round_rug(img, 96, 134, 26, 14)
	# Capacho e degraus da saida.
	_rect(img, 147, 151, 26, 7, Palette.SHOP_WINE_DARK)
	_rect(img, 148, 152, 24, 5, Palette.SHOP_FLOOR_MID)
	_rect(img, 150, 153, 20, 1, Palette.SHOP_FLOOR_SUN)
	_rect(img, 150, 155, 20, 1, Palette.SHOP_FLOOR_SUN)
	_rect(img, ROOM_DOOR.position.x, 176, 32, 5, Palette.SHOP_FLOOR_DARK)
	_rect(img, ROOM_DOOR.position.x, 181, 32, 5, Palette.SHOP_WOOD_DARK)
	_rect(img, ROOM_DOOR.position.x, 186, 32, 6, Palette.SHOP_WOOD_DEEP)
	return img
