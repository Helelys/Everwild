extends RefCounted
## Arte da tela inicial (2026-12-20): crepusculo mistico sobre o vale do
## Everwild. Cada camada e' um PNG de 640x360 (ou uma peca menor) desenhado
## em pixel art so' com cores da Palette; o movimento (nuvens, aurora,
## cachoeira, Rubi de Alma, particulas) fica em scripts/ui/menu_backdrop.gd.
##
## Camadas, de tras para frente: ceu (faixas com dither ordenado, estrelas e
## lua), aurora, montanhas distantes com neve, colinas com pinheiros, o
## penhasco do santuario (pilares de pedra onde o Rubi de Alma flutua) com a
## fenda da cachoeira, o lago com o reflexo da lua, e a frente (chao, pedra dos
## Lumons, arvore grande, cerca, flores e lanterna). Mais: nuvens, o Rubi,
## o brilho, a faixa da cachoeira, o logotipo, os botoes e os icones.
## Deterministico (sementes fixas).

const Palette := preload("res://scripts/art/palette.gd")
const TitleLayout := preload("res://scripts/ui/title_layout.gd")

const W := 640
const H := 360
const OUT_DIR := "res://assets/ui/title/"
const LAKE_TOP := 276
const LAKE_BOTTOM := 324
const CLIFF_LEFT := 336
const CLIFF_RIGHT := 600
const CLIFF_TOP := 148
const FALL_X := 446
const FALL_W := 14
const SHRINE := Vector2i(492, 148)
const MOON := Vector2i(404, 54)
const MOON_R := 19

const BAYER := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


# ------------------------------------------------------------------ util

static func _new(w: int, h: int) -> Image:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(img, xx, yy, c)


static func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in range(floori(cy - r), ceili(cy + r) + 1):
		for x in range(floori(cx - r), ceili(cx + r) + 1):
			if Vector2(x + 0.5 - cx, y + 0.5 - cy).length() <= r:
				_px(img, x, y, c)


static func _dither(x: int, y: int, t: float) -> bool:
	return t * 16.0 > float(BAYER[y % 4][x % 4]) + 0.5


## Cor de uma rampa continua `stops` em `t` (0..1) com dither ordenado.
static func _ramp(stops: Array, t: float, x: int, y: int) -> Color:
	var f := clampf(t, 0.0, 0.9999) * float(stops.size() - 1)
	var i := floori(f)
	return stops[i + 1] if _dither(x, y, f - float(i)) else stops[i]


static func _alpha(c: Color, a: float) -> Color:
	var out := c
	out.a = a
	return out


static func _outline(img: Image, c: Color) -> void:
	var src := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height() \
						and src.get_pixelv(p).a > 0.5:
					img.set_pixel(x, y, c)
					break


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


# ------------------------------------------------------------------ ceu

static func sky() -> Image:
	var img := _new(W, H)
	var stops := [Palette.TITLE_SKY_TOP, Palette.TITLE_SKY_HIGH, Palette.TITLE_SKY_MID, Palette.TITLE_SKY_LOW,
		Palette.TITLE_HORIZON, Palette.TITLE_HORIZON_GLOW]
	for y in H:
		var t := clampf(float(y) / 250.0, 0.0, 1.0)
		t = pow(t, 1.25)
		for x in W:
			img.set_pixel(x, y, _ramp(stops, t, x, y))
	# Estrelas fixas (as que piscam sao desenhadas no jogo).
	var rng := _rng(11)
	for i in 170:
		var x := rng.randi_range(0, W - 1)
		var y := rng.randi_range(0, 175)
		var c: Color = Palette.BLUEBELL_LIGHT if rng.randf() < 0.7 else Palette.TITLE_SNOW
		if y > 120 and rng.randf() < 0.6:
			continue
		_px(img, x, y, c)
	for i in 14:
		var x := rng.randi_range(8, W - 8)
		var y := rng.randi_range(6, 120)
		_px(img, x, y, Palette.PETAL_WHITE)
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_px(img, x + d.x, y + d.y, Palette.BLUEBELL_LIGHT)
	_moon(img)
	return img


static func _moon(img: Image) -> void:
	var c := Vector2(MOON)
	# Halo com dither em volta.
	for y in range(MOON.y - MOON_R - 12, MOON.y + MOON_R + 13):
		for x in range(MOON.x - MOON_R - 12, MOON.x + MOON_R + 13):
			var d := Vector2(x, y).distance_to(c)
			if d > MOON_R and d < MOON_R + 12:
				var t := 1.0 - (d - MOON_R) / 12.0
				if _dither(x, y, t * 0.55):
					_px(img, x, y, Palette.TITLE_SKY_LOW if d > MOON_R + 5 else Palette.TITLE_MOUNT_FAR_LIGHT)
	for y in range(MOON.y - MOON_R, MOON.y + MOON_R + 1):
		for x in range(MOON.x - MOON_R, MOON.x + MOON_R + 1):
			var v := Vector2(x + 0.5, y + 0.5) - c
			if v.length() > MOON_R:
				continue
			# Luz de cima-esquerda: borda clara, lado de baixo-direita sombreado.
			var lit := v.normalized().dot(Vector2(-0.7, -0.7))
			var col: Color = Palette.TITLE_SNOW
			if v.length() > MOON_R - 2.2 and lit > 0.2:
				col = Palette.PETAL_WHITE
			elif lit < -0.35 and v.length() > MOON_R * 0.45:
				col = Palette.BLUEBELL_LIGHT
			_px(img, x, y, col)
	for crater: Array in [[-6, -3, 3.2], [5, 4, 4.2], [-2, 8, 2.4], [7, -8, 2.0], [-9, 6, 1.6]]:
		_disc(img, MOON.x + crater[0], MOON.y + crater[1], crater[2], Palette.BLUEBELL_LIGHT)
		_px(img, MOON.x + crater[0] - 1, MOON.y + crater[1] - 1, Palette.TITLE_SNOW)


## Aurora: duas fitas ondulando no alto do ceu, com transparencia (a tela
## pulsa a opacidade desta camada).
static func aurora() -> Image:
	var img := _new(W, 200)
	for ribbon: Array in [[58.0, 26.0, 0.0, Palette.TITLE_AURORA, Palette.TITLE_AURORA_DIM],
			[104.0, 18.0, 2.1, Palette.TITLE_HORIZON_GLOW, Palette.TITLE_HORIZON]]:
		var base: float = ribbon[0]
		var height: float = ribbon[1]
		var phase: float = ribbon[2]
		for x in W:
			var fx := float(x)
			var cy := base + 16.0 * sin(fx / 71.0 + phase) + 7.0 * sin(fx / 23.0 + phase * 2.0)
			var h := height + 12.0 * sin(fx / 37.0 + phase) + 6.0 * sin(fx / 11.0)
			var strength := 0.55 + 0.45 * sin(fx / 53.0 + phase)
			if strength < 0.2:
				continue
			for k in int(h):
				var y := int(cy) - k
				var t := float(k) / h
				var a := (1.0 - t) * strength
				if not _dither(x, y, a * 1.3):
					continue
				var col: Color = ribbon[3] if t < 0.25 else ribbon[4]
				_px(img, x, y, _alpha(col, 0.35 + 0.5 * (1.0 - t)))
	return img


static func cloud(width: int, height: int, seed_value: int) -> Image:
	var img := _new(width, height)
	var rng := _rng(seed_value)
	var blobs := []
	for i in 7:
		var r := rng.randf_range(height * 0.22, height * 0.42)
		blobs.append(Vector3(rng.randf_range(r, width - r), height - r - rng.randf_range(0.0, height * 0.25), r))
	for y in height:
		for x in width:
			var inside := false
			var top_dist := 999.0
			for b: Vector3 in blobs:
				var d := Vector2(x, y).distance_to(Vector2(b.x, b.y))
				if d <= b.z:
					inside = true
					top_dist = minf(top_dist, (Vector2(b.x, b.y - b.z * 0.4)).distance_to(Vector2(x, y)) / b.z)
			if not inside:
				continue
			var col: Color = Palette.TITLE_HORIZON
			if top_dist < 0.55:
				col = Palette.TITLE_HORIZON_GLOW
			elif y > height * 0.72:
				col = Palette.TITLE_SKY_LOW
			_px(img, x, y, col)
	# Fundo reto e macio.
	for x in width:
		for y in range(height - 3, height):
			if img.get_pixel(x, y).a > 0.0 and _dither(x, y, 0.5):
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return img


# ------------------------------------------------------------- montanhas

static func _ridge_far(x: float) -> float:
	return 176.0 + 22.0 * sin(x / 57.0 + 0.7) + 14.0 * sin(x / 21.0 + 2.0) + 5.0 * sin(x / 7.3)


static func _ridge_mid(x: float) -> float:
	return 232.0 + 9.0 * sin(x / 43.0) + 5.0 * sin(x / 13.0 + 1.0)


static func landscape() -> Image:
	var img := _new(W, H)
	# 1) Cordilheira distante com neve nos picos.
	for x in W:
		var top := int(_ridge_far(x))
		var rising := _ridge_far(x) < _ridge_far(x - 1.0)
		for y in range(top, LAKE_TOP + 4):
			var col: Color = Palette.TITLE_MOUNT_FAR
			if rising and y < top + 14 and _dither(x, y, 1.0 - float(y - top) / 14.0):
				col = Palette.TITLE_MOUNT_FAR_LIGHT
			if top < 172 and y < top + 4 + int(3 * sin(x * 1.7)) and y < 170:
				col = Palette.TITLE_SNOW if rising or y == top else Palette.BLUEBELL_LIGHT
			_px(img, x, y, col)
	# Nevoa sobre o pe da cordilheira.
	for y in range(212, 236):
		for x in W:
			if img.get_pixel(x, y).a > 0.0 and _dither(x, y, float(y - 212) / 24.0 * 0.55):
				_px(img, x, y, Palette.TITLE_MOUNT_FAR_LIGHT)
	# 2) Colinas do meio com pinheiros.
	var rng := _rng(23)
	for x in W:
		var top := int(_ridge_mid(x))
		var rising := _ridge_mid(x) < _ridge_mid(x - 1.0)
		for y in range(top, LAKE_TOP + 4):
			var col: Color = Palette.TITLE_MOUNT_MID
			if rising and y < top + 6 and _dither(x, y, 0.6):
				col = Palette.TITLE_MOUNT_MID_LIGHT
			_px(img, x, y, col)
	var x0 := 2
	while x0 < W:
		var h := rng.randi_range(9, 20)
		var base := int(_ridge_mid(x0)) + rng.randi_range(2, 8)
		_pine(img, x0, base, h, rng.randf() < 0.5)
		x0 += rng.randi_range(5, 11)
	# 3) Penhasco do santuario.
	_cliff(img)
	# 4) Lago.
	_lake(img)
	return img


static func _pine(img: Image, x: int, base: int, h: int, light: bool) -> void:
	for k in h:
		var half := int(float(k) / float(h) * (h * 0.36)) + (1 if k % 3 == 2 else 0)
		var y := base - h + k
		for dx in range(-half, half + 1):
			var col: Color = Palette.PINE_DEEP
			if dx < 0 and light and dx > -half + 0:
				col = Palette.PINE_DARK
			_px(img, x + dx, y, col)
	_px(img, x, base, Palette.PINE_OUTLINE)


static func _cliff_top(x: float) -> float:
	return CLIFF_TOP + 6.0 * sin(x / 17.0) + 3.0 * sin(x / 5.0 + 1.0) + maxf(0.0, (CLIFF_LEFT + 70 - x)) * 1.7


static func _cliff(img: Image) -> void:
	var rng := _rng(31)
	for x in range(CLIFF_LEFT, CLIFF_RIGHT + 40):
		var top := int(_cliff_top(x))
		for y in range(top, LAKE_TOP + 2):
			var depth := y - top
			var col: Color = Palette.TITLE_MOUNT_MID_LIGHT
			# Estratos de rocha, iluminados pela esquerda.
			var band := (y + int(6 * sin(x / 23.0) + 2 * sin(x / 7.0))) % 19
			var block := int((x + (y / 19) * 11) / 27.0)
			if band == 0:
				col = Palette.ROCK_OUTLINE
			elif band == 1 or (band == 2 and _dither(x, y, 0.5)):
				col = Palette.TITLE_MOUNT_MID
			elif (x + (y / 19) * 11) % 27 == 0:
				col = Palette.TITLE_MOUNT_MID
			elif block % 3 == 0 and band > 12 and _dither(x, y, 0.35):
				col = Palette.TITLE_MOUNT_MID
			elif band < 6 and _dither(x, y, 0.4):
				col = Palette.TITLE_MOUNT_FAR_LIGHT
			if depth < 6:
				col = Palette.FOREST_MOSS_LIGHT if depth < 2 else Palette.FOREST_MOSS_BASE
			elif depth < 9 and _dither(x, y, 0.5):
				col = Palette.FOREST_MOSS_DARK
			# Fenda da cachoeira: rocha mais escura atras da agua.
			if x >= FALL_X - 2 and x < FALL_X + FALL_W + 2 and depth >= 2:
				col = Palette.ROCK_OUTLINE if _dither(x, y, 0.6) else Palette.TITLE_MOUNT_MID
			_px(img, x, y, col)
	# Rachaduras.
	for i in 9:
		var cx := rng.randi_range(CLIFF_LEFT + 12, CLIFF_RIGHT)
		if absi(cx - FALL_X - FALL_W / 2) < 14:
			continue
		var cy := int(_cliff_top(cx)) + rng.randi_range(14, 40)
		for k in rng.randi_range(8, 26):
			_px(img, cx + int(k * 0.3 * sin(k)), cy + k, Palette.ROCK_OUTLINE)
	# Arvoredo no topo (silhuetas) e os pilares do santuario.
	for i in 16:
		var px := rng.randi_range(CLIFF_LEFT + 20, CLIFF_RIGHT + 30)
		if absi(px - SHRINE.x) < 30 or absi(px - FALL_X - FALL_W / 2) < 12:
			continue
		_pine(img, px, int(_cliff_top(px)) + 2, rng.randi_range(12, 22), true)
	for side: int in [-1, 1]:
		var pxl := SHRINE.x + side * 19
		var base := int(_cliff_top(pxl)) + 2
		_rect(img, pxl - 3, base - 30, 7, 30, Palette.ROCK_MID)
		_rect(img, pxl - 3, base - 30, 2, 30, Palette.ROCK_LIGHT)
		_rect(img, pxl + 2, base - 30, 2, 30, Palette.ROCK_DARK)
		_rect(img, pxl - 5, base - 33, 11, 3, Palette.ROCK_LIGHT)
		_rect(img, pxl - 5, base - 31, 11, 1, Palette.ROCK_DARK)
		_rect(img, pxl - 4, base - 2, 9, 2, Palette.ROCK_DARK)
		# Runas que brilham com a luz do Rubi.
		for k in [8, 16, 22]:
			_px(img, pxl, base - 30 + k, Palette.RUBY_LIGHT)
	_rect(img, SHRINE.x - 14, int(_cliff_top(SHRINE.x)) - 1, 29, 3, Palette.ROCK_LIGHT)
	_rect(img, SHRINE.x - 14, int(_cliff_top(SHRINE.x)) + 2, 29, 1, Palette.ROCK_DARK)


static func _lake(img: Image) -> void:
	var rng := _rng(41)
	for y in range(LAKE_TOP, LAKE_BOTTOM):
		var t := float(y - LAKE_TOP) / float(LAKE_BOTTOM - LAKE_TOP)
		for x in W:
			var col: Color = Palette.TITLE_WATER if not _dither(x, y, t) else Palette.TITLE_WATER_DARK
			if y == LAKE_TOP:
				col = Palette.TITLE_MOUNT_MID_LIGHT
			_px(img, x, y, col)
	# Brilhos horizontais e o reflexo da lua.
	for i in 70:
		var y := rng.randi_range(LAKE_TOP + 2, LAKE_BOTTOM - 2)
		var x := rng.randi_range(0, W - 12)
		var len := rng.randi_range(3, 10)
		_rect(img, x, y, len, 1, Palette.WET_GLINT if rng.randf() < 0.6 else Palette.TITLE_SKY_LOW)
	for y in range(LAKE_TOP + 2, LAKE_BOTTOM - 1, 2):
		var len := 14 - (y - LAKE_TOP) / 3
		var off := rng.randi_range(-2, 2)
		_rect(img, MOON.x - len / 2 + off, y, len, 1, Palette.TITLE_SNOW if y < LAKE_TOP + 14 else Palette.WET_GLINT)
	# Espuma no pe da cachoeira.
	for i in 40:
		var x := FALL_X + rng.randi_range(-8, FALL_W + 8)
		var y := LAKE_TOP + rng.randi_range(0, 6)
		_px(img, x, y, Palette.PETAL_WHITE if rng.randf() < 0.6 else Palette.WET_GLINT)


## Faixa da cachoeira (repete na vertical; a tela rola a textura).
static func waterfall() -> Image:
	var img := _new(FALL_W, 64)
	for y in 64:
		for x in FALL_W:
			var col: Color = Palette.TITLE_WATER
			var stripe := (x * 5 + y * 2) % 13
			if stripe < 2:
				col = Palette.ELEM_WATER
			elif stripe < 3:
				col = Palette.PETAL_WHITE
			elif x == 0 or x == FALL_W - 1:
				col = Palette.TITLE_WATER_DARK
			elif (x + y) % 7 == 0:
				col = Palette.WET_GLINT
			img.set_pixel(x, y, col)
	return img


# ---------------------------------------------------------------- frente

static func foreground() -> Image:
	var img := _new(W, H)
	var rng := _rng(53)
	# Margem e chao de grama.
	for x in W:
		var top := int(TitleLayout.ground_top(x))
		for y in range(top - 6, top):
			if _dither(x, y, float(y - top + 6) / 6.0):
				_px(img, x, y, Palette.DIRT_DARK if y > top - 3 else Palette.ROCK_DARK)
		for y in range(top, H):
			var col: Color = Palette.LEAF_MID
			if y < top + 2:
				col = Palette.LEAF_LIGHT
			elif y > top + 18 and _dither(x, y, float(y - top - 18) / 24.0):
				col = Palette.LEAF_DARK
			_px(img, x, y, col)
	# Tufos de capim na borda.
	for i in 120:
		var x := rng.randi_range(0, W - 1)
		var top := int(TitleLayout.ground_top(x))
		var h := rng.randi_range(2, 6)
		for k in h:
			_px(img, x + (1 if k > h - 2 else 0), top - k, Palette.LEAF_LIGHT if k > 0 else Palette.LEAF_MID)
	# Pedrinhas meio enterradas na frente do morrinho dos Lumons.
	_mound_stones(img, rng)
	# Arvore grande a direita, com a lanterna no galho.
	_tree(img, rng)
	# Cerca e flores a esquerda.
	_fence(img)
	for i in 70:
		var x := rng.randi_range(0, W - 1)
		var y := rng.randi_range(326, H - 4)
		_flower(img, x, y, rng.randi_range(0, 3))
	return img


static func _mound_stones(img: Image, rng: RandomNumberGenerator) -> void:
	for i in 9:
		var cx := rng.randi_range(400, W - 50)
		var cy := int(TitleLayout.ground_top(cx)) + rng.randi_range(22, 44)
		var r := rng.randf_range(2.5, 4.5)
		for y in range(int(cy - r), int(cy + r) + 1):
			for x in range(int(cx - r * 1.4), int(cx + r * 1.4) + 1):
				var v := Vector2((x - cx) / 1.4, y - cy)
				if v.length() > r:
					continue
				var col: Color = Palette.ROCK_MID
				if v.y < -r * 0.3:
					col = Palette.ROCK_LIGHT
				elif v.y > r * 0.4:
					col = Palette.ROCK_DARK
				_px(img, x, y, col)
		for x in range(int(cx - r * 1.4), int(cx + r * 1.4) + 1):
			_px(img, x, int(cy + r) + 1, Palette.LEAF_DARK)

static func _tree(img: Image, rng: RandomNumberGenerator) -> void:
	# Tronco grosso na borda direita, curvado.
	for y in range(96, 316):
		var cx := 612 + int(4 * sin(y / 31.0))
		var half := 13 + int(maxf(0.0, y - 290) * 0.6)
		for x in range(cx - half, cx + half + 6):
			var u := float(x - (cx - half)) / float(half * 2 + 6)
			var col: Color = Palette.TRUNK
			if u < 0.18:
				col = Palette.TRUNK_LIGHT
			elif u > 0.7:
				col = Palette.TRUNK_DARK
			if (y + int(u * 9)) % 9 == 0 and u > 0.25:
				col = Palette.TRUNK_DARK
			_px(img, x, y, col)
		_px(img, cx - half - 1, y, Palette.INK_DARK)
	# Galho com a lanterna.
	for k in 44:
		var x := 600 - k
		var y := 168 - int(k * 0.35)
		_rect(img, x, y, 1, 4, Palette.TRUNK_DARK if k % 5 == 0 else Palette.TRUNK)
		_px(img, x, y - 1, Palette.INK_DARK)
		_px(img, x, y + 4, Palette.INK_DARK)
	_lantern(img, 562, 160)
	# Copa: muitas bolhas de folhas com luz da lua na borda de cima-esquerda.
	var blobs: Array = []
	for i in 22:
		blobs.append(Vector3(rng.randf_range(540, 650), rng.randf_range(-10, 110), rng.randf_range(16, 32)))
	for y in range(0, 140):
		for x in range(500, W):
			var hit := -1.0
			for b: Vector3 in blobs:
				var d := Vector2(x, y).distance_to(Vector2(b.x, b.y))
				if d <= b.z:
					hit = maxf(hit, Vector2(-0.7, -0.7).dot((Vector2(x, y) - Vector2(b.x, b.y)) / b.z))
			if hit < -0.5 and hit == -1.0:
				continue
			if hit == -1.0:
				continue
			var col: Color = Palette.FOREST_LEAF_MID
			if hit > 0.55:
				col = Palette.FOREST_LEAF_HIGHLIGHT if _dither(x, y, 0.5) else Palette.FOREST_LEAF_LIGHT
			elif hit > 0.2:
				col = Palette.FOREST_LEAF_LIGHT if _dither(x, y, 0.5) else Palette.FOREST_LEAF_MID
			elif hit < -0.45:
				col = Palette.FOREST_LEAF_DEEP
			elif hit < -0.1:
				col = Palette.FOREST_LEAF_DARK
			_px(img, x, y, col)
	# Folhas penduradas.
	for i in 26:
		var x := rng.randi_range(512, W - 1)
		var y := 0
		for yy in range(139, 0, -1):
			if img.get_pixel(x, yy).a > 0.0 and img.get_pixel(x, yy) != Palette.TRUNK:
				y = yy
				break
		if y == 0:
			continue
		for k in rng.randi_range(2, 8):
			_px(img, x, y + k, Palette.FOREST_LEAF_DARK if k % 2 == 0 else Palette.FOREST_LEAF_MID)


static func _lantern(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, 1, 6, Palette.INK_DARK)
	_rect(img, x - 4, y + 6, 9, 2, Palette.WOOD_DEEP)
	_rect(img, x - 3, y + 8, 7, 9, Palette.GOLD_BRIGHT)
	_rect(img, x - 1, y + 9, 3, 6, Palette.PETAL_WHITE)
	_rect(img, x - 3, y + 8, 1, 9, Palette.WOOD_SHADE)
	_rect(img, x + 3, y + 8, 1, 9, Palette.WOOD_SHADE)
	_rect(img, x - 4, y + 17, 9, 2, Palette.WOOD_DEEP)



static func _fence(img: Image) -> void:
	for post: int in [10, 46, 82]:
		var top := 292 + (post / 20)
		_rect(img, post, top, 6, 50, Palette.WOOD_MID)
		_rect(img, post, top, 2, 50, Palette.WOOD_LIGHT)
		_rect(img, post + 5, top, 1, 50, Palette.WOOD_SHADE)
		_rect(img, post - 1, top - 2, 8, 2, Palette.WOOD_LIGHT)
		_rect(img, post - 1, top - 3, 8, 1, Palette.INK_DARK)
		_rect(img, post - 1, top, 1, 50, Palette.INK_DARK)
		_rect(img, post + 6, top, 1, 50, Palette.INK_DARK)
	for rail: int in [302, 318]:
		for x in range(0, 96):
			var y := rail + x / 24
			_rect(img, x, y, 1, 4, Palette.WOOD_MID if x % 9 != 0 else Palette.WOOD_SHADE)
			_px(img, x, y, Palette.WOOD_LIGHT)
			_px(img, x, y - 1, Palette.INK_DARK)
			_px(img, x, y + 4, Palette.INK_DARK)


static func _flower(img: Image, x: int, y: int, kind: int) -> void:
	var petal: Color = [Palette.FLOWER_PINK, Palette.FLOWER_YELLOW, Palette.BLUEBELL_MID, Palette.PETAL_WHITE][kind]
	var center: Color = [Palette.FLOWER_PINK_CENTER, Palette.FLOWER_YELLOW_CENTER, Palette.BLUEBELL_LIGHT,
		Palette.FLOWER_WHITE_CENTER][kind]
	_px(img, x, y + 1, Palette.STEM_GREEN)
	_px(img, x, y + 2, Palette.STEM_GREEN)
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		_px(img, x + d.x, y - 1 + d.y, petal)
	_px(img, x, y - 1, center)


# ---------------------------------------------------- Rubi de Alma e brilho

static func crystal() -> Image:
	var img := _new(26, 44)
	var cx := 12.5
	for y in range(1, 43):
		var t := float(y) / 42.0
		var half := (t / 0.34 if t < 0.34 else (1.0 - t) / 0.66) * 10.5
		for x in range(1, 25):
			var dx := float(x) + 0.5 - cx
			if absf(dx) > half:
				continue
			var col: Color = Palette.RUBY_BODY
			if t < 0.34:
				col = Palette.RUBY_LIGHT if dx < 0 else Palette.RUBY_BODY
				if dx < -half + 2.5:
					col = Palette.RUBY_HIGHLIGHT
			else:
				col = Palette.RUBY_BODY if dx < 1.5 else Palette.RUBY_SHADE
				if dx < -half * 0.4:
					col = Palette.RUBY_LIGHT
			if absf(dx) < 0.6 and t > 0.34:
				col = Palette.RUBY_SHADE
			if y == int(0.34 * 42.0):
				col = Palette.RUBY_HIGHLIGHT
			_px(img, x, y, col)
	_px(img, 9, 8, Palette.PETAL_WHITE)
	_px(img, 8, 9, Palette.PETAL_WHITE)
	_px(img, 10, 7, Palette.RUBY_HIGHLIGHT)
	_outline(img, Palette.RUBY_SHADE)
	return img


## Brilho redondo e macio (aneis com dither, transparencia decrescente).
static func glow(radius: int, color: Color) -> Image:
	var size := radius * 2 + 1
	var img := _new(size, size)
	for y in size:
		for x in size:
			var d := Vector2(x - radius, y - radius).length() / float(radius)
			if d > 1.0:
				continue
			var a := pow(1.0 - d, 1.6)
			if not _dither(x, y, minf(1.0, a * 2.2)):
				continue
			_px(img, x, y, _alpha(color, 0.18 + 0.5 * a))
	return img


# ---------------------------------------------------------------- logotipo

const GLYPHS := {
	"E": ["######", "##....", "##....", "#####.", "##....", "##....", "######"],
	"V": ["##..##", "##..##", "##..##", "##..##", ".####.", ".####.", "..##.."],
	"R": ["#####.", "##..##", "##..##", "#####.", "##.##.", "##..##", "##..##"],
	"W": ["##....##", "##....##", "##.##.##", "##.##.##", "########", "###..###", "##....##"],
	"I": ["####", ".##.", ".##.", ".##.", ".##.", ".##.", "####"],
	"L": ["##....", "##....", "##....", "##....", "##....", "##....", "######"],
	"D": ["#####.", "##..##", "##..##", "##..##", "##..##", "##..##", "#####."],
}
const LOGO_SCALE := 5
const LOGO_GAP := 4


static func logo() -> Image:
	var word := "EVERWILD"
	var width := 0
	for ch in word:
		width += String(GLYPHS[ch][0]).length() * LOGO_SCALE + LOGO_GAP
	width -= LOGO_GAP
	var pad := 14
	var img := _new(width + pad * 2, 7 * LOGO_SCALE + 46)
	var letters := _new(img.get_width(), img.get_height())
	var x0 := pad
	var top := 26
	var i := 0
	for ch in word:
		var rows: Array = GLYPHS[ch]
		# Arco suave: as letras do meio sobem 3 px.
		var arc := int(round(-3.0 * sin(PI * (float(i) + 0.5) / float(word.length()))))
		for r in rows.size():
			var line: String = rows[r]
			for c in line.length():
				if line[c] != "#":
					continue
				for sy in LOGO_SCALE:
					for sx in LOGO_SCALE:
						var y := top + arc + r * LOGO_SCALE + sy
						var t := float(r * LOGO_SCALE + sy) / float(7 * LOGO_SCALE)
						var col: Color = Palette.GOLD
						if t < 0.18:
							col = Palette.GOLD_BRIGHT
						elif t < 0.42:
							col = Palette.GOLD_LIGHT if not _dither(x0 + c * LOGO_SCALE + sx, y, (t - 0.18) / 0.24) else Palette.GOLD
						elif t > 0.78:
							col = Palette.GOLD_AMBER if not _dither(x0 + c * LOGO_SCALE + sx, y, (t - 0.78) / 0.22) else Palette.GOLD_SHADE
						letters.set_pixel(x0 + c * LOGO_SCALE + sx, y, col)
		x0 += line_width(rows) * LOGO_SCALE + LOGO_GAP
		i += 1
	# Bisel: borda de baixo de cada traco mais escura, de cima mais clara.
	var bevel := letters.duplicate() as Image
	for y in range(1, letters.get_height() - 1):
		for x in letters.get_width():
			if letters.get_pixel(x, y).a == 0.0:
				continue
			if letters.get_pixel(x, y + 1).a == 0.0:
				bevel.set_pixel(x, y, Palette.GOLD_SHADE)
			elif letters.get_pixel(x, y - 1).a == 0.0:
				bevel.set_pixel(x, y, Palette.GOLD_BRIGHT)
	# Sombra projetada, contorno escuro e borda azul-noite.
	for y in img.get_height():
		for x in img.get_width():
			if y >= 4 and bevel.get_pixel(x, y - 4).a > 0.0:
				img.set_pixel(x, y, Palette.TITLE_BUTTON_EDGE)
	img.blend_rect(bevel, Rect2i(Vector2i.ZERO, bevel.get_size()), Vector2i.ZERO)
	_outline_around(img, bevel, Palette.INK_DARK)
	var ring := img.duplicate() as Image
	_outline(ring, Palette.TITLE_SKY_TOP)
	img = ring
	# Rubi no alto do W e folhas nas pontas.
	var gem := _new(13, 15)
	for y in 15:
		for x in 13:
			var dx := absf(x - 6.0)
			var lim := (y / 5.0 if y < 5 else (14.0 - y) / 9.0) * 6.0
			if dx <= lim:
				gem.set_pixel(x, y, Palette.RUBY_LIGHT if x < 6 and y < 7 else (Palette.RUBY_BODY if x < 8 else Palette.RUBY_SHADE))
	gem.set_pixel(4, 4, Palette.PETAL_WHITE)
	_outline(gem, Palette.INK_DARK)
	img.blend_rect(gem, Rect2i(0, 0, 13, 15), Vector2i(img.get_width() / 2 - 6, 4))
	_leaf_sprig(img, 2, top + 8, false)
	_leaf_sprig(img, img.get_width() - 15, top + 8, true)
	return img


static func line_width(rows: Array) -> int:
	return String(rows[0]).length()


static func _outline_around(img: Image, shape: Image, c: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if shape.get_pixel(x, y).a > 0.0:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
					Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var p := Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < shape.get_width() and p.y < shape.get_height() \
						and shape.get_pixelv(p).a > 0.0:
					img.set_pixel(x, y, c)
					break


static func _leaf_sprig(img: Image, x: int, y: int, flip: bool) -> void:
	var leaf := _new(14, 16)
	for i in 3:
		var cx := 4.0 + i * 3.0
		var cy := 4.0 + i * 4.0
		for yy in 16:
			for xx in 14:
				var v := Vector2(xx - cx, (yy - cy) * 1.6)
				if v.length() < 3.4:
					leaf.set_pixel(xx, yy, Palette.LEAF_LIGHT if xx < cx else Palette.LEAF_MID)
	for k in 12:
		leaf.set_pixel(clampi(3 + k, 0, 13), clampi(2 + k, 0, 15), Palette.LEAF_DARK)
	_outline(leaf, Palette.INK_DARK)
	if flip:
		leaf.flip_x()
	img.blend_rect(leaf, Rect2i(0, 0, 14, 16), Vector2i(x, y))


# ------------------------------------------------------- botoes e icones

const BUTTON_SIZE := Vector2i(32, 26)


## Placa do botao (9-patch: margens de 8 px): canto chanfrado, borda escura,
## friso dourado e losangos nas laterais.
static func button(state: StringName) -> Image:
	var img := _new(BUTTON_SIZE.x, BUTTON_SIZE.y)
	var fill: Color = Palette.TITLE_BUTTON
	var rim: Color = Palette.GOLD_SHADE
	var top_line: Color = Palette.TITLE_BUTTON_HOVER
	if state == &"hover":
		fill = Palette.TITLE_BUTTON_HOVER
		rim = Palette.GOLD_LIGHT
		top_line = Palette.TITLE_SKY_LOW
	elif state == &"disabled":
		fill = Palette.TITLE_BUTTON_EDGE
		rim = Palette.WOOD_SHADE
		top_line = Palette.TITLE_BUTTON
	var w := BUTTON_SIZE.x
	var h := BUTTON_SIZE.y
	for y in h:
		for x in w:
			var cut := 4
			var corner := mini(mini(x, w - 1 - x), cut) + mini(mini(y, h - 1 - y), cut)
			if corner < cut:
				continue
			var col: Color = fill
			if corner == cut:
				col = Palette.TITLE_BUTTON_EDGE
			elif corner == cut + 1 or corner == cut + 2 and (x < 2 or x > w - 3 or y < 2 or y > h - 3):
				col = Palette.TITLE_BUTTON_EDGE
			_px(img, x, y, col)
	# Friso dourado 2 px para dentro.
	for y in range(2, h - 2):
		for x in range(2, w - 2):
			var cut := 3
			var corner := mini(mini(x - 2, w - 3 - x), cut) + mini(mini(y - 2, h - 3 - y), cut)
			if corner == cut:
				_px(img, x, y, rim)
	_rect(img, 5, 4, w - 10, 1, top_line)
	_rect(img, 5, h - 5, w - 10, 1, Palette.TITLE_BUTTON_EDGE)
	# Losangos laterais.
	for sx in [4, w - 5]:
		for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			_px(img, sx + d.x, h / 2 + d.y, rim if d != Vector2i.ZERO else Palette.GOLD_BRIGHT)
	return img


static func icon(kind: StringName) -> Image:
	var img := _new(14, 14)
	match kind:
		&"new":
			# Broto: caule e duas folhas.
			_rect(img, 6, 6, 2, 7, Palette.STEM_GREEN)
			_disc(img, 4.0, 5.0, 3.0, Palette.LEAF_LIGHT)
			_disc(img, 10.0, 4.0, 3.2, Palette.LEAF_MID)
			_px(img, 3, 4, Palette.LEAF_HIGHLIGHT)
			_px(img, 9, 3, Palette.LEAF_LIGHT)
		&"continue":
			for y in range(2, 12):
				var half := 5 - absi(y - 7) if y != 7 else 5
				_rect(img, 4, y, maxi(1, 9 - absi(y - 7) * 2 + 1) - 1, 1, Palette.GOLD_LIGHT if y < 7 else Palette.GOLD)
			_px(img, 5, 4, Palette.GOLD_BRIGHT)
		&"options":
			_disc(img, 6.5, 6.5, 4.6, Palette.ROCK_MID)
			for d: Vector2i in [Vector2i(0, -6), Vector2i(0, 6), Vector2i(-6, 0), Vector2i(6, 0),
					Vector2i(-4, -4), Vector2i(4, 4), Vector2i(-4, 4), Vector2i(4, -4)]:
				_rect(img, 6 + d.x, 6 + d.y, 2, 2, Palette.ROCK_LIGHT if d.x <= 0 and d.y <= 0 else Palette.ROCK_MID)
			_disc(img, 6.5, 6.5, 1.8, Palette.TITLE_BUTTON)
			_px(img, 4, 4, Palette.ROCK_LIGHT)
		&"quit":
			# Porta de madeira entreaberta.
			_rect(img, 3, 1, 8, 12, Palette.WOOD_MID)
			_rect(img, 3, 1, 2, 12, Palette.WOOD_LIGHT)
			_rect(img, 9, 1, 2, 12, Palette.WOOD_SHADE)
			_rect(img, 5, 4, 3, 1, Palette.WOOD_SHADE)
			_rect(img, 5, 8, 3, 1, Palette.WOOD_SHADE)
			_px(img, 9, 7, Palette.GOLD_BRIGHT)
	_outline(img, Palette.INK_DARK)
	return img


## Seta dourada que aponta para o botao em foco.
static func pointer() -> Image:
	var img := _new(12, 11)
	for y in 11:
		var half := 5 - absi(y - 5)
		for x in range(0, half * 2 + 1):
			_px(img, x + 1, y, Palette.GOLD_LIGHT if y < 5 else Palette.GOLD)
	_rect(img, 1, 5, 9, 1, Palette.GOLD_BRIGHT)
	_outline(img, Palette.INK_DARK)
	return img
