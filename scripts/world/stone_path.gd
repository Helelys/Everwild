class_name StonePath
extends Node2D
## Uma casa de caminho de pedra (2026-12-23), colocada pelo PlaceablePlacer. Fica
## em Entities (vai para o jogo salvo como os outros objetos), sem colisao: da'
## para andar por cima. Quem desenha e' o StonePathLayer, no chao da regiao.

@export var item_id: StringName = &"path_stone_1"


func _enter_tree() -> void:
	StonePathLayer.refresh(_region())


func _exit_tree() -> void:
	StonePathLayer.refresh(_region())


## Casa da grade (a base fica no pe' da casa).
func get_cell() -> Vector2i:
	return Vector2i(((position - Vector2(0, PlacementGrid.CELL * 0.5)) / PlacementGrid.CELL).floor())


func _region() -> Node:
	return get_parent().get_parent() if get_parent() != null else null
