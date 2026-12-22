extends SceneTree
## Validacao da fase 1 do roteiro (2026-12-22): equipe de ate' 6 Lumons,
## reserva, despertar de rubis com a Iara, troca na batalha (gasta o turno;
## depois de um desmaio, escolha gratis), XP dividida por quem lutou,
## salvamento da equipe e o Lumonario (silhueta / visto / despertado).
## Uso: godot --headless --path . --script res://tools/validate_stage37.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	LumonProgression.config().starter_max_level = false
	_check_team_rules()
	_check_awaken_rules()
	_check_save()
	_check_manager_switch()
	await _check_battle_scene()
	await _check_panels()
	LumonProgression.config().starter_max_level = true
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _fresh(starter: StringName = MonsterCatalog.VARKHAN_ID) -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.confirm_monster_selection(starter)


func _check_team_rules() -> void:
	print("--- Equipe e reserva ---")
	_fresh()
	_check(GameState.get_team_size() == 1 and GameState.get_lead().species_id == MonsterCatalog.VARKHAN_ID
		and GameState.get_lead().level == 1, "o inicial é o 1º da equipe, no nível 1")
	_check(GameState.is_awakened(MonsterCatalog.VARKHAN_ID) and GameState.awakened_count() == 1,
		"o inicial já conta no Lumonário")
	var ids := [MonsterCatalog.NERITH_ID, MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID,
		MonsterCatalog.ROKTHAR_ID, MonsterCatalog.VEYDRAK_ID]
	for id: StringName in ids:
		GameState.add_lumon(LumonInstance.create(id))
	_check(GameState.get_team_size() == GameState.TEAM_SIZE and GameState.get_reserve().is_empty(),
		"cabem 6 na equipe")
	_check(not GameState.add_lumon(LumonInstance.create(MonsterCatalog.DRAKNID_ID))
		and GameState.get_reserve().size() == 1, "o 7º vai para a reserva")
	_check(not GameState.move_to_team(0), "com a equipe cheia, ninguém volta da reserva")
	_check(GameState.move_to_reserve(5) and GameState.get_team_size() == 5 and GameState.move_to_team(0)
		and GameState.get_team_member(5).species_id == MonsterCatalog.DRAKNID_ID, "troca entre equipe e reserva")
	_check(GameState.swap_team(0, 1) and GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID,
		"mudar a ordem muda o parceiro (o 1º)")
	GameState.swap_team(0, 1)
	_fresh()
	_check(not GameState.move_to_reserve(0), "a equipe nunca fica vazia")
	# Desmaio da equipe inteira.
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID))
	GameState.get_team_member(0).set_hp(0)
	_check(not GameState.is_team_fainted() and GameState.first_able_index() == 1,
		"com um de pé, a equipe ainda luta (entra o 2º)")
	GameState.get_team_member(1).set_hp(0)
	_check(GameState.is_team_fainted(), "todos desmaiados: equipe sem forças")
	GameState.heal_monster_full()
	_check(not GameState.is_team_fainted() and GameState.get_team_member(1).is_hp_full(),
		"o hospital cura a equipe toda")


func _check_awaken_rules() -> void:
	print("--- Despertar com a Iara ---")
	_fresh()
	var none := GameState.awaken_soul(0)
	_check(not bool(none["performed"]), "sem rubi, nada desperta")
	GameState.get_soul_inventory().add_soul(MonsterCatalog.ZARVETH_ID)
	var result := GameState.awaken_soul(0)
	var lumon: LumonInstance = result.get("lumon")
	_check(bool(result["performed"]) and bool(result["in_team"]) and lumon != null and lumon.level == 1
		and lumon.species_id == MonsterCatalog.ZARVETH_ID, "o rubi vira Lumon no nível 1, na equipe")
	_check(GameState.get_soul_inventory().count() == 0, "o rubi é gasto")
	_check(GameState.is_awakened(MonsterCatalog.ZARVETH_ID), "o despertado entra no Lumonário")
	for i in 4:
		GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID))
	GameState.get_soul_inventory().add_soul(MonsterCatalog.CALDRAK_ID)
	var full := GameState.awaken_soul(0)
	_check(bool(full["performed"]) and not bool(full["in_team"]) and GameState.get_reserve().size() == 1,
		"com a equipe cheia, o despertado vai para a reserva")


func _check_save() -> void:
	print("--- Salvamento ---")
	_fresh()
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 7))
	GameState.get_team_member(1).set_hp(5)
	for i in 5:
		GameState.add_lumon(LumonInstance.create(MonsterCatalog.SYLVARN_ID, 3))
	GameState.mark_seen(MonsterCatalog.DRAKNID_ID)
	var data: Variant = JSON.parse_string(JSON.stringify(GameState.to_save()))
	_fresh(MonsterCatalog.KAEDRON_ID)
	GameState.load_save(data)
	_check(GameState.get_team_size() == 6 and GameState.get_reserve().size() == 1
		and GameState.get_team_member(1).species_id == MonsterCatalog.NERITH_ID
		and GameState.get_team_member(1).level == 7 and GameState.get_team_member(1).get_hp() == 5,
		"equipe e reserva voltam com nível e vida")
	_check(GameState.is_seen(MonsterCatalog.DRAKNID_ID) and not GameState.is_awakened(MonsterCatalog.DRAKNID_ID)
		and GameState.is_awakened(MonsterCatalog.SYLVARN_ID), "vistos e despertados voltam")
	# Jogo salvo antigo (so' o parceiro).
	var old := {"escolhido": true, "parceiro": "nerith", "nivel_parceiro": 9, "xp_parceiro": 4,
		"vida_parceiro": 12, "ataques": ["investida"]}
	_fresh()
	GameState.load_save(old)
	_check(GameState.get_team_size() == 1 and GameState.get_lead().species_id == MonsterCatalog.NERITH_ID
		and GameState.get_lead().level == 9 and GameState.get_lead().get_hp() == 12
		and GameState.is_awakened(MonsterCatalog.NERITH_ID), "jogo salvo antigo vira uma equipe de 1")


func _check_manager_switch() -> void:
	print("--- Troca na batalha (regras) ---")
	var manager := BattleManager.new()
	var a := BattleMonster.from_monster_data(MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID), 5)
	var b := BattleMonster.from_monster_data(MonsterCatalog.get_monster(MonsterCatalog.NERITH_ID), 5)
	var foe := BattleMonster.from_monster_data(MonsterCatalog.get_monster(MonsterCatalog.SYLVARN_ID), 5)
	manager.start(a, foe, [b] as Array[BattleMonster])
	if not manager.is_player_turn():
		manager.enemy_take_turn()
	var switched := manager.player_switch(0)
	_check(bool(switched.get("performed", true)) and manager.get_player() == b and manager.get_bench()[0] == a
		and not manager.is_player_turn(), "trocar por escolha põe o outro em campo e passa a vez")
	_check(manager.get_participants().has(a) and manager.get_participants().has(b), "os dois contam como participantes")
	manager.enemy_take_turn()
	b.hp = 1
	foe.hp = foe.max_hp
	# Forca o desmaio do Lumon em campo pelo adversario.
	var guard := 0
	while not b.is_defeated() and guard < 20:
		if manager.is_player_turn():
			manager.player_defend()
		else:
			manager.enemy_take_turn()
		guard += 1
	_check(b.is_defeated() and manager.is_awaiting_switch() and not manager.is_finished(),
		"quando um desmaia com outro de pé, a batalha espera a escolha")
	var forced := manager.player_switch(0)
	_check(manager.get_player() == a and manager.is_player_turn() and bool(forced.get("forced", false)),
		"a escolha depois do desmaio é grátis (o jogador age)")
	_check(not manager.can_switch_to(0), "não dá para trocar por um desmaiado")


func _check_battle_scene() -> void:
	print("--- Batalha com a equipe ---")
	_fresh()
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 3))
	GameState.get_lead().set_hp(0)
	var battle: Node = (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	battle.set("opponent_level", 1)
	root.add_child(battle)
	for i in 3:
		await process_frame
	var manager: BattleManager = battle.call("get_manager")
	if not manager.has_started():
		battle.call("start_from_game_state")
	_check(manager.get_player().display_name == "Nerith" and manager.get_bench().size() == 1,
		"entra o primeiro que pode lutar; o desmaiado fica no banco")
	_check(GameState.is_seen(MonsterCatalog.SYLVARN_ID), "o adversário entra no Lumonário como visto")
	var switch_button := battle.find_child("SwitchButton", true, false) as Button
	_check(switch_button != null and switch_button.disabled, "Trocar fica desligado sem ninguém de pé no banco")
	battle.queue_free()
	await process_frame
	# XP dividida.
	_fresh()
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 1))
	battle = (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	battle.set("opponent_level", 6)
	root.add_child(battle)
	for i in 3:
		await process_frame
	manager = battle.call("get_manager")
	if not manager.has_started():
		battle.call("start_from_game_state")
	while not manager.is_player_turn():
		await process_frame
		await process_frame
	battle.call("open_switch")
	await process_frame
	var member_button := battle.find_child("TeamButton0", true, false) as Button
	_check(bool(battle.call("is_switch_open")) and member_button.visible and member_button.text.begins_with("Nerith"),
		"Trocar abre a lista da equipe")
	battle.call("switch_to", 0)
	var waited := 0
	while bool(battle.call("is_resolving")) and waited < 600:
		await process_frame
		waited += 1
	_check(manager.get_player().display_name == "Nerith", "a troca põe o Nerith em campo")
	var lead_xp_before := GameState.get_team_member(0).xp
	var nerith_xp_before := GameState.get_team_member(1).xp
	manager.get_opponent().hp = 0
	manager.get_player().hp = maxi(manager.get_player().hp, 1)
	var varkhan_copy: BattleMonster = manager.get_bench()[0]
	varkhan_copy.hp = maxi(varkhan_copy.hp, 1)
	manager.battle_finished.emit(BattleManager.Outcome.PLAYER_VICTORY)
	var total := LumonProgression.xp_reward(6)
	var share := ceili(total / 2.0)
	var got_a := _xp_gain(GameState.get_team_member(0), lead_xp_before)
	var got_b := _xp_gain(GameState.get_team_member(1), nerith_xp_before)
	_check(got_a == share and got_b == share, "os dois que lutaram dividem a XP (%d cada de %d)" % [share, total])
	battle.queue_free()
	await process_frame


## XP ganha somando os niveis passados.
func _xp_gain(member: LumonInstance, before: int) -> int:
	var gained := member.xp - before
	for level in range(1, member.level):
		gained += LumonProgression.xp_to_next(level)
	return gained


func _check_panels() -> void:
	print("--- Iara, aba Lumons e Lumonário ---")
	_fresh()
	GameState.get_soul_inventory().add_soul(MonsterCatalog.MYRTHALIS_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	for i in 6:
		await physics_frame
	var ui: Node = main.get("_ui")
	ui.call("open_awaken_panel", "Professora Iara")
	var awaken: Control = ui.call("get_awaken_panel")
	_check(awaken.is_open() and String(awaken.call("get_info_text")).contains("Myrthalis"),
		"a Iara mostra o rubi do Myrthalis")
	var result: Dictionary = awaken.call("awaken")
	_check(bool(result["performed"]) and String(awaken.call("get_message_text")).contains("Myrthalis despertou"),
		"Despertar traz o Myrthalis")
	awaken.call("close")
	ui.call("open_soul_panel")
	var panel: Control = ui.call("get_soul_panel")
	await process_frame
	_check(panel.call("get_team_names") == ["Varkhan", "Myrthalis"] and panel.call("get_team_text") == "Equipe 2/6",
		"a aba Lumons mostra a equipe")
	_check(bool(panel.call("select_team", 1)) and bool(panel.call("move_selected", -1))
		and GameState.get_selected_monster_id() == MonsterCatalog.MYRTHALIS_ID, "as setas mudam a ordem")
	_check(bool(panel.call("send_selected_to_reserve")) and panel.call("get_reserve_names") == ["Myrthalis"],
		"mandar para a reserva")
	_check(bool(panel.call("select_reserve", 0)) and bool(panel.call("bring_selected_to_team"))
		and GameState.get_team_size() == 2, "trazer de volta para a equipe")
	_check(bool(panel.call("select_team", 1)) and bool(panel.call("open_sheet"))
		and (panel.call("get_sheet").call("get_member") as LumonInstance).species_id == MonsterCatalog.MYRTHALIS_ID,
		"a ficha técnica abre para qualquer um da equipe")
	panel.call("close")
	GameState.mark_seen(MonsterCatalog.ROKTHAR_ID)
	ui.call("open_lumonario_panel")
	var dex: Control = ui.call("get_lumonario_panel")
	var states: Array = dex.call("get_states")
	var ids := MonsterCatalog.monster_ids()
	_check(ids.size() == 17 and dex.call("get_count_text").begins_with("Despertados 2/17"),
		"o Lumonário conta os despertados (2/17)")
	_check(states[ids.find(MonsterCatalog.ROKTHAR_ID)] == "seen" and states[ids.find(MonsterCatalog.DRAKNID_ID)] == "unknown"
		and states[ids.find(MonsterCatalog.MYRTHALIS_ID)] == "awakened", "silhueta, visto e despertado")
	dex.call("select", ids.find(MonsterCatalog.DRAKNID_ID))
	_check(String(dex.call("get_selected_name")).ends_with("???") and String(dex.call("get_habitat_text")).is_empty(),
		"o nunca visto fica em segredo")
	dex.call("select", ids.find(MonsterCatalog.VARKHAN_ID))
	_check(String(dex.call("get_habitat_text")).contains("Iara"), "o despertado mostra onde vive")
	main.queue_free()
	await process_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
