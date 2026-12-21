extends RefCounted
## Calcamento da praca da cidade (2026-12-21): lajes de pedra clara em fiadas
## desencontradas, com uma roda de pedras em volta da fonte e a borda gasta, por
## onde a terra aparece. So' usa cores que ja' existem nos rochedos.

const Palette := preload("res://scripts/art/palette.gd")

const SIZE := Vector2i(288, 208)
## Centro da roda (a bacia da fonte fica em cima dela).
const CENTER := Vector2(144, 116)
const RING_RADIUS := Vector2(62, 46)
const COURSE := 10
const CORNER := 26.0


static func build() -> Image:
	var img := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in SIZE.y:
		for x in SIZE.x:
			if not _inside(x, y):
				continue
			var ring := ((Vector2(x, y) - CENTER) / RING_RADIUS).length()
			img.set_pixel(x, y, _ring_pixel(x, y, ring) if ring < 1.0 else _slab_pixel(x, y))
	return img


## Retangulo de cantos redondos, com a borda quebrada em pedacos de laje.
static func _inside(x: int, y: int) -> bool:
	var bite := float(_hash(x / 7, y / 7) % 4)
	var half := Vector2(SIZE) * 0.5 - Vector2(bite, bite)
	var d := (Vector2(x + 0.5, y + 0.5) - Vector2(SIZE) * 0.5).abs() - (half - Vector2(CORNER, CORNER))
	return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length() <= CORNER


## Lajes: cada fiada tem pedras de larguras diferentes, com a junta escura
## embaixo e a direita e a luz em cima.
static func _slab_pixel(x: int, y: int) -> Color:
	var row := y / COURSE
	var fy := y % COURSE
	var start := -(_hash(row, 91) % 14)
	var index := 0
	var width := 0
	while true:
		width = 14 + _hash(index, row * 7 + 3) % 9
		if x < start + width:
			break
		start += width
		index += 1
	return _stone(x - start, fy, width, COURSE, _hash(index * 13, row))


## Roda em volta da fonte: aneis de pedras em cunha.
static func _ring_pixel(x: int, y: int, ring: float) -> Color:
	var bands := 4.0
	var band := int(ring * bands)
	var angle := (((Vector2(x, y) - CENTER) / RING_RADIUS).angle() + PI) / TAU
	var count := 8 + band * 8
	var slot := angle * count + (0.5 if band % 2 == 1 else 0.0)
	var arc := TAU * RING_RADIUS.x * ring / count
	return _stone(int(fposmod(slot, 1.0) * arc), int(fposmod(ring * bands, 1.0) * 13.0), int(arc), 13,
		_hash(int(slot) % count, band + 50))


static func _stone(fx: int, fy: int, width: int, height: int, id: int) -> Color:
	if fy >= height - 1 or fx >= width - 1:
		return Palette.ROCK_SAND_DARK
	var worn := id % 7 == 0
	if fy == 0 or fx == 0:
		return Palette.ROCK_SAND_LIGHT
	if fy == height - 2:
		return Palette.ROCK_WARM_MID if worn else Palette.ROCK_SAND_DARK if fx % 5 == id % 5 else Palette.ROCK_WARM_LIGHT
	return Palette.ROCK_WARM_LIGHT if worn or id % 3 == 0 else Palette.ROCK_SAND_LIGHT if id % 5 == 0 and fy < 3 else Palette.ROCK_WARM_LIGHT


static func _hash(a: int, b: int) -> int:
	return absi((a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995) % 10007
