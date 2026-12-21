extends SceneTree
## Paredoes de rocha da fazenda e da cidade (tools/cliff_art.gd).
##   godot --headless --path . --script res://tools/generate_cliffs.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_cliffs.gd -- scenes
## "scenes" grava os TileSets e troca so' a camada "Cliffs" das duas cenas.

const CliffArt := preload("res://tools/cliff_art.gd")
const SCENES := {
	&"farm": "res://scenes/world/demo_world.tscn",
	&"town": "res://scenes/world/regions/town.tscn",
}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var failures := 0
	for map: StringName in CliffArt.MAPS:
		if args.has("art"):
			var lost := CliffArt.build(map)
			print("%s: %d px de pedra fora da parede" % [CliffArt.png_path(map), lost])
		if args.has("scenes"):
			var err := CliffArt.build_tileset(map)
			if err == OK:
				err = _swap_layer(SCENES[map], map)
			print("%s: %d celulas de parede | salvar: %d" % [SCENES[map], CliffArt.wall_cells(map).size(), err])
			failures += int(err != OK)
	quit(1 if failures > 0 else 0)


## Troca so' o TileSet e as celulas da camada "Cliffs" no texto da cena; o resto
## do arquivo fica igual (regravar a cena inteira mexeria em todas as pedras).
func _swap_layer(path: String, map: StringName) -> Error:
	var text := FileAccess.get_file_as_string(path)
	var layer := TileMapLayer.new()
	CliffArt.paint(layer, map)
	var cells := Marshalls.raw_to_base64(layer.tile_map_data)
	layer.free()
	var node := RegEx.create_from_string(
		"(\\[node name=\"Cliffs\"[^\\n]*\\n)tile_map_data = PackedByteArray\\(\"[^\"]*\"\\)(\\r?\\ntile_set = ExtResource\\(\")([^\"]+)")
	var hit := node.search(text)
	if hit == null:
		return ERR_PARSE_ERROR
	var id := hit.get_string(3)
	text = text.substr(0, hit.get_start()) + hit.get_string(1) \
		+ "tile_map_data = PackedByteArray(\"%s\")" % cells + hit.get_string(2) + id + text.substr(hit.get_end())
	var res := RegEx.create_from_string("\\[ext_resource type=\"TileSet\"[^\\n]*id=\"%s\"\\]" % id)
	if res.search(text) == null:
		return ERR_PARSE_ERROR
	text = res.sub(text, "[ext_resource type=\"TileSet\" path=\"%s\" id=\"%s\"]" % [CliffArt.tileset_path(map), id])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	return OK
