class_name ItemDrop
extends Node2D
## Item caido no chao (2026-12-20): madeira e pedra ao quebrar arvores e pedras.
##
## Nasce pulando para um lado, assenta, e depois de settle_time e' atraido
## para o jogador quando ele chega a magnet_radius, acelerando ate' entrar na
## mochila. Com a mochila sem espaco para ele, fica parado no chao.
## Cada ItemDrop vale 1 unidade do item.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const GROUP: StringName = &"item_drops"
const HOP_TIME: float = 0.35
const HOP_HEIGHT: float = 10.0

## Emitido quando o item entra na mochila.
signal collected(item_id: StringName)

var item_id: StringName = &""
var _inventory: Inventory
var _player: Node2D
var _config: GatheringConfig
var _sprite: Sprite2D
var _shadow: Sprite2D
var _age: float = 0.0
var _speed: float = 0.0
var _attracted: bool = false


## Prepara o item. `from` e' onde ele nasce; `to`, onde ele cai.
func setup(id: StringName, inventory: Inventory, player: Node2D, config: GatheringConfig,
		from: Vector2, to: Vector2) -> void:
	item_id = id
	_inventory = inventory
	_player = player
	_config = config
	position = from
	add_to_group(GROUP)
	_sprite = Sprite2D.new()
	_sprite.name = "Icon"
	_sprite.texture = load(ItemData.icon_path(id)) as Texture2D
	_sprite.offset = Vector2(0, -6)
	_sprite.scale = Vector2(0.75, 0.75)
	add_child(_sprite)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position", to, HOP_TIME).set_trans(Tween.TRANS_LINEAR)
	var hop := create_tween()
	hop.tween_property(_sprite, "position:y", -HOP_HEIGHT, HOP_TIME * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.tween_property(_sprite, "position:y", 0.0, HOP_TIME * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func is_attracted() -> bool:
	return _attracted


func _physics_process(delta: float) -> void:
	_age += delta
	if _player == null or not is_instance_valid(_player) or _inventory == null or _config == null:
		return
	if _age < HOP_TIME + _config.settle_time:
		return
	var to_player := _player.global_position - global_position
	var distance := to_player.length()
	if not _attracted:
		if distance > _config.magnet_radius or _inventory.space_for(item_id) < 1:
			return
		_attracted = true
	if _inventory.space_for(item_id) < 1:
		_attracted = false
		_speed = 0.0
		return
	if distance <= _config.collect_radius:
		if _inventory.add_item(item_id, 1) > 0:
			SfxPlayer.play(&"pickup")
			collected.emit(item_id)
			queue_free()
		return
	_speed = minf(_config.magnet_max_speed, _speed + _config.magnet_acceleration * delta)
	global_position += to_player / distance * minf(distance, _speed * delta)
