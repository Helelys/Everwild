extends RefCounted
## Arte do Hospital da Vila e do Centro de Pesquisa (2026-12-21): fachadas,
## salas pintadas inteiras e moveis, no mesmo estilo da venda
## (tools/interior_art.gd). Gravado por tools/generate_town.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const Base := preload("res://tools/interior_art.gd")

## As duas salas tem o mesmo tamanho; a porta fica no meio, embaixo.
const ROOM_SIZE := Vector2i(352, 192)
const FLOOR := Rect2i(24, 60, 304, 108)
const DOOR := Rect2i(160, 168, 32, 24)
const FACADE_SIZE := Vector2i(112, 104)


# ---------------------------------------------------------------- hospital

static func hospital_room() -> Image:
	var img := _room_frame()
	_check_floor(img, FLOOR)
	_check_floor(img, DOOR)
	_doorstep(img, Palette.MUSHROOM_STEM_SHADE, Palette.ROCK_MID, Palette.ROCK_DARK)
	# Parede branca, sanca rosa e lambril azul-claro com friso.
	_rect(img, 24, 16, 304, 44, Palette.PETAL_WHITE)
	_rect(img, 24, 16, 304, 3, Palette.FLOWER_PINK)
	_rect(img, 24, 19, 304, 1, Palette.SHOP_ROSE)
	_rect(img, 24, 20, 304, 1, Palette.MUSHROOM_STEM)
	_wainscot(img, Palette.WET_GLINT, Palette.ROCK_MID, Palette.HUD_PAPER_LIGHT)
	_rect(img, 24, 60, 304, 3, Palette.MUSHROOM_STEM_SHADE)
	# Janelas com cortina e, no meio, o emblema do coracao.
	for x: int in [111, 233]:
		_window(img, x, Palette.FLOWER_PINK, Palette.SHOP_ROSE)
	_disc(img, 176, 32, 10, Palette.RUBY_SHADE)
	_disc(img, 176, 32, 9, Palette.HUD_PAPER_LIGHT)
	_heart(img, 176, 32)
	# Quadros: grafico de saude, silhueta de um Lumon e um relogio.
	_board(img, 134, 24, 22, 17, Palette.HUD_PAPER_LIGHT)
	for k in 6:
		_rect(img, 137 + k * 3, 34 - [1, 1, 6, 3, 1, 1][k], 3, 1, Palette.RUBY_BODY)
	_rect(img, 143, 28, 1, 6, Palette.RUBY_BODY)
	_rect(img, 146, 30, 1, 4, Palette.RUBY_BODY)
	_board(img, 197, 24, 16, 17, Palette.TITLE_SNOW)
	_paw(img, 205, 34, Palette.BLUEBELL_DARK)
	# Prontuarios sobre os leitos.
	for x: int in [256, 284, 312]:
		_rect(img, x - 4, 27, 9, 12, Palette.SHOP_WOOD_MID)
		_rect(img, x - 3, 29, 7, 9, Palette.HUD_PAPER_LIGHT)
		_rect(img, x - 1, 26, 3, 2, Palette.ROCK_MID)
		_rect(img, x - 2, 31, 5, 1, Palette.ROCK_LIGHT)
		_rect(img, x - 2, 33, 4, 1, Palette.RUBY_LIGHT)
		_rect(img, x - 2, 35, 5, 1, Palette.ROCK_LIGHT)
	# Passadeira da porta ate' o balcao.
	_rect(img, 160, 106, 32, 62, Palette.RUBY_SHADE)
	_rect(img, 161, 106, 30, 61, Palette.SHOP_ROSE)
	_rect(img, 163, 106, 1, 59, Palette.HUD_PAPER_LIGHT)
	_rect(img, 188, 106, 1, 59, Palette.HUD_PAPER_LIGHT)
	_rect(img, 163, 164, 26, 1, Palette.HUD_PAPER_LIGHT)
	_heart(img, 176, 140)
	# Tapete redondo sob o berco de cura.
	Base._ellipse(img, 72, 120, 36, 17, Palette.SHOP_ROSE)
	Base._ellipse(img, 72, 120, 33, 14, Palette.HUD_PAPER_LIGHT)
	Base._ellipse(img, 72, 120, 30, 12, Palette.RUBY_HIGHLIGHT)
	return img


## Recepcao: balcao branco curvo com coracao, sininho, ficha e flores.
static func hospital_counter() -> Image:
	var img := _image(Vector2i(76, 34))
	_rect(img, 2, 12, 72, 7, Palette.PETAL_WHITE)
	_rect(img, 1, 14, 74, 5, Palette.PETAL_WHITE)
	_rect(img, 1, 18, 74, 2, Palette.FLOWER_PINK)
	_rect(img, 2, 20, 72, 13, Palette.MUSHROOM_STEM)
	_rect(img, 2, 20, 72, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 2, 31, 72, 2, Palette.WET_GLINT)
	for x: int in [5, 51]:
		_rect(img, x, 22, 20, 8, Palette.MUSHROOM_STEM_SHADE)
		_rect(img, x + 1, 23, 18, 6, Palette.HUD_PAPER_LIGHT)
	_heart(img, 38, 26)
	_rect(img, 9, 11, 7, 3, Palette.GOLD)
	_rect(img, 10, 9, 5, 2, Palette.GOLD_LIGHT)
	_rect(img, 12, 8, 1, 1, Palette.GOLD_SHADE)
	_rect(img, 22, 13, 10, 5, Palette.SHOP_WOOD_MID)
	_rect(img, 23, 12, 8, 5, Palette.HUD_PAPER_LIGHT)
	_rect(img, 24, 14, 5, 1, Palette.BLUEBELL_DARK)
	_vase(img, 60, 14, [Palette.FLOWER_PINK, Palette.PETAL_WHITE, Palette.FLOWER_YELLOW])
	_outline(img)
	return img


## Leito com grade branca, travesseiro, manta e uma pata bordada.
static func hospital_bed() -> Image:
	var img := _image(Vector2i(28, 42))
	_rect(img, 1, 1, 26, 10, Palette.ROCK_LIGHT)
	_rect(img, 1, 1, 26, 2, Palette.PETAL_WHITE)
	for x in range(5, 25, 5):
		_rect(img, x, 4, 2, 6, Palette.ROCK_MID)
	_rect(img, 1, 9, 26, 28, Palette.ROCK_MID)
	_rect(img, 3, 8, 22, 28, Palette.PETAL_WHITE)
	_rect(img, 6, 9, 16, 7, Palette.HUD_PAPER_LIGHT)
	_rect(img, 6, 15, 16, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 3, 18, 22, 3, Palette.HUD_PAPER_LIGHT)
	_rect(img, 3, 21, 22, 15, Palette.C_OVERALL_LIGHT)
	_rect(img, 3, 21, 22, 1, Palette.BLUEBELL_DARK)
	_rect(img, 22, 22, 3, 14, Palette.C_OVERALL)
	_paw(img, 13, 31, Palette.PETAL_WHITE)
	_rect(img, 1, 36, 26, 4, Palette.ROCK_LIGHT)
	_rect(img, 1, 36, 26, 1, Palette.PETAL_WHITE)
	for x: int in [2, 23]:
		_rect(img, x, 40, 3, 1, Palette.ROCK_OUTLINE)
	_outline(img)
	return img


## Armario de vidro com remedios e pocoes.
static func medicine_cabinet() -> Image:
	var img := _image(Vector2i(34, 48))
	_rect(img, 1, 5, 32, 42, Palette.PETAL_WHITE)
	_rect(img, 0, 3, 34, 3, Palette.FLOWER_PINK)
	_rect(img, 3, 8, 28, 26, Palette.BLUEBELL_DARK)
	for row in 3:
		var base := 16 + row * 9
		_rect(img, 3, base, 28, 1, Palette.HUD_PAPER_LIGHT)
		for k in 5:
			var c: Color = [Palette.RUBY_BODY, Palette.ELEM_WATER, Palette.LEAF_HIGHLIGHT, Palette.GOLD_LIGHT][(k + row * 3) % 4]
			var h := 4 + (k + row) % 2
			_rect(img, 5 + k * 5, base - h, 4, h, c)
			_rect(img, 5 + k * 5, base - h, 1, h - 1, Palette.PETAL_WHITE)
			_rect(img, 6 + k * 5, base - h - 1, 2, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 16, 7, 2, 28, Palette.PETAL_WHITE)
	_rect(img, 14, 20, 1, 4, Palette.GOLD)
	_rect(img, 19, 20, 1, 4, Palette.GOLD)
	for x: int in [3, 18]:
		_rect(img, x, 36, 13, 8, Palette.MUSHROOM_STEM_SHADE)
		_rect(img, x + 1, 37, 11, 6, Palette.MUSHROOM_STEM)
		_rect(img, x + 5, 39, 3, 1, Palette.GOLD_SHADE)
	_outline(img)
	return img


## Pia com espelho e toalha.
static func hospital_sink() -> Image:
	var img := _image(Vector2i(28, 48))
	_rect(img, 5, 1, 18, 18, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 6, 2, 16, 16, Palette.WET_GLINT)
	for k in 6:
		_rect(img, 8 + k, 12 - k, 2, 1, Palette.PETAL_WHITE)
	_rect(img, 1, 27, 26, 5, Palette.PETAL_WHITE)
	_rect(img, 5, 28, 18, 3, Palette.WET_GLINT)
	_rect(img, 13, 22, 2, 6, Palette.ROCK_MID)
	_rect(img, 13, 22, 5, 2, Palette.ROCK_LIGHT)
	_rect(img, 2, 32, 24, 14, Palette.MUSHROOM_STEM)
	_rect(img, 2, 32, 24, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 13, 34, 1, 11, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 4, 32, 7, 8, Palette.FLOWER_PINK)
	_rect(img, 4, 37, 7, 1, Palette.PETAL_WHITE)
	_rect(img, 22, 23, 3, 4, Palette.TITLE_AURORA)
	_rect(img, 23, 21, 1, 2, Palette.ROCK_MID)
	_outline(img)
	return img


## Berco de cura: ninho acolchoado num pedestal, com cupula de luz.
static func healing_cradle() -> Image:
	var img := _image(Vector2i(46, 44))
	# Cupula de vidro.
	Base._ellipse(img, 23, 18, 18, 16, Palette.WET_GLINT)
	Base._ellipse(img, 23, 19, 16, 14, Palette.TITLE_SNOW)
	for k in 7:
		_rect(img, 10 + k / 2, 18 - k, 2, 1, Palette.PETAL_WHITE)
	# Almofada e um Lumonzinho dormindo.
	Base._ellipse(img, 23, 27, 16, 6, Palette.RUBY_BODY)
	Base._ellipse(img, 23, 25, 15, 5, Palette.FLOWER_PINK)
	Base._ellipse(img, 23, 23, 8, 5, Palette.CARROT_LIGHT)
	Base._ellipse(img, 22, 22, 6, 3, Palette.SEED)
	_rect(img, 27, 16, 3, 3, Palette.CARROT_LIGHT)
	_rect(img, 18, 17, 3, 2, Palette.CARROT_LIGHT)
	_rect(img, 25, 22, 2, 1, Palette.INK_DARK)
	_rect(img, 29, 22, 1, 1, Palette.INK_DARK)
	# Pedestal com o painel do coracao.
	_rect(img, 4, 30, 38, 4, Palette.PETAL_WHITE)
	_rect(img, 4, 33, 38, 1, Palette.FLOWER_PINK)
	_rect(img, 7, 34, 32, 8, Palette.MUSHROOM_STEM)
	_rect(img, 10, 35, 9, 5, Palette.TITLE_SKY_MID)
	_rect(img, 11, 37, 7, 1, Palette.TITLE_AURORA)
	_rect(img, 14, 36, 1, 3, Palette.TITLE_AURORA)
	for k in 3:
		_rect(img, 24 + k * 4, 36, 2, 2, [Palette.RUBY_LIGHT, Palette.GOLD_LIGHT, Palette.LEAF_HIGHLIGHT][k])
	_rect(img, 7, 41, 32, 1, Palette.MUSHROOM_STEM_SHADE)
	_outline(img)
	return img


## Sofa da espera.
static func waiting_sofa() -> Image:
	var img := _image(Vector2i(50, 28))
	_rect(img, 3, 2, 44, 14, Palette.BLUEBELL_DARK)
	for x: int in [4, 26]:
		_rect(img, x, 3, 20, 11, Palette.BLUEBELL_MID)
		_rect(img, x, 3, 20, 1, Palette.BLUEBELL_LIGHT)
		_rect(img, x, 14, 20, 6, Palette.BLUEBELL_LIGHT)
	_rect(img, 4, 20, 42, 5, Palette.BLUEBELL_DARK)
	for x: int in [1, 45]:
		_rect(img, x, 10, 4, 15, Palette.BLUEBELL_MID)
		_rect(img, x, 10, 4, 2, Palette.BLUEBELL_LIGHT)
	_rect(img, 7, 8, 8, 7, Palette.FLOWER_PINK)
	_rect(img, 7, 14, 8, 1, Palette.RUBY_BODY)
	_rect(img, 35, 8, 8, 7, Palette.HUD_PAPER_LIGHT)
	for x: int in [4, 43]:
		_rect(img, x, 25, 3, 2, Palette.SHOP_WOOD_DEEP)
	_outline(img)
	return img


## Mesinha da espera com revistas e um vaso.
static func waiting_table() -> Image:
	var img := _image(Vector2i(22, 24))
	_rect(img, 1, 10, 20, 5, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 14, 20, 2, Palette.SHOP_WOOD_DARK)
	for x: int in [3, 17]:
		_rect(img, x, 16, 2, 7, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 10, 7, 4, Palette.C_OVERALL_LIGHT)
	_rect(img, 4, 9, 7, 4, Palette.HUD_PAPER_LIGHT)
	_rect(img, 5, 10, 4, 2, Palette.RUBY_LIGHT)
	_vase(img, 14, 11, [Palette.FLOWER_YELLOW, Palette.PETAL_WHITE, Palette.FLOWER_YELLOW])
	_outline(img)
	return img


## Biombo de tres folhas.
static func folding_screen() -> Image:
	var img := _image(Vector2i(40, 38))
	for k in 3:
		var x := 1 + k * 13
		var y := 1 + (k % 2) * 2
		_rect(img, x, y, 12, 32, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 1, y + 2, 10, 26, Palette.HUD_PAPER_LIGHT)
		for sx in range(x + 2, x + 11, 3):
			_rect(img, sx, y + 2, 1, 26, Palette.RUBY_HIGHLIGHT)
		_rect(img, x + 1, y + 26, 10, 2, Palette.SHOP_ROSE)
		_rect(img, x, y + 32, 2, 3, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 10, y + 32, 2, 3, Palette.SHOP_WOOD_DARK)
	_outline(img)
	return img


## Carrinho com bandeja, curativos e frascos.
static func medicine_cart() -> Image:
	var img := _image(Vector2i(32, 30))
	_rect(img, 1, 10, 30, 3, Palette.ROCK_LIGHT)
	_rect(img, 1, 10, 30, 1, Palette.PETAL_WHITE)
	_rect(img, 1, 21, 30, 3, Palette.ROCK_LIGHT)
	for x: int in [2, 28]:
		_rect(img, x, 13, 2, 13, Palette.ROCK_MID)
		_rect(img, x, 26, 2, 3, Palette.ROCK_OUTLINE)
	_bottle(img, 4, 10, Palette.RUBY_BODY)
	_bottle(img, 10, 10, Palette.ELEM_WATER)
	_rect(img, 17, 5, 11, 5, Palette.PETAL_WHITE)
	_rect(img, 17, 9, 11, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 21, 7, 3, 1, Palette.LEAF_MID)
	_rect(img, 22, 6, 1, 3, Palette.LEAF_MID)
	for k in 3:
		_rect(img, 6 + k * 7, 17, 6, 4, [Palette.HUD_PAPER_LIGHT, Palette.FLOWER_PINK, Palette.WET_GLINT][k])
		_rect(img, 8 + k * 7, 18, 2, 2, Palette.MUSHROOM_STEM_SHADE)
	_outline(img)
	return img


# ---------------------------------------------------------------- centro de pesquisa

static func lab_room() -> Image:
	var img := _room_frame()
	Base._floor(img, FLOOR, [[110, 62, 40, 104], [226, 62, 34, 80]])
	Base._floor(img, DOOR, [])
	_doorstep(img, Palette.SHOP_FLOOR_DARK, Palette.SHOP_WOOD_DARK, Palette.SHOP_WOOD_DEEP)
	# Papel de parede azul com estrelinhas, sanca de latao e lambril de madeira.
	_rect(img, 24, 16, 304, 44, Palette.TITLE_MOUNT_MID_LIGHT)
	for row in 3:
		for x in range(30 + (row % 2) * 9, 328, 18):
			_rect(img, x, 24 + row * 8, 1, 1, Palette.BLUEBELL_LIGHT)
	_rect(img, 24, 16, 304, 3, Palette.SHOP_WOOD_DARK)
	_rect(img, 24, 19, 304, 1, Palette.GOLD_SHADE)
	_wainscot(img, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.GOLD_AMBER)
	_chalkboard(img, 148, 22)
	_region_map(img, 106, 23)
	# Folhas prensadas em quadrinhos.
	for k in 3:
		var at := Vector2i(212, 23) + Vector2i([0, 12, 0][k], [0, 0, 12][k])
		_rect(img, at.x, at.y, 10, 10, Palette.SHOP_WOOD_DEEP)
		_rect(img, at.x + 1, at.y + 1, 8, 8, Palette.HUD_PAPER_LIGHT)
		_rect(img, at.x + 4, at.y + 2, 2, 6, [Palette.LEAF_MID, Palette.LITTER_LEAF_RUST, Palette.LEAF_HIGHLIGHT][k])
		_rect(img, at.x + 3, at.y + 3, 4, 3, [Palette.LEAF_MID, Palette.LITTER_LEAF_RUST, Palette.LEAF_HIGHLIGHT][k])
	_disc(img, 229, 40, 4, Palette.GOLD_SHADE)
	_disc(img, 229, 40, 3, Palette.HUD_PAPER_LIGHT)
	_rect(img, 229, 38, 1, 3, Palette.INK_DARK)
	_rect(img, 229, 40, 2, 1, Palette.INK_DARK)
	# Tapete redondo com uma rosa dos ventos.
	for ring: Array in [[0, Palette.TITLE_SKY_MID], [2, Palette.GOLD], [3, Palette.TITLE_MOUNT_MID_LIGHT], [16, Palette.TITLE_SKY_MID]]:
		Base._ellipse(img, 176, 136, 44 - int(ring[0]), 20 - int(ring[0]) * 20 / 44, ring[1])
	for i in 13:
		var half := (12 - i) / 4
		_rect(img, 176 - half, 136 - i, half * 2 + 1, 1, Palette.GOLD_LIGHT)
		_rect(img, 176 - half, 136 + i, half * 2 + 1, 1, Palette.GOLD)
	for i in 25:
		var half := (24 - i) / 9
		_rect(img, 176 - i, 136 - half, 1, half * 2 + 1, Palette.GOLD_LIGHT)
		_rect(img, 176 + i, 136 - half, 1, half * 2 + 1, Palette.GOLD)
	_disc(img, 176, 136, 2, Palette.HUD_PAPER_LIGHT)
	return img


static func _chalkboard(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 58, 23, Palette.SHOP_WOOD_LIGHT)
	_rect(img, x + 1, y + 21, 56, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, x + 2, y + 2, 54, 18, Palette.LEAF_OUTLINE)
	# Lumon desenhado a giz, setas, notas e um grafico.
	var chalk := Palette.MUSHROOM_STEM
	for r: Rect2i in [Rect2i(6, 8, 1, 7), Rect2i(16, 8, 1, 7), Rect2i(7, 7, 9, 1), Rect2i(7, 15, 9, 1), Rect2i(6, 4, 2, 4),
			Rect2i(15, 4, 2, 4), Rect2i(9, 10, 1, 2), Rect2i(13, 10, 1, 2), Rect2i(17, 13, 4, 1), Rect2i(21, 10, 1, 4),
			Rect2i(25, 6, 9, 1), Rect2i(25, 9, 7, 1), Rect2i(25, 12, 8, 1), Rect2i(25, 15, 5, 1), Rect2i(38, 5, 1, 12), Rect2i(38, 16, 14, 1)]:
		_rect(img, x + r.position.x, y + r.position.y, r.size.x, r.size.y, chalk)
	for k in 4:
		var h: int = [3, 5, 8, 10][k]
		_rect(img, x + 40 + k * 3, y + 16 - h, 2, h, [Palette.RUBY_LIGHT, Palette.ELEM_WATER, Palette.LEAF_HIGHLIGHT, Palette.GOLD_LIGHT][k])


static func _region_map(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 34, 20, Palette.SHOP_WOOD_DEEP)
	_rect(img, x + 1, y + 1, 32, 18, Palette.HUD_PAPER)
	_rect(img, x + 3, y + 3, 13, 9, Palette.LEAF_HIGHLIGHT)
	_rect(img, x + 5, y + 12, 16, 5, Palette.LEAF_MID)
	_rect(img, x + 16, y + 5, 3, 2, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, x + 19, y + 3, 11, 9, Palette.SHOP_FLOOR_SUN)
	_rect(img, x + 24, y + 13, 6, 4, Palette.C_OVERALL_LIGHT)
	for p: Vector2i in [Vector2i(9, 7), Vector2i(24, 7), Vector2i(12, 14)]:
		_rect(img, x + p.x, y + p.y, 2, 2, Palette.RUBY_BODY)
	for k in 5:
		_rect(img, x + 12 + k * 3, y + 8, 1, 1, Palette.RUBY_SHADE)


## Bancada da professora: microscopio, tubos de ensaio, caderno e luminaria.
static func lab_counter() -> Image:
	var img := _image(Vector2i(76, 38))
	_rect(img, 1, 17, 74, 7, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 17, 74, 1, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, 1, 23, 74, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 25, 70, 12, Palette.SHOP_WOOD_MID)
	for x: int in [5, 28, 51]:
		_rect(img, x, 26, 20, 4, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 32, 20, 4, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 1, 26, 18, 3, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 1, 32, 18, 3, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 8, 27, 4, 1, Palette.GOLD)
		_rect(img, x + 8, 33, 4, 1, Palette.GOLD)
	# Microscopio.
	_rect(img, 6, 17, 12, 3, Palette.ROCK_OUTLINE)
	_rect(img, 14, 8, 3, 10, Palette.ROCK_SLATE_DEEP)
	_rect(img, 8, 14, 7, 2, Palette.GOLD)
	_rect(img, 9, 4, 4, 9, Palette.ROCK_MID)
	_rect(img, 9, 4, 1, 9, Palette.ROCK_LIGHT)
	_rect(img, 8, 2, 6, 2, Palette.GOLD_LIGHT)
	_rect(img, 12, 7, 4, 2, Palette.ROCK_SLATE_DEEP)
	# Tubos num suporte.
	for k in 4:
		_rect(img, 23 + k * 4, 9, 3, 9, Palette.WET_GLINT)
		_rect(img, 23 + k * 4, 13, 3, 5, [Palette.RUBY_BODY, Palette.TITLE_AURORA, Palette.GOLD_LIGHT, Palette.ORE_VIOLET_MID][k])
	_rect(img, 22, 15, 17, 1, Palette.SHOP_WOOD_DEEP)
	_rect(img, 22, 19, 17, 2, Palette.SHOP_WOOD_DEEP)
	# Caderno aberto e luminaria.
	_rect(img, 43, 16, 14, 7, Palette.BLUEBELL_DARK)
	_rect(img, 44, 15, 12, 7, Palette.HUD_PAPER_LIGHT)
	_rect(img, 50, 15, 1, 7, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 45, 17, 4, 1, Palette.ROCK_VIOLET_DARK)
	_rect(img, 45, 19, 3, 1, Palette.ROCK_VIOLET_DARK)
	_rect(img, 52, 17, 3, 3, Palette.LEAF_MID)
	_rect(img, 64, 18, 7, 2, Palette.GOLD_SHADE)
	_rect(img, 67, 9, 1, 9, Palette.GOLD)
	_rect(img, 61, 5, 9, 4, Palette.LEAF_MID)
	_rect(img, 62, 4, 7, 1, Palette.LEAF_HIGHLIGHT)
	_rect(img, 62, 9, 7, 1, Palette.GOLD_BRIGHT)
	_outline(img)
	return img


## Estante alta de livros com a escadinha de correr.
static func lab_bookcase() -> Image:
	var img := _image(Vector2i(58, 54))
	_rect(img, 1, 5, 56, 48, Palette.SHOP_WOOD_DARK)
	_rect(img, 0, 3, 58, 3, Palette.SHOP_WOOD_LIGHT)
	var covers: Array[Color] = [Palette.BERRY, Palette.C_OVERALL, Palette.LEAF_MID, Palette.GOLD_SHADE,
		Palette.TITLE_AURORA_DIM, Palette.HUD_PAPER, Palette.ROCK_VIOLET_MID]
	for col in 2:
		var x := 3 + col * 27
		_rect(img, x, 8, 25, 43, Palette.SHOP_WOOD_DEEP)
		for row in 4:
			var base := 18 + row * 11
			_rect(img, x, base, 25, 1, Palette.SHOP_WOOD_LIGHT)
			for k in 8:
				var pick := (k * 3 + row * 5 + col * 2) % 9
				if pick == 8:
					continue
				var h := 7 + (k + row) % 3 - (1 if pick == 4 else 0)
				_rect(img, x + 1 + k * 3, base - h, 2, h, covers[pick % 7])
				_rect(img, x + 1 + k * 3, base - h + 2, 2, 1, Palette.GOLD_LIGHT)
	# Globo no lugar de alguns livros.
	_rect(img, 32, 31, 11, 9, Palette.SHOP_WOOD_DEEP)
	_disc(img, 37, 35, 3, Palette.C_OVERALL_LIGHT)
	_rect(img, 36, 33, 2, 3, Palette.LEAF_HIGHLIGHT)
	_rect(img, 35, 39, 5, 1, Palette.GOLD)
	# Escada.
	for x: int in [15, 25]:
		_rect(img, x, 7, 2, 46, Palette.SHOP_FLOOR_LIGHT)
	for y in range(13, 52, 7):
		_rect(img, 16, y, 9, 2, Palette.SHOP_FLOOR_SUN)
	_outline(img)
	return img


## Incubadora: cupula com um ovo de Lumon, manometro e luz quente.
static func lab_incubator() -> Image:
	var img := _image(Vector2i(34, 52))
	Base._ellipse(img, 17, 18, 13, 16, Palette.TITLE_AURORA_DIM)
	Base._ellipse(img, 17, 18, 12, 15, Palette.TITLE_AURORA)
	Base._ellipse(img, 17, 19, 10, 12, Palette.TITLE_SNOW)
	_rect(img, 4, 25, 26, 9, Palette.TITLE_SNOW)
	Base._ellipse(img, 17, 25, 6, 8, Palette.HUD_PAPER_LIGHT)
	for p: Vector2i in [Vector2i(14, 21), Vector2i(19, 24), Vector2i(15, 28), Vector2i(20, 19)]:
		_rect(img, p.x, p.y, 2, 2, Palette.TITLE_AURORA_DIM)
	_rect(img, 20, 27, 2, 5, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 8, 31, 18, 3, Palette.SEED_DARK)
	_rect(img, 7, 10, 2, 7, Palette.PETAL_WHITE)
	_rect(img, 14, 1, 6, 3, Palette.GOLD)
	_rect(img, 2, 34, 30, 3, Palette.GOLD)
	_rect(img, 2, 34, 30, 1, Palette.GOLD_LIGHT)
	_rect(img, 3, 37, 28, 12, Palette.ROCK_SLATE_DEEP)
	_disc(img, 10, 43, 4, Palette.GOLD_SHADE)
	_disc(img, 10, 43, 3, Palette.HUD_PAPER_LIGHT)
	_rect(img, 10, 41, 1, 3, Palette.RUBY_BODY)
	for k in 3:
		_rect(img, 18 + k * 4, 40, 2, 2, [Palette.RUBY_LIGHT, Palette.GOLD_LIGHT, Palette.TITLE_AURORA][k])
	_rect(img, 18, 45, 10, 1, Palette.ROCK_MID)
	_rect(img, 2, 49, 30, 2, Palette.GOLD_SHADE)
	_outline(img)
	return img


## Terrario: um pedacinho da floresta atras do vidro.
static func lab_terrarium() -> Image:
	var img := _image(Vector2i(46, 48))
	_rect(img, 1, 3, 44, 30, Palette.GOLD_SHADE)
	_rect(img, 1, 3, 44, 1, Palette.GOLD_LIGHT)
	_rect(img, 3, 5, 40, 26, Palette.WET_GLINT)
	_rect(img, 3, 25, 40, 6, Palette.SHOP_WOOD_DEEP)
	_rect(img, 3, 23, 40, 3, Palette.LEAF_MID)
	for k in 10:
		_rect(img, 4 + k * 4, 20 - (k * 3) % 5, 2, 5 + (k * 3) % 5, Palette.LEAF_LIGHT if k % 2 else Palette.LEAF_DARK)
	_rect(img, 11, 10, 3, 14, Palette.WOOD_MID)
	_disc(img, 12, 11, 5, Palette.LEAF_MID)
	_disc(img, 11, 10, 3, Palette.LEAF_HIGHLIGHT)
	for m: Vector2i in [Vector2i(25, 19), Vector2i(31, 21)]:
		_rect(img, m.x, m.y, 2, 4, Palette.MUSHROOM_STEM)
		_rect(img, m.x - 2, m.y - 2, 6, 3, Palette.MUSHROOM_CAP_LIGHT)
		_rect(img, m.x, m.y - 2, 1, 1, Palette.PETAL_WHITE)
	_rect(img, 37, 14, 2, 2, Palette.GOLD_BRIGHT)
	_rect(img, 28, 10, 2, 2, Palette.GOLD_BRIGHT)
	for k in 7:
		_rect(img, 36 - k, 7 + k, 2, 1, Palette.PETAL_WHITE)
	_rect(img, 2, 33, 42, 13, Palette.SHOP_WOOD_MID)
	_rect(img, 2, 33, 42, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [4, 24]:
		_rect(img, x, 36, 18, 8, Palette.SHOP_WOOD_DARK)
		_rect(img, x + 1, 37, 16, 6, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 8, 39, 2, 2, Palette.GOLD)
	_outline(img)
	return img


## Mesa com os quatro ninhos dos filhotes (um de cada elemento).
static func lab_nests() -> Image:
	var img := _image(Vector2i(64, 30))
	_rect(img, 1, 12, 62, 7, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 1, 18, 62, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 20, 58, 6, Palette.SHOP_WOOD_MID)
	for x: int in [4, 57]:
		_rect(img, x, 20, 3, 9, Palette.SHOP_WOOD_DARK)
	var eggs: Array[Array] = [[Palette.ELEM_FIRE, Palette.RUBY_BODY], [Palette.ELEM_WATER, Palette.C_OVERALL],
		[Palette.LEAF_HIGHLIGHT, Palette.LEAF_MID], [Palette.GOLD_BRIGHT, Palette.GOLD_AMBER]]
	for k in 4:
		var x := 9 + k * 15
		Base._ellipse(img, x, 8, 4, 6, eggs[k][0])
		_rect(img, x - 2, 5, 2, 3, Palette.PETAL_WHITE)
		_rect(img, x + 1, 7, 2, 2, eggs[k][1])
		_rect(img, x - 1, 10, 2, 1, eggs[k][1])
		Base._ellipse(img, x, 13, 6, 3, Palette.SEED_DARK)
		_rect(img, x - 5, 12, 11, 1, Palette.SEED)
		_rect(img, x - 3, 14, 3, 1, Palette.SEED)
		_rect(img, x - 3, 21, 7, 3, Palette.HUD_PAPER_LIGHT)
		_rect(img, x - 2, 22, 5, 1, eggs[k][1])
	_outline(img)
	return img


## Luneta de latao no tripe.
static func lab_telescope() -> Image:
	var img := _image(Vector2i(36, 42))
	for k in 18:
		_rect(img, 16 - k * 9 / 18, 22 + k, 2, 2, Palette.SHOP_WOOD_LIGHT)
		_rect(img, 18 + k * 9 / 18, 22 + k, 2, 2, Palette.SHOP_WOOD_MID)
	_rect(img, 17, 22, 2, 17, Palette.SHOP_WOOD_DARK)
	_rect(img, 15, 19, 6, 4, Palette.ROCK_OUTLINE)
	for k in 24:
		var y := 24 - k * 3 / 4
		_rect(img, 6 + k, y - 3, 2, 6, Palette.GOLD)
		_rect(img, 6 + k, y - 3, 2, 1, Palette.GOLD_BRIGHT)
		_rect(img, 6 + k, y + 2, 2, 1, Palette.GOLD_SHADE)
	_rect(img, 28, 2, 5, 9, Palette.GOLD_SHADE)
	_rect(img, 32, 3, 2, 7, Palette.ELEM_WATER)
	_rect(img, 2, 23, 5, 4, Palette.ROCK_SLATE_DEEP)
	_outline(img)
	return img


## Pilha de livros, rolos de mapa e uma caixa de amostras.
static func lab_samples() -> Image:
	var img := _image(Vector2i(38, 28))
	for r: Array in [[4, Palette.HUD_PAPER], [9, Palette.HUD_PAPER_LIGHT], [14, Palette.HUD_PAPER]]:
		_rect(img, r[0], 2 + int(r[0]) % 4, 4, 14, r[1])
		_rect(img, int(r[0]) + 1, 3 + int(r[0]) % 4, 2, 1, Palette.SHOP_WOOD_MID)
		_rect(img, r[0], 8, 4, 1, Palette.RUBY_BODY)
	_rect(img, 1, 13, 20, 14, Palette.SHOP_WOOD_MID)
	for y: int in [14, 19, 24]:
		_rect(img, 1, y, 20, 1, Palette.SHOP_WOOD_LIGHT)
		_rect(img, 1, y + 3, 20, 1, Palette.SHOP_WOOD_DARK)
	for b: Array in [[22, Palette.C_OVERALL], [18, Palette.BERRY], [14, Palette.LEAF_MID], [10, Palette.GOLD_SHADE]]:
		var shift := (int(b[0]) / 4) % 3
		_rect(img, 22 + shift, b[0], 13, 4, b[1])
		_rect(img, 23 + shift, int(b[0]) + 2, 12, 1, Palette.HUD_PAPER_LIGHT)
	_outline(img)
	return img


# ---------------------------------------------------------------- fachadas

## Hospital: telhado rosa com um frontao branco (o coracao), janelas com
## cortina e floreira, toldo sobre a porta de vidro e canteiros na frente.
static func hospital_facade() -> Image:
	var img := _image(FACADE_SIZE)
	_roof(img, 14, 54, 12, Palette.RUBY_BODY, Palette.RUBY_LIGHT, Palette.RUBY_SHADE)
	# Frontao central.
	for y in range(9, 55):
		var half := mini((y - 9) * 2 + 1, 30)
		_rect(img, 56 - half - 2, y, half * 2 + 4, 1, Palette.RUBY_SHADE)
		_rect(img, 56 - half, y, half * 2, 1, Palette.PETAL_WHITE)
	_rect(img, 26, 54, 60, 2, Palette.PETAL_WHITE)
	for y in range(26, 54, 6):
		_rect(img, 26, y, 60, 1, Palette.MUSHROOM_STEM)
	_disc(img, 56, 26, 9, Palette.RUBY_SHADE)
	_disc(img, 56, 26, 8, Palette.HUD_PAPER_LIGHT)
	_heart(img, 56, 26)
	# Placa do nome (Label na cena).
	_rect(img, 30, 38, 52, 12, Palette.RUBY_SHADE)
	_rect(img, 31, 39, 50, 10, Palette.HUD_PAPER_LIGHT)
	_rect(img, 31, 48, 50, 1, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 1, 54, 26, 2, Palette.RUBY_SHADE)
	_rect(img, 85, 54, 26, 2, Palette.RUBY_SHADE)
	# Paredes brancas e lambril azul-claro.
	_rect(img, 5, 56, 102, 44, Palette.PETAL_WHITE)
	_rect(img, 5, 56, 102, 2, Palette.MUSHROOM_STEM_SHADE)
	_rect(img, 5, 86, 102, 14, Palette.WET_GLINT)
	for x in range(9, 107, 5):
		_rect(img, x, 88, 1, 12, Palette.ROCK_MID)
	_rect(img, 5, 85, 102, 2, Palette.FLOWER_PINK)
	for x: int in [5, 104]:
		_rect(img, x, 56, 3, 44, Palette.HUD_PAPER_LIGHT)
		_rect(img, x + 2, 56, 1, 44, Palette.MUSHROOM_STEM_SHADE)
	# Janelas.
	for x: int in [13, 79]:
		_rect(img, x, 61, 20, 18, Palette.RUBY_SHADE)
		_rect(img, x + 1, 62, 18, 16, Palette.HUD_PAPER_LIGHT)
		_rect(img, x + 2, 63, 16, 14, Palette.GOLD_LIGHT)
		_rect(img, x + 2, 63, 4, 11, Palette.FLOWER_PINK)
		_rect(img, x + 14, 63, 4, 11, Palette.FLOWER_PINK)
		_rect(img, x + 2, 63, 16, 2, Palette.SHOP_ROSE)
		_rect(img, x + 9, 63, 2, 14, Palette.HUD_PAPER_LIGHT)
		_rect(img, x - 1, 79, 22, 4, Palette.SHOP_WOOD_MID)
		for k in 5:
			_rect(img, x + k * 4, 77 - k % 2, 4, 3, Palette.LEAF_MID)
			_rect(img, x + 1 + k * 4, 76 - k % 2, 2, 2, [Palette.PETAL_WHITE, Palette.RUBY_LIGHT][k % 2])
	# Toldo e porta dupla de vidro.
	_rect(img, 43, 67, 26, 33, Palette.ROCK_SLATE_DEEP)
	for x: int in [44, 57]:
		_rect(img, x, 68, 11, 32, Palette.ELEM_WATER)
		_rect(img, x, 90, 11, 10, Palette.PETAL_WHITE)
		_rect(img, x + 1, 74, 2, 10, Palette.PETAL_WHITE)
		_rect(img, x + 4, 72, 1, 8, Palette.WET_GLINT)
	_rect(img, 53, 82, 1, 6, Palette.GOLD)
	_rect(img, 58, 82, 1, 6, Palette.GOLD)
	for x in range(39, 73):
		var stripe: Color = Palette.FLOWER_PINK if ((x - 39) / 5) % 2 == 0 else Palette.PETAL_WHITE
		_rect(img, x, 60, 1, 10 if ((x - 39) % 5) in [1, 2, 3] else 9, stripe)
	_rect(img, 39, 60, 34, 1, Palette.RUBY_SHADE)
	# Canteiros e alicerce.
	for x0: int in [8, 76]:
		for k in 7:
			_rect(img, x0 + k * 4, 95 - k % 2, 4, 6, Palette.LEAF_MID if k % 2 else Palette.LEAF_LIGHT)
			_rect(img, x0 + 1 + k * 4, 94 + k % 3, 2, 2, [Palette.FLOWER_PINK, Palette.FLOWER_YELLOW, Palette.PETAL_WHITE][k % 3])
	_foundation(img, 41, 30)
	_ink_outline(img)
	return img


## Centro de Pesquisa: paredes claras com madeira, telhado azul-esverdeado e um
## observatorio de latao com a luneta saindo da cupula.
static func lab_facade() -> Image:
	var img := _image(FACADE_SIZE)
	_roof(img, 26, 56, 10, Palette.TITLE_MOUNT_MID_LIGHT, Palette.C_OVERALL_LIGHT, Palette.TITLE_MOUNT_MID)
	# Cupula.
	Base._ellipse(img, 56, 26, 21, 17, Palette.GOLD_SHADE)
	Base._ellipse(img, 55, 26, 19, 15, Palette.GOLD)
	Base._ellipse(img, 50, 21, 9, 8, Palette.GOLD_LIGHT)
	for x: int in [44, 67]:
		_rect(img, x, 15, 1, 20, Palette.GOLD_SHADE)
	_rect(img, 53, 10, 8, 24, Palette.TITLE_SKY_MID)
	for k in 13:
		_rect(img, 56 + k, 20 - k, 5, 5, Palette.ROCK_LIGHT)
		_rect(img, 56 + k, 24 - k, 5, 1, Palette.ROCK_DARK)
	_rect(img, 69, 5, 5, 7, Palette.ROCK_SLATE_DEEP)
	_rect(img, 71, 6, 3, 5, Palette.ELEM_WATER)
	_rect(img, 33, 35, 46, 9, Palette.HUD_PAPER)
	_rect(img, 32, 34, 48, 2, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 32, 43, 48, 2, Palette.SHOP_WOOD_DARK)
	for x in range(38, 75, 8):
		_rect(img, x, 37, 4, 5, Palette.GOLD_LIGHT)
		_rect(img, x, 37, 4, 1, Palette.SHOP_WOOD_DARK)
	_rect(img, 1, 55, 110, 2, Palette.SHOP_WOOD_MID)
	# Paredes com vigas.
	_rect(img, 5, 57, 102, 43, Palette.HUD_PAPER)
	_rect(img, 5, 57, 102, 2, Palette.HUD_PAPER_SHADE)
	_rect(img, 5, 88, 102, 12, Palette.SHOP_WOOD_MID)
	for x in range(9, 107, 5):
		_rect(img, x, 89, 1, 11, Palette.SHOP_WOOD_DARK)
	_rect(img, 5, 87, 102, 2, Palette.SHOP_WOOD_LIGHT)
	for x: int in [5, 36, 73, 104]:
		_rect(img, x, 57, 3, 43, Palette.SHOP_WOOD_MID)
		_rect(img, x, 57, 1, 43, Palette.SHOP_WOOD_LIGHT)
	# Janelas em arco: frascos de um lado, plantas do outro.
	for w in 2:
		var x := 12 + w * 68
		_rect(img, x + 2, 61, 16, 2, Palette.SHOP_WOOD_DEEP)
		_rect(img, x, 63, 20, 19, Palette.SHOP_WOOD_DEEP)
		_rect(img, x + 2, 63, 16, 17, Palette.TITLE_AURORA_DIM)
		_rect(img, x + 3, 64, 14, 8, Palette.TITLE_AURORA)
		_rect(img, x + 9, 63, 2, 17, Palette.SHOP_WOOD_DEEP)
		_rect(img, x - 1, 82, 22, 2, Palette.SHOP_WOOD_LIGHT)
		if w == 0:
			_bottle(img, x + 3, 80, Palette.RUBY_BODY)
			_bottle(img, x + 12, 80, Palette.GOLD_LIGHT)
		else:
			for k in 4:
				var lx: int = [2, 5, 11, 14][k]
				_rect(img, x + lx, 73 + k % 2, 3, 7, Palette.LEAF_MID)
				_rect(img, x + lx, 73 + k % 2, 1, 6, Palette.LEAF_HIGHLIGHT)
	# Placa (Label na cena) e porta.
	_rect(img, 35, 59, 42, 11, Palette.SHOP_WOOD_DEEP)
	_rect(img, 36, 60, 40, 9, Palette.SHOP_FLOOR_SUN)
	_rect(img, 36, 68, 40, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 46, 72, 20, 28, Palette.SHOP_WOOD_DEEP)
	_rect(img, 47, 73, 18, 27, Palette.TITLE_AURORA_DIM)
	_rect(img, 49, 75, 14, 10, Palette.TITLE_MOUNT_MID)
	_rect(img, 50, 76, 12, 8, Palette.GOLD_LIGHT)
	_rect(img, 55, 76, 2, 8, Palette.TITLE_MOUNT_MID)
	_rect(img, 49, 88, 14, 8, Palette.TITLE_MOUNT_MID)
	_rect(img, 50, 89, 12, 6, Palette.TITLE_AURORA_DIM)
	_rect(img, 62, 86, 2, 2, Palette.GOLD_BRIGHT)
	for x: int in [41, 69]:
		_rect(img, x, 75, 3, 1, Palette.INK_DARK)
		_rect(img, x, 76, 3, 5, Palette.GOLD_BRIGHT)
		_rect(img, x, 81, 3, 1, Palette.INK_DARK)
	_foundation(img, 44, 24)
	_ink_outline(img)
	return img


# ---------------------------------------------------------------- helpers

static func _room_frame() -> Image:
	var img := _image(ROOM_SIZE)
	img.fill(Palette.INK_DARK)
	Base._frame(img, Rect2i(FLOOR.position.x, 16, FLOOR.size.x, 152), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	Base._frame(img, Rect2i(DOOR.position.x, 160, DOOR.size.x, 32), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	return img


static func _check_floor(img: Image, area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var tile := (x / 12 + y / 12) % 2
			var color: Color = Palette.HUD_PAPER_LIGHT if tile == 0 else Palette.MUSHROOM_STEM
			if x % 12 == 11 or y % 12 == 11:
				color = Palette.ELEM_NORMAL
			elif tile == 0 and x % 12 == 1 and y % 12 in [1, 2, 3]:
				color = Palette.PETAL_WHITE
			img.set_pixel(x, y, color)


static func _doorstep(img: Image, a: Color, b: Color, c: Color) -> void:
	_rect(img, DOOR.position.x, 176, 32, 5, a)
	_rect(img, DOOR.position.x, 181, 32, 5, b)
	_rect(img, DOOR.position.x, 186, 32, 6, c)


static func _wainscot(img: Image, base: Color, seam: Color, rail: Color) -> void:
	Base._wainscot(img, FLOOR.position.x, 45, FLOOR.size.x, base, seam, rail)


static func _window(img: Image, x: int, curtain: Color, curtain_shade: Color) -> void:
	Base._window(img, x - 9, 23, Palette.HUD_PAPER_LIGHT)
	for cx: int in [x - 13, x + 8]:
		_rect(img, cx, 22, 5, 19, curtain_shade)
		_rect(img, cx + 1, 22, 2, 18, curtain)
	_rect(img, x - 15, 21, 30, 1, Palette.SHOP_WOOD_MID)


static func _board(img: Image, x: int, y: int, w: int, h: int, fill: Color) -> void:
	_rect(img, x, y, w, h, Palette.SHOP_WOOD_MID)
	_rect(img, x + 1, y + 1, w - 2, h - 2, fill)


static func _heart(img: Image, cx: int, cy: int) -> void:
	_rect(img, cx - 4, cy - 3, 3, 1, Palette.RUBY_BODY)
	_rect(img, cx + 1, cy - 3, 3, 1, Palette.RUBY_BODY)
	for i in 5:
		var half: int = [5, 5, 4, 3, 1][i]
		_rect(img, cx - half, cy - 2 + i, half * 2, 1, Palette.RUBY_BODY)
	_rect(img, cx - 4, cy - 2, 2, 1, Palette.RUBY_LIGHT)


static func _paw(img: Image, cx: int, cy: int, color: Color) -> void:
	_rect(img, cx - 2, cy, 5, 3, color)
	_rect(img, cx - 1, cy - 1, 3, 1, color)
	for p: Vector2i in [Vector2i(-4, -2), Vector2i(-2, -4), Vector2i(1, -4), Vector2i(3, -2)]:
		_rect(img, cx + p.x, cy + p.y, 2, 2, color)


static func _vase(img: Image, x: int, base: int, flowers: Array) -> void:
	for k in 3:
		_rect(img, x + k * 2, base - 8 + (k + 1) % 2, 1, 5, Palette.LEAF_MID)
		_rect(img, x - 1 + k * 2 + k / 2, base - 10 + (k + 1) % 2 * 2, 3, 3, flowers[k])
	_rect(img, x, base - 4, 5, 5, Palette.BLUEBELL_MID)
	_rect(img, x, base - 4, 1, 4, Palette.BLUEBELL_LIGHT)


static func _foundation(img: Image, step_x: int, step_w: int) -> void:
	_rect(img, 3, 100, 106, 3, Palette.ROCK_MID)
	_rect(img, 3, 100, 106, 1, Palette.ROCK_LIGHT)
	for x in range(9, 108, 12):
		_rect(img, x, 101, 1, 2, Palette.ROCK_DARK)
	_rect(img, step_x, 100, step_w, 3, Palette.ROCK_LIGHT)
	_rect(img, step_x, 102, step_w, 1, Palette.ROCK_DARK)


static func _roof(img: Image, top: int, bottom: int, inset: int, base: Color, light: Color, seam: Color) -> void:
	load("res://tools/town_art.gd").call("_roof", img, top, bottom, inset, base, light, seam)


static func _ink_outline(img: Image) -> void:
	_outline(img, Palette.INK_DARK)


static func _image(size: Vector2i) -> Image:
	return Base._image(size)


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	Base._rect(img, x, y, w, h, color)


static func _disc(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	Base._disc(img, cx, cy, r, color)


static func _bottle(img: Image, x: int, base: int, liquid: Color) -> void:
	Base._bottle(img, x, base, liquid)


static func _outline(img: Image, color: Color = Palette.SHOP_PLUM) -> void:
	Base._outline(img, color)
