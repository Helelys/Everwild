class_name Chest
extends StaticBody2D
## Bau de guardar itens: o da cabana e os que o jogador cria no craft.
##
## O jogador chega perto, olha para o bau e pressiona E (acao "interact"): o
## bau abre (quadro 1 do sprite) e anuncia o pedido pelo sinal
## interaction_requested; quem mostra o painel de troca entre mochila e bau e'
## a interface (game_ui.gd / chest_panel.gd). O conteudo fica no no "Storage",
## um Inventory igual ao do jogador, entao o bau guarda qualquer item do
## catalogo (item_data.gd). Ele vive na regiao, que fica na memoria enquanto a
## partida dura.

## Emitido quando o jogador pede para abrir o bau (tecla E olhando para ele).
signal interaction_requested(chest: Chest)

const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const PLAYER_ANIMATOR_NODE: String = "Sprite"
## Distancia maxima (pixels) entre os pes do jogador e o bau para interagir.
const INTERACT_RANGE: float = 24.0
const FRAME_CLOSED := 0
const FRAME_OPEN := 1

@onready var _sprite: Sprite2D = $Sprite
@onready var _prompt: Label = $Prompt
@onready var storage: Inventory = $Storage

## Itens que o bau ja' traz no comeco da partida (id do catalogo -> quantidade).
## O bau da cabana guarda as ferramentas: machado, picareta e regador.
@export var starting_items: Dictionary = {}
## Bau do craft (PlaceableCatalog); vazio = o desenho da propria cena.
@export var item_id: StringName = &""

var _player: Node2D
var _open := false


func _ready() -> void:
	for id: StringName in starting_items:
		storage.add_item(id, int(starting_items[id]))
	if PlaceableCatalog.has_placeable(item_id):
		PlaceableCatalog.dress_sprite(_sprite, item_id)
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	set_open(false)
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


## So responde em alcance E com o jogador olhando para o bau.
func can_interact() -> bool:
	if not is_player_in_range() or Player.in_cutscene(_player):
		return false
	var facing: Vector2 = _player_facing()
	if facing == Vector2.ZERO:
		return true
	var to_chest: Vector2 = (global_position - _player.global_position).normalized()
	return to_chest.dot(facing) > 0.0


## Tampa aberta (painel em uso) ou fechada.
func set_open(open: bool) -> void:
	_open = open
	if _sprite != null:
		_sprite.frame = FRAME_OPEN if open else FRAME_CLOSED


func is_open() -> bool:
	return _open


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or not can_interact():
		return
	interaction_requested.emit(self)
	get_viewport().set_input_as_handled()


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = not _open and can_interact()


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
