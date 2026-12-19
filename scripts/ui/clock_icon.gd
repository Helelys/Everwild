@tool
extends Control
## Icone 12x12 do relogio da HUD: sol de dia, lua de noite (pixel art em _draw).

const Palette := preload("res://scripts/art/palette.gd")

@export var night: bool = false:
	set(value):
		night = value
		queue_redraw()

const SUN := [
	"....O.O.....",
	".O..OYO..O..",
	"..O.OYO.O...",
	"...OYYYO....",
	"OOOYYWYYOOO.",
	"..OYYYYYO...",
	"...OYYYO....",
	"..O..O..O...",
	".O.......O..",
]
const MOON := [
	"...OOOO.....",
	"..OWWWO.....",
	".OWWWO......",
	".OWWO.......",
	".OWWO.......",
	".OWWWO......",
	"..OWWWOOO...",
	"...OWWWWO...",
	"....OOOO....",
]


func _draw() -> void:
	var rows: Array = MOON if night else SUN
	var key := {"O": Palette.HUD_INK, "Y": Palette.GOLD_BRIGHT, "W": Palette.HUD_PAPER_LIGHT}
	if night:
		key["W"] = Palette.PETAL_WHITE
	else:
		key["W"] = Palette.PETAL_WHITE
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch: String = row[x]
			if key.has(ch):
				draw_rect(Rect2(x, y + 1, 1, 1), key[ch])
