class_name CaveEntrance
extends Node2D
## Boca da caverna no alto da trilha da montanha (2026-12-21). A caverna ainda
## nao existe: olhando para a entrada e apertando E (acao "interact"), o jogo
## so' avisa (sinal message, ligado por main.gd ao aviso da HUD). A boca em si
## e' desenhada no paredao (tools/cliff_art.gd) e as celulas dela tem colisao.

## Pedido de aviso na HUD (texto com marcadores de PlayerProfile.fmt).
signal message(text: String)

const GROUP: StringName = &"cave_entrances"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima (px) entre os pes do jogador e o pe' da entrada.
const INTERACT_RANGE := 30.0
const CLOSED_TEXT := "A caverna e' escura e funda demais... Melhor voltar quando estiver {preparado|preparada|preparade}."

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
	interact()
	get_viewport().set_input_as_handled()


## Mesma resposta da tecla E (os testes chamam direto).
func interact() -> void:
	message.emit(CLOSED_TEXT)


## Perto da entrada e olhando para cima.
func can_interact() -> bool:
	var player := _get_player()
	if player == null or player.global_position.distance_to(global_position) > INTERACT_RANGE:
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
