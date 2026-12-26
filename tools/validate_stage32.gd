extends SceneTree
## Validacao da missao do Thalassor (2026-12-22): cabana e pier do pescador
## na praia, a Gruta das Mares, as etapas da missao (conversa -> ficar forte ->
## barco), a viagem de barco ate' a gruta, o pedestal chamando o chefe, a
## batalha de chefe (nivel 20, vida e golpes proprios, sem fuga, furia), o
## rubi garantido e o Thalassor fora de todos os encontros.
## Uso: godot --headless --path . --script res://tools/validate_stage32.gd

const Beach := preload("res://tools/generate_beach.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_catalog()
	_check_scenes()
	_check_rules()
	await _check_in_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	var nowhere := true
	for region: RegionData in RegionCatalog.build_all():
		var config := region.encounters
		if config == null:
			continue
		for entry: Dictionary in config.daytime_entries + config.nighttime_entries:
			if entry.monster_id == MonsterCatalog.THALASSOR_ID:
				nowhere = false
				print("  Thalassor em encontros de: %s" % region.id)
	_check(nowhere, "o Thalassor não aparece em nenhum encontro (capim, poças ou caverna)")
	var grotto: RegionData = null
	for region: RegionData in RegionCatalog.build_all():
		if region.id == RegionCatalog.TIDAL_GROTTO_ID:
			grotto = region
	_check(grotto != null and ResourceLoader.exists(grotto.scene_path), "Gruta das Marés no catálogo, com cena")
	_check(MusicPlayer.TRACKS.has(&"boss") and load(String(MusicPlayer.TRACKS[&"boss"]["path"])) is AudioStream,
		"música épica do chefe cadastrada")
	var strong := true
	for move_id: StringName in ThalassorQuest.BOSS["moves"]:
		var move: Dictionary = MoveCatalog.get_move(move_id)
		strong = strong and not move.is_empty()
		if int(move.get("power", 0)) > 0:
			strong = strong and int(move["power"]) >= 200
	_check(strong, "golpes do chefe existem e os de dano tem poder >= 200")


func _check_scenes() -> void:
	var beach := (load(RegionCatalog.BEACH_SCENE_PATH) as PackedScene).instantiate()
	var fisher := beach.get_node_or_null("Entities/Npc_Anselmo") as Npc
	_check(fisher != null and fisher.service == Npc.SERVICE_FISHER and fisher.frames != null,
		"pescador Anselmo na praia, com animações próprias")
	_check(beach.get_node_or_null("Entities/FisherShack") != null and beach.get_node_or_null("Pier") != null,
		"cabana velha e pier na praia")
	var boat := beach.get_node_or_null("Entities/Boat") as InteractSpot
	_check(boat != null and boat.kind == InteractSpot.KIND_BOAT and boat.target_region == RegionCatalog.TIDAL_GROTTO_ID,
		"barco do pescador leva para a gruta")
	_check(beach.get_node_or_null("Spawns/from_boat") != null, "praia tem chegada de quem volta de barco")
	beach.free()
	var grotto := (load(RegionCatalog.TIDAL_GROTTO_SCENE_PATH) as PackedScene).instantiate()
	var altar := grotto.get_node_or_null("Entities/Pedestal") as InteractSpot
	_check(altar != null and altar.kind == InteractSpot.KIND_ALTAR, "pedestal na gruta")
	var back := grotto.get_node_or_null("Entities/Boat") as InteractSpot
	_check(back != null and back.target_region == RegionCatalog.BEACH_ID and back.target_spawn == &"from_boat",
		"barco da gruta volta para o pier")
	_check(grotto.get_node_or_null("ThalassorSpot") != null and grotto.get_node_or_null("Spawns/from_boat") != null,
		"gruta com o ponto do Thalassor e a chegada do barco")
	grotto.free()


func _check_rules() -> void:
	var S := ThalassorQuest.Stage
	_check(int(ThalassorQuest.after_talk(S.NONE, 1, 0)["stage"]) == S.STORY, "1a conversa: a história")
	_check(int(ThalassorQuest.after_talk(S.STORY, 1, 0)["stage"]) == S.YOUR_AGE, "2a conversa: a idade dele")
	var annoyed := ThalassorQuest.after_talk(S.YOUR_AGE, 3, 0)
	_check(int(annoyed["stage"]) == S.ANNOYED and int(annoyed["day"]) == 3, "3a conversa: 'me deixe em paz', marca o dia")
	_check(int(ThalassorQuest.after_talk(S.ANNOYED, 3, 3)["stage"]) == S.ANNOYED, "no mesmo dia continua irritado")
	var silent := ThalassorQuest.after_talk(S.ANNOYED, 4, 3)
	_check(int(silent["stage"]) == S.SILENT and int(silent["day"]) == 4, "no dia seguinte: silêncio, marca o dia")
	_check("\n".join(ThalassorQuest.lines_for(S.ANNOYED, 4, 3)) == "...", "no dia seguinte ele só responde '...'")
	_check(not ThalassorQuest.letter_due(S.SILENT, 6, 4) and ThalassorQuest.letter_due(S.SILENT, 7, 4),
		"a carta chega 3 dias depois do silêncio")
	_check(not ThalassorQuest.can_sail(S.LETTER) and ThalassorQuest.can_sail(S.BOAT), "barco só depois do conserto")
	_check(ThalassorQuest.can_summon(S.BOAT) and not ThalassorQuest.can_summon(S.DONE), "pedestal só com a missão em aberto")
	var story := "\n".join(ThalassorQuest.lines_for(S.NONE, 1, 0))
	_check(story.contains("Thalassor") and story.contains("Quase morri"), "história do Thalassor e de quando ele quase morreu")
	_check("\n".join(ThalassorQuest.lines_for(S.STORY, 1, 0)).contains("sua idade"), "ele tinha a sua idade")
	_check("\n".join(ThalassorQuest.lines_for(S.YOUR_AGE, 1, 0)).contains("amolar"), "'você não cansa de me amolar?'")


func _talk(main: Node, fisher: Npc, box: Node) -> String:
	main.call("_on_npc_talk_requested", fisher)
	var text := ""
	if box.call("is_open"):
		text = String(box.call("get_current_line"))
		box.call("close")
	await _physics(2)
	return text


func _check_in_game() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	PlayerProfile.reset()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var ui := main.get("_ui") as Node
	var box := ui.call("get_dialog_box") as Node
	var clock := main.call("get_day_clock") as DayClock
	var S := ThalassorQuest.Stage
	regions.change_region(RegionCatalog.BEACH_ID, &"from_boat")
	await _physics(6)
	var beach := regions.get_current_instance()
	var fisher := beach.find_child("Npc_Anselmo", true, false) as Npc
	var boat := beach.find_child("Boat", true, false) as InteractSpot
	var player := regions.get_player() as Player

	# O bug: perto do Anselmo e do barco, o E tem que ir para a conversa.
	player.global_position = fisher.global_position + Vector2(0, -22)
	player.get_animator().set_facing(Vector2.DOWN)
	await _physics(4)
	_check(not boat.can_interact(), "antes do conserto o barco não tem 'É nem responde")
	var press := InputEventKey.new()
	press.keycode = KEY_E
	press.physical_keycode = KEY_E
	press.pressed = true
	Input.parse_input_event(press)
	for i in 4:
		await process_frame
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.physical_keycode = KEY_E
	Input.parse_input_event(release)
	for i in 2:
		await process_frame
	_check(box.call("is_open") and String(box.call("get_speaker")) == ThalassorQuest.FISHER_NAME,
		"perto do pescador e do barco, o E abre a conversa com o Anselmo")
	box.call("close")
	await _physics(2)
	_check(GameState.get_thalassor_stage() == S.STORY, "1a conversa conta a história e começa a missão")
	# Antes do capitulo do mar, a placa segue a missao principal e o diario lembra
	# o Anselmo.
	ui.call("open_diary_panel")
	var diary: Control = ui.call("get_diary_panel")
	var reminder := diary.find_child("FisherLabel", true, false) as Label
	_check(reminder != null and reminder.text.contains("Anselmo"), "a missão aparece no diário")
	ui.call("close_panels")
	await _physics(2)
	boat.use()
	await _physics(2)
	_check(not ui.call("is_confirm_open") and not main.call("is_cutscene_running"), "clicar no barco antes da hora não faz nada")

	var second := await _talk(main, fisher, box)
	_check(GameState.get_thalassor_stage() == S.YOUR_AGE and second == ThalassorQuest.LINES_YOUR_AGE[0], "2a conversa")
	await _talk(main, fisher, box)
	_check(GameState.get_thalassor_stage() == S.ANNOYED and GameState.get_thalassor_day() == clock.day, "3a conversa: 'me deixe em paz'")
	var same_day := await _talk(main, fisher, box)
	_check(same_day == ThalassorQuest.LINES_STILL_ANNOYED[0] and GameState.get_thalassor_stage() == S.ANNOYED,
		"no mesmo dia ele continua irritado")

	# Dia seguinte: so' reticencias.
	await main.call("sleep")
	regions.change_region(RegionCatalog.BEACH_ID, &"from_boat")
	await _physics(6)
	var silent := await _talk(main, fisher, box)
	_check(silent == "..." and GameState.get_thalassor_stage() == S.SILENT, "no dia seguinte: tratamento de silêncio (...)")
	var silent_day := clock.day

	# 3 dias depois chega a carta.
	await main.call("sleep")
	await main.call("sleep")
	_check(GameState.get_thalassor_stage() == S.SILENT and not box.call("is_open"), "2 dias depois ainda não chegou carta")
	await main.call("sleep")
	_check(clock.day == silent_day + 3 and GameState.get_thalassor_stage() == S.LETTER, "no 3o dia chega a carta")
	_check(box.call("is_open") and String(box.call("get_speaker")) == ThalassorQuest.LETTER_TITLE
		and "\n".join(ThalassorQuest.LETTER_LINES).contains("Venha me ver na praia"), "a carta: 'Venha me ver na praia'")
	box.call("close")
	await _physics(2)

	# Na praia: cutscene do conserto do barco.
	regions.change_region(RegionCatalog.BEACH_ID, &"from_town")
	await _physics(4)
	_check(main.call("is_cutscene_running"), "chegar na praia começa a cutscene do Anselmo consertando o barco")
	var heard := ""
	var frames := 0
	while main.call("is_cutscene_running") and frames < 3000:
		if box.call("is_open"):
			heard += String(box.call("get_current_line")) + "\n"
			box.call("advance")
			box.call("advance")
		await physics_frame
		frames += 1
	_check(heard.contains("toc") and heard.contains("Gruta das Marés") and heard.contains("implacável"),
		"na cutscene ele conta da caverna em alto-mar e de como o Thalassor é implacável")
	_check(GameState.get_thalassor_stage() == S.BOAT and boat.can_interact() == (boat.global_position.distance_to(regions.get_player().global_position) <= boat.interact_range),
		"depois do conserto o barco fica livre")
	_check(fisher.is_visible_in_tree() and beach.find_child("FishingRod", true, false).visible, "o Anselmo volta a pescar")

	# Barco: alerta de missao antes da viagem.
	boat.use()
	await _physics(2)
	var confirm := ui.call("get_confirm_panel") as Node
	_check(ui.call("is_confirm_open") and String(confirm.call("get_title")) == ThalassorQuest.CONFIRM_TITLE,
		"usar o barco abre o alerta de missão perguntando se quer MESMO ir")
	confirm.call("answer", false)
	await _physics(4)
	_check(regions.get_current_region_id() == RegionCatalog.BEACH_ID and not main.call("is_cutscene_running")
		and not ui.call("is_confirm_open"), "'Não' deixa tudo como está (o 'Sim' é testado na etapa 49)")
	player = regions.get_player() as Player
	_check(player.is_control_enabled(), "o jogador volta ao controle")

	# A viagem, a gruta e o chefe.
	player.global_position = Beach.FROM_BOAT_SPAWN
	await _physics(2)
	main.call("sail_to_grotto", boat)
	await _physics(2)
	_check(main.call("is_cutscene_running"), "viagem de barco (pronta para a próxima etapa)")
	frames = 0
	while main.call("is_cutscene_running") and frames < 3000:
		if box.call("is_open"):
			box.call("advance")
			box.call("advance")
		await physics_frame
		frames += 1
	_check(regions.get_current_region_id() == RegionCatalog.TIDAL_GROTTO_ID, "a cutscene termina na Gruta das Marés")
	player = regions.get_player() as Player
	_check(player.visible and player.get_node_or_null("BoatRide") == null, "jogador desce do barco e volta ao controle")

	# Pedestal: musica do chefe e batalha.
	var altar := regions.get_current_instance().find_child("Pedestal", true, false) as InteractSpot
	altar.use()
	await _physics(3)
	_check(root.get_node("Music").get("_current") == &"boss", "pedestal deixa a música épica")
	await create_timer(3.0).timeout
	var battle := main.get("_battle") as Node
	_check(battle != null and bool(battle.call("is_boss")), "o Thalassor sobe do lago e a batalha de chefe começa")
	if battle != null:
		var manager := battle.call("get_manager") as BattleManager
		var boss := manager.get_opponent()
		var normal := BattleMonster.from_monster_data(MonsterCatalog.get_monster(MonsterCatalog.THALASSOR_ID), 12)
		_check(boss.level == 12 and boss.max_hp >= normal.max_hp * 2, "chefe no nível 12, com muito mais vida (%d x %d)" % [boss.max_hp, normal.max_hp])
		_check(boss.moves == Array(ThalassorQuest.BOSS["moves"], TYPE_STRING_NAME, &"", null), "chefe usa os golpes próprios")
		var flee := battle.get_node("ActionPanel/FleeButton") as Button
		_check(flee.disabled, "não dá para fugir do chefe")
		_check(battle.get_node("EnemyPanel/EnemyName").text.contains("CHEFE"), "nome do inimigo marcado CHEFE")
		_check(root.get_node("Music").get("_current") == &"boss", "a música épica continua na batalha")
		boss.hp = int(boss.max_hp * 0.4)
		var messages: Array[String] = []
		manager.call("_check_enrage", boss, messages)
		_check(boss.enraged and boss.attack_stage >= 1 and not messages.is_empty(), "abaixo da metade da vida o chefe se enfurece")

		# Derrota: a missao continua e o pedestal pode ser usado de novo.
		battle.emit_signal("return_requested", BattleManager.Outcome.PLAYER_DEFEAT)
		await _physics(3)
		_check(GameState.get_thalassor_stage() == ThalassorQuest.Stage.BOAT, "perder do chefe deixa tentar de novo")
		GameState.heal_monster_full()
		altar.use()
		await create_timer(3.0).timeout
		battle = main.get("_battle") as Node
		_check(battle != null and bool(battle.call("is_boss")), "o pedestal chama o chefe de novo")

	# Vitoria: rubi garantido e missao cumprida.
	if battle != null:
		battle.emit_signal("return_requested", BattleManager.Outcome.PLAYER_VICTORY)
		await _physics(3)
	_check(GameState.get_soul_inventory().has_soul(MonsterCatalog.THALASSOR_ID), "vencer o chefe sempre dá o rubi do Thalassor")
	_check(GameState.get_thalassor_stage() == ThalassorQuest.Stage.DONE, "missão cumprida depois da vitória")
	altar.use()
	await _physics(3)
	_check(main.get("_battle") == null, "depois de vencido, o pedestal fica em silêncio")

	# Barco da gruta volta para o pier.
	player = regions.get_player() as Player
	var back := regions.get_current_instance().find_child("Boat", true, false) as InteractSpot
	player.global_position = back.global_position + Vector2(0, -40)
	await _physics(2)
	back.use()
	await create_timer(1.5).timeout
	_check(regions.get_current_region_id() == RegionCatalog.BEACH_ID, "o barco da gruta leva de volta à praia")
	GameState.reset_progress()
	main.queue_free()
	await _physics(2)


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
