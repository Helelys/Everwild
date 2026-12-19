extends RefCounted
## Paredes de terra altas da fazenda (borda do mapa no lugar da muralha de
## arvores, que vao poder ser cortadas). Atlas 16x16 em
## assets/environment/cliff_atlas.png + TileSet com colisao em todos os tiles
## (camada World = bit 1) em assets/environment/cliff_tileset.tres.
##
## Visao 3/4 de cima: a parede de cima mostra a face de terra inteira (3 tiles
## de altura); as laterais mostram so' a beirada inclinada; a de baixo, so' a
## borda do platô. O gramado do plato copia os tiles de grama do chao
## (tileset_atlas.png, linha 0) para emendar sem costura. Cores: rampa DIRT_*,
## WOOD_* nas rachaduras, ROCK_* nas pedras e GRASS_*/LEAF_* na grama. Nenhum
## hex novo.

const Palette := preload("res://scripts/art/palette.gd")
const T := 16
const ATLAS_PATH := "res://assets/environment/cliff_atlas.png"
const TILESET_PATH := "res://assets/environment/cliff_tileset.tres"
const GROUND_ATLAS_PATH := "res://assets/environment/tileset_atlas.png"

## Colunas do atlas (linha 0).
enum Tile { PLATEAU, FACE_TOP, FACE_MID_A, FACE_MID_B, FACE_BOT, SIDE_L, SIDE_R, BOTTOM_LIP,
	CORNER_BL, CORNER_BR, SIDE_R_END, SIDE_R_START, PLATEAU_B, FACE_MID_C }
const COUNT := 14


static func coords(tile: int) -> Vector2i:
	return Vector2i(tile, 0)


## Gera o PNG do atlas e o TileSet com colisao. Devolve o atlas.
static func build() -> Image:
	var img := Image.create(T * COUNT, T, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ground := Image.load_from_file(ProjectSettings.globalize_path(GROUND_ATLAS_PATH))
	ground.convert(Image.FORMAT_RGBA8)
	for i in COUNT:
		var tile := Image.create(T, T, false, Image.FORMAT_RGBA8)
		_draw_tile(tile, i, ground)
		img.blit_rect(tile, Rect2i(0, 0, T, T), Vector2i(i * T, 0))
	img.save_png(ProjectSettings.globalize_path(ATLAS_PATH))
	return img


## TileSet (precisa do PNG ja' importado para referenciar a textura).
static func build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = load(ATLAS_PATH)
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	var h := T * 0.5
	var square := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	for i in COUNT:
		src.create_tile(coords(i))
		var data := src.get_tile_data(coords(i), 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, square)
	ResourceSaver.save(ts, TILESET_PATH)
	return ts


# ------------------------------------------------------------------ desenho

static func _hash(x: int, y: int, s: int) -> int:
	var n: int = x * 374761393 + y * 668265263 + s * 2147483647
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func _grass(tile: Image, ground: Image, variant: int) -> void:
	tile.blit_rect(ground, Rect2i(variant * T, 0, T, T), Vector2i.ZERO)


## Face de terra em "pilares" irregulares: cada variante corta os 16 px em
## colunas de larguras diferentes (luz a esquerda, sombra a direita), com
## rachaduras horizontais soltas e pedras embutidas.
const COLUMN_CUTS := {1: [0, 5, 11], 2: [0, 6, 10], 3: [0, 4, 9, 13], 4: [0, 7, 12], 5: [0, 5, 9], 7: [0, 3, 8, 12]}


static func _earth(tile: Image, seed: int, x0: int = 0, x1: int = T, y0: int = 0, y1: int = T) -> void:
	var cuts: Array = COLUMN_CUTS.get(seed, [0, 6, 11])
	for y in range(y0, y1):
		for x in range(x0, x1):
			var start: int = 0
			var end: int = T
			var col: int = 0
			for i in cuts.size():
				if x >= int(cuts[i]):
					start = int(cuts[i])
					col = i
					end = int(cuts[i + 1]) if i + 1 < cuts.size() else T
			var cx: int = x - start
			var w: int = end - start
			var c: Color = Palette.DIRT_BASE
			if cx == 0:
				c = Palette.DIRT_SHADOW
			elif cx == 1:
				c = Palette.DIRT_LIGHT
			elif cx >= w - 2:
				c = Palette.DIRT_DARK
			if _hash(col + seed * 7, y, 11) % 13 == 0 and cx > 0:
				c = Palette.WOOD_SHADE
			elif _hash(col + seed * 7, y - 1, 11) % 13 == 0 and cx > 0 and cx < w - 2:
				c = Palette.DIRT_LIGHT
			tile.set_pixel(x, y, c)
	if (seed % 3) != 1 and y1 - y0 >= 8:
		var px: int = x0 + 2 + _hash(seed, 9, 1) % maxi(1, x1 - x0 - 7)
		var py: int = y0 + 2 + _hash(9, seed, 2) % maxi(1, y1 - y0 - 6)
		for dy in 3:
			for dx in 4:
				if (dx == 0 or dx == 3) and (dy == 0 or dy == 2):
					continue
				var rc: Color = Palette.ROCK_MID
				if dy == 0:
					rc = Palette.ROCK_LIGHT
				elif dy == 2 or dx == 3:
					rc = Palette.ROCK_DARK
				tile.set_pixel(px + dx, py + dy, rc)
		for dx in range(1, 3):
			tile.set_pixel(px + dx, py + 3, Palette.WOOD_SHADE)


## Grama do plato (mais escura que o chao: le' como terreno alto).
static func _plateau(tile: Image, ground: Image, variant: int) -> void:
	_grass(tile, ground, variant)
	for y in T:
		for x in T:
			var c: Color = tile.get_pixel(x, y)
			if c.is_equal_approx(Palette.GRASS_LIGHT):
				tile.set_pixel(x, y, Palette.GRASS_BASE)
			elif c.is_equal_approx(Palette.GRASS_BASE):
				tile.set_pixel(x, y, Palette.GRASS_DARK)
	for k in 3:
		var tx: int = 2 + _hash(variant, k, 4) % 12
		var ty: int = 3 + _hash(k, variant, 6) % 10
		tile.set_pixel(tx, ty, Palette.LEAF_MID)
		tile.set_pixel(tx, ty - 1, Palette.LEAF_LIGHT)


## Faixa lateral de terra (laterais e borda de baixo), `w` px de largura.
static func _side_band(tile: Image, w: int, right_wall: bool) -> void:
	for y in T:
		for k in w:
			var x: int = (T - w + k) if not right_wall else (w - 1 - k)
			var c: Color = Palette.DIRT_BASE
			if k == 0:
				c = Palette.LEAF_OUTLINE
			elif k == 1:
				c = Palette.DIRT_LIGHT
			elif k >= w - 3:
				c = Palette.DIRT_DARK
			if k == w - 1:
				c = Palette.DIRT_SHADOW
			if (y + (4 if right_wall else 0)) % 6 == 0 and k >= 2:
				c = Palette.WOOD_SHADE
			tile.set_pixel(x, y, c)


## Beirada de grama que sobra por cima da face (tufos pendurados).
static func _lip(tile: Image, ground: Image, height: int, seed: int) -> void:
	var top := Image.create(T, T, false, Image.FORMAT_RGBA8)
	_plateau(top, ground, 0)
	for y in height:
		for x in T:
			tile.set_pixel(x, y, top.get_pixel(x, y))
	for x in T:
		var hang: int = height + (1 if _hash(x, seed, 7) % 3 == 0 else 0)
		for y in range(height - 1, hang + 1):
			if y < T:
				tile.set_pixel(x, y, Palette.LEAF_MID if y < hang else Palette.LEAF_OUTLINE)
		if hang + 1 < T:
			tile.set_pixel(x, hang + 1, Palette.WOOD_SHADE)


static func _draw_tile(tile: Image, i: int, ground: Image) -> void:
	match i:
		Tile.PLATEAU:
			_plateau(tile, ground, 0)
		Tile.PLATEAU_B:
			_plateau(tile, ground, 2)
		Tile.FACE_TOP:
			_earth(tile, 1)
			_lip(tile, ground, 5, 1)
		Tile.FACE_MID_A:
			_earth(tile, 2)
		Tile.FACE_MID_B:
			_earth(tile, 4)
		Tile.FACE_MID_C:
			_earth(tile, 7)
		Tile.FACE_BOT:
			_grass(tile, ground, 1)
			_earth(tile, 3, 0, T, 0, 11)
			# pe' da parede: pedregulho e sombra sobre a grama
			for x in T:
				var top: int = 11 + (_hash(x, 4, 1) % 2)
				for y in range(10, top):
					tile.set_pixel(x, y, Palette.DIRT_SHADOW)
				for y in range(top, mini(top + 2, T)):
					tile.set_pixel(x, y, Palette.GRASS_DARK)
				tile.set_pixel(x, 10, Palette.WOOD_SHADE)
		Tile.SIDE_L, Tile.SIDE_R, Tile.SIDE_R_END, Tile.SIDE_R_START:
			_plateau(tile, ground, 3)
			var right_wall: bool = i != Tile.SIDE_L
			_side_band(tile, 13, right_wall)
			if i == Tile.SIDE_R_END:
				# parede da direita termina sobre a passagem: mostra a face
				_earth(tile, 5, 0, T, 6, T)
				for x in T:
					tile.set_pixel(x, 5, Palette.LEAF_OUTLINE)
					tile.set_pixel(x, T - 1, Palette.WOOD_SHADE)
			elif i == Tile.SIDE_R_START:
				for x in T:
					tile.set_pixel(x, 0, Palette.LEAF_OUTLINE)
		Tile.BOTTOM_LIP, Tile.CORNER_BL, Tile.CORNER_BR:
			_plateau(tile, ground, 1)
			var rows: Array[Color] = [Palette.LEAF_OUTLINE, Palette.DIRT_LIGHT, Palette.DIRT_LIGHT, Palette.DIRT_BASE,
				Palette.DIRT_BASE, Palette.DIRT_BASE, Palette.DIRT_DARK, Palette.DIRT_DARK, Palette.DIRT_SHADOW]
			for x in T:
				for y in rows.size():
					var c: Color = rows[y]
					if y >= 2 and (x + y) % 7 == 0:
						c = Palette.WOOD_SHADE
					tile.set_pixel(x, y, c)
			if i != Tile.BOTTOM_LIP:
				var right: bool = i == Tile.CORNER_BR
				var band := Image.create(T, T, false, Image.FORMAT_RGBA8)
				band.fill(Color(0, 0, 0, 0))
				_side_band(band, 13, right)
				for y in T:
					for x in T:
						if band.get_pixel(x, y).a > 0.5:
							tile.set_pixel(x, y, band.get_pixel(x, y))
