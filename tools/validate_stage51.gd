extends SceneTree
## Validacao da Etapa 51 (2026-12-24): mundo parado com telas abertas, XP para a
## equipe toda, encontros mais frequentes, entrada e efeitos da batalha.
##   godot --headless --path . --script res://tools/validate_stage51.gd

const BATTLE := "res://scenes/combat/battle_scene.tscn"

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print(("[OK] " if ok else "[FALHA] ") + text)
	if not ok:
		_failures += 1


func _run() -> void:
	print("=== Validação da Etapa 51 (pausa, XP da equipe, encontros e efeitos) ===")
	await _check_team_xp()
	await _check_effects()
	await _check_world()
	_check_encounter_rate()
	print("TODAS AS VALIDAÇÕES PASSARAM" if _failures == 0 else "%d VALIDAÇÕES FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _fresh() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)


func _open_battle(with_intro: bool, boss: Dictionary = {}) -> Node:
	var battle := (load(BATTLE) as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	battle.set("opponent_level", 1)
	battle.set("action_delay", 0.05)
	battle.set("intro", with_intro)
	battle.set("boss", boss)
	root.add_child(battle)
	return battle


func _total_xp(member: LumonInstance) -> int:
	var total := member.xp
	for level in range(1, member.level):
		total += LumonProgression.xp_to_next(level)
	return total


func _check_team_xp() -> void:
	print("--- XP da equipe ---")
	_fresh()
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 5))
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.KAEDRON_ID, 1))
	GameState.get_team_member(2).set_hp(0)
	var battle := _open_battle(false)
	await process_frame
	var before: Array[int] = []
	for i in 3:
		before.append(_total_xp(GameState.get_team_member(i)))
	var manager: BattleManager = battle.call("get_manager")
	manager.battle_finished.emit(BattleManager.Outcome.PLAYER_VICTORY)
	var reward := LumonProgression.xp_reward(1)
	for i in 3:
		_check(_total_xp(GameState.get_team_member(i)) - before[i] == reward,
			"Lumon %d da equipe ganha a XP cheia (%d), sem dividir" % [i + 1, reward])
	_check(manager.get_log().any(func(t: String) -> bool: return t.contains("equipe toda")), "o histórico avisa a XP da equipe")
	battle.queue_free()
	await process_frame
	var fainted := LumonInstance.create(MonsterCatalog.NERITH_ID, 1)
	fainted.set_hp(0)
	fainted.add_xp(200)
	_check(fainted.level > 1 and fainted.get_hp() == 0, "desmaiado sobe de nível e continua desmaiado")


func _check_effects() -> void:
	print("--- Entrada e efeitos ---")
	_fresh()
	var battle := _open_battle(false)
	await process_frame
	_check(battle.call("get_intro") == null, "a batalha aberta sozinha não tem entrada")
	var fx: BattleFx = battle.call("get_fx")
	var seen: Array[StringName] = []
	fx.spawned.connect(func(kind: StringName) -> void: seen.append(kind))
	var manager: BattleManager = battle.call("get_manager")
	var side := BattleManager.SIDE_PLAYER
	battle.call("_play_fx", {"side": side, "action": BattleManager.ACTION_ATTACK, "move": &"tackle", "damage": 5,
		"effectiveness": 2.0, "target": manager.get_opponent()})
	await create_timer(0.4).timeout
	_check(seen.has(&"burst") and seen.has(&"number") and seen.has(&"ring"), "golpe forte: estouro, número e anel")
	var special: StringName = &""
	for move_id: StringName in MoveCatalog.MOVES:
		if MoveCatalog.is_damage(move_id) and MoveCatalog.is_special(move_id):
			special = move_id
	seen.clear()
	battle.call("_play_fx", {"side": side, "action": BattleManager.ACTION_ATTACK, "move": special, "damage": 5,
		"effectiveness": 1.0, "target": manager.get_opponent()})
	_check(seen.has(&"shot"), "golpe especial lança um projétil")
	await create_timer(1.6).timeout
	var enemy := battle.get_node("EnemyPanel/EnemyAnim") as AnimatedSprite2D
	_check(fx.is_idle() and fx.get_child_count() == 0 and enemy.offset == Vector2.ZERO and enemy.self_modulate.a == 1.0
		and (battle.get_node("Field") as Control).position == Vector2.ZERO, "tudo volta ao lugar depois do golpe")
	battle.queue_free()
	await process_frame

	for boss: Dictionary in [{}, {"title": "CHEFE"}]:
		battle = _open_battle(true, boss)
		var intro: BattleIntro = battle.call("get_intro")
		var panel := battle.get_node("EnemyPanel") as Control
		var home := panel.position
		_check(intro != null and panel.modulate.a == 0.0, "a entrada começa cobrindo a batalha")
		var turns: int = battle.call("get_manager").get_turn_count()
		await intro.revealed
		await process_frame
		await process_frame
		_check(panel.modulate.a == 1.0 and panel.position.x > home.x
			and battle.call("get_manager").get_turn_count() == turns, "a batalha aparece deslizando e ninguém age antes da hora")
		await intro.finished
		_check(battle.call("get_intro") == null and panel.position == home, "no fim tudo está no lugar")
		battle.queue_free()
		await process_frame
	battle = _open_battle(true)
	var skipped: BattleIntro = battle.call("get_intro")
	skipped.skip()
	_check(battle.call("get_intro") == null and (battle.get_node("PlayerPanel") as Control).modulate.a == 1.0, "a entrada pode ser pulada")
	battle.queue_free()
	await process_frame


func _check_world() -> void:
	print("--- Mundo parado ---")
	_fresh()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	var ui: Node = main.get_node("GameUI")
	ui.call("close_panels")
	var regions := main.get_node("Regions") as RegionManager
	var player := regions.get_player() as Node2D
	await _frames(3)
	_check(not paused and player.can_process(), "sem telas, o mundo anda")
	var ways := {
		"a mochila": func() -> void: ui.call("toggle_inventory"),
		"uma conversa": func() -> void: ui.call("get_dialog_box").call("open", "Teste", PackedStringArray(["Olá."])),
		"as vendas de ontem": func() -> void: ui.call("open_confirm", "Teste", "Teste", "Sim", "Não", false),
	}
	for what: String in ways:
		(ways[what] as Callable).call()
		await _frames(2)
		_check(paused and not player.can_process() and ui.can_process() and main.can_process(),
			"com %s, o mundo para e a interface continua" % what)
		var at := player.global_position
		var minute: int = main.call("get_day_clock").minute
		Input.action_press(&"move_right")
		await _frames(12)
		Input.action_release(&"move_right")
		_check(player.global_position == at and main.call("get_day_clock").minute == minute, "o jogador não anda e a hora não passa")
		ui.call("close_panels")
		ui.call("get_dialog_box").call("close")
		ui.call("get_confirm_panel").call("close")
		await _frames(2)
		_check(not paused and player.can_process(), "ao fechar, tudo volta")
	main.call("_on_wild_encounter_requested", MonsterCatalog.SYLVARN_ID)
	_check(main.call("has_active_battle") and main.get("_battle").call("get_intro") != null, "o encontro abre a batalha com a entrada")
	ui.call("toggle_inventory")
	await _frames(2)
	main.queue_free()
	await _frames(2)
	_check(not paused, "sair do jogo solta a pausa")


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame


func _check_encounter_rate() -> void:
	print("--- Encontros ---")
	var grass := GrassEncounter.new()
	_check(is_equal_approx(grass.encounter_chance, 0.26), "chance de 26% a cada passo no capim (era 18%)")
	print("    tempo medio andando no capim ate' um encontro: %.1f s (era %.1f s)" % [grass.check_interval / grass.encounter_chance,
		grass.check_interval / 0.18])
	grass.free()
