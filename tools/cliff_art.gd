extends RefCounted
## Paredes de terra altas da fazenda (borda do mapa no lugar da muralha de
## arvores, que vao poder ser cortadas). Atlas 16x16 em
## assets/environment/cliff_atlas.png + TileSet com colisao em todos os tiles
## (camada World = bit 1) em assets/environment/cliff_tileset.tres.
##
## V2 (2026-12-20): paredao de rocha em camadas, no estilo dos RPGs de GBA.
## O topo e' rocha com "telhas" em V (padrao de 8 px que emenda nos 4 lados);
## a beirada tem um contorno escuro grosso e irregular; a face de cima mostra
## estrias verticais (luz a esquerda, sombra a direita) quebradas em alturas
## diferentes, escurecendo para baixo, com pedregulho e sombra no pe'. As
## laterais mostram a encosta vista de lado (faixas horizontais) e a de baixo
## so' a borda do plato. A grama do pe' copia os tiles do chao
## (tileset_atlas.png, linha 0). Cores: rampa DIRT_*, WOOD_SHADE/WOOD_DEEP no
## contorno e nas rachaduras, ROCK_* no pedregulho, GRASS_* na grama. Nenhum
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

const OUTLINE := Palette.WOOD_DEEP
const CRACK := Palette.WOOD_SHADE
## Rampa da rocha, do mais claro ao mais escuro.
const RAMP: Array[Color] = [Palette.DIRT_LIGHT, Palette.DIRT_BASE, Palette.DIRT_DARK, Palette.DIRT_SHADOW,
	Palette.WOOD_MID, Palette.WOOD_SHADE, Palette.WOOD_DEEP]
## Centros dos dois "^" de cada tile de 16x16 (o segundo deslocado meio tile
## nos dois eixos): o padrao emenda nos quatro lados.
const CHEVRONS: Array[Vector2i] = [Vector2i(8, 1), Vector2i(0, 9)]
## Meia largura de cada "^" e grossura do traco claro.
const CHEVRON_HALF := 5
const CHEVRON_STROKE := 4


static func _hash(x: int, y: int, s: int) -> int:
	var n: int = x * 374761393 + y * 668265263 + s * 2147483647
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func _grass(tile: Image, ground: Image, variant: int) -> void:
	tile.blit_rect(ground, Rect2i(variant * T, 0, T, T), Vector2i.ZERO)


## Tom da rampa deslocado (`shift` > 0 escurece), preso nas pontas.
static func _tone(index: int, shift: int) -> Color:
	return RAMP[clampi(index + shift, 0, RAMP.size() - 1)]


## Indice da rampa no ponto (x, y) do padrao de "^": traco claro (braco
## esquerdo mais claro que o direito), sulco escuro embaixo e fundo no meio.
## `rotated` gira o padrao 90 graus (encostas laterais).
static func _chevron_index(x: int, y: int, rotated: bool = false) -> int:
	var px: int = y if rotated else x
	var py: int = x if rotated else y
	for c: Vector2i in CHEVRONS:
		var dx: int = posmod(px - c.x + 8, 16) - 8
		if absi(dx) > CHEVRON_HALF:
			continue
		var rel: int = posmod(py - c.y, 16) - absi(dx)
		if rel >= 0 and rel < CHEVRON_STROKE:
			if rel == 0 or dx < 0:
				return 0
			return 1
		if rel == CHEVRON_STROKE:
			return 3
	return 2


## Topo de rocha: "^" claros sobre fundo mais escuro.
static func _rock_top(tile: Image, _variant: int, y0: int = 0, y1: int = T) -> void:
	for y in range(y0, y1):
		for x in T:
			tile.set_pixel(x, y, _tone(_chevron_index(x, y), 0))


## Face de rocha em [y0, y1): o mesmo padrao de "^", na sombra (`shift` tons
## mais escuro; a face de baixo e' a mais escura).
static func _face(tile: Image, _seed: int, y0: int, y1: int, shift: int) -> void:
	for y in range(y0, y1):
		for x in T:
			tile.set_pixel(x, y, _tone(_chevron_index(x, y), shift))


## Contorno grosso e irregular da beirada (linhas y0..y0+1 ou y0..y0+2).
static func _rim(tile: Image, y0: int, seed: int) -> int:
	var deepest: int = y0
	for x in T:
		var bottom: int = y0 + 1 + (1 if _hash(x / 3, seed, 7) % 3 == 0 else 0)
		for y in range(y0, bottom + 1):
			tile.set_pixel(x, y, OUTLINE)
		deepest = maxi(deepest, bottom)
	return deepest


## Encosta lateral vista de lado: faixa de `w` px na borda de dentro do tile
## com o padrao de "^" girado (aponta para dentro da fazenda), contorno no
## alto da encosta e no pe'. `right_wall`: parede da direita (encosta a
## esquerda do tile, pega mais luz); senao a da esquerda (mais na sombra).
static func _side_band(tile: Image, w: int, right_wall: bool, y0: int = 0, y1: int = T) -> void:
	var shift: int = 1 if right_wall else 2
	for y in range(y0, y1):
		for k in w:
			# k = 0 no pe' da encosta (encostado na grama), w-1 no alto.
			var x: int = k if right_wall else (T - 1 - k)
			var c: Color
			if k == w - 1 or k == 0:
				c = OUTLINE
			else:
				# rocha empilhada: um degrau claro a cada 8 linhas, com sombra
				# embaixo; os degraus encurtam perto do pe' da encosta.
				var row: int = posmod(y + (3 if right_wall else 0) - k / 3, 8)
				var idx: int = [0, 1, 1, 1, 1, 2, 3, 2][row]
				if k == w - 2:
					idx = 0
				elif k <= 2 and idx == 0:
					idx = 1
				c = _tone(idx, shift)
			tile.set_pixel(x, y, c)


## Pe' da parede: contorno com "calombos" de rocha e sombra na grama.
static func _foot(tile: Image, ground: Image, y0: int) -> void:
	var grass := Image.create(T, T, false, Image.FORMAT_RGBA8)
	_grass(grass, ground, 1)
	for x in T:
		var bulge: int = 1 if (x >= 2 and x <= 6) or (x >= 10 and x <= 12) else 0
		var top: int = y0 + bulge
		for y in range(y0, T):
			var c: Color = grass.get_pixel(x, y)
			if y < top:
				c = _tone(3, 0)
			elif y == top:
				c = OUTLINE
			elif y <= top + 2 - (1 if x % 5 == 0 else 0):
				c = Palette.GRASS_DARK
			tile.set_pixel(x, y, c)


static func _draw_tile(tile: Image, i: int, ground: Image) -> void:
	match i:
		Tile.PLATEAU:
			_rock_top(tile, 0)
		Tile.PLATEAU_B:
			_rock_top(tile, 1)
		Tile.FACE_TOP:
			_rock_top(tile, 0, 0, 4)
			for x in T:
				# quina do plato pegando luz, logo antes do contorno
				tile.set_pixel(x, 4, Palette.DIRT_LIGHT)
			_face(tile, 1, 5, T, 2)
			_rim(tile, 5, 1)
		Tile.FACE_MID_A, Tile.FACE_MID_B, Tile.FACE_MID_C:
			_face(tile, 2, 0, T, 2)
		Tile.FACE_BOT:
			_face(tile, 3, 0, 8, 2)
			_face(tile, 3, 8, 11, 3)
			_foot(tile, ground, 11)
		Tile.SIDE_L, Tile.SIDE_R, Tile.SIDE_R_END, Tile.SIDE_R_START:
			_rock_top(tile, 0)
			var right_wall: bool = i != Tile.SIDE_L
			_side_band(tile, 11, right_wall)
			if i == Tile.SIDE_R_END:
				# a parede da direita termina sobre a passagem: mostra a face
				_face(tile, 5, 4, 13, 2)
				_rim(tile, 4, 5)
				for x in T:
					for y in range(13, T):
						tile.set_pixel(x, y, OUTLINE if y == 13 else _tone(3, 0))
			elif i == Tile.SIDE_R_START:
				for x in T:
					tile.set_pixel(x, 0, OUTLINE)
					tile.set_pixel(x, 1, Palette.DIRT_LIGHT)
		Tile.BOTTOM_LIP, Tile.CORNER_BL, Tile.CORNER_BR:
			_rock_top(tile, 1)
			if i != Tile.BOTTOM_LIP:
				_side_band(tile, 11, i == Tile.CORNER_BR, 0, 2)
			for x in T:
				tile.set_pixel(x, 0, OUTLINE)
				tile.set_pixel(x, 1, OUTLINE if _hash(x / 3, 2, 8) % 3 == 0 else Palette.DIRT_LIGHT)
