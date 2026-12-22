extends SceneTree
## Troca as porteiras dos mapas abertos por saidas de borda (2026-12-20):
## a saida fica invisivel, sem colisao, numa faixa colada na borda do mapa, e
## a passagem fica aberta ate a borda. Idempotente; os geradores (fazenda,
## cidade e floresta) ja produzem o mesmo resultado.
##   godot --headless --path . --script res://tools/open_edge_exits.gd

const FARM_SCENE := "res://scenes/world/demo_world.tscn"
const TOWN_SCENE := "res://scenes/world/regions/town.tscn"
const FOREST_SCENE := "res://scenes/world/regions/forest.tscn"
const FarmLayout := preload("res://tools/farm_layout_v2.gd")

## [cena, no da saida, posicao, tamanho da faixa]
const EXITS: Array = [
	[FARM_SCENE, "Entities/ExitToTown", FarmLayout.TOWN_GATE, FarmLayout.TOWN_GATE_TRIGGER],
	[FARM_SCENE, "Entities/ExitToForest", FarmLayout.FOREST_GATE, FarmLayout.FOREST_GATE_TRIGGER],
	[TOWN_SCENE, "Entities/ExitToFarm", Vector2(8, 352), Vector2(16, 64)],
	[FOREST_SCENE, "Entities/ExitToFarm", Vector2(8, 560), Vector2(16, 64)],
]
## Arvores da floresta que fechavam a borda oeste na altura da entrada.
const FOREST_EDGE_CLEAR := Rect2(0, 528, 40, 68)

var _failures := 0


func _initialize() -> void:
	var scenes := {}
	for path: String in [FARM_SCENE, TOWN_SCENE, FOREST_SCENE]:
		scenes[path] = (load(path) as PackedScene).instantiate()
	for exit: Array in EXITS:
		var node := (scenes[exit[0]] as Node).get_node_or_null(NodePath(exit[1])) as Node2D
		if node == null:
			push_error("Saída não encontrada: %s em %s" % [exit[1], exit[0]])
			_failures += 1
			continue
		node.position = exit[2]
		node.set("walk_through", true)
		node.set("trigger_size", exit[3])
	# Fazenda: a coluna da borda leste tambem fica aberta na passagem.
	var cliffs := (scenes[FARM_SCENE] as Node).get_node("Cliffs") as TileMapLayer
	for y in range(FarmLayout.EXIT_GAP_ROWS.x, FarmLayout.EXIT_GAP_ROWS.y + 1):
		cliffs.erase_cell(Vector2i(FarmLayout.SIZE.x - 1, y))
	# Floresta: abre a parede de arvores na borda oeste.
	var forest := scenes[FOREST_SCENE] as Node
	var removed := 0
	for group_name in ["Entities", "Shadows"]:
		for child in forest.get_node(group_name).get_children():
			if child is Node2D and not String(child.name).begins_with("ExitTo") \
					and FOREST_EDGE_CLEAR.has_point((child as Node2D).position):
				child.get_parent().remove_child(child)
				child.free()
				removed += 1
	print("Floresta: %d árvores/sombras tiradas da borda oeste." % removed)
	for path: String in scenes:
		var packed := PackedScene.new()
		var err := packed.pack(scenes[path])
		if err == OK:
			err = ResourceSaver.save(packed, path)
		if err != OK:
			push_error("Falha ao salvar %s (%d)" % [path, err])
			_failures += 1
		else:
			print("Salvo: ", path)
		(scenes[path] as Node).free()
	quit(1 if _failures > 0 else 0)
