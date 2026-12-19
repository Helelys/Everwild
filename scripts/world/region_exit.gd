extends StaticBody2D
## Ponto de passagem entre regioes (porteira da fazenda <-> entrada da floresta).
##
## O jogador se aproxima olhando para a porteira e pressiona E (acao
## "interact"). O script apenas anuncia o pedido pelo sinal
## transition_requested; quem troca de regiao e reposiciona o jogador e' o
## RegionManager. O destino e' configurado por export (regiao + ponto de
## entrada), entao a mesma cena serve a qualquer ligacao entre regioes.

## Emitido ao interagir: regiao destino e ponto de entrada onde o jogador surge.
signal transition_requested(target_region: StringName, target_spawn: StringName)

const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const PLAYER_ANIMATOR_NODE: String = "Sprite"
## Distancia maxima (pixels) entre os pes do jogador e a porteira para interagir.
const INTERACT_RANGE: float = 34.0

## Regiao de destino da transicao (id do catalogo de regioes).
@export var target_region: StringName = &""
## Ponto de entrada (Marker2D em "Spawns") usado ao chegar na regiao destino.
@export var target_spawn: StringName = &""
## Textura opcional da porteira (a cena usa a porteira da fazenda por padrao).
@export var sprite_texture: Texture2D

@onready var _sprite: Sprite2D = $Sprite
@onready var _prompt: Label = $Prompt

var _player: Node2D


func _ready() -> void:
	if sprite_texture != null:
		_sprite.texture = sprite_texture
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


## Indica se o jogador esta perto o bastante da porteira.
func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


## So responde quando o jogador esta em alcance E olhando para a porteira
## (evita disparo acidental ao passar de costas perto dela).
func can_interact() -> bool:
	if not is_player_in_range() or target_region.is_empty():
		return false
	var facing: Vector2 = _player_facing()
	if facing == Vector2.ZERO:
		# Sem animator/direcao conhecida: considera apenas a proximidade.
		return true
	var to_gate: Vector2 = (global_position - _player.global_position).normalized()
	return to_gate.dot(facing) > 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION):
		return
	if not can_interact():
		return
	transition_requested.emit(target_region, target_spawn)
	get_viewport().set_input_as_handled()


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact()


func _player_facing() -> Vector2:
	if _player == null or not is_instance_valid(_player):
		return Vector2.ZERO
	var animator := _player.get_node_or_null(PLAYER_ANIMATOR_NODE)
	if animator == null or not animator.has_method("get_facing"):
		return Vector2.ZERO
	match animator.get_facing():
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		"down":
			return Vector2.DOWN
	return Vector2.ZERO
