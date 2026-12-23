class_name RanchYard
extends RefCounted
## Poe na fazenda os predios de criacao que o jogador ergueu (2026-12-22):
## cria, atualiza ou tira cada um conforme Ranch, com o ponto de chegada na
## frente da porta ("from_<predio>"). main.gd chama ao entrar na fazenda.

const SCENES := {
	Ranch.COOP: "res://scenes/coop/coop.tscn",
	Ranch.BARN: "res://scenes/barn/barn.tscn",
}
const FRONT := Vector2(0, 16)


static func node_name(house: StringName) -> String:
	return "Ranch_%s" % house


static func spawn_name(house: StringName) -> String:
	return "from_%s" % house


static func building(farm: RegionBase, house: StringName) -> RanchBuilding:
	return farm.get_entities().get_node_or_null(node_name(house)) as RanchBuilding


static func refresh(farm: RegionBase) -> void:
	for house: StringName in Ranch.HOUSES:
		var node := building(farm, house)
		var marker := farm.get_node(RegionBase.SPAWNS_NODE).get_node_or_null(spawn_name(house)) as Marker2D
		if Ranch.stage(house) < Ranch.Stage.SITE:
			for old: Node in [node, marker]:
				if old != null:
					old.get_parent().remove_child(old)
					old.queue_free()
			continue
		if node == null:
			node = (load(SCENES[house]) as PackedScene).instantiate() as RanchBuilding
			node.name = node_name(house)
			node.position = Ranch.position_of(house)
			farm.get_entities().add_child(node)
		else:
			node.position = Ranch.position_of(house)
			node.refresh()
		if marker == null:
			marker = Marker2D.new()
			marker.name = spawn_name(house)
			marker.rotation = PI * 0.5
			farm.get_node(RegionBase.SPAWNS_NODE).add_child(marker)
		marker.position = node.position + FRONT


## Pontos de chegada da fazenda que `from` alcanca a pe'.
static func reachable(farm: RegionBase, from: Vector2) -> Array[String]:
	var grid := WalkGrid.build(farm)
	var out: Array[String] = []
	for marker: Marker2D in farm.get_node(RegionBase.SPAWNS_NODE).get_children():
		if not grid.path(from, marker.position).is_empty():
			out.append(String(marker.name))
	return out
