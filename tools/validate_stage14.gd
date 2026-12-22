extends SceneTree
## Validacao da Etapa 14: XP, nivel, ataques e vantagens elementais dos Lumons.
## Confere: a config (assets/data/progression.tres); atributos por nivel (nivel
## 1 = atributos base); XP por vitoria e para o proximo nivel; vantagem
## elemental (Fogo > Grama > Agua > Fogo, Normal neutro, duplos multiplicam);
## ataques aprendidos por nivel e o limite de 4 (sai o mais fraco); o parceiro
## em GameState (sobe de nivel, aprende ataques, vida acompanha); o combate
## (dano com poder e vantagem, avisos, ataques de status, IA); a tela de
## batalha (lista de ataques, nivel nas placas, XP na vitoria); o nivel dos
## selvagens; e o nome "Lumon" nos textos.
## Uso: godot --headless --path . --script res://tools/validate_stage14.gd

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const E := MonsterData.Element

var _failures := 0


func _initialize() -> void:
	# Estes testes sao do jogo normal: parceiro comeca no nivel 1 (a opcao
	# temporaria de comecar no maximo, de 2026-12-21, fica desligada).
	LumonProgression.config().starter_max_level = false
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 14 (XP, ataques e elementos) ===")
	_check_config()
	_check_stats_and_xp()
	_check_effectiveness()
	_check_moves()
	_check_partner()
	_check_combat()
	_check_ai()
	_check_wild_levels()
	await _check_battle_scene()
	_check_texts()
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
	LumonProgression.set_config(null)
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


func _check_config() -> void:
	print("--- Config ---")
	var cfg := load("res://assets/data/progression.tres") as ProgressionConfig
	_check(cfg != null, "progression.tres carrega como ProgressionConfig")
	if cfg == null:
		return
	_check(cfg.max_level == 20 and cfg.max_moves == 4, "nivel maximo 20 e ate 4 ataques")
	_check(is_equal_approx(cfg.super_effective, 2.0) and is_equal_approx(cfg.not_effective, 0.5),
		"vantagem 2x e desvantagem 0,5x")
	_check(cfg.wild_day_levels == Vector2i(1, 6) and cfg.wild_night_levels == Vector2i(3, 8),
		"selvagens: nivel 1-6 de dia e 3-8 de noite")
	_check(LumonProgression.config() != null and LumonProgression.max_level() == 20,
		"LumonProgression usa a config padrao")


func _check_stats_and_xp() -> void:
	print("--- Atributos e XP ---")
	var varkhan := _monster(MonsterCatalog.VARKHAN_ID)
	_check(LumonProgression.stat_at(20, 1) == 20 and LumonProgression.stat_at(9, 1) == 9,
		"nivel 1 = atributos base")
	_check(LumonProgression.stat_at(20, 11) == 40 and LumonProgression.stat_at(20, 20) == 58,
		"atributo cresce 10% do base por nivel (20 -> 40 no nivel 11, 58 no 20)")
	_check(LumonProgression.stat_at(20, 99) == LumonProgression.stat_at(20, 20),
		"nivel acima do maximo e' limitado a 20")
	_check(LumonProgression.max_hp_at(varkhan, 1) == varkhan.base_hp, "vida maxima no nivel 1 = base_hp")
	_check(LumonProgression.xp_to_next(1) == 20 and LumonProgression.xp_to_next(5) == 60,
		"XP para subir: 20 no nivel 1, 60 no nivel 5")
	_check(LumonProgression.xp_to_next(20) == 0, "no nivel maximo nao ha proximo nivel")
	_check(LumonProgression.xp_reward(1) == 14 and LumonProgression.xp_reward(6) == 44,
		"XP da vitoria cresce com o nivel do derrotado (14 no 1, 44 no 6)")
	var b := BattleMonster.from_monster_data(varkhan, 5)
	_check(b.level == 5 and b.max_hp == LumonProgression.stat_at(varkhan.base_hp, 5)
		and b.attack == LumonProgression.stat_at(varkhan.base_attack, 5), "Lumon de batalha no nivel 5 com atributos do nivel")
	var b1 := BattleMonster.from_monster_data(varkhan)
	_check(b1.level == 1 and b1.max_hp == varkhan.base_hp and b1.attack == varkhan.base_attack
		and b1.defense == varkhan.base_defense and b1.speed == varkhan.base_speed,
		"sem nivel, a batalha continua com os atributos base")


func _check_effectiveness() -> void:
	print("--- Vantagem elemental ---")
	var eff := LumonProgression.effectiveness
	_check(is_equal_approx(eff.call(E.FIRE, [E.GRASS]), 2.0), "Fogo contra Grama: 2x")
	_check(is_equal_approx(eff.call(E.GRASS, [E.WATER]), 2.0), "Grama contra Agua: 2x")
	_check(is_equal_approx(eff.call(E.WATER, [E.FIRE]), 2.0), "Agua contra Fogo: 2x")
	_check(is_equal_approx(eff.call(E.GRASS, [E.FIRE]), 0.5)
		and is_equal_approx(eff.call(E.WATER, [E.GRASS]), 0.5)
		and is_equal_approx(eff.call(E.FIRE, [E.WATER]), 0.5), "no sentido contrario: 0,5x")
	_check(is_equal_approx(eff.call(E.FIRE, [E.FIRE]), 1.0), "mesmo elemento: neutro")
	var normal_ok := true
	for el: E in [E.FIRE, E.GRASS, E.WATER, E.NORMAL]:
		normal_ok = normal_ok and is_equal_approx(eff.call(E.NORMAL, [el]), 1.0) \
			and is_equal_approx(eff.call(el, [E.NORMAL]), 1.0)
	_check(normal_ok, "Normal: sem vantagem nem desvantagem contra ninguem")
	_check(is_equal_approx(eff.call(E.FIRE, [E.WATER, E.GRASS]), 1.0), "duplo Agua+Grama contra Fogo: 0,5 x 2 = 1")
	_check(is_equal_approx(eff.call(E.GRASS, [E.WATER, E.FIRE]), 1.0)
		and is_equal_approx(eff.call(E.WATER, [E.FIRE, E.NORMAL]), 2.0), "duplos multiplicam os dois elementos")
	_check(LumonProgression.effectiveness_text(2.0) == "E' super eficaz!"
		and LumonProgression.effectiveness_text(0.5) == "Nao e' muito eficaz..."
		and LumonProgression.effectiveness_text(1.0) == "", "avisos de eficacia")


func _check_moves() -> void:
	print("--- Ataques ---")
	# Golpes proprios de cada Lumon (2026-12-20; 8 desde 2026-12-21): 2 no nivel 1,
	# mais nos niveis 3, 5, 8, 10, 15 e 20.
	var varkhan := _monster(MonsterCatalog.VARKHAN_ID)
	_check(LumonProgression.moves_at(varkhan, 1) == _names([&"scratch", &"fireball"]),
		"nivel 1: Arranhao (Normal) e Bola de Fogo (Fogo)")
	_check(LumonProgression.moves_at(varkhan, 3) == _names([&"scratch", &"fireball", &"ember"]),
		"Varkhan aprende Brasa no nivel 3")
	_check(LumonProgression.moves_at(varkhan, 5) == _names([&"scratch", &"fireball", &"ember", &"smoke"]),
		"Varkhan aprende Fumaca no nivel 5")
	var eight := true
	for id: StringName in MoveCatalog.LUMON_LEARNSETS:
		var levels: Array = []
		var ids: Array = []
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[id]:
			levels.append(int(entry[0]))
			if not ids.has(entry[1]):
				ids.append(entry[1])
		eight = eight and levels == [1, 1, 3, 5, 8, 10, 15, 20] and ids.size() == 8
	_check(eight, "cada Lumon aprende 8 ataques diferentes (niveis 1, 1, 3, 5, 8, 10, 15 e 20)")
	var known := LumonProgression.known_moves_at(varkhan, 20)
	_check(known.size() == 8 and known.slice(0, 4) == LumonProgression.moves_at(varkhan, 20),
		"no nivel 20 sabe os 8: os 4 mais fortes na batalha, o resto na reserva")
	var bench: Array[StringName] = [&"scratch", &"ember", &"smoke", &"flame"]
	var out := LumonProgression.learn_known(bench, &"inferno")
	_check(out == &"scratch" and bench.size() == 5 and bench.slice(0, 4).has(&"inferno") and bench[4] == &"scratch",
		"ficha cheia: o novo forte entra na batalha e o mais fraco vai para a reserva (nada e' esquecido)")
	_check(LumonProgression.learn_known(bench, &"tackle") == &"" and bench[5] == &"tackle",
		"ataque mais fraco que os da batalha vai direto para a reserva")
	var at15 := LumonProgression.moves_at(varkhan, 15)
	_check(at15.size() == 4 and at15.has(&"fire_blast") and at15.has(&"flamethrower") and not at15.has(&"scratch"),
		"nivel 15: 4 ataques, Arranhao (mais fraco) saiu")
	var dual := _monster(MonsterCatalog.MYRTHALIS_ID)
	_check(dual != null and dual.is_dual_element(), "Myrthalis tem dois elementos")
	if dual != null:
		var at5 := LumonProgression.moves_at(dual, 5)
		_check(at5.has(&"whirlpool") and at5.has(&"leaf_gust"), "duplo tem golpes dos dois elementos (Agua e Grama)")
		_check(LumonProgression.moves_at(dual, 20).size() == 4, "duplo continua com no maximo 4")
	var moves: Array[StringName] = [&"tackle", &"ember", &"smoke", &"flame"]
	var dropped := LumonProgression.learn(moves, &"inferno")
	_check(dropped == &"tackle" and moves.size() == 4 and moves.has(&"inferno"),
		"ao aprender o 5o, sai o de menor forca")
	_check(LumonProgression.learn(moves, &"inferno") == &"" and moves.size() == 4, "ataque repetido nao entra de novo")
	var sum_ok := MoveCatalog.move_summary(&"ember") == "Fogo  Esp. 120" \
		and MoveCatalog.move_summary(&"claw") == "Normal  Fis. 110" \
		and MoveCatalog.move_summary(&"mist") == "Água  Cura" \
		and MoveCatalog.move_summary(&"shell") == "Água  Defesa + (5 turnos)"
	_check(sum_ok, "resumo do ataque para a interface (fisico/especial e poder)")
	var all_ok := true
	for el: E in MoveCatalog.LEARNSETS:
		for entry: Array in MoveCatalog.LEARNSETS[el]:
			all_ok = all_ok and MoveCatalog.has_move(entry[1])
	for id: StringName in MoveCatalog.LUMON_LEARNSETS:
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[id]:
			all_ok = all_ok and MoveCatalog.has_move(entry[1])
	_check(all_ok, "todos os golpes aprendidos existem no catalogo")


func _check_partner() -> void:
	print("--- Lumon parceiro ---")
	GameState.clear_selection()
	_check(GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID), "parceiro Varkhan confirmado")
	_check(GameState.get_monster_level() == 1 and GameState.get_monster_xp() == 0
		and GameState.get_monster_moves() == _names([&"scratch", &"fireball"]), "parceiro comeca no nivel 1 com 2 golpes")
	var small := GameState.add_monster_xp(10)
	_check(small["levels"] == 0 and GameState.get_monster_xp() == 10, "10 de XP: ainda nivel 1")
	GameState.set_monster_hp(5)
	var hp_before := GameState.get_monster_hp()
	var max_before := GameState.get_monster_max_hp()
	var up := GameState.add_monster_xp(10)
	_check(up["levels"] == 1 and GameState.get_monster_level() == 2 and GameState.get_monster_xp() == 0,
		"20 de XP: sobe para o nivel 2")
	_check(GameState.get_monster_max_hp() > max_before
		and GameState.get_monster_hp() == hp_before + GameState.get_monster_max_hp() - max_before,
		"ao subir, a vida maxima cresce e a vida atual sobe junto")
	var big := GameState.add_monster_xp(LumonProgression.xp_to_next(2) + LumonProgression.xp_to_next(3)
		+ LumonProgression.xp_to_next(4))
	_check(big["levels"] == 3 and GameState.get_monster_level() == 5, "muito XP sobe varios niveis de uma vez")
	_check((big["learned"] as Array).has(&"smoke") and GameState.get_monster_moves().has(&"smoke"),
		"no nivel 5 aprendeu Fumaca")
	GameState.add_monster_xp(100000)
	_check(GameState.get_monster_level() == 20 and GameState.get_monster_xp() == 0, "XP para no nivel 20")
	_check(GameState.get_monster_moves().size() == 4 and GameState.get_monster_moves().has(&"fire_blast"),
		"no nivel 20: 4 ataques, com Explosao de Fogo")
	_check(GameState.add_monster_xp(50)["xp"] == 0, "no nivel maximo nao ganha mais XP")
	GameState.confirm_monster_selection(MonsterCatalog.NERITH_ID)
	_check(GameState.get_monster_level() == 1 and GameState.get_monster_moves() == _names([&"sting", &"water_jet"]),
		"trocar de parceiro recomeca no nivel 1")
	_check(GameState.add_monster_xp(LumonProgression.xp_to_next(1) + LumonProgression.xp_to_next(2))["learned"] == [&"surge"]
		and GameState.get_monster_known_moves() == _names([&"sting", &"water_jet", &"surge"]),
		"ao subir de nivel ganha ataque novo (Nerith: Onda no nivel 3)")
	_check_starter_max()
	_check_move_order()


## Opcao temporaria (2026-12-21): o inicial comeca no nivel maximo com tudo.
func _check_starter_max() -> void:
	LumonProgression.config().starter_max_level = true
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var known := GameState.get_monster_known_moves()
	_check(GameState.get_monster_level() == LumonProgression.max_level() and known.size() == 8
		and GameState.get_monster_moves().size() == 4 and known.has(&"mega_impact"),
		"com a opcao ligada o inicial comeca no nivel 20 com os 8 ataques")
	LumonProgression.config().starter_max_level = false


## Ficha: trocar a ordem decide quais 4 vao para a batalha.
func _check_move_order() -> void:
	LumonProgression.config().starter_max_level = true
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var known := GameState.get_monster_known_moves()
	var reserve: StringName = known[6]
	_check(not GameState.get_monster_moves().has(reserve) and GameState.swap_monster_moves(0, 6)
		and GameState.get_monster_moves()[0] == reserve and GameState.get_monster_known_moves()[6] == known[0],
		"trocar um ataque da reserva com um da batalha")
	_check(not GameState.swap_monster_moves(0, 99) and not GameState.swap_monster_moves(2, 2),
		"troca com indice invalido nao muda nada")
	var reversed := GameState.get_monster_known_moves()
	reversed.reverse()
	_check(GameState.set_monster_move_order(reversed) and GameState.get_monster_known_moves() == reversed,
		"a ordem inteira pode ser definida")
	var wrong := reversed.duplicate()
	wrong[0] = &"tackle"
	_check(not GameState.set_monster_move_order(wrong), "ordem com ataque que ele nao sabe e' recusada")
	var xp := GameState.add_monster_xp(500)
	_check(xp["xp"] == 0 and GameState.get_monster_known_moves() == reversed, "no nivel maximo a ordem fica")
	LumonProgression.config().starter_max_level = false


func _pair(attacker_id: StringName, defender_id: StringName, attacker_level: int = 10) -> BattleManager:
	var manager := BattleManager.new()
	var a := BattleMonster.from_monster_data(_monster(attacker_id), attacker_level)
	var d := BattleMonster.from_monster_data(_monster(defender_id), 1)
	a.speed = 99
	manager.start(a, d)
	return manager


func _check_combat() -> void:
	print("--- Combate ---")
	# "Atacar" sem escolher usa o primeiro golpe de dano (Arranhao, fisico).
	var basic := BattleManager.new()
	basic.start(BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID)),
		BattleMonster.from_monster_data(_monster(MonsterCatalog.KAEDRON_ID)))
	var r: Dictionary = basic.player_attack()
	_check(r["performed"] and r["damage"] == 1 and r["move"] == &"scratch",
		"Arranhao (fisico) contra a defesa alta do Kaedron: ATK 5 - DEF 11 -> minimo 1")

	var m := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.SYLVARN_ID)
	var player := m.get_player()
	var target := m.get_opponent()
	var base := BattleManager.base_damage(player.effective_sp_attack(), target.effective_sp_defense())
	var expected := int(round(base * 1.6 * 2.0))
	_check(BattleManager.move_damage(player, target, &"flamethrower") == expected,
		"Lanca-chamas (especial, poder 160) contra Grama: (ATK SP - DEF SP) x 1,6 x 2")
	var res: Dictionary = m.player_use_move(&"flamethrower")
	_check(res["performed"] and res["damage"] == expected and is_equal_approx(res["effectiveness"], 2.0),
		"usar Lanca-chamas tira %d de vida" % expected)
	var msgs: Array = res["messages"]
	_check(msgs.any(func(t: String) -> bool: return t.contains("usa Lanca-chamas"))
		and msgs.has("E' super eficaz!"), "mensagem com o nome do ataque e 'E' super eficaz!'")

	var weak := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID)
	var wres: Dictionary = weak.player_use_move(&"fireball")
	_check(wres["performed"] and is_equal_approx(wres["effectiveness"], 0.5)
		and (wres["messages"] as Array).has("Nao e' muito eficaz..."), "Bola de Fogo contra Agua: 'Nao e' muito eficaz...'")

	var unknown := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID, 1)
	var ures: Dictionary = unknown.player_use_move(&"inferno")
	_check(not ures["performed"] and ures["reason"] == &"invalid_move", "ataque que o Lumon nao conhece e' recusado")

	# Status: Casca Dura (defesa +), Fumaca (ataque -), Nevoa (cura).
	var guard := _pair(MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID)
	guard.get_player().moves.append(&"bark")
	var gres: Dictionary = guard.player_use_move(&"bark")
	_check(gres["performed"] and gres["action"] == BattleManager.ACTION_MOVE and guard.get_player().defense_stage == 1
		and guard.get_player().effective_defense() > guard.get_player().defense, "Casca Dura sobe a defesa (estagio +1)")
	# Nivel 5: com 8 ataques por Lumon (2026-12-21) os de status saem da batalha no 10.
	var smoke := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID, 5)
	smoke.player_use_move(&"smoke")
	_check(smoke.get_opponent().attack_stage == -1
		and smoke.get_opponent().effective_attack() < smoke.get_opponent().attack, "Fumaca baixa o ataque do adversario")
	var heal := _pair(MonsterCatalog.NERITH_ID, MonsterCatalog.KAEDRON_ID, 5)
	heal.get_player().hp = 5
	var hres: Dictionary = heal.player_use_move(&"mist")
	var heal_amount := int(round(heal.get_player().max_hp * 0.3))
	_check(hres["performed"] and heal.get_player().hp == 5 + heal_amount and hres["healed"] == heal_amount,
		"Nevoa cura 30% da vida maxima")
	var cap := _pair(MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID)
	cap.get_player().defense_stage = 2
	cap.get_player().moves.append(&"bark")
	cap.player_use_move(&"bark")
	_check(cap.get_player().defense_stage == 2, "estagio nao passa de +2")


func _check_ai() -> void:
	print("--- IA ---")
	var self_m := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 10)
	var grass := BattleMonster.from_monster_data(_monster(MonsterCatalog.SYLVARN_ID), 10)
	self_m.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_move(self_m, grass) == &"flamethrower",
		"IA escolhe o ataque de mais dano (Lanca-chamas contra Grama)")
	var water := BattleMonster.from_monster_data(_monster(MonsterCatalog.NERITH_ID), 10)
	var best_damage := 0
	for move_id: StringName in self_m.moves:
		if MoveCatalog.is_damage(move_id):
			best_damage = maxi(best_damage, BattleManager.move_damage(self_m, water, move_id))
	_check(BattleManager.move_damage(self_m, water, BattleAI.choose_move(self_m, water)) == best_damage,
		"contra Agua, a IA usa o golpe que causa mais dano")
	var crab := BattleMonster.from_monster_data(_monster(MonsterCatalog.NYMBRYALIS_ID), 1)
	_check(BattleAI.choose_move(crab, grass) == &"shell", "defensor ergue a Carapaca quando ela nao esta ativa")
	crab.fortify_turns = 3
	crab.last_action = BattleManager.ACTION_MOVE
	_check(BattleAI.choose_move(crab, grass) == &"claw", "com a Carapaca ativa, o defensor ataca")
	var fresh := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 5)
	_check(BattleAI.choose_move(fresh, grass) == &"smoke", "na primeira acao, a IA usa o ataque de status")
	var healer := BattleMonster.from_monster_data(_monster(MonsterCatalog.NERITH_ID), 5)
	healer.hp = 3
	healer.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_action(healer, grass) == BattleManager.ACTION_ATTACK
		and BattleAI.choose_move(healer, grass) == &"mist", "com vida baixa, quem sabe curar se cura")
	var low := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 1)
	low.hp = 2
	low.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_action(low, grass) == BattleManager.ACTION_DEFEND, "sem cura, a IA continua se defendendo")


func _check_wild_levels() -> void:
	print("--- Selvagens ---")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var day_ok := true
	var night_ok := true
	var day_seen := {}
	for i in 300:
		var d := LumonProgression.roll_wild_level(rng, false)
		var n := LumonProgression.roll_wild_level(rng, true)
		day_ok = day_ok and d >= 1 and d <= 6
		night_ok = night_ok and n >= 3 and n <= 8
		day_seen[d] = true
	_check(day_ok and day_seen.size() == 6, "de dia: niveis 1 a 6")
	_check(night_ok, "de noite: niveis 3 a 8")


func _check_battle_scene() -> void:
	print("--- Tela de batalha ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	GameState.set_monster_level(4)
	var battle := (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	battle.set("opponent_level", 4)
	root.add_child(battle)
	battle.set_action_delay(0.0)
	await _wait_frames(3)
	var manager: BattleManager = battle.get_manager()
	if not manager.has_started():
		battle.call("start_from_game_state")
	_check(manager.get_player().level == 4 and manager.get_player().moves.size() == 3,
		"a batalha usa o nivel e os ataques do parceiro (nivel 4, 3 ataques)")
	_check(manager.get_opponent().level == 4, "o adversario vem no nivel sorteado (4)")
	var player_level := battle.find_child("LevelLabel", true, false) as Label
	_check(player_level != null and player_level.text.begins_with("Nv."), "placas mostram o nivel")
	var xp_bar := battle.find_child("XpBar", true, false) as ProgressBar
	_check(xp_bar != null and xp_bar.visible, "barra de XP na placa do jogador")
	if not manager.is_player_turn():
		await _wait_frames(5)
	var attack := battle.find_child("AttackButton", true, false) as Button
	attack.pressed.emit()
	await _wait_frames(2)
	var move0 := battle.find_child("MoveButton0", true, false) as Button
	var move2 := battle.find_child("MoveButton2", true, false) as Button
	var move3 := battle.find_child("MoveButton3", true, false) as Button
	_check(battle.is_moves_open() and move0.visible and move2.visible and not move3.visible
		and not attack.visible, "Ataque abre a lista com os 3 golpes que ele sabe")
	_check(move0.text.contains("Arranhao") and move2.text.contains("Brasa"), "botoes com nome e resumo do ataque")
	var back := battle.find_child("MoveBackButton", true, false) as Button
	back.pressed.emit()
	await _wait_frames(2)
	_check(not battle.is_moves_open() and attack.visible, "Voltar fecha a lista")
	attack.pressed.emit()
	await _wait_frames(1)
	var hp_before := manager.get_opponent().hp
	battle.use_move(1)
	await _wait_frames(4)
	_check(manager.get_opponent().hp < hp_before, "escolher Bola de Fogo ataca o adversario")
	_check(manager.get_log().any(func(t: String) -> bool: return t.contains("usa Bola de Fogo"))
		and manager.get_log().has("E' super eficaz!"), "historico mostra o ataque e a vantagem")
	# Vence e ganha XP.
	var xp_before := GameState.get_monster_xp()
	manager.get_opponent().hp = 1
	for i in 6:
		if manager.is_finished():
			break
		if manager.is_player_turn() and not battle.is_resolving():
			manager.player_attack()
			battle.call("_refresh_ui")
		await _wait_frames(3)
	var result: Dictionary = battle.get_xp_result()
	_check(manager.is_finished() and result.get("xp", 0) == LumonProgression.xp_reward(4),
		"vitoria da XP pelo nivel do derrotado (%d)" % LumonProgression.xp_reward(4))
	_check(GameState.get_monster_xp() == xp_before + LumonProgression.xp_reward(4)
		or GameState.get_monster_level() > 6, "o XP fica guardado no parceiro")
	_check(manager.get_log().any(func(t: String) -> bool: return t.contains("de XP")), "historico avisa o XP ganho")
	battle.queue_free()
	await _wait_frames(2)


func _check_texts() -> void:
	print("--- Nome Lumon ---")
	var hud := FileAccess.get_file_as_string("res://scenes/ui/hud.tscn")
	_check(hud.contains("[R] Lumons") and not hud.contains("Monstros"), "dica da HUD diz Lumons")
	var sel := FileAccess.get_file_as_string("res://scenes/ui/monster_selection.tscn")
	_check(sel.contains("Escolha seu primeiro Lumon"), "selecao inicial fala em Lumon")
	var soul := FileAccess.get_file_as_string("res://scripts/ui/soul_inventory_panel.gd")
	_check(soul.contains("\"Lumons\""), "aba Lumons (parceiro + capturados): 'Lumons'")
	var tabs := FileAccess.get_file_as_string("res://scripts/ui/backpack_ui.gd")
	_check(tabs.contains("\"Lumons (R)\""), "aba da mochila: 'Lumons (R)'")
