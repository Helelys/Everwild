extends RefCounted
## Paredoes de rocha que contornam a fazenda e a cidade.
##
## V3 (2026-12-21): convertidos da imagem de referencia do usuario
## (art_src/pxl/ref/cliffs/cliffs_ref.webp: 20 pecas de colunas de pedra com
## musgo). As pecas entram empilhadas de tras para a frente em volta do mapa,
## formando um PNG do tamanho do mapa por regiao, sem repeticao de tile:
## - em cima, montes altos cortados pela borda do mapa e montes baixos no pe';
## - dos lados, as pecas altas com o lado reto encostado na borda;
## - embaixo, o alto das pedras aparece em primeiro plano.
##
## O PNG e' a textura de um TileSet em que cada celula de parede aponta para o
## pedaco dela no mapa (atlas = celula), com colisao em todas (World = bit 1).
## A camada "Cliffs" continua sendo um TileMapLayer comum.
##
## Usado por tools/generate_cliffs.gd (aplica nas cenas existentes), por
## tools/farm_layout_v2.gd, tools/generate_town.gd e tools/generate_mountain.gd.
##
## Montanha (2026-12-21): "north" abre uma passagem no paredao de cima (a
## fazenda sobe para a trilha da montanha); "ridges" sao faixas de pedra que
## cruzam o mapa (os degraus da montanha), cada uma com uma abertura onde
## entra a escada; "cave" esculpe a boca da caverna no paredao de cima.

const Palette := preload("res://scripts/art/palette.gd")
const RockArt := preload("res://tools/rock_art.gd")
const T := 16
const REF_PATH := "res://art_src/pxl/ref/cliffs/cliffs_ref.webp"
const OUT_DIR := "res://assets/environment/cliffs/"
const ROW_COUNTS: Array[int] = [10, 10]
const TOKENS := ["CLIFF_OUTLINE", "CLIFF_DEEP", "CLIFF_DARK", "CLIFF_MID", "CLIFF_LIGHT",
	"ROCK_WARM_LIGHT", "LEAF_DARK", "GRASS_DARK", "MOSS_LIGHT"]

## Espessura da parede, em celulas.
const TOP_ROWS := 5
const SIDE_COLS := 2
const BOTTOM_ROWS := 2
## Mapas: tamanho em celulas e passagens (primeira e ultima linha/coluna
## abertas; x > y = lado fechado).
const CLOSED := Vector2i(1, 0)
const MAPS := {
	&"farm": {"size": Vector2i(60, 42), "west": CLOSED, "east": Vector2i(20, 23), "south": Vector2i(30, 33),
		"north": Vector2i(30, 33), "seed": 11},
	# Passagem sul da cidade (2026-12-22): a estrada para a praia.
	&"town": {"size": Vector2i(64, 46), "west": Vector2i(20, 23), "east": CLOSED, "south": Vector2i(30, 33), "seed": 29},
	&"mountain": {"size": Vector2i(40, 52), "west": CLOSED, "east": CLOSED, "south": Vector2i(18, 21), "seed": 37,
		"ridges": [
			{"row": 37, "rows": 3, "open": Vector2i(28, 30)},
			{"row": 24, "rows": 3, "open": Vector2i(8, 10)},
			{"row": 11, "rows": 3, "open": Vector2i(27, 29)},
		],
		"cave": 320},
}
## Boca da caverna: largura e altura (px) do arco, com o pe' no chao (linha
## TOP_ROWS) e a moldura de pedra em volta.
const CAVE_SIZE := Vector2i(42, 40)
const CAVE_RIM := 5

## Pecas da referencia (linha_coluna) por uso.
const TALL_LEFT := ["1_1", "2_1"]
const TALL_RIGHT := ["1_10", "2_10"]
const BULGE_LEFT := ["1_5", "2_5"]
const BULGE_RIGHT := ["1_6", "2_6"]
const LOW_LEFT := ["1_2", "1_3", "1_4", "2_2", "2_3", "2_4"]
const LOW_RIGHT := ["1_8", "1_9", "2_7", "2_8", "2_9"]


static func png_path(map: StringName) -> String:
	return "%s%s_cliffs.png" % [OUT_DIR, map]


static func tileset_path(map: StringName) -> String:
	return "%s%s_cliffs.tres" % [OUT_DIR, map]


## Celulas de parede do mapa (as passagens ficam de fora).
static func wall_cells(map: StringName) -> Array[Vector2i]:
	var info: Dictionary = MAPS[map]
	var size: Vector2i = info["size"]
	var out: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			var side: bool = x < SIDE_COLS or x >= size.x - SIDE_COLS
			if y >= TOP_ROWS and y < size.y - BOTTOM_ROWS and not side:
				continue
			if x < SIDE_COLS and _open(info["west"], y):
				continue
			if x >= size.x - SIDE_COLS and _open(info["east"], y):
				continue
			if y >= size.y - BOTTOM_ROWS and _open(info["south"], x):
				continue
			if y < TOP_ROWS and _open(info.get("north", CLOSED), x):
				continue
			out.append(Vector2i(x, y))
	for ridge: Dictionary in info.get("ridges", []):
		for y in range(ridge["row"], ridge["row"] + ridge["rows"]):
			for x in range(SIDE_COLS, size.x - SIDE_COLS):
				if not _open(ridge["open"], x):
					out.append(Vector2i(x, y))
	return out


## Celulas das faixas de pedra (sem as aberturas), so' para quem monta o mapa.
static func ridge_cells(map: StringName) -> Dictionary:
	var out := {}
	var size: Vector2i = MAPS[map]["size"]
	for ridge: Dictionary in MAPS[map].get("ridges", []):
		for y in range(ridge["row"], ridge["row"] + ridge["rows"]):
			for x in range(SIDE_COLS, size.x - SIDE_COLS):
				if not _open(ridge["open"], x):
					out[Vector2i(x, y)] = true
	return out


## Pinta a camada "Cliffs" e devolve as celulas ocupadas ({celula: true}).
static func paint(cliffs: TileMapLayer, map: StringName) -> Dictionary:
	var wall := {}
	cliffs.clear()
	cliffs.tile_set = load(tileset_path(map))
	for cell in wall_cells(map):
		cliffs.set_cell(cell, 0, cell)
		wall[cell] = true
	return wall


## TileSet do mapa (precisa do PNG ja' importado).
static func build_tileset(map: StringName) -> int:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = load(png_path(map))
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	var h := T * 0.5
	var square := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	for cell in wall_cells(map):
		src.create_tile(cell)
		var data := src.get_tile_data(cell, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, square)
	return ResourceSaver.save(ts, tileset_path(map))


## Grava o PNG da parede. Devolve quantos pixels cairam fora das celulas de
## parede e foram apagados (deve ser 0: a pedra ficaria com corte reto).
static func build(map: StringName) -> int:
	var info: Dictionary = MAPS[map]
	var size: Vector2i = Vector2i(info["size"]) * T
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var stamps := _layout(info, pieces())
	stamps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["order"] != b["order"]:
			return a["order"] < b["order"]
		return a["pos"].x < b["pos"].x)
	for stamp: Dictionary in stamps:
		var piece: Image = stamp["image"]
		img.blend_rect(piece, Rect2i(Vector2i.ZERO, piece.get_size()), stamp["pos"])
	_fill_holes(img, info)
	_soften_joints(img)
	if info.has("cave"):
		_carve_cave(img, int(info["cave"]))
	_ground_shadow(img)
	var wall := {}
	for cell in wall_cells(map):
		wall[cell] = true
	var lost := 0
	for y in size.y:
		for x in size.x:
			if img.get_pixel(x, y).a > 0.0 and not wall.has(Vector2i(x / T, y / T)):
				if img.get_pixel(x, y) != Palette.GRASS_DARK:
					lost += 1
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	img.save_png(ProjectSettings.globalize_path(png_path(map)))
	return lost


## {"linha_coluna": Image} com as 20 pecas no tamanho e nas cores do jogo.
static func pieces() -> Dictionary:
	var colors: Array[Color] = []
	for token: String in TOKENS:
		colors.append(Palette.tokens()[token])
	var out := {}
	for piece: Dictionary in RockArt.crop(REF_PATH, ROW_COUNTS):
		var image := RockArt.convert_rock(piece["image"], colors)
		var key := "%d_%d" % [piece["row"], piece["col"]]
		image = image.get_region(image.get_used_rect())
		if key in TALL_LEFT or key in LOW_LEFT:
			image = _open_flat_side(image, true)
		elif key in TALL_RIGHT or key in LOW_RIGHT:
			image = _open_flat_side(image, false)
		out[key] = image
	return out


## Tira o contorno do lado reto da peca, para ela emendar na vizinha (ou na
## borda do mapa) sem uma linha preta no meio da pedra.
static func _open_flat_side(image: Image, left: bool) -> Image:
	var size := image.get_size()
	var cut := 0
	while cut < 3:
		var x: int = cut if left else size.x - 1 - cut
		var dark := 0
		var solid := 0
		for y in size.y:
			var c := image.get_pixel(x, y)
			solid += int(c.a > 0.0)
			dark += int(c.a > 0.0 and (c == Palette.CLIFF_OUTLINE or c == Palette.CLIFF_DEEP))
		if solid * 2 > size.y and dark * 2 < solid:
			break
		cut += 1
	return image.get_region(Rect2i(cut if left else 0, 0, size.x - cut, size.y))


# ----------------------------------------------------------------- montagem

static func _open(gap: Vector2i, at: int) -> bool:
	return at >= gap.x and at <= gap.y


## [{"image", "pos", "order"}]: todas as pecas em volta do mapa.
static func _layout(info: Dictionary, art: Dictionary) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = info["seed"]
	var size: Vector2i = Vector2i(info["size"]) * T
	var out: Array[Dictionary] = []
	var north: Vector2i = info.get("north", CLOSED)
	if north.x > north.y:
		_layout_top(out, art, 0, size.x, rng)
	else:
		var gx0 := north.x * T
		var gx1 := (north.y + 1) * T
		var first := out.size()
		_layout_top(out, art, 0, gx0, rng)
		_layout_top(out, art, gx1, size.x, rng)
		# Nada do paredao entra no vao (seria cortado reto): as pontas ficam
		# com as pecas de _gap_flanks.
		var kept: Array[Dictionary] = out.slice(0, first)
		for stamp: Dictionary in out.slice(first):
			var x0: int = stamp["pos"].x
			var x1: int = x0 + (stamp["image"] as Image).get_width()
			if x1 <= gx0 - 6 or x0 >= gx1 + 6:
				kept.append(stamp)
		out.assign(kept)
		_gap_flanks(out, art, gx0, gx1, rng)
	for ridge: Dictionary in info.get("ridges", []):
		var open: Vector2i = ridge["open"]
		var base: int = (ridge["row"] + ridge["rows"]) * T - 1
		# Nas pontas de fora a faixa entra por baixo do paredao lateral.
		_layout_ridge(out, art, SIDE_COLS * T - 12, open.x * T, base, rng)
		_layout_ridge(out, art, (open.y + 1) * T, size.x - SIDE_COLS * T + 12, base, rng)
	var top := TOP_ROWS * T
	var end := size.y
	for side: String in ["west", "east"]:
		var gap: Vector2i = info[side]
		if gap.x > gap.y:
			_layout_side(out, art, side, size.x, top, end, false, rng)
		else:
			_layout_side(out, art, side, size.x, top, gap.x * T, false, rng)
			_layout_side(out, art, side, size.x, (gap.y + 1) * T, end, true, rng)
	var south: Vector2i = info["south"]
	if south.x > south.y:
		_layout_bottom(out, art, 0, size.x, size.y, rng)
	else:
		_layout_bottom(out, art, 0, south.x * T, size.y, rng)
		_layout_bottom(out, art, (south.y + 1) * T, size.x, size.y, rng)
	return out


static func _stamp(out: Array[Dictionary], image: Image, pos: Vector2i, order: int) -> void:
	out.append({"image": image, "pos": pos, "order": order})


## Monte inteiro: uma peca de lado reto a' direita colada numa a' esquerda. As
## duas se alinham pelo pe' do lado reto, para a emenda nao virar um degrau.
static func _mound(out: Array[Dictionary], right: Image, left: Image, x: int, base: int) -> void:
	var foot_r := right.get_height() - _foot_at(right, right.get_width() - 1)
	var foot_l := left.get_height() - _foot_at(left, 0)
	var line := base - maxi(foot_r, foot_l)
	_stamp(out, right, Vector2i(x - right.get_width() + 1, line + foot_r - right.get_height()), base)
	_stamp(out, left, Vector2i(x, line + foot_l - left.get_height()), base)


## Linha logo abaixo do ultimo pixel de pedra da coluna `x`.
static func _foot_at(image: Image, x: int) -> int:
	for y in range(image.get_height() - 1, -1, -1):
		if image.get_pixel(x, y).a > 0.0:
			return y + 1
	return image.get_height()


static func _pick(rng: RandomNumberGenerator, names: Array, art: Dictionary) -> Image:
	return art[names[rng.randi_range(0, names.size() - 1)]]


## Paredao de cima entre x0 e x1 (px). Com o mapa inteiro (0..largura) o
## resultado e' o mesmo de antes da passagem norte.
static func _layout_top(out: Array[Dictionary], art: Dictionary, x0: int, width: int, rng: RandomNumberGenerator) -> void:
	# Fundo: montes altos mais atras, para o ceu nunca aparecer entre os da frente.
	var x := x0
	while x < width + 30:
		_mound(out, _pick(rng, TALL_RIGHT, art), _pick(rng, TALL_LEFT, art), x, rng.randi_range(44, 52))
		x += rng.randi_range(36, 42)
	# Frente: montes altos que descem ate' o chao; entre um e outro, um monte
	# baixo fecha o vao, e as vezes mais um fica na frente.
	x = x0 + rng.randi_range(6, 20)
	while x < width + 60:
		_mound(out, _pick(rng, TALL_RIGHT, art), _pick(rng, TALL_LEFT, art), x, rng.randi_range(69, 75))
		var step := rng.randi_range(46, 54)
		_mound(out, _pick(rng, LOW_RIGHT, art), _pick(rng, LOW_LEFT, art), x - 25 + rng.randi_range(-2, 2), rng.randi_range(75, 78))
		if rng.randf() < 0.55:
			_mound(out, _pick(rng, LOW_RIGHT, art), _pick(rng, LOW_LEFT, art), x + rng.randi_range(-6, 6), 79)
		x += step


## Lados da passagem norte: uma peca alta com o lado redondo virado para a
## passagem (cobre a altura toda do paredao) e uma baixa no pe'.
static func _gap_flanks(out: Array[Dictionary], art: Dictionary, x0: int, x1: int, rng: RandomNumberGenerator) -> void:
	var foot := TOP_ROWS * T - 1
	# Duas pecas altas de cada lado: a de tras fecha o vao que os montes
	# tirados deixaram, a da frente da' a ponta redonda.
	for i in 2:
		var shift: int = 18 if i == 0 else 0
		var lift: int = 6 if i == 0 else 0
		var left: Image = art[TALL_LEFT[i % TALL_LEFT.size()]]
		_stamp(out, left, Vector2i(x0 - left.get_width() - shift, foot - lift - left.get_height() + 1), 400 + i)
		var right: Image = art[TALL_RIGHT[i % TALL_RIGHT.size()]]
		_stamp(out, right, Vector2i(x1 + shift, foot - lift - right.get_height() + 1), 400 + i)
	var low_l: Image = _pick(rng, LOW_LEFT, art)
	_stamp(out, low_l, Vector2i(x0 - low_l.get_width() - 6, foot - low_l.get_height() + 1), 401)
	var low_r: Image = _pick(rng, LOW_RIGHT, art)
	_stamp(out, low_r, Vector2i(x1 + 6, foot - low_r.get_height() + 1), 401)


## Faixa de pedra de x0 a x1 (px) com o pe' em `base`: montes baixos atras e
## outros na frente, as pontas redondas viradas para a abertura da escada.
static func _layout_ridge(out: Array[Dictionary], art: Dictionary, x0: int, x1: int, base: int,
		rng: RandomNumberGenerator) -> void:
	# Tres fileiras (de tras para a frente), para a faixa virar uma encosta
	# cheia em vez de uma mureta de pedras soltas.
	for row in 3:
		var lift: int = [14, 7, 0][row]
		# So' pecas que cabem na faixa (a de tras e' mais baixa).
		var limit := 3 * T - 1 - lift
		var rights := LOW_RIGHT.filter(func(k: String) -> bool: return (art[k] as Image).get_height() <= limit)
		var lefts := LOW_LEFT.filter(func(k: String) -> bool: return (art[k] as Image).get_height() <= limit)
		var x: int = x0 + 14 + int([12, 4, 0][row]) + rng.randi_range(0, 4)
		while true:
			var right := _pick(rng, rights, art)
			var left := _pick(rng, lefts, art)
			var last: bool = x + left.get_width() >= x1 - 2
			if last:
				x = x1 - left.get_width()
			_mound(out, right, left, x, base - lift - rng.randi_range(0, 2))
			if last:
				break
			x += rng.randi_range(17, 23)


## Coluna de pecas encostada na borda do mapa, de y0 (topo) a y1 (pe').
## `free_top`: a parede comeca ali (depois de uma passagem) e nada passa de y0.
static func _layout_side(out: Array[Dictionary], art: Dictionary, side: String, width: int, y0: int, y1: int,
		free_top: bool, rng: RandomNumberGenerator) -> void:
	var left: bool = side == "west"
	var tall: Array = TALL_LEFT if left else TALL_RIGHT
	var low: Array = LOW_LEFT if left else LOW_RIGHT
	var bulge: Array = BULGE_LEFT if left else BULGE_RIGHT
	var first := y0 + (88 if free_top else 34)
	var steps := maxi(1, roundi((y1 - 1 - first) / 46.0))
	for i in steps + 1:
		var base := first + (y1 - 1 - first) * i / steps
		if i > 0 and i < steps:
			base += rng.randi_range(-5, 5)
		_stamp_side(out, art[tall[(steps - i + 1) % tall.size()]], left, width, base, base)
		if i < steps and rng.randf() < 0.75:
			_stamp_side(out, _pick(rng, low, art), left, width, base + rng.randi_range(8, 18), base + 20)
	if free_top:
		# Topo largo: uma pedra saliente cobre a ponta fina da peca alta.
		var cap: Image = art[bulge[0]]
		var pos := Vector2i(30 - cap.get_width() if left else width - 30, y0 + 1)
		_stamp(out, cap, pos, y0 + cap.get_height())


static func _stamp_side(out: Array[Dictionary], image: Image, left: bool, width: int, base: int, order: int) -> void:
	_stamp(out, image, Vector2i(0 if left else width - image.get_width(), base - image.get_height()), order)


## Borda de baixo: so' o alto das pedras aparece, em primeiro plano.
static func _layout_bottom(out: Array[Dictionary], art: Dictionary, x0: int, x1: int, height: int,
		rng: RandomNumberGenerator) -> void:
	var top := height - BOTTOM_ROWS * T
	var names := BULGE_LEFT + BULGE_RIGHT
	var widest := 45
	var steps := ceili((x1 - x0 - widest) / 30.0)
	for i in steps + 1:
		var image: Image = art[names[(i * 3 + rng.randi_range(0, 1)) % names.size()]]
		var x := x0 + (x1 - x0 - image.get_width()) * i / steps
		_stamp(out, image, Vector2i(x, top + 1 + rng.randi_range(0, 7)), height + 100 + rng.randi_range(0, 9))
	var x := x0 + 22
	while x < x1 - 20:
		var right := _pick(rng, LOW_RIGHT, art)
		var left := _pick(rng, LOW_LEFT, art)
		var y := top + rng.randi_range(14, 19)
		_stamp(out, right, Vector2i(x - right.get_width() + 1, y), height + 120)
		_stamp(out, left, Vector2i(x, y), height + 120)
		x += rng.randi_range(38, 56)


## Frestas sem peca no meio da pedra viram sombra (nao pode aparecer grama).
static func _fill_holes(img: Image, info: Dictionary) -> void:
	var size := img.get_size()
	var seen := PackedByteArray()
	seen.resize(size.x * size.y)
	# O que o chao do mapa (celulas sem parede) alcanca e' grama; o resto e'
	# fresta. Partir de todas as celulas livres serve a mapas com faixas de
	# pedra no meio (o miolo pode cair em cima de uma).
	var wall := {}
	for cell in _wall_of(info):
		wall[cell] = true
	var cells := Vector2i(info["size"])
	var stack: Array[Vector2i] = []
	for cy in cells.y:
		for cx in cells.x:
			if not wall.has(Vector2i(cx, cy)):
				stack.append(Vector2i(cx * T + T / 2, cy * T + T / 2))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= size.x or p.y >= size.y or seen[p.y * size.x + p.x] == 1:
			continue
		if img.get_pixelv(p).a > 0.0:
			continue
		seen[p.y * size.x + p.x] = 1
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			stack.append(p + d)
	for y in size.y:
		for x in size.x:
			if seen[y * size.x + x] == 0 and img.get_pixel(x, y).a == 0.0:
				img.set_pixel(x, y, Palette.CLIFF_DEEP)


static func _wall_of(info: Dictionary) -> Array[Vector2i]:
	for map: StringName in MAPS:
		if MAPS[map] == info:
			return wall_cells(map)
	return []


## Boca da caverna no pe' do paredao de cima, centrada em `cx` (px): arco
## escuro com moldura de blocos de pedra e esteios de madeira dos lados.
static func _carve_cave(img: Image, cx: int) -> void:
	var foot := TOP_ROWS * T
	var half := CAVE_SIZE.x / 2.0
	var outer := half + CAVE_RIM
	for y in range(foot - CAVE_SIZE.y - CAVE_RIM - 1, foot):
		for x in range(int(cx - outer - 1), int(cx + outer + 2)):
			var dx := x + 0.5 - cx
			var h := foot - y - 0.5
			# Arco: lados retos ate' a metade, depois a curva.
			var r := _arch(dx, half, CAVE_SIZE.y)
			var r_out := _arch(dx, outer, CAVE_SIZE.y + CAVE_RIM)
			if h < r:
				var depth := minf(r - h, absf(dx) - half if absf(dx) > half else half - absf(dx))
				img.set_pixel(x, y, Palette.CLIFF_DEEP if depth < 2.0 and h > 2.0 else Palette.CLIFF_OUTLINE)
			elif h < r_out:
				# Moldura: blocos separados por juntas, luz do alto a' esquerda.
				var angle := atan2(h, dx)
				var block := int(floor(angle / (PI / 7.0)))
				var joint := fposmod(angle, PI / 7.0) < 0.09 or h - r < 1.0
				var lit := dx < 0.0 and h > CAVE_SIZE.y * 0.45
				var color := Palette.CLIFF_LIGHT if lit else Palette.CLIFF_MID if block % 2 == 0 else Palette.CLIFF_DARK
				if h >= r_out - 1.0:
					color = Palette.CLIFF_OUTLINE
				elif joint:
					color = Palette.CLIFF_DEEP
				elif lit and h >= r_out - 2.0:
					color = Palette.ROCK_WARM_LIGHT
				img.set_pixel(x, y, color)
	# Esteios: dois postes e a viga em cima, por dentro da moldura.
	var post_h := int(CAVE_SIZE.y * 0.62)
	for side in [-1, 1]:
		var px: int = cx + side * int(half - 3) - (2 if side > 0 else 0)
		_wood(img, Rect2i(px - 1, foot - post_h, 4, post_h))
	_wood(img, Rect2i(cx - int(half) + 1, foot - post_h - 4, int(half) * 2 - 2, 4))


## Altura do arco a `dx` px do centro (meia largura `half`, altura total `height`).
static func _arch(dx: float, half: float, height: float) -> float:
	var ax := absf(dx)
	if ax >= half:
		return -1.0
	var wall := height - half
	return wall + sqrt(half * half - ax * ax)


static func _wood(img: Image, rect: Rect2i) -> void:
	img.fill_rect(rect, Palette.WOOD_MID)
	img.fill_rect(Rect2i(rect.position, Vector2i(rect.size.x, 1)), Palette.WOOD_LIGHT)
	img.fill_rect(Rect2i(rect.position.x, rect.end.y - 1, rect.size.x, 1), Palette.WOOD_SHADE)
	if rect.size.y > rect.size.x:
		img.fill_rect(Rect2i(rect.position.x, rect.position.y, 1, rect.size.y), Palette.WOOD_LIGHT)
		img.fill_rect(Rect2i(rect.end.x - 1, rect.position.y, 1, rect.size.y), Palette.WOOD_DEEP)
	else:
		img.fill_rect(Rect2i(rect.position.x, rect.end.y - 1, rect.size.x, 1), Palette.WOOD_DEEP)


## O contorno preto fica so' na silhueta; entre as pedras vira sombra azulada.
static func _soften_joints(img: Image) -> void:
	var src := img.duplicate() as Image
	var size := img.get_size()
	for y in size.y:
		for x in size.x:
			if src.get_pixel(x, y) != Palette.CLIFF_OUTLINE:
				continue
			var edge := false
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var n := Vector2i(x + dx, y + dy)
					if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and src.get_pixelv(n).a == 0.0:
						edge = true
			if not edge:
				img.set_pixel(x, y, Palette.CLIFF_DEEP)


## Sombra curta na grama, logo abaixo do pe' da pedra.
static func _ground_shadow(img: Image) -> void:
	var src := img.duplicate() as Image
	var size := img.get_size()
	for y in range(1, size.y):
		for x in size.x:
			if src.get_pixel(x, y).a == 0.0 and (src.get_pixel(x, y - 1).a > 0.0 \
					or (y > 1 and x % 5 != 0 and src.get_pixel(x, y - 2).a > 0.0)):
				img.set_pixel(x, y, Palette.GRASS_DARK)
