extends RefCounted
## Arte da cidade (2026-12-20): casas dos moradores (a cabana com o telhado em
## outras cores), a venda, o hospital, moveis dos interiores (balcao,
## prateleiras, vaso), o poco da praca, a pocao e os moradores (a folha do
## jogador com outras cores de cabelo, roupa e pele).
##
## So' cores da paleta (Palette). Gravado por tools/generate_town.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const CabinArt := preload("res://tools/cabin_art.gd")

const SHOP_SIZE := Vector2i(112, 88)
const HOSPITAL_SIZE := Vector2i(112, 96)
const COUNTER_SIZE := Vector2i(64, 24)
const SHELF_SIZE := Vector2i(32, 32)
const PLANT_SIZE := Vector2i(16, 24)
const WELL_SIZE := Vector2i(32, 40)

## Telhados das casas: [base, faixa clara, emenda escura].
const HOUSE_ROOFS: Array = [
	[Palette.C_OVERALL, Palette.C_OVERALL_LIGHT, Palette.C_OVERALL_SHADE],
	[Palette.BLUEBELL_MID, Palette.BLUEBELL_LIGHT, Palette.BLUEBELL_DARK],
	[Palette.GOLD_SHADE, Palette.GOLD, Palette.WOOD_SHADE],
]

## Moradores: troca de cores sobre a folha do jogador.
## Chaves: hair, hair_dark, shirt, shirt_dark, overall, overall_dark,
## overall_light e (opcional) skin, skin_dark.
const NPCS := {
	&"lauro": {"hair": Palette.ROCK_LIGHT, "hair_dark": Palette.ROCK_MID,
		"shirt": Palette.LEAF_MID, "shirt_dark": Palette.LEAF_DARK,
		"overall": Palette.WOOD_MID, "overall_dark": Palette.WOOD_SHADE, "overall_light": Palette.WOOD_LIGHT},
	&"clara": {"hair": Palette.FLOWER_PINK, "hair_dark": Palette.RUBY_BODY,
		"shirt": Palette.RUBY_LIGHT, "shirt_dark": Palette.RUBY_BODY,
		"overall": Palette.MUSHROOM_STEM, "overall_dark": Palette.MUSHROOM_STEM_SHADE, "overall_light": Palette.PETAL_WHITE},
	&"rosa": {"hair": Palette.GOLD, "hair_dark": Palette.GOLD_SHADE,
		"shirt": Palette.FLOWER_PINK, "shirt_dark": Palette.RUBY_BODY,
		"overall": Palette.BLUEBELL_MID, "overall_dark": Palette.BLUEBELL_DARK, "overall_light": Palette.BLUEBELL_LIGHT},
	&"tito": {"hair": Palette.WOOD_DEEP, "hair_dark": Palette.INK_DARK,
		"shirt": Palette.CARROT_ORANGE, "shirt_dark": Palette.CARROT_DARK,
		"overall": Palette.LEAF_MID, "overall_dark": Palette.LEAF_DARK, "overall_light": Palette.LEAF_LIGHT,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	&"bento": {"hair": Palette.CARROT_DARK, "hair_dark": Palette.BARK_BROWN,
		"shirt": Palette.GOLD, "shirt_dark": Palette.GOLD_SHADE,
		"overall": Palette.ROCK_MID, "overall_dark": Palette.ROCK_DARK, "overall_light": Palette.ROCK_LIGHT},
	# Pesquisadora do centro de pesquisa (2026-12-20): jaleco branco.
	&"iara": {"hair": Palette.WOOD_DEEP, "hair_dark": Palette.INK_DARK,
		"shirt": Palette.BLUEBELL_MID, "shirt_dark": Palette.BLUEBELL_DARK,
		"overall": Palette.PETAL_WHITE, "overall_dark": Palette.MUSHROOM_STEM_SHADE, "overall_light": Palette.PETAL_WHITE},
	&"lia": {"hair": Palette.C_BAND, "hair_dark": Palette.SOIL_EDGE,
		"shirt": Palette.PETAL_WHITE, "shirt_dark": Palette.MUSHROOM_STEM_SHADE,
		"overall": Palette.CARROT_ORANGE, "overall_dark": Palette.CARROT_DARK, "overall_light": Palette.CARROT_LIGHT,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	&"joca": {"hair": Palette.PETAL_WHITE, "hair_dark": Palette.ROCK_LIGHT,
		"shirt": Palette.BLUEBELL_MID, "shirt_dark": Palette.BLUEBELL_DARK,
		"overall": Palette.WOOD_SHADE, "overall_dark": Palette.WOOD_DEEP, "overall_light": Palette.WOOD_MID},
}

## Cores da folha do jogador (player_sheet.png) que viram as do morador.
const PLAYER_KEYS := {
	"hair": Palette.C_HAIR, "hair_dark": Palette.C_HAIR_DARK,
	"shirt": Palette.BERRY, "shirt_dark": Palette.C_BAND,
	"overall": Palette.C_OVERALL, "overall_dark": Palette.C_OVERALL_SHADE, "overall_light": Palette.C_OVERALL_LIGHT,
	"skin": Palette.C_SKIN, "skin_dark": Palette.C_SKIN_SHADE,
}


# ---------------------------------------------------------------- casas

## Casa de morador: a cabana com o telhado de outra cor (variant 0..2).
static func house(variant: int) -> Image:
	var img := CabinArt.cabin()
	var roof: Array = HOUSE_ROOFS[posmod(variant, HOUSE_ROOFS.size())]
	# So' a area do telhado (a floreira tambem usa a cor das telhas claras).
	_swap(img, Rect2i(0, CabinArt.ROOF_TOP, CabinArt.CABIN_SIZE.x, CabinArt.ROOF_BOTTOM - CabinArt.ROOF_TOP),
		{Palette.C_BAND: roof[0], Palette.BERRY: roof[1], Palette.SOIL_EDGE: roof[2]})
	return img


## Centro de pesquisa (2026-12-20): a cabana com telhado de ardosia cinza e
## uma placa sobre a porta (o nome e' um Label na cena).
static func lab() -> Image:
	var img := CabinArt.cabin()
	_swap(img, Rect2i(0, CabinArt.ROOF_TOP, CabinArt.CABIN_SIZE.x, CabinArt.ROOF_BOTTOM - CabinArt.ROOF_TOP),
		{Palette.C_BAND: Palette.ROCK_MID, Palette.BERRY: Palette.ROCK_LIGHT, Palette.SOIL_EDGE: Palette.ROCK_DARK})
	_rect(img, 30, 49, 36, 10, Palette.WOOD_DEEP)
	_rect(img, 31, 50, 34, 8, Palette.WOOD_LIGHT)
	_rect(img, 31, 57, 34, 1, Palette.WOOD_MID)
	for p in [Vector2i(32, 51), Vector2i(63, 51)]:
		_rect(img, p.x, p.y, 1, 1, Palette.GOLD)
	return img


## Telhado em trapezio de telhas (mesmo desenho da cabana, outra largura).
static func _roof(img: Image, top: int, bottom: int, inset_top: int, base: Color, light: Color, seam: Color) -> void:
	var w_img := img.get_width()
	for y in range(top, bottom):
		var inset := int(round(float(bottom - 1 - y) * inset_top / float(bottom - 1 - top)))
		var x0 := 1 + inset
		var w := w_img - 2 - inset * 2
		var band := (y - top) % 5
		var color := base
		if band == 0:
			color = light
		elif band == 4:
			color = seam
		_rect(img, x0, y, w, 1, color)
		if band != 4:
			var shift := 0 if ((y - top) / 5) % 2 == 0 else 4
			for x in range(x0 + shift, x0 + w, 8):
				_rect(img, x, y, 1, 1, seam)
		_rect(img, x0, y, 1, 1, Palette.WOOD_DEEP)
		_rect(img, x0 + w - 1, y, 1, 1, Palette.WOOD_DEEP)
	var ridge := inset_top + 1
	_rect(img, ridge, top - 3, w_img - ridge * 2, 3, Palette.WOOD_DEEP)
	_rect(img, ridge + 1, top - 3, w_img - ridge * 2 - 2, 1, Palette.WOOD_MID)


## Venda: telhado verde, parede de reboco com vigas, toldo listrado sobre a
## vitrine (sacos de semente e cenouras), placa sobre a porta e caixotes.
static func shop() -> Image:
	var img := _image(SHOP_SIZE)
	_roof(img, 10, 44, 12, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_DARK)
	# Beiral.
	_rect(img, 1, 43, 110, 2, Palette.WOOD_SHADE)
	_rect(img, 5, 45, 102, 2, Palette.WOOD_DEEP)
	# Parede de reboco e vigas de madeira.
	_rect(img, 5, 47, 102, 37, Palette.HUD_PAPER)
	_rect(img, 5, 47, 102, 1, Palette.HUD_PAPER_LIGHT)
	_rect(img, 5, 80, 102, 4, Palette.HUD_PAPER_SHADE)
	_rect(img, 96, 47, 11, 37, Palette.HUD_PAPER_SHADE)  # lado na sombra
	for x in [5, 60, 103]:
		_rect(img, x, 47, 4, 37, Palette.WOOD_MID)
		_rect(img, x, 47, 1, 37, Palette.WOOD_LIGHT)
		_rect(img, x + 3, 47, 1, 37, Palette.WOOD_SHADE)
	_rect(img, 5, 47, 102, 2, Palette.WOOD_MID)
	# Vitrine com mercadoria.
	_rect(img, 12, 58, 44, 20, Palette.WOOD_DEEP)
	_rect(img, 13, 59, 42, 18, Palette.GOLD_LIGHT)
	_rect(img, 13, 59, 14, 6, Palette.FLOWER_YELLOW)
	for bx in [15, 25, 35, 45]:
		_rect(img, bx, 68, 7, 8, Palette.SEED)
		_rect(img, bx, 68, 7, 1, Palette.SEED_DARK)
		_rect(img, bx + 5, 69, 2, 7, Palette.SEED_DARK)
		_rect(img, bx + 2, 71, 3, 2, Palette.LEAF_MID)
	for cx in [18, 30, 42]:
		_rect(img, cx, 63, 2, 4, Palette.CARROT_ORANGE)
		_rect(img, cx, 62, 2, 1, Palette.LEAF_LIGHT)
	_rect(img, 34, 59, 1, 18, Palette.WOOD_DEEP)
	_rect(img, 10, 78, 48, 2, Palette.WOOD_LIGHT)
	# Toldo listrado com borda recortada.
	for x in range(10, 58):
		var stripe: Color = Palette.CARROT_ORANGE if ((x - 10) / 4) % 2 == 0 else Palette.PETAL_WHITE
		var drop := 9 if ((x - 10) % 4) in [1, 2] else 8
		_rect(img, x, 50, 1, drop, stripe)
	_rect(img, 10, 50, 48, 1, Palette.CARROT_DARK)
	# Placa sobre a porta (o nome e' um Label na cena).
	_rect(img, 64, 49, 38, 10, Palette.WOOD_DEEP)
	_rect(img, 65, 50, 36, 8, Palette.WOOD_LIGHT)
	_rect(img, 65, 57, 36, 1, Palette.WOOD_MID)
	for p in [Vector2i(66, 51), Vector2i(99, 51)]:
		_rect(img, p.x, p.y, 1, 1, Palette.GOLD)
	# Porta.
	_rect(img, 72, 61, 18, 23, Palette.WOOD_DEEP)
	_rect(img, 73, 62, 16, 22, Palette.WOOD_SHADE)
	_rect(img, 75, 64, 12, 7, Palette.GOLD_LIGHT)
	_rect(img, 80, 64, 1, 7, Palette.WOOD_DEEP)
	_rect(img, 86, 75, 2, 2, Palette.GOLD)
	# Caixotes de cenoura ao lado da porta.
	for c in [Vector2i(92, 74)]:
		_rect(img, c.x, c.y, 12, 10, Palette.WOOD_MID)
		_rect(img, c.x, c.y, 12, 1, Palette.WOOD_LIGHT)
		_rect(img, c.x, c.y + 4, 12, 1, Palette.WOOD_SHADE)
		for k in 3:
			_rect(img, c.x + 1 + k * 4, c.y - 2, 3, 2, Palette.CARROT_ORANGE)
			_rect(img, c.x + 2 + k * 4, c.y - 3, 1, 1, Palette.LEAF_LIGHT)
	# Alicerce e degrau.
	_rect(img, 3, 84, 106, 3, Palette.ROCK_MID)
	_rect(img, 3, 84, 106, 1, Palette.ROCK_LIGHT)
	for x in range(9, 108, 12):
		_rect(img, x, 85, 1, 2, Palette.ROCK_DARK)
	_rect(img, 70, 84, 22, 3, Palette.ROCK_LIGHT)
	_rect(img, 70, 86, 22, 1, Palette.ROCK_DARK)
	CabinArt._outline(img)
	return img


## Hospital: telhado rosa, paredes claras, porta dupla de vidro, janelas
## azuladas e um coracao na placa redonda sobre a porta.
static func hospital() -> Image:
	var img := _image(HOSPITAL_SIZE)
	_roof(img, 10, 46, 12, Palette.RUBY_BODY, Palette.RUBY_LIGHT, Palette.RUBY_SHADE)
	_rect(img, 1, 45, 110, 2, Palette.RUBY_SHADE)
	_rect(img, 5, 47, 102, 2, Palette.WOOD_DEEP)
	# Paredes.
	_rect(img, 5, 49, 102, 43, Palette.PETAL_WHITE)
	_rect(img, 5, 49, 102, 1, Palette.HUD_PAPER_LIGHT)
	_rect(img, 96, 49, 11, 43, Palette.MUSHROOM_STEM)
	_rect(img, 5, 86, 102, 6, Palette.MUSHROOM_STEM_SHADE)
	for y in [60, 74]:
		_rect(img, 5, y, 102, 1, Palette.MUSHROOM_STEM)
	# Faixa rosa na altura da porta.
	_rect(img, 5, 81, 102, 3, Palette.FLOWER_PINK)
	_rect(img, 5, 83, 102, 1, Palette.RUBY_BODY)
	# Janelas.
	for wx in [13, 83]:
		_rect(img, wx, 62, 16, 13, Palette.ROCK_DARK)
		_rect(img, wx + 1, 63, 14, 11, Palette.WET_GLINT)
		_rect(img, wx + 1, 63, 5, 4, Palette.PETAL_WHITE)
		_rect(img, wx + 8, 63, 1, 11, Palette.ROCK_DARK)
		_rect(img, wx + 1, 68, 14, 1, Palette.ROCK_DARK)
		_rect(img, wx - 1, 75, 18, 1, Palette.ROCK_LIGHT)
	# Placa redonda com coracao.
	_disc(img, 56, 56, 6, Palette.RUBY_SHADE)
	_disc(img, 56, 56, 5, Palette.PETAL_WHITE)
	for p in [Vector2i(53, 54), Vector2i(54, 54), Vector2i(57, 54), Vector2i(58, 54)]:
		_rect(img, p.x, p.y, 1, 1, Palette.RUBY_BODY)
	_rect(img, 52, 55, 9, 2, Palette.RUBY_BODY)
	_rect(img, 53, 57, 7, 1, Palette.RUBY_BODY)
	_rect(img, 54, 58, 5, 1, Palette.RUBY_BODY)
	_rect(img, 55, 59, 3, 1, Palette.RUBY_BODY)
	_rect(img, 56, 60, 1, 1, Palette.RUBY_BODY)
	_rect(img, 53, 55, 1, 1, Palette.RUBY_LIGHT)
	# Porta dupla de vidro.
	_rect(img, 44, 65, 24, 27, Palette.ROCK_DARK)
	for dx in [45, 57]:
		_rect(img, dx, 66, 10, 26, Palette.ELEM_WATER)
		_rect(img, dx, 66, 3, 10, Palette.WET_GLINT)
		_rect(img, dx + 1, 67, 1, 6, Palette.PETAL_WHITE)
	_rect(img, 55, 66, 2, 26, Palette.ROCK_MID)
	# Placa do nome (Label na cena) sobre o beiral.
	_rect(img, 30, 32, 52, 11, Palette.WOOD_DEEP)
	_rect(img, 31, 33, 50, 9, Palette.PETAL_WHITE)
	_rect(img, 31, 41, 50, 1, Palette.MUSHROOM_STEM)
	# Alicerce.
	_rect(img, 3, 92, 106, 3, Palette.ROCK_MID)
	_rect(img, 3, 92, 106, 1, Palette.ROCK_LIGHT)
	_rect(img, 42, 92, 28, 3, Palette.ROCK_LIGHT)
	_rect(img, 42, 94, 28, 1, Palette.ROCK_DARK)
	CabinArt._outline(img)
	return img


## Poco da praca: anel de pedra, agua e telhadinho de madeira.
static func well() -> Image:
	var img := _image(WELL_SIZE)
	# Telhado.
	for y in range(2, 10):
		var inset := 9 - y
		_rect(img, 2 + inset, y, 28 - inset * 2, 1, Palette.WOOD_MID if y % 3 else Palette.WOOD_LIGHT)
	_rect(img, 2, 10, 28, 2, Palette.WOOD_SHADE)
	# Postes e balde.
	_rect(img, 5, 12, 2, 14, Palette.WOOD_SHADE)
	_rect(img, 25, 12, 2, 14, Palette.WOOD_SHADE)
	_rect(img, 7, 14, 18, 1, Palette.WOOD_DEEP)
	_rect(img, 15, 15, 1, 5, Palette.ROCK_DARK)
	_rect(img, 13, 20, 5, 4, Palette.WOOD_MID)
	_rect(img, 13, 20, 5, 1, Palette.WOOD_LIGHT)
	# Anel de pedra com agua.
	_rect(img, 3, 26, 26, 12, Palette.ROCK_MID)
	_rect(img, 3, 26, 26, 2, Palette.ROCK_LIGHT)
	_rect(img, 6, 27, 20, 4, Palette.C_OVERALL_SHADE)
	_rect(img, 8, 28, 8, 1, Palette.ELEM_WATER)
	for x in range(5, 29, 6):
		_rect(img, x, 31, 1, 7, Palette.ROCK_DARK)
	_rect(img, 3, 34, 26, 1, Palette.ROCK_DARK)
	_rect(img, 3, 37, 26, 1, Palette.ROCK_DARK)
	CabinArt._outline(img)
	return img


# ---------------------------------------------------------------- moveis

## Balcao de madeira (venda e hospital).
static func counter(hospital_style: bool) -> Image:
	var img := _image(COUNTER_SIZE)
	var top: Color = Palette.PETAL_WHITE if hospital_style else Palette.WOOD_LIGHT
	var front: Color = Palette.MUSHROOM_STEM if hospital_style else Palette.WOOD_MID
	var shade: Color = Palette.MUSHROOM_STEM_SHADE if hospital_style else Palette.WOOD_SHADE
	_rect(img, 1, 6, 62, 4, top)
	_rect(img, 1, 6, 62, 1, Palette.HUD_PAPER_LIGHT if hospital_style else Palette.DIRT_LIGHT)
	_rect(img, 2, 10, 60, 13, front)
	_rect(img, 2, 10, 60, 1, shade)
	for x in range(8, 60, 10):
		_rect(img, x, 11, 1, 12, shade)
	_rect(img, 2, 21, 60, 2, shade)
	if hospital_style:
		_rect(img, 28, 13, 8, 2, Palette.RUBY_BODY)
		_rect(img, 31, 11, 2, 6, Palette.RUBY_BODY)
		# Sininho e prancheta.
		_rect(img, 8, 3, 5, 3, Palette.GOLD)
		_rect(img, 10, 2, 1, 1, Palette.GOLD_LIGHT)
		_rect(img, 46, 2, 8, 4, Palette.PETAL_WHITE)
		_rect(img, 47, 3, 6, 1, Palette.ROCK_MID)
	else:
		# Caixa registradora e um saco de sementes.
		_rect(img, 8, 0, 12, 6, Palette.ROCK_MID)
		_rect(img, 8, 0, 12, 1, Palette.ROCK_LIGHT)
		_rect(img, 10, 2, 8, 2, Palette.ROCK_DARK)
		_rect(img, 44, 1, 8, 5, Palette.SEED)
		_rect(img, 44, 1, 8, 1, Palette.SEED_DARK)
		_rect(img, 47, 3, 2, 2, Palette.LEAF_MID)
	CabinArt._outline(img)
	return img


## Prateleira encostada na parede. kind: seeds, potions ou books.
static func shelf(kind: String) -> Image:
	var img := _image(SHELF_SIZE)
	_rect(img, 1, 1, 30, 30, Palette.WOOD_SHADE)
	_rect(img, 3, 3, 26, 26, Palette.WOOD_DEEP)
	for y in [11, 20, 29]:
		_rect(img, 1, y, 30, 2, Palette.WOOD_MID)
		_rect(img, 1, y, 30, 1, Palette.WOOD_LIGHT)
	for row in 3:
		var base_y := 11 + row * 9
		for k in 4:
			var x := 4 + k * 6 + (row % 2)
			match kind:
				"seeds":
					var bag: Color = Palette.SEED if (k + row) % 2 == 0 else Palette.SEED_DARK
					_rect(img, x, base_y - 6, 5, 6, bag)
					_rect(img, x + 1, base_y - 4, 3, 2, Palette.LEAF_MID if k % 2 == 0 else Palette.CARROT_ORANGE)
				"potions":
					var liquid: Color = Palette.RUBY_BODY if (k + row) % 3 else Palette.ELEM_WATER
					_rect(img, x + 1, base_y - 7, 2, 2, Palette.WOOD_LIGHT)
					_rect(img, x, base_y - 5, 4, 5, liquid)
					_rect(img, x, base_y - 5, 1, 2, Palette.PETAL_WHITE)
				_:
					var cover: Color = [Palette.C_OVERALL, Palette.BERRY, Palette.LEAF_MID, Palette.GOLD_SHADE][(k + row) % 4]
					_rect(img, x, base_y - 7, 4, 7, cover)
					_rect(img, x + 1, base_y - 6, 2, 1, Palette.GOLD_LIGHT)
	CabinArt._outline(img)
	return img


## Vaso com planta (canto das salas).
static func plant() -> Image:
	var img := _image(PLANT_SIZE)
	for leaf in [[7, 2, 3, 8], [3, 6, 4, 6], [10, 5, 4, 7], [5, 1, 3, 5], [9, 9, 4, 5], [2, 10, 4, 4]]:
		_rect(img, leaf[0], leaf[1], leaf[2], leaf[3], Palette.LEAF_MID)
		_rect(img, leaf[0], leaf[1], 1, leaf[3] - 1, Palette.LEAF_LIGHT)
	_rect(img, 7, 11, 2, 4, Palette.LEAF_DARK)
	_rect(img, 3, 15, 10, 8, Palette.CARROT_DARK)
	_rect(img, 3, 15, 10, 2, Palette.CARROT_ORANGE)
	_rect(img, 4, 22, 8, 1, Palette.SOIL_EDGE)
	CabinArt._outline(img)
	return img


# ---------------------------------------------------------------- itens

## Pocao 16x16: frasco redondo com rolha e liquido rosa.
static func potion_icon() -> Image:
	var img := _image(Vector2i(16, 16))
	_rect(img, 6, 1, 4, 3, Palette.WOOD_LIGHT)
	_rect(img, 6, 3, 4, 1, Palette.WOOD_MID)
	_rect(img, 6, 4, 4, 2, Palette.WET_GLINT)
	_disc(img, 8, 10, 5, Palette.WET_GLINT)
	_disc(img, 8, 11, 4, Palette.RUBY_BODY)
	_rect(img, 4, 9, 8, 1, Palette.RUBY_LIGHT)
	_rect(img, 9, 12, 3, 2, Palette.RUBY_SHADE)
	_rect(img, 5, 7, 2, 3, Palette.PETAL_WHITE)
	CabinArt._outline(img)
	return img


# ---------------------------------------------------------------- moradores

## Folha de um morador: a do jogador com as cores trocadas (NPCS[id]).
static func npc_sheet(player_sheet: Image, npc_id: StringName) -> Image:
	var img := player_sheet.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var colors: Dictionary = NPCS[npc_id]
	var swap := {}
	for key: String in colors:
		swap[PLAYER_KEYS[key]] = colors[key]
	_swap(img, Rect2i(Vector2i.ZERO, img.get_size()), swap)
	return img


# ---------------------------------------------------------------- helpers

static func _swap(img: Image, area: Rect2i, swap: Dictionary) -> void:
	var keys := {}
	for from: Color in swap:
		keys[from.to_html(false)] = swap[from]
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var key := c.to_html(false)
			if keys.has(key):
				img.set_pixel(x, y, keys[key])


static func _disc(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	for y in range(cy - r, cy + r + 1):
		for x in range(cx - r, cx + r + 1):
			if Vector2(x - cx, y - cy).length() <= float(r) + 0.3:
				_rect(img, x, y, 1, 1, color)


static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)
