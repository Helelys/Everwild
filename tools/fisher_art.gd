extends RefCounted
## Arte do pescador da praia e da gruta da ilha (2026-12-22), desenhada em
## codigo com as cores da paleta: cabana velha e quebrada, pier, barco, vara de
## pesca (2 quadros da boia), pedestal do Thalassor e a agua da gruta.
## Quem salva os PNGs (em res://art/beach/) e' tools/generate_beach.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")

const SHACK_SIZE := Vector2i(76, 66)
const PIER_SIZE := Vector2i(28, 120)
const BOAT_SIZE := Vector2i(26, 42)
const ROD_SIZE := Vector2i(26, 34)
const PEDESTAL_SIZE := Vector2i(24, 36)


static func _fill(img: Image, r: Rect2i, c: Color) -> void:
	img.fill_rect(r.intersection(Rect2i(Vector2i.ZERO, img.get_size())), c)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _line(img: Image, a: Vector2i, b: Vector2i, c: Color) -> void:
	var steps := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in steps + 1:
		var t := float(i) / float(maxi(1, steps))
		_px(img, roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)), c)


## Contorno escuro de 1 px em volta de tudo que e' opaco.
static func _outline(img: Image, c: Color) -> void:
	var copy := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			if copy.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(x, y) + d
				if n.x >= 0 and n.y >= 0 and n.x < img.get_width() and n.y < img.get_height() \
						and copy.get_pixel(n.x, n.y).a > 0.5:
					img.set_pixel(x, y, c)
					break


## Cabana velha do pescador: telhado afundado com buracos e uma tabua de
## remendo, paredes de tabuas tortas (uma faltando, outras quebradas embaixo),
## porta pendurada numa dobradica so', janela tapada com tabuas em X, rede de
## pesca na parede e musgo no pe'. Pe' no meio da borda de baixo.
static func shack() -> Image:
	var w := SHACK_SIZE.x
	var h := SHACK_SIZE.y
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	var wall_top := 28
	# Paredes: tabuas verticais de 6 px.
	var plank := 0
	for x0 in range(4, w - 4, 6):
		var shade := Palette.WOOD_MID if plank % 2 == 0 else Palette.WOOD_SHADE
		var bottom := h - 1
		if plank == 9:
			plank += 1
			continue  # tabua que caiu: so' o escuro de dentro
		if plank in [2, 6, 10]:
			bottom -= rng.randi_range(3, 6)  # quebrada embaixo
		_fill(img, Rect2i(x0, wall_top, 6, bottom - wall_top + 1), shade)
		_fill(img, Rect2i(x0, wall_top, 1, bottom - wall_top + 1), Palette.WOOD_LIGHT if plank % 2 == 0 else Palette.WOOD_MID)
		_fill(img, Rect2i(x0 + 5, wall_top, 1, bottom - wall_top + 1), Palette.WOOD_DEEP)
		# Pregos e veios.
		_px(img, x0 + 2, wall_top + 3, Palette.WOOD_DEEP)
		_px(img, x0 + 2, h - 6, Palette.WOOD_DEEP)
		for k in 2:
			var vy := rng.randi_range(wall_top + 6, h - 8)
			_line(img, Vector2i(x0 + 2, vy), Vector2i(x0 + 3, vy + 3), Palette.WOOD_SHADE if plank % 2 == 0 else Palette.WOOD_DEEP)
		plank += 1
	# Buraco da tabua que caiu.
	_fill(img, Rect2i(4 + 9 * 6, wall_top + 2, 6, h - wall_top - 2), Palette.INK_DARK)
	# Uma tabua torta pregada por cima do buraco, na diagonal.
	for i in 5:
		_line(img, Vector2i(4 + 9 * 6 - 2 + i, wall_top + 8), Vector2i(4 + 9 * 6 + 4 + i, h - 10), Palette.WOOD_LIGHT if i < 2 else Palette.WOOD_MID)
	# Porta escura, com a folha pendurada para fora.
	var door := Rect2i(14, 40, 13, h - 40)
	_fill(img, door, Palette.INK_DARK)
	for y in range(door.position.y, h):
		var lean := (y - door.position.y) / 5
		_fill(img, Rect2i(door.end.x - 1 + lean, y, 5, 1), Palette.WOOD_SHADE)
		_px(img, door.end.x - 1 + lean, y, Palette.WOOD_LIGHT)
	_px(img, door.end.x + 1, door.position.y + 3, Palette.ROCK_MID)  # dobradica
	# Janela tapada com tabuas em X.
	var window := Rect2i(44, 38, 14, 11)
	_fill(img, window, Palette.INK_DARK)
	_fill(img, Rect2i(window.position.x - 1, window.position.y - 1, window.size.x + 2, 1), Palette.WOOD_DEEP)
	_fill(img, Rect2i(window.position.x - 1, window.end.y, window.size.x + 2, 1), Palette.WOOD_DEEP)
	for i in 2:
		_line(img, window.position + Vector2i(0, i), window.end - Vector2i(1, 2 - i), Palette.WOOD_LIGHT)
		_line(img, Vector2i(window.position.x, window.end.y - 1 - i), Vector2i(window.end.x - 1, window.position.y + i), Palette.WOOD_MID)
	# Rede de pesca pendurada na parede da direita.
	for y in range(36, 56, 3):
		_line(img, Vector2i(61, y), Vector2i(70, y + 2), Palette.ROCK_LIGHT)
	for x in range(61, 71, 3):
		_line(img, Vector2i(x, 35), Vector2i(x + 1, 57), Palette.ROCK_LIGHT)
	# Musgo no pe' das tabuas.
	for x in range(4, w - 4):
		if rng.randf() < 0.45 and img.get_pixel(x, h - 1).a > 0.5:
			_px(img, x, h - 1, Palette.WOOD_MOSS_MID)
			if rng.randf() < 0.5:
				_px(img, x, h - 2, Palette.WOOD_MOSS_LIGHT)
	# Telhado: tabuas na horizontal, afundado no meio, com beiral.
	for y in wall_top + 2:
		var row := y / 4
		for x in w:
			var sag := int(round(3.0 * sin(PI * float(x) / float(w))))
			if y < 4 - sag / 2 or y > wall_top + 1 + sag:
				continue
			var c := Palette.WOOD_SHADE if row % 2 == 0 else Palette.WOOD_DEEP.lerp(Palette.WOOD_SHADE, 0.6)
			if y % 4 == 0:
				c = Palette.WOOD_DEEP
			if y == wall_top + 1 + sag:
				c = Palette.WOOD_DEEP
			img.set_pixel(x, y, c)
	# Buracos no telhado (escuro de dentro) com bordas lascadas.
	for hole: Rect2i in [Rect2i(9, 8, 13, 8), Rect2i(43, 13, 10, 7), Rect2i(57, 5, 8, 5), Rect2i(30, 23, 6, 4)]:
		for y in range(hole.position.y, hole.end.y):
			for x in range(hole.position.x, hole.end.x):
				var edge := x == hole.position.x or x == hole.end.x - 1 or y == hole.position.y or y == hole.end.y - 1
				if not edge or rng.randf() < 0.5:
					img.set_pixel(x, y, Palette.INK_DARK)
	# Canto do telhado que caiu (em cima, a' direita).
	for y in 12:
		for x in range(w - 16, w):
			if y < (x - (w - 16)) * 3 / 4:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	# Remendo: uma tabua clara pregada torta.
	for i in 3:
		_line(img, Vector2i(26, 18 + i), Vector2i(42, 15 + i), Palette.WOOD_LIGHT if i == 0 else Palette.WOOD_MID)
	_px(img, 27, 19, Palette.ROCK_MID)
	_px(img, 41, 16, Palette.ROCK_MID)
	_outline(img, Palette.INK_DARK)
	return img


## Pier de tabuas (de cima), com duas tabuas faltando e as estacas dos lados.
static func pier() -> Image:
	var img := Image.create(PIER_SIZE.x, PIER_SIZE.y, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var missing := [9, 20]
	for row in PIER_SIZE.y / 5:
		var y := row * 5
		if row in missing:
			# Tabua que soltou: so' a metade da esquerda ficou.
			_fill(img, Rect2i(3, y, 9, 4), Palette.WOOD_SHADE)
			continue
		var shift := rng.randi_range(-1, 1)
		var c := Palette.WOOD_MID if row % 2 == 0 else Palette.WOOD_LIGHT
		_fill(img, Rect2i(3 + shift, y, PIER_SIZE.x - 6, 4), c)
		_fill(img, Rect2i(3 + shift, y + 3, PIER_SIZE.x - 6, 1), Palette.WOOD_SHADE)
		_px(img, 5 + shift, y + 1, Palette.WOOD_DEEP)
		_px(img, PIER_SIZE.x - 6 + shift, y + 1, Palette.WOOD_DEEP)
	for y in range(6, PIER_SIZE.y - 2, 26):
		for x: int in [0, PIER_SIZE.x - 4]:
			_fill(img, Rect2i(x, y, 4, 5), Palette.WOOD_DEEP)
			_fill(img, Rect2i(x + 1, y, 2, 1), Palette.WOOD_SHADE)
	_outline(img, Palette.INK_DARK)
	return img


## Barco a remo (de cima), proa para baixo, dois bancos e um remo de cada lado.
static func boat() -> Image:
	var img := Image.create(BOAT_SIZE.x, BOAT_SIZE.y, false, Image.FORMAT_RGBA8)
	var c := Vector2(BOAT_SIZE.x / 2.0, BOAT_SIZE.y / 2.0 - 2.0)
	for y in BOAT_SIZE.y:
		for x in BOAT_SIZE.x:
			var d := Vector2(x + 0.5 - c.x, y + 0.5 - c.y)
			var ry := 18.0 if d.y < 0 else 21.0
			var rx := 10.0 * (1.0 - maxf(0.0, d.y / ry) * 0.55)
			var r := (d.x / rx) * (d.x / rx) + (d.y / ry) * (d.y / ry)
			if r > 1.0:
				continue
			var col := Palette.WOOD_MID if int(d.x + 20) % 4 != 0 else Palette.WOOD_SHADE
			if r > 0.62:
				col = Palette.WOOD_DEEP if d.x > 0 else Palette.WOOD_SHADE
			img.set_pixel(x, y, col)
	for y: int in [12, 24]:
		_fill(img, Rect2i(5, y, BOAT_SIZE.x - 10, 3), Palette.WOOD_LIGHT)
		_fill(img, Rect2i(5, y + 2, BOAT_SIZE.x - 10, 1), Palette.WOOD_SHADE)
	_line(img, Vector2i(2, 9), Vector2i(0, 22), Palette.WOOD_LIGHT)
	_line(img, Vector2i(BOAT_SIZE.x - 3, 9), Vector2i(BOAT_SIZE.x - 1, 22), Palette.WOOD_LIGHT)
	_outline(img, Palette.INK_DARK)
	return img


## Vara de pesca com a linha e a boia: 2 quadros (a boia sobe e desce).
static func rod_frames() -> Array[Image]:
	var out: Array[Image] = []
	for f in 2:
		var img := Image.create(ROD_SIZE.x, ROD_SIZE.y, false, Image.FORMAT_RGBA8)
		_line(img, Vector2i(1, 1), Vector2i(18, 12), Palette.BARK_BROWN)
		_line(img, Vector2i(1, 2), Vector2i(6, 5), Palette.WOOD_DEEP)
		var bob := Vector2i(21, 27 + f)
		_line(img, Vector2i(18, 12), bob + Vector2i(0, -2), Palette.ROCK_LIGHT)
		_px(img, bob.x, bob.y - 1, Palette.RUBY_BODY)
		_px(img, bob.x + 1, bob.y - 1, Palette.RUBY_SHADE)
		_px(img, bob.x, bob.y, Palette.PETAL_WHITE)
		_px(img, bob.x + 1, bob.y, Palette.PETAL_WHITE)
		if f == 1:
			for x in range(bob.x - 3, bob.x + 5):
				_px(img, x, bob.y + 2, Palette.WET_GLINT)
		out.append(img)
	return out


## Pedestal de pedra da gruta com a esfera das mares no alto.
static func pedestal() -> Image:
	var w := PEDESTAL_SIZE.x
	var h := PEDESTAL_SIZE.y
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	_fill(img, Rect2i(1, h - 6, w - 2, 6), Palette.ROCK_DARK)
	_fill(img, Rect2i(1, h - 6, w - 2, 1), Palette.ROCK_MID)
	_fill(img, Rect2i(6, 14, w - 12, h - 20), Palette.ROCK_MID)
	_fill(img, Rect2i(6, 14, 2, h - 20), Palette.ROCK_LIGHT)
	_fill(img, Rect2i(w - 8, 14, 2, h - 20), Palette.ROCK_DARK)
	# Ondas entalhadas no pilar.
	for y: int in [19, 24]:
		for x in range(8, w - 8):
			_px(img, x, y + (1 if (x / 2) % 2 == 0 else 0), Palette.ROCK_SLATE_DEEP)
	_fill(img, Rect2i(3, 11, w - 6, 4), Palette.ROCK_LIGHT)
	_fill(img, Rect2i(3, 14, w - 6, 1), Palette.ROCK_DARK)
	# Esfera.
	var c := Vector2(w / 2.0, 6.0)
	for y in 12:
		for x in w:
			var d := Vector2(x + 0.5, y + 0.5) - c
			if d.length() <= 5.2:
				var col := Palette.TITLE_WATER
				if d.x + d.y < -2.5:
					col = Palette.ELEM_WATER
				if d.x + d.y > 3.0:
					col = Palette.TITLE_WATER_DARK
				img.set_pixel(x, y, col)
	_px(img, int(c.x) - 2, 3, Palette.PETAL_WHITE)
	_px(img, int(c.x) - 1, 3, Palette.PETAL_WHITE)
	_outline(img, Palette.INK_DARK)
	return img
