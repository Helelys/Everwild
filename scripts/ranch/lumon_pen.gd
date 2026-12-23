class_name LumonPen
extends Node2D
## Cercado com Lumons de criacao a' mostra (2026-12-22): o do fazendeiro, na
## floresta. Cada um tem a sua fatia do cercado; de noite dormem (main.gd
## avisa o grupo).

const GROUP: StringName = &"lumon_pens"
const LUMON_SCENE := preload("res://scenes/ranch/ranch_lumon.tscn")

@export var configs: Array[RanchConfig] = []
## Area do passeio, relativa ao cercado.
@export var area: Rect2 = Rect2()

var _lumons: Array[RanchLumon] = []


func _ready() -> void:
	add_to_group(GROUP)
	var slice := Vector2(area.size.x / maxi(1, configs.size()), area.size.y)
	for i in configs.size():
		var part := Rect2(area.position + Vector2(slice.x * i, 0), slice).grow_individual(-8, 0, -8, 0)
		var lumon := LUMON_SCENE.instantiate() as RanchLumon
		lumon.name = configs[i].lumon_name
		lumon.setup(Vector2.ZERO, configs[i], randi(), _lumons)
		lumon.pen_in(part, part.get_center())
		add_child(lumon)
		_lumons.append(lumon)


func get_lumons() -> Array[RanchLumon]:
	return _lumons


func set_night(night: bool) -> void:
	for lumon in _lumons:
		lumon.set_night(night)
