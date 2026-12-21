extends Control
## Barra de energia da HUD (2026-12-21): horizontal, no topo a esquerda, logo
## abaixo das moedas e dos rubis. Placa escura com um raio e dez gomos que
## esvaziam da direita para a esquerda, verde -> amarelo -> vermelho.

const Palette := preload("res://scripts/art/palette.gd")

## Fracao de 0 a 1 que esta' cheia.
var ratio: float = 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()
## Abaixo destas fracoes a cor muda (vem de EnergyConfig).
var mid_ratio: float = 0.5
var low_ratio: float = 0.2

## Raio de 5x7 pixels.
const BOLT := ["..##.", ".##..", "####.", ".####", "..##.", ".##..", ".#..."]
const TRACK_X := 13
const SEGMENTS := 10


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
	# Placa escura com os cantos chanfrados e filete dourado.
	_r(2, 0, w - 4, h, Palette.INK_DARK)
	_r(1, 1, w - 2, h - 2, Palette.INK_DARK)
	_r(0, 2, w, h - 4, Palette.INK_DARK)
	_r(2, 1, w - 4, 1, Palette.GOLD_SHADE)
	_r(2, h - 2, w - 4, 1, Palette.GOLD_SHADE)
	_r(1, 2, 1, h - 4, Palette.GOLD_SHADE)
	_r(w - 2, 2, 1, h - 4, Palette.GOLD_SHADE)
	# Raio, na cor do enchimento.
	var ramp := get_fill_ramp()
	for row in BOLT.size():
		for col in String(BOLT[row]).length():
			if BOLT[row][col] == "#":
				_r(5 + col, 3 + row, 1, 1, ramp[0] if row < 3 else ramp[1])
	# Trilho e enchimento da esquerda para a direita, em SEGMENTS gomos.
	var tx := float(TRACK_X)
	var ty := 4.0
	var tw := w - TRACK_X - 5.0
	var th := h - 8.0
	_r(tx, ty, tw, th, Palette.WOOD_DEEP)
	var fw := ceilf(tw * ratio)
	if fw > 0:
		_r(tx, ty, fw, th, ramp[1])
		_r(tx, ty, fw, 1, ramp[0])
		_r(tx, ty + th - 1, fw, 1, ramp[2])
	for i in range(1, SEGMENTS):
		_r(tx + roundf(tw * i / SEGMENTS), ty, 1, th, Palette.INK_DARK)
