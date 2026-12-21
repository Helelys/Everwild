class_name Sapling
extends StaticBody2D
## Semente de arvore plantada na fazenda (2026-12-21): cresce um pouco a cada
## noite (main.gd chama advance_day) e vira uma arvore de verdade, que pode ser
## cortada de novo. Os dias vem de gathering.tres (sapling_days).

const GROUP: StringName = &"saplings"
const TREE_SCENE := "res://scenes/world/props/tree.tscn"
const STAGES := 3

@export var item_id: StringName = &"tree_seed"
## Noites ate' virar arvore.
@export var days_to_grow: int = 3

var days: int = 0

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(GROUP)
	PlaceableCatalog.dress_sprite(_sprite, item_id)
	_refresh()


## Fase do desenho (0 = brotinho).
func get_stage() -> int:
	return clampi(days * STAGES / maxi(1, days_to_grow), 0, STAGES - 1)


## Passou uma noite. Devolve a arvore, se terminou de crescer.
func advance_day() -> Node2D:
	days += 1
	if days < days_to_grow:
		_refresh()
		return null
	var tree := (load(TREE_SCENE) as PackedScene).instantiate() as Node2D
	tree.position = position
	get_parent().add_child(tree, true)
	remove_from_group(GROUP)
	queue_free()
	return tree


func _refresh() -> void:
	_sprite.frame = get_stage()
