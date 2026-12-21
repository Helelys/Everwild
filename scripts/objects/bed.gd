class_name Bed
extends Furniture
## Cama da cabana: o jogador chega perto e aperta E (acao "interact") para
## dormir. A cama so' avisa pelo sinal sleep_requested; quem faz a passagem do
## dia (escurecer, crescer a roca, acordar as 6:00) e' main.gd.
## Com `piece_id` do catalogo, a cama tambem pode ser pega, colocada e girada.

## Emitido quando o jogador pede para dormir.
signal sleep_requested(bed: Bed)

const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const GROUP: StringName = &"beds"
## Distancia maxima (pixels) entre os pes do jogador e o pe' da cama.
const INTERACT_RANGE: float = 30.0
## Nas camas do catalogo: distancia maxima ate a borda da cama, em qualquer lado.
const SIDE_RANGE: float = 16.0
## Distancia do aviso ate o alto do desenho.
const PROMPT_GAP: float = 12.0

@onready var _prompt: Label = $Prompt

var _player: Node2D
var enabled: bool = true


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


func can_interact() -> bool:
	if not enabled:
		return false
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null or not _player.is_inside_tree():
		return false
	if _player.has_method("is_control_enabled") and not bool(_player.call("is_control_enabled")):
		return false
	if is_movable():
		return FurniturePlacer.distance_to_rect(get_footprint(), _player.global_position) <= SIDE_RANGE
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(INTERACT_ACTION) and is_visible_in_tree() and can_interact():
		get_viewport().set_input_as_handled()
		request_sleep()


## Pede para dormir (tecla E ou testes).
func request_sleep() -> void:
	sleep_requested.emit(self)


func apply_piece() -> void:
	super()
	var prompt := get_node_or_null("Prompt") as Label
	if is_movable() and prompt != null:
		var height := prompt.size.y
		prompt.position.y = -FurnitureCatalog.view_size(piece_id, orientation).y - PROMPT_GAP
		prompt.size.y = height


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact()
