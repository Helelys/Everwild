extends SceneTree
## Validacao da missao principal "O Coracao do Vale" (2026-12-23): do prologo ao
## final, com oferendas, paginas, Guardioes, recompensas, rubis e jogo salvo.
## Uso: godot --headless --path . --script res://tools/validate_stage49.gd
## Com janela e uma pasta depois de "--": salva as capturas.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const Step := MainQuest.Step

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _inventory: Inventory
var _ui: Node
var _player: Player
var _windowed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_windowed = DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	_check_data()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	Engine.time_scale = 4.0
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_clock.set_time(3, 600)
	_inventory = _main.get("_inventory")
	_ui = _main.get("_ui")
	_player = get_first_node_in_group(&"player") as Player
	await _check_places()
	await _check_prologue()
	await _check_grass()
	await _check_water()
	await _check_stone()
	await _check_fire()
	_check_save()
	Engine.time_scale = 1.0
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Dados ---")
	var chapters := MainQuestConfig.shared().chapters
	var bad: Array = []
	for index in chapters.size():
		for need: Dictionary in MainQuest.needs(index):
			if int(need["amount"]) <= 0 or int(need["step"]) <= 0 or (need["kind"] == VillageConfig.KIND_ITEM and not ItemData.has_item(need["item"])):
				bad.append([index, need])
		var boss := MainQuest.boss(index)
		if not MonsterCatalog.has_monster(boss["id"]):
			bad.append(boss["id"])
		for move: StringName in boss["moves"]:
			if not MoveCatalog.MOVES.has(move):
				bad.append(move)
	_check(chapters.size() == 4 and bad.is_empty(), "quatro capítulos com pedidos e golpes válidos %s" % [bad])
	var levels := range(4).map(func(i: int) -> int: return int(MainQuest.boss(i)["level"]))
	_check(levels == [8, 12, 22, 30], "chefes nos níveis 8, 12, 22 e 30 %s" % [levels])
	var long: Array = []
	var texts: Array = [MainQuestConfig.shared().first_page, MainQuestConfig.shared().last_page]
	texts.append_array(chapters.map(func(c: Dictionary) -> String: return c["page"]))
	for text: String in texts:
		for line in MainQuest.page_lines(text):
			if line.length() > 190:
				long.append(line)
	_check(long.is_empty(), "as páginas cabem na caixa de diálogo %s" % [long])


func _check_places() -> void:
	print("--- Lugares ---")
	var bad: Array = []
	var chapters := MainQuestConfig.shared().chapters
	for data in chapters:
		await _go(data["page_region"], &"default")
		if not _can_reach(data["page_at"], 24.0):
			bad.append("página %s" % data["id"])
		if data["altar_at"] != Vector2.ZERO:
			await _go(data["guardian_region"], &"default")
			if MainQuestYard.altar_of(_region()) == null or not _can_reach(data["altar_at"], 30.0):
				bad.append("altar %s" % data["id"])
	await _go(RegionCatalog.CABIN_ID, &"default")
	if not _can_reach(MainQuestYard.CABIN_PAGE_AT, 24.0):
		bad.append("página da cabana")
	await _go(RegionCatalog.FARM_ID, &"default")
	if not _can_reach(MainQuestYard.TREE_AT, 36.0):
		bad.append("árvore")
	_check(bad.is_empty(), "dá para chegar a pé em tudo %s" % [bad])
	bad = []
	GameState.set_cave_floor(30)
	await _go(&"cave", &"default")
	var cave := _region() as CaveFloor
	for seed_value in 25:
		cave.build(30, seed_value)
		var at := MainQuestYard.cave_altar_spot(cave)
		if at == Vector2.ZERO or not CaveLayout.is_open(cave.get_layout(), CaveLayout.cell_of(at)):
			bad.append(seed_value)
	_check(bad.is_empty(), "o altar do andar 30 acha lugar em 25 sorteios %s" % [bad])
	cave.build(29, 1)
	MainQuestYard.refresh(cave, &"cave")
	_check(MainQuestYard.altar_of(cave) == null, "e só existe no andar 30")


func _check_prologue() -> void:
	print("--- Prólogo ---")
	await _go(RegionCatalog.FARM_ID, &"default")
	var tree := MainQuestYard.tree_of(_region())
	_check(MainQuest.step() == Step.TREE and _quest().contains("árvore de pedra"), "a placa manda examinar a árvore")
	_player.global_position = MainQuestYard.TREE_AT + Vector2(6, 16)
	await _wait(6)
	_check(tree.can_interact(), "a árvore responde de perto")
	await _shot("quest_tree_stone")
	await _press_e()
	_check(MainQuest.step() == Step.DIARY and _ui.is_dialog_open(), "ela bate: tum")
	await _shot("quest_tree_talk")
	await _read()
	_check(_player.is_control_enabled(), "o jogador volta a andar depois da fala")
	await _go(RegionCatalog.CABIN_ID, &"default")
	var page := MainQuestYard.page_of(_region())
	_check(page != null, "a primeira página está na cabana")
	_player.global_position = page.global_position + Vector2(0, 14)
	await _wait(4)
	await _shot("quest_page_cabin")
	await _press_e()
	_check(MainQuest.step() == Step.TELL and MainQuest.pages().size() == 1 and MainQuestYard.page_of(_region()) == null, "vai para o diário e some do chão")
	await _read()
	await _go(RegionCatalog.TOWN_ID, &"default")
	var iara: Npc
	for node in get_nodes_in_group(Npc.GROUP):
		if (node as Npc).service == Npc.SERVICE_RESEARCH:
			iara = node as Npc
	if iara == null:
		await _go(RegionCatalog.HOSPITAL_ID, &"default")
	_check(iara != null, "a Iara existe")
	_main.call("_on_npc_talk_requested", iara)
	_check(String(_ui.get_dialog_box().get_current_line()).contains("Aurora"), "a Iara reconhece a letra da Aurora")
	await _read()
	_check(MainQuest.step() == Step.OFFER and MainQuest.chapter() == 0 and _player.is_control_enabled(), "e o primeiro capítulo começa")


func _check_grass() -> void:
	print("--- Capítulo 1 ---")
	await _go(RegionCatalog.FOREST_ID, &"default")
	MainQuestYard.altar_of(_region()).use()
	_check(not _main.has_active_battle(), "o altar dorme antes da hora")
	_inventory.clear()
	await _open_offer()
	var panel: Control = _ui.get_diary_panel()
	_check(not panel.deliver(0)["performed"], "sem colheita não entrega")
	_inventory.add_item(&"carrot", 12)
	_inventory.add_item(&"baked_potato", 1)
	panel.open(false)
	_check(not panel.deliver(0)["performed"], "o diário aberto com J só mostra")
	panel.open(true)
	await _shot("quest_offering")
	panel.deliver(0)
	_check(MainQuest.delivered(0) == 5 and _inventory.get_count(&"carrot") == 7, "entrega de 5 em 5")
	panel.deliver(0)
	panel.deliver(1)
	_check(MainQuest.step() == Step.PAGE and not panel.is_open() and _inventory.get_count(&"carrot") == 2, "completa, sem levar a mais")
	await _take_page()
	await _go(RegionCatalog.FOREST_ID, &"default")
	var altar := MainQuestYard.altar_of(_region())
	_player.global_position = altar.global_position + Vector2(0, 18)
	await _wait(8)
	await _shot("quest_altar_forest")
	await _press_e()
	await _until(func() -> bool: return _main.has_active_battle(), 8.0)
	var battle: Node = _main.get_active_battle()
	_check(battle != null and battle.call("is_boss") and int(battle.get("opponent_level")) == 8, "o Guardião luta como chefe, nível 8")
	await _wait(60)
	await _shot("quest_guardian_battle")
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_DEFEAT)
	_check(MainQuest.step() == Step.GUARDIAN, "perder deixa tentar de novo")
	await _beat_boss(altar)
	_check(MainQuest.step() == Step.RETURN and GameState.get_soul_inventory().has_soul(&"verdaryn"), "vencido, sempre deixa o rubi")
	await _bloom("quest_tree_grass")
	_check(MainQuest.chapter() == 1 and MainQuest.is_awake(MainQuest.GRASS), "o galho floresce e o capítulo 2 começa")
	var field := _farm().find_child("FarmingField", true, false)
	var plot := _plant(field, Vector2i(24, 26))
	plot.call("water")
	await _sleep()
	_check(is_equal_approx(float(plot.get("growth_elapsed")) + _stage_days(plot), 1.5), "uma noite regada vale 1,5 dia")


func _check_water() -> void:
	print("--- Capítulo 2 ---")
	_inventory.add_item(&"sardine", 5)
	await _open_offer()
	for i in 5:
		_ui.get_diary_panel().deliver(0)
	await _take_page()
	_check(_quest().contains("Anselmo"), "a placa passa a seguir a história do Anselmo")
	GameState.set_thalassor_stage(ThalassorQuest.Stage.BOAT)
	await _go(RegionCatalog.BEACH_ID, &"from_boat")
	var boat: InteractSpot
	for node in get_nodes_in_group(InteractSpot.GROUP):
		if (node as InteractSpot).kind == InteractSpot.KIND_BOAT and _region().is_ancestor_of(node):
			boat = node
	_main.call("ask_to_sail", boat)
	_ui.get_confirm_panel().answered.emit(true)
	_ui.get_confirm_panel().visible = false
	await _play_cutscene()
	_check(_regions.get_current_region_id() == RegionCatalog.TIDAL_GROTTO_ID, "o \"Sim\" do barco leva até a gruta")
	for i in 5:
		GameState.get_soul_inventory().add_soul([&"varkhan", &"nerith", &"sylvarn", &"kaedron", &"ravok"][i])
	_main.set("_active_boss", ThalassorQuest.BOSS)
	_main.call("_resolve_boss_victory", MonsterCatalog.THALASSOR_ID)
	_check(MainQuest.step() == Step.RETURN, "vencer o Thalassor conta para o capítulo")
	_check(not GameState.get_soul_inventory().has_soul(MonsterCatalog.THALASSOR_ID) and (GameState.get_main_quest()["rubies"] as Array).size() == 1,
		"com o baú cheio, a árvore guarda o rubi")
	GameState.get_soul_inventory().remove_soul(&"kaedron")
	await _bloom("quest_tree_water")
	var field := _farm().find_child("FarmingField", true, false)
	var near := _plant(field, Vector2i(24, 23))
	var far := _plant(field, Vector2i(48, 30))
	await _sleep()
	_check(bool(near.get("watered")) and not bool(far.get("watered")), "lote perto da árvore amanhece regado, longe não")
	_check(GameState.get_soul_inventory().has_soul(MonsterCatalog.THALASSOR_ID), "e o rubi guardado chega quando cabe")


func _check_stone() -> void:
	print("--- Capítulo 3 ---")
	_inventory.add_item(ItemData.COPPER_ORE, 15)
	_inventory.add_item(ItemData.EMERALD_ORE, 10)
	await _open_offer()
	for i in 3:
		_ui.get_diary_panel().deliver(0)
	for i in 2:
		_ui.get_diary_panel().deliver(1)
	await _take_page()
	GameState.set_cave_floor(30)
	await _go(&"cave", &"default")
	var altar := MainQuestYard.altar_of(_region())
	_check(altar != null, "o altar está no andar 30")
	_player.global_position = altar.global_position + Vector2(0, 18)
	await _wait(6)
	await _shot("quest_altar_cave")
	await _beat_boss(altar)
	_check(MainQuest.step() == Step.RETURN, "o Guardião de Pedra cai")
	await _bloom("quest_tree_stone_branch")
	await _wait(8)
	var before := MainQuestYard.farm_ores(_farm()).size()
	await _go(RegionCatalog.CABIN_ID, &"default")
	_clock.set_time(_clock.day + 1, 420)
	await _go(RegionCatalog.FARM_ID, &"default")
	await _wait(8)
	var ores := MainQuestYard.farm_ores(_farm())
	_check(ores.size() == before + 2, "nascem 2 pedras de minério no dia (%d -> %d)" % [before, ores.size()])
	await _go(RegionCatalog.FARM_ID, &"default")
	await _wait(8)
	_check(MainQuestYard.farm_ores(_farm()).size() == ores.size(), "voltar no mesmo dia não traz mais")
	if not ores.is_empty():
		_player.global_position = ores[0].global_position + Vector2(0, 14)
		await _wait(6)
		await _shot("quest_farm_ore")
		var data := SaveGame.snapshot_region(_farm(), _regions.get_region_data(RegionCatalog.FARM_ID).scene_path)
		var saved: Array = (data["objetos"] as Array).filter(func(e: Dictionary) -> bool: return String(e["n"]) == String(ores[0].name))
		_check(saved.size() == 1 and int(saved[0]["props"]["variant"]["v"]) == ores[0].variant, "e o jogo salvo guarda a pedra")


func _check_fire() -> void:
	print("--- Capítulo 4 ---")
	_inventory.clear()
	_inventory.add_item(&"carrot", 5)
	_inventory.add_item(&"baked_potato", 1)
	await _open_offer()
	var panel: Control = _ui.get_diary_panel()
	_check(not panel.deliver(0)["performed"] and not panel.deliver(1)["performed"], "só colheita de ouro e prato forte servem")
	_inventory.add_item(&"carrot_gold", 5)
	_inventory.add_item(&"pumpkin_pie", 1)
	for i in 5:
		panel.deliver(0)
	panel.deliver(1)
	await _take_page()
	await _go(RegionCatalog.VOLCANO_ID, &"default")
	var altar := MainQuestYard.altar_of(_region())
	_player.global_position = altar.global_position + Vector2(0, 18)
	await _wait(6)
	await _shot("quest_altar_volcano")
	await _beat_boss(altar)
	_check(MainQuest.step() == Step.RETURN, "o Guardião de Fogo cai")
	await _bloom("quest_finale")
	_check(MainQuest.is_done() and _quest() == FifthQuest.quest_text() and _quest().contains("Anselmo") and Achievements.is_unlocked(&"valley_heart"), "a missão termina e o Anselmo chama para a próxima")
	_check(MainQuestYard.tree_stage() == 5 and _player.is_control_enabled() and not _player.get("_puppet") == true, "a árvore floresce inteira e o jogo continua")
	_player.global_position = MainQuestYard.TREE_AT + Vector2(6, 30)
	await _wait(8)
	await _shot("quest_tree_final")
	_ui.open_diary_panel()
	await _shot("quest_diary_done")
	_check(panel.get_tab_count() == 7, "o diário tem as seis páginas")
	panel.select(3)
	await _shot("quest_diary_page")
	_ui.close_panels()
	var plot := _plant(_farm().find_child("FarmingField", true, false), Vector2i(26, 27))
	_clock.set_time(Season.length(), 600)
	await _sleep()
	_check(int(plot.get("state")) != Plot.State.WITHERED, "nada murcha na virada da estação")


func _check_save() -> void:
	print("--- Jogo salvo ---")
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	_check(MainQuest.step() == Step.TREE, "jogo novo começa do zero")
	GameState.load_save(data)
	_check(MainQuest.is_done() and MainQuest.pages().size() == 6, "e o salvo volta com tudo")
	data["coracao"] = {"step": Step.OFFER, "chapter": 2, "given": [5.0, 0.0]}
	GameState.load_save(data)
	_check(MainQuest.chapter() == 2 and MainQuest.delivered(0) == 5 and MainQuest.is_awake(MainQuest.WATER) and not MainQuest.is_awake(MainQuest.STONE),
		"no meio de um capítulo também")


# ------------------------------------------------------------------- ajuda

func _region() -> RegionBase:
	return _regions.get_current_instance() as RegionBase


func _farm() -> RegionBase:
	return _regions.get_instance(RegionCatalog.FARM_ID) as RegionBase


func _quest() -> String:
	return String(_ui.get_hud().call("get_quest_text"))


func _go(region: StringName, spawn: StringName) -> void:
	_regions.change_region(region, spawn)
	await _wait(5)


func _can_reach(at: Vector2, distance: float) -> bool:
	var grid := WalkGrid.build(_region())
	var from := (_region().get_node("Spawns/default") as Marker2D).position
	for angle in 16:
		for radius: float in [distance * 0.55, distance * 0.85]:
			var point := at + Vector2.from_angle(angle / 16.0 * TAU) * radius
			var path := grid.path(from, point)
			if not path.is_empty() and path[path.size() - 1].distance_to(at) <= distance:
				return true
	return false


func _open_offer() -> void:
	await _go(RegionCatalog.FARM_ID, &"default")
	MainQuestYard.tree_of(_region()).use()
	_check(_ui.get_diary_panel().is_open(), "a árvore abre a oferenda")


func _take_page() -> void:
	await _go(MainQuest.chapter_data()["page_region"], &"default")
	var page := MainQuestYard.page_of(_region())
	_check(page != null, "a página do capítulo %d está no lugar" % (MainQuest.chapter() + 1))
	_player.global_position = page.global_position + Vector2(0, 14)
	await _wait(6)
	await _shot("quest_page_%d" % (MainQuest.chapter() + 1))
	await _press_e()
	_check(_ui.is_dialog_open(), "o E lê a página")
	await _read()
	_check(MainQuest.step() == Step.GUARDIAN, "e vai para o diário")


func _beat_boss(altar: InteractSpot) -> void:
	GameState.heal_monster_full()
	await _wait(10)
	if _main.is_sleeping():
		await _until(func() -> bool: return not _main.is_sleeping(), 10.0)
	altar.use()
	await _until(func() -> bool: return _main.has_active_battle(), 8.0)
	_check(_main.has_active_battle(), "o altar chama o Guardião")
	_main.call("_on_wild_battle_return_requested", BattleManager.Outcome.PLAYER_VICTORY)
	await _wait(4)
	_ui.close_panels()


func _bloom(shot: String) -> void:
	await _go(RegionCatalog.FARM_ID, &"default")
	MainQuestYard.tree_of(_region()).use()
	await _play_cutscene(shot)


## Toca a cena ate' o fim, lendo as falas; `shot`: captura no meio.
func _play_cutscene(shot: String = "") -> void:
	var lines := 0
	var left := 4000
	while (_main.is_cutscene_running() or _main.get("_quest_busy")) and left > 0:
		left -= 1
		await physics_frame
		if _ui.is_dialog_open():
			if _ui.get_dialog_box().is_line_complete():
				lines += 1
				if not shot.is_empty() and lines in [3, 8]:
					await _shot("%s_%d" % [shot, lines])
			_ui.get_dialog_box().advance()
	_check(left > 0, "a cena termina sozinha (%d falas)" % lines)
	await _wait(4)


func _read() -> void:
	var left := 600
	while _ui.is_dialog_open() and left > 0:
		left -= 1
		_ui.get_dialog_box().advance()
		await physics_frame
	await _wait(2)


## A tecla de verdade: `use()` direto nao passa pelo _unhandled_input, onde ler
## a pagina ja' fechou o jogo (2026-12-24).
func _press_e() -> void:
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	Input.parse_input_event(event)
	# Com o computador cheio cabem varios passos de fisica num quadro so': entrega ja'.
	Input.flush_buffered_events()
	await _wait(3)
	event = InputEventAction.new()
	event.action = &"interact"
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _wait(2)


func _sleep() -> void:
	await _main.sleep()
	_ui.close_panels()
	await _wait(2)


func _plant(field: Node, cell: Vector2i) -> Node:
	var plot: Node = field.call("get_plot_at", cell)
	if plot == null:
		field.call("till", cell)
		plot = field.call("get_plot_at", cell)
	plot.call("plant", &"carrot")
	return plot


func _stage_days(plot: Node) -> float:
	return 1.0 if int(plot.get("growth_stage")) >= 1 else 0.0


func _until(done: Callable, seconds: float) -> void:
	var start := Time.get_ticks_msec()
	while not done.call() and Time.get_ticks_msec() - start < seconds * 1000.0:
		await physics_frame


func _shot(title: String) -> void:
	if not _windowed:
		return
	var speed := Engine.time_scale
	Engine.time_scale = 1.0
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(title + ".png"))
	Engine.time_scale = speed


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["[ OK ]" if ok else "[FALHA]", what])
	if not ok:
		_failures += 1
