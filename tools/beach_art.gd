extends RefCounted
## Arte da praia (2026-12-22) a partir das referencias do usuario em
## art_src/beach/ (fundo transparente): coqueiros e ondas sao recortados por
## componente, reduzidos com media por bloco (alpha cortado em 50%: pixel
## nitido) e quantizados por k-means numa paleta propria de cada folha. As cores
## vem das imagens (nao ha literais aqui); a areia usa tons da paleta do jogo.
## Os PNGs vao para res://art/beach/ (fora da auditoria de cores de assets/,
## como os Lumons de referencia).

const Palette := preload("res://scripts/art/palette.gd")

const PALMS_REF := "res://art_src/beach/palms_ref.webp"
const WAVES_REF := "res://art_src/beach/waves_ref.webp"
const OUT_DIR := "res://art/beach/"

## Reducao das referencias (1536x1024) para o tamanho do jogo.
const PALM_SCALE := 0.16
const WAVE_SCALE := 0.2
## Cores por folha (k-means).
const PALM_COLORS := 16
const WAVE_COLORS := 12
## Componentes menores que isso (px na referencia) sao respingos soltos.
const MIN_PIECE := 3000

## Coqueiros na ordem de leitura (linha a linha, da esquerda para a direita):
## true = desenhado com cocos (so' esses podem dar coco).
const PALM_HAS_COCONUTS: Array[bool] = [true, true, true, true,
	true, true, false, false, true,
	false, false, false, false, true]

## Mapa da praia (celulas de 16 px) usado pelo chao.
const TILE := 16


## Recortes da imagem: [{rect, image}] em ordem de leitura (linhas agrupadas
## pelo topo, com tolerancia de `row_gap` px).
static func pieces(path: String, row_gap: int = 120) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var lab := PackedInt32Array()
	lab.resize(w * h)
	var out: Array = []
	var next_id := 0
	for i in w * h:
		if lab[i] != 0 or img.get_pixel(i % w, i / w).a <= 0.5:
			continue
		next_id += 1
		lab[i] = next_id
		var r := Rect2i(i % w, i / w, 1, 1)
		var count := 0
		var stack: Array[int] = [i]
		while not stack.is_empty():
			var j: int = stack.pop_back()
			count += 1
			var jx := j % w
			var jy := j / w
			r = r.expand(Vector2i(jx, jy))
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx := jx + d.x
				var ny := jy + d.y
				if nx < 0 or ny < 0 or nx >= w or ny >= h:
					continue
				var k := ny * w + nx
				if lab[k] == 0 and img.get_pixel(nx, ny).a > 0.5:
					lab[k] = next_id
					stack.append(k)
		if count < MIN_PIECE:
			continue
		r.size += Vector2i.ONE
		# So' os pixels deste componente (respingos vizinhos ficam de fora).
		var crop := Image.create(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
		for y in r.size.y:
			for x in r.size.x:
				if lab[(r.position.y + y) * w + r.position.x + x] == next_id:
					crop.set_pixel(x, y, img.get_pixel(r.position.x + x, r.position.y + y))
		out.append({"rect": r, "image": crop})
	# Linhas: ordena pelo pe' (fim em y); um salto maior que row_gap/2 abre linha nova.
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.rect as Rect2i).end.y < (b.rect as Rect2i).end.y)
	var rows: Array = []
	var row_y := -100000
	for p: Dictionary in out:
		var end_y: int = (p.rect as Rect2i).end.y
		if end_y - row_y > row_gap / 2:
			rows.append([])
			row_y = end_y
		(rows.back() as Array).append(p)
	var ordered: Array = []
	for row: Array in rows:
		row.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.rect as Rect2i).position.x < (b.rect as Rect2i).position.x)
		ordered.append_array(row)
	return ordered


## Reduz por media de bloco (cor ponderada pelo alpha); alpha final 0 ou 1.
static func shrink(src: Image, factor: float) -> Image:
	var w := maxi(1, roundi(src.get_width() * factor))
	var h := maxi(1, roundi(src.get_height() * factor))
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var sx := float(src.get_width()) / w
	var sy := float(src.get_height()) / h
	for y in h:
		for x in w:
			var x0 := int(x * sx)
			var y0 := int(y * sy)
			var x1 := maxi(x0 + 1, int((x + 1) * sx))
			var y1 := maxi(y0 + 1, int((y + 1) * sy))
			var acc := Vector3.ZERO
			var alpha := 0.0
			var n := 0
			for yy in range(y0, mini(y1, src.get_height())):
				for xx in range(x0, mini(x1, src.get_width())):
					var c := src.get_pixel(xx, yy)
					acc += Vector3(c.r, c.g, c.b) * c.a
					alpha += c.a
					n += 1
			if n == 0 or alpha / n < 0.5:
				continue
			acc /= alpha
			out.set_pixel(x, y, Color(acc.x, acc.y, acc.z, 1.0))
	return out


## K-means nas cores opacas de todas as imagens; troca cada pixel pela cor
## mais proxima. Sementes deterministicas (quantis de brilho).
static func quantize(images: Array, k: int) -> Array[Color]:
	var samples: Array[Vector3] = []
	for img: Image in images:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5:
					samples.append(Vector3(c.r, c.g, c.b))
	samples.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.length_squared() < b.length_squared())
	var centers: Array[Vector3] = []
	for i in k:
		centers.append(samples[int((i + 0.5) * samples.size() / k)])
	for _iter in 12:
		var sums: Array[Vector3] = []
		var counts: Array[int] = []
		for i in k:
			sums.append(Vector3.ZERO)
			counts.append(0)
		for s in samples:
			var best := _nearest(centers, s)
			sums[best] += s
			counts[best] += 1
		for i in k:
			if counts[i] > 0:
				centers[i] = sums[i] / counts[i]
	var pal: Array[Color] = []
	for c in centers:
		pal.append(Color(c.x, c.y, c.z, 1.0))
	for img: Image in images:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5:
					img.set_pixel(x, y, pal[_nearest(centers, Vector3(c.r, c.g, c.b))])
	return pal


static func _nearest(centers: Array[Vector3], s: Vector3) -> int:
	var best := 0
	var best_d := INF
	for i in centers.size():
		var d := centers[i].distance_squared_to(s)
		if d < best_d:
			best_d = d
			best = i
	return best


## Coqueiros prontos: [{image, coconuts}] na ordem de PALM_HAS_COCONUTS.
static func palms() -> Array:
	var found := pieces(PALMS_REF, 200)
	var images: Array = []
	for p: Dictionary in found:
		images.append(shrink(p.image, PALM_SCALE))
	quantize(images, PALM_COLORS)
	var out: Array = []
	for i in images.size():
		out.append({"image": images[i], "coconuts": i < PALM_HAS_COCONUTS.size() and PALM_HAS_COCONUTS[i]})
	return out


## Ondas da referencia, por linha: 0 e 1 ondas grandes, 2 faixas de agua,
## 3 faixas de espuma (beira), 4 respingos + 2 blocos de agua funda.
static func wave_rows() -> Array:
	var found := pieces(WAVES_REF, 80)
	var images: Array = []
	for p: Dictionary in found:
		images.append(shrink(p.image, WAVE_SCALE))
	quantize(images, WAVE_COLORS)
	var rows: Array = []
	var last_y := -1000
	for i in found.size():
		var r: Rect2i = found[i].rect
		if r.end.y - last_y > 60:
			rows.append([])
			last_y = r.end.y
		(rows.back() as Array).append(images[i])
	return rows


## Areia: tons da paleta do jogo (secos em cima, molhados perto da agua),
## com marcas de vento em linhas curtas (a causa: o vento do mar).
static func sand_image(size_px: Vector2i, wet_from_y: int, seed_value: int) -> Image:
	var img := Image.create(size_px.x, size_px.y, false, Image.FORMAT_RGBA8)
	var dry := Palette.ROCK_SAND_LIGHT
	var dry_dark := Palette.DIRT_LIGHT
	var wet := Palette.DIRT_BASE
	img.fill(dry)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# Marcas de vento: tracinhos ondulados na horizontal, um pouco mais escuros.
	for i in size_px.x * size_px.y / 260:
		var x := rng.randi_range(0, size_px.x - 1)
		var y := rng.randi_range(0, wet_from_y - 4)
		var length := rng.randi_range(4, 9)
		for j in length:
			var px := x + j
			var py := y + (1 if (j / 3) % 2 == 1 else 0)
			if px < size_px.x and py >= 0 and py < size_px.y:
				img.set_pixel(px, py, dry_dark)
	# Faixa molhada: onde a onda chega, a areia escurece em degraus.
	for y in range(wet_from_y, size_px.y):
		for x in size_px.x:
			var edge := wet_from_y + int(2.0 * sin(x * 0.11) + sin(x * 0.037 + 1.3) * 2.0)
			if y >= edge + 6:
				img.set_pixel(x, y, wet)
			elif y >= edge:
				img.set_pixel(x, y, dry_dark)
	return img


static func save(img: Image, file_name: String) -> Error:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	return img.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
