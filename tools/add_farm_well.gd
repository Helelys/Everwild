extends SceneTree
## Aplica o poco da fazenda (farm_layout_v2.place_well) no mapa ja' gerado
## (demo_world.tscn), sem refazer o resto. Nao faz nada se ja' houver um "Well".
##   godot --headless --path . --script res://tools/add_farm_well.gd

const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const SCENE := "res://scenes/world/demo_world.tscn"
const TILE := 16


func _initialize() -> void:
	var root := (load(SCENE) as PackedScene).instantiate() as Node2D
	var entities := root.get_node("Entities") as Node2D
	var taken := {}
	for child in entities.get_children():
		if child is Node2D:
			var pos := (child as Node2D).position
			taken[Vector2i(floori(pos.x / TILE), floori(pos.y / TILE))] = true
	var cell := FarmLayout.place_well(entities, root, taken)
	if cell.x >= 0:
		var packed := PackedScene.new()
		packed.pack(root)
		ResourceSaver.save(packed, SCENE)
	print("Poço da fazenda: ", cell)
	root.free()
	quit()
