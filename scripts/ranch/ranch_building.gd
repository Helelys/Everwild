class_name RanchBuilding
extends StaticBody2D
## Predio de criacao na fazenda (2026-12-22). Enquanto e' obra mostra o
## canteiro e a porta nao abre; pronto, a porta leva a sala. Quem o cria e
## coloca no lugar e' o RanchYard, a partir de Ranch.

@export var house: StringName = &""
@export var site_texture: Texture2D
@export var built_texture: Texture2D

@onready var _sprite: Sprite2D = $Sprite
@onready var _door: Node2D = $Door


func _ready() -> void:
	refresh()


## Obra ou predio pronto, conforme Ranch.
func refresh() -> void:
	var built := Ranch.is_built(house)
	_sprite.texture = built_texture if built else site_texture
	_sprite.scale = FineSprite.SCALE
	_sprite.offset = Vector2(0, 1.0 / _sprite.scale.y - _sprite.texture.get_height() * 0.5)
	_door.visible = built
	_door.process_mode = Node.PROCESS_MODE_INHERIT if built else Node.PROCESS_MODE_DISABLED


func is_site() -> bool:
	return Ranch.stage(house) == Ranch.Stage.SITE


func contains_point(point: Vector2) -> bool:
	return _sprite.get_rect().has_point(_sprite.to_local(point))
