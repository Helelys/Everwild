extends "res://tools/validate_stage78.gd"
## Etapa 89 (2026-12-28): comeco do jogo equilibrado: entrada da floresta so' com
## Normais, Kaedron com mais ataque e o segundo Lumon que a Iara da'.
##   godot --headless --path . --script res://tools/validate_stage89.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const OUT := "res://production/qa/evidence/segundo_lumon_%s.png"
const FIGHTS := 300
const EDGE_IDS := [&"ravok", &"morvane"]
## Inicial -> o que a Iara da'.
const GIFTS := {&"varkhan": [&"sylvanin"], &"nerith": [&"caldrak"], &"sylvarn": [&"tidepuff"],
	&"kaedron": [&"sylvanin", &"caldrak", &"tidepuff"]}


func _who() -> Array[StringName]:
	return []


func _check_more() -> void:
	_check_rules()
	_check_balance()
	await _check_forest()
	for starter: StringName in GIFTS:
		await _check_gift(starter)
	_check_save()


func _start(starter: StringName) -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(starter)


func _check_rules() -> void:
	print("--- Regras do presente ---")
	_start(&"nerith")
	var wins := LumonProgression.config().gift_wins
	var called := range(wins + 2).map(func(_i: int) -> bool: return SecondLumon.count_win())
	_check(called.count(true) == 1 and called.find(true) == wins - 1 and SecondLumon.is_ready(), "a Iara chama uma vez, na vitória %d" % wins)
	_check(not SecondLumon.give(-1).is_empty() and GameState.get_team_size() == 2 and not SecondLumon.is_ready(), "entrega e entra na equipe")
	_check(SecondLumon.give(0).is_empty() and not SecondLumon.count_win() and GameState.get_team_size() == 2, "só uma vez")
	for starter: StringName in GIFTS:
		_start(starter)
		_check(Array(SecondLumon.options()).map(func(id: String) -> StringName: return StringName(id)) == GIFTS[starter], "%s recebe %s" % [starter, SecondLumon.options()])
		_check_lines(starter, [SecondLumon.lines()])
		_check(Array(SecondLumon.choices()).all(func(text: String) -> bool: return text.length() <= CHOICE_LIMIT), "botões cabem %s" % [SecondLumon.choices()])
		if GIFTS[starter].size() > 1:
			continue
		var weak: Array = LumonProgression.BEATS.keys().filter(func(e: int) -> bool:
			return MonsterCatalog.get_monster(starter).element in LumonProgression.BEATS[e])
		var gift := MonsterCatalog.get_monster(GIFTS[starter][0])
		_check(weak.any(func(e: int) -> bool: return e in LumonProgression.BEATS[gift.element]), "%s cobre a fraqueza de %s" % [gift.id, starter])
	_start(&"sylvarn")
	for i in GameState.TEAM_SIZE - 1:
		GameState.add_lumon(LumonInstance.create(&"ravok", 5))
	for i in wins:
		SecondLumon.count_win()
	_check(SecondLumon.give(-1).contains("computador") and GameState.get_reserve().size() == 1, "equipe cheia: vai para o computador")
	var bulk := MonsterCatalog.get_monster(&"kaedron")
	_check(bulk.base_attack + bulk.base_sp_attack + bulk.base_defense + bulk.base_sp_defense + bulk.base_speed == 35, "Kaedron: atributos somam 35")


## Cada inicial no nivel 5, sozinho, contra a tabela da entrada.
func _check_balance() -> void:
	print("--- Equilibrio da entrada ---")
	var config := RegionCatalog.get_edge_config(RegionCatalog.FOREST_ID)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var lost := {}
	for starter: StringName in GIFTS:
		var wins := 0
		var total := 0.0
		for i in FIGHTS:
			var me := BattleMonster.from_monster_data(MonsterCatalog.get_monster(starter), 5)
			var foe := BattleMonster.from_monster_data(MonsterCatalog.get_monster(EDGE_IDS[i % 2]), LumonProgression.roll_wild_level(rng, false, config.region_id))
			var manager := BattleManager.new()
			manager.set_rng_seed(i + 1)
			manager.start(me, foe)
			while not manager.is_finished():
				if manager.is_player_turn():
					manager.player_use_move(_strongest(me, foe))
				else:
					manager.enemy_take_turn()
			wins += int(manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY)
			total += 1.0 - me.get_hp_ratio()
		lost[starter] = total / FIGHTS
		_check(wins >= FIGHTS * 0.95, "%s vence %d%% e perde %d%% da vida por luta" % [starter, wins * 100 / FIGHTS, lost[starter] * 100.0])
	_check(lost.values().max() - lost.values().min() < 0.2, "nenhum inicial sofre muito mais que os outros")


func _strongest(me: BattleMonster, foe: BattleMonster) -> StringName:
	var best: StringName = me.moves[0]
	for move in me.moves:
		if MoveCatalog.is_damage(move) and BattleManager.move_damage(me, foe, move) > BattleManager.move_damage(me, foe, best):
			best = move
	return best


func _check_forest() -> void:
	print("--- Floresta ---")
	_start(&"nerith")
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait(4)
	var grass := _regions.get_current_instance().find_child("GrassEncounters", true, false) as GrassEncounter
	grass.encounter_chance = 0.0
	var player := get_first_node_in_group(&"player") as Node2D
	var zones := {&"forest_edge": 0, &"forest": 0}
	var right := true
	for cell in grass.get_patch_cells():
		player.global_position = (cell + Vector2(0.5, 0.5)) * 16.0
		var zone := grass.zone_id()
		zones[zone] += 1
		for night: bool in [false, true]:
			grass.set_night(night)
			for i in 20:
				right = right and (grass.pick_monster(i / 20.0) in EDGE_IDS or zone == &"forest")
	grass.set_night(false)
	_check(zones[&"forest_edge"] > 20 and zones[&"forest"] > 20 and right, "capim da entrada só com Ravok e Morvane, dia e noite %s" % zones)
	player.global_position = Vector2(30.5, 27.5) * 16.0
	var levels := {}
	for i in 60:
		levels[LumonProgression.roll_wild_level(_main.get("_wild_rng"), true, _main.call("_encounter_zone"))] = true
	_check(levels.size() == 2 and levels.has(2) and levels.has(3), "entrada: níveis 2 e 3 até de noite %s" % [levels.keys()])
	_main.call("_on_wild_encounter_requested", &"ravok")
	await _wait(4)
	var battle := _main.get("_battle") as Control
	_check(battle != null and int(battle.get("opponent_level")) in [2, 3], "a batalha da entrada usa o nível dela")
	for i in LumonProgression.config().gift_wins - 1:
		SecondLumon.count_win()
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
	await _wait(4)
	await _photo("objetivo")
	_check(SecondLumon.is_ready() and String(_main.call("_quest_text")) == SecondLumon.QUEST_TEXT, "a vitória na floresta conta e o objetivo manda falar com a Iara")
	GameState.second_lumon()["vitorias"] = 0
	_regions.change_region(RegionCatalog.CEMETERY_ID, &"default")
	await _wait(4)
	_main.call("_on_wild_encounter_requested", &"spectrion")
	await _wait(4)
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
	await _wait(4)
	_check(int(GameState.second_lumon()["vitorias"]) == 0, "vitória fora da floresta não conta")
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait(4)
	GameState.second_lumon()["vitorias"] = LumonProgression.config().gift_wins
	_check(WorldMap.objective().get("region", &"") == RegionCatalog.TOWN_ID, "o mapa aponta para a vila")
	player.global_position = Vector2(57.5, 12.5) * 16.0
	_check(_main.call("_encounter_zone") == RegionCatalog.FOREST_ID, "o fundo continua como era")
	_check((load("res://scripts/ui/lumonario_panel.gd") as GDScript).habitat(&"morvane") == "Floresta", "o Lumonário mostra o Morvane na floresta de dia e de noite")


func _check_gift(starter: StringName) -> void:
	print("--- Conversa: %s ---" % starter)
	_start(starter)
	for i in LumonProgression.config().gift_wins:
		SecondLumon.count_win()
	_regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _wait(6)
	var iara := _regions.get_current_instance().find_child("Npc_Iara", true, false) as Npc
	_main.call("_on_npc_talk_requested", iara)
	var many: bool = GIFTS[starter].size() > 1
	for i in 40:
		if not _box.is_open() or _box.is_choosing():
			break
		if starter == &"nerith" and i == 6:
			await _photo("conversa")
		_box.advance()
	await _wait(2)
	_check(_box.is_choosing() == many, "escolha só para quem tem mais de uma opção")
	if many:
		_box.cancel()
		_check(_box.is_choosing(), "Esc não pula a escolha")
		await _wait(20)
		await _photo("escolha")
		_box.choose(1)
		await _wait(2)
	var team := GameState.get_team()
	_check(team.size() == 2 and team[1].species_id == GIFTS[starter][1 if many else 0] and team[1].level == LumonProgression.config().gift_level,
		"%s entrou na equipe" % (team[1].species_id if team.size() > 1 else &"ninguém"))
	var player := get_first_node_in_group(&"player")
	_check(not SecondLumon.is_ready() and bool(player.call("is_control_enabled")) and String(_main.call("_quest_text")) != SecondLumon.QUEST_TEXT,
		"o jogador volta a andar e o objetivo volta à história")


func _check_save() -> void:
	print("--- Jogo salvo ---")
	_start(&"varkhan")
	SecondLumon.count_win()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	_start(&"nerith")
	GameState.load_save(saved)
	_check(int(GameState.second_lumon().get("vitorias", 0)) == 1 and GameState.get_starter_id() == &"varkhan", "as vitórias ficam no jogo salvo")
	saved.erase("segundo")
	GameState.load_save(saved)
	_check(not SecondLumon.is_ready() and GameState.second_lumon().is_empty(), "jogo salvo antigo começa a contar do zero")


func _photo(label: String) -> void:
	if not OS.get_cmdline_user_args().has("foto"):
		return
	await _wait(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT % label)
