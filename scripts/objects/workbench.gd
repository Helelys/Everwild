class_name Workbench
extends StaticBody2D
## Bancada de trabalho: o jogador chega perto, aperta E e abre o craft com as
## receitas que so' existem nela (game_ui.gd / craft_panel.gd). O desenho vem de
## `item_id` (PlaceableCatalog); o PlaceablePlacer coloca e recolhe.

signal interaction_requested(bench: Workbench)

const GROUP: StringName = &"workbenches"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima (px) dos pes do jogador ate' o chao da bancada.
const INTERACT_RANGE := 14.0

@export var item_id: StringName = &"workbench_wood"

@onready var _prompt: Label = $Prompt

var _player: Node2D


func _ready() -> void:
	add_to_group(GROUP)
	PlaceableCatalog.dress_sprite($Sprite as Sprite2D, item_id)


func _physics_process(_delta: float) -> void:
	_prompt.visible = is_player_in_range()


func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		return false
	var area := PlaceableCatalog.footprint(item_id)
	area.position += global_position
	return FurniturePlacer.distance_to_rect(area, _player.global_position) <= INTERACT_RANGE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(INTERACT_ACTION) and is_player_in_range():
		interaction_requested.emit(self)
		get_viewport().set_input_as_handled()
