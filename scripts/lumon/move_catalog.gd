class_name MoveCatalog
extends RefCounted
## Catalogo de ataques dos Lumons e o que cada elemento aprende por nivel.
##
## Todo Lumon nasce com Investida (Normal). Os demais ataques vem do elemento:
## cada elemento ensina 4 ataques (niveis 3, 6, 10 e 15). Lumons de dois
## elementos aprendem as duas listas. Na batalha o Lumon leva no maximo
## ProgressionConfig.max_moves ataques; ao aprender mais um, sai o de menor
## `rank` (ver LumonProgression.learn).
##
## Tipos: DAMAGE (dano = dano base * power / 100 * vantagem elemental), HEAL
## (cura ProgressionConfig.heal_ratio da vida maxima), GUARD (+1 estagio de
## defesa no proprio Lumon) e WEAKEN (-1 estagio de ataque no adversario).

enum Kind { DAMAGE, HEAL, GUARD, WEAKEN }

const TACKLE: StringName = &"tackle"

## id -> {name, element, kind, power, rank}. `rank` decide quem sai quando ha
## ataques demais (ataques de dano: o proprio power; status: 115).
const MOVES := {
	# Normal
	&"tackle": {"name": "Investida", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "power": 100, "rank": 100},
	&"roar": {"name": "Rugido", "element": MonsterData.Element.NORMAL, "kind": Kind.WEAKEN, "power": 0, "rank": 115},
	&"slam": {"name": "Pancada", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "power": 150, "rank": 150},
	&"fury_strike": {"name": "Golpe Feroz", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "power": 190, "rank": 190},
	# Fogo
	&"ember": {"name": "Brasa", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "power": 120, "rank": 120},
	&"smoke": {"name": "Fumaca", "element": MonsterData.Element.FIRE, "kind": Kind.WEAKEN, "power": 0, "rank": 115},
	&"flame": {"name": "Labareda", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "power": 160, "rank": 160},
	&"inferno": {"name": "Inferno", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "power": 200, "rank": 200},
	# Agua
	&"water_jet": {"name": "Jato d'Agua", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "power": 120, "rank": 120},
	&"mist": {"name": "Nevoa", "element": MonsterData.Element.WATER, "kind": Kind.HEAL, "power": 0, "rank": 115},
	&"wave": {"name": "Onda", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "power": 160, "rank": 160},
	&"tidal": {"name": "Maremoto", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "power": 200, "rank": 200},
	# Grama
	&"razor_leaf": {"name": "Folha Navalha", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "power": 120, "rank": 120},
	&"bark": {"name": "Casca Dura", "element": MonsterData.Element.GRASS, "kind": Kind.GUARD, "power": 0, "rank": 115},
	&"vine_whip": {"name": "Chicote de Cipo", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "power": 160, "rank": 160},
	&"leaf_storm": {"name": "Tempestade de Folhas", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "power": 200, "rank": 200},
}

## Elemento -> [[nivel, ataque], ...] (em ordem de nivel).
const LEARNSETS := {
	MonsterData.Element.NORMAL: [[6, &"roar"], [10, &"slam"], [15, &"fury_strike"]],
	MonsterData.Element.FIRE: [[3, &"ember"], [6, &"smoke"], [10, &"flame"], [15, &"inferno"]],
	MonsterData.Element.WATER: [[3, &"water_jet"], [6, &"mist"], [10, &"wave"], [15, &"tidal"]],
	MonsterData.Element.GRASS: [[3, &"razor_leaf"], [6, &"bark"], [10, &"vine_whip"], [15, &"leaf_storm"]],
}


static func has_move(move_id: StringName) -> bool:
	return MOVES.has(move_id)


static func get_move(move_id: StringName) -> Dictionary:
	return MOVES.get(move_id, {})


static func move_name(move_id: StringName) -> String:
	return String(get_move(move_id).get("name", String(move_id)))


static func move_element(move_id: StringName) -> MonsterData.Element:
	return get_move(move_id).get("element", MonsterData.Element.NORMAL)


static func move_kind(move_id: StringName) -> Kind:
	return get_move(move_id).get("kind", Kind.DAMAGE)


static func move_power(move_id: StringName) -> int:
	return int(get_move(move_id).get("power", 0))


static func move_rank(move_id: StringName) -> int:
	return int(get_move(move_id).get("rank", 0))


static func is_damage(move_id: StringName) -> bool:
	return move_kind(move_id) == Kind.DAMAGE


## Descricao curta para a interface (ex.: "Fogo  Poder 120" / "Agua  Cura").
static func move_summary(move_id: StringName) -> String:
	var element := MonsterData.element_name(move_element(move_id))
	match move_kind(move_id):
		Kind.HEAL:
			return "%s  Cura" % element
		Kind.GUARD:
			return "%s  Defesa +" % element
		Kind.WEAKEN:
			return "%s  Ataque -" % element
	return "%s  Poder %d" % [element, move_power(move_id)]


## Ataques que um Lumon aprende em cada nivel: [[nivel, ataque], ...] em ordem
## (Investida no nivel 1; elementos na ordem principal -> secundario).
static func learnset(monster: MonsterData) -> Array:
	var entries: Array = [[1, TACKLE]]
	if monster == null:
		return entries
	for element: MonsterData.Element in monster.get_elements():
		for entry: Array in LEARNSETS.get(element, []):
			entries.append(entry)
	# Ordena por nivel mantendo a ordem principal -> secundario no empate
	# (sort_custom nao e' estavel).
	var ordered: Array = []
	for level in range(1, 100):
		for entry: Array in entries:
			if int(entry[0]) == level:
				ordered.append(entry)
	return ordered
