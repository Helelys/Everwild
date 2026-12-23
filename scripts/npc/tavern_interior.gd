class_name TavernInterior
extends RegionBase
## Salao da taverna (2026-12-23): de noite os moradores chegam (TownLife) e
## conversam. Em cada mesa alguem "fala" de tempos em tempos (um balao com um
## desenho) e outra pessoa da mesma mesa responde.

const TABLE_PREFIX := "TavernTable"
## Distancia (px) entre a mesa e quem esta' sentado nela.
const TABLE_RANGE := 40.0

## Segundos entre duas falas numa mesa, e ate' a resposta.
@export var talk_pause := Vector2(1.8, 4.2)
@export var reply_delay := Vector2(0.7, 1.2)
## Chance de alguem responder.
@export var reply_chance: float = 0.75

## Mesa -> segundos ate' a proxima fala.
var _waits: Dictionary = {}
## Mesa -> quem falou por ultimo.
var _last: Dictionary = {}


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	for table in tables():
		_waits[table] = float(_waits.get(table, randf_range(0.3, talk_pause.y))) - delta
		if _waits[table] <= 0.0:
			_waits[table] = randf_range(talk_pause.x, talk_pause.y)
			chat(table)


func tables() -> Array[Node2D]:
	var out: Array[Node2D] = []
	for child in get_entities().get_children():
		if String(child.name).begins_with(TABLE_PREFIX):
			out.append(child as Node2D)
	return out


## Moradores sentados a esta mesa.
func guests(table: Node2D) -> Array[Npc]:
	var out: Array[Npc] = []
	for child in get_entities().get_children():
		var npc := child as Npc
		if npc != null and npc.is_present() and npc.is_sitting() \
				and npc.global_position.distance_to(table.global_position) < TABLE_RANGE:
			out.append(npc)
	return out


## Uma fala na mesa e, talvez, a resposta. Devolve quem falou (null = ninguem:
## quem esta' sozinho ou conversando com o jogador fica quieto).
func chat(table: Node2D) -> Npc:
	var present := guests(table)
	var free := present.filter(func(npc: Npc) -> bool: return not npc.is_talking())
	if present.size() < 2 or free.is_empty():
		return null
	var speakers := free.filter(func(npc: Npc) -> bool: return npc != _last.get(table))
	var speaker: Npc = (speakers if not speakers.is_empty() else free).pick_random()
	_last[table] = speaker
	SpeechBubble.pop(speaker)
	var others := free.filter(func(npc: Npc) -> bool: return npc != speaker)
	if not others.is_empty() and randf() < reply_chance:
		var other: Npc = others.pick_random()
		var reply := create_tween()
		reply.tween_interval(randf_range(reply_delay.x, reply_delay.y))
		reply.tween_callback(func() -> void:
			if is_instance_valid(other) and other.is_sitting() and not other.is_talking():
				_last[table] = other
				SpeechBubble.pop(other))
	return speaker
