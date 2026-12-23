class_name RanchInterior
extends RegionBase
## Predio de criacao por dentro (2026-12-22): solta os Lumons, mostra os
## produtos e poe todo mundo para dormir de noite. main.gd avisa a hora
## (set_night) e chama refresh_products() quando a contagem muda. A cena precisa
## de "RoomArt" (Sprite2D), "Entities/Products" (ProductSpot) e
## "Entities/Feeder" (TroughSpot).

const LUMON_SCENE := preload("res://scenes/ranch/ranch_lumon.tscn")

@export var config: RanchConfig

var _lumons: Array[RanchLumon] = []


func _ready() -> void:
	refresh()


## Moradores e produtos de agora (main.gd chama ao entrar: pode ter chegado gente).
func refresh() -> void:
	while _lumons.size() > Ranch.lumons(config.id):
		var gone: RanchLumon = _lumons.pop_back()
		get_entities().remove_child(gone)
		gone.queue_free()
	for i in range(_lumons.size(), Ranch.lumons(config.id)):
		var lumon := LUMON_SCENE.instantiate() as RanchLumon
		lumon.name = "%s%d" % [config.lumon_name, i + 1]
		var bed := config.beds[i % config.beds.size()] + Vector2(0, 6) * floorf(float(i) / config.beds.size())
		lumon.setup(bed, config, randi(), _lumons)
		get_entities().add_child(lumon)
		_lumons.append(lumon)
	refresh_products()
	refresh_trough()


func get_lumons() -> Array[RanchLumon]:
	return _lumons


func get_products() -> ProductSpot:
	return get_entities().get_node("Products") as ProductSpot


func get_trough() -> TroughSpot:
	return get_entities().get_node("Feeder") as TroughSpot


func refresh_trough() -> void:
	get_trough().show_feed(Ranch.feed(config.id), config.trough_size)


func refresh_products() -> void:
	get_products().show_products(Ranch.stock(config.id))


## `at_once`: o jogador acabou de entrar, entao eles ja' estao dormindo.
func set_night(night: bool, at_once: bool = false) -> void:
	($RoomArt as Sprite2D).texture = config.night_art if night else config.day_art
	for lumon in _lumons:
		lumon.set_night(night, at_once)
