extends SceneTree
## Aplica as pedras V2 (tools/rock_layout.gd) na fazenda e na floresta ja'
## geradas, sem refazer os mapas. Pode rodar de novo: o resultado e' o mesmo.
##   godot --headless --path . --script res://tools/apply_rocks.gd

const RockLayout := preload("res://tools/rock_layout.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const FARM := "res://scenes/world/demo_world.tscn"
const FOREST := "res://scenes/world/regions/forest.tscn"


func _initialize() -> void:
	var farm := (load(FARM) as PackedScene).instantiate() as Node2D
	print("Fazenda: ", FarmLayout.assign_rocks(farm.get_node("Entities") as Node2D))
	_save(farm, FARM)
	var forest := (load(FOREST) as PackedScene).instantiate() as Node2D
	var ground := forest.get_node("Ground") as TileMapLayer
	var blocked := RockLayout.forest_paths(forest.get_node("GrassOverlay"), ground.get_used_rect().size)
	print("Floresta: ", RockLayout.assign(forest.get_node("Entities") as Node2D, RockLayout.FOREST_QUOTA,
		RockLayout.FOREST_SEED, blocked), " (", blocked.size(), " celulas de trilha)")
	_save(forest, FOREST)
	quit()


## Grava so' as linhas row/col de cada pedra no texto da cena; o resto do
## arquivo nao muda (PackedScene.pack reescreveria o mapa inteiro).
func _save(root: Node, path: String) -> void:
	var lines := FileAccess.get_file_as_string(path).split("\n")
	var out := PackedStringArray()
	var entities := root.get_node("Entities")
	var in_rock := false
	var written := 0
	for line in lines:
		var text := line.trim_suffix("\r")
		if text.begins_with("[node "):
			in_rock = false
			out.append(line)
			if text.contains('parent="Entities"'):
				var rock := entities.get_node_or_null(text.get_slice('"', 1)) as WorldRock
				if rock != null:
					in_rock = true
					written += 1
					out.append("row = %d" % rock.row)
					out.append("col = %d" % rock.col)
			continue
		if in_rock and (text.begins_with("row = ") or text.begins_with("col = ")):
			continue
		out.append(line)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(out))
	file.close()
	print(path, ": ", written, " pedras")
	root.free()
