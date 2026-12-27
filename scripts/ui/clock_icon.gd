@tool
extends Control
## Icone 12x12 do relogio da HUD: sol de dia, lua de noite.

@export var night: bool = false:
	set(value):
		night = value
		queue_redraw()


func _ready() -> void:
	FineBox.dress(self)


func _draw() -> void:
	FineBox.stamp(get_canvas_item(), &"moon" if night else &"sun", Vector2.ZERO)
