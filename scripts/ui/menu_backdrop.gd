extends Control
## Cenario do menu principal: orla da floresta ao anoitecer, montada so com a
## arte existente do projeto (atlas da floresta e props), sem asset novo.
##
## Camadas, de tras para frente:
##   1. ceu em faixas chapadas (tons escuros de pinho da Palette, sem gradiente);
##   2. fileira distante de pinheiros + veu do ceu por cima (profundidade);
##   3. arvores, pinheiros e arbustos proximos nas laterais (centro livre);
##   4. chao: 2 linhas de grama da floresta + capim e decoracao na borda;
##   5. vaga-lumes dourados de 1 px que piscam e flutuam devagar.
## Tudo e' posicionado com semente fixa: o cenario e' sempre o mesmo.

const Palette := preload("res://scripts/art/palette.gd")

const FOREST_ATLAS := preload("res://assets/environment/forest_atlas.png")
const PINE := preload("res://assets/environment/props/pine.png")
const TREE := preload("res://assets/environment/props/tree.png")
const TREE_BIG := preload("res://assets/environment/props/tree_big.png")
const BUSH := preload("res://assets/environment/props/bush_forest.png")
const ROCK := preload("res://assets/environment/props/rock_mossy.png")

const VIEW_SIZE := Vector2(640, 360)
const TILE := 16
const GROUND_ROWS := 2
const LAYOUT_SEED := 7
## Faixas do ceu (de cima para baixo) e a altura de cada uma em px.
const SKY_BAND_HEIGHT := 48
## Opacidade do veu sobre a fileira distante (UI pode usar alpha — PX-02).
const HAZE_ALPHA := 0.55
const FIREFLY_COUNT := 14

# Celulas do forest_atlas.png (ver tools/generate_pixel_art.gd).
const GRASS_CELLS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
const EDGE_GRASS_CELLS: Array[Vector2i] = [
	Vector2i(8, 2), Vector2i(9, 2), Vector2i(10, 2), Vector2i(11, 2),
	Vector2i(12, 2), Vector2i(13, 2), Vector2i(14, 2), Vector2i(15, 2),
]
const DECOR_CELLS: Array[Vector2i] = [
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
	Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2),
]

var _rng := RandomNumberGenerator.new()
var _ground_top: float = VIEW_SIZE.y - GROUND_ROWS * TILE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = LAYOUT_SEED
	_build_sky()
	_build_far_trees()
	_build_near_props()
	_build_ground()
	_build_fireflies()


func _build_sky() -> void:
	var sky := Control.new()
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.size = VIEW_SIZE
	sky.draw.connect(_draw_sky.bind(sky))
	add_child(sky)


## Faixas chapadas que clareiam ate o horizonte, com dither ordenado de 3
## linhas em cada emenda (a cor de baixo invade a de cima: 1/4, 1/2, 3/4).
func _draw_sky(sky: Control) -> void:
	var bands: Array[Color] = [
		Palette.UI_BACKDROP, Palette.PINE_OUTLINE, Palette.FOREST_LEAF_OUTLINE,
		Palette.PINE_DEEP, Palette.FOREST_LEAF_DEEP,
	]
	sky.draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), bands[0])
	var top: float = _ground_top - SKY_BAND_HEIGHT * (bands.size() - 1)
	for i in range(1, bands.size()):
		var y: float = top + SKY_BAND_HEIGHT * (i - 1)
		sky.draw_rect(Rect2(0, y, VIEW_SIZE.x, _ground_top - y), bands[i])
		_draw_dither_seam(sky, y, bands[i])


func _draw_dither_seam(sky: Control, seam_y: float, lower: Color) -> void:
	var width: int = int(VIEW_SIZE.x)
	for row in 3:
		var y: float = seam_y - 3 + row
		for x in width:
			var on: bool
			match row:
				0: on = x % 4 == (int(y) % 2) * 2
				1: on = (x + int(y)) % 2 == 0
				_: on = x % 4 != ((int(y) % 2) * 2 + 1) % 4
			if on:
				sky.draw_rect(Rect2(x, y, 1, 1), lower)


func _build_far_trees() -> void:
	var x: float = -12.0
	while x < VIEW_SIZE.x:
		var texture: Texture2D = PINE if _rng.randf() < 0.75 else TREE
		var sink: float = _rng.randf_range(10.0, 22.0)
		_add_sprite(texture, Vector2(x, _ground_top + sink - texture.get_height()))
		x += _rng.randf_range(14.0, 24.0)
	var haze: Color = Palette.FOREST_LEAF_OUTLINE
	haze.a = HAZE_ALPHA
	_add_rect(Rect2(0, 0, VIEW_SIZE.x, _ground_top), haze)


func _build_near_props() -> void:
	# Pes das arvores um pouco dentro do chao; centro (x 200..440) livre para o menu.
	var base: float = _ground_top + 6.0
	var props: Array = [
		[PINE, -10.0], [TREE_BIG, 14.0], [PINE, 46.0], [TREE, 78.0], [BUSH, 108.0],
		[ROCK, 128.0], [BUSH, 150.0],
		[BUSH, 474.0], [ROCK, 496.0], [TREE, 520.0], [PINE, 548.0],
		[TREE_BIG, 576.0], [PINE, 612.0],
	]
	for entry: Array in props:
		var texture: Texture2D = entry[0]
		_add_sprite(texture, Vector2(entry[1], base - texture.get_height()))


func _build_ground() -> void:
	var columns: int = int(ceil(VIEW_SIZE.x / TILE))
	for row in GROUND_ROWS:
		for col in columns:
			var cell: Vector2i = GRASS_CELLS[_rng.randi() % GRASS_CELLS.size()]
			_add_tile(cell, Vector2(col * TILE, _ground_top + row * TILE))
	# Borda de capim sobre o horizonte do chao e decoracao espalhada.
	for col in columns:
		var edge: Vector2i = EDGE_GRASS_CELLS[_rng.randi() % EDGE_GRASS_CELLS.size()]
		_add_tile(edge, Vector2(col * TILE, _ground_top - TILE + 4))
		if _rng.randf() < 0.35:
			var decor: Vector2i = DECOR_CELLS[_rng.randi() % DECOR_CELLS.size()]
			_add_tile(decor, Vector2(col * TILE, _ground_top + TILE * _rng.randi_range(0, 1)))


func _build_fireflies() -> void:
	for i in FIREFLY_COUNT:
		var dot := ColorRect.new()
		dot.color = Palette.GOLD_LIGHT if i % 3 else Palette.GOLD_BRIGHT
		dot.size = Vector2.ONE * (2 if i % 4 == 0 else 1)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.position = Vector2(
				_rng.randf_range(8.0, VIEW_SIZE.x - 8.0),
				_rng.randf_range(_ground_top - 150.0, _ground_top - 6.0)).floor()
		dot.modulate.a = 0.0
		add_child(dot)
		_animate_firefly(dot)


## Pisca (aparece/some em <= 0,5 s, FX-01) e deriva alguns px, em loop.
func _animate_firefly(dot: ColorRect) -> void:
	var drift := Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-8.0, 4.0)).round()
	var start: Vector2 = dot.position
	var tween := dot.create_tween().set_loops()
	tween.tween_interval(_rng.randf_range(0.2, 3.0))
	tween.tween_property(dot, "modulate:a", 1.0, 0.4)
	tween.parallel().tween_property(dot, "position", start + drift, 2.4)
	tween.tween_property(dot, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func() -> void: dot.position = start)


func _add_rect(rect: Rect2, color: Color) -> void:
	var node := ColorRect.new()
	node.position = rect.position
	node.size = rect.size
	node.color = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)


func _add_sprite(texture: Texture2D, at: Vector2) -> void:
	var node := TextureRect.new()
	node.texture = texture
	node.position = at.round()
	node.size = texture.get_size()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)


func _add_tile(cell: Vector2i, at: Vector2) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = FOREST_ATLAS
	atlas.region = Rect2(cell * TILE, Vector2(TILE, TILE))
	_add_sprite(atlas, at)
