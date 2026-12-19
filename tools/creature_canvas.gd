extends RefCounted
## Primitivas de desenho em pixel art (96x96, sem antialias) compartilhadas pelos
## compositores do Lote 1 (nerith, sylvarn, kaedron, thalassor).
##
## Nasceu de copia de tools/varkhan_art.gd (Varkhan aprovado e intocado) com
## acrescimos que os novos conceitos precisam: elipses rotacionadas, aneis,
## poligonos e contorno somente externo (permite janelas translucidas no corpo).
## Tudo aqui e' funcao estatica: nao guarda estado, nao le' nem grava arquivo.

const SIZE := 96


# ------------------------------------------------------------------ basicos

## Valor de pose com padrao (poses sao Dictionary esparsos).
static func f(pose: Dictionary, key: String, fallback: float) -> float:
	return float(pose.get(key, fallback))


static func new_image(size: int = SIZE) -> Image:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func plot(img: Image, x: int, y: int, color: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, color)


## Apaga (alpha 0) o pixel dentro do quadro.
static func clear_plot(img: Image, x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, Color(0, 0, 0, 0))


static func rect(img: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for yy in range(y, y + height):
		for xx in range(x, x + width):
			plot(img, xx, yy, color)


static func ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var min_x: int = int(floor(cx - rx))
	var max_x: int = int(ceil(cx + rx))
	var min_y: int = int(floor(cy - ry))
	var max_y: int = int(ceil(cy + ry))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				plot(img, x, y, color)


## Elipse girada `deg` graus (horario na tela: 0 = eixo horizontal).
static func rot_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, deg: float,
		color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var rad: float = deg_to_rad(deg)
	var cos_a: float = cos(rad)
	var sin_a: float = sin(rad)
	var reach: float = maxf(rx, ry)
	var min_x: int = int(floor(cx - reach))
	var max_x: int = int(ceil(cx + reach))
	var min_y: int = int(floor(cy - reach))
	var max_y: int = int(ceil(cy + reach))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var px: float = float(x) - cx
			var py: float = float(y) - cy
			var lx: float = px * cos_a + py * sin_a
			var ly: float = -px * sin_a + py * cos_a
			var dx: float = lx / rx
			var dy: float = ly / ry
			if dx * dx + dy * dy <= 1.0:
				plot(img, x, y, color)


## Mascara branca (canal alfa) de uma elipse: usada como recorte de sombreamento.
static func mask_ellipse(cx: float, cy: float, rx: float, ry: float, size: int = SIZE) -> Image:
	var mask := new_image(size)
	ellipse(mask, cx, cy, rx, ry, Color(1, 1, 1, 1))
	return mask


static func mask_rot_ellipse(cx: float, cy: float, rx: float, ry: float, deg: float,
		size: int = SIZE) -> Image:
	var mask := new_image(size)
	rot_ellipse(mask, cx, cy, rx, ry, deg, Color(1, 1, 1, 1))
	return mask


# --------------------------------------------------------------- recortes

## Pinta `color` em todo pixel opaco da mascara `clip`.
static func paint_in(img: Image, clip: Image, color: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if clip.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, color)


## Pinta `color` dentro de `clip`, deixando de fora `hole` (recorte vazado).
static func paint_except(img: Image, clip: Image, hole: Image, color: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if clip.get_pixel(x, y).a > 0.0 and hole.get_pixel(x, y).a <= 0.0:
				img.set_pixel(x, y, color)


## Elipse pintada apenas dentro de `clip` (luz/sombra que nao vaza da silhueta).
static func ellipse_in(img: Image, clip: Image, cx: float, cy: float, rx: float, ry: float,
		color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var min_x: int = maxi(0, int(floor(cx - rx)))
	var max_x: int = mini(img.get_width() - 1, int(ceil(cx + rx)))
	var min_y: int = maxi(0, int(floor(cy - ry)))
	var max_y: int = mini(img.get_height() - 1, int(ceil(cy + ry)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0 and clip.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, color)


static func rot_ellipse_in(img: Image, clip: Image, cx: float, cy: float, rx: float, ry: float,
		deg: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var rad: float = deg_to_rad(deg)
	var cos_a: float = cos(rad)
	var sin_a: float = sin(rad)
	var reach: float = maxf(rx, ry)
	var min_x: int = maxi(0, int(floor(cx - reach)))
	var max_x: int = mini(img.get_width() - 1, int(ceil(cx + reach)))
	var min_y: int = maxi(0, int(floor(cy - reach)))
	var max_y: int = mini(img.get_height() - 1, int(ceil(cy + reach)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if clip.get_pixel(x, y).a <= 0.0:
				continue
			var px: float = float(x) - cx
			var py: float = float(y) - cy
			var lx: float = px * cos_a + py * sin_a
			var ly: float = -px * sin_a + py * cos_a
			var dx: float = lx / rx
			var dy: float = ly / ry
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, color)


## Aneis concentricos: `thickness` px para dentro a partir da borda da elipse.
static func ring(img: Image, cx: float, cy: float, rx: float, ry: float, thickness: float,
		color: Color) -> void:
	if rx <= thickness or ry <= thickness:
		return
	var min_x: int = int(floor(cx - rx))
	var max_x: int = int(ceil(cx + rx))
	var min_y: int = int(floor(cy - ry))
	var max_y: int = int(ceil(cy + ry))
	var irx: float = rx - thickness
	var iry: float = ry - thickness
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy > 1.0:
				continue
			var ix: float = (float(x) - cx) / irx
			var iy: float = (float(y) - cy) / iry
			if ix * ix + iy * iy > 1.0:
				plot(img, x, y, color)


# -------------------------------------------------------- triangulos e poligonos

## Triangulo cheio (rasterizado por varredura horizontal, sem antialias).
static func tri(img: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	polygon(img, [a, b, c], color)


## Poligono cheio (regra par-impar por varredura horizontal). Aceita qualquer
## numero de vertices em ordem; usado em bicos, nadadeiras, folhas e lascas.
static func polygon(img: Image, points: Array, color: Color) -> void:
	var count: int = points.size()
	if count < 3:
		return
	var min_y: float = float(points[0].y)
	var max_y: float = float(points[0].y)
	for p: Vector2 in points:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	for y in range(int(floor(min_y)), int(ceil(max_y)) + 1):
		var xs: Array[float] = []
		for i in count:
			var p0: Vector2 = points[i]
			var p1: Vector2 = points[(i + 1) % count]
			var y0: float = minf(p0.y, p1.y)
			var y1: float = maxf(p0.y, p1.y)
			var fy: float = float(y)
			if fy < y0 or fy > y1:
				continue
			if is_equal_approx(p0.y, p1.y):
				xs.append(p0.x)
				xs.append(p1.x)
				continue
			var t: float = (fy - p0.y) / (p1.y - p0.y)
			xs.append(p0.x + (p1.x - p0.x) * t)
		if xs.size() < 2:
			continue
		xs.sort()
		var i2: int = 0
		while i2 + 1 < xs.size():
			var x0: int = int(ceil(xs[i2]))
			var x1: int = int(floor(xs[i2 + 1]))
			for x in range(x0, x1 + 1):
				plot(img, x, y, color)
			i2 += 2


## Mascara branca de um poligono (recorte para luz/sombra dentro da forma).
static func mask_polygon(points: Array, size: int = SIZE) -> Image:
	var mask := new_image(size)
	polygon(mask, points, Color(1, 1, 1, 1))
	return mask


## Poligono pintado apenas dentro de `clip`.
static func polygon_in(img: Image, clip: Image, points: Array, color: Color) -> void:
	var mask: Image = mask_polygon(points, img.get_width())
	for y in img.get_height():
		for x in img.get_width():
			if mask.get_pixel(x, y).a > 0.0 and clip.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, color)


# ------------------------------------------------------------ linhas e curvas

## Segmento de reta com espessura em pixels (discos ao longo da reta).
static func line(img: Image, a: Vector2, b: Vector2, color: Color, thickness: float = 1.0) -> void:
	var length: float = maxf(1.0, a.distance_to(b))
	var steps: int = int(ceil(length * 2.0))
	var r: float = maxf(0.5, thickness * 0.5)
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		ellipse(img, p.x, p.y, r, r, color)


## Arco de elipse (angulos em graus, sentido horario na tela: 0=direita, 90=baixo).
static func arc(img: Image, cx: float, cy: float, rx: float, ry: float, deg0: float, deg1: float,
		color: Color, thickness: float = 1.4) -> void:
	var r: float = maxf(0.5, thickness * 0.5)
	var steps: int = int(maxf(2.0, absf(deg1 - deg0) * 0.5))
	for i in steps + 1:
		var deg: float = deg0 + (deg1 - deg0) * float(i) / float(steps)
		var rad: float = deg_to_rad(deg)
		ellipse(img, cx + cos(rad) * rx, cy + sin(rad) * ry, r, r, color)


## Arco de elipse pintado apenas dentro de `clip`.
static func arc_in(img: Image, clip: Image, cx: float, cy: float, rx: float, ry: float,
		deg0: float, deg1: float, color: Color, thickness: float = 1.4) -> void:
	var r: float = maxf(0.5, thickness * 0.5)
	var steps: int = int(maxf(2.0, absf(deg1 - deg0) * 0.5))
	for i in steps + 1:
		var deg: float = deg0 + (deg1 - deg0) * float(i) / float(steps)
		var rad: float = deg_to_rad(deg)
		var px: float = cx + cos(rad) * rx
		var py: float = cy + sin(rad) * ry
		for y in range(int(floor(py - r)), int(ceil(py + r)) + 1):
			for x in range(int(floor(px - r)), int(ceil(px + r)) + 1):
				if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
					continue
				if clip.get_pixel(x, y).a <= 0.0:
					continue
				var dx: float = float(x) - px
				var dy: float = float(y) - py
				if dx * dx + dy * dy <= r * r:
					img.set_pixel(x, y, color)


static func bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	return p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)


## Tubo afunilado ao longo de uma bezier: disco `r0` na base -> `r1` na ponta.
## Devolve a ponta para quem quiser pendurar brilho/floco nela.
static func bezier_tube(img: Image, p0: Vector2, p1: Vector2, p2: Vector2, r0: float, r1: float,
		color: Color, steps: int = 14) -> Vector2:
	var tip: Vector2 = p2
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var p: Vector2 = bezier(p0, p1, p2, t)
		var r: float = r0 + (r1 - r0) * t
		ellipse(img, p.x, p.y, r, r, color)
		tip = p
	return tip


# ----------------------------------------------------------------- contorno

## Contorno de 1 px em volta de tudo que esta' opaco (mesma regra do Varkhan:
## tambem contorna buracos internos). Usado quando a silhueta e' toda cheia.
static func add_outline(img: Image, color: Color) -> void:
	var width: int = img.get_width()
	var height: int = img.get_height()
	var to_paint: Array[Vector2i] = []
	for y in height:
		for x in width:
			if img.get_pixel(x, y).a > 0.0:
				continue
			if _has_opaque_neighbour(img, x, y):
				to_paint.append(Vector2i(x, y))
	for p in to_paint:
		img.set_pixel(p.x, p.y, color)


## Contorno so' na borda externa da silhueta: pixels transparentes alcancaveis
## a partir da moldura do quadro (inundacao 4-vizinhos). Janelas internas
## (alpha 0 cercado de corpo) continuam transparentes -> leitura de corpo
## translucido/oco sem virar buraco preenchido de tinta.
static func add_outline_external(img: Image, color: Color) -> void:
	var width: int = img.get_width()
	var height: int = img.get_height()
	var outside: PackedByteArray = PackedByteArray()
	outside.resize(width * height)
	outside.fill(0)
	var queue: Array[Vector2i] = []
	for x in width:
		_seed_outside(img, outside, queue, x, 0)
		_seed_outside(img, outside, queue, x, height - 1)
	for y in height:
		_seed_outside(img, outside, queue, 0, y)
		_seed_outside(img, outside, queue, width - 1, y)
	var head: int = 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_seed_outside(img, outside, queue, p.x + offset.x, p.y + offset.y)
	var to_paint: Array[Vector2i] = []
	for y in height:
		for x in width:
			if img.get_pixel(x, y).a > 0.0:
				continue
			if outside[y * width + x] == 0:
				continue
			if _has_opaque_neighbour(img, x, y):
				to_paint.append(Vector2i(x, y))
	for p in to_paint:
		img.set_pixel(p.x, p.y, color)


static func _seed_outside(img: Image, outside: PackedByteArray, queue: Array[Vector2i],
		x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	if img.get_pixel(x, y).a > 0.0:
		return
	var index: int = y * img.get_width() + x
	if outside[index] != 0:
		return
	outside[index] = 1
	queue.append(Vector2i(x, y))


static func _has_opaque_neighbour(img: Image, x: int, y: int) -> bool:
	for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var nx: int = x + offset.x
		var ny: int = y + offset.y
		if nx < 0 or ny < 0 or nx >= img.get_width() or ny >= img.get_height():
			continue
		if img.get_pixel(nx, ny).a > 0.0:
			return true
	return false


# --------------------------------------------------------------------- ruido

## Hash deterministico (sem RNG): posicao de fagulhas, gotas, lascas e manchas.
static func hash(x: int, y: int, seed_value: int) -> int:
	var value: int = x * 374761393 + y * 668265263 + seed_value * 1274126177
	value = (value ^ (value >> 13)) * 1274126177
	value = value ^ (value >> 16)
	return absi(value)




