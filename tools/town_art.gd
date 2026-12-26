extends RefCounted
## Arte da cidade (2026-12-20): casas dos moradores (a cabana com o telhado em
## outras cores), a venda, o hospital, moveis dos interiores (balcao,
## prateleiras, vaso), o poco da praca, a pocao e os moradores (a folha do
## jogador com outras cores de cabelo, roupa e pele).
##
## So' cores da paleta (Palette). Gravado por tools/generate_town.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const IaraArt := preload("res://tools/iara_art.gd")
const CabinArt := preload("res://tools/cabin_art.gd")

const SHOP_SIZE := Vector2i(112, 88)
## Hospital e Centro de Pesquisa: tools/civic_art.gd.
const SMITHY_SIZE := Vector2i(104, 90)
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
	# Ferreiro (2026-12-21): avental de couro e barba.
	&"bras": {"hair": Palette.CARROT_DARK, "hair_dark": Palette.C_BAND, "beard": true,
		"shirt": Palette.ROCK_WARM_LIGHT, "shirt_dark": Palette.ROCK_WARM_MID,
		"overall": Palette.SHOP_WOOD_DARK, "overall_dark": Palette.SHOP_WOOD_DEEP, "overall_light": Palette.SHOP_WOOD_MID,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	# Marceneira da loja de moveis (2026-12-21).
	&"lena": {"hair": Palette.CARROT_ORANGE, "hair_dark": Palette.CARROT_DARK,
		"shirt": Palette.LEAF_LIGHT, "shirt_dark": Palette.LEAF_MID,
		"overall": Palette.SHOP_WOOD_MID, "overall_dark": Palette.SHOP_WOOD_DARK, "overall_light": Palette.SHOP_WOOD_LIGHT},
	# Marceneira da reforma da casa (2026-12-21): avental verde-musgo.
	&"dalva": {"hair": Palette.SHOP_WINE, "hair_dark": Palette.SHOP_WINE_DARK,
		"shirt": Palette.BLUEBELL_LIGHT, "shirt_dark": Palette.BLUEBELL_MID,
		"overall": Palette.LEAF_MID, "overall_dark": Palette.LEAF_DARK, "overall_light": Palette.LEAF_LIGHT},
	&"lia": {"hair": Palette.C_BAND, "hair_dark": Palette.SOIL_EDGE,
		"shirt": Palette.PETAL_WHITE, "shirt_dark": Palette.MUSHROOM_STEM_SHADE,
		"overall": Palette.CARROT_ORANGE, "overall_dark": Palette.CARROT_DARK, "overall_light": Palette.CARROT_LIGHT,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	# Pescador da praia (2026-12-22): velho, cabelo e barba brancos, camisa azul
	# desbotada e macacao de lona.
	&"anselmo": {"hair": Palette.PETAL_WHITE, "hair_dark": Palette.ROCK_LIGHT, "beard": true,
		"shirt": Palette.BLUEBELL_DARK, "shirt_dark": Palette.TITLE_WATER_DARK,
		"overall": Palette.ROCK_WARM_MID, "overall_dark": Palette.SHOP_WOOD_DARK, "overall_light": Palette.ROCK_WARM_LIGHT,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	# Fazendeiro da floresta (2026-12-22): chapeu de palha,
	# camisa verde e macacao de brim. Folha em art/ranch (tools/generate_rancher.gd).
	&"tiao": {"hair": Palette.ROCK_LIGHT, "hair_dark": Palette.ROCK_MID, "hat": true, "beard": true,
		"shirt": Palette.LEAF_LIGHT, "shirt_dark": Palette.LEAF_MID,
		"overall": Palette.BLUEBELL_DARK, "overall_dark": Palette.TITLE_WATER_DARK, "overall_light": Palette.BLUEBELL_MID,
		"skin": Palette.DIRT_LIGHT, "skin_dark": Palette.DIRT_BASE},
	# Mascate da praca em festa (2026-12-23): chapeu e tunica roxa. Folha em
	# art/village (tools/generate_vendor.gd).
	# Aurora, a antiga dona do sitio (2026-12-23): cabelo de folha clara e roupa de
	# luar. Folha em art/heart (tools/generate_vendor.gd -- aurora heart).
	&"aurora": {"hair": Palette.LEAF_LIGHT, "hair_dark": Palette.LEAF_MID,
		"shirt": Palette.PETAL_WHITE, "shirt_dark": Palette.MUSHROOM_STEM_SHADE,
		"overall": Palette.BLUEBELL_LIGHT, "overall_dark": Palette.BLUEBELL_MID, "overall_light": Palette.PETAL_WHITE},
	&"mascate": {"hair": Palette.SHOP_WOOD_DEEP, "hair_dark": Palette.SHOP_PLUM, "hat": true,
		"shirt": Palette.TEXT_GOLD, "shirt_dark": Palette.GOLD_SHADE,
		"overall": Palette.SHOP_WINE, "overall_dark": Palette.SHOP_WINE_DARK, "overall_light": Palette.SHOP_WINE},
	# Taverneiro (2026-12-23): bigodudo, colete vinho e avental claro.
	&"nilo": {"hair": Palette.SHOP_WOOD_DEEP, "hair_dark": Palette.SHOP_PLUM, "beard": true,
		"shirt": Palette.SHOP_WINE, "shirt_dark": Palette.SHOP_WINE_DARK,
		"overall": Palette.HUD_PAPER, "overall_dark": Palette.HUD_PAPER_SHADE, "overall_light": Palette.HUD_PAPER_LIGHT,
		"skin": Palette.C_SKIN, "skin_dark": Palette.C_SKIN_SHADE},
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
	"hair_light": Palette.WOOD_LIGHT, "shirt_light": Palette.SHOP_ROSE,
}
## Realces que, sem cor propria, usam a cor base (o morador nao herda o
## castanho do cabelo nem o rosa da camiseta do protagonista).
const LIGHT_FALLBACK := {"hair_light": "hair", "shirt_light": "shirt"}


# ---------------------------------------------------------------- casas

## Casa de morador: a cabana com o telhado de outra cor (variant 0..2).
static func house(variant: int) -> Image:
	var img := CabinArt.cabin()
	var roof: Array = HOUSE_ROOFS[posmod(variant, HOUSE_ROOFS.size())]
	# So' a area do telhado (a floreira tambem usa a cor das telhas claras).
	_swap(img, Rect2i(0, CabinArt.ROOF_TOP, CabinArt.CABIN_SIZE.x, CabinArt.ROOF_BOTTOM - CabinArt.ROOF_TOP),
		{Palette.C_BAND: roof[0], Palette.BERRY: roof[1], Palette.SOIL_EDGE: roof[2]})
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


## Venda (nova em 2026-12-21, combinando com o interior): telhado verde,
## reboco claro com lambril vinho, toldo listrado sobre a vitrine de legumes,
## floreira, lampioes e uma placa de madeira sobre a porta.
static func shop() -> Image:
	var img := _image(SHOP_SIZE)
	_roof(img, 10, 44, 12, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_DARK)
	_rect(img, 1, 43, 110, 2, Palette.SHOP_WOOD_MID)
	_rect(img, 1, 43, 110, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 5, 45, 102, 2, Palette.SHOP_WOOD_DEEP)
	# Parede de reboco, tijolos aparentes e lambril.
	_rect(img, 5, 47, 102, 37, Palette.HUD_PAPER)
	_rect(img, 5, 47, 102, 2, Palette.HUD_PAPER_SHADE)
	for at: Vector2i in [Vector2i(95, 60), Vector2i(92, 63), Vector2i(64, 62)]:
		_rect(img, at.x, at.y, 5, 2, Palette.SHOP_ROSE)
	_rect(img, 5, 72, 102, 12, Palette.SHOP_WINE)
	for x in range(8, 107, 4):
		_rect(img, x, 74, 1, 10, Palette.SHOP_WINE_DARK)
	_rect(img, 5, 71, 102, 1, Palette.SHOP_WOOD_LIGHT)
	for x: int in [5, 60, 103]:
		_rect(img, x, 47, 4, 37, Palette.SHOP_WOOD_MID)
		_rect(img, x, 47, 1, 37, Palette.SHOP_WOOD_LIGHT)
		_rect(img, x + 3, 47, 1, 37, Palette.SHOP_WOOD_DARK)
	# Vitrine iluminada com potes, paes e legumes.
	_rect(img, 11, 57, 46, 18, Palette.SHOP_WOOD_DEEP)
	_rect(img, 12, 58, 44, 16, Palette.GOLD_LIGHT)
	_rect(img, 13, 59, 10, 5, Palette.HUD_PAPER_LIGHT)
	_rect(img, 12, 66, 44, 1, Palette.SHOP_WOOD_MID)
	for k in 5:
		_rect(img, 27 + k * 5, 62, 3, 4, [Palette.BERRY, Palette.LEAF_LIGHT, Palette.CARROT_ORANGE, Palette.BLUEBELL_MID, Palette.SHOP_RUG][k])
		_rect(img, 27 + k * 5, 61, 3, 1, Palette.HUD_PAPER_LIGHT)
	for k in 4:
		_rect(img, 14 + k * 4, 69, 3, 5, Palette.CARROT_ORANGE)
		_rect(img, 14 + k * 4, 67, 3, 2, Palette.LEAF_MID)
	_disc(img, 36, 71, 2, Palette.LEAF_HIGHLIGHT)
	_disc(img, 42, 71, 2, Palette.LEAF_MID)
	_disc(img, 48, 71, 2, Palette.BERRY)
	_disc(img, 53, 72, 1, Palette.BERRY)
	_rect(img, 33, 58, 1, 16, Palette.SHOP_WOOD_DEEP)
	# Floreira sob a vitrine.
	_rect(img, 10, 76, 48, 5, Palette.SHOP_WOOD_DARK)
	_rect(img, 10, 76, 48, 1, Palette.SHOP_WOOD_LIGHT)
	for k in 11:
		_rect(img, 11 + k * 4, 74 - k % 2, 4, 3, Palette.LEAF_MID)
		_rect(img, 12 + k * 4, 73 - k % 2, 2, 2, [Palette.FLOWER_PINK, Palette.PETAL_WHITE, Palette.FLOWER_YELLOW][k % 3])
	# Toldo listrado com borda recortada.
	for x in range(9, 59):
		var stripe: Color = Palette.SHOP_RUG if ((x - 9) / 5) % 2 == 0 else Palette.PETAL_WHITE
		var drop := 10 if ((x - 9) % 5) in [1, 2, 3] else 9
		_rect(img, x, 49, 1, drop, stripe)
	_rect(img, 9, 49, 50, 1, Palette.SHOP_RUG_DARK)
	# Placa sobre a porta (o nome e' um Label na cena).
	_rect(img, 64, 49, 38, 10, Palette.SHOP_WOOD_DEEP)
	_rect(img, 65, 50, 36, 8, Palette.SHOP_FLOOR_SUN)
	_rect(img, 65, 57, 36, 1, Palette.SHOP_WOOD_LIGHT)
	for p: Vector2i in [Vector2i(66, 51), Vector2i(99, 51)]:
		_rect(img, p.x, p.y, 1, 1, Palette.SHOP_WINE_DARK)
	# Porta com vidro e guirlanda.
	_rect(img, 72, 61, 18, 23, Palette.SHOP_WOOD_DEEP)
	_rect(img, 73, 62, 16, 22, Palette.SHOP_WOOD_MID)
	_rect(img, 75, 64, 12, 9, Palette.GOLD_LIGHT)
	_rect(img, 80, 64, 2, 9, Palette.SHOP_WOOD_MID)
	_disc(img, 81, 68, 3, Palette.LEAF_MID)
	_disc(img, 81, 68, 1, Palette.GOLD_LIGHT)
	_rect(img, 81, 71, 1, 1, Palette.BERRY)
	_rect(img, 75, 76, 12, 6, Palette.SHOP_WOOD_DARK)
	_rect(img, 86, 74, 2, 2, Palette.GOLD)
	# Lampioes e barril de legumes.
	for x: int in [67, 93]:
		_rect(img, x, 62, 4, 1, Palette.INK_DARK)
		_rect(img, x, 63, 4, 5, Palette.GOLD_BRIGHT)
		_rect(img, x, 68, 4, 1, Palette.INK_DARK)
	_rect(img, 93, 76, 11, 9, Palette.SHOP_WOOD_MID)
	_rect(img, 93, 79, 11, 1, Palette.ROCK_DARK)
	_rect(img, 93, 83, 11, 1, Palette.ROCK_DARK)
	for k in 3:
		_disc(img, 95 + k * 3, 75, 1, Palette.BERRY)
	# Alicerce e degrau.
	_rect(img, 3, 84, 106, 3, Palette.ROCK_MID)
	_rect(img, 3, 84, 106, 1, Palette.ROCK_LIGHT)
	for x in range(9, 108, 12):
		_rect(img, x, 85, 1, 2, Palette.ROCK_DARK)
	_rect(img, 70, 84, 22, 3, Palette.ROCK_LIGHT)
	_rect(img, 70, 86, 22, 1, Palette.ROCK_DARK)
	CabinArt._outline(img)
	return img


## Ferraria (2026-12-21): paredes de pedra, telhado de ardosia escura, a
## chamine larga da forja (a fumaca e' uma particula na cena), uma abertura com
## o brilho do fogo, porta reforcada e a bigorna do lado de fora.
static func smithy() -> Image:
	var img := _image(SMITHY_SIZE)
	_roof(img, 16, 48, 12, Palette.ROCK_SLATE_DEEP, Palette.ROCK_DARK, Palette.ROCK_OUTLINE)
	# Chamine.
	_rect(img, 14, 2, 18, 30, Palette.ROCK_VIOLET_DARK)
	for row in 5:
		for k in 3:
			var bx := maxi(14, 14 + k * 7 - (row % 2) * 3)
			_rect(img, bx, 5 + row * 5, mini(20 + k * 7 - (row % 2) * 3, 32) - bx, 4, Palette.ROCK_WARM_MID if (row + k) % 3 else Palette.ROCK_VIOLET_MID)
	_rect(img, 12, 1, 22, 4, Palette.ROCK_VIOLET_DEEP)
	_rect(img, 12, 1, 22, 1, Palette.ROCK_WARM_LIGHT)
	_rect(img, 3, 47, 98, 2, Palette.SHOP_WOOD_DEEP)
	# Parede de blocos.
	_rect(img, 5, 49, 94, 37, Palette.ROCK_VIOLET_DEEP)
	for row in 6:
		for k in 11:
			var bx := maxi(5, 5 + k * 10 - (row % 2) * 5)
			var bw := mini(14 + k * 10 - (row % 2) * 5, 99) - bx
			if bw > 0:
				var lit := (k * 3 + row * 5) % 4 == 0
				_rect(img, bx, 49 + row * 6, bw, 5, Palette.ROCK_WARM_MID if lit else Palette.ROCK_VIOLET_DARK)
				_rect(img, bx, 49 + row * 6, bw, 1, Palette.ROCK_WARM_LIGHT if lit else Palette.ROCK_VIOLET_MID)
	for x: int in [5, 95]:
		_rect(img, x, 49, 4, 37, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 49, 1, 37, Palette.SHOP_WOOD_MID)
	# Abertura da forja, com fogo.
	_rect(img, 12, 56, 26, 22, Palette.INK_DARK)
	_rect(img, 14, 58, 22, 18, Palette.C_BAND)
	_rect(img, 14, 68, 22, 8, Palette.CARROT_DARK)
	for k in 6:
		var h: int = [6, 10, 8, 12, 7, 9][k]
		_rect(img, 15 + k * 3 + k / 3, 76 - h, 3, h, Palette.CARROT_ORANGE)
		_rect(img, 16 + k * 3 + k / 3, 76 - h / 2, 1, h / 2, Palette.GOLD_BRIGHT)
	_rect(img, 10, 54, 30, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 10, 77, 30, 2, Palette.ROCK_LIGHT)
	# Placa (o nome e' um Label na cena) e porta reforcada com ferro.
	_rect(img, 43, 50, 46, 10, Palette.SHOP_WOOD_DEEP)
	_rect(img, 44, 51, 44, 8, Palette.SHOP_FLOOR_LIGHT)
	_rect(img, 44, 58, 44, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 57, 62, 18, 24, Palette.INK_DARK)
	_rect(img, 58, 63, 16, 23, Palette.SHOP_WOOD_DARK)
	for x: int in [62, 66, 70]:
		_rect(img, x, 63, 1, 23, Palette.SHOP_WOOD_DEEP)
	for y: int in [66, 78]:
		_rect(img, 58, y, 16, 2, Palette.ROCK_DARK)
		_rect(img, 60, y, 1, 1, Palette.ROCK_LIGHT)
		_rect(img, 71, y, 1, 1, Palette.ROCK_LIGHT)
	_rect(img, 70, 73, 2, 2, Palette.GOLD)
	# Bigorna, no toco, ao lado da porta.
	_rect(img, 80, 79, 9, 7, Palette.SHOP_WOOD_MID)
	_rect(img, 80, 79, 9, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 82, 75, 5, 4, Palette.ROCK_OUTLINE)
	_rect(img, 78, 71, 13, 4, Palette.ROCK_DARK)
	_rect(img, 78, 71, 13, 1, Palette.PETAL_WHITE)
	_rect(img, 76, 71, 2, 2, Palette.ROCK_DARK)
	_rect(img, 3, 86, 98, 3, Palette.ROCK_DARK)
	_rect(img, 3, 86, 98, 1, Palette.ROCK_LIGHT)
	_rect(img, 55, 86, 22, 3, Palette.ROCK_LIGHT)
	_rect(img, 55, 88, 22, 1, Palette.ROCK_DARK)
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


## Icones de minerio 16x16 (2026-12-21): duas pepitas facetadas. `colors`:
## contorno, brilho, claro, medio e escuro.
const NUGGETS: Array[String] = [
	"................",
	"......kkkk......",
	".....kwllmk.....",
	"....kwllmmdk....",
	"...kwllmmmdk....",
	"...kllmmmddkkk..",
	".kkkkmmmddkwlmk.",
	"kwlmdkmddkwllmdk",
	"kllmmdkkkkllmmdk",
	"klmmmddkkllmmddk",
	"kmmmdddkkmmmdddk",
	"kmmddddkkmmddddk",
	".kkkkkk..kkkkkk.",
]
const ORE_COLORS := {
	&"copper": [Palette.INK_DARK, Palette.C_SKIN, Palette.ELEM_FIRE, Palette.LITTER_LEAF_RUST, Palette.C_BAND],
	&"emerald": [Palette.INK_DARK, Palette.TITLE_AURORA, Palette.ORE_EMERALD_LIGHT, Palette.ORE_EMERALD_MID, Palette.ORE_EMERALD_DARK],
	&"obsidian": [Palette.INK_DARK, Palette.BLUEBELL_LIGHT, Palette.ORE_VIOLET_MID, Palette.ORE_VIOLET_DARK, Palette.TITLE_SKY_TOP],
}


static func ore_icon(ore: StringName) -> Image:
	var img := _image(Vector2i(16, 16))
	var colors: Array = ORE_COLORS[ore]
	for y in NUGGETS.size():
		for x in 16:
			var index := "kwlmd".find(NUGGETS[y][x])
			if index >= 0:
				img.set_pixel(x, y + 1, colors[index])
	return img


# ---------------------------------------------------------------- moradores

## Quem mora na cidade (o pescador e o fazendeiro tem gerador proprio).
static func town_npcs() -> Array:
	return NPCS.keys().filter(func(id: StringName) -> bool: return not id in [&"anselmo", &"tiao", &"nilo", &"mascate", &"aurora"])


## Folha de um morador: a do jogador com as cores trocadas (NPCS[id]).
static func npc_sheet(player_sheet: Image, npc_id: StringName) -> Image:
	if npc_id == &"iara":
		# A Professora tem desenho proprio (2026-12-21).
		return IaraArt.build_sheet()
	var img := player_sheet.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var colors: Dictionary = NPCS[npc_id].duplicate()
	for light: String in LIGHT_FALLBACK:
		if not colors.has(light) and colors.has(LIGHT_FALLBACK[light]):
			colors[light] = colors[LIGHT_FALLBACK[light]]
	var swap := {}
	for key: String in colors:
		if PLAYER_KEYS.has(key):
			swap[PLAYER_KEYS[key]] = colors[key]
	_swap(img, Rect2i(Vector2i.ZERO, img.get_size()), swap)
	if bool(colors.get("beard", false)):
		_add_beard(img, colors)
	if bool(colors.get("hat", false)):
		_add_hat(img)
	return img


## Chapeu de palha em cada quadro 16x24: aba larga na testa e copa com fita. A
## folha comeca a cabeca na 1a linha com desenho.
static func _add_hat(img: Image) -> void:
	for top in range(0, img.get_height(), 24):
		for left in range(0, img.get_width(), 16):
			var used := img.get_region(Rect2i(left, top, 16, 14)).get_used_rect()
			if not used.has_area():
				continue
			var x := left + used.position.x
			var w := used.size.x
			var y := top + used.position.y
			_rect(img, x + 2, y, w - 4, 1, Palette.WOOD_DEEP)
			_rect(img, x + 1, y + 1, w - 2, 3, Palette.WOOD_DEEP)
			_rect(img, x + 2, y + 1, w - 4, 2, Palette.GOLD)
			_rect(img, x + 2, y + 1, 2, 1, Palette.MUSHROOM_STEM)
			_rect(img, x + 2, y + 3, w - 4, 1, Palette.BERRY)
			_rect(img, x, y + 4, w, 1, Palette.GOLD)
			_rect(img, x, y + 5, w, 1, Palette.GOLD_SHADE)


## Barba: as 3 linhas de baixo do rosto (so' a metade de cima de cada quadro
## 16x24, para nao pegar as maos).
static func _add_beard(img: Image, colors: Dictionary) -> void:
	var skin: Array[String] = [(colors["skin"] as Color).to_html(false), (colors["skin_dark"] as Color).to_html(false),
		Palette.FLOWER_PINK.to_html(false)]
	for top in range(0, img.get_height(), 24):
		for left in range(0, img.get_width(), 16):
			var face: Array[Vector2i] = []
			var lowest := 0
			# A cabeca desce 1 px em alguns quadros: conta a partir do topo dela.
			var head := top
			while head < top + 4 and not range(left, left + 16).any(func(x: int) -> bool: return img.get_pixel(x, head).a > 0.0):
				head += 1
			for y in range(head, head + 12):
				for x in range(left, left + 16):
					var c := img.get_pixel(x, y)
					if c.a > 0.0 and skin.has(c.to_html(false)):
						face.append(Vector2i(x, y))
						lowest = maxi(lowest, y)
			for p in face:
				if p.y >= lowest - 2:
					img.set_pixelv(p, colors["hair_dark"] if p.y == lowest else colors["hair"])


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
