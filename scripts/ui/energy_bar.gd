extends Control
## Barra de energia da HUD (canto de baixo a direita, como no Stardew):
## moldura de madeira com um "E" de pixels no topo e o enchimento de baixo para
## cima, verde -> amarelo -> vermelho conforme a energia cai.

const Palette := preload("res://scripts/art/palette.gd")

## Fracao de 0 a 1 que esta' cheia.
var ratio: float = 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()
## Abaixo destas fracoes a cor muda (vem de EnergyConfig).
var mid_ratio: float = 0.5
var low_ratio: float = 0.2

## "E" de 3x5 pixels.
const LETTER_E := ["###", "#..", "##.", "#..", "###"]
const HEADER := 9


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Rampa [luz, base, sombra] do enchimento conforme a energia.
func get_fill_ramp() -> Array[Color]:
	if ratio <= low_ratio:
		return [Palette.ELEM_FIRE, Palette.BERRY, Palette.RUBY_SHADE]
	if ratio <= mid_ratio:
		return [Palette.GOLD_BRIGHT, Palette.FLOWER_YELLOW, Palette.GOLD_AMBER]
	return [Palette.LEAF_HIGHLIGHT, Palette.LEAF_LIGHT, Palette.LEAF_MID]


func get_fill_color() -> Color:
	return get_fill_ramp()[1]


func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), color)


func _draw() -> void:
	var w := size.x
	var h := size.y
	# Moldura: contorno escuro, madeira e brilho dourado no alto.
	_r(1, 0, w - 2, h, Palette.INK_DARK)
	_r(0, 1, w, h - 2, Palette.INK_DARK)
	_r(1, 1, w - 2, h - 2, Palette.WOOD_MID)
	_r(2, 1, w - 4, 1, Palette.GOLD_SHADE)
	_r(1, h - 2, w - 2, 1, Palette.WOOD_SHADE)
	# "E" no cabecalho.
	var ex := int((w - 3.0) * 0.5)
	for row in LETTER_E.size():
		for col in 3:
			if LETTER_E[row][col] == "#":
				_r(ex + col, 2 + row, 1, 1, Palette.GOLD_BRIGHT)
	# Trilho vazio.
	var tx := 3.0
	var ty := float(HEADER)
	var tw := w - 6.0
	var th := h - HEADER - 3.0
	_r(tx - 1, ty - 1, tw + 2, th + 2, Palette.INK_DARK)
	_r(tx, ty, tw, th, Palette.WOOD_DEEP)
	# Enchimento de baixo para cima.
	var fh: float = round(th * ratio)
	if fh > 0:
		var ramp := get_fill_ramp()
		_r(tx, ty + th - fh, tw, fh, ramp[1])
		_r(tx, ty + th - fh, 1, fh, ramp[0])
		_r(tx + tw - 1, ty + th - fh, 1, fh, ramp[2])
		_r(tx, ty + th - fh, tw, 1, ramp[0])
