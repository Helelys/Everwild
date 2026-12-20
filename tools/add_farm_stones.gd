extends SceneTree
## Aplica as pedras quebraveis (farm_layout_v2.scatter_stones) na fazenda ja'
## gerada (demo_world.tscn), sem refazer o resto do mapa. Nao faz nada se ja'
## houver pedras "Stone_".
##   godot --headless --path . --script res://tools/add_farm_stones.gd

const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const SCENE := "res://scenes/world/demo_world.tscn"
const TILE := 16


func _initialize() -> void:
	var root := (load(SCENE) as PackedScene).instantiate() as Node2D
	var entities := root.get_node("Entities") as Node2D
	var taken := {}
	for child in entities.get_children():
		if String(child.name).begins_with("Stone_"):
			print("Ja' tem pedras; nada a fazer.")
			root.free()
			quit()
			return
		if child is Node2D:
			var pos := (child as Node2D).position
			taken[Vector2i(floori(pos.x / TILE), floori(pos.y / TILE))] = true
	var added := FarmLayout.scatter_stones(entities, root, taken)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, SCENE)
	print("Pedras adicionadas: ", added)
	root.free()
	quit()
