class_name GameState
extends RefCounted
## Estado global da partida (mantido em memoria durante a sessao).
##
## Guarda a escolha do monstro inicial feita na tela de selecao e, a partir da
## Etapa 7, o bau de almas (SoulInventory) e o progresso simples de nivel do
## jogador (XP ganho vencendo criaturas selvagens, usado como bonus na chance
## de recompensa). Por ser estado estatico de classe, sobrevive a troca da cena
## de selecao para a cena principal e a todas as transicoes entre regioes
## (fazenda/floresta), sem recriar nada. Ainda nao existe salvamento em disco:
## tudo vale para a sessao atual.

## XP necessaria para subir do nivel 1 para o 2 (cada nivel custa BASE * nivel).
const XP_PER_LEVEL: int = 30
## Nivel maximo do jogador (o bonus de chance para de crescer aqui).
const MAX_PLAYER_LEVEL: int = 6

static var _selected_monster_id: StringName = &""
static var _selection_confirmed: bool = false
static var _soul_inventory: SoulInventory = SoulInventory.new()
static var _player_level: int = 1
static var _player_xp: int = 0
## Vida atual do monstro parceiro (-1 = cheia). A vida continua de uma batalha
## para a outra; com 0 ele nao luta ate ser curado (hospital ou pocao).
static var _monster_hp: int = -1
## Nivel, XP (dentro do nivel) e ataques do Lumon parceiro (LumonProgression).
static var _monster_level: int = 1
static var _monster_xp: int = 0
static var _monster_moves: Array[StringName] = []
## Caverna (2026-12-21): andar onde o jogador entra/esta' e o mais alto ja'
## visitado (define as paradas do elevador).
static var _cave_floor: int = 1
static var _cave_best_floor: int = 0
## Ja' chegou ao topo da montanha (o elevador ganha a parada "Topo").
static var _volcano_visited: bool = false
## Nivel da casa do jogador (2026-12-21): 0 = cabana; as reformas da
## marceneira sobem (HouseUpgrades).
static var _house_level: int = 0
## Coqueiros da praia (2026-12-22): palm_id -> dia em que o coco foi colhido.
static var _coconut_days: Dictionary = {}
## Etapa da missao do pescador (ThalassorQuest.Stage), 2026-12-22.
static var _thalassor_stage: int = 0
## Dia guardado pela missao do Thalassor (o dia do 'me deixa em paz' e, depois,
## o do primeiro silencio; a carta chega 3 dias depois).
static var _thalassor_day: int = 0


## Registra o monstro escolhido pelo jogador (chamado pela selecao inicial).
static func confirm_monster_selection(monster_id: StringName) -> bool:
	if not MonsterCatalog.has_monster(monster_id):
		push_warning("GameState: monstro desconhecido '%s'." % monster_id)
		return false
	_selected_monster_id = monster_id
	_selection_confirmed = true
	_reset_partner()
	return true


## True depois da confirmacao da escolha em uma nova partida.
static func is_selection_confirmed() -> bool:
	return _selection_confirmed


## Id do monstro escolhido (&"" se a selecao ainda nao foi confirmada).
static func get_selected_monster_id() -> StringName:
	return _selected_monster_id if _selection_confirmed else &""


## Dados completos do monstro escolhido (null se nada foi confirmado).
static func get_selected_monster() -> MonsterData:
	var monster_id := get_selected_monster_id()
	if monster_id.is_empty():
		return null
	return MonsterCatalog.get_monster(monster_id)


## Limpa a escolha (usado ao iniciar uma nova partida e nos testes).
static func clear_selection() -> void:
	_selected_monster_id = &""
	_selection_confirmed = false
	_reset_partner()


## Bau de almas da partida (capacidade 5); fonte unica para paineis e testes.
static func get_soul_inventory() -> SoulInventory:
	return _soul_inventory


## Esvazia o bau de almas (nova partida/testes).
static func clear_souls() -> void:
	_soul_inventory.clear()


## Nivel atual do jogador (1 no inicio da partida).
static func get_player_level() -> int:
	return _player_level


## XP acumulada dentro do nivel atual (0 .. xp_to_next - 1).
static func get_player_xp() -> int:
	return _player_xp


## XP necessaria para o proximo nivel (0 no nivel maximo).
static func get_xp_to_next_level() -> int:
	if _player_level >= MAX_PLAYER_LEVEL:
		return 0
	return XP_PER_LEVEL * _player_level


## Soma XP de batalha e sobe de nivel quantas vezes couber. Devolve os niveis ganhos.
static func add_battle_xp(amount: int) -> int:
	if amount <= 0 or _player_level >= MAX_PLAYER_LEVEL:
		return 0
	var levels_gained: int = 0
	_player_xp += amount
	while _player_level < MAX_PLAYER_LEVEL:
		var needed: int = get_xp_to_next_level()
		if _player_xp < needed:
			break
		_player_xp -= needed
		_player_level += 1
		levels_gained += 1
	if _player_level >= MAX_PLAYER_LEVEL:
		_player_xp = 0
	return levels_gained


## Volta nivel e XP ao inicio (usado pelos testes).
static func reset_progress() -> void:
	_player_level = 1
	_player_xp = 0
	_cave_floor = 1
	_cave_best_floor = 0
	_volcano_visited = false
	_house_level = 0
	_coconut_days.clear()
	_thalassor_stage = 0
	_thalassor_day = 0


# --------------------------------------------------------------- casa

## Nivel da casa (0 = cabana do comeco).
static func get_house_level() -> int:
	return _house_level


static func set_house_level(value: int) -> void:
	_house_level = maxi(0, value)


# --------------------------------------------------------------- coqueiros

## Dia em que o coco deste coqueiro foi colhido (-1 = nunca).
static func get_coconut_day(palm_id: StringName) -> int:
	return int(_coconut_days.get(palm_id, -1))


static func set_coconut_day(palm_id: StringName, day: int) -> void:
	_coconut_days[palm_id] = day


# --------------------------------------------------------------- caverna

## Andar da caverna em que o jogador entra (ou esta').
static func get_cave_floor() -> int:
	return _cave_floor


## Escolhe o andar da proxima entrada e marca como visitado.
static func set_cave_floor(floor_number: int) -> void:
	_cave_floor = maxi(1, floor_number)
	_cave_best_floor = maxi(_cave_best_floor, _cave_floor)


## Andar mais alto ja' visitado (0 = nunca entrou).
static func get_cave_best_floor() -> int:
	return _cave_best_floor


## Topo da montanha (o vulcao) ja' visitado.
static func is_volcano_visited() -> bool:
	return _volcano_visited


static func set_volcano_visited(value: bool) -> void:
	_volcano_visited = value


# ------------------------------------------------------------ vida do parceiro

## Vida maxima do monstro parceiro (0 sem monstro escolhido).
static func get_monster_max_hp() -> int:
	var monster := get_selected_monster()
	return LumonProgression.max_hp_at(monster, _monster_level) if monster != null else 0


## Vida atual do monstro parceiro (cheia ate a primeira batalha).
static func get_monster_hp() -> int:
	var maximum := get_monster_max_hp()
	if _monster_hp < 0:
		return maximum
	return clampi(_monster_hp, 0, maximum)


## Grava a vida do parceiro (fim da batalha). Fica entre 0 e o maximo.
static func set_monster_hp(hp: int) -> void:
	_monster_hp = clampi(hp, 0, get_monster_max_hp())


## True quando o parceiro esta sem vida e nao pode lutar.
static func is_monster_fainted() -> bool:
	return get_selected_monster() != null and get_monster_hp() <= 0


## True quando o parceiro esta com a vida cheia.
static func is_monster_hp_full() -> bool:
	return get_monster_hp() >= get_monster_max_hp()


## Cura o parceiro em `amount` pontos. Devolve quanto curou de fato.
static func heal_monster(amount: int) -> int:
	if get_selected_monster() == null or amount <= 0:
		return 0
	var before := get_monster_hp()
	set_monster_hp(before + amount)
	return get_monster_hp() - before


## Cura completa (hospital). Devolve quanto curou.
static func heal_monster_full() -> int:
	return heal_monster(get_monster_max_hp())


# ------------------------------------------------------------ nivel do parceiro

## Parceiro novo: nivel 1 (ou o maximo, com ProgressionConfig.starter_max_level
## ligado) e os ataques desse nivel.
static func _reset_partner() -> void:
	_monster_hp = -1
	_monster_level = LumonProgression.max_level() if LumonProgression.config().starter_max_level else 1
	_monster_xp = 0
	_monster_moves.clear()
	if get_selected_monster() != null:
		_monster_moves = LumonProgression.known_moves_at(get_selected_monster(), _monster_level)


## Nivel do Lumon parceiro (1..20).
static func get_monster_level() -> int:
	return _monster_level


## XP dentro do nivel atual.
static func get_monster_xp() -> int:
	return _monster_xp


## XP que falta juntar para o proximo nivel (0 no maximo).
static func get_monster_xp_to_next() -> int:
	return LumonProgression.xp_to_next(_monster_level)


## Ataques que o parceiro leva para a batalha: os max_moves primeiros da ficha
## (copia).
static func get_monster_moves() -> Array[StringName]:
	return get_monster_known_moves().slice(0, LumonProgression.config().max_moves)


## Todos os ataques que o parceiro sabe, na ordem da ficha: os max_moves
## primeiros vao para a batalha, o resto fica na reserva (copia).
static func get_monster_known_moves() -> Array[StringName]:
	if _monster_moves.is_empty() and get_selected_monster() != null:
		_monster_moves = LumonProgression.known_moves_at(get_selected_monster(), _monster_level)
	return _monster_moves.duplicate()


## Troca de lugar dois ataques da ficha (indices em get_monster_known_moves).
## E' assim que um ataque da reserva entra na batalha. False se algum indice
## for invalido ou forem iguais.
static func swap_monster_moves(index_a: int, index_b: int) -> bool:
	var known := get_monster_known_moves()
	if index_a == index_b or index_a < 0 or index_b < 0 or index_a >= known.size() or index_b >= known.size():
		return false
	var held := known[index_a]
	known[index_a] = known[index_b]
	known[index_b] = held
	_monster_moves = known
	return true


## Poe os ataques da ficha nesta ordem. Precisa ter exatamente os mesmos
## ataques; senao nada muda e devolve false.
static func set_monster_move_order(order: Array[StringName]) -> bool:
	var known := get_monster_known_moves()
	if order.size() != known.size():
		return false
	for move_id: StringName in order:
		if not known.has(move_id) or order.count(move_id) != 1:
			return false
	_monster_moves = order.duplicate()
	return true


## Coloca o parceiro num nivel (testes/depuracao): atributos e ataques do nivel,
## vida cheia.
static func set_monster_level(level: int) -> void:
	_monster_level = LumonProgression.clamp_level(level)
	_monster_xp = 0
	_monster_hp = -1
	_monster_moves.clear()
	if get_selected_monster() != null:
		_monster_moves = LumonProgression.known_moves_at(get_selected_monster(), _monster_level)


## Soma XP ao parceiro e sobe de nivel quantas vezes couber. A cada nivel a
## vida maxima cresce e a vida atual sobe junto; ataques novos entram na ficha
## (LumonProgression.learn_known: nada e' esquecido; se a batalha estiver
## cheia, o mais fraco vai para a reserva). Devolve {xp, levels, level,
## learned, benched} com os ataques aprendidos e os que sairam da batalha.
static func add_monster_xp(amount: int) -> Dictionary:
	var result := {"xp": 0, "levels": 0, "level": _monster_level,
		"learned": [] as Array[StringName], "benched": [] as Array[StringName]}
	var monster := get_selected_monster()
	if monster == null or amount <= 0 or _monster_level >= LumonProgression.max_level():
		return result
	result["xp"] = amount
	_monster_xp += amount
	var moves := get_monster_known_moves()
	while _monster_level < LumonProgression.max_level() and _monster_xp >= get_monster_xp_to_next():
		_monster_xp -= get_monster_xp_to_next()
		var old_max := get_monster_max_hp()
		var old_hp := get_monster_hp()
		_monster_level += 1
		result["levels"] = int(result["levels"]) + 1
		if _monster_hp >= 0:
			_monster_hp = clampi(old_hp + get_monster_max_hp() - old_max, 0, get_monster_max_hp())
		for move_id: StringName in LumonProgression.moves_learned_between(monster, _monster_level - 1, _monster_level):
			if moves.has(move_id):
				continue
			var benched := LumonProgression.learn_known(moves, move_id)
			(result["learned"] as Array).append(move_id)
			if benched != &"":
				(result["benched"] as Array).append(benched)
	if _monster_level >= LumonProgression.max_level():
		_monster_xp = 0
	_monster_moves = moves
	result["level"] = _monster_level
	if _monster_level >= 5:
		Achievements.unlock(&"level_5")
	return result


## Etapa da missao do Thalassor (ThalassorQuest.Stage): 0 = nao comecou.
static func get_thalassor_stage() -> int:
	return _thalassor_stage


static func set_thalassor_stage(stage: int) -> void:
	_thalassor_stage = stage


## Dia marcado pela missao do Thalassor (0 = nenhum).
static func get_thalassor_day() -> int:
	return _thalassor_day


static func set_thalassor_day(day: int) -> void:
	_thalassor_day = day


# --------------------------------------------------------------- salvamento

## Estado desta classe para o jogo salvo (ver scripts/save/save_game.gd).
static func to_save() -> Dictionary:
	var moves: Array = []
	for move: StringName in _monster_moves:
		moves.append(String(move))
	var coconuts := {}
	for palm: StringName in _coconut_days:
		coconuts[String(palm)] = int(_coconut_days[palm])
	return {
		"parceiro": String(_selected_monster_id), "escolhido": _selection_confirmed,
		"almas": Array(_soul_inventory.get_monster_ids()).map(func(id: StringName) -> String: return String(id)),
		"nivel_jogador": _player_level, "xp_jogador": _player_xp,
		"vida_parceiro": _monster_hp, "nivel_parceiro": _monster_level, "xp_parceiro": _monster_xp,
		"ataques": moves, "caverna_andar": _cave_floor, "caverna_recorde": _cave_best_floor, "vulcao": _volcano_visited,
		"casa": _house_level, "cocos": coconuts,
		"thalassor_etapa": _thalassor_stage, "thalassor_dia": _thalassor_day,
	}


## Volta ao estado salvo por to_save(). Chaves ausentes ficam no padrao.
static func load_save(data: Dictionary) -> void:
	clear_selection()
	reset_progress()
	_soul_inventory.clear()
	var partner := StringName(str(data.get("parceiro", "")))
	if bool(data.get("escolhido", false)) and MonsterCatalog.has_monster(partner):
		_selected_monster_id = partner
		_selection_confirmed = true
	for soul: Variant in data.get("almas", []):
		_soul_inventory.add_soul(StringName(str(soul)))
	_player_level = int(data.get("nivel_jogador", 1))
	_player_xp = int(data.get("xp_jogador", 0))
	_monster_hp = int(data.get("vida_parceiro", -1))
	_monster_level = int(data.get("nivel_parceiro", 1))
	_monster_xp = int(data.get("xp_parceiro", 0))
	_monster_moves.clear()
	for move: Variant in data.get("ataques", []):
		_monster_moves.append(StringName(str(move)))
	_cave_floor = int(data.get("caverna_andar", 1))
	_cave_best_floor = int(data.get("caverna_recorde", 0))
	_volcano_visited = bool(data.get("vulcao", false))
	_house_level = int(data.get("casa", 0))
	var coconuts: Variant = data.get("cocos", {})
	if coconuts is Dictionary:
		for palm: Variant in coconuts:
			_coconut_days[StringName(str(palm))] = int(coconuts[palm])
	_thalassor_stage = int(data.get("thalassor_etapa", 0))
	_thalassor_day = int(data.get("thalassor_dia", 0))
