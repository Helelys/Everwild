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
	LumonProgression.config().starter_level = 1
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa 14 (XP, ataques e elementos) ===")
	_check_config()
	_check_stats_and_xp()
	_check_effectiveness()
	_check_level_edge()
	_check_black_white()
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
	_check(cfg.max_level == 50 and cfg.max_moves == 4, "nível máximo 50 e até 4 ataques")
	_check(is_equal_approx(cfg.super_effective, 2.0) and is_equal_approx(cfg.not_effective, 0.5),
		"vantagem 2x e desvantagem 0,5x")
	_check(cfg.wild_day_levels == Vector2i(2, 4) and cfg.wild_night_levels == Vector2i(4, 6),
		"floresta: nível 2-4 de dia e 4-6 de noite")
	_check(LumonProgression.config() != null and LumonProgression.max_level() == 50,
		"LumonProgression usa a config padrão")


func _check_stats_and_xp() -> void:
	print("--- Atributos e XP ---")
	var varkhan := _monster(MonsterCatalog.VARKHAN_ID)
	_check(LumonProgression.stat_at(20, 1) == 20 and LumonProgression.stat_at(9, 1) == 9,
		"nível 1 = atributos base")
	_check(LumonProgression.stat_at(20, 11) == 40 and LumonProgression.stat_at(20, 20) == 58,
		"atributo cresce 10% do base por nível (20 -> 40 no nível 11, 58 no 20)")
	_check(LumonProgression.stat_at(20, 99) == LumonProgression.stat_at(20, 50),
		"nível acima do máximo é limitado a 50")
	_check(LumonProgression.max_hp_at(varkhan, 1) == varkhan.base_hp, "vida máxima no nível 1 = base_hp")
	_check(LumonProgression.xp_to_next(1) == 20 and LumonProgression.xp_to_next(5) == 60,
		"XP para subir: 20 no nível 1, 60 no nível 5")
	_check(LumonProgression.xp_to_next(50) == 0, "no nível máximo não há próximo nível")
	_check(LumonProgression.xp_reward(1) == 14 and LumonProgression.xp_reward(6) == 44,
		"XP da vitória cresce com o nível do derrotado (14 no 1, 44 no 6)")
	var b := BattleMonster.from_monster_data(varkhan, 5)
	_check(b.level == 5 and b.max_hp == LumonProgression.stat_at(varkhan.base_hp, 5)
		and b.attack == LumonProgression.stat_at(varkhan.base_attack, 5), "Lumon de batalha no nível 5 com atributos do nível")
	var b1 := BattleMonster.from_monster_data(varkhan)
	_check(b1.level == 1 and b1.max_hp == varkhan.base_hp and b1.attack == varkhan.base_attack
		and b1.defense == varkhan.base_defense and b1.speed == varkhan.base_speed,
		"sem nível, a batalha continua com os atributos base")


func _check_effectiveness() -> void:
	print("--- Vantagem elemental ---")
	var eff := LumonProgression.effectiveness
	_check(is_equal_approx(eff.call(E.FIRE, [E.GRASS]), 2.0), "Fogo contra Grama: 2x")
	_check(is_equal_approx(eff.call(E.GRASS, [E.WATER]), 2.0), "Grama contra Água: 2x")
	_check(is_equal_approx(eff.call(E.WATER, [E.FIRE]), 2.0), "Água contra Fogo: 2x")
	_check(is_equal_approx(eff.call(E.GRASS, [E.FIRE]), 0.5)
		and is_equal_approx(eff.call(E.WATER, [E.GRASS]), 0.5)
		and is_equal_approx(eff.call(E.FIRE, [E.WATER]), 0.5), "no sentido contrário: 0,5x")
	_check(is_equal_approx(eff.call(E.FIRE, [E.FIRE]), 1.0), "mesmo elemento: neutro")
	var normal_ok := true
	for el: E in [E.FIRE, E.GRASS, E.WATER, E.STONE, E.NORMAL]:
		normal_ok = normal_ok and is_equal_approx(eff.call(E.NORMAL, [el]), 1.0) \
			and is_equal_approx(eff.call(el, [E.NORMAL]), 1.0)
	_check(normal_ok, "Normal: neutro contra Fogo, Grama, Água, Pedra e Normal")
	_check(is_equal_approx(eff.call(E.FIRE, [E.WATER, E.GRASS]), 1.0), "duplo Água+Grama contra Fogo: os dois se anulam")
	_check(is_equal_approx(eff.call(E.GRASS, [E.WATER, E.FIRE]), 1.0)
		and is_equal_approx(eff.call(E.WATER, [E.FIRE, E.NORMAL]), 2.0), "duplos multiplicam os dois elementos")
	_check(LumonProgression.effectiveness_text(2.0) == "É super eficaz!"
		and LumonProgression.effectiveness_text(0.5) == "Não é muito eficaz..."
		and LumonProgression.effectiveness_text(1.0) == "", "avisos de eficacia")


## Vantagem com niveis a mais (pedido do usuario, 2026-12-27): o Varkhan nivel 5
## derruba qualquer Lumon de Grama nivel 2 da floresta com uma Bola de Fogo.
func _check_level_edge() -> void:
	print("--- Vantagem com níveis a mais ---")
	var edge := LumonProgression.level_edge
	_check(is_equal_approx(edge.call(2.0, 5, 2), 1.3) and is_equal_approx(edge.call(2.0, 30, 2), 1.5),
		"3 níveis acima: +30%; o reforço para em 5 níveis (+50%)")
	_check(is_equal_approx(edge.call(2.0, 5, 5), 1.0) and is_equal_approx(edge.call(2.0, 2, 5), 1.0),
		"mesmo nível ou abaixo: sem reforço")
	_check(is_equal_approx(edge.call(1.0, 9, 2), 1.0) and is_equal_approx(edge.call(0.5, 9, 2), 1.0),
		"sem vantagem elemental o nível não reforça")
	var varkhan := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 5)
	for id: StringName in [MonsterCatalog.SYLVANIN_ID, MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID, MonsterCatalog.SYLVARN_ID]:
		var foe := BattleMonster.from_monster_data(_monster(id), 2)
		# Mesmo no pior sorteio do dano.
		var damage := int(round(BattleManager.move_damage(varkhan, foe, &"fireball") * LumonProgression.config().damage_roll_min))
		_check(damage >= foe.max_hp, "Varkhan nível 5 vence %s nível 2 em um golpe (%d de %d)" % [foe.display_name, damage, foe.max_hp])


## Dano como no Black & White (pedido do usuario, 2026-12-28).
func _check_black_white() -> void:
	print("--- Dano Black & White ---")
	# Todo golpe do proprio elemento com vantagem, no mesmo nivel, tira um pedaco
	# de verdade da vida.
	var worst := 1.0
	var pair := ""
	for level: int in [5, 12, 20, 35, 50]:
		for a: StringName in MonsterCatalog.MONSTER_PATHS:
			var user := BattleMonster.from_monster_data(_monster(a), level)
			for b: StringName in MonsterCatalog.MONSTER_PATHS:
				var foe := BattleMonster.from_monster_data(_monster(b), level)
				var strongest := 0
				for move: StringName in user.moves:
					if MoveCatalog.is_damage(move) and MoveCatalog.move_element(move) in user.get_elements() and LumonProgression.effectiveness(MoveCatalog.move_element(move), foe.get_elements()) > 1.0:
						strongest = maxi(strongest, BattleManager.move_damage(user, foe, move))
				if strongest > 0 and float(strongest) / foe.max_hp < worst:
					worst = float(strongest) / foe.max_hp
					pair = "%s x %s, nível %d" % [a, b, level]
	_check(worst >= 0.2, "o pior golpe com vantagem ainda tira %d%% da vida (%s)" % [int(worst * 100.0), pair])
	var grass := BattleMonster.from_monster_data(_monster(MonsterCatalog.SYLVARN_ID), 5)
	var stone := BattleMonster.from_monster_data(_monster(&"rokthar"), 5)
	var hit := BattleManager.move_damage(grass, stone, &"leaf_cut")
	_check(hit * 2 >= stone.max_hp, "Grama contra Pedra (Sylvarn x Rokthar, nível 5): dois golpes vencem (%d de %d)" % [hit, stone.max_hp])
	_check(BattleManager.move_damage(grass, stone, &"tackle") < hit, "o golpe do elemento certo vale mais que a Investida")
	# Sorteio: 85% a 100%, com critico de vez em quando.
	var m := BattleManager.new()
	m.set_rng_seed(7)
	var low := 999
	var high := 0
	var criticals := 0
	for i in 2000:
		var roll := m.roll_damage(100)
		if roll["critical"]:
			criticals += 1
			_failures += int(roll["damage"] < 170 or roll["damage"] > 200)
		else:
			low = mini(low, roll["damage"])
			high = maxi(high, roll["damage"])
	_check(low == 85 and high == 100, "o dano varia de 85%% a 100%% (%d a %d)" % [low, high])
	_check(criticals > 80 and criticals < 175, "crítico em cerca de 1 a cada 16 golpes, em dobro (%d em 2000)" % criticals)


func _check_moves() -> void:
	print("--- Ataques ---")
	# Golpes proprios de cada Lumon (2026-12-20; 8 desde 2026-12-21): 2 no nivel 1,
	# mais nos niveis 4, 9, 16, 25, 35 e 45.
	var varkhan := _monster(MonsterCatalog.VARKHAN_ID)
	_check(LumonProgression.moves_at(varkhan, 1) == _names([&"scratch", &"fireball"]),
		"nível 1: Arranhão (Normal) e Bola de Fogo (Fogo)")
	_check(LumonProgression.moves_at(varkhan, 4) == _names([&"scratch", &"fireball", &"ember"]),
		"Varkhan aprende Brasa no nível 4")
	_check(LumonProgression.moves_at(varkhan, 9) == _names([&"scratch", &"fireball", &"ember", &"smoke"]),
		"Varkhan aprende Fumaça no nível 9")
	var eight := true
	for id: StringName in MoveCatalog.LUMON_LEARNSETS:
		var levels: Array = []
		var ids: Array = []
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[id]:
			levels.append(int(entry[0]))
			if not ids.has(entry[1]):
				ids.append(entry[1])
		eight = eight and levels == [1, 1, 4, 9, 16, 25, 35, 45] and ids.size() == 8
	_check(eight, "cada Lumon aprende 8 ataques diferentes (níveis 1, 1, 4, 9, 16, 25, 35 e 45)")
	var known := LumonProgression.known_moves_at(varkhan, 50)
	_check(known.size() == 8 and known.slice(0, 4) == LumonProgression.moves_at(varkhan, 50),
		"no nível 50 sabe os 8: os 4 mais fortes na batalha, o resto na reserva")
	var bench: Array[StringName] = [&"scratch", &"ember", &"smoke", &"flame"]
	var out := LumonProgression.learn_known(bench, &"inferno")
	_check(out == &"scratch" and bench.size() == 5 and bench.slice(0, 4).has(&"inferno") and bench[4] == &"scratch",
		"ficha cheia: o novo forte entra na batalha e o mais fraco vai para a reserva (nada é esquecido)")
	_check(LumonProgression.learn_known(bench, &"tackle") == &"" and bench[5] == &"tackle",
		"ataque mais fraco que os da batalha vai direto para a reserva")
	var at15 := LumonProgression.moves_at(varkhan, 35)
	_check(at15.size() == 4 and at15.has(&"fire_blast") and at15.has(&"flamethrower") and not at15.has(&"scratch"),
		"nível 35: 4 ataques, Arranhão (mais fraco) saiu")
	var dual := _monster(MonsterCatalog.MYRTHALIS_ID)
	_check(dual != null and dual.is_dual_element(), "Myrthalis tem dois elementos")
	if dual != null:
		var at5 := LumonProgression.moves_at(dual, 5)
		_check(at5.has(&"whirlpool") and at5.has(&"leaf_gust"), "duplo tem golpes dos dois elementos (Água e Grama)")
		_check(LumonProgression.moves_at(dual, 50).size() == 4, "duplo continua com no máximo 4")
	var moves: Array[StringName] = [&"tackle", &"ember", &"smoke", &"flame"]
	var dropped := LumonProgression.learn(moves, &"inferno")
	_check(dropped == &"tackle" and moves.size() == 4 and moves.has(&"inferno"),
		"ao aprender o 5o, sai o de menor força")
	_check(LumonProgression.learn(moves, &"inferno") == &"" and moves.size() == 4, "ataque repetido não entra de novo")
	var sum_ok := MoveCatalog.move_summary(&"ember") == "Fogo  Esp. 120" \
		and MoveCatalog.move_summary(&"claw") == "Normal  Fis. 110" \
		and MoveCatalog.move_summary(&"mist") == "Água  Cura" \
		and MoveCatalog.move_summary(&"shell") == "Água  Defesa + (5 turnos)"
	_check(sum_ok, "resumo do ataque para a interface (físico/especial e poder)")
	var all_ok := true
	for el: E in MoveCatalog.LEARNSETS:
		for entry: Array in MoveCatalog.LEARNSETS[el]:
			all_ok = all_ok and MoveCatalog.has_move(entry[1])
	for id: StringName in MoveCatalog.LUMON_LEARNSETS:
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[id]:
			all_ok = all_ok and MoveCatalog.has_move(entry[1])
	_check(all_ok, "todos os golpes aprendidos existem no catálogo")


func _check_partner() -> void:
	print("--- Lumon parceiro ---")
	GameState.clear_selection()
	_check(GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID), "parceiro Varkhan confirmado")
	_check(GameState.get_monster_level() == 1 and GameState.get_monster_xp() == 0
		and GameState.get_monster_moves() == _names([&"scratch", &"fireball"]), "parceiro começa no nível 1 com 2 golpes")
	var small := GameState.add_monster_xp(10)
	_check(small["levels"] == 0 and GameState.get_monster_xp() == 10, "10 de XP: ainda nível 1")
	GameState.set_monster_hp(5)
	var hp_before := GameState.get_monster_hp()
	var max_before := GameState.get_monster_max_hp()
	var up := GameState.add_monster_xp(10)
	_check(up["levels"] == 1 and GameState.get_monster_level() == 2 and GameState.get_monster_xp() == 0,
		"20 de XP: sobe para o nível 2")
	_check(GameState.get_monster_max_hp() > max_before
		and GameState.get_monster_hp() == hp_before + GameState.get_monster_max_hp() - max_before,
		"ao subir, a vida máxima cresce e a vida atual sobe junto")
	var big := GameState.add_monster_xp(LumonProgression.xp_to_next(2) + LumonProgression.xp_to_next(3)
		+ LumonProgression.xp_to_next(4))
	_check(big["levels"] == 3 and GameState.get_monster_level() == 5, "muito XP sobe vários níveis de uma vez")
	_check((big["learned"] as Array).has(&"ember") and GameState.get_monster_moves().has(&"ember"),
		"no nível 4 aprendeu Brasa")
	GameState.add_monster_xp(100000)
	_check(GameState.get_monster_level() == 50 and GameState.get_monster_xp() == 0, "XP para no nível 50")
	_check(GameState.get_monster_moves().size() == 4 and GameState.get_monster_moves().has(&"fire_blast"),
		"no nível 50: 4 ataques, com Explosão de Fogo")
	_check(GameState.add_monster_xp(50)["xp"] == 0, "no nível máximo não ganha mais XP")
	GameState.confirm_monster_selection(MonsterCatalog.NERITH_ID)
	_check(GameState.get_monster_level() == 1 and GameState.get_monster_moves() == _names([&"sting", &"water_jet"]),
		"trocar de parceiro recomeça no nível 1")
	_check(GameState.add_monster_xp(LumonProgression.xp_to_next(1) + LumonProgression.xp_to_next(2) + LumonProgression.xp_to_next(3))["learned"] == [&"surge"]
		and GameState.get_monster_known_moves() == _names([&"sting", &"water_jet", &"surge"]),
		"ao subir de nível ganha ataque novo (Nerith: Onda no nível 4)")
	_check_starter_max()
	_check_move_order()


## Opcao temporaria (2026-12-21): o inicial comeca no nivel maximo com tudo.
func _check_starter_max() -> void:
	LumonProgression.config().starter_max_level = true
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var known := GameState.get_monster_known_moves()
	_check(GameState.get_monster_level() == LumonProgression.max_level() and known.size() == 8
		and GameState.get_monster_moves().size() == 4 and known.has(&"mega_impact"),
		"com a opção ligada o inicial começa no nível 50 com os 8 ataques")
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
		"troca com índice inválido não muda nada")
	var reversed := GameState.get_monster_known_moves()
	reversed.reverse()
	_check(GameState.set_monster_move_order(reversed) and GameState.get_monster_known_moves() == reversed,
		"a ordem inteira pode ser definida")
	var wrong := reversed.duplicate()
	wrong[0] = &"tackle"
	_check(not GameState.set_monster_move_order(wrong), "ordem com ataque que ele não sabe é recusada")
	var xp := GameState.add_monster_xp(500)
	_check(xp["xp"] == 0 and GameState.get_monster_known_moves() == reversed, "no nível máximo a ordem fica")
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
	# "Atacar" sem escolher usa o primeiro golpe de dano (Arranhão, fisico).
	var basic := BattleManager.new()
	basic.start(BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID)),
		BattleMonster.from_monster_data(_monster(MonsterCatalog.KAEDRON_ID)))
	var r: Dictionary = basic.player_attack()
	_check(r["performed"] and r["damage"] >= 2 and r["move"] == &"scratch",
		"Arranhão (físico) contra a defesa alta do Kaedron ainda tira %d" % r["damage"])

	var m := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.SYLVARN_ID, 25)
	var player := m.get_player()
	var target := m.get_opponent()
	target.max_hp = 999
	target.hp = 999
	var base := BattleManager.base_damage(player.level, 70.0, player.effective_sp_attack(), target.effective_sp_defense())
	var expected := int(round(base * 1.5 * 2.0 * LumonProgression.level_edge(2.0, player.level, target.level)))
	_check(BattleManager.move_damage(player, target, &"flamethrower") == expected,
		"Lança-chamas (especial, poder 70) contra Grama: dano base x 1,5 do próprio elemento x 2 x reforço dos níveis")
	var res: Dictionary = m.player_use_move(&"flamethrower")
	var full := expected * (2 if res["critical"] else 1)
	_check(res["performed"] and res["damage"] >= int(full * 0.85) and res["damage"] <= full and is_equal_approx(res["effectiveness"], 2.0),
		"usar Lança-chamas tira de 85%% a 100%% de %d (tirou %d)" % [full, res["damage"]])
	var msgs: Array = res["messages"]
	_check(msgs.any(func(t: String) -> bool: return t.contains("usa Lança-chamas"))
		and msgs.has("É super eficaz!"), "mensagem com o nome do ataque e 'É super eficaz!'")

	var weak := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID)
	var wres: Dictionary = weak.player_use_move(&"fireball")
	_check(wres["performed"] and is_equal_approx(wres["effectiveness"], 0.5)
		and (wres["messages"] as Array).has("Não é muito eficaz..."), "Bola de Fogo contra Água: 'Não é muito eficaz...'")

	var unknown := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID, 1)
	var ures: Dictionary = unknown.player_use_move(&"inferno")
	_check(not ures["performed"] and ures["reason"] == &"invalid_move", "ataque que o Lumon não conhece é recusado")

	# Status: Casca Dura (defesa +), Fumaca (ataque -), Nevoa (cura).
	var guard := _pair(MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID)
	guard.get_player().moves.append(&"bark")
	var gres: Dictionary = guard.player_use_move(&"bark")
	_check(gres["performed"] and gres["action"] == BattleManager.ACTION_MOVE and guard.get_player().defense_stage == 1
		and guard.get_player().effective_defense() > guard.get_player().defense, "Casca Dura sobe a defesa (estágio +1)")
	# Nivel 9: aprende o ataque de status; mais adiante ele vai para a reserva.
	var smoke := _pair(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID, 9)
	smoke.player_use_move(&"smoke")
	_check(smoke.get_opponent().attack_stage == -1
		and smoke.get_opponent().effective_attack() < smoke.get_opponent().attack, "Fumaça baixa o ataque do adversário")
	var heal := _pair(MonsterCatalog.NERITH_ID, MonsterCatalog.KAEDRON_ID, 9)
	heal.get_player().hp = 5
	var hres: Dictionary = heal.player_use_move(&"mist")
	var heal_amount := int(round(heal.get_player().max_hp * 0.3))
	_check(hres["performed"] and heal.get_player().hp == 5 + heal_amount and hres["healed"] == heal_amount,
		"Névoa cura 30% da vida máxima")
	var cap := _pair(MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID)
	cap.get_player().defense_stage = 2
	cap.get_player().moves.append(&"bark")
	cap.player_use_move(&"bark")
	_check(cap.get_player().defense_stage == 2, "estágio não passa de +2")


func _check_ai() -> void:
	print("--- IA ---")
	var self_m := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 25)
	var grass := BattleMonster.from_monster_data(_monster(MonsterCatalog.SYLVARN_ID), 10)
	self_m.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_move(self_m, grass) == &"flamethrower",
		"IA escolhe o ataque de mais dano (Lança-chamas contra Grama)")
	var water := BattleMonster.from_monster_data(_monster(MonsterCatalog.NERITH_ID), 10)
	var best_damage := 0
	for move_id: StringName in self_m.moves:
		if MoveCatalog.is_damage(move_id):
			best_damage = maxi(best_damage, BattleManager.move_damage(self_m, water, move_id))
	_check(BattleManager.move_damage(self_m, water, BattleAI.choose_move(self_m, water)) == best_damage,
		"contra Água, a IA usa o golpe que causa mais dano")
	var crab := BattleMonster.from_monster_data(_monster(MonsterCatalog.NYMBRYALIS_ID), 1)
	_check(BattleAI.choose_move(crab, grass) == &"shell", "defensor ergue a Carapaça quando ela não está ativa")
	crab.fortify_turns = 3
	crab.last_action = BattleManager.ACTION_MOVE
	_check(BattleAI.choose_move(crab, grass) == &"claw", "com a Carapaça ativa, o defensor ataca")
	var fresh := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 9)
	_check(BattleAI.choose_move(fresh, grass) == &"smoke", "na primeira ação, a IA usa o ataque de status")
	var healer := BattleMonster.from_monster_data(_monster(MonsterCatalog.NERITH_ID), 9)
	healer.hp = 3
	healer.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_action(healer, grass) == BattleManager.ACTION_ATTACK
		and BattleAI.choose_move(healer, grass) == &"mist", "com vida baixa, quem sabe curar se cura")
	var low := BattleMonster.from_monster_data(_monster(MonsterCatalog.VARKHAN_ID), 1)
	low.hp = 2
	low.last_action = BattleManager.ACTION_ATTACK
	_check(BattleAI.choose_action(low, grass) == BattleManager.ACTION_DEFEND, "sem cura, a IA continua se defendendo")


func _check_wild_levels() -> void:
	print("--- Selvagens e nivel inicial ---")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	# Regiao, noite, faixa (pedido de 2026-12-24).
	for case: Array in [[&"forest", false, 2, 4], [&"forest", true, 4, 6], [&"beach", false, 6, 10],
			[&"beach", true, 6, 10], [&"volcano", false, 20, 30], [&"volcano", true, 20, 30]]:
		var seen := {}
		for i in 400:
			seen[LumonProgression.roll_wild_level(rng, case[1], case[0])] = true
		_check(seen.keys().min() == case[2] and seen.keys().max() == case[3],
			"%s, noite %s: níveis %d a %d" % case)
	var cave := load("res://assets/data/cave.tres") as CaveConfig
	_check(cave.wild_levels == Vector2i(11, 20) and cave.rokthar_level_bottom == 11 and cave.draknid_level_top == 20
		and cave.veydrak_level_bottom == 11 and cave.veydrak_level_top == 20, "caverna: níveis 11 a 20")
	var bosses: Array = range(4).map(func(i: int) -> int: return int(MainQuest.boss(i)["level"]))
	_check(bosses == [8, 12, 22, 30], "Guardiões acompanham as áreas %s" % [bosses])
	var saved := GameState.to_save()
	LumonProgression.config().starter_level = 5
	GameState.load_save(saved)
	_check(GameState.get_team().all(func(l: LumonInstance) -> bool: return l.level >= 5), "jogo salvo antigo: Lumons sobem ao nível 5")
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check(GameState.get_monster_level() == 5 and GameState.get_monster_moves().has(&"fireball"), "o inicial começa no nível 5")
	LumonProgression.config().starter_level = 1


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
		"a batalha usa o nível e os ataques do parceiro (nível 4, 3 ataques)")
	_check(manager.get_opponent().level == 4, "o adversário vem no nível sorteado (4)")
	var player_level := battle.find_child("LevelLabel", true, false) as Label
	_check(player_level != null and player_level.text.begins_with("Nv."), "placas mostram o nível")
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
	_check(move0.text.contains("Arranhão") and move2.text.contains("Brasa"), "botões com nome e resumo do ataque")
	var back := battle.find_child("MoveBackButton", true, false) as Button
	back.pressed.emit()
	await _wait_frames(2)
	_check(not battle.is_moves_open() and attack.visible, "Voltar fecha a lista")
	attack.pressed.emit()
	await _wait_frames(1)
	var hp_before := manager.get_opponent().hp
	# Antes do golpe: um critico ja' pode acabar a luta aqui.
	var xp_before := GameState.get_monster_xp()
	battle.use_move(1)
	await _wait_frames(4)
	_check(manager.get_opponent().hp < hp_before, "escolher Bola de Fogo ataca o adversário")
	_check(manager.get_log().any(func(t: String) -> bool: return t.contains("usa Bola de Fogo"))
		and manager.get_log().has("É super eficaz!"), "histórico mostra o ataque e a vantagem")
	# Vence e ganha XP.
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
		"vitória da XP pelo nível do derrotado (%d)" % LumonProgression.xp_reward(4))
	_check(GameState.get_monster_xp() == xp_before + LumonProgression.xp_reward(4)
		or GameState.get_monster_level() > 6, "o XP fica guardado no parceiro")
	_check(manager.get_log().any(func(t: String) -> bool: return t.contains("de XP")), "histórico avisa o XP ganho")
	battle.queue_free()
	await _wait_frames(2)


func _check_texts() -> void:
	print("--- Nome Lumon ---")
	var hud := FileAccess.get_file_as_string("res://scenes/ui/hud.tscn")
	_check(hud.contains("[R] Lumons") and not hud.contains("Monstros"), "dica da HUD diz Lumons")
	var sel := FileAccess.get_file_as_string("res://scenes/ui/monster_selection.tscn")
	_check(sel.contains("Escolha seu primeiro Lumon"), "seleção inicial fala em Lumon")
	var soul := FileAccess.get_file_as_string("res://scripts/ui/soul_inventory_panel.gd")
	_check(soul.contains("\"Lumons\""), "aba Lumons (parceiro + capturados): 'Lumons'")
	var tabs := FileAccess.get_file_as_string("res://scripts/ui/backpack_ui.gd")
	_check(tabs.contains("\"Lumons (R)\""), "aba da mochila: 'Lumons (R)'")
