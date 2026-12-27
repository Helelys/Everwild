class_name NoticeSign
extends StaticBody2D
## Placa de madeira com um aviso (2026-12-22): perto dela e apertando E (acao
## "interact"), emite `message` com o texto; main.gd mostra na HUD. Usada no
## fim da trilha leste da praia e na porta da cripta do cemiterio.

## Pedido de aviso na HUD.
signal message(text: String)

const GROUP: StringName = &"notice_signs"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"

## Texto mostrado ao ler a placa.
@export_multiline var text: String = ""
## Distancia maxima (px) entre os pes do jogador e o pe' da placa.
@export var interact_range: float = 28.0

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
	message.emit(text)


func can_interact() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return _player != null and is_visible_in_tree() and not Player.in_cutscene(_player) \
		and _player.global_position.distance_to(global_position) <= interact_range


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact()
