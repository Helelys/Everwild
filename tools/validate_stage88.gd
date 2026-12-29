extends "res://tools/validate_stage78.gd"
## Etapa 88 (2026-12-28): desafio da semana dos jovens da vila (convite, tres
## Lumons fixos, coracao na vitoria, nada na derrota) e textos dos golpes no botao.
##   godot --headless --path . --script res://tools/validate_stage88.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BATTLE := "res://scenes/combat/battle_scene.tscn"
const OUT := "res://production/qa/evidence/desafio_%s.png"
const DAY := 9
const FULL_TEAM: Array[StringName] = [&"nerith", &"sylvarn", &"rokthar", &"ravok", &"corvrax"]

var _finished := 0


func _who() -> Array[StringName]:
	return []


func _check_more() -> void:
	_check_data_and_levels()
	_check_rules()
	await _check_move_texts()
	await _check_manager()
	await _check_challenge(&"sandy", 1000, "win")
	await _check_challenge(&"martim", 600, "lose")
	await _check_challenge(&"alana", 600, "quit")
	await _check_refused(&"davi")
	_check(_finished == 3, "os três desafios foram jogados até o fim")


func _team() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(&"varkhan")
	GameState.get_lead().level = 10
	for index in FULL_TEAM.size():
		GameState.add_lumon(LumonInstance.create(FULL_TEAM[index], 10 if index < 2 else 15))
	GameState.heal_monster_full()


func _check_data_and_levels() -> void:
	print("--- Equipes ---")
	_team()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var teams := {}
	for id in Friendship.ids():
		var data := YouthYard.data_of(id)
		_check(data.challenge_team.size() == 3 and data.challenge_team.all(func(m: StringName) -> bool: return MonsterCatalog.has_monster(m)),
			"%s: três Lumons %s" % [data.npc_name, data.challenge_team])
		_check_lines(data.npc_name, [data.challenge_ask, data.challenge_won, data.challenge_lost])
		teams[str(data.challenge_team)] = true
		var levels := {}
		var same := true
		for i in 40:
			var team := FriendChallenge.roll_team(id, GameState.get_team(), rng)
			same = same and team.map(func(m: Dictionary) -> StringName: return m["id"]) == Array(data.challenge_team)
			for member in team:
				levels[member["level"]] = true
		var seen := levels.keys()
		seen.sort()
		_check(same and seen == [10, 15], "%s: sempre os mesmos, nos níveis da equipe do jogador %s" % [data.npc_name, seen])
	_check(teams.size() == 8, "cada um com a sua equipe")


func _check_rules() -> void:
	print("--- Regras ---")
	var id := &"emily"
	_check(FriendChallenge.is_available(id, 1) and not FriendChallenge.is_available(&"valentim", 1), "os oito desafiam; o Valentim, não")
	FriendChallenge.begin(id, 1)
	_check(not FriendChallenge.is_available(id, 7) and FriendChallenge.is_available(id, 8) and FriendChallenge.is_available(&"ravi", 1),
		"um por semana com cada um")
	_check(FriendChallenge.finish(id, false).is_empty() and Friendship.points(id) == 0 and not FriendChallenge.won_this_week(id, 1), "perder não muda nada")
	Friendship.add_points(id, 30)
	var heart := FriendChallenge.finish(id, true)
	_check(heart == {"gained": 100, "kept": 0} and Friendship.points(id) == 130 and Friendship.level(id) == 1, "vencer dá um coração inteiro")
	heart = FriendChallenge.finish(id, true)
	_check(heart == {"gained": 70, "kept": 30} and Friendship.is_waiting(id), "o que passa da próxima cena fica guardado %s" % heart)
	heart = FriendChallenge.finish(id, true)
	_check(Friendship.kept_points(id) == 130, "e acumula")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState._friends_to_save()))
	_check(int(saved["emily"]["guardado"]) == 130 and int(saved["emily"]["desafio"]) == 0, "vai para o jogo salvo")
	Friendship.live_scene(id, 3)
	_check(Friendship.points(id) == 330 and Friendship.kept_points(id) == 0, "a cena vivida entrega os corações guardados")
	GameState.friend_record(id)["cenas"] = _config.scene_levels.size()
	Friendship.add_points(id, 5000)
	_check(FriendChallenge.finish(id, true) == {"gained": 0, "kept": 0} and Friendship.points(id) == 1000, "no máximo, não passa de 10")


## Todos os golpes cabem no botao da batalha, nas duas linhas.
func _check_move_texts() -> void:
	print("--- Textos dos golpes ---")
	_team()
	var battle := (load(BATTLE) as PackedScene).instantiate()
	battle.set("action_delay", 0.0)
	root.add_child(battle)
	await _wait(3)
	var button := battle.find_child("MoveButton0", true, false) as Button
	var font := button.get_theme_font("font")
	var font_size := button.get_theme_font_size("font_size")
	var room := button.size.x - button.get_theme_stylebox("normal").get_minimum_size().x
	var wide: Array[String] = []
	for move_id: StringName in MoveCatalog.MOVES:
		for text: String in [MoveCatalog.move_name(move_id), MoveCatalog.move_summary(move_id, true)]:
			if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
				wide.append(text)
	_check(wide.is_empty() and room > 0.0, "%d golpes cabem em %d px %s" % [MoveCatalog.MOVES.size(), int(room), wide])
	_check(MoveCatalog.move_summary(&"stone_skin", true) == "Pedra  Defesa + (5t)", "a defesa de 5 turnos encurtou no botão")
	battle.queue_free()
	await _wait(2)


func _check_manager() -> void:
	print("--- Três contra a equipe ---")
	var manager := BattleManager.new()
	manager.set_rng_seed(3)
	var rivals: Array[BattleMonster] = []
	for id: StringName in [&"caldrak", &"noctalis", &"marinix"]:
		rivals.append(BattleMonster.from_monster_data(MonsterCatalog.get_monster(id), 5))
	var mine := BattleMonster.from_monster_data(MonsterCatalog.get_monster(&"varkhan"), 50)
	mine.hp = 99999
	manager.start(mine, rivals[0], [], rivals.slice(1), "Sandy")
	var sent := 0
	for i in 60:
		if manager.is_finished():
			break
		if manager.is_opponent_switching():
			_check(not manager.is_player_turn() and not manager.is_enemy_turn(), "ninguém age enquanto o próximo não entra")
			var result := manager.send_next_opponent()
			sent += 1
			_check(result["performed"] and manager.get_opponent() == rivals[sent] and manager.is_enemy_turn(), "entra o %dº e a vez é dele" % (sent + 1))
		elif manager.is_player_turn():
			manager.player_attack()
		else:
			manager.enemy_take_turn()
	_check(sent == 2 and manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY and rivals.all(func(r: BattleMonster) -> bool: return r.is_defeated()),
		"só vence depois de derrubar os três")
	_check(not manager.send_next_opponent()["performed"], "não há um quarto")
	await _wait(1)


## Do convite na conversa ate' a volta. `how`: "win", "lose" ou "quit".
func _check_challenge(id: StringName, minute: int, how: String) -> void:
	var data := YouthYard.data_of(id)
	print("--- Desafio: %s (%s) ---" % [data.npc_name, how])
	_team()
	var where := NpcSchedule.region_of(id, NpcSchedule.entry_at(id, minute)["spot"])
	var npc := await _meet(id, {"region": where, "from": minute - LEAVE_MARGIN}, DAY)
	_player().global_position = npc.global_position + Vector2(-22, 6)
	# Primeira conversa: so' se conhecem.
	await _talk(npc)
	_check(not _box.is_choosing(), "na primeira conversa ainda não há convite")
	await _close_box()
	var points := Friendship.points(id)
	await _talk(npc)
	_check(_box.is_choosing() and _box.get_choices()[-1] == FriendTalk.CHALLENGE and points == _config.talk, "na segunda, a pessoa desafia")
	await _photo("convite")
	_box.choose(0)
	await _wait(3)
	_check(not _main.call("has_active_battle") and FriendChallenge.is_available(id, DAY) and _player().is_control_enabled(), "recusar não gasta o desafio")
	GameState.get_lead().set_hp(GameState.get_lead().get_hp() - 3)
	var hp := GameState.get_team().map(func(m: LumonInstance) -> int: return m.get_hp())
	var souls: int = GameState.get_soul_inventory().count()
	await _talk(npc)
	_box.choose(_box.get_choices().size() - 1)
	await _wait(4)
	var battle: Control = _main.call("get_active_battle")
	_check(battle != null and battle.is_challenge() and not FriendChallenge.is_available(id, DAY), "a batalha abre e gasta a semana")
	if battle == null:
		return
	var manager: BattleManager = battle.get_manager()
	_check(battle._rivals.map(func(r: BattleMonster) -> StringName: return r.monster_id) == Array(data.challenge_team)
		and battle._rivals.all(func(r: BattleMonster) -> bool: return r.level in [10, 15]), "os três da pessoa, nos níveis 10 ou 15")
	# O mundo espera: quem estava andando fica parado ate' a luta acabar.
	var walker := npc.global_position
	npc.end_talk()
	npc.walk(PackedVector2Array([walker + Vector2(60, 0)]), Callable())
	await _wait_physics(20)
	_check(paused and npc.global_position == walker, "os moradores ficam parados durante a batalha")
	npc.stop()
	battle.set_action_delay(0.02)
	if how == "win":
		await _wait_seconds(1.6)
		await _photo("faixa")
	battle.get_intro().skip()
	await _wait(2)
	await _until(func() -> bool: return manager.is_player_turn() and not battle.is_resolving())
	if how == "win":
		await _wait_seconds(1.0)
		await _photo("batalha")
		await _photo_moves(battle)
	_check((battle.find_child("FleeButton", true, false) as Button).text == "Desistir", "Fugir vira Desistir")
	if how == "quit":
		battle.flee()
	else:
		await _fight(battle, how == "win")
	await _until(func() -> bool: return manager.is_finished() and not battle.is_resolving())
	var outcomes := {"win": BattleManager.Outcome.PLAYER_VICTORY, "lose": BattleManager.Outcome.PLAYER_DEFEAT, "quit": BattleManager.Outcome.FLED}
	_check(manager.get_outcome() == outcomes[how], "a luta termina como esperado")
	if how == "win":
		await _photo("vitoria")
	battle.call("_on_return_pressed")
	await _wait(3)
	var said: PackedStringArray = PlayerProfile.fmt_lines(data.challenge_won if how == "win" else data.challenge_lost)
	_check(_box.is_open() and _box.get("_lines") == said and not _main.call("has_active_battle"), "a pessoa comenta o resultado")
	await _close_box()
	_check(not paused, "o mundo volta a andar depois da batalha")
	_check(_player().is_control_enabled() and _regions.get_current_region_id() == where, "o controle volta no mesmo lugar, sem hospital")
	_check(Friendship.points(id) == points + (100 if how == "win" else 0), "%s" % ("+1 coração" if how == "win" else "a amizade não muda"))
	_check(GameState.get_soul_inventory().count() == souls, "sem rubi de alma")
	var after := GameState.get_team().map(func(m: LumonInstance) -> int: return m.get_hp())
	_check(after == hp if how != "win" else GameState.get_team().all(func(m: LumonInstance) -> bool: return not m.is_fainted()), "ninguém sai machucado")
	await _talk(npc)
	_check(not _box.get_choices().has(FriendTalk.CHALLENGE), "nesta semana, não tem outro")
	await _close_box()
	if how == "win":
		_check(load("res://scripts/ui/friends_panel.gd").challenge_state(id, DAY) == "vencido", "o painel diz vencido")
		if _wants_photo():
			await _photo_panel(id)
	_finished += 1


func _check_refused(id: StringName) -> void:
	print("--- Equipe sem forças ---")
	_team()
	for member in GameState.get_team():
		member.set_hp(0)
	_main.call("_on_challenge_accepted", id)
	await _wait(2)
	_check(not _main.call("has_active_battle") and FriendChallenge.is_available(id, DAY), "sem ninguém de pé, a luta não começa nem gasta a semana")


## Joga a luta ate' o fim, com vida de sobra de um dos lados.
func _fight(battle: Control, win: bool) -> void:
	var manager: BattleManager = battle.get_manager()
	var limit := Time.get_ticks_msec() + 30000
	var shot := false
	while not manager.is_finished() and Time.get_ticks_msec() < limit:
		if not battle.is_resolving():
			if manager.is_awaiting_switch():
				for index in manager.get_bench().size():
					if manager.can_switch_to(index):
						battle.switch_to(index)
						break
			elif manager.is_player_turn():
				if win:
					manager.get_player().hp = 9999
					manager.get_opponent().hp = 1
				else:
					manager.get_player().hp = 1
					manager.get_opponent().hp = 9999
				if win and not shot and manager.get_opponent() == battle._rivals[1]:
					shot = true
					await _wait_seconds(0.8)
					manager.get_player().hp = manager.get_player().max_hp
					manager.get_opponent().hp = manager.get_opponent().max_hp
					battle._refresh_ui()
					await _photo("segundo")
					manager.get_player().hp = 9999
					manager.get_opponent().hp = 1
				battle._request_player_action(BattleManager.ACTION_ATTACK)
		await process_frame


func _talk(npc: Npc) -> void:
	npc.talk()
	for i in 40:
		if _box.is_choosing() or not _box.is_open() or _at_last_line():
			break
		_box.advance()
	await process_frame


func _at_last_line() -> bool:
	return _box.get_choices().is_empty() and int(_box.get("_index")) >= (_box.get("_lines") as PackedStringArray).size() - 1


func _close_box() -> void:
	for i in 40:
		if not _box.is_open():
			break
		if _box.is_choosing():
			_box.choose(0)
		else:
			_box.advance()
	await _wait(4)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _wait_seconds(time: float) -> void:
	if _wants_photo():
		await create_timer(time).timeout


func _wants_photo() -> bool:
	return "foto" in OS.get_cmdline_user_args()


## Os golpes de texto mais comprido, abertos na batalha.
func _photo_moves(battle: Control) -> void:
	if not _wants_photo():
		return
	var player: BattleMonster = battle.get_manager().get_player()
	var known := player.moves
	var longest: Array[StringName] = [&"stone_skin", &"ember_storm", &"midnight_dive", &"ethereal"]
	player.moves = longest
	battle.open_moves()
	await _photo("golpes")
	battle.close_moves()
	player.moves = known


func _photo_panel(id: StringName) -> void:
	var panel: Control = (load("res://scripts/ui/friends_panel.gd") as GDScript).new()
	(_main.get("_ui") as Node).add_child(panel)
	panel.call("open", DAY)
	panel.call("select", id)
	await _photo("painel")
	panel.queue_free()


func _photo(label: String) -> void:
	if not _wants_photo():
		return
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT % label))
