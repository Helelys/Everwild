extends RefCounted
## Arte dos interiores da venda (com a casa do Lauro) e da ferraria
## (2026-12-21): os fundos inteiros das salas (piso, paredes, luz do sol) e os
## moveis. So' cores da paleta. Gravado por tools/generate_town.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")

## Fundo da venda: a loja (esquerda) e a casa do Lauro (direita).
const SHOP_ROOM_SIZE := Vector2i(448, 192)
const SHOP_FLOOR := Rect2i(24, 60, 224, 108)
const HOME_FLOOR := Rect2i(262, 60, 162, 108)
## Porta da rua (recorte embaixo) e passagem entre a loja e a casa.
const SHOP_DOOR := Rect2i(128, 168, 32, 24)
const HOME_PASSAGE := Rect2i(248, 100, 14, 38)

const SMITHY_ROOM_SIZE := Vector2i(320, 192)
const SMITHY_FLOOR := Rect2i(56, 60, 208, 108)
const SMITHY_DOOR := Rect2i(144, 168, 32, 24)

const WALL_TOP := 16
const FORGE_SIZE := Vector2i(56, 64)
const FORGE_FRAMES := 4

## Desenha as salas de noite (2026-12-23): sem sol no piso e com o ceu escuro
## nas janelas. Sem uso desde as salas em pixel fino (art_src/scenery/town_rooms.mjs).
static var night := false


# ---------------------------------------------------------------- salas

static func shop_room() -> Image:
	var img := _image(SHOP_ROOM_SIZE)
	img.fill(Palette.INK_DARK)
	_frame(img, Rect2i(24, WALL_TOP, 400, 152), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	_frame(img, Rect2i(SHOP_DOOR.position.x, 160, SHOP_DOOR.size.x, 32), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	# Loja: sol entrando pelas vitrines da frente (faixas inclinadas).
	_floor(img, SHOP_FLOOR, [[40, 62, 60, 108], [186, 74, 40, 94]])
	_floor(img, SHOP_DOOR, [])
	_shop_wall(img, SHOP_FLOOR)
	# Soleira da porta, escurecendo para fora.
	_rect(img, SHOP_DOOR.position.x, 176, 32, 5, Palette.SHOP_FLOOR_DARK)
	_rect(img, SHOP_DOOR.position.x, 181, 32, 5, Palette.SHOP_WOOD_DARK)
	_rect(img, SHOP_DOOR.position.x, 186, 32, 6, Palette.SHOP_WOOD_DEEP)
	# Capacho.
	_rect(img, 130, 158, 28, 9, Palette.SHOP_WINE_DARK)
	_rect(img, 131, 159, 26, 7, Palette.SHOP_WINE)
	_rect(img, 133, 161, 22, 3, Palette.SHOP_ROSE)
	# Casa.
	_floor(img, HOME_FLOOR, [[284, 62, 44, 70]])
	_home_wall(img, HOME_FLOOR)
	# Parede entre a loja e a casa: o topo dela, a passagem e a face de cima.
	_rect(img, 248, WALL_TOP, 14, 152, Palette.SHOP_PLUM)
	_rect(img, 248, WALL_TOP, 1, 152, Palette.SHOP_WINE_DARK)
	_rect(img, 261, WALL_TOP, 1, 152, Palette.SHOP_WINE_DARK)
	_floor(img, Rect2i(248, 98, 14, 40), [])
	_rect(img, 248, 76, 14, 23, Palette.SHOP_WOOD_DEEP)
	_rect(img, 249, 77, 12, 21, Palette.ROCK_SAND_LIGHT)
	_rect(img, 249, 77, 12, 2, Palette.SHOP_ROSE)
	_rect(img, 249, 90, 12, 8, Palette.SHOP_WINE)
	_rect(img, 249, 90, 12, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 248, 98, 14, 2, Palette.SHOP_FLOOR_DARK)
	_rect(img, 248, 138, 14, 1, Palette.SHOP_WINE_DARK)
	_long_rug(img, 30, 92, 92, 44)
	_round_rug(img, 330, 132, 34, 17)
	_shop_decor(img)
	_home_decor(img)
	return img


static func smithy_room() -> Image:
	var img := _image(SMITHY_ROOM_SIZE)
	img.fill(Palette.INK_DARK)
	_frame(img, Rect2i(56, WALL_TOP, 208, 152), Palette.ROCK_OUTLINE, Palette.ROCK_SLATE_DEEP)
	_frame(img, Rect2i(SMITHY_DOOR.position.x, 160, 32, 32), Palette.ROCK_OUTLINE, Palette.ROCK_SLATE_DEEP)
	_stone_floor(img, SMITHY_FLOOR, Vector2(104, 84))
	_stone_floor(img, SMITHY_DOOR, Vector2(-400, 0))
	_rect(img, SMITHY_DOOR.position.x, 182, 32, 10, Palette.ROCK_OUTLINE)
	# Parede de blocos de pedra com vigas de madeira.
	var wall := Rect2i(56, WALL_TOP, 208, 44)
	_rect(img, wall.position.x, wall.position.y, wall.size.x, wall.size.y, Palette.ROCK_SLATE_DEEP)
	for row in 6:
		var y := wall.position.y + 5 + row * 7
		var x := wall.position.x - (row % 2) * 8
		var i := 0
		while x < wall.end.x:
			var w := 13 + ((i * 5 + row * 3) % 3) * 3
			var x0 := maxi(x + 1, wall.position.x)
			var x1 := mini(x + w, wall.end.x)
			if x1 > x0:
				var lit := (i * 7 + row * 5) % 4 == 0
				_rect(img, x0, y, x1 - x0, 6, Palette.ROCK_VIOLET_DARK if lit else Palette.ROCK_VIOLET_DEEP)
				_rect(img, x0, y, x1 - x0, 1, Palette.ROCK_WARM_MID if lit else Palette.ROCK_VIOLET_DARK)
			x += w
			i += 1
	_rect(img, 56, WALL_TOP, 208, 5, Palette.SHOP_WOOD_DEEP)
	_rect(img, 56, WALL_TOP, 208, 1, Palette.SHOP_WOOD_DARK)
	for x: int in [56, 158, 258]:
		_rect(img, x, WALL_TOP, 6, 44, Palette.SHOP_WOOD_DEEP)
		_rect(img, x + 1, WALL_TOP, 2, 44, Palette.SHOP_WOOD_DARK)
	_rect(img, 56, 58, 208, 2, Palette.ROCK_OUTLINE)
	_rect(img, 56, 60, 208, 3, Palette.ROCK_SLATE_DEEP)
	_tool_board(img, 172, 24)
	_window(img, 134, 24, Palette.SHOP_WOOD_DARK)
	return img


## Moldura da sala: a espessura da parede vista de cima.
static func _frame(img: Image, inner: Rect2i, body: Color, line: Color) -> void:
	var full := Rect2i(Vector2i.ZERO, img.get_size())
	img.fill_rect(inner.grow(5).intersection(full), line)
	img.fill_rect(inner.grow(4).intersection(full), body)
	img.fill_rect(inner.grow(1).intersection(full), line)


## Piso de tabuas largas. `sun`: faixas de luz [x, y, largura, altura].
static func _floor(img: Image, area: Rect2i, sun: Array) -> void:
	var tones: Array[Color] = [Palette.SHOP_WOOD_MID, Palette.SHOP_FLOOR_DARK, Palette.SHOP_FLOOR_MID,
		Palette.SHOP_FLOOR_LIGHT, Palette.SHOP_FLOOR_SUN]
	for y in range(area.position.y, area.end.y):
		var board := y / 6
		var in_board := y % 6
		for x in range(area.position.x, area.end.x):
			var shifted := x + (board * 37) % 64
			var plank := shifted / 34
			var level := 2
			if (plank * 5 + board * 3) % 7 == 0:
				level = 1
			if in_board == 5:
				level = 1 if (shifted / 9) % 3 != 0 else 0
			elif shifted % 34 == 0:
				level = 0
			for band: Array in ([] if night else sun):
				if y < int(band[1]) or y >= int(band[1]) + int(band[3]):
					continue
				var in_band := x + (y - int(band[1])) / 5 - int(band[0])
				if in_band >= 0 and in_band < int(band[2]) and absi(in_band - int(band[2]) / 2) > 1:
					level += 1
			img.set_pixel(x, y, tones[level])
	# Sombra junto a parede do fundo.
	if area.size.y > 40:
		_rect(img, area.position.x, area.position.y, area.size.x, 3, Palette.SHOP_FLOOR_DARK)


## Parede da loja: sanca, reboco claro com tijolos aparentes e lambril vinho.
static func _shop_wall(img: Image, floor_area: Rect2i) -> void:
	var x := floor_area.position.x
	var w := floor_area.size.x
	_rect(img, x, 16, w, 44, Palette.ROCK_SAND_LIGHT)
	_rect(img, x, 16, w, 3, Palette.SHOP_WINE)
	_rect(img, x, 19, w, 2, Palette.SHOP_ROSE)
	_rect(img, x, 21, w, 1, Palette.ELEM_NORMAL)
	for at: Vector2i in [Vector2i(30, 38), Vector2i(98, 26), Vector2i(166, 34), Vector2i(212, 27)]:
		for b: Vector2i in [Vector2i(0, 0), Vector2i(6, 0), Vector2i(-3, 3), Vector2i(3, 3)]:
			_rect(img, at.x + b.x, at.y + b.y, 5, 2, Palette.SHOP_ROSE)
	_wainscot(img, x, 45, w, Palette.SHOP_WINE, Palette.SHOP_WINE_DARK, Palette.SHOP_WOOD_LIGHT)


## Parede da casa: papel de parede listrado e lambril de madeira.
static func _home_wall(img: Image, floor_area: Rect2i) -> void:
	var x := floor_area.position.x
	var w := floor_area.size.x
	_rect(img, x, 16, w, 44, Palette.ELEM_NORMAL)
	for sx in range(x + 3, x + w, 8):
		_rect(img, sx, 16, 3, 32, Palette.HUD_PAPER)
	for sx in range(x + 8, x + w, 16):
		for sy: int in [26, 38]:
			_rect(img, sx, sy, 2, 2, Palette.SHOP_ROSE)
			_rect(img, sx, sy + 2, 1, 2, Palette.LEAF_MID)
	_rect(img, x, 16, w, 3, Palette.SHOP_WOOD_MID)
	_rect(img, x, 19, w, 1, Palette.SHOP_WOOD_DARK)
	_wainscot(img, x, 45, w, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.SHOP_FLOOR_LIGHT)


static func _wainscot(img: Image, x: int, y: int, w: int, base: Color, seam: Color, rail: Color) -> void:
	_rect(img, x, y, w, 15, base)
	for sx in range(x + 3, x + w, 5):
		_rect(img, sx, y + 3, 1, 10, seam)
	_rect(img, x, y, w, 1, Palette.SHOP_PLUM)
	_rect(img, x, y + 1, w, 2, rail)
	_rect(img, x, y + 13, w, 2, seam)


static func _long_rug(img: Image, x: int, y: int, w: int, h: int) -> void:
	_rect(img, x, y, w, h, Palette.SHOP_RUG_DARK)
	_rect(img, x + 2, y + 2, w - 4, h - 4, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, x + 3, y + 3, w - 6, h - 6, Palette.SHOP_RUG)
	_rect(img, x + 6, y + 6, w - 12, h - 12, Palette.SHOP_RUG_DARK)
	_rect(img, x + 7, y + 7, w - 14, h - 14, Palette.SHOP_RUG)
	for cx in range(x + 16, x + w - 8, 20):
		for i in 9:
			var half := i if i <= 4 else 8 - i
			for side: int in [-1, 1]:
				_rect(img, cx + side * half * 2, y + h / 2 - 4 + i, 2, 1, Palette.SHOP_FLOOR_LIGHT)
		_rect(img, cx, y + h / 2 - 1, 2, 3, Palette.SHOP_RUG_DARK)
	for fy in range(y + 1, y + h - 1, 3):
		_rect(img, x - 2, fy, 2, 1, Palette.PETAL_WHITE)
		_rect(img, x + w, fy, 2, 1, Palette.PETAL_WHITE)


static func _round_rug(img: Image, cx: int, cy: int, rx: int, ry: int) -> void:
	var rings: Array = [[0, Palette.BLUEBELL_DARK], [2, Palette.HUD_PAPER], [4, Palette.BLUEBELL_MID],
		[10, Palette.HUD_PAPER], [11, Palette.BLUEBELL_DARK]]
	for ring: Array in rings:
		_ellipse(img, cx, cy, rx - int(ring[0]), ry - int(ring[0]) * ry / rx, ring[1])


static func _shop_decor(img: Image) -> void:
	# Quadro da fazenda e certificado, sobre o balcao.
	_rect(img, 50, 23, 22, 18, Palette.SHOP_PLUM)
	_rect(img, 51, 24, 20, 16, Palette.SHOP_WINE)
	_rect(img, 53, 26, 16, 12, Palette.ELEM_WATER)
	_rect(img, 55, 28, 5, 2, Palette.PETAL_WHITE)
	_rect(img, 53, 33, 16, 5, Palette.LEAF_HIGHLIGHT)
	_rect(img, 53, 35, 16, 3, Palette.GOLD_LIGHT)
	_rect(img, 63, 28, 5, 6, Palette.LEAF_MID)
	_rect(img, 65, 33, 1, 3, Palette.WOOD_SHADE)
	_rect(img, 78, 28, 14, 10, Palette.SHOP_WOOD_DARK)
	_rect(img, 79, 29, 12, 8, Palette.HUD_PAPER)
	_rect(img, 81, 31, 7, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 81, 33, 5, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 88, 34, 2, 2, Palette.BERRY)
	# Bilhetes pendurados e varal de alhos.
	for at: Vector2i in [Vector2i(126, 25), Vector2i(218, 24)]:
		_rect(img, at.x, at.y, 6, 9, Palette.SHOP_PLUM)
		_rect(img, at.x + 1, at.y + 1, 4, 7, Palette.HUD_PAPER_LIGHT)
		_rect(img, at.x + 2, at.y + 3, 2, 1, Palette.SHOP_WOOD_MID)
		_rect(img, at.x + 2, at.y + 5, 2, 1, Palette.SHOP_WOOD_MID)
	for i in 4:
		var gx := 148 + i * 5
		_rect(img, gx, 24, 1, 3 + i % 2, Palette.SHOP_WOOD_DARK)
		_rect(img, gx - 1, 27 + i % 2, 3, 3, Palette.PETAL_WHITE)
		_rect(img, gx + 1, 28 + i % 2, 1, 2, Palette.MUSHROOM_STEM_SHADE)


static func _home_decor(img: Image) -> void:
	_window(img, 304, 23, Palette.SHOP_WOOD_DARK)
	# Cortinas.
	for cx: int in [300, 321]:
		_rect(img, cx, 22, 5, 19, Palette.SHOP_RUG_DARK)
		_rect(img, cx + 1, 22, 2, 18, Palette.SHOP_RUG)
	_rect(img, 298, 21, 30, 1, Palette.SHOP_WOOD_DEEP)
	# Retrato da familia, sobre a cama.
	_rect(img, 400, 24, 13, 14, Palette.SHOP_PLUM)
	_rect(img, 401, 25, 11, 12, Palette.GOLD_SHADE)
	_rect(img, 402, 26, 9, 10, Palette.BLUEBELL_LIGHT)
	for f: Array in [[403, Palette.ROCK_LIGHT, Palette.LEAF_MID], [407, Palette.C_HAIR, Palette.BERRY]]:
		_rect(img, f[0], 28, 3, 2, f[1])
		_rect(img, f[0], 30, 3, 2, Palette.C_SKIN)
		_rect(img, f[0], 32, 3, 4, f[2])


static func _window(img: Image, x: int, y: int, wood: Color) -> void:
	_rect(img, x, y, 18, 17, Palette.SHOP_PLUM)
	_rect(img, x + 1, y + 1, 16, 15, wood)
	if night:
		_night_view(img, Rect2i(x + 2, y + 2, 14, 12))
	else:
		_rect(img, x + 2, y + 2, 14, 12, Palette.ELEM_WATER)
		_rect(img, x + 2, y + 2, 5, 4, Palette.PETAL_WHITE)
		_rect(img, x + 2, y + 10, 14, 4, Palette.LEAF_HIGHLIGHT)
	_rect(img, x + 8, y + 2, 2, 12, wood)
	_rect(img, x + 2, y + 7, 14, 1, wood)


## Vista de uma janela de noite: ceu escuro, lua minguante, estrelas e o mato.
static func _night_view(img: Image, r: Rect2i) -> void:
	_rect(img, r.position.x, r.position.y, r.size.x, r.size.y, Palette.TITLE_SKY_HIGH)
	_rect(img, r.position.x, r.end.y - 5, r.size.x, 2, Palette.TITLE_SKY_MID)
	_rect(img, r.position.x, r.end.y - 3, r.size.x, 3, Palette.PINE_DEEP)
	_rect(img, r.position.x + 1, r.position.y + 1, 3, 3, Palette.TITLE_SNOW)
	_rect(img, r.position.x + 2, r.position.y + 1, 2, 2, Palette.TITLE_SKY_HIGH)
	_rect(img, r.end.x - 2, r.position.y + 1, 1, 1, Palette.PETAL_WHITE)
	_rect(img, r.end.x - 5, r.position.y + 3, 1, 1, Palette.BLUEBELL_LIGHT)


# ---------------------------------------------------------------- moveis da venda

## Balcao com a caixa registradora e o livro de contas aberto.
static func shop_counter() -> Image:
	var img := _image(Vector2i(46, 32))
	_rect(img, 31, 4, 14, 8, Palette.SHOP_WOOD_DARK)
	_rect(img, 32, 5, 12, 6, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 12, 44, 8, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 12, 44, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 18, 44, 2, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 2, 20, 42, 11, Palette.SHOP_WOOD_DARK)
	_rect(img, 2, 20, 42, 1, Palette.SHOP_WOOD_DEEP)
	for x in range(4, 40, 10):
		_rect(img, x, 22, 8, 7, Palette.SHOP_WOOD_DEEP)
		_rect(img, x + 1, 23, 6, 5, Palette.SHOP_WOOD_MID)
	_rect(img, 2, 30, 42, 1, Palette.SHOP_WOOD_DEEP)
	# Caixa registradora.
	_rect(img, 5, 5, 13, 10, Palette.ROCK_SLATE_DEEP)
	_rect(img, 6, 6, 11, 3, Palette.ROCK_LIGHT)
	_rect(img, 7, 3, 7, 3, Palette.ROCK_DARK)
	_rect(img, 8, 3, 5, 1, Palette.GOLD_LIGHT)
	for kx: int in [7, 10, 13]:
		_rect(img, kx, 10, 2, 1, Palette.PETAL_WHITE)
		_rect(img, kx, 12, 2, 1, Palette.GOLD)
	_rect(img, 18, 9, 2, 2, Palette.GOLD_SHADE)
	# Livro e tinteiro.
	_rect(img, 32, 3, 11, 7, Palette.BERRY)
	_rect(img, 33, 2, 9, 7, Palette.HUD_PAPER_LIGHT)
	_rect(img, 37, 2, 1, 7, Palette.MUSHROOM_STEM_SHADE)
	for ly: int in [4, 6]:
		_rect(img, 34, ly, 2, 1, Palette.ROCK_VIOLET_DARK)
		_rect(img, 39, ly, 2, 1, Palette.ROCK_VIOLET_DARK)
	_rect(img, 25, 13, 3, 3, Palette.BLUEBELL_DARK)
	_rect(img, 27, 9, 1, 4, Palette.PETAL_WHITE)
	_outline(img)
	return img


## Bancada de feira com dois caixotes: `left` e `right` sao os produtos (ver
## _produce). Saia listrada vinho com friso claro.
static func stall(left: String, right: String) -> Image:
	var img := _image(Vector2i(30, 34))
	_rect(img, 1, 6, 28, 15, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 6, 28, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [3, 16]:
		_rect(img, x, 8, 11, 9, Palette.SHOP_WOOD_DEEP)
	_rect(img, 2, 17, 26, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 2, 17, 26, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 14, 6, 2, 14, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 21, 28, 3, Palette.HUD_PAPER)
	_rect(img, 1, 23, 28, 1, Palette.SHOP_ROSE)
	_rect(img, 2, 24, 26, 8, Palette.SHOP_WINE_DARK)
	for x in range(3, 28, 4):
		_rect(img, x, 24, 2, 7, Palette.SHOP_WINE)
	_rect(img, 1, 31, 28, 2, Palette.SHOP_ROSE)
	_produce(img, left, 8, 11)
	_produce(img, right, 21, 11)
	_outline(img)
	return img


static func _produce(img: Image, kind: String, cx: int, cy: int) -> void:
	match kind:
		"bread":
			for row in 3:
				for k in 2:
					var x := cx - 5 + k * 5
					var y := cy - 5 + row * 4
					_rect(img, x, y, 5, 4, Palette.DIRT_DARK)
					_rect(img, x, y, 4, 3, Palette.CARROT_LIGHT)
					_rect(img, x + 1, y, 2, 1, Palette.SEED)
		"cabbage":
			_disc(img, cx, cy, 5, Palette.LEAF_MID)
			_disc(img, cx, cy - 1, 4, Palette.LEAF_HIGHLIGHT)
			_rect(img, cx, cy - 4, 1, 7, Palette.SEED)
			_rect(img, cx - 3, cy - 2, 2, 1, Palette.SEED)
			_rect(img, cx + 2, cy, 2, 1, Palette.SEED)
			_rect(img, cx - 5, cy + 2, 2, 2, Palette.LEAF_DARK)
			_rect(img, cx + 3, cy + 3, 2, 1, Palette.LEAF_DARK)
		"tomato":
			for p: Vector2i in [Vector2i(-2, 2), Vector2i(3, 2), Vector2i(0, -2)]:
				_disc(img, cx + p.x, cy + p.y, 3, Palette.BERRY)
				_rect(img, cx + p.x - 2, cy + p.y - 1, 1, 2, Palette.RUBY_LIGHT)
				_rect(img, cx + p.x - 1, cy + p.y - 3, 3, 1, Palette.LEAF_LIGHT)
		"grapes":
			for p: Vector2i in [Vector2i(-3, -2), Vector2i(0, -2), Vector2i(3, -2), Vector2i(-2, 1), Vector2i(1, 1), Vector2i(0, 4)]:
				_disc(img, cx + p.x, cy + p.y, 1, Palette.ORE_VIOLET_MID)
				_rect(img, cx + p.x + 1, cy + p.y + 1, 1, 1, Palette.ORE_VIOLET_DARK)
				_rect(img, cx + p.x - 1, cy + p.y - 1, 1, 1, Palette.BLUEBELL_LIGHT)
			_rect(img, cx, cy - 6, 1, 3, Palette.WOOD_SHADE)
			_rect(img, cx + 1, cy - 6, 4, 2, Palette.LEAF_LIGHT)
		"onion":
			for p: Vector2i in [Vector2i(-2, 2), Vector2i(3, 2), Vector2i(0, -2)]:
				_disc(img, cx + p.x, cy + p.y, 3, Palette.GOLD_AMBER)
				_rect(img, cx + p.x, cy + p.y - 2, 1, 5, Palette.CARROT_DARK)
				_rect(img, cx + p.x - 2, cy + p.y - 1, 1, 2, Palette.SEED)
				_rect(img, cx + p.x, cy + p.y - 4, 1, 2, Palette.SEED_DARK)
		"leek":
			for k in 3:
				var x := cx - 4 + k * 3
				_rect(img, x, cy - 1, 2, 6, Palette.PETAL_WHITE)
				_rect(img, x + 1, cy, 1, 5, Palette.SEED)
				_rect(img, x, cy - 5, 2, 4, Palette.LEAF_LIGHT)
				_rect(img, x + (k % 2) * 2 - 1, cy - 7, 2, 4, Palette.LEAF_MID)
		"carrot":
			for k in 3:
				var x := cx - 4 + k * 3
				_rect(img, x, cy - 2, 3, 4, Palette.CARROT_ORANGE)
				_rect(img, x, cy + 2, 2, 3, Palette.CARROT_ORANGE)
				_rect(img, x, cy - 2, 1, 4, Palette.CARROT_LIGHT)
				_rect(img, x + 2, cy, 1, 2, Palette.CARROT_DARK)
				_rect(img, x, cy - 6, 2, 4, Palette.LEAF_LIGHT)
				_rect(img, x + 1, cy - 5, 2, 3, Palette.LEAF_MID)


## Estante alta: garrafas em cima, tigelas, potes e sacos nas prateleiras.
static func tall_shelf() -> Image:
	var img := _image(Vector2i(28, 46))
	_rect(img, 1, 10, 26, 35, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 10, 26, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 10, 26, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 14, 22, 29, Palette.SHOP_WOOD_DEEP)
	for y: int in [22, 32, 42]:
		_rect(img, 3, y, 22, 2, Palette.SHOP_WOOD_MID)
		_rect(img, 3, y, 22, 1, Palette.SHOP_WOOD_LIGHT)
	for b: Array in [[4, Palette.ORE_VIOLET_MID], [10, Palette.ELEM_WATER], [18, Palette.LEAF_HIGHLIGHT]]:
		_bottle(img, b[0], 10, b[1])
	_bowl(img, 4, 22, Palette.CARROT_ORANGE)
	_jar(img, 13, 22, Palette.SHOP_RUG)
	_jar(img, 19, 22, Palette.GOLD_LIGHT)
	_bowl(img, 4, 32, Palette.BERRY)
	_rect(img, 13, 27, 11, 5, Palette.SEED)
	_rect(img, 13, 31, 11, 1, Palette.SEED_DARK)
	_bowl(img, 4, 42, Palette.PETAL_WHITE)
	_bowl(img, 14, 42, Palette.PETAL_WHITE)
	_outline(img)
	return img


## Estante baixa do meio da loja.
static func low_shelf() -> Image:
	var img := _image(Vector2i(28, 36))
	_rect(img, 1, 9, 26, 26, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 9, 26, 4, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 9, 26, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 14, 22, 19, Palette.SHOP_WOOD_DEEP)
	for y: int in [22, 32]:
		_rect(img, 3, y, 22, 2, Palette.SHOP_WOOD_MID)
		_rect(img, 3, y, 22, 1, Palette.SHOP_WOOD_LIGHT)
	_bottle(img, 4, 11, Palette.ELEM_WATER)
	_rect(img, 12, 4, 14, 7, Palette.SHOP_WOOD_MID)
	for k in 3:
		_rect(img, 13 + k * 4, 2, 4, 6, Palette.CARROT_LIGHT)
		_rect(img, 13 + k * 4, 2, 3, 1, Palette.SEED)
		_rect(img, 16 + k * 4, 3, 1, 5, Palette.DIRT_DARK)
	_jar(img, 5, 22, Palette.BERRY)
	_bowl(img, 14, 22, Palette.PETAL_WHITE)
	_jar(img, 5, 32, Palette.GOLD_LIGHT)
	_jar(img, 12, 32, Palette.GOLD_LIGHT)
	_jar(img, 19, 32, Palette.CARROT_ORANGE)
	_outline(img)
	return img


## Prateleira aberta com queijos, garrafoes e conservas (canto da entrada).
static func jar_rack() -> Image:
	var img := _image(Vector2i(38, 46))
	for y: int in [16, 30, 42]:
		_rect(img, 1, y, 36, 3, Palette.SHOP_WOOD_MID)
		_rect(img, 1, y, 36, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 19, 32, 11, Palette.SHOP_WOOD_DEEP)
	_rect(img, 3, 33, 32, 9, Palette.SHOP_WOOD_DEEP)
	for x: int in [2, 33]:
		_rect(img, x, 17, 3, 28, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 17, 1, 28, Palette.SHOP_WOOD_MID)
	for p: Vector2i in [Vector2i(3, 11), Vector2i(10, 11), Vector2i(7, 6)]:
		_rect(img, p.x, p.y, 7, 5, Palette.GOLD_LIGHT)
		_rect(img, p.x, p.y + 3, 7, 2, Palette.GOLD_AMBER)
		_rect(img, p.x, p.y, 7, 1, Palette.SEED)
	_bottle(img, 21, 17, Palette.ELEM_WATER)
	_bottle(img, 28, 17, Palette.ELEM_WATER)
	for k in 4:
		_big_jar(img, 6 + k * 7, 30, Palette.LEAF_HIGHLIGHT)
	_big_jar(img, 6, 42, Palette.BERRY)
	_big_jar(img, 13, 42, Palette.CARROT_ORANGE)
	_big_jar(img, 20, 42, Palette.GOLD_LIGHT)
	_big_jar(img, 27, 42, Palette.GOLD_LIGHT)
	_outline(img)
	return img


## Cesto de paes.
static func bread_basket() -> Image:
	var img := _image(Vector2i(20, 18))
	for k in 4:
		_rect(img, 2 + k * 4, 2 + (k % 2), 4, 10, Palette.CARROT_LIGHT)
		_rect(img, 2 + k * 4, 2 + (k % 2), 3, 2, Palette.SEED)
		_rect(img, 5 + k * 4, 3, 1, 9, Palette.DIRT_DARK)
	_rect(img, 1, 9, 18, 8, Palette.SHOP_WOOD_MID)
	for y: int in [10, 13]:
		for x in range(2, 16, 4):
			_rect(img, x + (y % 2) * 2, y, 2, 2, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 9, 18, 1, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, 1, 16, 18, 1, Palette.SHOP_WOOD_DARK)
	_outline(img)
	return img


## Caixote baixo de madeira: "bottles", "flowers" ou "seeds" (saquinhos).
static func crate(kind: String) -> Image:
	var img := _image(Vector2i(26, 24))
	match kind:
		"bottles":
			_bottle(img, 3, 16, Palette.ELEM_WATER)
			_bottle(img, 10, 17, Palette.FLOWER_PINK)
			_bottle(img, 17, 15, Palette.TITLE_AURORA)
		"flowers":
			for x in range(3, 23, 3):
				_rect(img, x, 8 + (x % 2) * 2, 2, 9, Palette.LEAF_MID)
				_rect(img, x + 1, 9, 1, 6, Palette.LEAF_HIGHLIGHT)
			for f: Array in [[5, 6, Palette.ELEM_WATER, Palette.GOLD_LIGHT], [12, 8, Palette.FLOWER_YELLOW, Palette.WOOD_SHADE],
					[19, 5, Palette.FLOWER_PINK, Palette.GOLD_LIGHT], [8, 12, Palette.PETAL_WHITE, Palette.GOLD],
					[17, 11, Palette.BLUEBELL_LIGHT, Palette.GOLD_LIGHT]]:
				_rect(img, int(f[0]) - 2, f[1], 5, 1, f[2])
				_rect(img, f[0], int(f[1]) - 2, 1, 5, f[2])
				_rect(img, int(f[0]) - 1, int(f[1]) - 1, 3, 3, f[2])
				_rect(img, f[0], f[1], 1, 1, f[3])
		"seeds":
			for k in 3:
				var y := 5 + (k % 2) * 2
				_rect(img, 3 + k * 7, y, 6, 11, Palette.SEED)
				_rect(img, 3 + k * 7, y, 6, 2, Palette.SEED_DARK)
				_rect(img, 5 + k * 7, y + 4, 2, 4, Palette.CARROT_ORANGE)
				_rect(img, 5 + k * 7, y + 3, 2, 1, Palette.LEAF_MID)
	_rect(img, 1, 14, 24, 9, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 14, 24, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 15, 20, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 3, 19, 20, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 11, 2, 12, Palette.SHOP_WOOD_MID)
	_rect(img, 23, 11, 2, 12, Palette.SHOP_WOOD_MID)
	_outline(img)
	return img


## Barris empilhados, no canto da loja.
static func barrels() -> Image:
	var img := _image(Vector2i(16, 40))
	for k in 2:
		var y := 21 - k * 17
		_rect(img, 1, y + 1, 14, 16, Palette.SHOP_WOOD_MID)
		for x: int in [4, 8, 12]:
			_rect(img, x, y + 3, 1, 14, Palette.SHOP_WOOD_DARK)
		_rect(img, 1, y + 1, 14, 4, Palette.SHOP_WOOD_LIGHT)
		_rect(img, 3, y + 2, 10, 2, Palette.SHOP_WOOD_DEEP)
		for hy: int in [7, 13]:
			_rect(img, 1, y + hy, 14, 1, Palette.ROCK_DARK)
	_outline(img)
	return img


static func _bottle(img: Image, x: int, base: int, liquid: Color) -> void:
	_rect(img, x + 1, base - 9, 3, 2, Palette.SHOP_WOOD_LIGHT)
	_rect(img, x + 1, base - 7, 3, 2, Palette.WET_GLINT)
	_rect(img, x, base - 5, 5, 5, liquid)
	_rect(img, x, base - 5, 1, 4, Palette.PETAL_WHITE)
	_rect(img, x + 1, base - 3, 3, 1, Palette.HUD_PAPER)


static func _jar(img: Image, x: int, base: int, fill: Color) -> void:
	_rect(img, x, base - 6, 5, 6, fill)
	_rect(img, x, base - 7, 5, 2, Palette.HUD_PAPER)
	_rect(img, x, base - 4, 1, 3, Palette.PETAL_WHITE)


static func _big_jar(img: Image, x: int, base: int, fill: Color) -> void:
	_rect(img, x, base - 8, 6, 8, fill)
	_rect(img, x, base - 9, 6, 2, Palette.ROCK_LIGHT)
	_rect(img, x + 1, base - 5, 4, 2, Palette.HUD_PAPER_LIGHT)
	_rect(img, x + 5, base - 7, 1, 7, Palette.SHOP_WOOD_DARK)


static func _bowl(img: Image, x: int, base: int, color: Color) -> void:
	_rect(img, x, base - 4, 8, 2, color)
	_rect(img, x + 1, base - 2, 6, 2, color)
	_rect(img, x + 1, base - 4, 6, 1, Palette.SHOP_WOOD_DEEP)
	_rect(img, x + 2, base - 1, 4, 1, Palette.MUSHROOM_STEM_SHADE)


# ---------------------------------------------------------------- casa do Lauro

## Cama de casal com colcha de retalhos.
static func home_bed() -> Image:
	var img := _image(Vector2i(32, 44))
	_rect(img, 1, 1, 30, 10, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 1, 30, 2, Palette.SHOP_WOOD_LIGHT)
	for x in range(5, 29, 6):
		_rect(img, x, 4, 3, 6, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 10, 30, 32, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 9, 26, 9, Palette.PETAL_WHITE)
	for x: int in [4, 17]:
		_rect(img, x, 9, 11, 6, Palette.HUD_PAPER_LIGHT)
		_rect(img, x, 14, 11, 1, Palette.MUSHROOM_STEM_SHADE)
	var patches: Array[Color] = [Palette.BLUEBELL_MID, Palette.HUD_PAPER, Palette.SHOP_RUG, Palette.LEAF_LIGHT, Palette.GOLD_LIGHT]
	for row in 4:
		for col in 5:
			_rect(img, 2 + col * 6, 18 + row * 5, 6 if col < 4 else 4, 5, patches[(col * 2 + row * 3) % 5])
	_rect(img, 2, 17, 28, 2, Palette.PETAL_WHITE)
	_rect(img, 2, 37, 28, 1, Palette.SHOP_WINE_DARK)
	_rect(img, 1, 38, 30, 5, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 38, 30, 1, Palette.SHOP_WOOD_LIGHT)
	_outline(img)
	return img


## Fogao a lenha com chaleira.
static func home_stove() -> Image:
	var img := _image(Vector2i(30, 48))
	_rect(img, 20, 0, 5, 22, Palette.ROCK_SLATE_DEEP)
	_rect(img, 20, 0, 2, 22, Palette.ROCK_DARK)
	_rect(img, 1, 22, 28, 25, Palette.ROCK_SLATE_DEEP)
	_rect(img, 1, 21, 28, 4, Palette.ROCK_DARK)
	_rect(img, 1, 21, 28, 1, Palette.ROCK_LIGHT)
	_rect(img, 4, 29, 13, 11, Palette.ROCK_OUTLINE)
	_rect(img, 5, 30, 11, 9, Palette.BERRY)
	_rect(img, 6, 33, 9, 6, Palette.CARROT_ORANGE)
	_rect(img, 8, 35, 5, 4, Palette.GOLD_LIGHT)
	_rect(img, 9, 30, 1, 9, Palette.ROCK_OUTLINE)
	_rect(img, 20, 29, 7, 6, Palette.ROCK_DARK)
	_rect(img, 22, 31, 3, 1, Palette.GOLD)
	_rect(img, 1, 44, 28, 3, Palette.ROCK_OUTLINE)
	_rect(img, 5, 15, 9, 6, Palette.BERRY)
	_rect(img, 5, 15, 9, 1, Palette.RUBY_LIGHT)
	_rect(img, 8, 13, 3, 2, Palette.GOLD_SHADE)
	_rect(img, 14, 16, 2, 2, Palette.BERRY)
	_outline(img)
	return img


## Guarda-roupa.
static func home_wardrobe() -> Image:
	var img := _image(Vector2i(28, 46))
	_rect(img, 1, 3, 26, 40, Palette.SHOP_WOOD_MID)
	_rect(img, 0, 1, 28, 3, Palette.SHOP_WOOD_LIGHT)
	for x: int in [3, 15]:
		_rect(img, x, 7, 10, 25, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 1, 8, 8, 23, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 2, 9, 6, 21, Palette.SHOP_WOOD_MID)
	_rect(img, 11, 19, 1, 3, Palette.GOLD_LIGHT)
	_rect(img, 16, 19, 1, 3, Palette.GOLD_LIGHT)
	_rect(img, 3, 35, 22, 6, Palette.SHOP_WOOD_DARK)
	_rect(img, 4, 36, 20, 4, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 13, 37, 2, 2, Palette.GOLD)
	for x: int in [2, 23]:
		_rect(img, x, 43, 3, 3, Palette.SHOP_WOOD_DEEP)
	_outline(img)
	return img


## Mesa redonda posta para o cafe, com duas cadeiras.
static func home_table() -> Image:
	var img := _image(Vector2i(46, 32))
	for x: int in [1, 36]:
		_rect(img, x, 4, 9, 11, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 1, 5, 7, 8, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x, 15, 9, 4, Palette.SHOP_RUG)
		_rect(img, x, 19, 2, 7, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 7, 19, 2, 7, Palette.SHOP_WOOD_DARK)
	_rect(img, 21, 20, 5, 9, Palette.SHOP_WOOD_DARK)
	_rect(img, 17, 28, 13, 3, Palette.SHOP_WOOD_DEEP)
	_ellipse(img, 23, 15, 14, 8, Palette.SHOP_WOOD_DARK)
	_ellipse(img, 23, 13, 14, 8, Palette.PETAL_WHITE)
	_ellipse(img, 23, 12, 12, 6, Palette.HUD_PAPER_LIGHT)
	for x in range(11, 36, 4):
		_rect(img, x, 17 if absi(x - 23) > 6 else 20, 2, 2, Palette.SHOP_ROSE)
	_rect(img, 20, 6, 6, 5, Palette.BLUEBELL_MID)
	_rect(img, 26, 7, 2, 2, Palette.BLUEBELL_MID)
	_rect(img, 21, 5, 4, 1, Palette.BLUEBELL_LIGHT)
	for x: int in [14, 30]:
		_rect(img, x, 12, 3, 3, Palette.PETAL_WHITE)
		_rect(img, x, 12, 3, 1, Palette.WOOD_SHADE)
		_rect(img, x, 15, 3, 1, Palette.ROCK_LIGHT)
	_rect(img, 20, 14, 7, 2, Palette.CARROT_LIGHT)
	_rect(img, 21, 14, 2, 1, Palette.SEED)
	_outline(img)
	return img


## Poltrona de leitura com almofada.
static func home_armchair() -> Image:
	var img := _image(Vector2i(24, 28))
	_rect(img, 3, 1, 18, 15, Palette.BLUEBELL_DARK)
	_rect(img, 4, 2, 16, 12, Palette.BLUEBELL_MID)
	_rect(img, 5, 2, 14, 1, Palette.BLUEBELL_LIGHT)
	_rect(img, 5, 14, 14, 6, Palette.BLUEBELL_LIGHT)
	_rect(img, 5, 19, 14, 5, Palette.BLUEBELL_DARK)
	for x: int in [1, 19]:
		_rect(img, x, 10, 4, 14, Palette.BLUEBELL_MID)
		_rect(img, x, 10, 4, 2, Palette.BLUEBELL_LIGHT)
	_rect(img, 8, 8, 8, 7, Palette.GOLD_LIGHT)
	_rect(img, 8, 14, 8, 1, Palette.GOLD_SHADE)
	for x: int in [3, 19]:
		_rect(img, x, 24, 2, 3, Palette.SHOP_WOOD_DEEP)
	_outline(img)
	return img


## Estante de livros com vaso e relogio em cima.
static func home_bookcase() -> Image:
	var img := _image(Vector2i(28, 44))
	_rect(img, 1, 12, 26, 31, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 12, 26, 2, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 15, 22, 26, Palette.SHOP_WOOD_DEEP)
	var covers: Array[Color] = [Palette.BERRY, Palette.C_OVERALL, Palette.LEAF_MID, Palette.GOLD_SHADE,
		Palette.ROCK_VIOLET_MID, Palette.HUD_PAPER]
	for row in 3:
		var base := 23 + row * 9
		_rect(img, 3, base, 22, 1, Palette.SHOP_WOOD_LIGHT)
		for k in 7:
			if (k + row * 2) % 6 == 5:
				continue
			var h := 6 + (k * 5 + row) % 2
			_rect(img, 4 + k * 3, base - h, 2, h, covers[(k * 2 + row) % 6])
			_rect(img, 4 + k * 3, base - h + 2, 2, 1, Palette.GOLD_LIGHT)
	_rect(img, 5, 7, 7, 5, Palette.CARROT_ORANGE)
	_rect(img, 5, 7, 7, 1, Palette.CARROT_LIGHT)
	for leaf: Rect2i in [Rect2i(4, 2, 3, 5), Rect2i(7, 1, 3, 6), Rect2i(10, 3, 3, 4)]:
		img.fill_rect(leaf, Palette.LEAF_MID)
		_rect(img, leaf.position.x, leaf.position.y, 1, leaf.size.y, Palette.LEAF_HIGHLIGHT)
	_disc(img, 20, 8, 3, Palette.GOLD_SHADE)
	_disc(img, 20, 8, 2, Palette.HUD_PAPER_LIGHT)
	_rect(img, 20, 6, 1, 3, Palette.INK_DARK)
	_outline(img)
	return img


# ---------------------------------------------------------------- ferraria

## Quadro de ferramentas pendurado na parede.
static func _tool_board(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 76, 24, Palette.INK_DARK)
	_rect(img, x + 1, y + 1, 74, 22, Palette.SHOP_WOOD_DARK)
	_rect(img, x + 1, y + 1, 74, 1, Palette.SHOP_WOOD_MID)
	_rect(img, x + 1, y + 12, 74, 1, Palette.SHOP_WOOD_DEEP)
	# Machado, picareta, martelo, tenaz e espada.
	for k in 5:
		var tx := x + 9 + k * 14
		_rect(img, tx, y + 4, 2, 17, Palette.ROCK_LIGHT if k >= 3 else Palette.SHOP_WOOD_LIGHT)
		match k:
			0:
				_rect(img, tx - 4, y + 4, 5, 6, Palette.ROCK_LIGHT)
				_rect(img, tx - 5, y + 5, 1, 5, Palette.PETAL_WHITE)
			1:
				_rect(img, tx - 5, y + 5, 12, 2, Palette.ROCK_LIGHT)
				_rect(img, tx - 6, y + 7, 2, 2, Palette.ROCK_MID)
				_rect(img, tx + 6, y + 7, 2, 2, Palette.ROCK_MID)
			2:
				_rect(img, tx - 3, y + 3, 8, 5, Palette.ROCK_MID)
				_rect(img, tx - 3, y + 3, 8, 1, Palette.ROCK_LIGHT)
			3:
				_rect(img, tx + 3, y + 4, 2, 17, Palette.ROCK_MID)
				_rect(img, tx, y + 10, 5, 2, Palette.ROCK_DARK)
			4:
				_rect(img, tx - 3, y + 16, 8, 2, Palette.GOLD)
				_rect(img, tx, y + 18, 2, 4, Palette.SHOP_WOOD_LIGHT)
				_rect(img, tx, y + 4, 1, 12, Palette.PETAL_WHITE)


## Piso de lajes; `glow` = centro da luz da forja.
static func _stone_floor(img: Image, area: Rect2i, glow: Vector2) -> void:
	var cool: Array[Color] = [Palette.ROCK_OUTLINE, Palette.ROCK_VIOLET_DEEP, Palette.ROCK_VIOLET_DARK]
	var warm: Array[Color] = [Palette.SHOP_WOOD_DEEP, Palette.SHOP_WOOD_DARK, Palette.ROCK_RUST_DARK]
	for y in range(area.position.y, area.end.y):
		var row := y / 12
		for x in range(area.position.x, area.end.x):
			var shifted := x + (row % 2) * 9 + (row * 5) % 4
			var slab := shifted / 18
			var level := 1
			if y % 12 == 11 or shifted % 18 == 17:
				level = 0
			elif (y % 12 == 0 or shifted % 18 == 0) and (slab + row) % 2 == 0:
				level = 2
			var d := Vector2(x, y).distance_to(glow)
			var lit := d < 46.0 or (d < 60.0 and (x + y) % 2 == 0)
			img.set_pixel(x, y, warm[level] if lit else cool[level])


## Forja de pedra com coifa e fogo: FORGE_FRAMES quadros lado a lado.
static func forge() -> Image:
	var sheet := _image(Vector2i(FORGE_SIZE.x * FORGE_FRAMES, FORGE_SIZE.y))
	for f in FORGE_FRAMES:
		var img := _image(FORGE_SIZE)
		# Coifa e chamine.
		_rect(img, 18, 0, 20, 14, Palette.ROCK_VIOLET_DARK)
		for i in 12:
			_rect(img, 16 - i, 14 + i, 24 + i * 2, 1, Palette.ROCK_VIOLET_DARK if i > 1 else Palette.ROCK_WARM_MID)
		_rect(img, 18, 0, 3, 14, Palette.ROCK_WARM_MID)
		_rect(img, 4, 26, 48, 3, Palette.ROCK_OUTLINE)
		# Boca com fogo.
		_rect(img, 7, 29, 42, 17, Palette.INK_DARK)
		_rect(img, 9, 41, 38, 5, Palette.BERRY)
		for k in 9:
			var heights: Array[int] = [5, 9, 7, 12, 8, 13, 7, 10, 5]
			var h := heights[(k + f * 2) % 9]
			var fx := 10 + k * 4
			_rect(img, fx, 45 - h, 4, h, Palette.CARROT_DARK)
			_rect(img, fx + (f + k) % 2, 46 - h * 3 / 4, 3, h * 3 / 4, Palette.CARROT_ORANGE)
			_rect(img, fx + 1, 46 - h / 2, 2, h / 2, Palette.GOLD_LIGHT)
		for s in 3:
			_rect(img, 12 + (s * 13 + f * 7) % 34, 30 + (s * 5 + f * 3) % 8, 1, 1, Palette.GOLD_BRIGHT)
		# Base de blocos.
		_rect(img, 2, 46, 52, 17, Palette.ROCK_VIOLET_DEEP)
		for row in 2:
			for k in 6:
				var bx := maxi(3, 3 + k * 11 - row * 5)
				var bw := mini(13 + k * 11 - row * 5, 53) - bx
				_rect(img, bx, 50 + row * 6, bw, 5, Palette.ROCK_VIOLET_DARK)
				_rect(img, bx, 50 + row * 6, bw, 1, Palette.ROCK_WARM_MID)
		_rect(img, 1, 45, 54, 4, Palette.ROCK_WARM_MID)
		_rect(img, 1, 45, 54, 1, Palette.CARROT_LIGHT)
		for x: int in [3, 49]:
			_rect(img, x, 29, 4, 17, Palette.ROCK_VIOLET_DARK)
		_rect(img, 6, 29, 1, 17, Palette.CARROT_DARK)
		_rect(img, 49, 29, 1, 17, Palette.CARROT_DARK)
		_outline(img, Palette.INK_DARK)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, FORGE_SIZE), Vector2i(FORGE_SIZE.x * f, 0))
	return sheet


## Bigorna sobre um toco, com uma peca em brasa.
static func anvil() -> Image:
	var img := _image(Vector2i(30, 26))
	_rect(img, 7, 15, 16, 10, Palette.SHOP_WOOD_DARK)
	_rect(img, 7, 15, 16, 2, Palette.SHOP_WOOD_LIGHT)
	for x: int in [10, 15, 19]:
		_rect(img, x, 18, 1, 6, Palette.SHOP_WOOD_DEEP)
	_rect(img, 9, 12, 12, 4, Palette.ROCK_DARK)
	_rect(img, 11, 9, 8, 3, Palette.ROCK_SLATE_DEEP)
	_rect(img, 6, 4, 18, 5, Palette.ROCK_MID)
	_rect(img, 6, 4, 18, 1, Palette.PETAL_WHITE)
	_rect(img, 1, 5, 5, 2, Palette.ROCK_MID)
	_rect(img, 24, 4, 4, 3, Palette.ROCK_DARK)
	_rect(img, 10, 2, 10, 2, Palette.CARROT_ORANGE)
	_rect(img, 12, 2, 5, 1, Palette.GOLD_BRIGHT)
	_outline(img, Palette.INK_DARK)
	return img


## Balcao da ferraria: tampo grosso com lingotes, um projeto e o martelo.
static func smithy_counter() -> Image:
	var img := _image(Vector2i(64, 28))
	_rect(img, 1, 8, 62, 7, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 8, 62, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 14, 62, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 3, 16, 58, 11, Palette.SHOP_WOOD_DARK)
	for x in range(8, 60, 9):
		_rect(img, x, 16, 1, 11, Palette.SHOP_WOOD_DEEP)
	for x: int in [3, 57]:
		_rect(img, x, 8, 4, 19, Palette.ROCK_DARK)
		_rect(img, x, 8, 4, 1, Palette.ROCK_LIGHT)
		_rect(img, x + 1, 11, 2, 2, Palette.ROCK_OUTLINE)
		_rect(img, x + 1, 21, 2, 2, Palette.ROCK_OUTLINE)
	for p: Array in [[10, 6, Palette.ROCK_LIGHT], [18, 6, Palette.ROCK_LIGHT], [14, 3, Palette.CARROT_ORANGE]]:
		_rect(img, p[0], p[1], 7, 3, p[2])
		_rect(img, p[0], p[1], 7, 1, Palette.HUD_PAPER_LIGHT)
	_rect(img, 28, 5, 14, 6, Palette.HUD_PAPER)
	_rect(img, 30, 7, 6, 1, Palette.BLUEBELL_DARK)
	_rect(img, 33, 6, 1, 4, Palette.BLUEBELL_DARK)
	_rect(img, 46, 8, 9, 2, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, 45, 5, 4, 6, Palette.ROCK_DARK)
	_rect(img, 45, 5, 4, 1, Palette.ROCK_LIGHT)
	_outline(img, Palette.INK_DARK)
	return img


## Barril de tempera com agua e uma espada mergulhada.
static func quench_barrel() -> Image:
	var img := _image(Vector2i(20, 30))
	_rect(img, 12, 1, 2, 12, Palette.ROCK_LIGHT)
	_rect(img, 10, 4, 6, 2, Palette.GOLD)
	_rect(img, 1, 10, 18, 19, Palette.SHOP_WOOD_MID)
	for x: int in [5, 10, 14]:
		_rect(img, x, 14, 1, 15, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 10, 18, 5, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 3, 11, 14, 3, Palette.C_OVERALL)
	_rect(img, 4, 11, 5, 1, Palette.ELEM_WATER)
	_rect(img, 12, 8, 2, 4, Palette.ROCK_MID)
	for y: int in [18, 25]:
		_rect(img, 1, y, 18, 2, Palette.ROCK_DARK)
	_outline(img, Palette.INK_DARK)
	return img


## Caixote de carvao ("coal") ou de minerio de cobre ("ore").
static func ore_crate(kind: String) -> Image:
	var img := _image(Vector2i(28, 24))
	var lumps: Array[Color] = [Palette.ROCK_OUTLINE, Palette.ROCK_SLATE_DEEP, Palette.ROCK_DARK]
	if kind == "ore":
		lumps = [Palette.C_BAND, Palette.ELEM_FIRE, Palette.C_SKIN]
	for p: Vector2i in [Vector2i(7, 9), Vector2i(14, 7), Vector2i(21, 9), Vector2i(10, 12), Vector2i(18, 12)]:
		_disc(img, p.x, p.y, 4, lumps[0])
		_disc(img, p.x - 1, p.y - 1, 2, lumps[1])
		_rect(img, p.x - 2, p.y - 2, 2, 1, lumps[2])
	_rect(img, 1, 11, 26, 12, Palette.SHOP_WOOD_DARK)
	for y: int in [12, 16, 20]:
		_rect(img, 2, y, 24, 3, Palette.SHOP_WOOD_MID)
		_rect(img, 2, y, 24, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [1, 24]:
		_rect(img, x, 9, 3, 14, Palette.SHOP_WOOD_LIGHT)
	_outline(img, Palette.INK_DARK)
	return img


## Pedra de amolar.
static func grindstone() -> Image:
	var img := _image(Vector2i(26, 26))
	for x: int in [3, 20]:
		_rect(img, x, 13, 3, 12, Palette.SHOP_WOOD_MID)
	_rect(img, 2, 13, 22, 3, Palette.SHOP_WOOD_LIGHT)
	_disc(img, 13, 11, 9, Palette.ROCK_WARM_MID)
	_disc(img, 13, 11, 7, Palette.ROCK_WARM_LIGHT)
	_disc(img, 13, 11, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 7, 6, 3, 1, Palette.PETAL_WHITE)
	_rect(img, 6, 7, 1, 3, Palette.PETAL_WHITE)
	_rect(img, 3, 21, 20, 2, Palette.SHOP_WOOD_DARK)
	_outline(img, Palette.INK_DARK)
	return img


# ---------------------------------------------------------------- helpers

static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, maxi(w, 0), maxi(h, 0)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)


static func _disc(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	_ellipse(img, cx, cy, r, r, color)


static func _ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, color: Color) -> void:
	for y in range(-ry, ry + 1):
		var half := int(round(float(rx) * sqrt(maxf(0.0, 1.0 - pow(float(y) / (float(ry) + 0.4), 2.0)))))
		_rect(img, cx - half, cy + y, half * 2 + 1, 1, color)


## Contorno externo de 1 px. Na borda da imagem o desenho fica sem ele.
static func _outline(img: Image, color: Color = Palette.SHOP_PLUM) -> void:
	var src := img.duplicate() as Image
	var bounds := Rect2i(Vector2i.ZERO, img.get_size())
	for y in bounds.size.y:
		for x in bounds.size.x:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(x, y) + o
				if bounds.has_point(n) and src.get_pixelv(n).a > 0.0:
					img.set_pixel(x, y, color)
					break
