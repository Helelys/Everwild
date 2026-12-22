extends SceneTree
## Validacao do salvamento automatico (2026-12-22): 3 espacos em disco,
## salvar ao dormir, continuar do espaco (mochila, moedas, dia, Lumons, casa,
## fazenda com lotes, arvore cortada, bau, muda e totem) e a lista de
## espacos do menu (novo jogo, substituir, apagar).
## Uso: godot --headless --path . --script res://tools/validate_stage33.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const MENU_SCENE_PATH := "res://scenes/ui/main_menu.tscn"
const SlotPanelScript := preload("res://scripts/ui/slot_panel.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")
const TEST_DIR := "user://test_saves"
const PLOT_CELL := Vector2i(30, 22)
const TOTEM_CENTER := Vector2i(33, 25)

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	SaveGame.base_dir = TEST_DIR
	for slot in SaveGame.SLOTS:
		SaveGame.delete_slot(slot)
	_check_rules()
	await _check_save_and_load()
	await _check_slot_panel()
	await _check_bed_rest()
	for slot in SaveGame.SLOTS:
		SaveGame.delete_slot(slot)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_rules() -> void:
	print("--- Regras ---")
	_check(SaveGame.SLOTS == 3 and not SaveGame.has_any(), "3 espaços, todos vazios no começo")
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	GameState.set_house_level(1)
	GameState.set_thalassor_stage(ThalassorQuest.Stage.SILENT)
	GameState.get_soul_inventory().add_soul(MonsterCatalog.MYRTHALIS_ID)
	var saved := GameState.to_save()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.load_save(JSON.parse_string(JSON.stringify(saved)))
	_check(GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID and GameState.is_selection_confirmed()
		and GameState.get_house_level() == 1 and GameState.get_thalassor_stage() == ThalassorQuest.Stage.SILENT
		and GameState.get_soul_inventory().has_soul(MonsterCatalog.MYRTHALIS_ID),
		"o estado do jogo volta igual depois de passar pelo arquivo")
	_check(GameState.get_monster_moves().size() > 0, "os ataques do parceiro voltam")
	var bag := Inventory.new()
	bag.add_item(ItemData.CARROT_SEEDS, 7)
	var copy := Inventory.new()
	copy.load_save(JSON.parse_string(JSON.stringify(bag.to_save())))
	_check(copy.get_count(ItemData.CARROT_SEEDS) == 7, "a mochila volta igual")
	bag.free()
	copy.free()


func _check_save_and_load() -> void:
	print("--- Salvar ao dormir e continuar ---")
	SaveGame.start_new(1)
	PlayerProfile.player_name = "Íris"
	PlayerProfile.farm_name = "Sítio Maré"
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	GameState.get_soul_inventory().add_soul(MonsterCatalog.MYRTHALIS_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _wait_physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var inventory := main.get_node("Inventory") as Inventory
	var economy := main.get_node("Economy") as Economy
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(3)
	var farm := regions.get_current_instance()
	var entities := farm.get_node("Entities")
	# Mudancas na fazenda: um lote plantado, uma arvore a menos, um bau com itens, uma muda e um totem.
	var field := farm.find_child("FarmingField", true, false)
	var plot := field.call("add_plot", PLOT_CELL) as Node2D
	plot.call("plant")
	plot.set("watered", true)
	var tree_name := ""
	for child in entities.get_children():
		if Gathering.kind_of(child) == Gathering.KIND_WOOD and child.scene_file_path != "":
			tree_name = String(child.name)
			entities.remove_child(child)
			child.free()
			break
	var placer := main.call("get_placeable_placer") as PlaceablePlacer
	var chest := (load(PlaceableCatalog.SCENES[PlaceableCatalog.KIND_CHEST]) as PackedScene).instantiate() as Chest
	chest.item_id = &"chest_wood"
	chest.set_meta(PlaceablePlacer.PLACED_META, &"chest_wood")
	chest.position = Vector2(26 * 16 + 8, 20 * 16 + 8)
	chest.name = "SaveTestChest"
	entities.add_child(chest)
	chest.storage.add_item(ItemData.CARROT, 5)
	var sapling := (load(PlaceableCatalog.SCENES[PlaceableCatalog.KIND_SAPLING]) as PackedScene).instantiate() as Sapling
	sapling.position = Vector2(24 * 16 + 8, 20 * 16 + 8)
	sapling.name = "SaveTestSapling"
	sapling.set_meta(PlaceablePlacer.PLACED_META, PlaceableCatalog.TREE_SEED)
	entities.add_child(sapling)
	inventory.add_item(ItemData.FARM_TOTEM, 1)
	var placed: Dictionary = main.call("place_totem_at", TOTEM_CENTER)
	var totem := placed.get("totem") as FarmTotem
	if totem != null:
		totem.insert_soul(MonsterCatalog.MYRTHALIS_ID)
		totem.add_seeds(4)
	_check(placed["performed"] and totem != null, "totem fincado para o teste")
	inventory.add_item(ItemData.CARROT_SEEDS, 9)
	economy.add_coins(123)
	GameState.set_house_level(1)
	var coins_before_sleep := economy.get_coins()
	_check(placer != null and tree_name != "", "árvore escolhida para cortar: %s" % tree_name)

	await main.call("sleep")
	await _wait_physics(2)
	var notice := String(main.get_node("GameUI").get_hud().call("get_notice_text"))
	_check(SaveGame.has_slot(1) and not SaveGame.has_slot(0), "dormir salvou no espaço 2 (e só nele)")
	_check(notice.contains("Jogo salvo"), "aviso de jogo salvo ao acordar (%s)" % notice)
	var info := SaveGame.summary(1)
	_check(int(info.get("dia", 0)) == 2 and str(info.get("nome", "")) == "Íris" and str(info.get("fazenda", "")) == "Sítio Maré"
		and int(info.get("moedas", -1)) == coins_before_sleep,
		"resumo do espaço: nome, fazenda, dia 2 e moedas (%s)" % info)
	var seeds_saved := inventory.get_count(ItemData.CARROT_SEEDS)
	var stage_saved := int(plot.get("growth_stage"))
	main.queue_free()
	await _wait_physics(3)

	# Outra sessao: tudo zerado, depois Continuar do espaco 2.
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	PlayerProfile.reset()
	SaveGame.current_slot = -1
	_check(SaveGame.load_slot(1) and SaveGame.is_loading(), "continuar carrega o espaço 2")
	_check(PlayerProfile.player_name == "Íris" and GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID
		and GameState.get_house_level() == 1, "perfil, parceiro e casa voltam")
	main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _wait_physics(10)
	regions = main.get_node("Regions") as RegionManager
	inventory = main.get_node("Inventory") as Inventory
	economy = main.get_node("Economy") as Economy
	var clock := main.call("get_day_clock") as DayClock
	_check(not SaveGame.is_loading(), "o mundo salvo foi aplicado")
	_check(regions.get_current_region_id() == RegionCatalog.CABIN_ID, "acorda na cabana")
	_check(clock.day == 2 and economy.get_coins() == coins_before_sleep, "dia 2 e as mesmas moedas (%d)" % economy.get_coins())
	_check(inventory.get_count(ItemData.CARROT_SEEDS) == seeds_saved, "a mochila voltou (%d sementes)" % seeds_saved)
	_check(GameState.get_soul_inventory().count() == 0, "o rubi do totem não voltou para a lista (está no totem)")
	farm = regions.get_instance(RegionCatalog.FARM_ID)
	entities = farm.get_node("Entities")
	field = farm.find_child("FarmingField", true, false)
	var plot_back := field.call("get_plot_at", PLOT_CELL) as Node2D
	_check(plot_back != null and int(plot_back.get("state")) == int(plot.get("state")) if is_instance_valid(plot) else plot_back != null,
		"o lote plantado voltou")
	_check(plot_back != null and int(plot_back.get("growth_stage")) == stage_saved, "o crescimento do lote voltou")
	_check(entities.get_node_or_null(NodePath(tree_name)) == null, "a árvore cortada continua cortada")
	var chest_back := entities.get_node_or_null("SaveTestChest") as Chest
	_check(chest_back != null and chest_back.storage.get_count(ItemData.CARROT) == 5 and chest_back.item_id == &"chest_wood",
		"o baú voltou no lugar, com as 5 cenouras")
	_check(chest_back != null and StringName(chest_back.get_meta(PlaceablePlacer.PLACED_META, &"")) == &"chest_wood",
		"o baú ainda pode ser recolhido")
	var sapling_back := entities.get_node_or_null("SaveTestSapling") as Sapling
	_check(sapling_back != null and int(sapling_back.days) == 1, "a muda voltou, com 1 dia de crescimento")
	var totem_back: FarmTotem = null
	for node in main.get_tree().get_nodes_in_group(FarmTotem.GROUP):
		totem_back = node as FarmTotem
	_check(totem_back != null and totem_back.center_cell == TOTEM_CENTER and totem_back.get_soul_id() == MonsterCatalog.MYRTHALIS_ID,
		"o totem voltou com o rubi do Myrthalis")
	var count := 0
	for node in main.get_tree().get_nodes_in_group(FarmTotem.GROUP):
		count += 1
	_check(count == 1, "só um totem (não duplicou)")
	await main.call("sleep")
	await _wait_physics(2)
	_check(int(SaveGame.summary(1).get("dia", 0)) == 3, "dormir de novo salva o dia 3 no mesmo espaço")
	main.queue_free()
	await _wait_physics(3)


func _check_slot_panel() -> void:
	print("--- Lista de espaços ---")
	var panel := SlotPanelScript.new()
	root.add_child(panel)
	panel.call("open", 0)
	panel.call("pick", 1)
	_check(panel.call("is_confirm_open") and SaveGame.has_slot(1), "novo jogo num espaço ocupado pergunta antes")
	(panel.call("get_confirm") as Control).call("answer", false)
	_check(SaveGame.has_slot(1), "cancelar não apaga")
	var chosen: Array = []
	panel.chosen.connect(func(slot: int) -> void: chosen.append(slot))
	panel.call("open", 0)
	panel.call("pick", 1)
	(panel.call("get_confirm") as Control).call("answer", true)
	_check(chosen == [1] and not SaveGame.has_slot(1) and SaveGame.current_slot == 1 and not SaveGame.is_loading(),
		"confirmar apaga o espaço e começa um jogo novo nele")
	SaveGame.write_slot(2, {"dia": 5}, 5, 40)
	panel.call("open", 1)
	panel.call("ask_delete", 2)
	_check(panel.call("is_confirm_open"), "apagar pede confirmação")
	(panel.call("get_confirm") as Control).call("answer", true)
	_check(not SaveGame.has_slot(2), "o jogo apagado sumiu da lista")
	chosen.clear()
	panel.call("open", 0)
	panel.call("pick", 0)
	_check(chosen == [0] and SaveGame.current_slot == 0, "espaço vazio começa direto")
	panel.queue_free()
	var menu := (load(MENU_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(menu)
	await process_frame
	var continue_button := menu.find_child("ContinueButton", true, false) as Button
	_check(continue_button != null and continue_button.disabled == not SaveGame.has_any(),
		"Continuar só fica ativo com algum jogo salvo")
	menu.queue_free()
	await process_frame


func _check_bed_rest() -> void:
	print("--- Cama: descansar até a noite ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	SaveGame.current_slot = -1
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _wait_physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var ui := main.get_node("GameUI")
	var clock := main.call("get_day_clock") as DayClock
	regions.change_region(RegionCatalog.CABIN_ID, &"bed")
	await _wait_physics(3)
	var bed: Bed = null
	for node in main.get_tree().get_nodes_in_group(Bed.GROUP):
		if regions.get_current_instance().is_ancestor_of(node):
			bed = node as Bed
	clock.set_time(1, 600)
	bed.request_sleep()
	var panel := ui.get_confirm_panel() as Control
	_check(panel.call("is_open") and String(panel.call("get_text")).contains("10:00"),
		"de dia a cama pergunta: até amanhã ou até a noite (%s)" % panel.call("get_text"))
	panel.call("close")
	await _wait_physics(2)
	_check(not panel.call("is_open") and clock.day == 1 and clock.minute == 600 and not bool(main.call("is_sleeping")),
		"Esc ou o X desistem: nada muda")
	bed.request_sleep()
	panel.call("answer", false)
	for i in 240:
		await process_frame
		if not bool(main.call("is_sleeping")) and clock.minute == clock.night_start():
			break
	await _wait_physics(2)
	_check(clock.day == 1 and clock.minute == clock.night_start() and clock.is_night(),
		"'Até a noite' pula para as 20:00 do mesmo dia (%s)" % clock.get_time_text())
	var player := main.get_tree().get_first_node_in_group(&"player")
	_check(player.call("is_control_enabled") and String(ui.get_hud().call("get_notice_text")).contains("descansou"),
		"o jogador volta a andar e o aviso diz que descansou")
	bed.request_sleep()
	_check(not panel.call("is_open"), "de noite a cama não pergunta")
	for i in 240:
		await process_frame
		if clock.day == 2 and not bool(main.call("is_sleeping")):
			break
	_check(clock.day == 2 and clock.minute == 360, "e dorme direto até as 6:00 do dia seguinte")
	main.queue_free()
	await _wait_physics(3)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  [OK] %s" % what)
	else:
		_failures += 1
		print("  [FALHA] %s" % what)
