extends RefCounted
## Taverna da vila (2026-12-23): fachada, salao, balcao, lareira, mesas e os
## baloes da conversa. So' cores da paleta. Gravado por tools/generate_tavern.gd
## (o salao de hoje vem de art_src/scenery/town_rooms.mjs).

const Palette := preload("res://scripts/art/palette.gd")
const Base := preload("res://tools/interior_art.gd")
const Civic := preload("res://tools/civic_art.gd")
const TownArt := preload("res://tools/town_art.gd")

const FACADE_SIZE := Vector2i(112, 104)
const ROOM_SIZE := Vector2i(448, 240)
const FLOOR := Rect2i(24, 60, 400, 156)
const DOOR := Rect2i(208, 216, 32, 24)
const HEARTH_SIZE := Vector2i(56, 64)
const HEARTH_FRAMES := 4
## Baloes: um quadro por assunto.
const EMOTE_SIZE := Vector2i(19, 18)
const EMOTES: Array[String] = ["dots", "note", "heart", "laugh", "mug", "wow", "carrot", "paw"]


static func facade() -> Image:
	var img := Base._image(FACADE_SIZE)
	TownArt._roof(img, 14, 56, 12, Palette.GOLD_SHADE, Palette.GOLD, Palette.WOOD_SHADE)
	# Chamine de pedra.
	_rect(img, 82, 3, 13, 24, Palette.ROCK_VIOLET_DARK)
	_rect(img, 82, 3, 3, 24, Palette.ROCK_WARM_MID)
	for y: int in [9, 15, 21]:
		_rect(img, 82, y, 13, 1, Palette.ROCK_VIOLET_DEEP)
	_rect(img, 80, 1, 17, 3, Palette.ROCK_WARM_LIGHT)
	# Agua-furtada com janela acesa.
	for i in 7:
		_rect(img, 48 - i * 2, 20 + i, 16 + i * 4, 1, Palette.WOOD_SHADE if i % 2 == 0 else Palette.GOLD)
	_rect(img, 41, 27, 30, 21, Palette.SHOP_WOOD_DEEP)
	_rect(img, 43, 28, 26, 19, Palette.HUD_PAPER)
	_glow_window(img, Rect2i(48, 30, 16, 14))
	# Paredes de enxaimel: reboco claro e vigas escuras.
	_rect(img, 1, 55, 110, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 4, 57, 104, 43, Palette.HUD_PAPER)
	_rect(img, 4, 57, 104, 2, Palette.HUD_PAPER_SHADE)
	for x: int in [4, 36, 73, 105]:
		_rect(img, x, 57, 3, 43, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 57, 1, 43, Palette.SHOP_WOOD_MID)
	_rect(img, 4, 88, 104, 3, Palette.SHOP_WOOD_DARK)
	for k in 7:
		_rect(img, 7 + k, 91 + k, 3, 2, Palette.SHOP_WOOD_DARK)
		_rect(img, 102 - k, 91 + k, 3, 2, Palette.SHOP_WOOD_DARK)
	# Janelas grandes, acesas, com floreira.
	for x: int in [11, 80]:
		_glow_window(img, Rect2i(x, 66, 21, 17))
		_rect(img, x - 1, 83, 23, 4, Palette.SHOP_WOOD_MID)
		for k in 5:
			_rect(img, x + 1 + k * 4, 81, 3, 2, Palette.LEAF_MID)
			_rect(img, x + 2 + k * 4, 80, 1, 2, Palette.BERRY if k % 2 == 0 else Palette.FLOWER_YELLOW)
	# Placa (Label na cena) e porta em arco.
	_rect(img, 33, 58, 46, 11, Palette.SHOP_WOOD_DEEP)
	_rect(img, 34, 59, 44, 9, Palette.SHOP_FLOOR_SUN)
	_rect(img, 34, 67, 44, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 45, 73, 22, 27, Palette.SHOP_WOOD_DEEP)
	_rect(img, 47, 71, 18, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 47, 74, 18, 26, Palette.SHOP_WINE)
	_rect(img, 48, 73, 16, 1, Palette.SHOP_WINE)
	for x: int in [52, 56, 60]:
		_rect(img, x, 74, 1, 26, Palette.SHOP_WINE_DARK)
	_rect(img, 52, 77, 9, 7, Palette.GOLD_BRIGHT)
	_rect(img, 56, 77, 1, 7, Palette.SHOP_WINE_DARK)
	_rect(img, 62, 88, 2, 2, Palette.GOLD)
	# Lampioes dos dois lados da porta.
	for x: int in [40, 69]:
		_rect(img, x, 74, 4, 1, Palette.INK_DARK)
		_rect(img, x, 75, 4, 5, Palette.GOLD_BRIGHT)
		_rect(img, x, 80, 4, 1, Palette.INK_DARK)
	# Barril na calcada.
	_rect(img, 87, 90, 12, 11, Palette.SHOP_WOOD_MID)
	_rect(img, 87, 89, 12, 3, Palette.SHOP_WOOD_LIGHT)
	for y: int in [94, 98]:
		_rect(img, 87, y, 12, 1, Palette.ROCK_DARK)
	# Alicerce e degrau.
	_rect(img, 2, 100, 108, 3, Palette.ROCK_MID)
	_rect(img, 2, 100, 108, 1, Palette.ROCK_LIGHT)
	for x in range(8, 108, 12):
		_rect(img, x, 101, 1, 2, Palette.ROCK_DARK)
	_rect(img, 43, 100, 26, 3, Palette.ROCK_LIGHT)
	_rect(img, 43, 102, 26, 1, Palette.ROCK_DARK)
	Civic._ink_outline(img)
	return img


static func room() -> Image:
	var img := Base._image(ROOM_SIZE)
	img.fill(Palette.INK_DARK)
	Base._frame(img, Rect2i(FLOOR.position.x, 16, FLOOR.size.x, FLOOR.end.y - 16), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	Base._frame(img, Rect2i(DOOR.position.x, DOOR.position.y - 8, 32, 32), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	Base._floor(img, FLOOR, [[48, 62, 40, 120], [96, 62, 40, 120], [308, 62, 34, 120]])
	Base._floor(img, DOOR, [])
	# Parede: reboco quente com vigas e lambril escuro.
	_rect(img, 24, 16, 400, 44, Palette.ROCK_SAND_LIGHT)
	_rect(img, 24, 16, 400, 4, Palette.SHOP_WOOD_DARK)
	_rect(img, 24, 16, 400, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 24, 20, 400, 1, Palette.SHOP_WOOD_DEEP)
	for x: int in [24, 142, 302, 419]:
		_rect(img, x, 20, 5, 26, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 20, 1, 26, Palette.SHOP_WOOD_MID)
	Base._wainscot(img, 24, 45, 400, Palette.SHOP_WOOD_DARK, Palette.SHOP_WOOD_DEEP, Palette.SHOP_WOOD_LIGHT)
	for x: int in [62, 110, 322]:
		Civic._window(img, x, Palette.SHOP_WINE, Palette.SHOP_WINE_DARK)
	_bar_shelf(img, 152, 22)
	_menu_board(img, 252, 23)
	# Passadeira da porta ate' o balcao e tapetes sob as mesas.
	_rug(img, Rect2i(208, 126, 32, 86))
	for at: Vector2i in [Vector2i(86, 128), Vector2i(362, 128), Vector2i(86, 192), Vector2i(362, 192)]:
		Base._ellipse(img, at.x, at.y, 46, 18, Palette.SHOP_WINE_DARK)
		Base._ellipse(img, at.x, at.y, 44, 16, Palette.SHOP_RUG_DARK)
		Base._ellipse(img, at.x, at.y, 40, 14, Palette.SHOP_WINE)
	_rect(img, DOOR.position.x, 224, 32, 5, Palette.SHOP_FLOOR_DARK)
	_rect(img, DOOR.position.x, 229, 32, 5, Palette.SHOP_WOOD_DARK)
	_rect(img, DOOR.position.x, 234, 32, 6, Palette.SHOP_WOOD_DEEP)
	return img


## Prateleira de garrafas e canecas atras do balcao.
static func _bar_shelf(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 90, 38, Palette.SHOP_WOOD_DEEP)
	_rect(img, x + 1, y + 1, 88, 36, Palette.SHOP_WOOD_DARK)
	var liquids: Array[Color] = [Palette.BERRY, Palette.GOLD, Palette.LEAF_MID, Palette.CLOTH_PURPLE, Palette.CARROT_ORANGE, Palette.BLUEBELL_MID]
	for row in 2:
		var base := y + 16 + row * 16
		_rect(img, x + 2, base, 86, 2, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 2, base + 2, 86, 1, Palette.SHOP_WOOD_DEEP)
		for k in 9:
			if (k + row) % 4 == 3:
				_mug(img, x + 6 + k * 9, base - 6)
			else:
				Base._bottle(img, x + 6 + k * 9, base, liquids[(k * 2 + row * 3) % liquids.size()])


## Quadro-negro com o cardapio do dia (rabiscos de giz e um prato).
static func _menu_board(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 42, 20, Palette.SHOP_WOOD_LIGHT)
	_rect(img, x + 1, y + 1, 40, 18, Palette.PINE_OUTLINE)
	for k in 5:
		_rect(img, x + 4, y + 3 + k * 3, 14 + (k * 7) % 9, 1, Palette.MUSHROOM_STEM)
	Base._ellipse(img, x + 33, y + 11, 5, 3, Palette.PETAL_WHITE)
	_rect(img, x + 31, y + 8, 5, 3, Palette.CARROT_LIGHT)
	_rect(img, x + 32, y + 4, 1, 2, Palette.MUSHROOM_STEM)
	_rect(img, x + 34, y + 3, 1, 3, Palette.MUSHROOM_STEM)


static func _rug(img: Image, r: Rect2i) -> void:
	img.fill_rect(r, Palette.SHOP_WINE_DARK)
	img.fill_rect(r.grow(-2), Palette.GOLD_SHADE)
	img.fill_rect(r.grow(-3), Palette.SHOP_RUG)
	for y in range(r.position.y + 10, r.end.y - 6, 14):
		for i in 5:
			var half := i if i <= 2 else 4 - i
			_rect(img, r.position.x + 15 - half * 2, y + i, 2 + half * 4, 1, Palette.SHOP_RUG_DARK)


## Balcao comprido com torneira de barril, canecas e um prato.
static func counter() -> Image:
	var img := Base._image(Vector2i(124, 34))
	_rect(img, 1, 12, 122, 7, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 12, 122, 1, Palette.SHOP_FLOOR_SUN)
	_rect(img, 1, 18, 122, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 3, 20, 118, 13, Palette.SHOP_WOOD_DARK)
	for k in 7:
		_rect(img, 6 + k * 17, 22, 13, 9, Palette.SHOP_WOOD_DEEP)
		_rect(img, 7 + k * 17, 23, 11, 7, Palette.SHOP_WOOD_MID)
	# Barrilete deitado com a torneira.
	_rect(img, 8, 2, 20, 12, Palette.SHOP_WOOD_MID)
	_rect(img, 8, 2, 20, 2, Palette.SHOP_WOOD_LIGHT)
	for x: int in [11, 23]:
		_rect(img, x, 2, 2, 12, Palette.ROCK_DARK)
	_rect(img, 16, 10, 3, 4, Palette.GOLD)
	_rect(img, 15, 9, 5, 1, Palette.GOLD_BRIGHT)
	_mug(img, 33, 9)
	_mug(img, 41, 10)
	# Prato com pao e o livro de receitas.
	Base._ellipse(img, 94, 13, 7, 2, Palette.PETAL_WHITE)
	_rect(img, 90, 8, 9, 5, Palette.CARROT_LIGHT)
	_rect(img, 90, 11, 9, 2, Palette.DIRT_DARK)
	_rect(img, 106, 7, 12, 7, Palette.SHOP_WINE)
	_rect(img, 107, 6, 10, 7, Palette.HUD_PAPER_LIGHT)
	_rect(img, 111, 6, 1, 7, Palette.HUD_PAPER_SHADE)
	Base._outline(img)
	return img


## Mesa redonda. `kind`: o que esta' servido (0 a 3).
static func table(kind: int) -> Image:
	var img := Base._image(Vector2i(42, 30))
	_rect(img, 18, 18, 6, 9, Palette.SHOP_WOOD_DARK)
	_rect(img, 13, 26, 16, 3, Palette.SHOP_WOOD_DEEP)
	Base._ellipse(img, 20, 14, 18, 8, Palette.SHOP_WOOD_DARK)
	Base._ellipse(img, 20, 11, 18, 8, Palette.SHOP_WOOD_LIGHT)
	Base._ellipse(img, 20, 11, 15, 6, Palette.SHOP_FLOOR_LIGHT)
	# Vela no meio.
	_rect(img, 19, 6, 3, 6, Palette.HUD_PAPER_LIGHT)
	_rect(img, 20, 3, 1, 3, Palette.CARROT_LIGHT)
	_rect(img, 20, 4, 1, 1, Palette.GOLD_BRIGHT)
	_rect(img, 18, 12, 5, 1, Palette.GOLD_SHADE)
	_mug(img, 6, 8)
	_mug(img, 30, 8)
	var foods: Array[Color] = [Palette.CARROT_LIGHT, Palette.BERRY, Palette.LEAF_LIGHT, Palette.GOLD_LIGHT]
	for x: int in [13, 26]:
		Base._ellipse(img, x, 14, 4, 2, Palette.PETAL_WHITE)
		_rect(img, x - 2, 12, 5, 2, foods[(kind + x) % 4])
	Base._outline(img)
	return img


static func hearth() -> Image:
	var sheet := Base._image(Vector2i(HEARTH_SIZE.x * HEARTH_FRAMES, HEARTH_SIZE.y))
	for f in HEARTH_FRAMES:
		var img := Base._image(HEARTH_SIZE)
		# Chamine e moldura de pedras.
		_rect(img, 12, 0, 32, 22, Palette.ROCK_WARM_MID)
		_rect(img, 3, 24, 50, 38, Palette.ROCK_WARM_MID)
		for row in 9:
			var y := row * 7
			var x0 := 12 if y < 22 else 3
			var x1 := 44 if y < 22 else 53
			_rect(img, x0, y, x1 - x0, 1, Palette.ROCK_VIOLET_DEEP)
			for x in range(x0 + 4 + (row % 2) * 6, x1, 12):
				_rect(img, x, y, 1, 7, Palette.ROCK_VIOLET_DEEP)
				_rect(img, x + 2, y + 2, mini(5, x1 - x - 3), 1, Palette.ROCK_WARM_LIGHT)
		# Prateleira com castical, retrato e caneca.
		_rect(img, 1, 20, 54, 5, Palette.SHOP_WOOD_MID)
		_rect(img, 1, 20, 54, 1, Palette.SHOP_WOOD_LIGHT)
		_rect(img, 1, 24, 54, 1, Palette.SHOP_WOOD_DEEP)
		_rect(img, 7, 14, 3, 6, Palette.HUD_PAPER_LIGHT)
		_rect(img, 8, 11, 1, 3, Palette.GOLD_BRIGHT if f % 2 == 0 else Palette.CARROT_LIGHT)
		_mug(img, 45, 14)
		_rect(img, 22, 6, 13, 11, Palette.SHOP_WOOD_DEEP)
		_rect(img, 23, 7, 11, 9, Palette.GOLD_SHADE)
		_rect(img, 24, 8, 9, 7, Palette.BLUEBELL_LIGHT)
		_rect(img, 24, 12, 9, 3, Palette.LEAF_MID)
		# Boca do fogo.
		_rect(img, 12, 32, 32, 28, Palette.INK_DARK)
		_rect(img, 14, 30, 28, 2, Palette.INK_DARK)
		var heights: Array[int] = [5, 9, 13, 10, 16, 11, 14, 8, 5]
		for k in 9:
			var h: int = heights[(k + f * 2) % 9] if k > 1 and k < 7 else 4 + (k + f) % 3
			_rect(img, 15 + k * 3, 55 - h, 3, h, Palette.BERRY)
			_rect(img, 15 + k * 3, 55 - h * 2 / 3, 3, h * 2 / 3, Palette.CARROT_ORANGE)
			_rect(img, 16 + k * 3, 55 - h / 3, 2, h / 3, Palette.GOLD_BRIGHT)
		_rect(img, 15, 55, 26, 3, Palette.WOOD_SHADE)
		for x: int in [15, 24, 33]:
			_rect(img, x, 54, 7, 3, Palette.TRUNK_LIGHT)
			_rect(img, x, 56, 7, 1, Palette.WOOD_DEEP)
		_rect(img, 5, 60, 46, 3, Palette.ROCK_WARM_LIGHT)
		_rect(img, 5, 62, 46, 1, Palette.ROCK_VIOLET_DEEP)
		Base._outline(img)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, HEARTH_SIZE), Vector2i(f * HEARTH_SIZE.x, 0))
	return sheet


## Baloes de conversa, um por assunto (EMOTES), com a pontinha embaixo.
static func emotes() -> Image:
	var sheet := Base._image(Vector2i(EMOTE_SIZE.x * EMOTES.size(), EMOTE_SIZE.y))
	for i in EMOTES.size():
		var img := Base._image(EMOTE_SIZE)
		_rect(img, 2, 1, 15, 12, Palette.PETAL_WHITE)
		_rect(img, 1, 2, 17, 10, Palette.PETAL_WHITE)
		_rect(img, 8, 13, 3, 1, Palette.PETAL_WHITE)
		_rect(img, 9, 14, 1, 2, Palette.PETAL_WHITE)
		match EMOTES[i]:
			"dots":
				for x: int in [4, 8, 12]:
					_rect(img, x, 6, 3, 3, Palette.HUD_INK)
			"note":
				_rect(img, 7, 3, 1, 7, Palette.CLOTH_PURPLE)
				_rect(img, 12, 3, 1, 6, Palette.CLOTH_PURPLE)
				_rect(img, 7, 3, 6, 2, Palette.CLOTH_PURPLE)
				_rect(img, 5, 9, 3, 2, Palette.CLOTH_PURPLE)
				_rect(img, 10, 8, 3, 2, Palette.CLOTH_PURPLE)
			"heart":
				for row in 6:
					var half: int = [3, 4, 4, 3, 2, 1][row]
					_rect(img, 9 - half, 4 + row, half * 2 + 1, 1, Palette.BERRY)
				_rect(img, 9, 4, 1, 1, Palette.PETAL_WHITE)
				_rect(img, 6, 5, 2, 1, Palette.RUBY_LIGHT)
			"laugh":
				Base._disc(img, 9, 7, 4, Palette.GOLD_LIGHT)
				for x: int in [6, 10]:
					_rect(img, x, 5, 2, 1, Palette.HUD_INK)
				_rect(img, 6, 8, 7, 1, Palette.HUD_INK)
				_rect(img, 7, 9, 5, 1, Palette.BERRY)
			"mug":
				_mug(img, 6, 4)
			"wow":
				_rect(img, 8, 3, 3, 5, Palette.CARROT_DARK)
				_rect(img, 8, 9, 3, 2, Palette.CARROT_DARK)
			"carrot":
				_rect(img, 8, 5, 4, 2, Palette.CARROT_ORANGE)
				_rect(img, 7, 7, 3, 2, Palette.CARROT_ORANGE)
				_rect(img, 6, 9, 2, 1, Palette.CARROT_DARK)
				_rect(img, 11, 3, 3, 2, Palette.LEAF_MID)
			"paw":
				Base._disc(img, 9, 9, 2, Palette.BLUEBELL_DARK)
				for p: Vector2i in [Vector2i(5, 6), Vector2i(7, 4), Vector2i(10, 4), Vector2i(12, 6)]:
					_rect(img, p.x, p.y, 2, 2, Palette.BLUEBELL_DARK)
		Base._outline(img, Palette.HUD_INK)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, EMOTE_SIZE), Vector2i(i * EMOTE_SIZE.x, 0))
	return sheet


static func _glow_window(img: Image, r: Rect2i) -> void:
	img.fill_rect(r, Palette.SHOP_WOOD_DEEP)
	img.fill_rect(r.grow(-1), Palette.GOLD_LIGHT)
	_rect(img, r.position.x + 1, r.position.y + 1, r.size.x / 2 - 2, 4, Palette.GOLD_BRIGHT)
	_rect(img, r.get_center().x, r.position.y, 1, r.size.y, Palette.SHOP_WOOD_DEEP)
	_rect(img, r.position.x, r.get_center().y, r.size.x, 1, Palette.SHOP_WOOD_DEEP)


static func _mug(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 5, 6, Palette.GOLD_SHADE)
	_rect(img, x + 1, y + 2, 2, 3, Palette.GOLD)
	_rect(img, x, y - 1, 5, 2, Palette.PETAL_WHITE)
	_rect(img, x + 5, y + 1, 2, 1, Palette.SHOP_WOOD_DARK)
	_rect(img, x + 6, y + 2, 1, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, x + 5, y + 4, 2, 1, Palette.SHOP_WOOD_DARK)


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	Base._rect(img, x, y, w, h, color)
