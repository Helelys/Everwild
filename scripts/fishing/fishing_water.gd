class_name FishingWater
extends Node2D
## Agua onde da' para pescar (2026-12-23): o mar da praia e os lagos. Fica no
## chao da regiao, fora de Entities. `place` escolhe os peixes (FishingConfig).

const GROUP: StringName = &"fishing_water"

@export var place: StringName = &"beach"
## Contorno da agua, relativo a este no'.
@export var shore: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	add_to_group(GROUP)


func has_water(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(to_local(point), shore)


## Ponto do arremesso a' frente de `from` ({} se nao houver agua ao alcance):
## {"at": ponto, "place": lugar}.
static func cast_from(tree: SceneTree, from: Vector2, facing: Vector2, config: FishingConfig) -> Dictionary:
	for distance in range(config.cast_min, config.cast_max + 1, 4):
		var at := from + facing * distance
		for node in tree.get_nodes_in_group(GROUP):
			var water := node as FishingWater
			if water.is_visible_in_tree() and water.has_water(at):
				# Um pouco alem da beira, se ainda for agua.
				var deeper := at + facing * 8.0
				return {"at": deeper if water.has_water(deeper) else at, "place": water.place}
	return {}
