extends SceneTree
## Icone da aba de conquistas (16x16, trofeu de 12x12 no meio, desenhado sem
## esticar na aba): trofeu dourado com contorno escuro.
## So' cores da paleta.
##   godot --headless --path . --script res://tools/generate_trophy_icon.gd

const Palette := preload("res://scripts/art/palette.gd")
const OUT := "res://assets/ui/trophy.png"

## G = ouro, L = brilho, S = sombra, D = base de madeira, . = vazio.
const ROWS := [
	"............",
	"..GGGGGGGG..",
	"GGLLGGGGSGGG",
	"G.LLGGGGSG.G",
	"G.LGGGGGSG.G",
	".GLGGGGGSGG.",
	"...GGGGGS...",
	"....GGSS....",
	".....GS.....",
	"....GGSS....",
	"...DDDDDD...",
	"...DDDDDD...",
]


func _initialize() -> void:
	var colors := {"G": Palette.GOLD, "L": Palette.GOLD_LIGHT, "S": Palette.GOLD_SHADE, "D": Palette.WOOD_DEEP}
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in ROWS.size():
		var row: String = ROWS[y]
		for x in row.length():
			var key := row[x]
			if colors.has(key):
				img.set_pixel(x + 2, y + 2, colors[key])
	# Contorno de 1 px por fora (INK_DARK), como os outros icones.
	var out := img.duplicate() as Image
	for y in 16:
		for x in 16:
			if img.get_pixel(x, y).a > 0.0:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < 16 and p.y < 16 and img.get_pixelv(p).a > 0.0:
					out.set_pixel(x, y, Palette.INK_DARK)
					break
	out.save_png(ProjectSettings.globalize_path(OUT))
	print("Gerado: ", OUT)
	quit()
