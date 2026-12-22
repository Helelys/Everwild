extends RefCounted
## Pedras V2 (2026-12-21): convertidas da imagem de referencia do usuario
## (art_src/pxl/ref/rocks/rocks_ref.webp, 32 pedras em 5 linhas).
##
## crop_all() tira o fundo branco e separa as pedras por manchas conectadas;
## convert_all() reduz cada uma na MESMA escala (contornos iguais em todas),
## levando cada pixel a cor mais proxima dos tons de pedra da Palette.
## Saida: assets/environment/rocks/rock_<linha>_<coluna>.png.

const Palette := preload("res://scripts/art/palette.gd")
const REF_PATH := "res://art_src/pxl/ref/rocks/rocks_ref.webp"
const OUT_DIR := "res://assets/environment/rocks/"
## Pixels da referencia por pixel do jogo.
const SCALE := 5.4
## Quantas pedras ha' em cada linha da referencia.
const ROW_COUNTS: Array[int] = [9, 8, 6, 5, 4]
const GREY := ["INK_DARK", "ROCK_VIOLET_DEEP", "PEBBLE_TILE_DARK", "ROCK_WARM_MID", "ROCK_WARM_LIGHT"]
const BROWN := ["INK_DARK", "FOREST_TRUNK_DARK", "SOIL_WET_RIDGE", "ROCK_RUST_DARK", "ROCK_RUST_MID", "C_SKIN_SHADE"]
const SAND := ["INK_DARK", "SOIL_WET_RIDGE", "ROCK_SAND_DARK", "ROCK_RUST_MID", "ROCK_SAND_LIGHT"]
const SLATE := ["INK_DARK", "ROCK_OUTLINE", "ROCK_SLATE_DEEP", "ROCK_DARK", "ROCK_MID", "ROCK_LIGHT"]
const VIOLET := ["INK_DARK", "ROCK_VIOLET_DEEP", "ROCK_VIOLET_DARK", "ROCK_VIOLET_MID", "ROCK_VIOLET_LIGHT"]
## Familia de cor de cada pedra, por linha.
const FAMILIES: Array = [
	[GREY, GREY, GREY, GREY, BROWN, BROWN, SAND, SLATE, VIOLET],
	[GREY, GREY + BROWN, BROWN, SAND, GREY, SLATE, SLATE, VIOLET],
	[GREY, BROWN, SAND, SLATE, SLATE, VIOLET],
	[GREY, BROWN, SAND, SLATE, VIOLET],
	[GREY, BROWN, SLATE, VIOLET],
]


static func path_for(row: int, col: int) -> String:
	return "%srock_%d_%d.png" % [OUT_DIR, row, col]


## [{"row", "col", "image"}] com as 32 pedras prontas para o jogo.
static func convert_all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rock: Dictionary in crop_all():
		var colors: Array[Color] = []
		for token: String in FAMILIES[int(rock["row"]) - 1][int(rock["col"]) - 1]:
			colors.append(Palette.tokens()[token])
		out.append({"row": rock["row"], "col": rock["col"], "image": convert_rock(rock["image"], colors)})
	return out


## [{"row", "col", "image"}] com cada pedra recortada, por linha e coluna.
static func crop_all() -> Array[Dictionary]:
	return crop(REF_PATH, ROW_COUNTS)


## Recorta as pecas de `ref_path`, com `row_counts` pecas em cada linha.
static func crop(ref_path: String, row_counts: Array[int]) -> Array[Dictionary]:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ref_path))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	_clear_background(img)
	var seen := PackedByteArray()
	seen.resize(w * h)
	var found: Array[Dictionary] = []
	for y0 in h:
		for x0 in w:
			if seen[y0 * w + x0] == 1 or img.get_pixel(x0, y0).a < 0.5:
				continue
			var cells: Array[Vector2i] = [Vector2i(x0, y0)]
			seen[y0 * w + x0] = 1
			var next := 0
			var rect := Rect2i(x0, y0, 1, 1)
			while next < cells.size():
				var p := cells[next]
				next += 1
				rect = rect.merge(Rect2i(p, Vector2i.ONE))
				for dy: int in [-1, 0, 1]:
					for dx: int in [-1, 0, 1]:
						var n := p + Vector2i(dx, dy)
						if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h or seen[n.y * w + n.x] == 1:
							continue
						if img.get_pixelv(n).a < 0.5:
							continue
						seen[n.y * w + n.x] = 1
						cells.append(n)
			if cells.size() < 500:
				continue
			var piece := Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
			for p in cells:
				piece.set_pixelv(p - rect.position, img.get_pixelv(p))
			found.append({"rect": rect, "image": piece})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["rect"] as Rect2i).get_center().y < (b["rect"] as Rect2i).get_center().y)
	var out: Array[Dictionary] = []
	var start := 0
	for row in row_counts.size():
		var line := found.slice(start, start + row_counts[row])
		start += row_counts[row]
		line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return (a["rect"] as Rect2i).position.x < (b["rect"] as Rect2i).position.x)
		for col in line.size():
			out.append({"row": row + 1, "col": col + 1, "image": line[col]["image"]})
	return out


static func _clear_background(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append(Vector2i(x, 0))
		stack.append(Vector2i(x, h - 1))
	for y in h:
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(w - 1, y))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] == 1:
			continue
		var c := img.get_pixelv(p)
		# So' o contorno preto segura o fundo (a borda clareada sai junto).
		if c.v < 0.45:
			continue
		seen[p.y * w + p.x] = 1
		img.set_pixelv(p, Color(0, 0, 0, 0))
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			stack.append(p + d)


## `scale`: pixels da referencia por pixel do jogo (as paredes da caverna usam
## outra escala).
static func convert_rock(src: Image, colors: Array[Color], scale: float = SCALE) -> Image:
	var size := Vector2i(ceili(src.get_width() / scale), ceili(src.get_height() / scale))
	size.x += size.x % 2
	var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var origin := Vector2((size.x - src.get_width() / scale) * 0.5, size.y - src.get_height() / scale)
	for y in size.y:
		for x in size.x:
			var from := (Vector2(x, y) - origin) * scale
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
					var k := _nearest(src.get_pixel(sx, sy), colors)
					votes[k] = int(votes.get(k, 0)) + 1
			if empty * 2 > total:
				continue
			var best := -1
			for k: int in votes:
				if best < 0 or votes[k] > votes[best]:
					best = k
			out.set_pixel(x, y, colors[best])
	return out


static func _nearest(c: Color, colors: Array[Color]) -> int:
	var best := 0
	var best_d := INF
	for i in colors.size():
		var o := colors[i]
		var d := 2.0 * pow(c.r - o.r, 2) + 4.0 * pow(c.g - o.g, 2) + 3.0 * pow(c.b - o.b, 2)
		if d < best_d:
			best_d = d
			best = i
	return best
