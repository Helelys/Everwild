@tool
extends Control
## Plaquinha da HUD desenhada em pixel art (retangulos de 1 px, so' tokens da
## paleta): contorno INK_DARK com cantos aparados, moldura de madeira de 2 px
## com luz em cima-esquerda e sombra embaixo-direita (PX-05) e miolo de
## pergaminho (estilo "paper") ou de madeira escura (estilo "dark").
## Nao tem logica: os textos e icones sao nos filhos.

const Palette := preload("res://scripts/art/palette.gd")

enum Style { PAPER, DARK }

## Miolo claro (moedas, almas) ou escuro (avisos, dicas de tecla).
@export var style: Style = Style.PAPER:
	set(value):
		style = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var w: int = int(size.x)
	var h: int = int(size.y)
	if w < 8 or h < 8:
		return
	# Sombra projetada de 1 px embaixo (separa a placa do chao).
	_rect(2, h, w - 4, 1, Palette.WOOD_DEEP)
	# Contorno com cantos aparados.
	_rect(1, 0, w - 2, h, Palette.INK_DARK)
	_rect(0, 1, w, h - 2, Palette.INK_DARK)
	# Moldura de madeira (2 px): corpo, luz em cima/esquerda, sombra embaixo/direita.
	_rect(1, 1, w - 2, h - 2, Palette.WOOD_MID)
	_rect(2, 1, w - 4, 1, Palette.WOOD_LIGHT)
	_rect(1, 2, 1, h - 4, Palette.WOOD_LIGHT)
	_rect(2, h - 2, w - 4, 1, Palette.WOOD_SHADE)
	_rect(w - 2, 2, 1, h - 4, Palette.WOOD_SHADE)
	# Pregos dourados nos cantos da moldura.
	for p: Vector2i in [Vector2i(2, 2), Vector2i(w - 3, 2), Vector2i(2, h - 3), Vector2i(w - 3, h - 3)]:
		_rect(p.x, p.y, 1, 1, Palette.GOLD_SHADE)
	# Miolo: contorno interno escuro + fundo com luz no alto e sombra embaixo.
	_rect(3, 3, w - 6, h - 6, Palette.INK_DARK)
	var fill: Color = Palette.HUD_PAPER if style == Style.PAPER else Palette.UI_FILL
	var light: Color = Palette.HUD_PAPER_LIGHT if style == Style.PAPER else Palette.CARD_BG
	var shade: Color = Palette.HUD_PAPER_SHADE if style == Style.PAPER else Palette.UI_SLOT_BG
	_rect(4, 4, w - 8, h - 8, fill)
	_rect(4, 4, w - 8, 1, light)
	_rect(4, h - 5, w - 8, 1, shade)


func _rect(x: int, y: int, w: int, h: int, color: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), color)
