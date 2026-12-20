extends RefCounted
## Grama V2 (2026-12-20): folhas finas de 1 px, de alturas variadas, com a base
## escura, o corpo medio, a parte de cima clara e a ponta mais clara ainda; as
## pontas curvam para o lado (inclinacao cresce com a altura). Usada pela grama
## do chao (marquinhas de folha no lugar dos pontinhos soltos), pelos tufos
## decorativos e pelo capim alto das manchas de encontro.
##
## Tudo emenda nos lados: folhas que passam da borda dao a volta (x % 16).
## Cores so' da paleta (Palette). Chamado por tools/generate_pixel_art.gd e
## por tools/generate_grass_v2.gd (que regrava so' estes tiles nos atlas).

const Palette := preload("res://scripts/art/palette.gd")
const T := 16


static func _hash(x: int, y: int, s: int) -> int:
	var n: int = x * 374761393 + y * 668265263 + s * 2147483647
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func _new_tile() -> Image:
	var img := Image.create_empty(T, T, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _plot(img: Image, x: int, y: int, c: Color) -> void:
	if y >= 0 and y < T:
		img.set_pixel(posmod(x, T), y, c)


## Uma folha de 1 px saindo de (x, base_y) para cima, com `height` px.
## `lean` e' quanto a ponta anda para o lado. `ramp` = [base, corpo, alto, ponta].
static func blade(img: Image, x: int, base_y: int, height: int, lean: int, ramp: Array) -> void:
	if height <= 0:
		return
	for j in height:
		var t: float = float(j) / float(height)
		var px: int = x + int(round(float(lean) * t * t))
		var c: Color = ramp[0]
		if j == height - 1:
			c = ramp[3]
		elif t >= 0.6:
			c = ramp[2]
		elif t >= 0.25:
			c = ramp[1]
		_plot(img, px, base_y - 1 - j, c)


## Grama do chao: fundo liso com poucas marquinhas de folha (pares de 2-3 px
## em "v", luz no alto) e uma sombra de 1 px no pe', em vez de pontinhos.
static func ground(variant: int, base: Color, light: Color, dark: Color, highlight: Color) -> Image:
	var img := _new_tile()
	img.fill(base)
	var marks: int = 3 + _hash(variant, 1, 401) % 2
	for i in marks:
		var x: int = (i * 5 + _hash(i, variant, 403) % 4) % T
		var y: int = 4 + _hash(variant, i, 409) % 11
		var h: int = 2 + _hash(i, i + variant, 419) % 2
		_plot(img, x, y, dark)
		blade(img, x, y, h, -1, [light, light, light, highlight if i == 0 else light])
		blade(img, x + 1, y, h - 1, 1, [light, light, light, light])
	return img


## Tufo decorativo (fundo transparente): folhas quase retas que abrem em
## leque; as de tras mais escuras e altas, as da frente claras e curtas.
static func tuft(variant: int, back: Array, front: Array, soil: Color) -> Image:
	var img := _new_tile()
	var cx: int = 7 + (variant % 2)
	var offsets: Array = [-4, -3, -1, 0, 1, 3, 4] if variant % 2 == 0 else [-4, -2, -1, 1, 2, 4]
	for i in offsets.size():
		var o: int = offsets[i]
		var h: int = 12 - absi(o) - (_hash(i, variant, 431) % 3)
		var lean: int = signi(o) * (1 + absi(o) / 3)
		blade(img, cx + o, 15, h, lean, back)
	for i in 5:
		var o: int = i * 2 - 4 + (variant % 2)
		var h: int = 8 - absi(o) / 2 - (_hash(i, variant, 439) % 2)
		blade(img, cx + o, 16, h, signi(o), front)
	for x in range(cx - 4, cx + 5):
		_plot(img, x, 15, soil if (x + variant) % 3 else back[0])
	return img


## Capim alto das manchas de encontro (tile opaco): em cada coluna uma folha
## de tras, alta e escura (pontas espalhadas pelo alto do tile), e a cada duas
## colunas uma da frente, clara e mais baixa. Quase retas: so' a ponta tomba
## 1 px. O fundo fica coberto, entao as fileiras de tiles quase nao marcam.
static func dense(variant: int, _deep: Color, base: Color, back: Array, front: Array) -> Image:
	var img := _new_tile()
	img.fill(base)
	for x in T:
		var h: int = 11 + _hash(x, variant, 461) % 6
		var lean: int = (_hash(variant, x, 467) % 3) - 1
		blade(img, x, T, h, lean, back)
	for k in 8:
		var x: int = k * 2 + (variant + k) % 2
		var h: int = 6 + _hash(k, variant, 471) % 5
		var lean: int = (_hash(variant, k, 479) % 3) - 1
		blade(img, x, T, h, lean, front)
	return img


# ------------------------------------------------------------ conjuntos

static func farm_ground(variant: int) -> Image:
	return ground(variant, Palette.GRASS_BASE, Palette.GRASS_LIGHT, Palette.GRASS_DARK, Palette.LEAF_HIGHLIGHT)


static func forest_ground(variant: int) -> Image:
	return ground(variant + 7, Palette.FOREST_GRASS_BASE, Palette.FOREST_GRASS_LIGHT, Palette.FOREST_GRASS_DARK,
		Palette.FOREST_BLADE_HIGHLIGHT)


static func farm_tuft(variant: int) -> Image:
	return tuft(variant, [Palette.GRASS_DARK, Palette.TALL_GRASS_DARK, Palette.TALL_GRASS_MID, Palette.TALL_GRASS_LIGHT],
		[Palette.TALL_GRASS_DARK, Palette.TALL_GRASS_MID, Palette.TALL_GRASS_LIGHT, Palette.LEAF_HIGHLIGHT],
		Palette.GRASS_DARK)


static func forest_tuft(variant: int) -> Image:
	return tuft(variant + 3, [Palette.FOREST_BLADE_DARK, Palette.FOREST_LEAF_DARK, Palette.FOREST_LEAF_MID, Palette.FOREST_LEAF_LIGHT],
		[Palette.FOREST_LEAF_DARK, Palette.FOREST_LEAF_MID, Palette.FOREST_LEAF_LIGHT, Palette.LEAF_HIGHLIGHT],
		Palette.FOREST_GRASS_DARK)


static func encounter(variant: int) -> Image:
	return dense(variant, Palette.FOREST_LEAF_DARK, Palette.LEAF_DARK,
		[Palette.LEAF_DARK, Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT],
		[Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT])
