extends SceneTree
## Previa dos icones 32x32: linha de cima = icone atual em assets/monsters,
## linha de baixo = icone V5 (tools/v5_icon.gd), a 4x sobre a grama.
## Saida: docs/art_v5/icons_compare_4x.png.

const Palette := preload("res://scripts/art/palette.gd")
const V5Icon := preload("res://tools/v5_icon.gd")
const IDS: Array[StringName] = [&"varkhan", &"nerith", &"sylvarn", &"kaedron", &"thalassor", &"nymbryalis",
	&"zarveth", &"caldrak", &"verdaryn", &"elarion", &"morvane", &"ravok", &"myrthalis", &"draeven"]
const SCALE := 4
const GAP := 4


func _initialize() -> void:
	var cell: int = 32 + GAP
	var sheet := Image.create(IDS.size() * cell + GAP, 2 * cell + GAP, false, Image.FORMAT_RGBA8)
	sheet.fill(Palette.GRASS_BASE)
	for i in IDS.size():
		var old := Image.load_from_file(ProjectSettings.globalize_path("res://assets/monsters/%s.png" % IDS[i]))
		old.convert(Image.FORMAT_RGBA8)
		sheet.blend_rect(old, Rect2i(0, 0, 32, 32), Vector2i(GAP + i * cell, GAP))
		sheet.blend_rect(V5Icon.icon(IDS[i]), Rect2i(0, 0, 32, 32), Vector2i(GAP + i * cell, GAP + cell))
	sheet.resize(sheet.get_width() * SCALE, sheet.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
	sheet.save_png(ProjectSettings.globalize_path("res://docs/art_v5/icons_compare_4x.png"))
	print("Gerado: docs/art_v5/icons_compare_4x.png")
	quit()
