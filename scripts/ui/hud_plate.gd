@tool
extends Control
## Plaquinha da HUD: moldura de madeira com cantoneiras de latao e miolo de
## pergaminho (estilo "paper") ou de madeira escura (estilo "dark").
## Nao tem logica: os textos e icones sao nos filhos.

enum Style { PAPER, DARK }

## Miolo claro (moedas, almas) ou escuro (avisos, dicas de tecla).
@export var style: Style = Style.PAPER:
	set(value):
		style = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	FineBox.dress(self)
	resized.connect(queue_redraw)


func _draw() -> void:
	if size.x < 8 or size.y < 8:
		return
	# A peca inclui a sombra de 1 pixel embaixo.
	FineBox.paint(get_canvas_item(), &"plate_paper" if style == Style.PAPER else &"plate_dark",
		Rect2(Vector2.ZERO, size + Vector2(0, 1)))
