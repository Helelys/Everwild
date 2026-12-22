extends RefCounted
## Reforma da casa e marcenaria (2026-12-21): fachadas dos niveis 1 e 2 da
## casa do jogador, comodos novos (quarto e cozinha), a marcenaria da vila
## (fachada e oficina) e os moveis da oficina. So' cores da paleta.
## Gravado por tools/generate_home_upgrade.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const Base := preload("res://tools/interior_art.gd")
const Civic := preload("res://tools/civic_art.gd")
const TownArt := preload("res://tools/town_art.gd")

## Fachadas: largura igual (8 casas), a de cima cresce para o alto.
const HOUSE_SIZE := Vector2i(128, 104)
const MANOR_SIZE := Vector2i(128, 128)
const CARPENTRY_SIZE := Vector2i(96, 92)

## Comodos novos: imagem de 224x192 colada ao lado da sala (a leste comeca
## em x=256 do interior, a oeste em x=-160). O piso de cada um tem 160x112.
const WING_SIZE := Vector2i(224, 192)
## Piso do quarto e da cozinha, nas coordenadas da propria imagem.
const EAST_FLOOR := Rect2i(32, 48, 160, 112)
const WEST_FLOOR := Rect2i(32, 48, 160, 112)
## Corredor entre a sala e o comodo (altura no piso), na imagem.
const EAST_PASSAGE := Rect2i(0, 96, 32, 32)
const WEST_PASSAGE := Rect2i(192, 96, 32, 32)
const WALL_TOP := 4


# ---------------------------------------------------------------- fachadas

## Nivel 1 ("Casa"): reboco creme com enxaimel, telhado vermelho com agua-
## furtada, chamine de pedra, varanda coberta na porta, duas janelas com
## floreiras e um lampiao.
static func house() -> Image:
	var img := Base._image(HOUSE_SIZE)
	TownArt._roof(img, 16, 58, 14, Palette.BERRY, Palette.RUBY_LIGHT, Palette.C_BAND)
	_chimney(img, 92, 2, 18)
	_dormer(img, 52, 22)
	# Beiral.
	_rect(img, 1, 57, 126, 2, Palette.WOOD_DEEP)
	_rect(img, 6, 59, 116, 2, Palette.WOOD_SHADE)
	# Parede: reboco com vigas de madeira (enxaimel) e lambril de tabuas.
	_rect(img, 6, 61, 116, 34, Palette.HUD_PAPER)
	_rect(img, 6, 61, 116, 2, Palette.HUD_PAPER_SHADE)
	_rect(img, 6, 84, 116, 11, Palette.SHOP_WOOD_MID)
	_rect(img, 6, 84, 116, 1, Palette.SHOP_WOOD_LIGHT)
	for x in range(9, 122, 5):
		_rect(img, x, 85, 1, 10, Palette.SHOP_WOOD_DARK)
	for x: int in [6, 44, 81, 119]:
		_rect(img, x, 61, 3, 34, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 61, 1, 34, Palette.SHOP_WOOD_MID)
	for k in 8:
		_rect(img, 9 + k * 4, 62 + k, 3, 2, Palette.SHOP_WOOD_DARK)
		_rect(img, 116 - k * 4, 62 + k, 3, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 61, 3, 34, Palette.SHOP_WOOD_DARK)
	_rect(img, 122, 61, 3, 34, Palette.SHOP_WOOD_DARK)
	# Janelas com venezianas e floreiras.
	for wx: int in [16, 98]:
		_house_window(img, wx, 66)
	# Varanda: telhadinho sobre a porta, dois pilares e um degrau largo.
	_rect(img, 44, 62, 40, 4, Palette.C_BAND)
	_rect(img, 44, 62, 40, 1, Palette.RUBY_LIGHT)
	_rect(img, 42, 66, 44, 2, Palette.WOOD_DEEP)
	for px: int in [46, 80]:
		_rect(img, px, 68, 3, 28, Palette.SHOP_WOOD_MID)
		_rect(img, px, 68, 1, 28, Palette.SHOP_WOOD_LIGHT)
	_door(img, 55, 72, 18, 24)
	_lantern(img, 76, 74)
	# Vasos na varanda.
	_pot(img, 50, 90)
	# Alicerce de pedra e degrau.
	_rect(img, 3, 95, 122, 4, Palette.ROCK_MID)
	_rect(img, 3, 95, 122, 1, Palette.ROCK_LIGHT)
	for x in range(9, 124, 12):
		_rect(img, x, 96, 1, 3, Palette.ROCK_DARK)
	_rect(img, 44, 96, 40, 4, Palette.ROCK_LIGHT)
	_rect(img, 44, 99, 40, 1, Palette.ROCK_DARK)
	# Canteiro de flores rente a parede.
	_flower_bed(img, 6, 99, 34)
	_flower_bed(img, 88, 99, 34)
	Base._outline(img, Palette.INK_DARK)
	return img


## Nivel 2 ("Casarao"): dois andares. Embaixo, pedra com janelas largas e
## porta dupla; em cima, madeira com tres janelas e uma sacada; telhado
## vermelho com duas aguas-furtadas, duas chamines e um catavento.
static func manor() -> Image:
	var img := Base._image(MANOR_SIZE)
	TownArt._roof(img, 14, 46, 12, Palette.BERRY, Palette.RUBY_LIGHT, Palette.C_BAND)
	_chimney(img, 18, 2, 16)
	_chimney(img, 98, 0, 18)
	_dormer(img, 30, 20)
	_dormer(img, 74, 20)
	# Catavento na cumeeira.
	_rect(img, 63, 2, 1, 10, Palette.ROCK_OUTLINE)
	_rect(img, 59, 4, 9, 1, Palette.ROCK_OUTLINE)
	_rect(img, 66, 3, 3, 3, Palette.GOLD)
	_rect(img, 58, 3, 2, 3, Palette.GOLD_SHADE)
	# Beiral.
	_rect(img, 1, 45, 126, 2, Palette.WOOD_DEEP)
	_rect(img, 5, 47, 118, 2, Palette.WOOD_SHADE)
	# Andar de cima: tabuas verticais claras.
	_rect(img, 5, 49, 118, 28, Palette.SHOP_WOOD_LIGHT)
	for x in range(8, 122, 6):
		_rect(img, x, 49, 1, 28, Palette.SHOP_WOOD_MID)
	_rect(img, 5, 49, 118, 2, Palette.SHOP_WOOD_MID)
	for wx: int in [14, 56, 98]:
		_house_window(img, wx, 53)
	# Sacada sobre a porta.
	_rect(img, 40, 72, 48, 3, Palette.WOOD_DEEP)
	_rect(img, 40, 72, 48, 1, Palette.WOOD_MID)
	for x in range(42, 88, 4):
		_rect(img, x, 66, 1, 6, Palette.WOOD_DEEP)
	_rect(img, 40, 65, 48, 2, Palette.WOOD_MID)
	_rect(img, 40, 65, 48, 1, Palette.WOOD_LIGHT)
	# Faixa entre os andares.
	_rect(img, 3, 76, 122, 3, Palette.SHOP_WOOD_DARK)
	_rect(img, 3, 76, 122, 1, Palette.SHOP_WOOD_MID)
	# Andar de baixo: pedra.
	_rect(img, 4, 79, 120, 40, Palette.ROCK_MID)
	for row in 7:
		var y := 79 + row * 6
		_rect(img, 4, y, 120, 1, Palette.ROCK_DARK)
		var shift := 0 if row % 2 == 0 else 6
		for x in range(4 + shift, 124, 12):
			_rect(img, x, y, 1, 6, Palette.ROCK_DARK)
			_rect(img, x + 1, y + 1, 4, 1, Palette.ROCK_LIGHT)
	# Janelas largas de baixo.
	for wx: int in [12, 92]:
		_rect(img, wx, 86, 24, 18, Palette.WOOD_DEEP)
		_rect(img, wx + 1, 87, 22, 16, Palette.GOLD_LIGHT)
		_rect(img, wx + 1, 87, 8, 6, Palette.FLOWER_YELLOW)
		_rect(img, wx + 11, 87, 2, 16, Palette.WOOD_DEEP)
		_rect(img, wx + 1, 94, 22, 1, Palette.WOOD_DEEP)
		_rect(img, wx + 14, 96, 9, 7, Palette.GOLD)
		_rect(img, wx - 1, 104, 26, 2, Palette.WOOD_LIGHT)
		_rect(img, wx, 106, 24, 3, Palette.WOOD_SHADE)
		for x in range(wx + 1, wx + 23, 3):
			_rect(img, x, 104, 2, 2, Palette.LEAF_MID)
		for x in range(wx + 2, wx + 23, 6):
			_rect(img, x, 103, 1, 1, Palette.FLOWER_PINK)
	# Porta dupla em arco com lampioes dos dois lados.
	_rect(img, 50, 86, 28, 33, Palette.ROCK_LIGHT)
	_rect(img, 52, 88, 24, 31, Palette.WOOD_DEEP)
	_rect(img, 53, 89, 22, 30, Palette.WOOD_SHADE)
	_rect(img, 63, 89, 2, 30, Palette.WOOD_DEEP)
	for x: int in [56, 59, 68, 71]:
		_rect(img, x, 91, 1, 28, Palette.WOOD_DEEP)
	_rect(img, 55, 91, 7, 5, Palette.GOLD_LIGHT)
	_rect(img, 66, 91, 7, 5, Palette.GOLD_LIGHT)
	_rect(img, 60, 105, 2, 2, Palette.GOLD)
	_rect(img, 66, 105, 2, 2, Palette.GOLD)
	_lantern(img, 44, 92)
	_lantern(img, 80, 92)
	# Alicerce, escada e canteiros.
	_rect(img, 2, 119, 124, 4, Palette.ROCK_DARK)
	_rect(img, 2, 119, 124, 1, Palette.ROCK_LIGHT)
	_rect(img, 46, 119, 36, 3, Palette.ROCK_LIGHT)
	_rect(img, 44, 122, 40, 3, Palette.ROCK_MID)
	_rect(img, 44, 124, 40, 1, Palette.ROCK_DARK)
	_flower_bed(img, 4, 123, 36)
	_flower_bed(img, 88, 123, 36)
	Base._outline(img, Palette.INK_DARK)
	return img


# ---------------------------------------------------------------- comodos

## Quarto (a leste da sala): papel azul com raminhos, janela com cortina,
## tapete redondo e quadro. O guarda-roupa e as plantas sao cenas soltas.
static func room_east() -> Image:
	var img := Base._image(WING_SIZE)
	img.fill_rect(Rect2i(5, 0, WING_SIZE.x - 5, WING_SIZE.y), Palette.INK_DARK)
	var area := EAST_FLOOR
	_wing_room(img, area, [area.position.x + 76], Palette.BLUEBELL_LIGHT, Palette.PETAL_WHITE, Palette.BLUEBELL_MID)
	# Quadro com o lago e retrato.
	_rect(img, area.position.x + 20, 14, 18, 14, Palette.SHOP_PLUM)
	_rect(img, area.position.x + 21, 15, 16, 12, Palette.GOLD_SHADE)
	_rect(img, area.position.x + 22, 16, 14, 10, Palette.ELEM_WATER)
	_rect(img, area.position.x + 22, 22, 14, 4, Palette.LEAF_HIGHLIGHT)
	_rect(img, area.position.x + 30, 17, 3, 3, Palette.GOLD_LIGHT)
	_rect(img, area.position.x + 126, 15, 13, 14, Palette.SHOP_PLUM)
	_rect(img, area.position.x + 127, 16, 11, 12, Palette.GOLD_SHADE)
	_rect(img, area.position.x + 128, 17, 9, 10, Palette.BLUEBELL_LIGHT)
	_rect(img, area.position.x + 131, 19, 3, 2, Palette.C_HAIR)
	_rect(img, area.position.x + 131, 21, 3, 2, Palette.C_SKIN)
	_rect(img, area.position.x + 130, 23, 5, 4, Palette.BERRY)
	Base._round_rug(img, area.position.x + 80, 112, 34, 18)
	_passage(img, EAST_PASSAGE)
	return img


## Cozinha (a oeste da sala): azulejos brancos ate' a meia-parede, prateleira
## de potes, panelas penduradas e piso de lajotas.
static func room_west() -> Image:
	var img := Base._image(WING_SIZE)
	img.fill_rect(Rect2i(0, 0, WING_SIZE.x - 5, WING_SIZE.y), Palette.INK_DARK)
	var area := WEST_FLOOR
	_wing_room(img, area, [area.position.x + 120], Palette.HUD_PAPER_LIGHT, Palette.HUD_PAPER, Palette.HUD_PAPER_SHADE)
	# Azulejos (grade) no lugar do papel de parede.
	for y in range(WALL_TOP + 8, 33, 6):
		_rect(img, area.position.x + 5, y, area.size.x - 10, 1, Palette.HUD_PAPER_SHADE)
	for x in range(area.position.x + 5, area.end.x - 5, 6):
		_rect(img, x, WALL_TOP + 8, 1, 25, Palette.HUD_PAPER_SHADE)
	for k in 5:
		_rect(img, area.position.x + 10 + k * 24, 20, 4, 4, Palette.BLUEBELL_MID)
	# Prateleira com potes e panelas penduradas.
	_rect(img, area.position.x + 14, 18, 60, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, area.position.x + 14, 17, 60, 1, Palette.SHOP_WOOD_LIGHT)
	var jars: Array[Color] = [Palette.BERRY, Palette.GOLD, Palette.LEAF_MID, Palette.CARROT_ORANGE, Palette.FLOWER_PINK]
	for k in jars.size():
		var jx := area.position.x + 18 + k * 11
		_rect(img, jx, 10, 7, 7, Palette.HUD_PAPER_SHADE)
		_rect(img, jx + 1, 12, 5, 5, jars[k])
		_rect(img, jx, 9, 7, 2, Palette.SHOP_WOOD_MID)
	for k in 3:
		var px := area.position.x + 92 + k * 12
		_rect(img, px + 3, 9, 1, 6, Palette.ROCK_OUTLINE)
		_rect(img, px, 15, 8, 7, Palette.ROCK_DARK)
		_rect(img, px + 1, 15, 6, 1, Palette.ROCK_LIGHT)
		_rect(img, px + 8, 17, 3, 1, Palette.ROCK_DARK)
	# Lajotas no piso (por cima das tabuas).
	for y in range(area.position.y, area.end.y, 16):
		for x in range(area.position.x, area.end.x, 16):
			var light := ((x - area.position.x) / 16 + (y - area.position.y) / 16) % 2 == 0
			_rect(img, x, y, 16, 16, Palette.SHOP_FLOOR_LIGHT if light else Palette.SHOP_FLOOR_MID)
			_rect(img, x, y, 16, 1, Palette.SHOP_FLOOR_DARK)
			_rect(img, x, y, 1, 16, Palette.SHOP_FLOOR_DARK)
	_cloth_rug(img, Rect2i(area.position.x + 50, 96, 60, 30))
	_passage(img, WEST_PASSAGE)
	return img


## Parede, piso e janela de um comodo novo (mesmo estilo da sala).
static func _wing_room(img: Image, area: Rect2i, windows: Array, paper: Color, stripe: Color, dot: Color) -> void:
	var x := area.position.x
	var w := area.size.x
	Base._frame(img, Rect2i(x, WALL_TOP, w, area.end.y - WALL_TOP), Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	var sun: Array = []
	for cx: int in windows:
		sun.append([cx - 4, 50, 26, 62])
	Base._floor(img, area, sun)
	_rect(img, x, WALL_TOP, w, 44, paper)
	for sx in range(x + 4, x + w, 12):
		_rect(img, sx, 8, 5, 26, stripe)
	for sx in range(x + 11, x + w, 24):
		for sy: int in [13, 25]:
			_rect(img, sx, sy, 2, 2, dot)
	_rect(img, x, WALL_TOP, w, 4, Palette.SHOP_WOOD_MID)
	_rect(img, x, WALL_TOP, w, 1, Palette.SHOP_WOOD_LIGHT)
	_rect(img, x, 8, w, 1, Palette.SHOP_WOOD_DARK)
	for bx: int in [x, x + w - 5]:
		_rect(img, bx, 8, 5, 26, Palette.SHOP_WOOD_MID)
		_rect(img, bx, 8, 1, 26, Palette.SHOP_WOOD_LIGHT)
		_rect(img, bx + 4, 8, 1, 26, Palette.SHOP_WOOD_DARK)
	Base._wainscot(img, x, 33, w, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.SHOP_FLOOR_LIGHT)
	for cx: int in windows:
		Base._window(img, cx - 9, 13, Palette.SHOP_WOOD_DARK)
		for cu: int in [cx - 13, cx + 8]:
			_rect(img, cu, 12, 5, 19, Palette.SHOP_RUG_DARK)
			_rect(img, cu + 1, 12, 2, 18, Palette.SHOP_RUG)
		_rect(img, cx - 15, 11, 30, 1, Palette.SHOP_WOOD_DEEP)


## Corredor curto entre a sala e o comodo: moldura em cima e embaixo, piso.
static func _passage(img: Image, passage: Rect2i) -> void:
	Base._frame(img, passage, Palette.SHOP_PLUM, Palette.SHOP_WINE_DARK)
	Base._floor(img, passage, [])
	_rect(img, passage.position.x, passage.position.y, passage.size.x, 2, Palette.SHOP_FLOOR_DARK)


# ---------------------------------------------------------------- marcenaria

## Marcenaria da vila: telhado verde-musgo, parede de tabuas, porta de
## celeiro, janela com serrote pendurado e pilha de toras do lado.
static func carpentry_facade() -> Image:
	var img := Base._image(CARPENTRY_SIZE)
	TownArt._roof(img, 12, 46, 11, Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_OUTLINE)
	# Janela redonda do sotao com uma serra circular desenhada.
	_rect(img, 40, 20, 16, 16, Palette.SHOP_WOOD_DEEP)
	_rect(img, 41, 21, 14, 14, Palette.HUD_PAPER)
	Base._disc(img, 48, 28, 5, Palette.ROCK_LIGHT)
	Base._disc(img, 48, 28, 2, Palette.ROCK_DARK)
	for k in 8:
		var a := k * TAU / 8.0
		_rect(img, 48 + int(round(cos(a) * 6)), 28 + int(round(sin(a) * 6)), 1, 1, Palette.ROCK_OUTLINE)
	# Beiral e parede de tabuas largas.
	_rect(img, 1, 45, 94, 2, Palette.SHOP_WOOD_DEEP)
	_rect(img, 4, 47, 88, 40, Palette.WOOD_MID)
	for x in range(4, 92, 8):
		_rect(img, x, 47, 1, 40, Palette.WOOD_SHADE)
		_rect(img, x + 1, 47, 1, 40, Palette.WOOD_LIGHT)
	_rect(img, 4, 47, 88, 2, Palette.WOOD_SHADE)
	# Placa (Label na cena).
	_rect(img, 20, 48, 56, 10, Palette.SHOP_WOOD_DEEP)
	_rect(img, 21, 49, 54, 8, Palette.SHOP_FLOOR_SUN)
	_rect(img, 21, 56, 54, 1, Palette.SHOP_WOOD_LIGHT)
	# Janela com serrote pendurado ao lado.
	_rect(img, 8, 59, 18, 15, Palette.WOOD_DEEP)
	_rect(img, 9, 60, 16, 13, Palette.GOLD_LIGHT)
	_rect(img, 9, 60, 6, 5, Palette.FLOWER_YELLOW)
	_rect(img, 16, 60, 1, 13, Palette.WOOD_DEEP)
	_rect(img, 9, 66, 16, 1, Palette.WOOD_DEEP)
	_rect(img, 7, 74, 20, 2, Palette.WOOD_LIGHT)
	_rect(img, 30, 62, 3, 4, Palette.SHOP_WOOD_DARK)
	_rect(img, 29, 66, 5, 10, Palette.ROCK_LIGHT)
	for y in range(67, 76, 2):
		_rect(img, 28, y, 1, 1, Palette.ROCK_DARK)
	# Porta de celeiro (tabuas em X), no meio.
	_rect(img, 37, 62, 22, 25, Palette.WOOD_DEEP)
	_rect(img, 38, 63, 20, 24, Palette.TRUNK_LIGHT)
	_rect(img, 47, 63, 2, 24, Palette.WOOD_DEEP)
	for k in 20:
		_rect(img, 38 + k, 63 + k * 24 / 20, 1, 2, Palette.WOOD_SHADE)
		_rect(img, 57 - k, 63 + k * 24 / 20, 1, 2, Palette.WOOD_SHADE)
	_rect(img, 44, 74, 2, 2, Palette.GOLD)
	_rect(img, 50, 74, 2, 2, Palette.GOLD)
	# Pilha de toras e tabuas encostadas a direita.
	for k in 3:
		for j in 3 - k:
			var cx := 70 + j * 7 + k * 3
			var cy := 82 - k * 6
			Base._disc(img, cx, cy, 3, Palette.TRUNK_DARK)
			Base._disc(img, cx, cy, 2, Palette.TRUNK_LIGHT)
			_rect(img, cx, cy, 1, 1, Palette.WOOD_SHADE)
	for k in 3:
		_rect(img, 86 + k * 2, 56 + k, 2, 30 - k, Palette.SHOP_WOOD_LIGHT if k % 2 == 0 else Palette.SHOP_WOOD_MID)
	# Alicerce e degrau.
	_rect(img, 2, 87, 92, 3, Palette.ROCK_MID)
	_rect(img, 2, 87, 92, 1, Palette.ROCK_LIGHT)
	for x in range(8, 92, 12):
		_rect(img, x, 88, 1, 2, Palette.ROCK_DARK)
	_rect(img, 35, 87, 26, 3, Palette.ROCK_LIGHT)
	_rect(img, 35, 89, 26, 1, Palette.ROCK_DARK)
	Civic._ink_outline(img)
	return img


## Oficina (mesma planta do hospital): parede de tabuas com ferramentas,
## piso com serragem e plantas das casas pregadas num quadro.
static func carpentry_room() -> Image:
	var img := Civic._room_frame()
	var area := Civic.FLOOR
	Base._floor(img, area, [[60, 62, 44, 106], [236, 62, 44, 106]])
	Base._floor(img, Civic.DOOR, [])
	# Parede de tabuas.
	_rect(img, area.position.x, 16, area.size.x, 44, Palette.SHOP_WOOD_LIGHT)
	for x in range(area.position.x, area.end.x, 8):
		_rect(img, x, 20, 1, 40, Palette.SHOP_WOOD_MID)
	_rect(img, area.position.x, 16, area.size.x, 3, Palette.SHOP_WOOD_MID)
	_rect(img, area.position.x, 19, area.size.x, 1, Palette.SHOP_WOOD_DARK)
	Civic._wainscot(img, Palette.SHOP_WOOD_MID, Palette.SHOP_WOOD_DARK, Palette.SHOP_FLOOR_LIGHT)
	Civic._window(img, 82, Palette.LEAF_MID, Palette.LEAF_DARK)
	Civic._window(img, 270, Palette.LEAF_MID, Palette.LEAF_DARK)
	# Quadro de ferramentas atras do balcao.
	Civic._board(img, 128, 22, 44, 22, Palette.SHOP_FLOOR_MID)
	_rect(img, 132, 26, 2, 14, Palette.SHOP_WOOD_DARK)
	_rect(img, 131, 26, 4, 4, Palette.ROCK_MID)
	_rect(img, 139, 25, 12, 4, Palette.ROCK_LIGHT)
	_rect(img, 141, 29, 2, 11, Palette.SHOP_WOOD_DARK)
	for y in range(26, 40, 2):
		_rect(img, 155, y, 1, 1, Palette.ROCK_DARK)
	_rect(img, 156, 25, 4, 15, Palette.ROCK_LIGHT)
	_rect(img, 156, 25, 4, 2, Palette.SHOP_WOOD_DARK)
	_rect(img, 163, 28, 6, 6, Palette.ROCK_MID)
	_rect(img, 165, 34, 2, 6, Palette.SHOP_WOOD_DARK)
	# Planta das casas (papel azul) pregada na parede.
	Civic._board(img, 182, 24, 40, 20, Palette.BLUEBELL_MID)
	for x: int in [188, 204]:
		_rect(img, x, 34, 12, 7, Palette.PETAL_WHITE)
		_rect(img, x + 1, 35, 10, 5, Palette.BLUEBELL_MID)
		for k in 6:
			_rect(img, x + k, 33 - k, 1, 1, Palette.PETAL_WHITE)
			_rect(img, x + 11 - k, 33 - k, 1, 1, Palette.PETAL_WHITE)
	_rect(img, 184, 26, 6, 1, Palette.PETAL_WHITE)
	# Serragem no chao, perto das bancadas.
	for p: Vector2i in [Vector2i(48, 132), Vector2i(62, 140), Vector2i(90, 136), Vector2i(258, 134),
			Vector2i(280, 142), Vector2i(300, 130), Vector2i(70, 152), Vector2i(290, 156)]:
		_rect(img, p.x, p.y, 3, 1, Palette.SHOP_FLOOR_SUN)
		_rect(img, p.x + 1, p.y + 1, 2, 1, Palette.WOOD_LIGHT)
	_cloth_rug(img, Rect2i(162, 112, 28, 54))
	Civic._doorstep(img, Palette.SHOP_FLOOR_DARK, Palette.SHOP_WOOD_DARK, Palette.SHOP_WOOD_DEEP)
	return img


## Bancada de marceneiro com torno, plaina e uma tabua sendo serrada.
static func workbench() -> Image:
	var img := Base._image(Vector2i(60, 30))
	_rect(img, 1, 8, 58, 7, Palette.SHOP_FLOOR_MID)
	_rect(img, 1, 8, 58, 1, Palette.SHOP_FLOOR_SUN)
	_rect(img, 1, 14, 58, 2, Palette.SHOP_WOOD_DEEP)
	for x: int in [3, 53]:
		_rect(img, x, 16, 4, 13, Palette.SHOP_WOOD_DARK)
		_rect(img, x, 16, 1, 13, Palette.SHOP_WOOD_MID)
	_rect(img, 7, 22, 46, 3, Palette.SHOP_WOOD_MID)
	_rect(img, 7, 22, 46, 1, Palette.SHOP_WOOD_LIGHT)
	# Tabua com o serrote.
	_rect(img, 8, 5, 30, 4, Palette.SHOP_WOOD_LIGHT)
	_rect(img, 8, 8, 30, 1, Palette.SHOP_WOOD_MID)
	_rect(img, 26, 0, 10, 6, Palette.ROCK_LIGHT)
	_rect(img, 34, 0, 4, 3, Palette.SHOP_WOOD_DARK)
	for x in range(26, 36, 2):
		_rect(img, x, 5, 1, 1, Palette.ROCK_DARK)
	# Torno na ponta e plaina.
	_rect(img, 46, 4, 8, 6, Palette.ROCK_MID)
	_rect(img, 46, 4, 8, 1, Palette.ROCK_LIGHT)
	_rect(img, 49, 2, 2, 2, Palette.ROCK_DARK)
	_rect(img, 40, 6, 5, 3, Palette.BERRY)
	_rect(img, 41, 5, 2, 1, Palette.SHOP_WOOD_DARK)
	Base._outline(img, Palette.INK_DARK)
	return img


## Estante de tabuas e ripas encostadas, com latas de verniz.
static func lumber_rack() -> Image:
	var img := Base._image(Vector2i(44, 48))
	_rect(img, 2, 2, 4, 44, Palette.SHOP_WOOD_DARK)
	_rect(img, 38, 2, 4, 44, Palette.SHOP_WOOD_DARK)
	for y: int in [12, 24, 36]:
		_rect(img, 2, y, 40, 3, Palette.SHOP_WOOD_MID)
		_rect(img, 2, y, 40, 1, Palette.SHOP_WOOD_LIGHT)
	var tones: Array[Color] = [Palette.SHOP_WOOD_LIGHT, Palette.TRUNK_LIGHT, Palette.WOOD_MID, Palette.SHOP_FLOOR_SUN]
	for shelf in 3:
		for k in 4:
			_rect(img, 7 + k * 8, 4 + shelf * 12, 7, 8, tones[(k + shelf) % tones.size()])
			_rect(img, 7 + k * 8, 4 + shelf * 12, 7, 1, Palette.SHOP_WOOD_DARK)
	for k in 3:
		var cx := 10 + k * 11
		_rect(img, cx, 39, 7, 7, Palette.ROCK_MID)
		_rect(img, cx, 39, 7, 2, Palette.ROCK_LIGHT)
		_rect(img, cx + 1, 42, 5, 2, [Palette.BERRY, Palette.GOLD, Palette.LEAF_MID][k])
	Base._outline(img, Palette.INK_DARK)
	return img


# ---------------------------------------------------------------- pecas

static func _chimney(img: Image, x: int, top: int, height: int) -> void:
	_rect(img, x, top, 10, height, Palette.ROCK_MID)
	_rect(img, x - 1, top, 12, 2, Palette.ROCK_DARK)
	for y in range(top + 5, top + height, 4):
		_rect(img, x, y, 10, 1, Palette.ROCK_DARK)
	_rect(img, x + 8, top + 2, 2, height - 2, Palette.ROCK_DARK)
	_rect(img, x + 1, top + 3, 2, 1, Palette.ROCK_LIGHT)
	_rect(img, x + 4, top + 7, 2, 1, Palette.ROCK_LIGHT)


## Agua-furtada: telhadinho com janela acesa.
static func _dormer(img: Image, x: int, y: int) -> void:
	_rect(img, x, y + 4, 24, 16, Palette.HUD_PAPER)
	_rect(img, x, y + 4, 24, 1, Palette.HUD_PAPER_SHADE)
	for k in 6:
		_rect(img, x - 2 + k * 2, y + 4 - k, 28 - k * 4, 1, Palette.C_BAND if k % 2 == 0 else Palette.BERRY)
	_rect(img, x - 2, y + 4, 28, 2, Palette.WOOD_DEEP)
	_rect(img, x + 6, y + 8, 12, 10, Palette.WOOD_DEEP)
	_rect(img, x + 7, y + 9, 10, 8, Palette.GOLD_LIGHT)
	_rect(img, x + 11, y + 9, 2, 8, Palette.WOOD_DEEP)
	_rect(img, x + 7, y + 9, 3, 3, Palette.FLOWER_YELLOW)


## Janela com venezianas verdes e floreira.
static func _house_window(img: Image, x: int, y: int) -> void:
	_rect(img, x - 4, y, 4, 14, Palette.LEAF_DARK)
	_rect(img, x + 14, y, 4, 14, Palette.LEAF_DARK)
	for k in range(y + 2, y + 13, 3):
		_rect(img, x - 3, k, 2, 1, Palette.LEAF_MID)
		_rect(img, x + 15, k, 2, 1, Palette.LEAF_MID)
	_rect(img, x, y, 14, 14, Palette.WOOD_DEEP)
	_rect(img, x + 1, y + 1, 12, 12, Palette.GOLD_LIGHT)
	_rect(img, x + 1, y + 1, 5, 4, Palette.FLOWER_YELLOW)
	_rect(img, x + 7, y + 1, 1, 12, Palette.WOOD_DEEP)
	_rect(img, x + 1, y + 7, 12, 1, Palette.WOOD_DEEP)
	_rect(img, x + 8, y + 8, 5, 5, Palette.GOLD)
	_rect(img, x - 2, y + 14, 18, 3, Palette.WOOD_SHADE)
	_rect(img, x - 2, y + 14, 18, 1, Palette.WOOD_LIGHT)
	for k in range(x - 1, x + 15, 3):
		_rect(img, k, y + 12, 2, 2, Palette.LEAF_MID)
	for k in range(x, x + 15, 5):
		_rect(img, k, y + 11, 1, 1, Palette.FLOWER_PINK)
	for k in range(x + 2, x + 15, 5):
		_rect(img, k, y + 11, 1, 1, Palette.FLOWER_YELLOW)


static func _door(img: Image, x: int, y: int, w: int, h: int) -> void:
	_rect(img, x, y, w, h, Palette.WOOD_DEEP)
	_rect(img, x + 1, y + 1, w - 2, h - 1, Palette.LEAF_DARK)
	_rect(img, x + 3, y + 3, w - 6, 7, Palette.GOLD_LIGHT)
	_rect(img, x + w / 2, y + 3, 1, 7, Palette.LEAF_DARK)
	_rect(img, x + 3, y + 13, w - 6, h - 15, Palette.FOREST_LEAF_DEEP)
	_rect(img, x + w - 5, y + h / 2 + 2, 2, 2, Palette.GOLD_BRIGHT)


static func _lantern(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 5, 1, Palette.INK_DARK)
	_rect(img, x, y + 1, 5, 6, Palette.GOLD_BRIGHT)
	_rect(img, x + 1, y + 2, 3, 3, Palette.GOLD_LIGHT)
	_rect(img, x, y + 7, 5, 1, Palette.INK_DARK)


static func _pot(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 6, 5, Palette.CARROT_DARK)
	_rect(img, x, y, 6, 1, Palette.CARROT_ORANGE)
	_rect(img, x + 1, y - 4, 4, 4, Palette.LEAF_MID)
	_rect(img, x + 2, y - 5, 2, 1, Palette.FLOWER_PINK)


## Canteiro baixo rente ao alicerce: terra, folhas e flores alternadas.
static func _flower_bed(img: Image, x: int, y: int, w: int) -> void:
	_rect(img, x, y, w, 3, Palette.DIRT_DARK)
	for k in range(x, x + w, 3):
		_rect(img, k, y - 2, 2, 2, Palette.LEAF_MID)
	for k in range(x + 1, x + w, 4):
		_rect(img, k, y - 3, 1, 1, Palette.FLOWER_PINK if (k / 4) % 2 == 0 else Palette.FLOWER_YELLOW)


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	Base._rect(img, x, y, w, h, color)


## Passadeira de pano (mesma da loja de moveis).
static func _cloth_rug(img: Image, r: Rect2i) -> void:
	load("res://tools/furniture_shop_art.gd").call("_rug", img, r, Palette.CARROT_DARK, Palette.SHOP_FLOOR_SUN)
