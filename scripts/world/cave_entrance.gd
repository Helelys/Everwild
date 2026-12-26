class_name CaveEntrance
extends Node2D
## Boca da caverna no alto da trilha da montanha (2026-12-21). Olhando para a
## entrada e apertando E (acao "interact"), emite enter_requested: main.gd
## abre o elevador (quando ja' ha' paradas alem do andar 1) ou entra direto no
## andar 1. A boca em si e' desenhada no paredao (tools/cliff_art.gd) e as
## celulas dela tem colisao.

## Pedido de aviso na HUD (texto com marcadores de PlayerProfile.fmt).
signal message(text: String)
## O jogador quer entrar na caverna.
signal enter_requested

const GROUP: StringName = &"cave_entrances"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima (px) entre os pes do jogador e o pe' da entrada.
const INTERACT_RANGE := 30.0

var _player: Node2D
var _prompt: Label


func _ready() -> void:
	add_to_group(GROUP)
	_prompt = get_node_or_null(^"Prompt") as Label
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or not can_interact():
		return
	get_viewport().set_input_as_handled()
	interact()


## Mesma resposta da tecla E (os testes chamam direto).
func interact() -> void:
	enter_requested.emit()


## Perto da entrada e olhando para cima.
func can_interact() -> bool:
	var player := _get_player()
	if player == null or Player.in_cutscene(player) or player.global_position.distance_to(global_position) > INTERACT_RANGE:
		return false
	var animator := player.get_node_or_null(^"Sprite")
	return animator == null or not animator.has_method("get_facing") or String(animator.call("get_facing")) == "up"


func _get_player() -> Node2D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return _player


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact()
