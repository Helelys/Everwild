extends SceneTree
## Regera SO' o atlas da floresta (assets/environment/forest_atlas.png), sem
## passar pelos outros geradores de tools/generate_pixel_art.gd.
##   godot --headless --path . --script res://tools/rebuild_forest_atlas.gd


func _initialize() -> void:
	var gen = load("res://tools/generate_pixel_art.gd").new()
	gen._build_forest_atlas()
	gen.free()
	quit(0)
