extends SceneTree
## Validacao da Etapa 15 (2026-12-20): seis atributos, golpes fisicos e
## especiais, golpes proprios de cada Lumon, defesa de 5 turnos, Fugir e o
## menu Ataque / Itens / Fugir.
## Confere: os 36 Lumons com HP + 5 atributos que somam 35; golpes fisicos usam
## ATK x DEF e especiais ATK SP x DEF SP; cada Lumon comeca com 2 golpes (um
## Normal e um do elemento, ou um golpe e uma defesa nos defensores); a defesa
## de 5 turnos (Carapaca) dura 5 turnos do proprio Lumon; Fugir (mais rapido
## sempre foge, mais lento pela chance, falha passa o turno); e a tela de
## batalha com os comandos novos e a fuga sem XP.
## Uso: godot --headless --path . --script res://tools/validate_stage15.gd

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const E := MonsterData.Element
## Soma esperada de ATK + ATK SP + DEF + DEF SP + SPD de todo Lumon.
const STAT_BUDGET := 35
## Os Lumons de perfil defensivo (golpe + defesa de 5 turnos).
const DEFENDERS: Array[StringName] = [&"kaedron", &"nymbryalis"]

var _failures := 0


func _initialize() -> void:
	# Estes testes sao do jogo normal: parceiro comeca no nivel 1 (a opcao
	# temporaria de comecar no maximo, de 2026-12-21, fica desligada).
	LumonProgression.config().starter_max_level = false
	LumonProgression.config().starter_level = 1
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa 15 (atributos, golpes e Fugir) ===")
	_check_stats()
	_check_starting_moves()
	_check_categories()
	_check_fortify()
	_check_flee()
	await _check_battle_scene()
	_finish()


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _finish() -> void:
	GameState.clear_selection()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("FALHAS: %d" % _failures)
		quit(1)


func _names(list: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for item in list:
		out.append(StringName(item))
	return out


func _monster(id: StringName) -> MonsterData:
	return MonsterCatalog.get_monster(id)


func _all_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in MonsterCatalog.STARTER_IDS:
		ids.append(id)
	for id: StringName in MonsterCatalog.WILD_IDS + MonsterCatalog.CAVE_IDS + MonsterCatalog.BEACH_IDS + MonsterCatalog.GRAVEYARD_IDS + DarkForms.ids():
		if not ids.has(id):
			ids.append(id)
	return ids


func _check_stats() -> void:
	print("--- Atributos ---")
	var ids := _all_ids()
	_check(ids.size() == 36, "36 Lumons no catálogo (15 + 3 da caverna + 3 da praia + 7 do cemitério + 8 versões Dark)")
	var budget_ok := true
	var hp_ok := true
	for id: StringName in ids:
		var m := _monster(id)
		var total := m.base_attack + m.base_sp_attack + m.base_defense + m.base_sp_defense + m.base_speed
		budget_ok = budget_ok and total == STAT_BUDGET
		hp_ok = hp_ok and m.base_hp >= 20 and m.base_hp <= 28
	_check(budget_ok, "ATK + ATK SP + DEF + DEF SP + SPD somam %d em todos" % STAT_BUDGET)
	_check(hp_ok, "HP entre 20 e 28")
	var varkhan := _monster(&"varkhan")
	var sylvarn := _monster(&"sylvarn")
	_check(varkhan.base_sp_attack > varkhan.base_attack, "inicial de Fogo focado em ATK SP")
	_check(sylvarn.base_attack > sylvarn.base_sp_attack, "inicial de Grama focado em ATK")
	var crab := _monster(&"nymbryalis")
	_check(crab.base_defense == 12, "Nymbryalis tem a maior DEF (12)")
	var b := BattleMonster.from_monster_data(varkhan, 10)
	_check(b.sp_attack == LumonProgression.stat_at(varkhan.base_sp_attack, 10)
		and b.sp_defense == LumonProgression.stat_at(varkhan.base_sp_defense, 10),
		"ATK SP e DEF SP crescem com o nível na batalha")


func _check_starting_moves() -> void:
	print("--- Golpes iniciais ---")
	var two_ok := true
	var shape_ok := true
	for id: StringName in _all_ids():
		var m := _monster(id)
		var moves := LumonProgression.moves_at(m, 1)
		two_ok = two_ok and moves.size() == 2
		if moves.size() != 2:
			continue
		if DEFENDERS.has(id):
			var kinds := [MoveCatalog.move_kind(moves[0]), MoveCatalog.move_kind(moves[1])]
			shape_ok = shape_ok and kinds.has(MoveCatalog.Kind.FORTIFY) and kinds.has(MoveCatalog.Kind.DAMAGE)
		else:
			var normal := MoveCatalog.move_element(moves[0]) == E.NORMAL
			var own := m.has_element(MoveCatalog.move_element(moves[1]))
			shape_ok = shape_ok and normal and own and MoveCatalog.is_damage(moves[0]) \
				and MoveCatalog.is_damage(moves[1])
	_check(two_ok, "os 14 começam com 2 golpes")
	_check(shape_ok, "um golpe Normal e um do elemento (defensores: um golpe e uma defesa de 5 turnos)")
	_check(LumonProgression.moves_at(_monster(&"nymbryalis"), 1) == _names([&"claw", &"shell"]),
		"Nymbryalis: Garra e Carapaça")
	_check(LumonProgression.moves_at(_monster(&"varkhan"), 1) == _names([&"scratch", &"fireball"]),
		"Varkhan: Arranhão e Bola de Fogo")
	_check(LumonProgression.moves_at(_monster(&"sylvarn"), 1) == _names([&"tackle", &"leaf_cut"])
		and not MoveCatalog.is_special(&"leaf_cut"), "Sylvarn: Investida e Corte de Folha (físico)")
	var grows := true
	for id: StringName in _all_ids():
		grows = grows and LumonProgression.moves_at(_monster(id), 9).size() == 4
	_check(grows, "no nível 9 todos tem 4 golpes")


func _check_categories() -> void:
	print("--- Físico x especial ---")
	var a := BattleMonster.from_monster_data(_monster(&"varkhan"), 1)
	var d := BattleMonster.from_monster_data(_monster(&"ravok"), 1)
	# Varkhan: ATK 5, ATK SP 10. Ravok: DEF 8, DEF SP 7. Ambos neutros (Fogo x Normal).
	_check(BattleManager.move_damage(a, d, &"scratch") == 3, "físico: ATK 5 contra DEF 8, poder 55 = 3")
	_check(BattleManager.move_damage(a, d, &"fireball") == int(round(5 * 1.5)),
		"especial: ATK SP 10 contra DEF SP 7, poder 60 = 5, x 1,5 do próprio elemento = 8")
	var leaf := BattleMonster.from_monster_data(_monster(&"sylvarn"), 1)
	var water := BattleMonster.from_monster_data(_monster(&"nerith"), 1)
	# Sylvarn ATK 10 x Nerith DEF 6, poder 60: 6; Grama x 1,5 e Grama > Agua 2x.
	_check(BattleManager.move_damage(leaf, water, &"leaf_cut") == int(round(6 * 1.5 * 2.0)),
		"Corte de Folha (físico) contra Água: 6 x 1,5 x 2 = 18")
	_check(MoveCatalog.move_category(&"shell") == MoveCatalog.Category.STATUS, "Carapaça é de status")


func _check_fortify() -> void:
	print("--- Defesa de 5 turnos ---")
	var m := BattleManager.new()
	var crab := BattleMonster.from_monster_data(_monster(&"nymbryalis"), 1)
	var foe := BattleMonster.from_monster_data(_monster(&"sylvarn"), 1)
	crab.speed = 99
	crab.max_hp = 999
	crab.hp = 999
	foe.max_hp = 999
	foe.hp = 999
	m.start(crab, foe)
	var def_before := crab.effective_defense()
	var spdef_before := crab.effective_sp_defense()
	var r: Dictionary = m.player_use_move(&"shell")
	_check(r["performed"] and crab.fortify_turns == 5, "Carapaça ativa a defesa por 5 turnos")
	_check(crab.effective_defense() == int(round(def_before * 1.5))
		and crab.effective_sp_defense() == int(round(spdef_before * 1.5)),
		"DEF e DEF SP x1,5 enquanto dura")
	_check((r["messages"] as Array).any(func(t: String) -> bool: return t.contains("5 turnos")),
		"mensagem avisa os 5 turnos")
	var still_on_4 := false
	var expired := false
	for i in 5:
		m.enemy_take_turn()
		var turn: Dictionary = m.player_use_move(&"claw")
		if i == 3:
			still_on_4 = crab.is_fortified()
		elif i == 4:
			expired = not crab.is_fortified() and (turn["messages"] as Array).any(
				func(t: String) -> bool: return t.contains("acabou"))
	_check(still_on_4, "depois de 4 turnos a defesa continua ativa")
	_check(expired, "depois de 5 turnos do Lumon a defesa acaba (com aviso)")
	var again := BattleManager.new()
	var crab2 := BattleMonster.from_monster_data(_monster(&"nymbryalis"), 1)
	crab2.speed = 99
	again.start(crab2, BattleMonster.from_monster_data(_monster(&"sylvarn"), 1))
	again.player_use_move(&"shell")
	again.enemy_take_turn()
	again.player_use_move(&"shell")
	_check(crab2.fortify_turns == 5, "usar de novo renova para 5 turnos")


func _check_flee() -> void:
	print("--- Fugir ---")
	var fast := BattleManager.new()
	var runner := BattleMonster.from_monster_data(_monster(&"varkhan"), 1)
	var slowpoke := BattleMonster.from_monster_data(_monster(&"caldrak"), 1)
	fast.start(runner, slowpoke)
	_check(is_equal_approx(BattleManager.flee_chance(runner, slowpoke), 1.0), "mais rápido: chance de 100%")
	var r: Dictionary = fast.player_flee()
	_check(r["performed"] and r["escaped"] and fast.get_outcome() == BattleManager.Outcome.FLED
		and fast.is_finished(), "fuga do mais rápido sempre funciona e encerra a batalha")
	_check(not fast.player_flee()["performed"], "depois de fugir nenhuma ação é aceita")
	var crab := BattleMonster.from_monster_data(_monster(&"nymbryalis"), 1)
	var zar := BattleMonster.from_monster_data(_monster(&"zarveth"), 1)
	_check(is_equal_approx(BattleManager.flee_chance(crab, zar), 0.5), "SPD 5 contra 10: chance de 50%")
	crab.speed = 1
	_check(is_equal_approx(BattleManager.flee_chance(crab, zar), 0.25), "chance mínima de 25%")
	crab.speed = 5
	# Procura uma semente que falha e outra que funciona (sorteio deterministico).
	var failed := false
	var escaped := false
	for seed_value in 40:
		var m := BattleManager.new()
		var p := BattleMonster.from_monster_data(_monster(&"nymbryalis"), 1)
		var o := BattleMonster.from_monster_data(_monster(&"zarveth"), 1)
		p.speed = 99
		m.start(p, o)
		p.speed = 5
		m.set_rng_seed(seed_value)
		var res: Dictionary = m.player_flee()
		if res["escaped"]:
			escaped = true
		else:
			failed = failed or (m.get_current_side() == BattleManager.SIDE_OPPONENT and not m.is_finished()
				and (res["messages"] as Array).any(func(t: String) -> bool: return t.contains("não conseguiu")))
	_check(failed, "fuga que falha passa o turno ao adversário")
	_check(escaped, "mais lento ainda consegue fugir as vezes")


func _check_battle_scene() -> void:
	print("--- Tela de batalha ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var battle := (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.CALDRAK_ID)
	battle.set("opponent_level", 1)
	root.add_child(battle)
	battle.set_action_delay(0.0)
	await _wait_frames(3)
	var manager: BattleManager = battle.get_manager()
	if not manager.has_started():
		battle.call("start_from_game_state")
	var attack := battle.find_child("AttackButton", true, false) as Button
	var items := battle.find_child("ItemButton", true, false) as Button
	var flee := battle.find_child("FleeButton", true, false) as Button
	_check(attack != null and items != null and flee != null, "comandos Ataque, Itens e Fugir existem")
	if attack == null or items == null or flee == null:
		battle.queue_free()
		return
	_check(attack.text == "Ataque" and items.text.begins_with("Itens") and flee.text == "Fugir",
		"textos: Ataque, Itens, Fugir")
	_check(attack.position.y < items.position.y and items.position.y < flee.position.y,
		"ordem de cima para baixo: Ataque, Itens, Fugir")
	_check(battle.find_child("DefendButton", true, false) == null, "o comando Defender saiu do menu")
	if not manager.is_player_turn():
		await _wait_frames(5)
	attack.pressed.emit()
	await _wait_frames(2)
	var move0 := battle.find_child("MoveButton0", true, false) as Button
	var move1 := battle.find_child("MoveButton1", true, false) as Button
	_check(battle.is_moves_open() and move0.visible and move1.visible and move0.text.contains("Arranhão")
		and move1.text.contains("Bola de Fogo"), "Ataque mostra os 2 golpes do Varkhan")
	_check(move1.text.contains("Esp.") and move0.text.contains("Fis."), "golpes mostram se são físicos ou especiais")
	battle.close_moves()
	await _wait_frames(1)
	var xp_before := GameState.get_monster_xp()
	flee.pressed.emit()
	await _wait_frames(4)
	_check(manager.is_finished() and manager.get_outcome() == BattleManager.Outcome.FLED,
		"Fugir (Varkhan é mais rápido que Caldrak) encerra a batalha")
	var result_label := battle.find_child("ResultLabel", true, false) as Label
	_check(result_label != null and result_label.visible and result_label.text.contains("fugiu"),
		"resultado avisa a fuga")
	_check(GameState.get_monster_xp() == xp_before, "fugir não da XP")
	var back := battle.find_child("ReturnButton", true, false) as Button
	var returned: Array = []
	battle.return_requested.connect(func(outcome: int) -> void: returned.append(outcome))
	back.pressed.emit()
	_check(returned.size() == 1 and returned[0] == BattleManager.Outcome.FLED, "Voltar devolve o resultado FLED")
	battle.queue_free()
	await _wait_frames(2)
