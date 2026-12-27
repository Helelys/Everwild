extends RefCounted
## Grama V3 (2026-12-20): a grama deixa de ser tile opaco. O chao da regiao
## vira terra (camada Ground) e a grama e' um PNG transparente do tamanho do
## mapa, pintado pixel a pixel por cima (no "GrassOverlay", logo acima do
## Ground). Assim nao ha' blocos nem repeticao de tile: a borda com a terra e'
## irregular, com uma "lapela" escura na frente, sombra na terra e folhas que
## escapam para fora; dentro, marquinhas de folha em tufos claros e escuros e
## umas poucas clareiras de terra.
##
## Usado por tools/generate_grass_overlay.gd (aplica nas cenas existentes), por
## tools/farm_layout_v2.gd e por tools/generate_town.gd (para que refazer o mapa
## mantenha a grama nova). Cores so' da paleta (Palette).

const Palette := preload("res://scripts/art/palette.gd")
const T := 16
const NODE_NAME := "GrassOverlay"
const FARM_PNG := "res://assets/environment/grass/farm_grass.png"
const TOWN_PNG := "res://assets/environment/grass/town_grass.png"
## Colunas dos tiles de terra lisa no atlas do chao (linha 0).
const DIRT_COLUMN := 4
const DIRT_VARIANTS := 4
## Quanto o ruido mexe na borda (0 = borda reta pelo meio do tile).
const EDGE_NOISE := 0.95
## Chance de uma folha escapar pela borda de cima, por pixel da borda.
const FRINGE_CHANCE := 0.42
## Densidade das marquinhas de folha dentro da grama.
const MARK_CHANCE := 0.075


static func _hash(x: int, y: int, s: int) -> int:
	var n: int = x * 374761393 + y * 668265263 + s * 1442695041
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func _rand(x: int, y: int, s: int) -> float:
	return float(_hash(x, y, s) % 10000) / 10000.0


## Ruido de valor (0..1) com grade de `scale` px e interpolacao suave.
static func _noise(px: float, py: float, scale: float, s: int) -> float:
	var u: float = px / scale
	var v: float = py / scale
	var x0: int = floori(u)
	var y0: int = floori(v)
	var fu: float = u - x0
	var fv: float = v - y0
	fu = fu * fu * (3.0 - 2.0 * fu)
	fv = fv * fv * (3.0 - 2.0 * fv)
	var a: float = lerpf(_rand(x0, y0, s), _rand(x0 + 1, y0, s), fu)
	var b: float = lerpf(_rand(x0, y0 + 1, s), _rand(x0 + 1, y0 + 1, s), fu)
	return lerpf(a, b, fv)


## Clareira de terra no meio da grama (0 = nada, 1 = terra), rara e grande.
static func _bare(px: float, py: float, s: int) -> float:
	var n: float = _noise(px, py, 60.0, s + 7) * 0.72 + _noise(px, py, 17.0, s + 9) * 0.28
	return clampf((n - 0.7) * 6.0, 0.0, 1.0)


## Mascara da grama por pixel. `dirt` = {Vector2i: true} das celulas de terra
## (trilhas); fora do mapa conta como grama.
static func mask(size_cells: Vector2i, dirt: Dictionary, s: int) -> PackedByteArray:
	var w: int = size_cells.x * T
	var h: int = size_cells.y * T
	var out := PackedByteArray()
	out.resize(w * h)
	for py in h:
		var v: float = (py + 0.5) / T - 0.5
		var cy: int = floori(v)
		var fv: float = v - cy
		fv = fv * fv * (3.0 - 2.0 * fv)
		for px in w:
			var u: float = (px + 0.5) / T - 0.5
			var cx: int = floori(u)
			var fu: float = u - cx
			fu = fu * fu * (3.0 - 2.0 * fu)
			var a: float = lerpf(_cell(dirt, cx, cy), _cell(dirt, cx + 1, cy), fu)
			var b: float = lerpf(_cell(dirt, cx, cy + 1), _cell(dirt, cx + 1, cy + 1), fu)
			var g: float = lerpf(a, b, fv)
			var n: float = _noise(px, py, 13.0, s) * 0.6 + _noise(px, py, 6.0, s + 1) * 0.3 \
				+ _noise(px, py, 3.0, s + 2) * 0.1
			var f: float = g + EDGE_NOISE * (n - 0.5) - _bare(px, py, s)
			out[py * w + px] = 1 if f > 0.5 else 0
	return out


static func _cell(dirt: Dictionary, x: int, y: int) -> float:
	return 0.0 if dirt.has(Vector2i(x, y)) else 1.0


## O PNG da grama: transparente onde e' terra.
## `zones`: [{"cells": {Vector2i: true}, "pal": {...}}] pinta manchas de outra
## cor (musgo, folhas secas) dentro da grama, com o mesmo contorno irregular.
static func build_image(size_cells: Vector2i, dirt: Dictionary, s: int, pal: Dictionary = {},
		zones: Array = []) -> Image:
	if pal.is_empty():
		pal = farm_palette()
	var w: int = size_cells.x * T
	var h: int = size_cells.y * T
	var m := mask(size_cells, dirt, s)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var grass := func(x: int, y: int) -> bool:
		if x < 0 or y < 0 or x >= w or y >= h:
			return true
		return m[y * w + x] == 1
	var zone_masks: Array = []
	for i in zones.size():
		zone_masks.append(mask(size_cells, not_grass(size_cells, zones[i].cells), s + 100 + i * 7))
	var pal_at := func(x: int, y: int) -> Dictionary:
		for i in zone_masks.size():
			if (zone_masks[i] as PackedByteArray)[y * w + x] == 1:
				return zones[i].pal
		return pal

	# 1) Corpo da grama, borda e sombra na terra.
	for y in h:
		for x in w:
			if grass.call(x, y):
				var p: Dictionary = pal_at.call(x, y)
				var c: Color = p.base
				if not grass.call(x, y + 1):
					c = p.lip          # frente da lapela
				elif not grass.call(x, y + 2) or not grass.call(x, y + 3):
					c = p.dark               # lapela: a grama tem espessura
				elif not grass.call(x, y - 1):
					c = p.light              # beirada de cima pega luz
				elif not grass.call(x - 1, y) or not grass.call(x + 1, y):
					c = p.dark
				img.set_pixel(x, y, c)
			elif grass.call(x, y - 1):
				# pontas da frente da lapela caindo sobre a terra, ou a sombra dela
				var hang: bool = _rand(x, y, s + 43) < 0.3
				img.set_pixel(x, y, pal.lip if hang else pal.shadow)
				if y + 1 < h and not grass.call(x, y + 1):
					img.set_pixel(x, y + 1, pal.shadow if hang else Color(0, 0, 0, 0))

	# 2) Marquinhas de folha (pares em "v"), claras ou escuras conforme o tufo.
	for y in range(3, h - 3):
		for x in range(1, w - 2):
			var tone: float = _noise(x, y, 26.0, s + 3)
			var chance: float = MARK_CHANCE * (2.4 if tone < 0.3 else 1.0)
			if _rand(x, y, s + 11) >= chance:
				continue
			if not _interior(grass, x, y):
				continue
			var p: Dictionary = pal_at.call(x, y)
			var dark: bool = tone < 0.42 if _rand(x, y, s + 13) < 0.8 else tone >= 0.42
			var tip: Color = p.dark if dark else p.light
			var top: Color = tip
			if not dark and _rand(x, y, s + 17) < 0.18:
				top = p.highlight
			if tone < 0.3 and dark:
				tip = p.dark
				top = p.lip if _rand(x, y, s + 47) < 0.5 else p.dark
			img.set_pixel(x, y, tip)
			img.set_pixel(x - 1, y - 1, top)
			if _rand(x, y, s + 19) < 0.6:
				img.set_pixel(x + 1, y - 1, tip)
				if _rand(x, y, s + 23) < 0.4:
					img.set_pixel(x + 1, y - 2, top)

	# 3) Folhas que escapam pela borda de cima e pelos lados, sobre a terra.
	for y in range(1, h):
		for x in w:
			if not grass.call(x, y):
				continue
			var up_dirt: bool = not grass.call(x, y - 1)
			var left_dirt: bool = not grass.call(x - 1, y)
			var right_dirt: bool = not grass.call(x + 1, y)
			if not (up_dirt or left_dirt or right_dirt):
				continue
			if _rand(x, y, s + 29) >= FRINGE_CHANCE:
				continue
			var lean: int = 0
			if left_dirt and not right_dirt:
				lean = -1
			elif right_dirt and not left_dirt:
				lean = 1
			else:
				lean = (_hash(x, y, s + 31) % 3) - 1
			var height: int = 1 + _hash(x, y, s + 37) % 3
			_blade(img, grass, x, y - 1, height, lean, pal)
	return img


## Cores da grama da fazenda e da cidade.
static func farm_palette() -> Dictionary:
	return {"base": Palette.GRASS_BASE, "light": Palette.GRASS_LIGHT, "dark": Palette.GRASS_DARK,
		"lip": Palette.TALL_GRASS_DARK, "shadow": Palette.DIRT_SHADOW, "highlight": Palette.LEAF_HIGHLIGHT}


## Cores da grama rasteira da floresta (mais fechada e azulada).
static func forest_palette() -> Dictionary:
	return {"base": Palette.FOREST_GRASS_BASE, "light": Palette.FOREST_GRASS_LIGHT,
		"dark": Palette.FOREST_GRASS_DARK, "lip": Palette.FOREST_BLADE_DARK,
		"shadow": Palette.FOREST_LEAF_DEEP, "highlight": Palette.FOREST_BLADE_HIGHLIGHT}


static func _interior(grass: Callable, x: int, y: int) -> bool:
	for dy in range(-3, 5):
		for dx in range(-2, 3):
			if not grass.call(x + dx, y + dy):
				return false
	return true


## Folha de 1 px saindo de (x, y) para cima; so' pinta onde e' terra.
static func _blade(img: Image, grass: Callable, x: int, y: int, height: int, lean: int, pal: Dictionary) -> void:
	var ramp: Array = [pal.dark, pal.base, pal.light]
	for j in height:
		var t: float = float(j + 1) / float(height)
		var px: int = x + int(round(float(lean) * t * t))
		var py: int = y - j
		if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
			return
		if grass.call(px, py):
			continue
		var c: Color = ramp[mini(j + 3 - height, 2)]
		img.set_pixel(px, py, c)
		# sombrinha de 1 px na terra, abaixo-direita da ponta
		if j == height - 1 and px + 1 < img.get_width() and not grass.call(px + 1, py + 1) \
				and img.get_pixel(px + 1, py + 1).a == 0.0:
			img.set_pixel(px + 1, py + 1, pal.shadow)


## Fração de grama numa celula (0..1), para tirar flores de cima da terra.
static func cell_coverage(m: PackedByteArray, size_cells: Vector2i, cell: Vector2i) -> float:
	var w: int = size_cells.x * T
	var count := 0
	for y in T:
		for x in T:
			count += m[(cell.y * T + y) * w + cell.x * T + x]
	return float(count) / float(T * T)


## Aplica numa cena de regiao: chao todo de terra lisa, o Sprite2D da grama
## logo acima do Ground e tira a decoracao que ficou em cima da terra.
static func apply(root: Node2D, size_cells: Vector2i, dirt: Dictionary, s: int, png_path: String) -> void:
	var ground := root.get_node("Ground") as TileMapLayer
	for y in size_cells.y:
		for x in size_cells.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(DIRT_COLUMN + _hash(x, y, s + 41) % DIRT_VARIANTS, 0))
	var sprite := root.get_node_or_null(NODE_NAME) as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = NODE_NAME
		root.add_child(sprite)
		sprite.owner = root
	root.move_child(sprite, ground.get_index() + 1)
	sprite.centered = false
	sprite.position = Vector2.ZERO
	# Regiao ja' em pixel fino (escala 0,5): o desenho novo vem de art_src/scenery.
	if sprite.scale == Vector2.ONE:
		sprite.texture = load(png_path)
	var decor := root.get_node_or_null("Decor") as TileMapLayer
	if decor != null:
		var m := mask(size_cells, dirt, s)
		for cell: Vector2i in decor.get_used_cells():
			if cell.x < size_cells.x and cell.y < size_cells.y and cell_coverage(m, size_cells, cell) < 0.85:
				decor.erase_cell(cell)


## Celulas de terra a partir de retangulos de trilha.
static func dirt_from_rects(rects: Array) -> Dictionary:
	var dirt := {}
	for r: Rect2i in rects:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				dirt[Vector2i(x, y)] = true
	return dirt


# ------------------------------------------------------------ floresta

const FOREST_PNG := "res://assets/environment/grass/forest_grass.png"
const TALL_PNG := "res://assets/environment/grass/forest_tall_grass.png"
const TALL_NODE_NAME := "TallGrass"
## Terra lisa no atlas da floresta (linha 0, colunas 8..11).
const FOREST_DIRT_COLUMN := 8
## Meta no GrassOverlay com as celulas de grama (o chao vira terra, entao a
## informacao precisa ficar guardada para refazer o PNG).
const GRASS_CELLS_META := &"grass_cells"


## Celulas do chao da floresta por tipo, pelo atlas (linha 0: 0..3 grama,
## 4..5 musgo, 6..7 folhas secas; o resto e' trilha). Se o GrassOverlay ja'
## existe, usa as celulas guardadas nele (o chao ja' virou terra).
static func forest_cells(root: Node2D) -> Dictionary:
	var out := {"grass": {}, "moss": {}, "litter": {}}
	var overlay := root.get_node_or_null(NODE_NAME)
	if overlay != null and overlay.has_meta(GRASS_CELLS_META):
		for kind: String in out:
			for c: Vector2 in overlay.get_meta(StringName(kind + "_cells"), PackedVector2Array()) as PackedVector2Array:
				(out[kind] as Dictionary)[Vector2i(c)] = true
		return out
	var ground := root.get_node("Ground") as TileMapLayer
	for cell: Vector2i in ground.get_used_cells():
		var coords := ground.get_cell_atlas_coords(cell)
		if coords.y != 0 or coords.x >= 8:
			continue
		var kind: String = "grass" if coords.x < 4 else ("moss" if coords.x < 6 else "litter")
		(out[kind] as Dictionary)[cell] = true
	return out


## Grama + musgo + folhas secas (tudo que nao e' trilha).
static func forest_ground_cells(cells: Dictionary) -> Dictionary:
	var all := {}
	for kind: String in cells:
		all.merge(cells[kind] as Dictionary)
	return all


static func forest_zones(cells: Dictionary) -> Array:
	return [
		{"cells": cells.moss, "pal": {"base": Palette.FOREST_MOSS_BASE, "light": Palette.FOREST_MOSS_LIGHT,
			"dark": Palette.FOREST_MOSS_DARK, "lip": Palette.FOREST_BLADE_DARK, "shadow": Palette.FOREST_LEAF_DEEP,
			"highlight": Palette.FOREST_MOSS_LIGHT}},
		{"cells": cells.litter, "pal": {"base": Palette.FOREST_LITTER_BASE, "light": Palette.FOREST_LITTER_LIGHT,
			"dark": Palette.FOREST_LITTER_DARK, "lip": Palette.FOREST_BLADE_DARK, "shadow": Palette.FOREST_LEAF_DEEP,
			"highlight": Palette.FOREST_LITTER_LIGHT}},
	]


## Inverte: as celulas que NAO sao grama (trilha, musgo, folhas secas).
static func not_grass(size_cells: Vector2i, grass: Dictionary) -> Dictionary:
	var out := {}
	for y in size_cells.y:
		for x in size_cells.x:
			if not grass.has(Vector2i(x, y)):
				out[Vector2i(x, y)] = true
	return out


## Capim alto (onde os Lumons aparecem) em PNG transparente: contorno
## irregular pela mancha e folhas altas de tras para a frente, cujas pontas
## passam do contorno de cima; embaixo, a base escura e uma sombra no chao.
## `pal` (opcional) troca as cores: "base", "shadow", "back" e "front" (rampas
## de 4 tons, escuro -> ponta); sem ele, as da floresta.
static func build_tall_image(size_cells: Vector2i, patch: Dictionary, s: int, pal: Dictionary = {}) -> Image:
	var w: int = size_cells.x * T
	var h: int = size_cells.y * T
	var not_patch := not_grass(size_cells, patch)
	var m := PackedByteArray()
	m.resize(w * h)
	# mesma mascara da grama, com o campo invertido (1 = capim)
	for py in h:
		var v: float = (py + 0.5) / T - 0.5
		var cy: int = floori(v)
		var fv: float = v - cy
		fv = fv * fv * (3.0 - 2.0 * fv)
		for px in w:
			var u: float = (px + 0.5) / T - 0.5
			var cx: int = floori(u)
			var fu: float = u - cx
			fu = fu * fu * (3.0 - 2.0 * fu)
			var a: float = lerpf(_patch(patch, cx, cy), _patch(patch, cx + 1, cy), fu)
			var b: float = lerpf(_patch(patch, cx, cy + 1), _patch(patch, cx + 1, cy + 1), fu)
			var n: float = _noise(px, py, 8.0, s + 51) * 0.7 + _noise(px, py, 3.0, s + 52) * 0.3
			m[py * w + px] = 1 if lerpf(a, b, fv) + 0.7 * (n - 0.5) > 0.5 else 0
	var inside := func(x: int, y: int) -> bool:
		return x >= 0 and y >= 0 and x < w and y < h and m[y * w + x] == 1
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# 1) chao sob o capim e a sombra logo abaixo da mancha
	for y in h:
		for x in w:
			if inside.call(x, y):
				img.set_pixel(x, y, pal.get("base", Palette.LEAF_DARK))
			elif inside.call(x, y - 1) or inside.call(x, y - 2):
				img.set_pixel(x, y, pal.get("shadow", Palette.FOREST_LEAF_DEEP))
	# 2) folhas, fileira por fileira (as de baixo ficam na frente)
	var back: Array = pal.get("back", [Palette.FOREST_LEAF_DEEP, Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT])
	var front: Array = pal.get("front", [Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT])
	for y in h:
		for x in w:
			if not inside.call(x, y):
				continue
			if _rand(x, y, s + 53) >= 0.34:
				continue
			# mais altas no meio da mancha, mais baixas perto da borda de baixo
			var depth := 0
			while depth < 4 and inside.call(x, y + depth + 1):
				depth += 1
			var height: int = 4 + depth + _hash(x, y, s + 57) % 4
			var lean: int = (_hash(x, y, s + 59) % 5) - 2
			var ramp: Array = front if _rand(x, y, s + 61) < 0.45 else back
			_tall_blade(img, x, y, height, lean, ramp)
	return img


static func _patch(patch: Dictionary, x: int, y: int) -> float:
	return 1.0 if patch.has(Vector2i(x, y)) else 0.0


## Folha alta de 1 px (2 px na base) saindo de (x, y) para cima.
static func _tall_blade(img: Image, x: int, y: int, height: int, lean: int, ramp: Array) -> void:
	for j in height:
		var t: float = float(j) / float(height)
		var px: int = x + int(round(float(lean) * t * t))
		var py: int = y - j
		if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
			return
		var c: Color = ramp[0]
		if j == height - 1:
			c = ramp[3]
		elif t >= 0.6:
			c = ramp[2]
		elif t >= 0.25:
			c = ramp[1]
		img.set_pixel(px, py, c)
		if j < 2 and px + 1 < img.get_width():
			img.set_pixel(px + 1, py, ramp[0])


## Floresta: chao de grama vira terra lisa (musgo, folhas secas e trilha
## ficam), o GrassOverlay e o TallGrass entram acima do Ground e os tiles
## antigos de capim alto saem do Decor.
static func apply_forest(root: Node2D, size_cells: Vector2i, cells: Dictionary, s: int) -> void:
	var covered := forest_ground_cells(cells)
	var ground := root.get_node("Ground") as TileMapLayer
	for cell: Vector2i in ground.get_used_cells():
		ground.set_cell(cell, 0, Vector2i(FOREST_DIRT_COLUMN + _hash(cell.x, cell.y, s + 41) % DIRT_VARIANTS, 0))
	var overlay := _sprite(root, NODE_NAME, ground.get_index() + 1, FOREST_PNG)
	for kind: String in cells:
		var packed := PackedVector2Array()
		for cell: Vector2i in cells[kind]:
			packed.append(Vector2(cell))
		overlay.set_meta(StringName(kind + "_cells"), packed)
	var decor := root.get_node_or_null("Decor") as TileMapLayer
	var m := mask(size_cells, not_grass(size_cells, covered), s)
	if decor != null:
		for cell: Vector2i in decor.get_used_cells():
			var coords := decor.get_cell_atlas_coords(cell)
			if coords.y == 2 and coords.x >= 8:
				decor.erase_cell(cell)        # capim alto antigo (agora e' PNG)
			elif covered.has(cell) and cell_coverage(m, size_cells, cell) < 0.85:
				decor.erase_cell(cell)
	_sprite(root, TALL_NODE_NAME, (decor.get_index() + 1) if decor != null else overlay.get_index() + 1, TALL_PNG)


static func _sprite(root: Node2D, node_name: String, index: int, png: String) -> Sprite2D:
	var sprite := root.get_node_or_null(node_name) as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = node_name
		root.add_child(sprite)
		sprite.owner = root
	root.move_child(sprite, mini(index, root.get_child_count() - 1))
	sprite.centered = false
	sprite.position = Vector2.ZERO
	sprite.texture = load(png)
	return sprite
