extends StaticBody2D
## Caixa de vendas da fazenda.
##
## O jogador caminha ate ela e pressiona E (acao "interact") quando estiver
## dentro do alcance e olhando na direcao da caixa. A caixa apenas anuncia o
## pedido pelo sinal "interaction_requested"; a interface de venda e' quem
## conversa com o sistema economico (economy.ship). Nao ha regra de venda ou
## de preco neste script.

## Emitido quando o jogador pede para abrir a venda (tecla E olhando para ela).
signal interaction_requested

const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const PLAYER_ANIMATOR_NODE: String = "Sprite"
## Distancia maxima (pixels) entre os pes do jogador e a caixa para interagir.
const INTERACT_RANGE: float = 26.0

@onready var _prompt: Label = $Prompt

var _player: Node2D


func _ready() -> void:
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


## Indica se o jogador esta perto o bastante para usar a caixa.
func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


## A caixa so responde quando o jogador esta em alcance E olhando para ela.
## Isso evita conflito com os lotes do canteiro ao lado (que usam a direcao).
func can_interact() -> bool:
	if not is_player_in_range() or Player.in_cutscene(_player):
		return false
	var facing: Vector2 = _player_facing()
	if facing == Vector2.ZERO:
		# Sem animator/direcao conhecida: considera apenas a proximidade.
		return true
	var to_box: Vector2 = (global_position - _player.global_position).normalized()
	return to_box.dot(facing) > 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION):
		return
	if not can_interact():
		return
	interaction_requested.emit()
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