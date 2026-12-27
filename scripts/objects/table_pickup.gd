class_name TablePickup
extends Node2D
## Itens deixados em cima de um movel (na cabana: o pacote de sementes e o
## totem de plantacao em cima da mesa). O jogador chega perto, olha para eles e
## aperta E: pickup_requested e' emitido e main.gd poe os itens na mochila e
## chama collect(), que tira os itens da mesa de vez.

## Emitido quando o jogador pede para pegar os itens (tecla E olhando para eles).
signal pickup_requested(pickup: TablePickup)

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")

const GROUP: StringName = &"pickups"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima (pixels) entre os pes do jogador e os itens.
const INTERACT_RANGE: float = 30.0

## Itens e quantidades (id do catalogo -> quantidade).
@export var items: Dictionary = {ItemData.CARROT_SEEDS: 9}
## Onde cada icone fica desenhado (em relacao a este no), na ordem de `items`.
@export var icon_offsets: Array[Vector2] = [Vector2(-7, -20), Vector2(7, -21)]

var _collected := false
var _player: Node2D
var _prompt: Label


func _ready() -> void:
	add_to_group(GROUP)
	var i := 0
	for item_id: StringName in items.keys():
		var icon := Sprite2D.new()
		icon.name = "Icon_%s" % item_id
		icon.texture = ItemData.icon(item_id)
		icon.scale = FineSprite.SCALE
		icon.position = icon_offsets[i] if i < icon_offsets.size() else Vector2(0, -20)
		add_child(icon)
		i += 1
	_prompt = Label.new()
	_prompt.name = "Prompt"
	_prompt.text = "[E] Pegar"
	_prompt.visible = false
	_prompt.position = Vector2(-20, -40)
	_prompt.size = Vector2(40, 10)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_prompt.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	_prompt.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_prompt.add_theme_constant_override("outline_size", 2)
	add_child(_prompt)


func is_collected() -> bool:
	return _collected


## Tira os itens da mesa (depois que main.gd os pos na mochila).
func collect() -> void:
	_collected = true
	visible = false
	set_physics_process(false)
	set_process_unhandled_input(false)


func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


func can_interact() -> bool:
	return not _collected and is_player_in_range() and not Player.in_cutscene(_player)


func _physics_process(_delta: float) -> void:
	_prompt.visible = can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or not can_interact():
		return
	get_viewport().set_input_as_handled()
	pickup_requested.emit(self)
