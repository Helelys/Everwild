extends RefCounted
## Loja de moveis da cidade (2026-12-21): fachada, sala de exposicao e balcao.
## Os moveis expostos sao os mesmos do catalogo (tools/furniture_art.gd).
## So' cores da paleta. Gravado por tools/generate_town.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const Base := preload("res://tools/interior_art.gd")
const Civic := preload("res://tools/civic_art.gd")

const FACADE_SIZE := Vector2i(96, 90)
## Meio da porta, em relacao ao meio da fachada.
const DOOR_X := 12


## Oficina-loja: telhado laranja, vitrine com uma cama e uma cadeira, placa e
## um banquinho do lado de fora.
static func facade() -> Image:
	var img := Base._image(FACADE_SIZE)
	Civic._roof(img, 12, 46, 11, Palette.CARROT_DARK, Palette.CARROT_ORANGE, Palette.C_BAND)
	# Janelinha do sotao.
	_rect(img, 38, 18, 20, 18, Palette.SHOP_WOOD_DEEP)
	_rect(img, 39, 19, 18, 16, Palette.HUD_PAPER)
	_rect(img, 36, 16, 24, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 36, 16, 24, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 43, 22, 10, 10, Palette.SHOP_WOOD_DARK)
	_rect(img, 44, 23, 8, 8, Palette.GOLD_LIGHT)
	_rect(img, 47, 23, 2, 8, Palette.SHOP_WOOD_DARK)
	# Paredes de reboco com base de tabuas e vigas.
	_rect(img, 1, 45, 94, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 4, 47, 88, 39, Palette.HUD_PAPER)
	_rect(img, 4, 47, 88, 2, Palette.HUD_PAPER_SHADE)
	_rect(img, 4, 75, 88, 11, Palette.SHOP_WOOD_MID)
	for x in range(8, 92, 5):
		_rect(img, x, 76, 1, 10, Palette.SHOP_WOOD_DARK)
	_rect(img, 4, 74, 88, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [4, 44, 89]:
		_rect(img, x, 47, 3, 39, Palette.SHOP_WOOD_MID)
		_rect(img, x, 47, 1, 39, Palette.SHOP_WOOD_LIGHT)
	# Vitrine com toldo: cama azul e cadeira vermelha.
	_rect(img, 9, 55, 33, 23, Palette.SHOP_WOOD_DEEP)
	_rect(img, 10, 56, 31, 21, Palette.GOLD_LIGHT)
	_rect(img, 10, 73, 31, 4, Palette.SHOP_FLOOR_MID)
	_rect(img, 12, 62, 2, 14, Palette.C_HAIR)
	_rect(img, 27, 66, 2, 10, Palette.C_HAIR)
	_rect(img, 14, 68, 13, 5, Palette.C_OVERALL)
	_rect(img, 14, 68, 13, 1, Palette.C_OVERALL_LIGHT)
	_rect(img, 14, 66, 5, 3, Palette.PETAL_WHITE)
	_rect(img, 14, 73, 13, 2, Palette.SHOP_WOOD_MID)
	_rect(img, 38, 61, 2, 15, Palette.C_HAIR)
	_rect(img, 32, 68, 6, 2, Palette.BERRY)
	_rect(img, 32, 70, 6, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 32, 71, 1, 5, Palette.C_HAIR)
	for x in range(8, 43):
		var stripe: Color = Palette.CARROT_ORANGE if ((x - 8) / 5) % 2 == 0 else Palette.PETAL_WHITE
		_rect(img, x, 50, 1, 9 if (x - 8) % 5 in [1, 2, 3] else 8, stripe)
	_rect(img, 8, 50, 35, 1, Palette.CARROT_DARK)
	_rect(img, 8, 78, 35, 2, Palette.SHOP_WOOD_LIGHT)
	# Placa (Label na cena) e porta com vidro.
	_rect(img, 47, 49, 42, 11, Palette.SHOP_WOOD_DEEP)
	_rect(img, 48, 50, 40, 9, Palette.SHOP_FLOOR_SUN)
	_rect(img, 48, 58, 40, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 51, 62, 18, 24, Palette.SHOP_WOOD_DEEP)
	_rect(img, 52, 63, 16, 23, Palette.LEAF_DARK)
	_rect(img, 54, 65, 12, 9, Palette.GOLD_LIGHT)
	_rect(img, 59, 65, 2, 9, Palette.LEAF_DARK)
	_rect(img, 54, 77, 12, 7, Palette.FOREST_LEAF_DEEP)
	_rect(img, 65, 75, 2, 2, Palette.GOLD_BRIGHT)
	# Lampiao e banquinho na calcada.
	_rect(img, 73, 63, 4, 1, Palette.INK_DARK)
	_rect(img, 73, 64, 4, 5, Palette.GOLD_BRIGHT)
	_rect(img, 73, 69, 4, 1, Palette.INK_DARK)
	_rect(img, 77, 76, 11, 3, Palette.BERRY)
	_rect(img, 77, 76, 11, 1, Palette.RUBY_LIGHT)
	_rect(img, 77, 79, 11, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [78, 85]:
		_rect(img, x, 80, 2, 7, Palette.C_HAIR)
	# Alicerce e degrau.
	_rect(img, 2, 86, 92, 3, Palette.ROCK_MID)
	_rect(img, 2, 86, 92, 1, Palette.ROCK_LIGHT)
	for x in range(8, 92, 12):
		_rect(img, x, 87, 1, 2, Palette.ROCK_DARK)
	_rect(img, 49, 86, 22, 3, Palette.ROCK_LIGHT)
	_rect(img, 49, 88, 22, 1, Palette.ROCK_DARK)
	Civic._ink_outline(img)
	return img


## Sala de exposicao (mesma planta do hospital): quartos montados dos dois
## lados do balcao, sobre tapetes.
static func room() -> Image:
	var img := Civic._room_frame()
	var area := Civic.FLOOR
	Base._floor(img, area, [[60, 62, 44, 106], [236, 62, 44, 106]])
	Base._floor(img, Civic.DOOR, [])
	# Parede: papel creme listrado e lambril de madeira.
	_rect(img, area.position.x, 16, area.size.x, 44, Palette.HUD_PAPER)
	for x in range(area.position.x + 4, area.end.x, 12):
		_rect(img, x, 22, 5, 24, Palette.HUD_PAPER_LIGHT)
	_rect(img, area.position.x, 16, area.size.x, 3, Palette.SHOP_WOOD_MID)
	_rect(img, area.position.x, 19, area.size.x, 1, Palette.SHOP_WOOD_DARK)
	Civic._wainscot(img, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.SHOP_FLOOR_LIGHT)
	Civic._window(img, 82, Palette.CARROT_ORANGE, Palette.CARROT_DARK)
	Civic._window(img, 270, Palette.CARROT_ORANGE, Palette.CARROT_DARK)
	# Amostras de tecido e ferramentas atras do balcao.
	Civic._board(img, 134, 24, 38, 18, Palette.HUD_PAPER_LIGHT)
	var swatches: Array[Color] = [Palette.BERRY, Palette.C_OVERALL, Palette.LEAF_MID, Palette.CLOTH_PURPLE,
		Palette.GOLD, Palette.PETAL_WHITE, Palette.FLOWER_PINK, Palette.ROCK_OUTLINE]
	for k in swatches.size():
		_rect(img, 137 + (k % 4) * 8, 27 + (k / 4) * 7, 7, 5, swatches[k])
		_rect(img, 137 + (k % 4) * 8, 31 + (k / 4) * 7, 7, 1, Palette.HUD_PAPER_SHADE)
	Civic._board(img, 180, 24, 38, 18, Palette.SHOP_FLOOR_MID)
	_rect(img, 184, 28, 14, 4, Palette.ROCK_LIGHT)
	_rect(img, 184, 32, 14, 1, Palette.ROCK_DARK)
	_rect(img, 198, 27, 4, 6, Palette.SHOP_WOOD_DARK)
	_rect(img, 206, 27, 8, 3, Palette.ROCK_MID)
	_rect(img, 209, 30, 2, 9, Palette.SHOP_WOOD_DARK)
	_rect(img, 185, 36, 16, 2, Palette.GOLD_LIGHT)
	for x in range(186, 201, 3):
		_rect(img, x, 36, 1, 1, Palette.SHOP_WOOD_DARK)
	# Tapetes dos dois lados e passadeira ate' o balcao.
	_rug(img, Rect2i(30, 112, 112, 50), Palette.C_OVERALL_SHADE, Palette.C_OVERALL)
	_rug(img, Rect2i(210, 112, 112, 50), Palette.RUBY_SHADE, Palette.SHOP_RUG)
	_rug(img, Rect2i(162, 112, 28, 54), Palette.CARROT_DARK, Palette.SHOP_FLOOR_SUN)
	Civic._doorstep(img, Palette.SHOP_FLOOR_DARK, Palette.SHOP_WOOD_DARK, Palette.SHOP_WOOD_DEEP)
	return img


## Balcao com o caderno de encomendas, a caixa de moedas e uma miniatura.
static func counter() -> Image:
	var img := Base._image(Vector2i(76, 30))
	_rect(img, 1, 10, 74, 7, Palette.SHOP_FLOOR_MID)
	_rect(img, 1, 10, 74, 1, Palette.SHOP_FLOOR_SUN)
	_rect(img, 1, 16, 74, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 3, 18, 70, 11, Palette.SHOP_WOOD_MID)
	for k in 4:
		_rect(img, 6 + k * 17, 20, 13, 7, Palette.SHOP_WOOD_DARK)
		_rect(img, 7 + k * 17, 21, 11, 5, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 8, 8, 14, 6, Palette.HUD_PAPER_LIGHT)
	_rect(img, 15, 8, 1, 6, Palette.HUD_PAPER_SHADE)
	for y: int in [9, 11]:
		_rect(img, 9, y, 5, 1, Palette.SHOP_WOOD_DEEP)
		_rect(img, 17, y, 4, 1, Palette.SHOP_WOOD_DEEP)
	_rect(img, 47, 6, 11, 8, Palette.SHOP_WOOD_DARK)
	_rect(img, 47, 6, 11, 2, Palette.SHOP_WOOD_LIGHT)
	for k in 3:
		_rect(img, 48 + k * 3, 4, 2, 2, Palette.GOLD_BRIGHT)
	_rect(img, 61, 2, 2, 12, Palette.C_HAIR)
	_rect(img, 63, 8, 8, 3, Palette.BERRY)
	_rect(img, 63, 11, 8, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 69, 11, 2, 3, Palette.C_HAIR)
	Civic._ink_outline(img)
	return img


static func _rug(img: Image, r: Rect2i, edge: Color, fill: Color) -> void:
	img.fill_rect(r, edge)
	img.fill_rect(r.grow(-2), Palette.HUD_PAPER_SHADE)
	img.fill_rect(r.grow(-3), fill)
	for x in range(r.position.x + 1, r.end.x - 1, 3):
		_rect(img, x, r.position.y - 1, 1, 1, Palette.HUD_PAPER)
		_rect(img, x, r.end.y, 1, 1, Palette.HUD_PAPER)


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	Base._rect(img, x, y, w, h, color)
