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
## Tamanho maximo da equipe de batalha (decisao do usuario, 2026-12-22).
const TEAM_SIZE: int = 6

static var _selected_monster_id: StringName = &""
static var _selection_confirmed: bool = false
static var _soul_inventory: SoulInventory = SoulInventory.new()
static var _player_level: int = 1
static var _player_xp: int = 0
## Equipe (2026-12-22): ate' TEAM_SIZE Lumons; o 1o e' o parceiro. A vida
## continua de uma batalha para a outra; com 0 o Lumon nao luta ate ser curado.
static var _team: Array[LumonInstance] = []
## Despertados que nao cabem na equipe.
static var _reserve: Array[LumonInstance] = []
## Lumonario: especies vistas em batalha e despertadas (id -> true).
static var _seen: Dictionary = {}
static var _awakened: Dictionary = {}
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
## Predios de criacao: id -> {stage, x, y, lumons, stock} (ver Ranch).
static var _ranches: Dictionary = {}
## Vagas do quadro dos Lumons (2026-12-28): tarefa ou expedicao -> dados (LumonJobs).
static var _jobs: Dictionary = {}
static var _companion_out: bool = true
## Projetos da vila: id -> {stage, given} (ver VillageProjects), 2026-12-23.
static var _village: Dictionary = {}
## Receitas descobertas no fogao e especies com o prato favorito ja' conhecido
## (2026-12-23; usados como conjuntos).
static var _recipes: Dictionary = {}
static var _favorites: Dictionary = {}
## Roupas compradas no atelie (Wardrobe).
static var _outfits: Dictionary[StringName, bool] = {}
## Semente do cardapio da taverna nesta partida (0 = ainda nao sorteada).
static var _tavern_seed: int = 0
## O Anselmo ja' deu a vara de pesca (2026-12-23).
static var _rod_given: bool = false
## Jovens da vila com quem o jogador ja conversou (2026-12-27).
static var _met: Dictionary[StringName, bool] = {}
## Progresso da amizade com cada um (2026-12-27); quem le e escreve e' Friendship.
static var _friends: Dictionary[StringName, Dictionary] = {}
## Etapa da missao do pescador (ThalassorQuest.Stage), 2026-12-22.
static var _thalassor_stage: int = 0
## Dia guardado pela missao do Thalassor (o dia do 'me deixa em paz' e, depois,
## o do primeiro silencio; a carta chega 3 dias depois).
static var _thalassor_day: int = 0
## Missao principal (MainQuest): capitulo, etapa, oferendas e rubis guardados.
static var _main_quest: Dictionary = {}
## Presente da Iara (SecondLumon): "vitorias" e "entregue".
static var _second_lumon: Dictionary = {}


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


## Id do parceiro: o 1o da equipe (&"" se a selecao ainda nao foi confirmada).
static func get_selected_monster_id() -> StringName:
	if not _selection_confirmed:
		return &""
	return _team[0].species_id if not _team.is_empty() else _selected_monster_id


## Inicial escolhido no comeco da partida, mesmo que ja' tenha saido da equipe.
static func get_starter_id() -> StringName:
	return _selected_monster_id if _selection_confirmed else &""


## Andamento do segundo Lumon (o proprio registro: SecondLumon escreve nele).
static func second_lumon() -> Dictionary:
	return _second_lumon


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
	_ranches.clear()
	_jobs.clear()
	_companion_out = true
	_village.clear()
	_recipes.clear()
	_favorites.clear()
	_outfits.clear()
	_tavern_seed = 0
	_rod_given = false
	_met.clear()
	_friends.clear()
	_thalassor_stage = 0
	_thalassor_day = 0
	_main_quest = {}
	_second_lumon = {}


# --------------------------------------------------------------- casa

## Nivel da casa (0 = cabana do comeco).
static func get_house_level() -> int:
	return _house_level


static func set_house_level(value: int) -> void:
	_house_level = maxi(0, value)


# --------------------------------------------------------------- comida

## Anota uma receita. True se ela era nova.
static func learn_recipe(id: StringName) -> bool:
	var fresh := not _recipes.has(id)
	_recipes[id] = true
	return fresh


static func knows_recipe(id: StringName) -> bool:
	return _recipes.has(id)


static func recipe_count() -> int:
	return _recipes.size()


static func has_outfit(id: StringName) -> bool:
	return _outfits.has(id)


static func add_outfit(id: StringName) -> void:
	_outfits[id] = true


## True se o jogador ja' conversou com este jovem da vila.
static func has_met(id: StringName) -> bool:
	return _met.has(id)


static func meet(id: StringName) -> void:
	_met[id] = true


## Registro da amizade com `id` (criado vazio na primeira vez): "pontos",
## "conversa" (ultimo dia), "semana" e "presentes", "cenas" (vividas), "depois"
## (dia da cena, ate' a conversa seguinte), "gostos" (descobertos), "laco",
## "desafio" (ultima semana), "desafio_venceu" e "guardado" (pontos dos desafios).
static func friend_record(id: StringName) -> Dictionary:
	if not _friends.has(id):
		_friends[id] = {}
	return _friends[id]


## True se o Anselmo ja' deu a vara de pesca.
static func is_rod_given() -> bool:
	return _rod_given


static func set_rod_given(value: bool) -> void:
	_rod_given = value


## Semente que decide a ordem das receitas da taverna (sorteada no 1o uso).
static func get_tavern_seed() -> int:
	if _tavern_seed == 0:
		_tavern_seed = randi_range(1, 0x7fffffff)
	return _tavern_seed


static func set_tavern_seed(value: int) -> void:
	_tavern_seed = maxi(0, value)


## O favorito da especie passa a aparecer na ficha do Lumon.
static func learn_favorite(species: StringName) -> void:
	_favorites[species] = true


static func knows_favorite(species: StringName) -> bool:
	return _favorites.has(species)


## Fim do dia: os bonus dos pratos acabam.
static func clear_meals() -> void:
	for member in _team + _reserve:
		member.clear_meal()


# --------------------------------------------------------------- criacao

## Copia do estado do predio ({} = nunca comprado). Regras em Ranch.
static func get_ranch(house: StringName) -> Dictionary:
	return (_ranches.get(house, {}) as Dictionary).duplicate()


static func set_ranch(house: StringName, data: Dictionary) -> void:
	_ranches[house] = data.duplicate()


# --------------------------------------------------------------- vila

## Copia do progresso de um projeto da vila ({} = nada entregue). Regras em
## VillageProjects.
static func get_village_project(id: StringName) -> Dictionary:
	return (_village.get(id, {}) as Dictionary).duplicate(true)


static func set_village_project(id: StringName, data: Dictionary) -> void:
	_village[id] = data.duplicate(true)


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


# ------------------------------------------------------------ equipe (2026-12-22)

## Equipe de batalha (ate' TEAM_SIZE). O 1o e' o "parceiro": as funcoes
## get_monster_* / heal_monster / add_monster_xp valem para ele.
static func get_team() -> Array[LumonInstance]:
	return _team.duplicate()


## Lumons despertados fora da equipe, guardados no computador (fase 2).
static func get_reserve() -> Array[LumonInstance]:
	return _reserve.duplicate()


static func get_team_size() -> int:
	return _team.size()


static func get_team_member(index: int) -> LumonInstance:
	return _team[index] if index >= 0 and index < _team.size() else null


static func get_reserve_member(index: int) -> LumonInstance:
	return _reserve[index] if index >= 0 and index < _reserve.size() else null


## O parceiro (1o da equipe); null sem Lumon.
static func get_lead() -> LumonInstance:
	return _team[0] if not _team.is_empty() else null


## True se ninguem da equipe pode lutar (ou nao ha equipe).
static func is_team_fainted() -> bool:
	for member in _team:
		if not member.is_fainted():
			return false
	return true


## Primeiro da equipe que ainda pode lutar (-1 = nenhum).
static func first_able_index() -> int:
	for i in _team.size():
		if not _team[i].is_fainted():
			return i
	return -1


## Troca dois Lumons de lugar na equipe (o 1o vira o parceiro).
static func swap_team(index_a: int, index_b: int) -> bool:
	if index_a == index_b or index_a < 0 or index_b < 0 or index_a >= _team.size() or index_b >= _team.size():
		return false
	var held := _team[index_a]
	_team[index_a] = _team[index_b]
	_team[index_b] = held
	return true


## Manda um Lumon da equipe para a reserva (a equipe nunca fica vazia).
static func move_to_reserve(index: int) -> bool:
	if _team.size() <= 1 or index < 0 or index >= _team.size():
		return false
	_reserve.append(_team[index])
	_team.remove_at(index)
	return true


## Traz um Lumon da reserva para o fim da equipe (precisa de vaga).
static func move_to_team(reserve_index: int) -> bool:
	if _team.size() >= TEAM_SIZE or reserve_index < 0 or reserve_index >= _reserve.size():
		return false
	_team.append(_reserve[reserve_index])
	_reserve.remove_at(reserve_index)
	return true


## Troca um Lumon da equipe com um guardado, cada um no lugar do outro (para
## a equipe cheia).
static func swap_with_reserve(team_index: int, reserve_index: int) -> bool:
	if get_team_member(team_index) == null or get_reserve_member(reserve_index) == null:
		return false
	var held := _team[team_index]
	_team[team_index] = _reserve[reserve_index]
	_reserve[reserve_index] = held
	return true


## Liberta um Lumon da equipe ou do computador: ele vai embora para sempre. O
## ultimo da equipe nao pode sair. O Lumonario continua com a especie.
static func release_lumon(member: LumonInstance) -> bool:
	if member == null:
		return false
	if member in _reserve:
		_reserve.erase(member)
		return true
	if member not in _team or _team.size() <= 1:
		return false
	_team.erase(member)
	return true


## Quantos Lumons dessa especie o jogador tem (equipe e computador).
static func count_owned(id: StringName) -> int:
	var total := 0
	for member in _team + _reserve:
		if member.species_id == id:
			total += 1
	return total


## Poe um Lumon novo na equipe, ou na reserva com a equipe cheia. Devolve
## true se entrou na equipe.
static func add_lumon(inst: LumonInstance) -> bool:
	mark_awakened(inst.species_id)
	if _team.size() < TEAM_SIZE:
		_team.append(inst)
		return true
	_reserve.append(inst)
	return false


## A Iara desperta o rubi do espaco `soul_index`: o rubi e' gasto e o Lumon
## entra no `level` (VillageProjects.awaken_level). Devolve {performed, message, lumon, in_team}.
static func awaken_soul(soul_index: int, level: int = 1) -> Dictionary:
	var souls := _soul_inventory.get_souls()
	if soul_index < 0 or soul_index >= souls.size():
		return {"performed": false, "message": "Escolha um rubi."}
	var soul: SoulData = souls[soul_index]
	if not MonsterCatalog.has_monster(soul.monster_id) or not _soul_inventory.remove_soul(soul.monster_id):
		return {"performed": false, "message": "Esse rubi não pode ser despertado."}
	var inst := LumonInstance.create(soul.monster_id, level, soul.variant)
	var in_team := add_lumon(inst)
	var where := "entrou na sua equipe" if in_team else "foi para o computador (equipe cheia)"
	return {"performed": true, "lumon": inst, "in_team": in_team,
		"message": "%s despertou e %s!" % [inst.get_display_name(), where]}


# ------------------------------------------------------------ Lumonario

## Marca a especie como vista (enfrentada numa batalha).
static func mark_seen(id: StringName) -> void:
	if MonsterCatalog.has_monster(id):
		_seen[id] = true


static func mark_awakened(id: StringName) -> void:
	if MonsterCatalog.has_monster(id):
		_seen[id] = true
		_awakened[id] = true


static func is_seen(id: StringName) -> bool:
	return _seen.has(id)


static func is_awakened(id: StringName) -> bool:
	return _awakened.has(id)


static func awakened_count() -> int:
	return _awakened.size()


static func seen_count() -> int:
	return _seen.size()


# ------------------------------------------------------------ vida do parceiro

## Vida maxima do parceiro (0 sem Lumon).
static func get_monster_max_hp() -> int:
	var lead := get_lead()
	return lead.get_max_hp() if lead != null else 0


## Vida atual do parceiro (cheia ate a primeira batalha).
static func get_monster_hp() -> int:
	var lead := get_lead()
	return lead.get_hp() if lead != null else 0


## Grava a vida do parceiro. Fica entre 0 e o maximo.
static func set_monster_hp(hp: int) -> void:
	var lead := get_lead()
	if lead != null:
		lead.set_hp(hp)


## True quando o parceiro esta sem vida.
static func is_monster_fainted() -> bool:
	var lead := get_lead()
	return lead != null and lead.is_fainted()


static func is_monster_hp_full() -> bool:
	var lead := get_lead()
	return lead == null or lead.is_hp_full()


## Cura o parceiro em `amount` pontos. Devolve quanto curou de fato.
static func heal_monster(amount: int) -> int:
	var lead := get_lead()
	return lead.heal(amount) if lead != null else 0


## Cura completa (hospital e dormir): a equipe toda e a reserva. Devolve quanto curou.
static func heal_monster_full() -> int:
	var healed := 0
	for member in _team + _reserve:
		healed += member.heal(member.get_max_hp())
	return healed


# ------------------------------------------------------------ nivel do parceiro

## Parceiro novo: ProgressionConfig.starter_level (ou o maximo, com ProgressionConfig.starter_max_level
## ligado) e os ataques desse nivel.
static func _reset_partner() -> void:
	_team.clear()
	_reserve.clear()
	_seen.clear()
	_awakened.clear()
	if not _selection_confirmed or not MonsterCatalog.has_monster(_selected_monster_id):
		return
	var level := LumonProgression.max_level() if LumonProgression.config().starter_max_level \
		else LumonProgression.config().starter_level
	add_lumon(LumonInstance.create(_selected_monster_id, level))


## Nivel do parceiro (1 ate' LumonProgression.max_level()).
static func get_monster_level() -> int:
	var lead := get_lead()
	return lead.level if lead != null else 1


## XP dentro do nivel atual.
static func get_monster_xp() -> int:
	var lead := get_lead()
	return lead.xp if lead != null else 0


## XP que falta juntar para o proximo nivel (0 no maximo).
static func get_monster_xp_to_next() -> int:
	return LumonProgression.xp_to_next(get_monster_level())


## Ataques que o parceiro leva para a batalha (copia).
static func get_monster_moves() -> Array[StringName]:
	var lead := get_lead()
	return lead.battle_moves() if lead != null else ([] as Array[StringName])


## Todos os ataques que o parceiro sabe, na ordem da ficha (copia).
static func get_monster_known_moves() -> Array[StringName]:
	var lead := get_lead()
	return lead.known_moves() if lead != null else ([] as Array[StringName])


## Troca de lugar dois ataques da ficha do parceiro.
static func swap_monster_moves(index_a: int, index_b: int) -> bool:
	var lead := get_lead()
	return lead != null and lead.swap_moves(index_a, index_b)


## Poe os ataques da ficha do parceiro nesta ordem.
static func set_monster_move_order(order: Array[StringName]) -> bool:
	var lead := get_lead()
	return lead != null and lead.set_move_order(order)


## Coloca o parceiro num nivel (testes/depuracao).
static func set_monster_level(level: int) -> void:
	var lead := get_lead()
	if lead != null:
		lead.set_level(level)


## Soma XP ao parceiro (LumonInstance.add_xp).
static func add_monster_xp(amount: int) -> Dictionary:
	var lead := get_lead()
	if lead == null:
		return {"xp": 0, "levels": 0, "level": 1, "learned": [] as Array[StringName], "benched": [] as Array[StringName]}
	return add_member_xp(lead, amount)


## Soma XP a um Lumon da equipe (com as conquistas de nivel).
static func add_member_xp(member: LumonInstance, amount: int) -> Dictionary:
	var result := member.add_xp(amount)
	if member.level >= 5:
		Achievements.unlock(&"level_5")
	return result


## Vaga do quadro dos Lumons (LumonJobs); copia, {} = nunca usada.
static func get_job(id: StringName) -> Dictionary:
	return (_jobs.get(id, {}) as Dictionary).duplicate(true)


static func set_job(id: StringName, data: Dictionary) -> void:
	_jobs[id] = data.duplicate(true)


## O 1o da equipe anda com o jogador na fazenda?
static func is_companion_out() -> bool:
	return _companion_out


static func set_companion_out(value: bool) -> void:
	_companion_out = value


static func _jobs_to_save() -> Dictionary:
	var out := {}
	for id: StringName in _jobs:
		var data := _jobs[id] as Dictionary
		var stock := {}
		for item: StringName in data.get("stock", {}):
			stock[String(item)] = int(data["stock"][item])
		out[String(id)] = {"lumon": String(data.get("id", "")), "aparencia": int(data.get("look", 0)),
			"voltou": bool(data.get("back", false)), "itens": stock}
	return out


static func _load_jobs(saved: Dictionary) -> void:
	for id: Variant in saved:
		var data := saved[id] as Dictionary
		var stock := {}
		var items: Dictionary = data.get("itens", {})
		for item: Variant in items:
			stock[StringName(str(item))] = int(items[item])
		var entry := {"stock": stock}
		var lumon := StringName(str(data.get("lumon", "")))
		if MonsterCatalog.has_monster(lumon):
			entry.merge({"id": lumon, "look": int(data.get("aparencia", 0)), "back": bool(data.get("voltou", false))})
		_jobs[StringName(str(id))] = entry


## Etapa da missao do Thalassor (ThalassorQuest.Stage): 0 = nao comecou.
static func get_thalassor_stage() -> int:
	return _thalassor_stage


static func set_thalassor_stage(stage: int) -> void:
	_thalassor_stage = stage


## Copia do progresso da missao principal ({} = nao comecou).
static func get_main_quest() -> Dictionary:
	return _main_quest.duplicate(true)


static func set_main_quest(data: Dictionary) -> void:
	_main_quest = data.duplicate(true)


## Dia marcado pela missao do Thalassor (0 = nenhum).
static func get_thalassor_day() -> int:
	return _thalassor_day


static func set_thalassor_day(day: int) -> void:
	_thalassor_day = day


# --------------------------------------------------------------- salvamento

## Estado desta classe para o jogo salvo (ver scripts/save/save_game.gd).
static func to_save() -> Dictionary:
	var team: Array = []
	for member in _team:
		team.append(member.to_save())
	var reserve: Array = []
	for member in _reserve:
		reserve.append(member.to_save())
	var coconuts := {}
	for palm: StringName in _coconut_days:
		coconuts[String(palm)] = int(_coconut_days[palm])
	var ranch := {}
	for house: StringName in _ranches:
		ranch[String(house)] = (_ranches[house] as Dictionary).duplicate()
	var village := {}
	for project: StringName in _village:
		village[String(project)] = (_village[project] as Dictionary).duplicate(true)
	return {
		"parceiro": String(_selected_monster_id), "escolhido": _selection_confirmed,
		"almas": Array(_soul_inventory.get_monster_ids()).map(func(id: StringName) -> String: return String(id)),
		"almas_aparencia": Array(_soul_inventory.get_souls()).map(func(soul: SoulData) -> int: return soul.variant),
		"nivel_jogador": _player_level, "xp_jogador": _player_xp,
		"equipe": team, "reserva": reserve,
		"vistos": _seen.keys().map(func(id: StringName) -> String: return String(id)),
		"despertados": _awakened.keys().map(func(id: StringName) -> String: return String(id)),
		"caverna_andar": _cave_floor, "caverna_recorde": _cave_best_floor, "vulcao": _volcano_visited,
		"casa": _house_level, "cocos": coconuts, "criacao": ranch, "vila": village,
		"receitas": _recipes.keys().map(func(id: StringName) -> String: return String(id)),
		"favoritos": _favorites.keys().map(func(id: StringName) -> String: return String(id)),
		"roupas": _outfits.keys().map(func(id: StringName) -> String: return String(id)),
		"taverna": get_tavern_seed(),
		"vara": _rod_given,
		"conhecidos": _met.keys().map(func(id: StringName) -> String: return String(id)),
		"amizades": _friends_to_save(),
		"thalassor_etapa": _thalassor_stage, "thalassor_dia": _thalassor_day,
		"coracao": get_main_quest(), "segundo": _second_lumon.duplicate(),
		"trabalhos": _jobs_to_save(), "companheiro": _companion_out,
	}


static func _friends_to_save() -> Dictionary:
	var out := {}
	for id in _friends:
		if not _friends[id].is_empty():
			out[String(id)] = _friends[id].duplicate(true)
	return out


## Volta ao estado salvo por to_save(). Chaves ausentes ficam no padrao.
static func load_save(data: Dictionary) -> void:
	clear_selection()
	reset_progress()
	_soul_inventory.clear()
	var partner := StringName(str(data.get("parceiro", "")))
	if bool(data.get("escolhido", false)) and MonsterCatalog.has_monster(partner):
		_selected_monster_id = partner
		_selection_confirmed = true
	var souls: Array = data.get("almas", [])
	var looks: Array = data.get("almas_aparencia", [])
	for i in souls.size():
		_soul_inventory.add_soul(StringName(str(souls[i])), int(looks[i]) if i < looks.size() else 0)
	_load_jobs(data.get("trabalhos", {}) as Dictionary)
	_companion_out = bool(data.get("companheiro", true))
	_player_level = int(data.get("nivel_jogador", 1))
	_player_xp = int(data.get("xp_jogador", 0))
	_team.clear()
	_reserve.clear()
	_seen.clear()
	_awakened.clear()
	if data.has("equipe"):
		for entry: Variant in data.get("equipe", []):
			var member := LumonInstance.from_save(entry as Dictionary) if entry is Dictionary else null
			if member != null and _team.size() < TEAM_SIZE:
				_team.append(member)
		for entry: Variant in data.get("reserva", []):
			var member := LumonInstance.from_save(entry as Dictionary) if entry is Dictionary else null
			if member != null:
				_reserve.append(member)
	elif _selection_confirmed:
		# Jogo salvo antes da equipe: o parceiro vira o 1o da equipe.
		var lead := LumonInstance.create(_selected_monster_id, int(data.get("nivel_parceiro", 1)))
		lead.xp = int(data.get("xp_parceiro", 0))
		lead.hp = int(data.get("vida_parceiro", -1))
		var moves: Array[StringName] = []
		for move: Variant in data.get("ataques", []):
			moves.append(StringName(str(move)))
		if not moves.is_empty():
			lead.moves = moves
		_team.append(lead)
	for id: Variant in data.get("vistos", []):
		mark_seen(StringName(str(id)))
	for id: Variant in data.get("despertados", []):
		mark_awakened(StringName(str(id)))
	for member in _team + _reserve:
		mark_awakened(member.species_id)
		# Jogo salvo de quando se comecava no nivel 1.
		if member.level < LumonProgression.config().starter_level:
			member.set_level(LumonProgression.config().starter_level)
	_cave_floor = int(data.get("caverna_andar", 1))
	_cave_best_floor = int(data.get("caverna_recorde", 0))
	_volcano_visited = bool(data.get("vulcao", false))
	_house_level = int(data.get("casa", 0))
	set_tavern_seed(int(data.get("taverna", 0)))
	_rod_given = bool(data.get("vara", false))
	_met.clear()
	for id: Variant in data.get("conhecidos", []):
		meet(StringName(str(id)))
	_friends.clear()
	var friends: Dictionary = data.get("amizades", {})
	for id: Variant in friends:
		_friends[StringName(str(id))] = (friends[id] as Dictionary).duplicate(true)
	for id: Variant in data.get("receitas", []):
		if CookingConfig.shared().is_dish(StringName(str(id))):
			learn_recipe(StringName(str(id)))
	for id: Variant in data.get("roupas", []):
		if PlayerLook.BODY_IDS.has(StringName(str(id))):
			add_outfit(StringName(str(id)))
	for id: Variant in data.get("favoritos", []):
		learn_favorite(StringName(str(id)))
	var ranch: Variant = data.get("criacao", {})
	if ranch is Dictionary:
		for house: Variant in ranch:
			# So' numeros: um jogo salvo do teste, com os predios prontos, e' ignorado.
			if ranch[house] is Dictionary:
				_ranches[StringName(str(house))] = (ranch[house] as Dictionary).duplicate()
	var village: Variant = data.get("vila", {})
	if village is Dictionary:
		for project: Variant in village:
			if village[project] is Dictionary:
				_village[StringName(str(project))] = (village[project] as Dictionary).duplicate(true)
	var coconuts: Variant = data.get("cocos", {})
	if coconuts is Dictionary:
		for palm: Variant in coconuts:
			_coconut_days[StringName(str(palm))] = int(coconuts[palm])
	_thalassor_stage = int(data.get("thalassor_etapa", 0))
	_thalassor_day = int(data.get("thalassor_dia", 0))
	if data.get("segundo") is Dictionary:
		_second_lumon = (data["segundo"] as Dictionary).duplicate()
	if data.get("coracao") is Dictionary:
		set_main_quest(data["coracao"])
