extends RefCounted
## Fonte da praca e bancadas de trabalho (2026-12-21), convertidas das
## imagens do usuario (art_src/pxl/ref/town/fountain_ref.webp e
## art_src/pxl/ref/crafting/*.webp), mais os baus, o poste de luz, a semente e as mudas
## de arvore, que sao desenhados aqui.
##
## Cada imagem e' recortada por areas fixas, reduzida por voto da maioria e
## levada as cores da Palette. O bau aberto e' montado do fechado: a tampa sobe
## e mostra o interior. Gravado por tools/generate_crafting.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")

const FOUNTAIN_REF := "res://art_src/pxl/ref/town/fountain_ref.webp"
const BENCH_REF := "res://art_src/pxl/ref/crafting/workbenches_ref.webp"
const FOUNTAIN_SCALE := 3.6
## Linha do quadro (px) onde o jato encontra a taca de pedra.
const FOUNTAIN_HEAD_Y := 44
## Bancada em duas casas da grade, lado a lado (2026-12-22).
const BENCH_SIZE := Vector2i(32, 16)
const ICON_SIZE := 16
## Quanto a tampa sobe ao abrir e onde ela acaba (fracao da altura).
const LID_RISE := 3
const LID_CUT := 0.42

const STONE: Array[String] = ["INK_DARK", "ROCK_OUTLINE", "CLIFF_DARK", "CLIFF_MID", "ROCK_DARK", "ROCK_WARM_MID",
	"ROCK_WARM_LIGHT"]
const WATER: Array[String] = ["TITLE_WATER_DARK", "TITLE_WATER", "C_OVERALL_LIGHT", "ELEM_WATER", "TITLE_SNOW"]
const GEM_GREEN: Array[String] = ["ORE_EMERALD_DARK", "ORE_EMERALD_MID", "ORE_EMERALD_LIGHT"]
const GEM_VIOLET: Array[String] = ["ORE_VIOLET_DARK", "ORE_VIOLET_MID", "ROCK_VIOLET_LIGHT"]
const WOOD: Array[String] = ["INK_DARK", "C_HAIR_DARK", "C_HAIR", "SHOP_WOOD_MID", "SHOP_WOOD_LIGHT", "SHOP_FLOOR_LIGHT"]
const COPPER: Array[String] = ["INK_DARK", "SHOP_WOOD_DEEP", "SHOP_WOOD_DARK", "C_BAND", "LITTER_LEAF_RUST", "ELEM_FIRE"]
const PAPER: Array[String] = ["ROCK_SAND_DARK", "DIRT_BASE", "C_SKIN_SHADE"]
const IRON: Array[String] = ["ROCK_OUTLINE", "ROCK_SLATE_DEEP", "ROCK_DARK", "ROCK_MID", "ROCK_LIGHT"]
const DARK: Array[String] = ["INK_DARK", "ROCK_OUTLINE", "ROCK_SLATE_DEEP", "SHOP_PLUM", "ROCK_VIOLET_DEEP"]
const GOLD: Array[String] = ["CURSOR_OUTLINE", "GOLD_SHADE", "GOLD", "GOLD_LIGHT"]

## Bau de uma casa (16x14), desenhado aqui: reduzidas a esse tamanho, as imagens
## de referencia viravam um borrao. Letras: k contorno, l/b/d corpo claro,
## medio e escuro, M/m cinta clara e escura, G/g fecho.
const CHEST_GRID: Array[String] = [
	"..kkkkkkkkkkkk..", ".kMllllllllllMk.", "kMmllllllllllmMk", "kmmbbbbbbbbbbmmk", "kmmbbbbbbbbbbmmk",
	"kmmddddkkddddmmk", "kkkkkkkGGkkkkkkk", "kMmlllkGgklllmMk", "kmmbbbbkkbbbbmmk", "kmmddddddddddmmk",
	"kmmbbbbbbbbbbmmk", "kmmbbbbbbbbbbmmk", "kmmddddddddddmmk", "kkkkkkkkkkkkkkkk"]
const CHEST_KEYS := "klbdMmGg"
const CHESTS: Array[Dictionary] = [
	{"id": "chest_wood", "colors": ["INK_DARK", "SHOP_WOOD_LIGHT", "SHOP_WOOD_MID", "C_HAIR", "ROCK_MID", "ROCK_DARK",
		"GOLD_LIGHT", "GOLD"]},
	{"id": "chest_stone", "colors": ["INK_DARK", "CLIFF_LIGHT", "CLIFF_MID", "CLIFF_DARK", "ROCK_DARK", "ROCK_SLATE_DEEP",
		"GOLD_LIGHT", "GOLD"]},
	{"id": "chest_copper", "colors": ["INK_DARK", "ELEM_FIRE", "LITTER_LEAF_RUST", "C_BAND", "SHOP_WOOD_DARK",
		"SHOP_WOOD_DEEP", "GOLD_LIGHT", "GOLD"]},
	{"id": "chest_emerald", "colors": ["INK_DARK", "ORE_EMERALD_MID", "ORE_EMERALD_DARK", "FOREST_LEAF_DEEP", "GOLD_LIGHT",
		"GOLD_SHADE", "ORE_EMERALD_LIGHT", "ORE_EMERALD_MID"]},
	{"id": "chest_obsidian", "colors": ["INK_DARK", "ROCK_VIOLET_DARK", "SHOP_PLUM", "ROCK_OUTLINE", "ORE_VIOLET_MID",
		"ORE_VIOLET_DARK", "ROCK_VIOLET_LIGHT", "ORE_VIOLET_MID"]},
]
const BENCHES: Array[Dictionary] = [
	{"id": "workbench_wood", "colors": WOOD + PAPER + IRON},
	{"id": "workbench_stone", "colors": WOOD + PAPER + IRON + ["CLIFF_MID"]},
	{"id": "workbench_copper", "colors": COPPER + PAPER + IRON},
	{"id": "workbench_emerald", "colors": WOOD + PAPER + IRON + GEM_GREEN},
	{"id": "workbench_obsidian", "colors": DARK + GEM_VIOLET + ["CLOTH_PURPLE", "ROCK_VIOLET_DARK", "ROCK_VIOLET_MID"]},
]


## {"nome do arquivo": Image} de tudo, na pasta de cada um.
static func build_all() -> Dictionary:
	var out := {
		"res://assets/town/fountain.png": fountain(),
		"res://assets/town/lamp_post.png": lamp_post(),
		"res://assets/items/tree_seed.png": tree_seed(),
		"res://assets/environment/props/sapling.png": sapling(),
	}
	for chest: Dictionary in CHESTS:
		var tones := colors_of(chest["colors"])
		var keys := {}
		for i in CHEST_KEYS.length():
			keys[CHEST_KEYS[i]] = tones[i]
		var closed := _grid(CHEST_GRID, keys)
		var icon := _image(Vector2i(ICON_SIZE, ICON_SIZE))
		icon.blit_rect(closed, Rect2i(Vector2i.ZERO, closed.get_size()), Vector2i(0, 1))
		out["res://assets/objects/crafting/%s.png" % chest["id"]] = _chest_strip(closed)
		out["res://assets/objects/crafting/%s_icon.png" % chest["id"]] = icon
	var refs := _pieces(BENCH_REF)
	for i in BENCHES.size():
		var colors := colors_of(BENCHES[i]["colors"])
		var src: Image = refs[i]
		var id := String(BENCHES[i]["id"])
		out["res://assets/objects/crafting/%s_icon.png" % id] = _icon(src, colors)
		var scale := src.get_width() / float(BENCH_SIZE.x)
		src.resize(src.get_width(), floori(BENCH_SIZE.y * scale), Image.INTERPOLATE_NEAREST)
		out["res://assets/objects/crafting/%s.png" % id] = _reduce(src, colors, scale)
	return out


static func colors_of(names: Array) -> Array[Color]:
	var out: Array[Color] = []
	for token: String in names:
		out.append(Palette.tokens()[token])
	return out


# ---------------------------------------------------------------- fonte

## Tira de 6 quadros: 5 da agua e a fonte seca, todos com a mesma bacia.
static func fountain() -> Image:
	var img := _load(FOUNTAIN_REF)
	var cuts := [0, 322, 622, 928, 1230, 1536]
	var frames: Array[Image] = []
	var cell := Vector2i(80, 96)
	var colors := colors_of(STONE + WATER)
	for i in 6:
		var column := mini(i, 4)
		var area := Rect2i(cuts[column], 60, cuts[column + 1] - cuts[column], 400)
		if i == 5:
			area = Rect2i(cuts[0], 580, cuts[1], 320)
		var part := img.get_region(area)
		# A bacia (parte de baixo) alinha os quadros; as gotas nao contam.
		var top := part.get_height() * 2 / 3
		var basin := _largest(part.get_region(Rect2i(0, top, part.get_width(), part.get_height() - top))).get_used_rect()
		var center := basin.position.x + basin.size.x * 0.5
		var bottom := top + basin.end.y
		frames.append(_reduce_into(part, colors, FOUNTAIN_SCALE, cell, Vector2(center, bottom), Vector2(cell.x * 0.5, cell.y)))
	# So' a agua se mexe: a pedra de todos os quadros e' a do primeiro.
	var water := colors_of(WATER)
	for i in range(1, 5):
		for y in cell.y:
			for x in cell.x:
				var first := frames[0].get_pixel(x, y)
				if frames[i].get_pixel(x, y) in water or (first in water and y < FOUNTAIN_HEAD_Y):
					continue
				frames[i].set_pixel(x, y, first)
	var strip := _image(Vector2i(cell.x * frames.size(), cell.y))
	for i in frames.size():
		strip.blit_rect(frames[i], Rect2i(Vector2i.ZERO, cell), Vector2i(cell.x * i, 0))
	return strip


# ---------------------------------------------------------------- baus

## Fechado e aberto, lado a lado, com a base no centro embaixo.
static func _chest_strip(closed: Image) -> Image:
	var size := closed.get_size()
	var cell := Vector2i(size.x + size.x % 2, size.y + LID_RISE)
	var strip := _image(Vector2i(cell.x * 2, cell.y))
	strip.blit_rect(closed, Rect2i(Vector2i.ZERO, size), Vector2i(0, LID_RISE))
	var cut := roundi(size.y * LID_CUT)
	# Tampa levantada (um pouco mais baixa, por estar inclinada para tras).
	var lid := closed.get_region(Rect2i(0, 0, size.x, cut))
	lid.resize(size.x, cut - 1, Image.INTERPOLATE_NEAREST)
	strip.blit_rect(lid, Rect2i(Vector2i.ZERO, lid.get_size()), Vector2i(cell.x, 0))
	# Interior escuro, com a madeira do fundo aparecendo.
	var top := cut - 1
	var inner := LID_RISE + 1
	_rect(strip, cell.x + 1, top, size.x - 2, inner + 1, Palette.INK_DARK)
	_rect(strip, cell.x + 3, top + 2, size.x - 6, 1, Palette.WOOD_SHADE)
	strip.blit_rect(closed, Rect2i(0, cut, size.x, size.y - cut), Vector2i(cell.x, cut + LID_RISE))
	return strip


static func _icon(src: Image, colors: Array[Color]) -> Image:
	var scale := maxf(src.get_width(), src.get_height()) / float(ICON_SIZE)
	return _reduce_into(src, colors, scale, Vector2i(ICON_SIZE, ICON_SIZE),
		Vector2(src.get_width() * 0.5, src.get_height()),
		Vector2(8, (ICON_SIZE + src.get_height() / scale) * 0.5))


# ---------------------------------------------------------------- desenhos

## Poste de ferro com lanterna: apagado e aceso (16x44 cada).
static func lamp_post() -> Image:
	var img := _image(Vector2i(32, 44))
	for i in 2:
		var x := i * 16
		var lit := i == 1
		# Base e haste.
		_rect(img, x + 4, 41, 8, 3, Palette.INK_DARK)
		_rect(img, x + 5, 41, 6, 1, Palette.ROCK_DARK)
		_rect(img, x + 5, 37, 6, 4, Palette.INK_DARK)
		_rect(img, x + 6, 37, 3, 4, Palette.ROCK_SLATE_DEEP)
		_rect(img, x + 6, 16, 4, 21, Palette.INK_DARK)
		_rect(img, x + 7, 16, 1, 21, Palette.ROCK_DARK)
		_rect(img, x + 8, 16, 1, 21, Palette.ROCK_SLATE_DEEP)
		_rect(img, x + 5, 26, 6, 2, Palette.INK_DARK)
		_rect(img, x + 6, 26, 3, 1, Palette.ROCK_MID)
		# Suporte e lanterna.
		_rect(img, x + 4, 15, 8, 2, Palette.INK_DARK)
		_rect(img, x + 5, 15, 5, 1, Palette.ROCK_MID)
		_rect(img, x + 3, 5, 10, 10, Palette.INK_DARK)
		_rect(img, x + 4, 5, 8, 9, Palette.GOLD_BRIGHT if lit else Palette.CLIFF_MID)
		if lit:
			_rect(img, x + 4, 5, 1, 9, Palette.GOLD)
			_rect(img, x + 11, 5, 1, 9, Palette.GOLD)
			_rect(img, x + 6, 8, 4, 5, Palette.HUD_PAPER_LIGHT)
		else:
			_rect(img, x + 4, 5, 8, 2, Palette.CLIFF_DARK)
			_rect(img, x + 5, 8, 1, 4, Palette.ROCK_LIGHT)
		_rect(img, x + 7, 5, 1, 3, Palette.INK_DARK)
		# Telhadinho.
		_rect(img, x + 2, 4, 12, 2, Palette.INK_DARK)
		_rect(img, x + 3, 4, 9, 1, Palette.ROCK_DARK)
		_rect(img, x + 4, 2, 8, 2, Palette.INK_DARK)
		_rect(img, x + 5, 2, 5, 1, Palette.ROCK_MID)
		_rect(img, x + 7, 0, 2, 2, Palette.INK_DARK)
	return img


## Bolota: a semente que cai de cada arvore cortada.
static func tree_seed() -> Image:
	return _grid(["................", "................", ".........kk.....", "........kbk.....", "....kkkkkk......",
		"...kbcbcbbkk....", "..kbcbcbcbbbk...", "..kcbbbcbbbbk...", "..kkkkkkkkkkk...", "...kwmmmmmsk....",
		"...kwmmmmmsk....", "...kmmmmmmsk....", "....kmmmmsk.....", ".....kmmsk......", "......kkk.......",
		"................"], {"k": Palette.INK_DARK, "b": Palette.C_HAIR, "c": Palette.TRUNK_LIGHT,
		"w": Palette.SHOP_FLOOR_SUN, "m": Palette.SHOP_WOOD_LIGHT, "s": Palette.SHOP_WOOD_MID})


## Tres tamanhos de muda (24x32 cada, base no centro embaixo).
static func sapling() -> Image:
	var img := _image(Vector2i(72, 32))
	# Broto: duas folhas num montinho de terra.
	_rect(img, 8, 29, 8, 2, Palette.SOIL_DRY_FURROW)
	_rect(img, 9, 28, 6, 1, Palette.SOIL_DRY)
	_rect(img, 11, 23, 1, 6, Palette.STEM_GREEN)
	_blob(img, Vector2(9, 23), 2.2)
	_blob(img, Vector2(14, 21), 2.4)
	# Mudinha: caule fino e tres tufos.
	_rect(img, 24 + 7, 30, 9, 1, Palette.SOIL_DRY_FURROW)
	_rect(img, 24 + 11, 18, 2, 12, Palette.TRUNK)
	_rect(img, 24 + 11, 18, 1, 12, Palette.TRUNK_LIGHT)
	for p: Vector2 in [Vector2(32, 19), Vector2(39, 18), Vector2(35.5, 14)]:
		_blob(img, p, 4.0)
	# Arvore jovem.
	_rect(img, 48 + 9, 30, 7, 1, Palette.SOIL_DRY_FURROW)
	_rect(img, 48 + 10, 18, 4, 12, Palette.TRUNK_DARK)
	_rect(img, 48 + 11, 18, 2, 12, Palette.TRUNK)
	_rect(img, 48 + 11, 18, 1, 12, Palette.TRUNK_LIGHT)
	for p: Vector2 in [Vector2(54, 15), Vector2(66, 15), Vector2(60, 17), Vector2(60, 8)]:
		_blob(img, p, 5.6)
	return img


## Tufo de folhas redondo com contorno e luz de cima a esquerda.
static func _blob(img: Image, center: Vector2, radius: float) -> void:
	for y in range(floori(center.y - radius - 1), ceili(center.y + radius + 2)):
		for x in range(floori(center.x - radius - 1), ceili(center.x + radius + 2)):
			var d := Vector2(x, y) - center
			if d.length() > radius + 0.4 or x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var tone := (d.x + d.y * 1.4) / radius
			var c: Color = Palette.LEAF_MID
			if d.length() > radius - 0.6:
				c = Palette.LEAF_OUTLINE if tone > -0.6 else Palette.LEAF_DARK
			elif tone < -0.7:
				c = Palette.LEAF_HIGHLIGHT
			elif tone < 0.0:
				c = Palette.LEAF_LIGHT
			elif tone > 0.9:
				c = Palette.LEAF_DARK
			img.set_pixel(x, y, c)


# ---------------------------------------------------------------- conversao

## Pecas da imagem, em ordem de leitura (linhas e colunas).
static func _pieces(path: String) -> Array[Image]:
	var img := _load(path)
	var boxes: Array[Rect2i] = []
	var third := img.get_width() / 3
	var half := img.get_height() / 2 - 10
	for i in 3:
		boxes.append(Rect2i(third * i, 0, third, half))
	for i in 2:
		boxes.append(Rect2i(150 + 610 * i, half, 610, half + 20))
	var out: Array[Image] = []
	for box in boxes:
		var part := _largest(img.get_region(box))
		out.append(part.get_region(part.get_used_rect()))
	return out


## So' a maior mancha da imagem (tira respingos e pontas da peca vizinha).
static func _largest(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var best := PackedInt32Array()
	for start in w * h:
		if seen[start] == 1 or img.get_pixel(start % w, start / w).a < 0.5:
			continue
		var cells := PackedInt32Array([start])
		seen[start] = 1
		var next := 0
		while next < cells.size():
			var p := cells[next]
			next += 1
			var px := p % w
			for n: int in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
				if n >= 0 and n < w * h and seen[n] == 0 and img.get_pixel(n % w, n / w).a >= 0.5:
					seen[n] = 1
					cells.append(n)
		if cells.size() > best.size():
			best = cells
	var out := _image(Vector2i(w, h))
	for p in best:
		out.set_pixel(p % w, p / w, img.get_pixel(p % w, p / w))
	return out


## Abre a imagem e tira o fundo branco: a mancha ligada a borda, os buracos
## brancos fechados (entre os pes da bancada) e os respingos soltos.
static func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var white := PackedByteArray()
	white.resize(w * h)
	for i in w * h:
		white[i] = 1 if mini(data[i * 4], mini(data[i * 4 + 1], data[i * 4 + 2])) > 205 else 0
	var seen := PackedByteArray()
	seen.resize(w * h)
	for start in w * h:
		if seen[start] == 1:
			continue
		var kind := white[start]
		var cells := PackedInt32Array([start])
		seen[start] = 1
		var next := 0
		while next < cells.size():
			var p := cells[next]
			next += 1
			var px := p % w
			for n: int in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
				if n >= 0 and n < w * h and seen[n] == 0 and white[n] == kind:
					seen[n] = 1
					cells.append(n)
		if cells.size() > 400 if kind == 1 else cells.size() < 60:
			for p in cells:
				img.set_pixel(p % w, p / w, Color(0, 0, 0, 0))
	return img


static func _reduce(src: Image, colors: Array[Color], scale: float) -> Image:
	var size := Vector2i(ceili(src.get_width() / scale - 0.01), ceili(src.get_height() / scale - 0.01))
	return _reduce_into(src, colors, scale, size, Vector2(src.get_width() * 0.5, src.get_height()),
		Vector2(size.x * 0.5, size.y))


## Reduz por voto da maioria, com `anchor` (referencia) caindo em `at` (jogo).
static func _reduce_into(src: Image, colors: Array[Color], scale: float, size: Vector2i, anchor: Vector2,
		at: Vector2) -> Image:
	var out := _image(size)
	var cache := {}
	for y in size.y:
		for x in size.x:
			var from := (Vector2(x, y) - at) * scale + anchor
			var votes := {}
			var empty := 0
			var total := 0
			for sy in range(floori(from.y), floori(from.y + scale)):
				for sx in range(floori(from.x), floori(from.x + scale)):
					total += 1
					if sx < 0 or sy < 0 or sx >= src.get_width() or sy >= src.get_height() \
							or src.get_pixel(sx, sy).a < 0.5:
						empty += 1
						continue
					var c := src.get_pixel(sx, sy)
					var key := c.to_rgba32()
					if not cache.has(key):
						cache[key] = _nearest(c, colors)
					var k: int = cache[key]
					# O contorno grosso da referencia pesa menos que a cor.
					votes[k] = float(votes.get(k, 0.0)) + (0.7 if k == 0 else 1.0)
			if empty * 2 > total or votes.is_empty():
				continue
			var best := -1
			for k: int in votes:
				if best < 0 or votes[k] > votes[best]:
					best = k
			out.set_pixel(x, y, colors[best])
	return out


## Cor mais proxima, cuidando para o tom (matiz) pesar mais que o brilho.
static func _nearest(c: Color, colors: Array[Color]) -> int:
	var best := 0
	var best_d := INF
	for i in colors.size():
		var o := colors[i]
		var d := 2.0 * pow(c.r - o.r, 2) + 4.0 * pow(c.g - o.g, 2) + 3.0 * pow(c.b - o.b, 2)
		d += 1.5 * (pow((c.r - c.g) - (o.r - o.g), 2) + pow((c.b - c.g) - (o.b - o.g), 2))
		if d < best_d:
			best_d = d
			best = i
	return best


# ---------------------------------------------------------------- helpers

static func _grid(rows: Array, colors: Dictionary) -> Image:
	var img := _image(Vector2i(String(rows[0]).length(), rows.size()))
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			if colors.has(row[x]):
				img.set_pixel(x, y, colors[row[x]])
	return img


static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)
