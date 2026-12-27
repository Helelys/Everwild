class_name LumonInstance
extends RefCounted
## Um Lumon do jogador (2026-12-22): especie, nivel, XP, vida e a ficha de
## ataques. A equipe (ate' 6) e a reserva em GameState sao listas destes.
## Os valores da especie (atributos base, ataques por nivel) continuam em
## MonsterCatalog / LumonProgression; aqui fica so' o que muda com o jogo.

var species_id: StringName = &""
## Aparencia dentro da especie (MonsterData.variants); 0 = a normal.
var variant: int = 0
var level: int = 1
var xp: int = 0
## Vida atual; -1 = cheia.
var hp: int = -1
## Todos os ataques que sabe, na ordem da ficha: os max_moves primeiros vao
## para a batalha, o resto fica na reserva.
var moves: Array[StringName] = []
## Bonus do prato do dia (2026-12-23): atributo e fracao (0.1 = +10%). Vale ate'
## dormir; um prato novo troca o anterior. Nao vai para o jogo salvo, que so'
## e' gravado de manha.
var meal_stat: StringName = &""
var meal_bonus: float = 0.0


## Lumon novo da especie no nivel dado, com os ataques desse nivel.
static func create(id: StringName, at_level: int = 1, look: int = 0) -> LumonInstance:
	var inst := LumonInstance.new()
	inst.species_id = id
	inst.variant = look
	inst.level = LumonProgression.clamp_level(at_level)
	var monster := inst.get_monster()
	if monster != null:
		inst.moves = LumonProgression.known_moves_at(monster, inst.level)
	return inst


func get_monster() -> MonsterData:
	return MonsterCatalog.get_monster(species_id) if MonsterCatalog.has_monster(species_id) else null


func get_display_name() -> String:
	var monster := get_monster()
	return monster.display_name if monster != null else String(species_id)


func get_max_hp() -> int:
	var monster := get_monster()
	return with_meal(&"hp", LumonProgression.max_hp_at(monster, level)) if monster != null else 0


## Valor de um atributo com o bonus do prato do dia.
func with_meal(stat: StringName, value: int) -> int:
	return value + maxi(1, roundi(value * meal_bonus)) if stat == meal_stat and meal_bonus > 0.0 else value


## Bonus do prato do dia. No de HP, a vida atual sobe junto com a maxima.
func set_meal(stat: StringName, bonus: float) -> void:
	clear_meal()
	var before := get_max_hp()
	meal_stat = stat
	meal_bonus = bonus
	if hp > 0:
		hp += get_max_hp() - before


## Fim do bonus (ao dormir); a vida volta a caber no maximo.
func clear_meal() -> void:
	meal_stat = &""
	meal_bonus = 0.0
	if hp >= 0:
		hp = get_hp()


func get_hp() -> int:
	var maximum := get_max_hp()
	return maximum if hp < 0 else clampi(hp, 0, maximum)


func set_hp(value: int) -> void:
	hp = clampi(value, 0, get_max_hp())


func is_fainted() -> bool:
	return get_monster() != null and get_hp() <= 0


func is_hp_full() -> bool:
	return get_hp() >= get_max_hp()


## Cura `amount` pontos. Devolve quanto curou.
func heal(amount: int) -> int:
	if get_monster() == null or amount <= 0:
		return 0
	var before := get_hp()
	set_hp(before + amount)
	return get_hp() - before


func xp_to_next() -> int:
	return LumonProgression.xp_to_next(level)


## Ataques que sabe, na ordem da ficha (copia).
func known_moves() -> Array[StringName]:
	if moves.is_empty() and get_monster() != null:
		moves = LumonProgression.known_moves_at(get_monster(), level)
	return moves.duplicate()


## Os que vao para a batalha (copia).
func battle_moves() -> Array[StringName]:
	return known_moves().slice(0, LumonProgression.config().max_moves)


func swap_moves(index_a: int, index_b: int) -> bool:
	var known := known_moves()
	if index_a == index_b or index_a < 0 or index_b < 0 or index_a >= known.size() or index_b >= known.size():
		return false
	var held := known[index_a]
	known[index_a] = known[index_b]
	known[index_b] = held
	moves = known
	return true


func set_move_order(order: Array[StringName]) -> bool:
	var known := known_moves()
	if order.size() != known.size():
		return false
	for move_id: StringName in order:
		if not known.has(move_id) or order.count(move_id) != 1:
			return false
	moves = order.duplicate()
	return true


## Coloca no nivel (testes/depuracao): atributos e ataques do nivel, vida cheia.
func set_level(value: int) -> void:
	level = LumonProgression.clamp_level(value)
	xp = 0
	hp = -1
	moves.clear()
	if get_monster() != null:
		moves = LumonProgression.known_moves_at(get_monster(), level)


## Soma XP e sobe de nivel quantas vezes couber. A cada nivel a vida maxima
## cresce e a atual sobe junto; ataques novos entram na ficha (nada e'
## esquecido; se a batalha estiver cheia, o mais fraco vai para a reserva).
## Devolve {xp, levels, level, learned, benched}.
func add_xp(amount: int) -> Dictionary:
	var result := {"xp": 0, "levels": 0, "level": level,
		"learned": [] as Array[StringName], "benched": [] as Array[StringName]}
	var monster := get_monster()
	if monster == null or amount <= 0 or level >= LumonProgression.max_level():
		return result
	result["xp"] = amount
	xp += amount
	var known := known_moves()
	while level < LumonProgression.max_level() and xp >= xp_to_next():
		xp -= xp_to_next()
		var old_max := get_max_hp()
		var old_hp := get_hp()
		level += 1
		result["levels"] = int(result["levels"]) + 1
		# Desmaiado (0) continua desmaiado ao subir de nivel.
		if hp > 0:
			hp = clampi(old_hp + get_max_hp() - old_max, 0, get_max_hp())
		for move_id: StringName in LumonProgression.moves_learned_between(monster, level - 1, level):
			if known.has(move_id):
				continue
			var benched := LumonProgression.learn_known(known, move_id)
			(result["learned"] as Array).append(move_id)
			if benched != &"":
				(result["benched"] as Array).append(benched)
	if level >= LumonProgression.max_level():
		xp = 0
	moves = known
	result["level"] = level
	return result


func to_save() -> Dictionary:
	var list: Array = []
	for move: StringName in moves:
		list.append(String(move))
	return {"especie": String(species_id), "nivel": level, "xp": xp, "vida": hp, "ataques": list, "aparencia": variant}


## Volta do jogo salvo; null se a especie nao existir mais.
static func from_save(data: Dictionary) -> LumonInstance:
	var id := StringName(str(data.get("especie", "")))
	if not MonsterCatalog.has_monster(id):
		return null
	var inst := LumonInstance.new()
	inst.species_id = id
	inst.level = LumonProgression.clamp_level(int(data.get("nivel", 1)))
	inst.variant = int(data.get("aparencia", 0))
	inst.xp = int(data.get("xp", 0))
	inst.hp = int(data.get("vida", -1))
	for move: Variant in data.get("ataques", []):
		inst.moves.append(StringName(str(move)))
	# Se a lista da especie mudou desde o jogo salvo, os ataques que o nivel ja'
	# alcancou entram no fim da ficha (os da batalha ficam como estavam).
	if not inst.moves.is_empty():
		for move_id in LumonProgression.known_moves_at(inst.get_monster(), inst.level):
			if not inst.moves.has(move_id):
				inst.moves.append(move_id)
	return inst
