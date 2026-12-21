extends SceneTree
## Gera as camas e cadeiras (tools/furniture_art.gd):
##   godot --headless --path . --script res://tools/generate_furniture.gd -- art
##   godot --headless --path . --import
## Grava uma tira de tres vistas e um icone por peca em
## assets/objects/furniture/ e mostra os tamanhos usados em
## scripts/furniture/furniture_catalog.gd (VIEW_SIZES).

const FurnitureArt := preload("res://tools/furniture_art.gd")


func _initialize() -> void:
	var failures := 0
	if OS.get_cmdline_user_args() != PackedStringArray(["art"]):
		push_error("Use -- art")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FurnitureArt.OUT_DIR))
	for piece: Dictionary in FurnitureArt.build_all():
		var id := String(piece["id"])
		var files := {"%s.png" % id: piece["strip"], "%s_icon.png" % id: piece["icon"]}
		for file_name: String in files:
			var path := FurnitureArt.OUT_DIR + file_name
			var err := (files[file_name] as Image).save_png(ProjectSettings.globalize_path(path))
			if err != OK:
				push_error("%s: %s" % [path, error_string(err)])
				failures += 1
		var sizes: Array[String] = []
		for view: Image in piece["views"]:
			sizes.append("Vector2i(%d, %d)" % [view.get_width(), view.get_height()])
		print("\t&\"%s\": [%s]," % [id, ", ".join(sizes)])
	quit(1 if failures > 0 else 0)
