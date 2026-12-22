class_name Sprinkler
extends StaticBody2D
## Irrigador (2026-12-22): fica numa casa livre da fazenda e rega os lotes em
## volta toda manha (main.gd, depois de os lotes virarem o dia) e na hora em que
## e' colocado. Alcance por material (decisao do usuario):
## - cobre: os 4 lotes do lado (cruz);
## - esmeralda: os 8 em volta (3x3);
## - obsidiana: os 24 em volta (5x5).
## Sai da bancada de trabalho (assets/data/crafting.tres); quem coloca e
## recolhe e' o PlaceablePlacer, como o bau e a bancada.

const GROUP: StringName = &"sprinklers"
const COPPER: StringName = &"sprinkler_copper"
const EMERALD: StringName = &"sprinkler_emerald"
const OBSIDIAN: StringName = &"sprinkler_obsidian"
const IDS: Array[StringName] = [COPPER, EMERALD, OBSIDIAN]
const FARM_FIELD_NODE := "FarmingField"
const TILE := 16

@export var item_id: StringName = COPPER


func _ready() -> void:
	add_to_group(GROUP)
	PlaceableCatalog.dress_sprite($Sprite as Sprite2D, item_id)


## Casas regadas, relativas a do irrigador.
static func offsets(id: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if id == COPPER:
		out = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
		return out
	var r := 2 if id == OBSIDIAN else 1
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x != 0 or y != 0:
				out.append(Vector2i(x, y))
	return out


## Casa da grade onde o irrigador esta' (a base fica no pe' da casa).
func get_cell() -> Vector2i:
	var center := global_position - Vector2(0, TILE * 0.5)
	return Vector2i(floori(center.x / TILE), floori(center.y / TILE))


## Casas que este irrigador rega.
func get_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var here := get_cell()
	for offset in offsets(item_id):
		out.append(here + offset)
	return out


## Rega os lotes do alcance. Devolve quantos foram regados agora.
func water() -> int:
	var field := _field()
	if field == null:
		return 0
	var count := 0
	for cell in get_cells():
		var plot: Node = field.call("get_plot_at", cell)
		if plot != null and not bool(plot.get("watered")) and bool(plot.call("water").get("performed", false)):
			count += 1
	return count


func _field() -> Node:
	var node: Node = get_parent()
	while node != null:
		var field := node.find_child(FARM_FIELD_NODE, true, false)
		if field != null:
			return field
		node = node.get_parent()
	return null
