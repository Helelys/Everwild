extends SceneTree
## Grava as 32 pedras V2 (tools/rock_art.gd) e uma previa com todas.
##   godot --headless --path . --script res://tools/generate_rocks.gd
## Depois: godot --headless --path . --import

const RockArt := preload("res://tools/rock_art.gd")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RockArt.OUT_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/_preview"))
	var preview := Image.create_empty(330, 210, false, Image.FORMAT_RGBA8)
	preview.fill(Color(0.29, 0.49, 0.27))
	var bottoms: Array[int] = [22, 50, 86, 134, 184]
	for rock: Dictionary in RockArt.convert_all():
		var img: Image = rock["image"]
		var row: int = rock["row"]
		img.save_png(ProjectSettings.globalize_path(RockArt.path_for(row, rock["col"])))
		var step := 330 / RockArt.ROW_COUNTS[row - 1]
		preview.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()),
			Vector2i((int(rock["col"]) - 1) * step + (step - img.get_width()) / 2, bottoms[row - 1] - img.get_height()))
		print("rock_%d_%d %s" % [row, rock["col"], img.get_size()])
	preview.resize(preview.get_width() * 4, preview.get_height() * 4, Image.INTERPOLATE_NEAREST)
	preview.save_png(ProjectSettings.globalize_path("res://tools/_preview/rocks_preview.png"))
	quit()
