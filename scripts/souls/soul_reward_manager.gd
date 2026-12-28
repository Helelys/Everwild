class_name SoulRewardManager
extends RefCounted
## Decide a recompensa de uma batalha vencida contra um monstro selvagem (Etapa 7).
##
## Um unico sorteio por vitoria: o monstro derrotado pode deixar um rubi com a
## propria alma (chance `soul_chance` do catalogo + bonus por nivel do jogador).
## Nao ha almas repetidas no bau e o limite de 5 espacos e' respeitado; quando o
## rubi nao cabe ou a alma ja existe, o resultado explica o motivo sem alterar
## o inventario. Toda a aleatoriedade passa por um RandomNumberGenerator
## semeavel (os testes usam resolve_reward para casos deterministicos).

## A alma foi guardada em um rubi novo.
const RESULT_FOUND: StringName = &"found"
## O sorteio falhou: o monstro nao deixou rubi.
const RESULT_NO_DROP: StringName = &"no_drop"
## A alma existe, mas o bau de almas esta cheio.
const RESULT_FULL: StringName = &"full"
## A alma existe, mas a criatura ja tem sua alma guardada.
const RESULT_DUPLICATE: StringName = &"duplicate"
## Id de monstro invalido (nao deveria acontecer em batalha de verdade).
const RESULT_INVALID: StringName = &"invalid"

## Bonus de chance (pontos percentuais) por nivel do jogador acima do 1.
const LEVEL_CHANCE_BONUS: int = 5
## Teto da chance de recompensa (nunca 100%).
const MAX_SOUL_CHANCE: int = 95
## Divisor usado para converter atributos em XP de batalha.
const XP_STAT_DIVISOR: int = 4

var _rng := RandomNumberGenerator.new()
var _last_result: Dictionary = {}


## `seed_value` 0 sorteia uma semente nova; diferente de 0 fixa a sequencia.
func _init(seed_value: int = 0) -> void:
	set_seed(seed_value)


func set_seed(seed_value: int) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()


## Chance final (em %) de o monstro deixar a alma no nivel informado.
func effective_chance(monster: MonsterData, level: int = 1) -> int:
	if monster == null:
		return 0
	var bonus: int = maxi(0, level - 1) * LEVEL_CHANCE_BONUS
	return clampi(monster.soul_chance + bonus, 0, MAX_SOUL_CHANCE)


## XP ganho ao vencer o monstro (media dos atributos, minimo 1).
static func xp_reward_for(monster: MonsterData) -> int:
	if monster == null:
		return 0
	var total: int = monster.base_hp + monster.base_attack + monster.base_defense + monster.base_speed
	return maxi(1, total / XP_STAT_DIVISOR)


## Sorteia e resolve a recompensa usando o RNG interno (um unico sorteio).
func roll_reward(monster_id: StringName, inventory: SoulInventory = null, level: int = 1, look: int = 0) -> Dictionary:
	return resolve_reward(monster_id, inventory, level, _rng.randf() * 100.0, look)


## Resolve a recompensa para um valor de sorteio fixo (0 a 100), sem RNG.
func resolve_reward(monster_id: StringName, inventory: SoulInventory = null, level: int = 1,
		roll: float = 100.0, look: int = 0) -> Dictionary:
	var bag: SoulInventory = inventory if inventory != null else GameState.get_soul_inventory()
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	if monster == null:
		_last_result = _make_result(monster_id, "", false, RESULT_INVALID, 0, roll,
			"Recompensa ignorada: criatura desconhecida.", null, bag)
		return _last_result
	var chance: int = effective_chance(monster, level)
	var result: Dictionary = {}
	if roll >= float(chance):
		result = _make_result(monster_id, monster.display_name, false, RESULT_NO_DROP, chance, roll,
			"%s não deixou nenhum rubi." % monster.display_name, null, bag)
	elif bag.has_soul(monster_id):
		result = _make_result(monster_id, monster.display_name, false, RESULT_DUPLICATE, chance, roll,
			"Você já guarda a alma de %s." % monster.display_name, null, bag)
	elif bag.is_full():
		result = _make_result(monster_id, monster.display_name, false, RESULT_FULL, chance, roll,
			"Baú de almas cheio (%d/%d): o rubi de %s se desfez. Descarte um na aba Lumons (R)." % [bag.count(), bag.get_capacity(), monster.display_name],
			null, bag)
	else:
		var had_space: bool = bag.add_soul(monster_id, look)
		var soul: SoulData = SoulData.from_monster_data(monster, look) if had_space else null
		var message: String = "%s deixou um rubi com sua alma!" % monster.display_name
		result = _make_result(monster_id, monster.display_name, had_space,
			RESULT_FOUND if had_space else RESULT_FULL, chance, roll, message, soul, bag)
	_last_result = result
	return result


## Ultimo resultado entregue por resolve_reward/roll_reward ({} no inicio).
func get_last_result() -> Dictionary:
	return _last_result


func _make_result(monster_id: StringName, monster_name: String, found: bool, reason: StringName,
		chance: int, roll: float, message: String, soul: SoulData, bag: SoulInventory) -> Dictionary:
	return {
		"monster_id": monster_id,
		"monster_name": monster_name,
		"found": found,
		"reason": reason,
		"chance": chance,
		"roll": roll,
		"message": message,
		"soul": soul,
		"inventory_count": bag.count(),
		"inventory_capacity": bag.get_capacity(),
	}