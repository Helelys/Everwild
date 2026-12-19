extends SceneTree
## Gera os PNGs provisórios de Pixel Art do projeto (personagem, props e tiles).
##
## Nenhuma imagem externa é usada: tudo é desenhado pixel a pixel com a API de
## Image do Godot. Uso:
##   godot --headless --path . --script res://tools/generate_pixel_art.gd

const CHARACTER_SHEET_PATH := "res://assets/characters/player/player_sheet.png"
const TREE_PATH := "res://assets/environment/props/tree.png"
const ROCK_PATH := "res://assets/environment/props/rock.png"
const BUSH_PATH := "res://assets/environment/props/bush.png"
const TILESET_ATLAS_PATH := "res://assets/environment/tileset_atlas.png"
const PLOT_TILES_PATH := "res://assets/farming/plot_tiles.png"
const CROP_STAGES_PATH := "res://assets/farming/crop_stages.png"
const PLOT_CURSOR_PATH := "res://assets/farming/plot_cursor.png"
const HARVEST_CARROT_PATH := "res://assets/farming/harvest_carrot.png"
const SELL_BOX_PATH := "res://assets/objects/sell_box.png"
const UI_PANEL_PATH := "res://assets/ui/panel.png"
const UI_SLOT_PATH := "res://assets/ui/slot.png"
const UI_COIN_PATH := "res://assets/ui/coin.png"
const FOREST_ATLAS_PATH := "res://assets/environment/forest_atlas.png"
const TREE_BIG_PATH := "res://assets/environment/props/tree_big.png"
const PINE_PATH := "res://assets/environment/props/pine.png"
const BUSH_FOREST_PATH := "res://assets/environment/props/bush_forest.png"
const ROCK_MOSSY_PATH := "res://assets/environment/props/rock_mossy.png"
const CANOPY_SHADOW_PATH := "res://assets/environment/props/canopy_shadow.png"
const GATE_PATH := "res://assets/objects/gate.png"
const GATE_FOREST_PATH := "res://assets/objects/gate_forest.png"
const UI_RUBY_PATH := "res://assets/ui/ruby.png"
const MONSTERS_DIR := "res://assets/monsters/"
const V5Icon := preload("res://tools/v5_icon.gd")
const PREVIEW_DIR := "res://tools/_preview/"

# --- Folha de sprites do personagem ---
# Desenho em tools/player_art.gd (6 poses x 4 direcoes de quadros 16x24).
const PlayerArt := preload("res://tools/player_art.gd")

# --- Paleta central (Etapa V1) ---
# Todas as cores vivem em scripts/art/palette.gd (fonte unica de verdade).
# Aqui so consumimos tokens; nao ha cor literal fora de MONSTER_ART
# (ficha de cada criatura, reformulada na V2).
const Palette := preload("res://scripts/art/palette.gd")


# --- Monstros (Etapa 7: 14 criaturas) ---
# Cada entrada e' um monstro desenhado pelo gerador parametrico
# (_draw_monster): "body" (round/drop/serpent/moth), "ears"
# (round/pointy/horns/none), "crest" (flame/leaves/fin/spines/halo/flower/
# antennae/none), "tail" (flame/fin/curve/none), "cheeks" (bool) e a paleta
# outline/deep/dark/mid/light/highlight/belly/eye/accent.
const MONSTER_ART: Array[Dictionary] = [
	{
		"id": "varkhan", "body": "round", "ears": "pointy", "crest": "flame",
		"tail": "flame", "cheeks": false,
		"outline": Color("3a120c"), "deep": Color("8f2a1c"), "dark": Color("c23c1f"),
		"mid": Color("e8632a"), "light": Color("f79a3c"), "highlight": Color("ffd166"),
		"belly": Color("fff3b0"), "eye": Color("2b1512"), "accent": Color("ffd166"),
	},
	{
		"id": "nerith", "body": "drop", "ears": "none", "crest": "none",
		"tail": "fin", "cheeks": false,
		"outline": Color("102a4a"), "deep": Color("1d4f96"), "dark": Color("2a6fbe"),
		"mid": Color("3f93da"), "light": Color("6cc0f0"), "highlight": Color("bdeaff"),
		"belly": Color("e2f7ff"), "eye": Color("10203a"), "accent": Color("9be07a"),
	},
	{
		"id": "sylvarn", "body": "round", "ears": "none", "crest": "leaves",
		"tail": "none", "cheeks": true,
		"outline": Color("14300f"), "deep": Color("2f6b32"), "dark": Color("3f8a3f"),
		"mid": Color("5fb254"), "light": Color("86cf68"), "highlight": Color("b8e888"),
		"belly": Color("eaf5c4"), "eye": Color("1c2b16"), "accent": Color("e8a4a4"),
	},
	{
		"id": "kaedron", "body": "round", "ears": "round", "crest": "none",
		"tail": "curve", "cheeks": true,
		"outline": Color("3a2a1c"), "deep": Color("7a5a3a"), "dark": Color("a9835a"),
		"mid": Color("d2b083"), "light": Color("ecd3a8"), "highlight": Color("fbf0d8"),
		"belly": Color("fff6e6"), "eye": Color("2a1d14"), "accent": Color("d99a86"),
	},
	{
		"id": "thalassor", "body": "serpent", "ears": "none", "crest": "fin",
		"tail": "none", "cheeks": false,
		"outline": Color("0e2440"), "deep": Color("14406f"), "dark": Color("1e5f96"),
		"mid": Color("2f84b8"), "light": Color("58b0d8"), "highlight": Color("a8e0f5"),
		"belly": Color("dff5ff"), "eye": Color("0c1c30"), "accent": Color("ffd166"),
	},
	{
		"id": "nymbryalis", "body": "moth", "ears": "none", "crest": "antennae",
		"tail": "none", "cheeks": false,
		"outline": Color("241c3a"), "deep": Color("4a3a6e"), "dark": Color("6b5a96"),
		"mid": Color("8f7fc0"), "light": Color("b7a9e0"), "highlight": Color("e0d8ff"),
		"belly": Color("f5f0ff"), "eye": Color("1a1428"), "accent": Color("7cc8ff"),
	},
	{
		"id": "zarveth", "body": "round", "ears": "pointy", "crest": "spines",
		"tail": "curve", "cheeks": false,
		"outline": Color("1a2e10"), "deep": Color("3b5a1c"), "dark": Color("557a26"),
		"mid": Color("7a9c38"), "light": Color("9fbe55"), "highlight": Color("c8dd7c"),
		"belly": Color("eaf0c0"), "eye": Color("1a2410"), "accent": Color("e0b84a"),
	},
	{
		"id": "caldrak", "body": "round", "ears": "horns", "crest": "flame",
		"tail": "flame", "cheeks": false,
		"outline": Color("2f0f0a"), "deep": Color("7a1c14"), "dark": Color("a82a1a"),
		"mid": Color("d64a24"), "light": Color("f07a34"), "highlight": Color("ffc45c"),
		"belly": Color("ffe9a8"), "eye": Color("1f0f0a"), "accent": Color("ffd166"),
	},
	{
		"id": "verdaryn", "body": "round", "ears": "round", "crest": "leaves",
		"tail": "curve", "cheeks": true,
		"outline": Color("122a14"), "deep": Color("2a4f2c"), "dark": Color("3a6e3a"),
		"mid": Color("528c48"), "light": Color("74ad5e"), "highlight": Color("a3cf84"),
		"belly": Color("d9ecc0"), "eye": Color("152014"), "accent": Color("8fd0a0"),
	},
	{
		"id": "elarion", "body": "drop", "ears": "none", "crest": "halo",
		"tail": "fin", "cheeks": false,
		"outline": Color("0f2a44"), "deep": Color("1b4a7a"), "dark": Color("26689e"),
		"mid": Color("3a8cc4"), "light": Color("62b4e4"), "highlight": Color("b8ecff"),
		"belly": Color("eafaff"), "eye": Color("102038"), "accent": Color("f5e6a0"),
	},
	{
		"id": "morvane", "body": "round", "ears": "horns", "crest": "spines",
		"tail": "curve", "cheeks": false,
		"outline": Color("2a1c18"), "deep": Color("4f3a34"), "dark": Color("6e544a"),
		"mid": Color("937468"), "light": Color("b89c8c"), "highlight": Color("dcc6b6"),
		"belly": Color("efdfd2"), "eye": Color("1a1210"), "accent": Color("c85a4a"),
	},
	{
		"id": "ravok", "body": "round", "ears": "pointy", "crest": "flame",
		"tail": "flame", "cheeks": false,
		"outline": Color("3a1c10"), "deep": Color("7a3a1a"), "dark": Color("a85626"),
		"mid": Color("d07a38"), "light": Color("efa055"), "highlight": Color("ffcf7a"),
		"belly": Color("ffebb8"), "eye": Color("2a1610"), "accent": Color("ff8a4a"),
	},
	{
		"id": "myrthalis", "body": "drop", "ears": "none", "crest": "flower",
		"tail": "fin", "cheeks": false,
		"outline": Color("102a2a"), "deep": Color("1d4f52"), "dark": Color("27706e"),
		"mid": Color("3a938a"), "light": Color("62b8a8"), "highlight": Color("b0e8d8"),
		"belly": Color("e8fff4"), "eye": Color("0e2020"), "accent": Color("f0a8c0"),
	},
	{
		"id": "draeven", "body": "serpent", "ears": "horns", "crest": "fin",
		"tail": "flame", "cheeks": false,
		"outline": Color("2b1010"), "deep": Color("6e1e22"), "dark": Color("9c2e30"),
		"mid": Color("c84a3e"), "light": Color("e8735a"), "highlight": Color("ffae80"),
		"belly": Color("ffdcc0"), "eye": Color("1f1010"), "accent": Color("ffd166"),
	},
]


func _initialize() -> void:
	_build_character_sheet()
	_build_tree()
	_build_rock()
	_build_bush()
	_build_tileset_atlas()
	_build_plot_tiles()
	_build_crop_stages()
	_build_plot_cursor()
	_build_harvest_carrot()
	_build_sell_box()
	_build_ui_panel()
	_build_ui_slot()
	_build_ui_coin()
	_build_ui_ruby()
	_build_forest_atlas()
	_build_tree_big()
	_build_pine()
	_build_bush_forest()
	_build_rock_mossy()
	_build_canopy_shadow()
	_build_gates()
	_build_monsters()
	print("Pixel art gerada com sucesso.")
	quit(0)


# ---------------------------------------------------------------- personagem

func _build_character_sheet() -> void:
	var sheet: Image = PlayerArt.build_sheet()
	_save_png(sheet, CHARACTER_SHEET_PATH)
	_save_preview(sheet, "character_sheet_preview.png", 6)


# ---------------------------------------------------------------------- props

func _build_tree() -> void:
	var img := Image.create_empty(32, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Tronco (base do tronco em y=46, deixando 1px de folga no rodape).
	_rect(img, 14, 30, 4, 16, Palette.TRUNK)
	_rect(img, 14, 30, 1, 16, Palette.TRUNK_LIGHT)
	_rect(img, 17, 30, 1, 16, Palette.TRUNK_DARK)
	_rect(img, 13, 45, 6, 2, Palette.TRUNK_DARK)
	for i in range(33, 44, 4):
		_plot(img, 15 + (i % 2), i, Palette.TRUNK_DARK)
	# Copa: camadas de folhagem.
	_ellipse(img, 16.0, 20.0, 14.0, 13.0, Palette.LEAF_DARK)
	_ellipse(img, 14.0, 17.0, 11.0, 10.0, Palette.LEAF_MID)
	_ellipse(img, 10.0, 12.0, 6.0, 5.0, Palette.LEAF_LIGHT)
	_ellipse(img, 19.0, 10.0, 6.0, 5.0, Palette.LEAF_LIGHT)
	_ellipse(img, 22.0, 22.0, 6.0, 5.0, Palette.LEAF_DARK)
	_ellipse(img, 9.0, 11.0, 3.0, 2.0, Palette.LEAF_HIGHLIGHT)
	_ellipse(img, 19.0, 8.0, 3.0, 2.0, Palette.LEAF_HIGHLIGHT)
	# Textura de folhas (pontinhos determinísticos dentro da copa).
	for y in range(5, 34):
		for x in range(1, 31):
			if img.get_pixel(x, y).a == 0.0:
				continue
			var h := _hash(x, y, 11) % 100
			if h < 9:
				_plot(img, x, y, Palette.LEAF_LIGHT)
			elif h < 17:
				_plot(img, x, y, Palette.LEAF_DARK)
	_add_outline(img, Palette.LEAF_OUTLINE)
	_save_png(img, TREE_PATH)
	_save_preview(img, "tree_preview.png", 5)


func _build_rock() -> void:
	var img := Image.create_empty(16, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_ellipse(img, 7.5, 8.0, 6.5, 5.5, Palette.ROCK_MID)
	_ellipse(img, 6.0, 6.0, 3.5, 2.5, Palette.ROCK_LIGHT)
	_ellipse(img, 10.0, 10.0, 4.0, 2.5, Palette.ROCK_DARK)
	_plot(img, 6, 7, Palette.ROCK_DARK)
	_plot(img, 7, 8, Palette.ROCK_DARK)
	_plot(img, 9, 5, Palette.ROCK_LIGHT)
	_add_outline(img, Palette.ROCK_OUTLINE)
	_save_png(img, ROCK_PATH)
	_save_preview(img, "rock_preview.png", 8)


func _build_bush() -> void:
	var img := Image.create_empty(16, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_ellipse(img, 8.0, 8.5, 7.0, 5.0, Palette.LEAF_DARK)
	_ellipse(img, 7.0, 7.5, 6.0, 4.5, Palette.LEAF_MID)
	_ellipse(img, 5.0, 6.0, 3.0, 2.5, Palette.LEAF_LIGHT)
	_ellipse(img, 10.0, 6.5, 3.0, 2.2, Palette.LEAF_LIGHT)
	_plot(img, 5, 9, Palette.BERRY)
	_plot(img, 9, 10, Palette.BERRY)
	_plot(img, 11, 8, Palette.BERRY)
	_add_outline(img, Palette.LEAF_OUTLINE)
	_save_png(img, BUSH_PATH)
	_save_preview(img, "bush_preview.png", 8)


# ------------------------------------------------------------------- tileset

func _build_tileset_atlas() -> void:
	var atlas := Image.create_empty(16 * 16, 3 * 16, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	# Linha 0: 0..3 grama | 4..7 terra central | 8..11 terra com canto arredondado.
	for i in 4:
		_blit_tile(atlas, _grass_tile(i), Vector2i(i, 0))
	for i in 4:
		_blit_tile(atlas, _dirt_tile(15, 100 + i), Vector2i(4 + i, 0))
	for corner in 4:
		_blit_tile(atlas, _dirt_corner_tile(corner), Vector2i(8 + corner, 0))
	# Linha 1: 0..15 terra com borda de grama (mascara dos 4 vizinhos).
	for mask in 16:
		_blit_tile(atlas, _dirt_tile(mask, 200 + mask), Vector2i(mask, 1))
	# Linha 2: 0..7 decoracoes.
	var decor: Array[Image] = [
		_flower_tile(0), _flower_tile(1), _flower_tile(2),
		_tall_grass_tile(0), _tall_grass_tile(1),
		_pebble_tile(0), _pebble_tile(1),
		_twig_tile(),
	]
	for i in decor.size():
		_blit_tile(atlas, decor[i], Vector2i(i, 2))
	_save_png(atlas, TILESET_ATLAS_PATH)
	_save_preview(atlas, "tileset_atlas_preview.png", 4)


func _blit_tile(atlas: Image, tile: Image, cell: Vector2i) -> void:
	atlas.blit_rect(tile, Rect2i(0, 0, 16, 16), Vector2i(cell.x * 16, cell.y * 16))


func _grass_tile(variant: int) -> Image:
	var img := _new_tile()
	img.fill(Palette.GRASS_BASE)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 31 + variant * 7) % 100
			if h < 7:
				_plot(img, x, y, Palette.GRASS_LIGHT)
			elif h < 13:
				_plot(img, x, y, Palette.GRASS_DARK)
	# Pequenos tufos de grama (2 pixels verticais).
	for i in 2:
		var tx := _hash(i, 3, 91 + variant) % 16
		var ty := 2 + _hash(i, 5, 57 + variant) % 11
		_plot(img, tx, ty, Palette.GRASS_LIGHT)
		_plot(img, tx, ty + 1, Palette.GRASS_LIGHT)
	return img


func _dirt_tile(mask: int, seed: int, grass_base: Color = Palette.GRASS_BASE,
		grass_light: Color = Palette.GRASS_LIGHT, grass_dark: Color = Palette.GRASS_DARK) -> Image:
	var img := _new_tile()
	img.fill(Palette.DIRT_BASE)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, seed) % 100
			if h < 8:
				_plot(img, x, y, Palette.DIRT_LIGHT)
			elif h < 15:
				_plot(img, x, y, Palette.DIRT_DARK)
	# Pedrinhas soltas no caminho.
	for i in 2:
		var px := _hash(i, 1, seed + 7) % 14 + 1
		var py := _hash(i, 2, seed + 13) % 14 + 1
		_plot(img, px, py, Palette.PEBBLE)
	# Borda de grama nos lados em que nao ha terra vizinha.
	# bits da mascara: 1 = topo, 2 = direita, 4 = base, 8 = esquerda.
	if (mask & 1) == 0:
		_fringe(img, 0, seed + 101, grass_base, grass_light, grass_dark)
	if (mask & 2) == 0:
		_fringe(img, 1, seed + 131, grass_base, grass_light, grass_dark)
	if (mask & 4) == 0:
		_fringe(img, 2, seed + 151, grass_base, grass_light, grass_dark)
	if (mask & 8) == 0:
		_fringe(img, 3, seed + 181, grass_base, grass_light, grass_dark)
	return img


func _fringe(img: Image, side: int, seed: int, grass_base: Color = Palette.GRASS_BASE,
		grass_light: Color = Palette.GRASS_LIGHT, grass_dark: Color = Palette.GRASS_DARK) -> void:
	for i in 16:
		var depth := 2 + (_hash(i, side, seed) % 2)
		for d in depth:
			var color := grass_base
			var h := _hash(i, d, seed + 3) % 100
			if h < 12:
				color = grass_light
			elif h < 24:
				color = grass_dark
			_plot_side(img, side, i, d, color)
		if depth < 15:
			_plot_side(img, side, i, depth, Palette.DIRT_SHADOW)


func _plot_side(img: Image, side: int, i: int, d: int, color: Color) -> void:
	match side:
		0:
			_plot(img, i, d, color)          # topo
		1:
			_plot(img, 15 - d, i, color)     # direita
		2:
			_plot(img, i, 15 - d, color)     # base
		3:
			_plot(img, d, i, color)          # esquerda


func _dirt_corner_tile(corner: int, grass_base: Color = Palette.GRASS_BASE,
		grass_light: Color = Palette.GRASS_LIGHT, grass_dark: Color = Palette.GRASS_DARK) -> Image:
	# corner: 0 = topo-esquerdo, 1 = topo-direito, 2 = baixo-direito, 3 = baixo-esquerdo.
	var img := _dirt_tile(15, 300 + corner, grass_base, grass_light, grass_dark)
	for y in 4:
		for x in 4:
			var px := x
			var py := y
			match corner:
				1:
					px = 15 - x
				2:
					px = 15 - x
					py = 15 - y
				3:
					py = 15 - y
			if x + y <= 2:
				_plot(img, px, py, grass_light if x == 0 and y == 0 else grass_base)
			elif x + y == 3:
				_plot(img, px, py, Palette.DIRT_SHADOW)
	return img


func _flower_tile(variant: int) -> Image:
	var img := _new_tile()
	var stem := Palette.STEM_GREEN
	var leaf := Palette.LEAF_LIGHT
	match variant:
		0:  # flor rosa
			_rect(img, 7, 10, 1, 5, stem)
			_plot(img, 8, 12, leaf)
			_plot(img, 6, 13, leaf)
			_flower_head(img, 7, 8, Palette.FLOWER_PINK, Palette.FLOWER_PINK_CENTER)
		1:  # flores amarelas
			_rect(img, 6, 10, 1, 5, stem)
			_plot(img, 7, 12, leaf)
			_flower_head(img, 6, 8, Palette.FLOWER_YELLOW, Palette.FLOWER_YELLOW_CENTER)
			_rect(img, 11, 12, 1, 3, stem)
			_flower_head(img, 11, 11, Palette.FLOWER_YELLOW, Palette.FLOWER_YELLOW_CENTER)
		2:  # flores brancas
			_rect(img, 5, 10, 1, 5, stem)
			_rect(img, 10, 10, 1, 5, stem)
			_plot(img, 6, 13, leaf)
			_plot(img, 9, 12, leaf)
			_flower_head(img, 5, 8, Palette.PETAL_WHITE, Palette.FLOWER_WHITE_CENTER)
			_flower_head(img, 10, 8, Palette.PETAL_WHITE, Palette.FLOWER_WHITE_CENTER)
	return img


func _flower_head(img: Image, cx: int, cy: int, petal: Color, center: Color) -> void:
	_rect(img, cx - 1, cy - 1, 3, 3, petal)
	_plot(img, cx, cy - 2, petal)
	_plot(img, cx - 2, cy, petal)
	_plot(img, cx + 2, cy, petal)
	_plot(img, cx, cy + 2, petal)
	_plot(img, cx, cy, center)


func _tall_grass_tile(variant: int) -> Image:
	var img := _new_tile()
	var colors: Array[Color] = [Palette.TALL_GRASS_LIGHT, Palette.TALL_GRASS_MID, Palette.TALL_GRASS_DARK]
	# cada lamina: [x, altura, inclinacao (-1/0/1)]
	var blades: Array = []
	if variant == 0:
		blades = [[3, 6, 0], [5, 4, 1], [7, 7, 0], [9, 5, 1], [11, 8, -1], [13, 5, 0]]
	else:
		blades = [[4, 5, -1], [6, 8, 1], [8, 3, 0], [10, 6, -1], [12, 4, 1], [14, 6, 0]]
	for i in blades.size():
		var blade: Array = blades[i]
		var base_x: int = blade[0]
		var height: int = blade[1]
		var lean: int = blade[2]
		var color: Color = colors[i % colors.size()]
		for j in height:
			var y := 15 - j
			var x := base_x
			if j >= height - 2:
				x += lean
			_plot(img, x, y, color)
	return img


func _pebble_tile(variant: int) -> Image:
	var img := _new_tile()
	var stone := Palette.PEBBLE_TILE_MID
	var stone_light := Palette.PEBBLE_TILE_LIGHT
	var stone_dark := Palette.PEBBLE_TILE_DARK
	if variant == 0:
		_ellipse(img, 4.0, 13.0, 2.2, 1.6, stone)
		_plot(img, 3, 12, stone_light)
		_plot(img, 5, 14, stone_dark)
		_ellipse(img, 9.5, 14.0, 1.8, 1.2, stone)
		_plot(img, 9, 13, stone_light)
		_ellipse(img, 11.0, 11.0, 1.4, 1.2, stone)
		_plot(img, 11, 10, stone_light)
	else:
		_ellipse(img, 6.0, 14.0, 2.6, 1.5, stone)
		_plot(img, 5, 13, stone_light)
		_ellipse(img, 11.5, 12.5, 1.6, 1.3, stone)
		_plot(img, 11, 12, stone_light)
		_plot(img, 8, 15, stone_dark)
	return img


func _twig_tile() -> Image:
	var img := _new_tile()
	var wood := Palette.WOOD_MID
	var wood_light := Palette.WOOD_LIGHT
	var wood_dark := Palette.WOOD_SHADE
	var points: Array[Vector2i] = [
		Vector2i(3, 14), Vector2i(4, 14), Vector2i(5, 13), Vector2i(6, 13),
		Vector2i(7, 13), Vector2i(8, 12), Vector2i(9, 12), Vector2i(10, 12),
		Vector2i(11, 12), Vector2i(12, 13),
	]
	for p in points:
		_plot(img, p.x, p.y, wood)
	_plot(img, 4, 13, wood_light)
	_plot(img, 8, 13, wood_light)
	_plot(img, 6, 12, wood)
	_plot(img, 6, 11, wood)
	_plot(img, 7, 10, wood_dark)
	_plot(img, 11, 13, wood_dark)
	return img


# --------------------------------------------------------------- agricultura

func _build_plot_tiles() -> void:
	# 3 quadros 16x16: [0] nao cultivado, [1] preparado (seco), [2] preparado (molhado).
	var atlas := Image.create_empty(16 * 3, 16, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	atlas.blit_rect(_plot_unprepared_tile(), Rect2i(0, 0, 16, 16), Vector2i(0, 0))
	atlas.blit_rect(_plot_tilled_tile(Palette.SOIL_DRY, Palette.SOIL_DRY_RIDGE, Palette.SOIL_DRY_FURROW, false), Rect2i(0, 0, 16, 16), Vector2i(16, 0))
	atlas.blit_rect(_plot_tilled_tile(Palette.SOIL_WET, Palette.SOIL_WET_RIDGE, Palette.SOIL_WET_FURROW, true), Rect2i(0, 0, 16, 16), Vector2i(32, 0))
	_save_png(atlas, PLOT_TILES_PATH)
	_save_preview(atlas, "plot_tiles_preview.png", 6)


func _plot_unprepared_tile() -> Image:
	var img := _new_tile()
	img.fill(Palette.SOIL_UNPREPARED)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 411) % 100
			if h < 10:
				_plot(img, x, y, Palette.SOIL_UNPREPARED_LIGHT)
			elif h < 20:
				_plot(img, x, y, Palette.SOIL_UNPREPARED_DARK)
	_frame(img, Palette.SOIL_UNPREPARED_DARK)
	# Ervas daninhas e pedrinhas: terra ainda nao cultivada.
	var weeds: Array = [[3, 11, 3], [11, 12, 3], [7, 6, 2], [13, 5, 2], [5, 4, 2]]
	for weed: Array in weeds:
		var wx: int = weed[0]
		var wy: int = weed[1]
		var wh: int = weed[2]
		for i in wh:
			_plot(img, wx, wy - i, Palette.LEAF_MID)
		_plot(img, wx + 1, wy - wh + 1, Palette.LEAF_LIGHT)
		_plot(img, wx - 1, wy - 1, Palette.LEAF_LIGHT)
	_plot(img, 6, 13, Palette.ROCK_LIGHT)
	_plot(img, 12, 9, Palette.ROCK_LIGHT)
	return img


func _plot_tilled_tile(base: Color, ridge: Color, furrow: Color, wet: bool) -> Image:
	var img := _new_tile()
	img.fill(base)
	# Sulcos horizontais (terra arada).
	for row: int in [2, 6, 10, 14]:
		_rect(img, 1, row, 14, 1, ridge)
		_rect(img, 1, row + 2, 14, 1, furrow)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 521) % 100
			if h < 6:
				_plot(img, x, y, ridge)
			elif h < 12:
				_plot(img, x, y, furrow)
	_frame(img, Palette.SOIL_EDGE)
	if wet:
		# Reflexos de umidade sobre a terra escura.
		_rect(img, 3, 5, 3, 1, Palette.SOIL_WET_SHEEN)
		_rect(img, 4, 6, 2, 1, Palette.SOIL_WET_SHEEN)
		_rect(img, 10, 11, 4, 1, Palette.SOIL_WET_SHEEN)
		_plot(img, 5, 5, Palette.WET_GLINT)
		_plot(img, 11, 10, Palette.WET_GLINT)
		_plot(img, 12, 12, Palette.WET_GLINT)
		_plot(img, 7, 13, Palette.SOIL_WET_SHEEN)
	return img


func _build_crop_stages() -> void:
	# 3 quadros 16x24: semente, em crescimento e madura (cenoura).
	var sheet := Image.create_empty(16 * 3, 24, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	var stages: Array[Image] = [_crop_stage_seed(), _crop_stage_growing(), _crop_stage_mature()]
	for i in stages.size():
		sheet.blit_rect(stages[i], Rect2i(0, 0, 16, 24), Vector2i(i * 16, 0))
	_save_png(sheet, CROP_STAGES_PATH)
	_save_preview(sheet, "crop_stages_preview.png", 6)


func _crop_stage_seed() -> Image:
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Monte de terra fofa onde a semente foi enterrada.
	_ellipse(img, 7.5, 21.5, 4.5, 2.2, Palette.SOIL_DRY_RIDGE)
	_ellipse(img, 7.5, 22.0, 3.0, 1.4, Palette.SOIL_DRY_FURROW)
	# Sementes visiveis sobre o monte.
	_plot(img, 6, 20, Palette.SEED)
	_plot(img, 7, 20, Palette.SEED_DARK)
	_plot(img, 9, 21, Palette.SEED)
	_plot(img, 8, 22, Palette.SEED_DARK)
	return img


func _crop_stage_growing() -> Image:
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var stem := Palette.STEM_GREEN
	# Caule.
	_rect(img, 7, 13, 2, 9, stem)
	_rect(img, 7, 13, 1, 9, Palette.LEAF_LIGHT)
	# Dois pares de folhas.
	_leaf_blob(img, 4, 13, 3, 2, Palette.LEAF_MID, Palette.LEAF_LIGHT)
	_leaf_blob(img, 9, 13, 3, 2, Palette.LEAF_MID, Palette.LEAF_LIGHT)
	_leaf_blob(img, 5, 10, 3, 2, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT)
	_leaf_blob(img, 8, 10, 3, 2, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT)
	# Broto no topo.
	_plot(img, 7, 12, Palette.LEAF_HIGHLIGHT)
	_add_outline(img, Palette.LEAF_OUTLINE)
	return img


func _crop_stage_mature() -> Image:
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Ombro da cenoura aparecendo na terra.
	_ellipse(img, 7.5, 21.0, 3.0, 2.0, Palette.CARROT_ORANGE)
	_rect(img, 6, 19, 4, 2, Palette.CARROT_ORANGE)
	_plot(img, 6, 19, Palette.CARROT_LIGHT)
	_plot(img, 7, 19, Palette.CARROT_LIGHT)
	_plot(img, 9, 20, Palette.CARROT_DARK)
	_plot(img, 5, 21, Palette.CARROT_DARK)
	_plot(img, 10, 22, Palette.CARROT_DARK)
	# Folhagem farta.
	_leaf_blob(img, 2, 13, 4, 4, Palette.LEAF_MID, Palette.LEAF_LIGHT)
	_leaf_blob(img, 10, 13, 4, 4, Palette.LEAF_MID, Palette.LEAF_LIGHT)
	_leaf_blob(img, 6, 14, 4, 6, Palette.LEAF_MID, Palette.LEAF_LIGHT)
	_leaf_blob(img, 3, 8, 4, 5, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT)
	_leaf_blob(img, 9, 8, 4, 5, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT)
	_leaf_blob(img, 6, 3, 4, 7, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT)
	# Hastes centrais.
	_rect(img, 7, 10, 2, 9, Palette.STEM_GREEN)
	_rect(img, 7, 10, 1, 9, Palette.LEAF_LIGHT)
	_add_outline(img, Palette.LEAF_OUTLINE)
	return img


func _leaf_blob(img: Image, x: int, y: int, width: int, height: int, color: Color, highlight: Color) -> void:
	_ellipse(img, x + width * 0.5 - 0.5, y + height * 0.5 - 0.5, width * 0.5, height * 0.5, color)
	_plot(img, x, y, highlight)


func _build_plot_cursor() -> void:
	# Indicador do terreno selecionado: cantos em destaque + preenchimento leve.
	var img := _new_tile()
	img.fill(Color(0, 0, 0, 0))
	_rect(img, 1, 1, 14, 14, Palette.CURSOR_GLOW)
	_draw_cursor_corner(img, 1, 1, 1, 1)
	_draw_cursor_corner(img, 14, 1, -1, 1)
	_draw_cursor_corner(img, 1, 14, 1, -1)
	_draw_cursor_corner(img, 14, 14, -1, -1)
	_add_outline(img, Palette.CURSOR_OUTLINE)
	_save_png(img, PLOT_CURSOR_PATH)
	_save_preview(img, "plot_cursor_preview.png", 8)


func _draw_cursor_corner(img: Image, x: int, y: int, dx: int, dy: int) -> void:
	# Braco horizontal e vertical do canto, crescendo na direcao (dx, dy).
	for i in 5:
		for t in 2:
			_plot(img, x + dx * i, y + dy * t, Palette.CURSOR_BRIGHT)
			_plot(img, x + dx * t, y + dy * i, Palette.CURSOR_BRIGHT)


func _build_harvest_carrot() -> void:
	# Icone da cenoura colhida (aparece sobre o terreno durante a colheita).
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Folhas.
	_ellipse(img, 6.0, 3.5, 1.8, 2.0, Palette.LEAF_MID)
	_ellipse(img, 9.0, 3.0, 1.8, 2.0, Palette.LEAF_LIGHT)
	_ellipse(img, 11.5, 4.5, 1.5, 1.8, Palette.LEAF_MID)
	_plot(img, 6, 2, Palette.LEAF_HIGHLIGHT)
	_plot(img, 9, 1, Palette.LEAF_HIGHLIGHT)
	# Raiz da cenoura (cone).
	for i in 9:
		var half: int = maxi(1, 3 - floori(float(i) / 3.0))
		_rect(img, 8 - half, 6 + i, half * 2, 1, Palette.CARROT_ORANGE)
		_plot(img, 8 - half, 6 + i, Palette.CARROT_LIGHT)
		_plot(img, 7 + half, 6 + i, Palette.CARROT_DARK)
	_plot(img, 8, 15, Palette.CARROT_DARK)
	_add_outline(img, Palette.C_OUTLINE)
	_save_png(img, HARVEST_CARROT_PATH)
	_save_preview(img, "harvest_carrot_preview.png", 8)


# ------------------------------------------------------------------ venda/UI

func _build_sell_box() -> void:
	# Caixa de vendas: caixote de madeira com cenouras e emblema de moeda.
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var wood := Palette.WOOD_MID
	var wood_light := Palette.WOOD_LIGHT
	var wood_dark := Palette.WOOD_SHADE
	var wood_deep := Palette.WOOD_DEEP
	# Cenouras aparecendo atras da borda do caixote.
	for carrot_x: int in [4, 9]:
		_rect(img, carrot_x, 6, 2, 3, Palette.CARROT_ORANGE)
		_plot(img, carrot_x, 6, Palette.CARROT_LIGHT)
		_plot(img, carrot_x + 1, 8, Palette.CARROT_DARK)
		_plot(img, carrot_x, 8, Palette.CARROT_DARK)
		_plot(img, carrot_x - 1, 4, Palette.LEAF_MID)
		_plot(img, carrot_x, 3, Palette.LEAF_LIGHT)
		_plot(img, carrot_x + 1, 4, Palette.LEAF_HIGHLIGHT)
		_plot(img, carrot_x + 2, 5, Palette.LEAF_MID)
	# Corpo do caixote.
	_rect(img, 2, 10, 12, 12, wood)
	_rect(img, 2, 10, 1, 12, wood_light)
	_rect(img, 13, 10, 1, 12, wood_dark)
	_rect(img, 2, 21, 12, 1, wood_deep)
	# Tampo/borda superior mais clara.
	_rect(img, 1, 9, 14, 2, wood_light)
	_rect(img, 1, 11, 14, 1, wood_dark)
	# Tabuas horizontais.
	_rect(img, 2, 15, 12, 1, wood_dark)
	_rect(img, 2, 18, 12, 1, wood_dark)
	# Emblema de moeda na frente do caixote.
	_ellipse(img, 7.5, 13.5, 2.6, 2.6, Palette.CURSOR_OUTLINE)
	_ellipse(img, 7.5, 13.5, 1.8, 1.8, Palette.UI_GOLD)
	_plot(img, 6, 12, Palette.CURSOR_BRIGHT)
	_plot(img, 7, 12, Palette.CURSOR_BRIGHT)
	_plot(img, 8, 14, Palette.C_STRAW_DARK)
	_plot(img, 9, 15, Palette.C_STRAW_DARK)
	_add_outline(img, Palette.C_OUTLINE)
	_save_png(img, SELL_BOX_PATH)
	_save_preview(img, "sell_box_preview.png", 8)


func _build_ui_panel() -> void:
	# Moldura de painel 24x24 para NinePatchRect (margens de 8 px).
	var img := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Palette.UI_FILL)
	for y in 24:
		for x in 24:
			if x % 4 == 1 and y % 4 == 1:
				_plot(img, x, y, Palette.UI_FILL_DITHER)
	_frame(img, Palette.UI_FRAME_DARK)
	# Aro de madeira: camada externa e bevel (claro no topo/esquerda).
	for i in range(1, 23):
		_plot(img, i, 1, Palette.UI_FRAME)
		_plot(img, i, 22, Palette.UI_FRAME)
		_plot(img, 1, i, Palette.UI_FRAME)
		_plot(img, 22, i, Palette.UI_FRAME)
	for i in range(2, 22):
		_plot(img, i, 2, Palette.UI_FRAME_LIGHT)
		_plot(img, 2, i, Palette.UI_FRAME_LIGHT)
		_plot(img, i, 21, Palette.UI_FRAME_SHADE)
		_plot(img, 21, i, Palette.UI_FRAME_SHADE)
	# Linha interna escura para destacar o conteudo.
	for i in range(3, 21):
		_plot(img, i, 3, Palette.UI_FRAME_DARK)
		_plot(img, i, 20, Palette.UI_FRAME_DARK)
		_plot(img, 3, i, Palette.UI_FRAME_DARK)
		_plot(img, 20, i, Palette.UI_FRAME_DARK)
	# Tachas douradas nos cantos.
	for corner: Vector2i in [Vector2i(2, 2), Vector2i(21, 2), Vector2i(2, 21), Vector2i(21, 21)]:
		_plot(img, corner.x, corner.y, Palette.UI_GOLD)
	_save_png(img, UI_PANEL_PATH)
	_save_preview(img, "ui_panel_preview.png", 8)


func _build_ui_slot() -> void:
	# Espaco de item 20x20 para NinePatchRect (margens de 5 px).
	var img := Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Palette.UI_SLOT_BG)
	_frame(img, Palette.UI_FRAME_DARK)
	for i in range(1, 19):
		_plot(img, i, 1, Palette.UI_SLOT_BEVEL_DARK)
		_plot(img, 1, i, Palette.UI_SLOT_BEVEL_DARK)
		_plot(img, i, 18, Palette.UI_SLOT_BEVEL_LIGHT)
		_plot(img, 18, i, Palette.UI_SLOT_BEVEL_LIGHT)
	_save_png(img, UI_SLOT_PATH)
	_save_preview(img, "ui_slot_preview.png", 8)


func _build_ui_coin() -> void:
	# Icone de moeda dourada para o HUD.
	var img := Image.create_empty(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_ellipse(img, 5.5, 5.5, 4.5, 4.5, Palette.UI_GOLD)
	_ellipse(img, 5.0, 5.0, 3.0, 3.0, Palette.CURSOR_BRIGHT)
	_ellipse(img, 5.0, 5.0, 1.5, 1.5, Palette.UI_GOLD)
	for shade: Vector2i in [Vector2i(8, 8), Vector2i(9, 7), Vector2i(7, 9)]:
		_plot(img, shade.x, shade.y, Palette.C_STRAW_DARK)
	_add_outline(img, Palette.C_OUTLINE)
	_save_png(img, UI_COIN_PATH)
	_save_preview(img, "ui_coin_preview.png", 8)


func _build_ui_ruby() -> void:
	# Rubi de alma (Etapa 7): gema vermelha em losango com brilho, para o HUD e
	# para os slots do painel de almas.
	var img := Image.create_empty(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var body := Palette.RUBY_BODY
	var light := Palette.RUBY_LIGHT
	var highlight := Palette.RUBY_HIGHLIGHT
	var shade := Palette.RUBY_SHADE
	for y in range(2, 10):
		var half: int = 3 if y >= 4 and y <= 7 else (2 if y == 3 or y == 8 else 1)
		for x in range(6 - half, 6 + half):
			_plot(img, x, y, body)
	for y in range(3, 6):
		_plot(img, 5, y, light)
	_plot(img, 4, 4, highlight)
	_plot(img, 5, 4, highlight)
	_plot(img, 4, 3, light)
	for y in range(6, 9):
		_plot(img, 7, y, shade)
	_plot(img, 6, 9, shade)
	_plot(img, 6, 2, light)
	_plot(img, 6, 1, highlight)
	_add_outline(img, Palette.C_OUTLINE)
	_save_png(img, UI_RUBY_PATH)
	_save_preview(img, "ui_ruby_preview.png", 8)


# ------------------------------------------------------------------ floresta

func _build_forest_atlas() -> void:
	# Atlas proprio da floresta (16 colunas x 3 linhas de tiles 16x16):
	# linha 0: 0..3 grama | 4..5 musgo | 6..7 folhagem seca | 8..11 terra central | 12..15 cantos
	# linha 1: 0..15 terra com borda de grama da floresta
	# linha 2: 0..7 decoracoes (samambaias, cogumelos, capim, campainhas, folhas)
	#          8..15 capim alto e fechado das manchas de encontro (Etapa 7)
	var atlas := Image.create_empty(16 * 16, 3 * 16, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	for i in 4:
		_blit_tile(atlas, _forest_grass_tile(i), Vector2i(i, 0))
	for i in 2:
		_blit_tile(atlas, _forest_moss_tile(i), Vector2i(4 + i, 0))
	for i in 2:
		_blit_tile(atlas, _forest_litter_tile(i), Vector2i(6 + i, 0))
	for i in 4:
		_blit_tile(atlas, _dirt_tile(15, 600 + i, Palette.FOREST_GRASS_BASE, Palette.FOREST_GRASS_LIGHT, Palette.FOREST_GRASS_DARK), Vector2i(8 + i, 0))
	for corner in 4:
		_blit_tile(atlas, _dirt_corner_tile(corner, Palette.FOREST_GRASS_BASE, Palette.FOREST_GRASS_LIGHT, Palette.FOREST_GRASS_DARK), Vector2i(12 + corner, 0))
	for mask in 16:
		_blit_tile(atlas, _dirt_tile(mask, 700 + mask, Palette.FOREST_GRASS_BASE, Palette.FOREST_GRASS_LIGHT, Palette.FOREST_GRASS_DARK), Vector2i(mask, 1))
	var decor: Array[Image] = [
		_fern_tile(0), _fern_tile(1),
		_mushroom_tile(0), _mushroom_tile(1),
		_forest_tall_grass_tile(0), _forest_tall_grass_tile(1),
		_bluebell_tile(),
		_leaf_pile_tile(),
	]
	# Capim alto das manchas de encontro: 8 variantes (colunas 8..15 da linha 2).
	for i in 8:
		decor.append(_forest_dense_grass_tile(i))
	for i in decor.size():
		_blit_tile(atlas, decor[i], Vector2i(i, 2))
	_save_png(atlas, FOREST_ATLAS_PATH)
	_save_preview(atlas, "forest_atlas_preview.png", 4)


func _forest_grass_tile(variant: int) -> Image:
	var img := _new_tile()
	img.fill(Palette.FOREST_GRASS_BASE)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 1701 + variant * 13) % 100
			if h < 8:
				_plot(img, x, y, Palette.FOREST_GRASS_LIGHT)
			elif h < 15:
				_plot(img, x, y, Palette.FOREST_GRASS_DARK)
	for i in 2:
		var tx := _hash(i, 3, 1711 + variant) % 16
		var ty := 2 + _hash(i, 5, 1721 + variant) % 11
		_plot(img, tx, ty, Palette.FOREST_GRASS_LIGHT)
		_plot(img, tx, ty + 1, Palette.FOREST_GRASS_DARK)
	return img


func _forest_moss_tile(variant: int) -> Image:
	var img := _new_tile()
	img.fill(Palette.FOREST_MOSS_BASE)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 1801 + variant * 17) % 100
			if h < 10:
				_plot(img, x, y, Palette.FOREST_MOSS_LIGHT)
			elif h < 19:
				_plot(img, x, y, Palette.FOREST_MOSS_DARK)
	for i in 2:
		var cx := 3 + _hash(i, 7, 1811 + variant) % 10
		var cy := 4 + _hash(i, 9, 1823 + variant) % 9
		_plot(img, cx, cy, Palette.FOREST_MOSS_LIGHT)
		_plot(img, cx + 1, cy, Palette.FOREST_MOSS_LIGHT)
		_plot(img, cx, cy + 1, Palette.FOREST_MOSS_DARK)
		_plot(img, cx + 2, cy + 1, Palette.FOREST_MOSS_DARK)
	return img


func _forest_litter_tile(variant: int) -> Image:
	var img := _new_tile()
	img.fill(Palette.FOREST_LITTER_BASE)
	for y in 16:
		for x in 16:
			var h := _hash(x, y, 1901 + variant * 19) % 100
			if h < 11:
				_plot(img, x, y, Palette.FOREST_LITTER_LIGHT)
			elif h < 20:
				_plot(img, x, y, Palette.FOREST_LITTER_DARK)
	for i in 3:
		var lx := 2 + _hash(i, 21, 1911 + variant) % 12
		var ly := 2 + _hash(i, 23, 1927 + variant) % 12
		_plot(img, lx, ly, Palette.LITTER_LEAF_GOLD)
		_plot(img, lx + 1, ly, Palette.LITTER_LEAF_BROWN)
		_plot(img, lx, ly + 1, Palette.LITTER_LEAF_BROWN)
	return img


func _fern_tile(variant: int) -> Image:
	var img := _new_tile()
	var dark := Palette.FOREST_LEAF_DARK
	var mid := Palette.FOREST_LEAF_MID
	var light := Palette.FOREST_LEAF_LIGHT
	var highlight := Palette.FOREST_LEAF_HIGHLIGHT
	if variant == 0:
		# Fronde unica alta, inclinada para a esquerda.
		for i in 11:
			var x := 9 - i / 3
			var y := 15 - i
			_plot(img, x, y, dark)
			if i >= 2 and i % 2 == 0:
				_plot(img, x - 2, y, mid)
				_plot(img, x - 3, y, light)
				_plot(img, x + 1, y + 1, mid)
				_plot(img, x + 2, y + 1, light)
			if i >= 9:
				_plot(img, x, y, highlight)
	else:
		# Duas frondes menores abrindo em leque.
		for i in 8:
			var y := 15 - i
			_plot(img, 5 - i / 3, y, dark)
			_plot(img, 10 + i / 3, y, dark)
			if i >= 1 and i % 2 == 1:
				_plot(img, 3 - i / 3, y, mid)
				_plot(img, 12 + i / 3, y, mid)
				_plot(img, 2 - i / 4, y + 1, light)
				_plot(img, 13 + i / 4, y + 1, light)
				if i >= 6:
					_plot(img, 4 - i / 3, y, highlight)
					_plot(img, 11 + i / 3, y, highlight)
	return img


func _mushroom_tile(variant: int) -> Image:
	var img := _new_tile()
	var stem := Palette.MUSHROOM_STEM
	var stem_dark := Palette.MUSHROOM_STEM_SHADE
	if variant == 0:
		var cap := Palette.BERRY
		var cap_light := Palette.MUSHROOM_CAP_LIGHT
		_rect(img, 6, 10, 2, 5, stem)
		_plot(img, 7, 11, stem_dark)
		_plot(img, 7, 13, stem_dark)
		_ellipse(img, 6.5, 9.0, 4.2, 3.2, cap)
		_plot(img, 5, 6, cap_light)
		_plot(img, 6, 6, cap_light)
		for spot: Vector2i in [Vector2i(5, 8), Vector2i(8, 7), Vector2i(8, 10)]:
			_plot(img, spot.x, spot.y, Palette.PETAL_WHITE)
		_rect(img, 11, 12, 1, 3, stem)
		_ellipse(img, 11.5, 11.5, 2.0, 1.6, cap)
		_plot(img, 11, 11, cap_light)
	else:
		var cap := Palette.MUSHROOM_CAP_BROWN
		var cap_light := Palette.MUSHROOM_CAP_BROWN_LIGHT
		_rect(img, 4, 10, 2, 4, stem)
		_plot(img, 5, 12, stem_dark)
		_ellipse(img, 4.5, 9.0, 3.6, 2.8, cap)
		_plot(img, 3, 7, cap_light)
		_plot(img, 4, 7, cap_light)
		_ellipse(img, 11.0, 12.5, 3.0, 2.2, cap)
		_plot(img, 10, 11, cap_light)
		_plot(img, 12, 13, Palette.BARK_BROWN)
		_rect(img, 10, 13, 2, 2, stem)
	return img


func _forest_tall_grass_tile(variant: int) -> Image:
	var img := _new_tile()
	var colors: Array[Color] = [Palette.FOREST_BLADE_LIGHT, Palette.FOREST_BLADE_MID, Palette.FOREST_BLADE_DARK]
	var blades: Array = []
	if variant == 0:
		blades = [[3, 7, 0], [5, 5, 1], [7, 8, 0], [9, 6, 1], [11, 9, -1], [13, 6, 0]]
	else:
		blades = [[4, 6, -1], [6, 9, 1], [8, 4, 0], [10, 7, -1], [12, 5, 1], [14, 7, 0]]
	for i in blades.size():
		var blade: Array = blades[i]
		var base_x: int = blade[0]
		var height: int = blade[1]
		var lean: int = blade[2]
		var color: Color = colors[i % colors.size()]
		for j in height:
			var y := 15 - j
			var x := base_x
			if j >= height - 2:
				x += lean
			_plot(img, x, y, color)
		_plot(img, base_x, 15 - height + 1, Palette.FOREST_GRASS_LIGHT)
	return img


func _forest_dense_grass_tile(variant: int) -> Image:
	# Capim alto das manchas de encontro (reforma da HUD/capim): touceiras cheias
	# em leque, em duas fileiras - a de tras mais escura e alta, a da frente mais
	# clara - sobre uma base fechada de folhagem. As cores sao da rampa de folha
	# da fazenda (LEAF_*), mais saturada que o chao da floresta, entao a mancha
	# de encontro salta aos olhos. Tufos que passam da borda dao a volta (x % 16),
	# entao os tiles lado a lado formam um campo continuo.
	var img := _new_tile()
	# Base fechada e opaca (o capim cobre o chao inteiro, como nas manchas de
	# encontro classicas): fileiras de tiles nao deixam faixa de chao entre si.
	# O alto do tile e' um tom mais fundo, o que separa as fileiras de touceiras.
	for x in 16:
		var deep: int = 2 + _hash(x, variant, 2101) % 2
		for y in 16:
			_plot(img, x, y, Palette.FOREST_LEAF_DARK if y < deep else Palette.LEAF_DARK)
	var shift: int = (variant % 3) - 1
	# Fileira de tras: 2 touceiras altas (pontas nas linhas 1..3).
	for k in 2:
		var cx: int = 4 + k * 8 + shift + (_hash(k, variant, 2111) % 2)
		var top_y: int = _hash(k, variant, 2129) % 2
		_grass_tuft(img, cx, 11, top_y, Palette.LEAF_MID, Palette.LEAF_DARK, Palette.LEAF_LIGHT)
	# Fileira da frente: 3 touceiras mais claras (pontas nas linhas 5..7).
	for k in 3:
		var fx: int = 1 + k * 6 - shift + (_hash(k, variant, 2137) % 2)
		var front_y: int = 4 + _hash(k, variant, 2141) % 3
		_grass_tuft(img, fx, 16, front_y, Palette.LEAF_LIGHT, Palette.LEAF_MID, Palette.LEAF_HIGHLIGHT)
	# Vaos escuros entre as touceiras da frente, no pe' do capim (profundidade).
	for k in 3:
		var gx: int = posmod(4 + k * 6 - shift + _hash(k, variant, 2153) % 2, 16)
		var gy: int = 12 + _hash(k, variant, 2161) % 3
		_plot(img, gx, gy, Palette.LEAF_OUTLINE)
		_plot(img, gx, gy + 1, Palette.LEAF_OUTLINE)
	return img


## Touceira em leque: 5 folhas saindo de (cx, base_y) - a central mais alta, as
## laterais inclinadas para fora. Cada folha tem 2 px na base (corpo + sombra a
## direita, luz de cima-esquerda) e afina para 1 px com a ponta clara.
func _grass_tuft(img: Image, cx: int, base_y: int, top_y: int, body: Color, shade: Color, tip: Color) -> void:
	var blades: Array = [[-4, 4, -3], [-2, 2, -1], [0, 0, 0], [2, 2, 1], [4, 4, 3]]
	for b: Array in blades:
		var lean: int = b[2]
		var drop: int = b[1]
		var start_x: int = cx + int(b[0] / 2)
		var tip_y: int = top_y + drop
		var height: int = base_y - tip_y
		if height <= 0:
			continue
		for j in height:
			var t: float = float(j) / float(height)
			var x: int = start_x + int(round(float(lean) * t * t))
			var y: int = base_y - 1 - j
			_plot(img, posmod(x, 16), y, body)
			if t < 0.55:
				_plot(img, posmod(x + 1, 16), y, shade)
		_plot(img, posmod(start_x + lean, 16), tip_y, tip)


func _bluebell_tile() -> Image:
	var img := _new_tile()
	var stem := Palette.FOREST_BLADE_LIGHT
	var bell := Palette.BLUEBELL_MID
	var bell_light := Palette.BLUEBELL_LIGHT
	var bell_dark := Palette.BLUEBELL_DARK
	# Tres hastes com campainhas azuladas.
	_rect(img, 4, 8, 1, 7, stem)
	_rect(img, 8, 5, 1, 10, stem)
	_rect(img, 12, 9, 1, 6, stem)
	_plot(img, 5, 11, Palette.FOREST_LEAF_MID)
	_plot(img, 7, 10, Palette.FOREST_LEAF_MID)
	_plot(img, 11, 12, Palette.FOREST_LEAF_MID)
	_flower_head(img, 4, 7, bell, bell_light)
	_plot(img, 4, 9, bell_dark)
	_flower_head(img, 8, 4, bell, bell_light)
	_plot(img, 8, 6, bell_dark)
	_plot(img, 6, 7, bell_dark)
	_flower_head(img, 12, 8, bell, bell_light)
	_plot(img, 12, 10, bell_dark)
	return img


func _leaf_pile_tile() -> Image:
	var img := _new_tile()
	var leaf_a := Palette.LITTER_LEAF_GOLD
	var leaf_b := Palette.LITTER_LEAF_RUST
	var leaf_c := Palette.LITTER_LEAF_BROWN
	var leaves: Array[Vector2i] = [Vector2i(3, 12), Vector2i(4, 13), Vector2i(6, 11), Vector2i(7, 12),
		Vector2i(9, 13), Vector2i(10, 12), Vector2i(12, 13), Vector2i(13, 12), Vector2i(5, 14), Vector2i(8, 14), Vector2i(11, 14)]
	for i in leaves.size():
		var p: Vector2i = leaves[i]
		var color: Color = leaf_a if i % 3 == 0 else (leaf_b if i % 3 == 1 else leaf_c)
		_plot(img, p.x, p.y, color)
		_plot(img, p.x + 1, p.y, leaf_c)
	# Galinho atravessando as folhas.
	_plot(img, 2, 14, Palette.TRUNK)
	_plot(img, 14, 11, Palette.TRUNK)
	_plot(img, 15, 10, Palette.TRUNK)
	return img


func _build_tree_big() -> void:
	# Arvore frondosa da floresta: copa larga (40x56) e tronco grosso.
	var img := Image.create_empty(40, 56, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Copa em camadas (desenhada antes do tronco, que emerge por baixo dela).
	_ellipse(img, 20.0, 22.0, 17.0, 16.0, Palette.FOREST_LEAF_DEEP)
	_ellipse(img, 19.0, 19.0, 14.5, 13.0, Palette.FOREST_LEAF_DARK)
	_ellipse(img, 15.0, 15.0, 9.0, 7.5, Palette.FOREST_LEAF_MID)
	_ellipse(img, 26.0, 14.0, 8.0, 6.5, Palette.FOREST_LEAF_MID)
	_ellipse(img, 12.0, 11.0, 5.5, 4.5, Palette.FOREST_LEAF_LIGHT)
	_ellipse(img, 23.0, 9.0, 5.0, 4.0, Palette.FOREST_LEAF_LIGHT)
	_ellipse(img, 29.0, 20.0, 5.5, 4.5, Palette.FOREST_LEAF_DARK)
	_ellipse(img, 17.0, 27.0, 8.0, 6.0, Palette.FOREST_LEAF_DEEP)
	_ellipse(img, 10.0, 9.5, 2.6, 2.0, Palette.FOREST_LEAF_HIGHLIGHT)
	_ellipse(img, 22.0, 7.5, 2.4, 1.9, Palette.FOREST_LEAF_HIGHLIGHT)
	# Textura de folhas.
	for y in range(2, 40):
		for x in range(1, 39):
			if img.get_pixel(x, y).a == 0.0:
				continue
			var h := _hash(x, y, 23) % 100
			if h < 10:
				_plot(img, x, y, Palette.FOREST_LEAF_LIGHT)
			elif h < 20:
				_plot(img, x, y, Palette.FOREST_LEAF_DEEP)
	# Tronco grosso (base em y=54).
	_rect(img, 17, 33, 6, 21, Palette.FOREST_TRUNK)
	_rect(img, 17, 33, 2, 21, Palette.FOREST_TRUNK_LIGHT)
	_rect(img, 21, 33, 2, 21, Palette.FOREST_TRUNK_DARK)
	# Raizes abertas na base.
	_rect(img, 15, 52, 10, 2, Palette.FOREST_TRUNK)
	_plot(img, 15, 53, Palette.FOREST_TRUNK_LIGHT)
	_rect(img, 24, 52, 1, 2, Palette.FOREST_TRUNK_DARK)
	_plot(img, 14, 53, Palette.FOREST_TRUNK_DARK)
	_plot(img, 25, 53, Palette.FOREST_TRUNK_DARK)
	# Nos e fendas da casca.
	for i in range(36, 51, 4):
		_plot(img, 19 + (i % 3), i, Palette.FOREST_TRUNK_DARK)
		_plot(img, 18, i + 1, Palette.FOREST_TRUNK_LIGHT)
	_add_outline(img, Palette.FOREST_LEAF_OUTLINE)
	_save_png(img, TREE_BIG_PATH)
	_save_preview(img, "tree_big_preview.png", 4)


func _build_pine() -> void:
	# Pinheiro 32x56: tres camadas de galhos em tons de verde-azulado.
	var img := Image.create_empty(32, 56, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_rect(img, 14, 40, 4, 14, Palette.FOREST_TRUNK)
	_rect(img, 14, 40, 1, 14, Palette.FOREST_TRUNK_LIGHT)
	_rect(img, 17, 40, 1, 14, Palette.FOREST_TRUNK_DARK)
	_rect(img, 13, 52, 6, 2, Palette.FOREST_TRUNK_DARK)
	_pine_tier(img, 19, 48, 15, 11)
	_pine_tier(img, 12, 37, 12, 23)
	_pine_tier(img, 2, 26, 8, 37)
	_add_outline(img, Palette.PINE_OUTLINE)
	_save_png(img, PINE_PATH)
	_save_preview(img, "pine_preview.png", 4)


func _pine_tier(img: Image, apex_y: int, base_y: int, half_width: int, seed: int) -> void:
	var center_x := 15
	for y in range(apex_y, base_y + 1):
		var t := float(y - apex_y) / float(maxi(1, base_y - apex_y))
		var half := maxi(1, int(round(t * float(half_width))))
		for dx in range(-half, half + 1):
			var x := center_x + dx
			var color := Palette.PINE_DARK
			var h := _hash(x, y, seed) % 100
			if h < 14:
				color = Palette.PINE_LIGHT
			elif h < 26:
				color = Palette.PINE_DEEP
			elif h < 40:
				color = Palette.PINE_MID
			if dx < -half / 2 and h < 18:
				color = Palette.PINE_HIGHLIGHT
			if dx > half - 2 and h % 3 == 0:
				color = Palette.PINE_DEEP
			_plot(img, x, y, color)
		# Pontas irregulares de galhos na base da camada.
		if y == base_y:
			for dx in range(-half, half + 1):
				if _hash(center_x + dx, y, seed + 5) % 3 == 0:
					_plot(img, center_x + dx, y + 1, Palette.PINE_DARK)
					if _hash(center_x + dx, y, seed + 7) % 2 == 0:
						_plot(img, center_x + dx, y + 2, Palette.PINE_DEEP)


func _build_bush_forest() -> void:
	# Arbusto denso da floresta (18x16) com frutinhas azuladas.
	var img := Image.create_empty(18, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_ellipse(img, 9.0, 10.5, 7.5, 5.0, Palette.FOREST_LEAF_DEEP)
	_ellipse(img, 8.0, 9.5, 6.5, 4.5, Palette.FOREST_LEAF_DARK)
	_ellipse(img, 6.0, 8.0, 3.2, 2.6, Palette.FOREST_LEAF_MID)
	_ellipse(img, 11.0, 8.5, 3.0, 2.4, Palette.FOREST_LEAF_MID)
	_ellipse(img, 5.5, 7.0, 1.8, 1.4, Palette.FOREST_LEAF_LIGHT)
	for y in range(3, 15):
		for x in range(1, 17):
			if img.get_pixel(x, y).a == 0.0:
				continue
			if _hash(x, y, 47) % 100 < 8:
				_plot(img, x, y, Palette.FOREST_LEAF_LIGHT)
	for spot: Vector2i in [Vector2i(6, 11), Vector2i(10, 12), Vector2i(13, 10)]:
		_plot(img, spot.x, spot.y, Palette.BUSH_BERRY_LIGHT)
		_plot(img, spot.x, spot.y + 1, Palette.BLUEBELL_DARK)
	_add_outline(img, Palette.FOREST_LEAF_OUTLINE)
	_save_png(img, BUSH_FOREST_PATH)
	_save_preview(img, "bush_forest_preview.png", 8)


func _build_rock_mossy() -> void:
	# Pedra da floresta (16x14) coberta de musgo no topo.
	var img := Image.create_empty(16, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_ellipse(img, 7.5, 8.0, 6.5, 5.5, Palette.ROCK_MID)
	_ellipse(img, 6.0, 6.0, 3.5, 2.5, Palette.ROCK_LIGHT)
	_ellipse(img, 10.0, 10.0, 4.0, 2.5, Palette.ROCK_DARK)
	_plot(img, 6, 8, Palette.ROCK_DARK)
	_plot(img, 7, 9, Palette.ROCK_DARK)
	_ellipse(img, 6.5, 4.5, 4.2, 2.0, Palette.MOSS)
	_ellipse(img, 5.0, 3.8, 2.2, 1.2, Palette.MOSS_LIGHT)
	_plot(img, 7, 1, Palette.MOSS_LIGHT)
	_plot(img, 8, 2, Palette.MOSS)
	_plot(img, 9, 2, Palette.MOSS_LIGHT)
	_plot(img, 9, 5, Palette.MOSS_DARK)
	_plot(img, 10, 4, Palette.MOSS_DARK)
	_plot(img, 3, 5, Palette.MOSS_DARK)
	_add_outline(img, Palette.ROCK_OUTLINE)
	_save_png(img, ROCK_MOSSY_PATH)
	_save_preview(img, "rock_mossy_preview.png", 8)


func _build_canopy_shadow() -> void:
	# Sombra suave projetada pela copa das arvores no chao (dithering pixel art).
	var img := Image.create_empty(48, 26, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 26:
		for x in 48:
			var dx: float = (float(x) - 23.5) / 23.0
			var dy: float = (float(y) - 12.5) / 12.0
			var dist: float = dx * dx + dy * dy
			if dist > 1.0:
				continue
			var alpha: float = 0.20 if dist > 0.45 else 0.30
			if (x + y) % 2 == 0:
				alpha *= 0.72
			_plot(img, x, y, Color(Palette.SHADOW_CANOPY_TINT, alpha))
	_save_png(img, CANOPY_SHADOW_PATH)
	_save_preview(img, "canopy_shadow_preview.png", 4)


func _build_gates() -> void:
	_build_gate(GATE_PATH, false, "gate_preview.png")
	_build_gate(GATE_FOREST_PATH, true, "gate_forest_preview.png")


func _build_gate(path: String, mossy: bool, preview_name: String) -> void:
	# Porteira de madeira 32x32 (base apoiada no rodape) que liga duas regioes.
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var wood := Palette.WOOD_MOSS_MID if mossy else Palette.WOOD_MID
	var wood_light := Palette.WOOD_MOSS_LIGHT if mossy else Palette.WOOD_LIGHT
	var wood_dark := Palette.WOOD_MOSS_SHADE if mossy else Palette.WOOD_SHADE
	var wood_deep := Palette.WOOD_MOSS_DEEP if mossy else Palette.WOOD_DEEP
	# Postes.
	for post_x: int in [3, 26]:
		_rect(img, post_x, 8, 3, 22, wood)
		_rect(img, post_x, 8, 1, 22, wood_light)
		_rect(img, post_x + 2, 8, 1, 22, wood_dark)
		_rect(img, post_x - 1, 28, 5, 2, wood_deep)
		_rect(img, post_x, 7, 3, 2, wood_light)
		_plot(img, post_x + 2, 7, wood_dark)
	# Travessas superiores (duas tabuas).
	_rect(img, 1, 5, 30, 3, wood_light)
	_rect(img, 1, 7, 30, 1, wood_dark)
	_rect(img, 2, 3, 28, 2, wood)
	_plot(img, 2, 3, wood_light)
	_plot(img, 3, 3, wood_light)
	_rect(img, 2, 4, 28, 1, wood_dark)
	# Tabua central com pregos.
	_rect(img, 5, 13, 22, 3, wood)
	_rect(img, 5, 13, 22, 1, wood_light)
	_rect(img, 5, 15, 22, 1, wood_dark)
	for nail: Vector2i in [Vector2i(6, 14), Vector2i(25, 14), Vector2i(4, 24), Vector2i(27, 24)]:
		_plot(img, nail.x, nail.y, Palette.ROCK_LIGHT)
	# Entalhes da madeira (sobre a tabua central e os postes).
	for i in range(8, 25, 4):
		_plot(img, i, 14, wood_deep)
	for i in range(12, 28, 5):
		_plot(img, 4, i, wood_deep)
		_plot(img, 27, i, wood_deep)
	if mossy:
		# Trepadeiras e musgo na porteira da floresta.
		_vine(img, 4, 17, 10, wood_light)
		_vine(img, 27, 15, 12, wood_light)
		for leaf: Vector2i in [Vector2i(4, 16), Vector2i(5, 18), Vector2i(3, 20), Vector2i(27, 14),
				Vector2i(28, 17), Vector2i(26, 20), Vector2i(29, 22)]:
			_plot(img, leaf.x, leaf.y, Palette.FOREST_LEAF_MID)
			_plot(img, leaf.x + 1, leaf.y, Palette.FOREST_LEAF_LIGHT)
		_ellipse(img, 4.5, 6.0, 3.2, 1.8, Palette.MOSS)
		_ellipse(img, 26.5, 6.0, 3.4, 1.9, Palette.MOSS)
		_plot(img, 4, 5, Palette.MOSS_LIGHT)
		_plot(img, 26, 5, Palette.MOSS_LIGHT)
		_plot(img, 27, 7, Palette.MOSS_DARK)
	else:
		# Emblema de moeda no centro da travessa (identidade da fazenda).
		_ellipse(img, 15.5, 6.0, 2.2, 2.2, Palette.CURSOR_OUTLINE)
		_ellipse(img, 15.5, 6.0, 1.5, 1.5, Palette.UI_GOLD)
		_plot(img, 15, 5, Palette.CURSOR_BRIGHT)
	_add_outline(img, Palette.C_OUTLINE)
	_save_png(img, path)
	_save_preview(img, preview_name, 6)


func _vine(img: Image, x: int, y: int, length: int, color: Color) -> void:
	for i in length:
		_plot(img, x + (1 if i % 4 == 2 else 0), y + i, color)


# ------------------------------------------------------------------ monstros

func _build_monsters() -> void:
	for art: Dictionary in MONSTER_ART:
		var monster_id: String = String(art["id"])
		# 2026-12-19: o icone do catalogo passou a ser o V5 (tools/v5_icon.gd);
		# _draw_monster fica so' para a previa antiga.
		var img: Image = V5Icon.icon(StringName(monster_id))
		_save_png(img, MONSTERS_DIR + monster_id + ".png")
		_save_preview(img, "monster_%s_preview.png" % monster_id, 6)


func _draw_monster(art: Dictionary) -> Image:
	# Monta um sprite 32x32 a partir das partes (cauda, orelhas, crista,
	# corpo e rosto) e aplica o contorno escuro da paleta.
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_draw_monster_tail(img, art)
	_draw_monster_ears(img, art)
	_draw_monster_crest(img, art)
	match String(art["body"]):
		"drop":
			_draw_body_drop(img, art)
		"serpent":
			_draw_body_serpent(img, art)
		"moth":
			_draw_body_moth(img, art)
		_:
			_draw_body_round(img, art)
	_draw_monster_face(img, art)
	var outline: Color = art["outline"]
	_add_outline(img, outline)
	return img


func _draw_monster_tail(img: Image, art: Dictionary) -> void:
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var highlight: Color = art["highlight"]
	var belly: Color = art["belly"]
	match String(art["tail"]):
		"flame":
			_ellipse(img, 25.5, 20.5, 4.2, 5.2, dark)
			_ellipse(img, 25.5, 21.5, 3.1, 3.9, mid)
			_ellipse(img, 25.5, 22.4, 1.9, 2.6, highlight)
			_ellipse(img, 25.5, 23.0, 0.9, 1.3, belly)
			_plot(img, 26, 13, dark)
			_plot(img, 27, 14, dark)
			_plot(img, 27, 15, mid)
			_plot(img, 26, 16, mid)
		"fin":
			_ellipse(img, 6.5, 20.5, 2.8, 2.2, dark)
			_ellipse(img, 24.5, 20.5, 2.8, 2.2, dark)
			_plot(img, 6, 19, mid)
			_plot(img, 24, 19, mid)
			_plot(img, 5, 20, light)
			_plot(img, 25, 20, light)
		"curve":
			_ellipse(img, 26.0, 22.5, 2.8, 2.6, dark)
			_ellipse(img, 26.5, 22.0, 1.6, 1.5, mid)
		_:
			pass


func _draw_monster_ears(img: Image, art: Dictionary) -> void:
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var accent: Color = art["accent"]
	match String(art["ears"]):
		"round":
			for side in 2:
				var cx: float = 8.8 if side == 0 else 22.2
				_ellipse(img, cx, 10.2, 3.8, 3.8, mid)
				_ellipse(img, cx, 10.2, 2.1, 2.1, accent)
				_plot(img, int(cx) - 2, 7, light)
		"pointy":
			for side in 2:
				var base_ear: int = 11 if side == 0 else 21
				for i in 7:
					var half: int = i / 2
					for dx in range(-half, half + 1):
						_plot(img, base_ear + dx, 7 + i, dark)
						if half >= 2 and absi(dx) <= half - 1:
							_plot(img, base_ear + dx, 7 + i, mid)
					if i >= 3 and i <= 5:
						_plot(img, base_ear, 7 + i, light)
		"horns":
			for side in 2:
				var grow: int = -1 if side == 0 else 1
				var base_horn: int = 10 if side == 0 else 21
				for i in 6:
					var hx: int = base_horn + grow * (i / 2)
					_ellipse(img, float(hx), float(12 - i), 1.6, 1.3, dark)
					_plot(img, hx, 12 - i, light)
				_plot(img, base_horn + grow * 3, 7, light)
		_:
			pass


func _draw_monster_crest(img: Image, art: Dictionary) -> void:
	var deep: Color = art["deep"]
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var highlight: Color = art["highlight"]
	var accent: Color = art["accent"]
	match String(art["crest"]):
		"flame":
			_ellipse(img, 15.5, 10.8, 3.0, 3.9, dark)
			_ellipse(img, 15.5, 11.8, 2.0, 2.8, mid)
			_ellipse(img, 15.5, 12.4, 1.1, 1.6, highlight)
			_plot(img, 15, 5, dark)
			_plot(img, 16, 6, dark)
			_plot(img, 16, 7, mid)
		"leaves":
			_ellipse(img, 8.5, 9.5, 4.6, 2.9, dark)
			_ellipse(img, 8.5, 9.2, 3.2, 1.8, mid)
			_ellipse(img, 7.0, 8.4, 1.6, 0.9, highlight)
			_plot(img, 4, 9, deep)
			_plot(img, 13, 10, deep)
			_ellipse(img, 23.0, 9.8, 4.6, 2.9, dark)
			_ellipse(img, 23.0, 9.5, 3.2, 1.8, mid)
			_ellipse(img, 21.5, 8.7, 1.6, 0.9, highlight)
			_plot(img, 19, 10, deep)
			_plot(img, 28, 9, deep)
			_rect(img, 15, 10, 2, 5, deep)
			_plot(img, 15, 10, mid)
			_plot(img, 16, 11, dark)
		"fin":
			# Vela dorsal: triangulo alto com membrana colorida e borda escura.
			var halves: Array[int] = [0, 1, 1, 2, 2, 3, 4]
			for i in halves.size():
				var half: int = halves[i]
				var y: int = 6 + i
				for dx in range(-half, half + 1):
					var color: Color = dark
					if absi(dx) <= maxi(0, half - 1):
						color = accent if i < 6 else mid
					_plot(img, 15 + dx, y, color)
		"spines":
			# Tres espinhos no topo da cabeca.
			for k in 3:
				var sx: int = 10 + k * 4
				for j in 3:
					var half: int = 2 - j
					var y: int = 9 + j
					for dx in range(-half, half + 1):
						_plot(img, sx + dx, y, accent if j == 0 else dark)
		"halo":
			# Aro flutuante acima da cabeca (dourado nos elarion, etc.).
			_ellipse(img, 15.5, 7.0, 5.2, 2.0, accent)
			_ellipse(img, 15.5, 7.0, 3.4, 1.0, dark)
			_plot(img, 11, 6, highlight)
		"flower":
			# Flor de lotus (petalas claras com miolo brilhante).
			for k in 5:
				var angle: float = -PI * 0.5 + float(k) * TAU / 5.0
				var px: float = 15.5 + cos(angle) * 2.8
				var py: float = 8.2 + sin(angle) * 2.1
				_ellipse(img, px, py, 1.7, 1.4, accent)
			_ellipse(img, 15.5, 8.2, 1.2, 1.0, highlight)
		"antennae":
			_plot(img, 12, 9, dark)
			_plot(img, 11, 8, dark)
			_plot(img, 10, 7, dark)
			_plot(img, 9, 6, accent)
			_plot(img, 8, 5, accent)
			_plot(img, 19, 9, dark)
			_plot(img, 20, 8, dark)
			_plot(img, 21, 7, dark)
			_plot(img, 22, 6, accent)
			_plot(img, 23, 5, accent)
		_:
			pass


func _draw_body_round(img: Image, art: Dictionary) -> void:
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var highlight: Color = art["highlight"]
	var belly: Color = art["belly"]
	_ellipse(img, 15.5, 20.5, 8.6, 7.8, mid)
	_ellipse(img, 19.0, 24.0, 5.4, 4.2, dark)
	_ellipse(img, 11.8, 15.2, 4.6, 3.4, light)
	_ellipse(img, 10.6, 14.2, 1.8, 1.2, highlight)
	_ellipse(img, 15.5, 23.2, 5.0, 4.2, belly)
	# Patas.
	_ellipse(img, 11.0, 27.8, 3.0, 2.0, dark)
	_ellipse(img, 20.0, 27.8, 3.0, 2.0, dark)
	_plot(img, 10, 27, mid)
	_plot(img, 19, 27, mid)


func _draw_body_drop(img: Image, art: Dictionary) -> void:
	var deep: Color = art["deep"]
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var highlight: Color = art["highlight"]
	var belly: Color = art["belly"]
	# Bico da gota: linhas que alargam ate o corpo.
	for y in range(5, 17):
		var half: int = maxi(0, (y - 5) * 5 / 11)
		for dx in range(-half, half + 1):
			var color: Color = mid
			if half >= 2 and dx >= half - 1:
				color = dark
			elif half >= 2 and dx <= -half + 1:
				color = light
			_plot(img, 15 + dx, y, color)
	# Corpo.
	_ellipse(img, 15.5, 21.0, 8.5, 7.6, mid)
	_ellipse(img, 18.8, 24.0, 5.2, 4.4, dark)
	_ellipse(img, 15.5, 23.0, 4.7, 3.9, light)
	_ellipse(img, 15.5, 23.6, 2.7, 2.1, belly)
	# Pezinhos.
	_ellipse(img, 11.5, 27.8, 2.6, 1.5, deep)
	_ellipse(img, 19.5, 27.8, 2.6, 1.5, deep)
	# Brilhos.
	_plot(img, 8, 18, light)
	_plot(img, 8, 19, light)
	_plot(img, 9, 17, highlight)
	_plot(img, 9, 18, highlight)
	_plot(img, 15, 7, light)
	_plot(img, 15, 8, highlight)


func _draw_body_serpent(img: Image, art: Dictionary) -> void:
	var deep: Color = art["deep"]
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var highlight: Color = art["highlight"]
	var belly: Color = art["belly"]
	# Cauda enrolada atras do corpo.
	_ellipse(img, 26.0, 22.5, 4.4, 5.4, dark)
	_ellipse(img, 26.0, 22.8, 3.0, 3.8, mid)
	_ellipse(img, 26.0, 23.4, 1.6, 2.2, light)
	# Corpo.
	_ellipse(img, 14.5, 20.8, 8.2, 7.6, mid)
	_ellipse(img, 17.8, 24.2, 5.0, 4.2, dark)
	_ellipse(img, 10.8, 15.6, 4.4, 3.2, light)
	_ellipse(img, 9.8, 14.6, 1.6, 1.0, highlight)
	_ellipse(img, 14.5, 23.4, 4.8, 4.0, belly)
	# Barriga segmentada (aneis).
	_plot(img, 11, 24, deep)
	_plot(img, 12, 25, deep)
	_plot(img, 14, 25, deep)
	_plot(img, 15, 26, deep)
	_plot(img, 17, 25, deep)
	# Pes.
	_ellipse(img, 10.0, 27.8, 2.8, 1.9, dark)
	_ellipse(img, 18.8, 27.8, 2.8, 1.9, dark)


func _draw_body_moth(img: Image, art: Dictionary) -> void:
	var deep: Color = art["deep"]
	var dark: Color = art["dark"]
	var mid: Color = art["mid"]
	var light: Color = art["light"]
	var highlight: Color = art["highlight"]
	var belly: Color = art["belly"]
	var accent: Color = art["accent"]
	# Asas grandes com ocelos coloridos.
	_ellipse(img, 7.5, 15.5, 6.4, 6.2, dark)
	_ellipse(img, 23.5, 15.5, 6.4, 6.2, dark)
	_ellipse(img, 7.5, 14.8, 4.8, 4.6, mid)
	_ellipse(img, 23.5, 14.8, 4.8, 4.6, mid)
	_ellipse(img, 7.5, 15.0, 2.0, 2.0, accent)
	_ellipse(img, 23.5, 15.0, 2.0, 2.0, accent)
	_ellipse(img, 7.5, 15.0, 0.9, 0.9, deep)
	_ellipse(img, 23.5, 15.0, 0.9, 0.9, deep)
	_plot(img, 5, 11, highlight)
	_plot(img, 21, 11, highlight)
	# Corpo esguio.
	_ellipse(img, 15.5, 20.0, 5.6, 7.4, mid)
	_ellipse(img, 18.2, 23.0, 3.2, 4.6, dark)
	_ellipse(img, 12.4, 15.0, 2.6, 2.0, light)
	_ellipse(img, 15.5, 23.0, 3.0, 4.4, belly)
	# Abdomen pontudo.
	_ellipse(img, 15.5, 28.0, 2.8, 1.8, deep)


func _draw_monster_face(img: Image, art: Dictionary) -> void:
	var deep: Color = art["deep"]
	var eye: Color = art["eye"]
	var highlight: Color = art["highlight"]
	var accent: Color = art["accent"]
	var eye_y: int = 17
	if String(art["body"]) == "moth":
		eye_y = 16
	_rect(img, 10, eye_y + 1, 2, 3, eye)
	_rect(img, 19, eye_y + 1, 2, 3, eye)
	_plot(img, 10, eye_y + 1, highlight)
	_plot(img, 19, eye_y + 1, highlight)
	_plot(img, 15, eye_y + 5, deep)
	_plot(img, 16, eye_y + 5, deep)
	if bool(art.get("cheeks", false)):
		_plot(img, 8, eye_y + 5, accent)
		_plot(img, 9, eye_y + 5, accent)
		_plot(img, 21, eye_y + 5, accent)
		_plot(img, 22, eye_y + 5, accent)


# ------------------------------------------------------------- file I/O

func _save_png(img: Image, res_path: String) -> void:
	var absolute := ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	var err := img.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [res_path, err])
	else:
		print("Gerado: ", res_path)


func _save_preview(img: Image, file_name: String, scale: int) -> void:
	var dir_path := ProjectSettings.globalize_path(PREVIEW_DIR)
	DirAccess.make_dir_recursive_absolute(dir_path)
	var scaled := img.duplicate() as Image
	scaled.resize(img.get_width() * scale, img.get_height() * scale, Image.INTERPOLATE_NEAREST)
	scaled.save_png(dir_path.path_join(file_name))


# ------------------------------------------------------------- primitivas

func _new_tile() -> Image:
	return Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)


func _plot(img: Image, x: int, y: int, color: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, color)


func _rect(img: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for yy in range(y, y + height):
		for xx in range(x, x + width):
			_plot(img, xx, yy, color)


func _frame(img: Image, color: Color) -> void:
	var width := img.get_width()
	var height := img.get_height()
	for x in width:
		_plot(img, x, 0, color)
		_plot(img, x, height - 1, color)
	for y in height:
		_plot(img, 0, y, color)
		_plot(img, width - 1, y, color)


func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	var min_x: int = int(floor(cx - rx))
	var max_x: int = int(ceil(cx + rx))
	var min_y: int = int(floor(cy - ry))
	var max_y: int = int(ceil(cy + ry))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_plot(img, x, y, color)


func _add_outline(img: Image, color: Color) -> void:
	var width := img.get_width()
	var height := img.get_height()
	var to_paint: Array[Vector2i] = []
	for y in height:
		for x in width:
			if img.get_pixel(x, y).a > 0.0:
				continue
			var has_neighbour := false
			for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := x + offset.x
				var ny := y + offset.y
				if nx < 0 or ny < 0 or nx >= width or ny >= height:
					continue
				if img.get_pixel(nx, ny).a > 0.0:
					has_neighbour = true
					break
			if has_neighbour:
				to_paint.append(Vector2i(x, y))
	for p in to_paint:
		img.set_pixel(p.x, p.y, color)


func _hash(x: int, y: int, seed: int) -> int:
	var value: int = x * 374761393 + y * 668265263 + seed * 1274126177
	value = (value ^ (value >> 13)) * 1274126177
	value = value ^ (value >> 16)
	return absi(value)

