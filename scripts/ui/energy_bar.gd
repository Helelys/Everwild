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

const TRACK_X := 13
const SEGMENTS := 10


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	FineBox.dress(self)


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
	FineBox.paint(get_canvas_item(), &"gauge", Rect2(Vector2.ZERO, size))
	# Raio, na cor do enchimento.
	var ramp := get_fill_ramp()
	var bolt: StringName = &"bolt_low" if ratio <= low_ratio else (&"bolt_mid" if ratio <= mid_ratio else &"bolt_high")
	FineBox.stamp(get_canvas_item(), bolt, Vector2(5, floorf((h - 8.0) * 0.5)))
	# Trilho e enchimento da esquerda para a direita, em SEGMENTS gomos.
	var tx := float(TRACK_X)
	var ty := 4.0
	var tw := w - TRACK_X - 5.0
	var th := h - 8.0
	_r(tx, ty, tw, th, Palette.WOOD_DEEP)
	var fw := ceilf(tw * ratio)
	if fw > 0:
		_r(tx, ty, fw, th, ramp[1])
		_r(tx, ty, fw, 1.5, ramp[0])
		_r(tx, ty + 0.5, fw, 0.5, ramp[0].lerp(Palette.PETAL_WHITE, 0.55))
		_r(tx, ty + th - 1.0, fw, 1.0, ramp[2])
	# Sombra da borda por cima do trilho vazio.
	_r(tx + fw, ty, tw - fw, 0.5, Palette.INK_DARK)
	for i in range(1, SEGMENTS):
		_r(tx + roundf(tw * i / SEGMENTS), ty, 1, th, Palette.INK_DARK)
