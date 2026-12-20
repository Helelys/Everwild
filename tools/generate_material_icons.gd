extends SceneTree
## Icones 16x16 dos materiais de construcao (2026-12-20): madeira (tora) e
## pedra. Usados na mochila e nos itens caidos no chao. So' cores da paleta.
##   godot --headless --path . --script res://tools/generate_material_icons.gd

const Palette := preload("res://scripts/art/palette.gd")

## Tora deitada: casca (B/b), anel claro na ponta (L/l), . = vazio.
const WOOD := [
	"................",
	"................",
	"................",
	"................",
	"..bbbbbbbbbLLL..",
	".bBBBBBBBBBLllL.",
	".bBbBBBbBBBLlLL.",
	".bBBBBbBBBBLllL.",
	".bbBBBBBBbBLLlL.",
	"..bbbbbbbbbLLL..",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
]
## Pedra: claro em cima a esquerda (L), meio (M), sombra (D).
const STONE := [
	"................",
	"................",
	"................",
	"................",
	"......LLLL......",
	"....LLLMMMM.....",
	"...LLMMMMMMD....",
	"...LMMMMMMMDD...",
	"..LMMMMMMMDDD...",
	"..MMMMMMMDDDD...",
	"...MMMMDDDDD....",
	"....DDDDDDD.....",
	"................",
	"................",
	"................",
	"................",
]


func _initialize() -> void:
	_write(WOOD, {"B": Palette.WOOD_MID, "b": Palette.WOOD_SHADE, "L": Palette.WOOD_LIGHT,
		"l": Palette.WOOD_MID}, "res://assets/items/wood.png")
	_write(STONE, {"L": Palette.ROCK_LIGHT, "M": Palette.ROCK_MID, "D": Palette.ROCK_DARK},
		"res://assets/items/stone.png")
	quit()


func _write(rows: Array, colors: Dictionary, out_path: String) -> void:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if colors.has(row[x]):
				img.set_pixel(x, y, colors[row[x]])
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
	out.save_png(ProjectSettings.globalize_path(out_path))
	print("Gerado: ", out_path)
