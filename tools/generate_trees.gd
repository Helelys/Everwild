extends SceneTree
## Grava as arvores V2 (tools/tree_art.gd) e uma previa lado a lado.
##   godot --headless --path . --script res://tools/generate_trees.gd
## Depois: godot --headless --path . --import

const TreeArt := preload("res://tools/tree_art.gd")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/environment/trees"))
	var images: Array[Image] = []
	for entry: Dictionary in TreeArt.TREES:
		var img := TreeArt.convert_tree(entry)
		img.save_png(ProjectSettings.globalize_path(entry["out"]))
		images.append(img)
		print("%s %s" % [entry["out"], img.get_size()])
	var preview := Image.create_empty(64 * images.size(), 64, false, Image.FORMAT_RGBA8)
	preview.fill(Color(0.5, 0.62, 0.4))
	for i in images.size():
		var img := images[i]
		preview.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()),
			Vector2i(i * 64 + (64 - img.get_width()) / 2, 64 - img.get_height()))
	preview.resize(preview.get_width() * 4, preview.get_height() * 4, Image.INTERPOLATE_NEAREST)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/_preview"))
	preview.save_png(ProjectSettings.globalize_path("res://tools/_preview/trees_preview.png"))
	quit()
