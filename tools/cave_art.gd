extends RefCounted
## Arte da caverna (2026-12-21).
##
## Paredes: convertidas da imagem de referencia do usuario
## (art_src/pxl/ref/cave/cave_walls_ref.webp, 17 pecas de rocha escura em 4
## linhas: 1 e 4 = paredoes, 2 = paredoes com arco, 3 = pilares). Cada peca vira
## assets/environment/cave/walls/wall_<linha>_<coluna>.png nos tons de pedra da
## paleta. O gerador dos andares (scripts/cave/cave_layout.gd) empilha estas
## pecas em volta do chao aberto.
##
## Tambem desenha, so' com tokens da paleta:
## - tiles.png: 4 chaos escuros (pedrisco, rachaduras) + 1 rocha macica (preta);
## - stairs_up.png: arco com degraus subindo (quadro 1 aberto, 2 com portao
##   trancado);
## - stairs_down.png: buraco com degraus descendo (a escada de chegada);
## - key.png: a chave que abre o portao.
## E o TileSet tiles.tres: o chao sem colisao e a rocha macica com colisao.

const Palette := preload("res://scripts/art/palette.gd")
const RockArt := preload("res://tools/rock_art.gd")

const T := 16
const REF_PATH := "res://art_src/pxl/ref/cave/cave_walls_ref.webp"
const OUT_DIR := "res://assets/environment/cave/"
const WALL_DIR := "res://assets/environment/cave/walls/"
const ROW_COUNTS: Array[int] = [4, 4, 5, 4]
## Pixels da referencia por pixel do jogo.
const SCALE := 4.2
const WALL_TOKENS := ["CLIFF_OUTLINE", "ROCK_OUTLINE", "ROCK_SLATE_DEEP", "CLIFF_MID", "ROCK_DARK", "CLIFF_LIGHT"]
## Arco usado na saida (abertura no meio).
const ARCH_PIECE := "2_3"
const TILES_PATH := OUT_DIR + "tiles.png"
const TILESET_PATH := OUT_DIR + "tiles.tres"
const STAIRS_UP_PATH := OUT_DIR + "stairs_up.png"
const STAIRS_DOWN_PATH := OUT_DIR + "stairs_down.png"
const KEY_PATH := OUT_DIR + "key.png"
## Coluna do atlas com a rocha macica (as anteriores sao chao).
const SOLID_COL := 4
const FLOOR_VARIANTS := 4
const DOWN_SIZE := Vector2i(32, 26)


static func wall_path(key: String) -> String:
	return "%swall_%s.png" % [WALL_DIR, key]


## Grava todas as imagens. Devolve os nomes das pecas de parede.
static func build_all() -> Array[String]:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(WALL_DIR))
	var names: Array[String] = []
	var pieces := wall_pieces()
	for key: String in pieces:
		(pieces[key] as Image).save_png(ProjectSettings.globalize_path(wall_path(key)))
		names.append(key)
	tiles().save_png(ProjectSettings.globalize_path(TILES_PATH))
	stairs_up(pieces[ARCH_PIECE]).save_png(ProjectSettings.globalize_path(STAIRS_UP_PATH))
	stairs_down().save_png(ProjectSettings.globalize_path(STAIRS_DOWN_PATH))
	key().save_png(ProjectSettings.globalize_path(KEY_PATH))
	return names


## TileSet do chao e da rocha (precisa de tiles.png ja' importado).
static func build_tileset() -> int:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = load(TILES_PATH)
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	for col in SOLID_COL + 1:
		src.create_tile(Vector2i(col, 0))
	var h := T * 0.5
	var data := src.get_tile_data(Vector2i(SOLID_COL, 0), 0)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0,
		PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))
	return ResourceSaver.save(ts, TILESET_PATH)


## {"linha_coluna": Image} com as pecas de parede no tamanho e nas cores do jogo.
static func wall_pieces() -> Dictionary:
	var colors: Array[Color] = []
	for token: String in WALL_TOKENS:
		colors.append(Palette.tokens()[token])
	var out := {}
	for piece: Dictionary in RockArt.crop(REF_PATH, ROW_COUNTS):
		var image := RockArt.convert_rock(piece["image"], colors, SCALE)
		out["%d_%d" % [piece["row"], piece["col"]]] = image.get_region(image.get_used_rect())
	return out


# ------------------------------------------------------------------- chao

## Atlas 5x1: 4 chaos e a rocha macica.
static func tiles() -> Image:
	var img := Image.create_empty(T * (SOLID_COL + 1), T, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4091
	for v in FLOOR_VARIANTS:
		var ox := v * T
		img.fill_rect(Rect2i(ox, 0, T, T), Palette.ROCK_OUTLINE)
		# Pedrisco esparso (o chao e' de cascalho), com o lado de cima claro.
		for i in 3 + v:
			var p := Vector2i(rng.randi_range(1, T - 3), rng.randi_range(1, T - 3))
			img.set_pixel(ox + p.x, p.y, Palette.ROCK_SLATE_DEEP)
			img.set_pixel(ox + p.x + 1, p.y, Palette.ROCK_SLATE_DEEP)
			img.set_pixel(ox + p.x, p.y + 1, Palette.CLIFF_DEEP)
			img.set_pixel(ox + p.x + 1, p.y + 1, Palette.CLIFF_DEEP)
		if v == 1 or v == 3:
			# Rachadura fina de um canto.
			var x := rng.randi_range(3, T - 6)
			for y in range(rng.randi_range(0, 4), T - rng.randi_range(2, 6)):
				img.set_pixel(ox + clampi(x, 0, T - 1), y, Palette.CLIFF_DEEP)
				if rng.randf() < 0.35:
					x += 1 if rng.randf() < 0.5 else -1
		if v == 2:
			# Uma pedrinha solta.
			var p := Vector2i(rng.randi_range(4, T - 8), rng.randi_range(4, T - 7))
			img.fill_rect(Rect2i(ox + p.x, p.y, 4, 3), Palette.ROCK_SLATE_DEEP)
			img.fill_rect(Rect2i(ox + p.x, p.y, 3, 1), Palette.CLIFF_MID)
			img.fill_rect(Rect2i(ox + p.x, p.y + 3, 4, 1), Palette.CLIFF_DEEP)
	img.fill_rect(Rect2i(SOLID_COL * T, 0, T, T), Palette.CLIFF_OUTLINE)
	return img


# ---------------------------------------------------------------- escadas

## Arco da saida com degraus subindo na abertura. Dois quadros lado a lado: o
## aberto e o trancado (barras de madeira e cadeado).
static func stairs_up(arch: Image) -> Image:
	var size := arch.get_size()
	var opening := _opening(arch)
	var frame := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	frame.fill(Color(0, 0, 0, 0))
	# Fundo escuro e degraus atras do arco (sobem para dentro da rocha).
	var rect: Rect2i = opening["rect"]
	for p: Vector2i in opening["cells"]:
		frame.set_pixelv(p, Palette.CLIFF_OUTLINE)
	var step_h := 3
	var steps := int(rect.size.y / step_h)
	for i in steps:
		var y := rect.end.y - (i + 1) * step_h
		var inset := 2 + i * 5
		var tops: Array = [Palette.CLIFF_LIGHT, Palette.ROCK_DARK, Palette.CLIFF_MID, Palette.ROCK_SLATE_DEEP,
			Palette.ROCK_OUTLINE]
		var face: Color = tops[mini(i, tops.size() - 1)]
		for x in range(rect.position.x + inset, rect.end.x - inset):
			for dy in step_h:
				var p := Vector2i(x, y + dy)
				if not opening["set"].has(p):
					continue
				frame.set_pixelv(p, face if dy == 0 else (Palette.CLIFF_DEEP if dy == step_h - 1 else Palette.ROCK_OUTLINE))
	frame.blend_rect(arch, Rect2i(Vector2i.ZERO, size), Vector2i.ZERO)
	var locked := frame.duplicate() as Image
	_gate(locked, rect, opening["set"])
	var out := Image.create_empty(size.x * 2, size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(frame, Rect2i(Vector2i.ZERO, size), Vector2i.ZERO)
	out.blit_rect(locked, Rect2i(Vector2i.ZERO, size), Vector2i(size.x, 0))
	return out


## Pixels transparentes do arco ligados a' borda de baixo e cercados pela pedra
## dos dois lados: {"cells", "set", "rect"}.
static func _opening(arch: Image) -> Dictionary:
	var size := arch.get_size()
	var solid := func(x: int, y: int) -> bool: return arch.get_pixel(x, y).a > 0.0
	var set := {}
	var cells: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			if solid.call(x, y):
				continue
			var left := false
			var right := false
			for lx in range(0, x):
				if solid.call(lx, y):
					left = true
					break
			for rx in range(x + 1, size.x):
				if solid.call(rx, y):
					right = true
					break
			var up := false
			for uy in range(0, y):
				if solid.call(x, uy):
					up = true
					break
			if left and right and up:
				set[Vector2i(x, y)] = true
				cells.append(Vector2i(x, y))
	var rect := Rect2i(cells[0], Vector2i.ONE)
	for p in cells:
		rect = rect.merge(Rect2i(p, Vector2i.ONE))
	return {"cells": cells, "set": set, "rect": rect}


static func _gate(img: Image, rect: Rect2i, inside: Dictionary) -> void:
	var x := rect.position.x + 3
	while x < rect.end.x - 2:
		for y in range(rect.position.y, rect.end.y):
			for dx in 2:
				var p := Vector2i(x + dx, y)
				if inside.has(p):
					img.set_pixelv(p, Palette.WOOD_LIGHT if dx == 0 else Palette.WOOD_SHADE)
		x += 6
	for by: int in [rect.position.y + 5, rect.end.y - 6]:
		for px in range(rect.position.x, rect.end.x):
			var p := Vector2i(px, by)
			if inside.has(p):
				img.set_pixelv(p, Palette.WOOD_MID)
				img.set_pixelv(p + Vector2i(0, 1), Palette.WOOD_DEEP)
	# Cadeado no meio.
	var c := Vector2i(rect.get_center().x - 3, rect.get_center().y - 2)
	img.fill_rect(Rect2i(c.x + 1, c.y - 3, 4, 1), Palette.GOLD_SHADE)
	img.fill_rect(Rect2i(c.x + 1, c.y - 3, 1, 3), Palette.GOLD_SHADE)
	img.fill_rect(Rect2i(c.x + 4, c.y - 3, 1, 3), Palette.GOLD_SHADE)
	img.fill_rect(Rect2i(c.x - 1, c.y - 1, 8, 7), Palette.INK_DARK)
	img.fill_rect(Rect2i(c.x, c.y, 6, 5), Palette.GOLD)
	img.fill_rect(Rect2i(c.x, c.y, 6, 1), Palette.GOLD_LIGHT)
	img.fill_rect(Rect2i(c.x, c.y + 4, 6, 1), Palette.GOLD_SHADE)
	img.fill_rect(Rect2i(c.x + 2, c.y + 2, 2, 2), Palette.INK_DARK)


## Buraco no chao com degraus descendo (a escada por onde se chega).
static func stairs_down() -> Image:
	var s := DOWN_SIZE
	var img := Image.create_empty(s.x, s.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Borda de pedra.
	img.fill_rect(Rect2i(1, 0, s.x - 2, s.y), Palette.CLIFF_OUTLINE)
	img.fill_rect(Rect2i(0, 1, s.x, s.y - 2), Palette.CLIFF_OUTLINE)
	img.fill_rect(Rect2i(2, 1, s.x - 4, s.y - 3), Palette.CLIFF_MID)
	img.fill_rect(Rect2i(2, 1, s.x - 4, 1), Palette.CLIFF_LIGHT)
	img.fill_rect(Rect2i(2, s.y - 3, s.x - 4, 1), Palette.ROCK_SLATE_DEEP)
	# Degraus: o de cima claro, cada um mais escuro e mais estreito.
	var faces: Array = [Palette.ROCK_DARK, Palette.CLIFF_MID, Palette.ROCK_SLATE_DEEP, Palette.ROCK_OUTLINE]
	var y := 4
	for i in faces.size():
		var inset := 4 + i * 2
		img.fill_rect(Rect2i(inset, y, s.x - inset * 2, 4), Palette.CLIFF_DEEP)
		img.fill_rect(Rect2i(inset, y, s.x - inset * 2, 1), faces[i])
		img.fill_rect(Rect2i(inset, y + 1, s.x - inset * 2, 2), Palette.ROCK_OUTLINE if i < 2 else Palette.CLIFF_DEEP)
		y += 4
	img.fill_rect(Rect2i(12, y, s.x - 24, s.y - 3 - y), Palette.CLIFF_OUTLINE)
	return img


## Chave dourada (10x14), com contorno.
static func key() -> Image:
	var rows := [
		"..kkkkkk..",
		".kggllggk.",
		"kgk....kgk",
		"kgk....kgk",
		".kggggggk.",
		"..kkggkk..",
		"....kgk...",
		"....kgk...",
		"....kggk..",
		"....kgkk..",
		"....kggk..",
		"....kgkk..",
		"....kggk..",
		".....kk...",
	]
	var colors := {"k": Palette.INK_DARK, "g": Palette.GOLD, "l": Palette.GOLD_LIGHT}
	var img := Image.create_empty(10, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			var ch := line[x]
			if colors.has(ch):
				img.set_pixel(x, y, colors[ch])
	return img
