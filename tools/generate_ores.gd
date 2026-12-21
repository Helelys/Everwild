extends SceneTree
## Converte os 18 minerios da imagem de referencia do usuario
## (art_src/pxl/ref/ores/ores_ref.webp) para assets/environment/ores/, com o
## mesmo processo e a mesma escala das pedras (tools/rock_art.gd).
##   godot --headless --path . --script res://tools/generate_ores.gd
## Depois: godot --headless --path . --import

const RockArt := preload("res://tools/rock_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const REF_PATH := "res://art_src/pxl/ref/ores/ores_ref.webp"
## Na referencia: linha 1 com 4 pedras de cada minerio, linha 2 com 2.
const ROW_COUNTS: Array[int] = [12, 6]
const COLORS := {
	&"copper": ["INK_DARK", "FOREST_TRUNK_DARK", "C_HAIR_DARK", "C_BAND", "MUSHROOM_CAP_LIGHT", "ELEM_FIRE", "C_SKIN"],
	&"emerald": ["INK_DARK", "PINE_OUTLINE", "PINE_DEEP", "PINE_DARK", "ORE_EMERALD_DARK", "ORE_EMERALD_MID",
		"ORE_EMERALD_LIGHT", "TITLE_AURORA"],
	&"obsidian": ["UI_SLOT_BEVEL_DARK", "TITLE_BUTTON_EDGE", "TITLE_SKY_TOP", "ROCK_VIOLET_DEEP", "ROCK_VIOLET_DARK",
		"ORE_VIOLET_DARK", "ORE_VIOLET_MID", "BLUEBELL_LIGHT"],
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/environment/ores"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/_preview"))
	var preview := Image.create_empty(300, 180, false, Image.FORMAT_RGBA8)
	preview.fill(Color(0.36, 0.33, 0.36))
	for piece: Dictionary in RockArt.crop(REF_PATH, ROW_COUNTS):
		var per_ore := 4 if piece["row"] == 1 else 2
		var index: int = int(piece["col"]) - 1
		var ore: StringName = OreCatalog.ALL[index / per_ore]
		var variant := index % per_ore + (1 if piece["row"] == 1 else 5)
		var colors: Array[Color] = []
		for token: String in COLORS[ore]:
			colors.append(Palette.tokens()[token])
		var img := RockArt.convert_rock(piece["image"], colors)
		img.save_png(ProjectSettings.globalize_path(OreCatalog.texture_path(ore, variant)))
		var x := [0, 4, 26, 54, 86, 120, 182][variant] as int
		preview.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()),
			Vector2i(x, 58 * (index / per_ore + 1) - img.get_height()))
		print("%s_%d %s" % [ore, variant, img.get_size()])
	preview.resize(preview.get_width() * 4, preview.get_height() * 4, Image.INTERPOLATE_NEAREST)
	preview.save_png(ProjectSettings.globalize_path("res://tools/_preview/ores_preview.png"))
	quit()
