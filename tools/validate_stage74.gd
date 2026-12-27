extends SceneTree
## Etapa 74 (2026-12-27): missao "O Quinto Guardiao", do chamado do Anselmo a'
## despedida, com o mapa, o diario, a cripta, o chefe, a Lamparina e o jogo salvo.
##   godot --headless --path . --script res://tools/validate_stage74.gd
##   godot --path . --script res://tools/validate_stage74.gd -- <pasta das fotos>

const Step := FifthQuest.Step
const CEMETERY := RegionCatalog.CEMETERY_ID
const CRYPT := RegionCatalog.CRYPT_ID

var _failures := 0
var _main: Node
var _ui: Node
var _regions: RegionManager
var _player: Player
var _shots := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		_shots = OS.get_cmdline_user_args()[0]
	else:
		Engine.time_scale = 8.0
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	Achievements.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_data()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_ui = _main.get("_ui")
	_regions = _main.get_node("Regions")
	_player = _regions.get_player() as Player
	await _check_before()
	await _check_call()
	await _check_grave()
	await _check_lamps()
	await _check_offering()
	await _check_boss()
	await _check_farewell()
	await _check_lantern()
	_check_save()
	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)


func _check_data() -> void:
	print("--- Dados ---")
	var config := FifthQuestConfig.shared()
	var boss := FifthQuest.boss()
	_check(boss["id"] == MonsterCatalog.UMBRAX_ID and int(boss["level"]) == 40, "o chefe é o Umbrax, nível 40")
	var known := (boss["moves"] as Array).all(func(id: StringName) -> bool: return MoveCatalog.has_move(id) and MoveCatalog.MOVES[id]["element"] == MonsterData.Element.DARK)
	_check(known and (boss["moves"] as Array).size() == 4 and float(boss["enrage_at"]) == 0.5, "quatro golpes próprios de Dark e fúria na metade da vida")
	var learned := false
	for lumon: StringName in MoveCatalog.LUMON_LEARNSETS:
		for entry: Array in MoveCatalog.LUMON_LEARNSETS[lumon]:
			learned = learned or entry[1] in boss["moves"]
	_check(not learned, "nenhum Lumon aprende os golpes do chefe")
	var guards: Array = config.lamps.map(func(lamp: Dictionary) -> StringName: return lamp["lumon"])
	_check(guards == [MonsterCatalog.SPECTRION_ID, MonsterCatalog.MARIONYX_ID, MonsterCatalog.NOCTALIS_ID], "cada lampião tem o seu guarda")
	_check(config.needs.size() == 2 and config.needs[0]["kind"] == &"dish" and config.needs[1]["quality"] == &"gold", "a oferenda é um prato e uma colheita de ouro")
	for place: StringName in [CRYPT]:
		for song: StringName in Soundscape.songs(place, true):
			_check(MusicPlayer.TRACKS.has(song), "música da cripta: %s" % song)
	_check(ResourceLoader.exists("res://art/battle/crypt.png"), "a cripta tem cenário de batalha")
	# Equilibrio: uma equipe de tres no nivel do chefe ganha quase sempre; bem abaixo, sofre.
	var equal := _duels(boss, 40)
	var below := _duels(boss, 34)
	print("    vitórias: nível 40 = %d%% (%.1f turnos), nível 34 = %d%%" % [equal.x, equal.y, below.x])
	_check(equal.x >= 60 and equal.y >= 6.0, "no nível dele, dá para vencer, e não é rápido")
	_check(below.x < equal.x, "seis níveis abaixo é bem mais difícil")


## Lutas de equipes de tres contra o chefe: x = % de vitorias, y = turnos do
## jogador em media. O jogador usa sempre o golpe mais forte da hora, sem pocoes.
func _duels(boss: Dictionary, level: int) -> Vector2:
	var teams := [[&"varkhan", &"sylvarn", &"nerith"], [&"kaedron", &"draeven", &"aquarion"], [&"rokthar", &"thalassor", &"caldrak"],
		[&"marionyx", &"noctalis", &"spectrion"], [&"corvrax", &"zarveth", &"sylvanin"], [&"umbrax", &"varkoth", &"nyxune"]]
	var scene := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	scene.set("boss", boss)
	var wins := 0
	var turns := 0
	var fights := 0
	for team: Array in teams:
		for seed_value in 5:
			var party: Array[BattleMonster] = []
			for id: StringName in team:
				party.append(BattleMonster.from_monster_data(MonsterCatalog.get_monster(id), level))
			var foe := BattleMonster.from_monster_data(MonsterCatalog.get_monster(boss["id"]), int(boss["level"]))
			scene.call("_apply_boss", foe)
			var manager := BattleManager.new()
			manager.set_rng_seed(seed_value)
			manager.start(party[0], foe, party.slice(1))
			var left := 300
			while not manager.is_finished() and left > 0:
				left -= 1
				if manager.is_awaiting_switch():
					for index in manager.get_bench().size():
						if manager.can_switch_to(index):
							manager.player_switch(index)
							break
				elif manager.is_player_turn():
					var best: StringName = manager.get_player().moves[0]
					for move: StringName in manager.get_player().moves:
						if BattleManager.move_damage(manager.get_player(), foe, move) > BattleManager.move_damage(manager.get_player(), foe, best):
							best = move
					manager.player_use_move(best)
					turns += 1
				else:
					manager.enemy_take_turn()
			wins += int(manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY)
			fights += 1
	scene.free()
	return Vector2(roundf(100.0 * wins / fights), float(turns) / fights)


func _check_before() -> void:
	print("--- Antes da hora ---")
	_check(not FifthQuest.is_open() and FifthQuest.quest_text().is_empty(), "a missão espera O Coração do Vale terminar")
	await _go(CEMETERY, &"from_beach")
	_check(FifthQuestYard.grave_of(_region()) == null and FifthQuestYard.door_of(_region()) == null, "sem lápide nem porta antes disso")
	while not MainQuest.is_done():
		MainQuest.advance()
	GameState.set_thalassor_stage(ThalassorQuest.Stage.DONE)
	GameState.set_rod_given(true)
	_main.call("_refresh_quest")
	_check(_hud().contains("Anselmo"), "terminou: a placa diz que o Anselmo chamou")


func _check_call() -> void:
	print("--- O chamado ---")
	await _go(RegionCatalog.BEACH_ID, &"default")
	_check(WorldMap.objective()["at"] == WorldMap.ANSELMO_AT, "o mapa aponta o Anselmo")
	var fisher: Npc
	for node in get_nodes_in_group(Npc.GROUP):
		if (node as Npc).service == Npc.SERVICE_FISHER and _region().is_ancestor_of(node):
			fisher = node
	_main.call("_on_npc_talk_requested", fisher)
	await _read()
	_check(FifthQuest.step() == Step.GRAVE and _hud().contains("lápide"), "a conversa manda procurar a lápide")
	_main.call("_on_npc_talk_requested", fisher)
	await _read()
	_check(FifthQuest.step() == Step.GRAVE, "falar de novo não pula etapa")


func _check_grave() -> void:
	print("--- A lápide ---")
	await _go(CEMETERY, &"from_beach")
	var place := _region()
	var reach := _reachable(place)
	var spots := [FifthQuestYard.grave_of(place), FifthQuestYard.lamp_of(place, 0), FifthQuestYard.lamp_of(place, 1), FifthQuestYard.lamp_of(place, 2)]
	for spot: InteractSpot in spots:
		var cell := Vector2i(((spot.position + Vector2(0, 10)) / 16.0).floor())
		_check(reach.has(cell), "%s fica num lugar alcançável" % spot.name)
		var overlap := false
		for other in place.get_entities().get_children():
			overlap = overlap or (other is StaticBody2D and other != spot and other.name != "Bounds" and (other as Node2D).position.distance_to(spot.position) < 22.0)
		_check(not overlap, "%s não nasce em cima de outro objeto" % spot.name)
	_main.call("use_vigil_lamp", 0)
	_check(not _main.has_active_battle(), "os lampiões não respondem antes da lápide")
	await _stand(spots[0], 16)
	await _shot("quinto_lapide")
	await _press_e()
	_check(_ui.is_dialog_open(), "E lê a lápide")
	await _read()
	_check(FifthQuest.step() == Step.LAMPS and MainQuest.pages().back()["title"] == FifthQuest.PAGE_TITLE, "a página rasgada vai para o diário")
	_check((MainQuest.pages().back()["text"] as String).contains("rasgado"), "só com a primeira metade")
	_ui.open_diary_panel()
	await _shot("quinto_diario")
	_check(_ui.get_diary_panel().get_tab_count() == 8, "o diário tem sete páginas")
	_ui.close_panels()


func _check_lamps() -> void:
	print("--- Os lampiões ---")
	var place := _region()
	var fog := place.get_node("Fog") as CemeteryFog
	for index in FifthQuest.lamp_count():
		var lamp := FifthQuestYard.lamp_of(place, index)
		_check(WorldMap.objective()["at"] == lamp.position, "o mapa aponta o lampião %d" % (index + 1))
		GameState.heal_monster_full()
		await _stand(lamp, 14)
		if index == 0:
			await _shot("quinto_lampiao_apagado")
			_main.call("use_vigil_lamp", index)
			_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.FLED)
			_check(not FifthQuest.is_lit(0), "fugir não acende")
			await _wait(4)
		await _press_e()
		var data := FifthQuestConfig.shared().lamps[index]
		_check(_main.has_active_battle() and _main.get("_active_opponent_id") == data["lumon"] and int((_main.get("_battle") as Node).get("opponent_level")) == int(data["level"]),
			"%s, nível %d, guarda o lampião" % [data["lumon"], data["level"]])
		_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
		await _wait(4)
		_ui.close_panels()
		_check(FifthQuest.is_lit(index) and lamp.get_node_or_null("Glow") is PointLight2D and fog.lamps.size() == 12 + index, "a vitória acende a chama e abre a névoa")
		if index == 0:
			await _shot("quinto_lampiao_aceso")
	_check(FifthQuest.step() == Step.OFFER, "com os três acesos, a porta escuta")
	_check(fog.lamps.size() <= CemeteryFog.MAX_LAMPS and place.find_children("*", "PointLight2D", true, false).size() <= 15, "sobra uma luz do limite do motor para a Lamparina")
	# Uma batalha comum depois disso nao mexe em nada.
	_main.call("_on_wild_encounter_requested", MonsterCatalog.SPECTRION_ID)
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
	await _wait(4)
	_ui.close_panels()


func _check_offering() -> void:
	print("--- A oferenda ---")
	var bag: Inventory = _main.get("_inventory")
	bag.clear()
	_check(WorldMap.objective()["region"] == CEMETERY, "o mapa aponta a cripta")
	var sign_post := _region().get_node("Entities/Crypt_001") as NoticeSign
	var door := FifthQuestYard.door_of(_region())
	await _stand(door, 8)
	_check(door.can_interact() and not sign_post.can_interact(), "a porta responde no lugar da placa")
	await _press_e()
	var panel: Control = _ui.get_diary_panel()
	_check(panel.is_open() and panel.get_row(1) != null, "E abre a oferenda")
	bag.add_item(&"carrot", 1)
	_check(not panel.deliver(0)["performed"] and not panel.deliver(1)["performed"], "sem prato e sem colheita de ouro, nada feito")
	bag.add_item(&"baked_potato", 1)
	bag.add_item(&"carrot_gold", 1)
	_ui.open_diary_panel()
	_check(not panel.deliver(0)["performed"], "longe da porta (tecla J) não entrega")
	_main.call("use_crypt_door")
	await _shot("quinto_oferenda")
	_check(panel.deliver(0)["performed"] and FifthQuest.delivered(0) == 1 and FifthQuest.step() == Step.OFFER, "o prato vai primeiro")
	_check(panel.deliver(1)["finished"] and not panel.is_open(), "a colheita de ouro completa")
	_check(bag.get_count(&"baked_potato") == 0 and bag.get_count(&"carrot_gold") == 0 and bag.get_count(&"carrot") == 1, "só o que foi oferecido sai da mochila")
	await _wait(20)
	_check(FifthQuest.step() == Step.GUARDIAN and FifthQuestYard.is_crypt_open(), "a porta se abre")
	await _shot("quinto_porta_aberta")


func _check_boss() -> void:
	print("--- A cripta ---")
	await _stand(FifthQuestYard.door_of(_region()), 8)
	await _press_e()
	await _until(func() -> bool: return _regions.get_current_region_id() == CRYPT and not _main.get("_quest_busy"), 6.0)
	_check(_regions.get_current_region_id() == CRYPT, "a escada desce até a cripta")
	_check((_main.get_node("DayTint") as CanvasModulate).color.get_luminance() < 0.4 and _main.call("_battle_light") == null, "lá dentro é escuro, e a luta usa a luz do cenário")
	_check(WorldMap.locate(CRYPT, Vector2.ZERO).get("region", &"") == CEMETERY, "no mapa, o jogador aparece no cemitério")
	var coffin := FifthQuestYard.coffin_of(_region())
	var reach := _reachable(_region())
	_check(reach.has(Vector2i(((coffin.position + Vector2(0, 14)) / 16.0).floor())), "dá para chegar ao sarcófago")
	_check(reach.keys().all(func(c: Vector2i) -> bool: return c.x >= 2 and c.x <= 23 and c.y >= 4), "e as paredes seguram")
	await _shot("quinto_cripta")
	GameState.heal_monster_full()
	await _stand(coffin, 14)
	await _press_e()
	await create_timer(1.6).timeout
	await _shot("quinto_chefe_surge")
	await _until(func() -> bool: return _main.has_active_battle(), 8.0)
	var battle := _main.get("_battle") as Node
	_check(battle != null and battle.call("is_boss") and int(battle.get("opponent_level")) == 40 and battle.get("field_style") == &"crypt", "o Quinto Guardião luta na cripta, nível 40")
	if not _shots.is_empty():
		await create_timer(3.2).timeout
		await _shot("quinto_batalha")
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_DEFEAT)
	await _wait(6)
	_check(FifthQuest.step() == Step.GUARDIAN, "perder não avança")
	_main.call("use_sarcophagus", coffin)
	await _until(func() -> bool: return _main.has_active_battle(), 8.0)
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
	await _wait(6)
	_check(GameState.get_soul_inventory().has_soul(MonsterCatalog.UMBRAX_ID), "o rubi do Umbrax cai sempre")
	_ui.close_panels()
	_check(FifthQuest.step() == Step.FAREWELL and (coffin.get_node("Sprite") as Sprite2D).texture.resource_path.contains("open"), "a vitória abre o sarcófago")
	_main.call("use_sarcophagus", coffin)
	_check(not _main.has_active_battle(), "o chefe não volta")
	# Saida andando pela escada.
	_player.global_position = Vector2(208, 300)
	await _wait(3)
	Input.action_press(&"move_down")
	await _until(func() -> bool: return _regions.get_current_region_id() == CEMETERY, 6.0)
	Input.action_release(&"move_down")
	await _wait(4)
	_check(_regions.get_current_region_id() == CEMETERY and _player.global_position.distance_to(Vector2(512, 212)) < 40.0, "a escada devolve o jogador diante da cripta")


func _check_farewell() -> void:
	print("--- A despedida ---")
	var grave := FifthQuestYard.grave_of(_region())
	_check(WorldMap.objective()["at"] == grave.position, "o mapa aponta a lápide")
	await _stand(grave, 16)
	await _press_e()
	var lines := 0
	var left := 6000
	while (_main.is_cutscene_running() or _main.get("_quest_busy")) and left > 0:
		left -= 1
		await physics_frame
		if _ui.is_dialog_open():
			if _ui.get_dialog_box().is_line_complete():
				lines += 1
				if lines in [2, 7, 9, 11]:
					await _shot("quinto_despedida_%d" % lines)
			_ui.get_dialog_box().advance()
	_check(left > 0 and lines == 11, "a cena termina sozinha (%d falas)" % lines)
	await _wait(6)
	_check(FifthQuest.is_done() and _hud().is_empty() and WorldMap.objective().is_empty(), "a missão termina, sem placa e sem marcador")
	_check(Achievements.is_unlocked(&"fifth_guardian") and _player.is_control_enabled(), "conquista ganha e controle de volta")
	_check(_region().get_entities().get_children().all(func(n: Node) -> bool: return not n.name.begins_with("Cutscene_")), "a Aurora e o Umbrax se foram")
	var text: String = MainQuest.pages().back()["text"]
	_check(text.contains("saudade") and not text.contains("rasgado"), "a página do diário fica inteira")


func _check_lantern() -> void:
	print("--- A Lamparina ---")
	var clock: DayClock = _main.get("_clock")
	var lantern := func() -> bool:
		var light := _player.get_node_or_null("AuroraLantern") as PointLight2D
		return light != null and light.enabled
	var fog := _region().get_node("Fog") as CemeteryFog
	var paint := fog.material as ShaderMaterial
	clock.set("minute", 720)
	_main.call("_refresh_time_of_day")
	_check(lantern.call(), "no cemitério ela arde até ao meio-dia")
	_check(is_equal_approx(paint.get_shader_parameter(&"clear_radius"), FifthQuestConfig.shared().lantern_clear.x), "e afasta a névoa")
	_player.global_position = Vector2(512, 560)
	await _wait(4)
	await _shot("quinto_lamparina")
	await _go(RegionCatalog.FARM_ID, &"default")
	_main.call("_refresh_time_of_day")
	_check(not lantern.call(), "na fazenda, de dia, apagada")
	clock.set("minute", 1320)
	_main.call("_refresh_time_of_day")
	_check(lantern.call(), "e de noite, acesa")
	await _shot("quinto_lamparina_fazenda")
	await _go(RegionCatalog.CABIN_ID, &"default")
	_main.call("_refresh_time_of_day")
	_check(not lantern.call(), "dentro de casa, apagada")
	_ui.open_diary_panel()
	await _shot("quinto_diario_fim")
	_ui.get_diary_panel().select(7)
	await _shot("quinto_pagina")
	_ui.close_panels()


func _check_save() -> void:
	print("--- Jogo salvo ---")
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	_check(not FifthQuest.is_open() and FifthQuest.step() == Step.CALL, "jogo novo começa do zero")
	GameState.load_save(data)
	_check(FifthQuest.is_done() and FifthQuest.has_lantern(), "o salvo volta com a Lamparina")
	data["coracao"]["fifth"] = {"step": 2.0, "lamps": [1.0]}
	GameState.load_save(data)
	_check(FifthQuest.step() == Step.LAMPS and FifthQuest.is_lit(1) and not FifthQuest.is_lit(0) and FifthQuest.next_lamp() == 0, "no meio dos lampiões também")
	data["coracao"].erase("fifth")
	GameState.load_save(data)
	_check(FifthQuest.at_step(Step.CALL), "e quem já tinha terminado a história recebe o chamado")


# ------------------------------------------------------------------- ajuda

func _region() -> RegionBase:
	return _regions.get_current_instance() as RegionBase


func _hud() -> String:
	return (_ui.get("_hud") as Node).call("get_quest_text")


func _go(region: StringName, spawn: StringName) -> void:
	_regions.change_region(region, spawn)
	await _wait(5)
	var grass := _region().get_node_or_null("GrassEncounters")
	if grass != null:
		grass.set("encounter_chance", 0.0)


func _stand(spot: Node2D, below: float) -> void:
	_player.global_position = spot.global_position + Vector2(0, below)
	await _wait(6)


## Casas livres ligadas a' do jogador.
func _reachable(place: RegionBase) -> Dictionary:
	var space := place.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 6)
	query.shape = shape
	query.collision_mask = 1
	query.exclude = [_player.get_rid()]
	var size := Vector2i(place.get_map_rect().size / 16.0)
	var start := Vector2i((_player.global_position / 16.0).floor())
	var seen := {start: true}
	var open: Array[Vector2i] = [start]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if seen.has(next) or not Rect2i(Vector2i.ZERO, size).has_point(next):
				continue
			query.transform = Transform2D(0.0, Vector2(next) * 16.0 + Vector2(8, 8))
			if space.intersect_shape(query, 1).is_empty():
				seen[next] = true
				open.append(next)
	return seen


func _read() -> void:
	var left := 900
	while _ui.is_dialog_open() and left > 0:
		left -= 1
		_ui.get_dialog_box().advance()
		await physics_frame
	await _wait(3)


func _press_e() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _wait(3)


func _until(done: Callable, seconds: float) -> void:
	var start := Time.get_ticks_msec()
	while not done.call() and Time.get_ticks_msec() - start < seconds * 1000.0:
		await physics_frame


func _shot(title: String) -> void:
	if _shots.is_empty():
		return
	await create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_shots.path_join(title + ".png"))


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", what])
	if not ok:
		_failures += 1
