extends SceneTree
## Gera a arte da fonte, do poste, dos baus, das bancadas e das mudas
## (tools/crafting_art.gd):
##   godot --headless --path . --script res://tools/generate_crafting.gd -- art
##   godot --headless --path . --import

const CraftingArt := preload("res://tools/crafting_art.gd")


func _initialize() -> void:
	if OS.get_cmdline_user_args() != PackedStringArray(["art"]):
		push_error("Use -- art")
		quit(1)
		return
	var failures := 0
	var files := CraftingArt.build_all()
	for path: String in files:
		var full := ProjectSettings.globalize_path(path)
		DirAccess.make_dir_recursive_absolute(full.get_base_dir())
		var image: Image = files[path]
		var err := image.save_png(full)
		print("%s %s" % [path, image.get_size()])
		if err != OK:
			push_error("%s: %s" % [path, error_string(err)])
			failures += 1
	quit(1 if failures > 0 else 0)
