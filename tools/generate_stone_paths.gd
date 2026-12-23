extends SceneTree
## Caminhos de pedra (2026-12-23) a partir da imagem enviada pelo usuario
## (art_src/paths/stone_paths.webp, seis desenhos lado a lado): cada desenho vira
## um ladrilho de 32x32 (2x2 casas) e um icone de 16x16, em poucos tons.
## Uso: godot --headless --path . --script res://tools/generate_stone_paths.gd

const SOURCE := "res://art_src/paths/stone_paths.webp"
const OUT := "res://art/paths/"
const TILE := 32
const ICON := 16
## Contorno preto do desenho, cortado: a borda do caminho e' feita no jogo.
const TRIM := 9
const TONES := 14
## Pedaco do ladrilho que vira icone, por desenho.
const ICON_AT: Array[Vector2i] = [Vector2i(2, 14), Vector2i(4, 3), Vector2i(11, 7), Vector2i(0, 0), Vector2i(12, 8), Vector2i(0, 0)]
const OUTLINE := Color("2b2833")


func _init() -> void:
	var sheet := Image.new()
	sheet.load_webp_from_buffer(FileAccess.get_file_as_bytes(SOURCE))
	sheet.convert(Image.FORMAT_RGBA8)
	for y in sheet.get_height():
		for x in sheet.get_width():
			if sheet.get_pixel(x, y).a < 0.5:
				sheet.set_pixel(x, y, Color.TRANSPARENT)
	DirAccess.make_dir_recursive_absolute(OUT)
	var boxes := _boxes(sheet)
	for i in boxes.size():
		var tile := sheet.get_region(boxes[i].grow(-TRIM))
		_fill_holes(tile)
		tile.resize(TILE, TILE, Image.INTERPOLATE_LANCZOS)
		_reduce(tile)
		tile.save_png("%spath_stone_%d.png" % [OUT, i + 1])
		var icon := tile.get_region(Rect2i(ICON_AT[i], Vector2i(ICON, ICON)))
		for k in ICON:
			for p: Vector2i in [Vector2i(k, 0), Vector2i(k, ICON - 1), Vector2i(0, k), Vector2i(ICON - 1, k)]:
				icon.set_pixelv(p, OUTLINE)
		for p: Vector2i in [Vector2i.ZERO, Vector2i(ICON - 1, 0), Vector2i(0, ICON - 1), Vector2i(ICON - 1, ICON - 1)]:
			icon.set_pixelv(p, Color.TRANSPARENT)
		icon.save_png("%spath_stone_%d_icon.png" % [OUT, i + 1])
	print("%d caminhos em %s" % [boxes.size(), OUT])
	quit()


## Retangulo de cada desenho no fundo transparente.
func _boxes(sheet: Image) -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	var start := -1
	for x in sheet.get_width() + 1:
		var ink := x < sheet.get_width() and range(sheet.get_height()).any(
			func(y: int) -> bool: return sheet.get_pixel(x, y).a > 0.5)
		if ink and start < 0:
			start = x
		elif not ink and start >= 0:
			if x - start > 50:
				var used := sheet.get_region(Rect2i(start, 0, x - start, sheet.get_height())).get_used_rect()
				used.position.x += start
				out.append(used)
			start = -1
	return out


## Vaos do contorno recortado viram rejunte.
func _fill_holes(tile: Image) -> void:
	for y in tile.get_height():
		for x in tile.get_width():
			var c := tile.get_pixel(x, y)
			if c.a < 0.9 or c.get_luminance() > 0.75:
				tile.set_pixel(x, y, OUTLINE)


## Junta as cores em TONES tons (k-medias, comeco fixo pelo brilho).
func _reduce(tile: Image) -> void:
	var pixels: Array[Vector3] = []
	for y in tile.get_height():
		for x in tile.get_width():
			var c := tile.get_pixel(x, y)
			pixels.append(Vector3(c.r, c.g, c.b))
	var sorted := pixels.duplicate()
	sorted.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x + a.y + a.z - 2.0 * (a.y - a.z) < b.x + b.y + b.z - 2.0 * (b.y - b.z))
	var tones: Array[Vector3] = []
	for i in TONES:
		tones.append(sorted[int((i + 0.5) * sorted.size() / TONES)])
	for step in 12:
		var sums: Array[Vector3] = []
		var counts: Array[int] = []
		for i in TONES:
			sums.append(Vector3.ZERO)
			counts.append(0)
		for p in pixels:
			var n := _nearest(tones, p)
			sums[n] += p
			counts[n] += 1
		for i in TONES:
			if counts[i] > 0:
				tones[i] = sums[i] / counts[i]
	for i in pixels.size():
		var t := tones[_nearest(tones, pixels[i])]
		tile.set_pixel(i % TILE, i / TILE, Color(t.x, t.y, t.z))


func _nearest(tones: Array[Vector3], p: Vector3) -> int:
	var best := 0
	for i in tones.size():
		if tones[i].distance_squared_to(p) < tones[best].distance_squared_to(p):
			best = i
	return best
