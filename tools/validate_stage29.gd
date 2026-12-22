extends SceneTree
## Validacao da Etapa 29 (2026-12-21): ficha tecnica do Lumon parceiro.
##   - o parceiro aparece no primeiro espaco da aba Lumons (as 5 almas seguem);
##   - a ficha mostra o hexagono dos 6 atributos e os 8 ataques;
##   - a ordem dos ataques muda pelas setas e pela troca de duas linhas, e os
##     4 de cima sao os que vao para a batalha;
##   - com a opcao temporaria ligada o inicial vem no nivel maximo.
## Rodar: godot --headless --path . --script res://tools/validate_stage29.gd

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	LumonProgression.config().starter_max_level = true
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	var ui: Node = main.find_child("GameUI", true, false)
	var panel: Control = ui.call("get_soul_panel")
	panel.call("open")
	await process_frame
	var slot := panel.find_child("PartnerSlot", true, false) as Control
	var sprite := slot.get_node("Sprite") as TextureRect if slot != null else null
	_check(slot != null and sprite != null and sprite.texture != null, "parceiro no primeiro espaco da aba Lumons")
	_check(int(panel.call("get_slot_count")) == 5, "as 5 almas continuam nos seus espacos")
	_check(not bool(panel.call("is_partner_selected")) and bool(panel.call("select_partner"))
		and bool(panel.call("is_partner_selected")), "clicar no parceiro seleciona ele")
	var element := panel.find_child("ElementLabel", true, false) as Label
	var sheet_button := panel.find_child("SheetButton", true, false) as Button
	_check(String(panel.call("get_selected_name")) == "Varkhan" and element.text.contains("Nv. 20")
		and sheet_button.visible, "ficha curta: nome, nível 20 e o botão Ficha técnica")

	sheet_button.pressed.emit()
	await process_frame
	var sheet: Control = panel.call("get_sheet")
	var frame := panel.get_node("Frame") as Control
	_check(bool(panel.call("is_sheet_open")) and not frame.visible, "o botão abre a ficha técnica")
	var values: PackedFloat32Array = sheet.call("get_radar_values")
	var in_range := values.size() == 6
	for v in values:
		in_range = in_range and v > 0.0 and v <= 1.0
	_check(in_range, "hexágono com os 6 atributos (0 a 1)")
	var texts: Array = sheet.call("get_stat_texts")
	var hp := LumonProgression.max_hp_at(GameState.get_selected_monster(), 20)
	_check(texts.size() == 6 and String(texts[0]) == "HP %d" % hp, "atributos do nível ao redor do hexágono (HP %d)" % hp)
	var names: Array = sheet.call("get_move_names")
	_check(names.size() == 8 and int(sheet.call("get_battle_slots")) == 4, "8 ataques na ficha, 4 vão para a batalha")
	var rows := sheet.find_child("MoveRows", true, false) as Control
	_check(rows != null and rows.find_child("ReserveLabel", false, false) != null
		and rows.find_child("Move_8", false, false) != null, "linhas dos ataques com a separacao da reserva")

	var before := GameState.get_monster_known_moves()
	_check(not bool(sheet.call("move_up", 0)), "o primeiro não sobe mais")
	_check(bool(sheet.call("move_down", 0)) and GameState.get_monster_known_moves()[1] == before[0]
		and GameState.get_monster_known_moves()[0] == before[1], "seta para baixo troca com o de baixo")
	var known := GameState.get_monster_known_moves()
	sheet.call("pick_row", 6)
	_check(int(sheet.call("get_picked_row")) == 6, "clicar marca o ataque")
	sheet.call("pick_row", 2)
	_check(int(sheet.call("get_picked_row")) == -1 and GameState.get_monster_moves()[2] == known[6]
		and GameState.get_monster_known_moves()[6] == known[2], "clicar em outro troca os dois (reserva entra na batalha)")
	sheet.call("pick_row", 3)
	sheet.call("pick_row", 3)
	_check(int(sheet.call("get_picked_row")) == -1, "clicar de novo no marcado desmarca")

	var battle_moves := GameState.get_monster_moves()
	var battle: Node = (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	battle.set("opponent_level", 3)
	root.add_child(battle)
	for i in 3:
		await process_frame
	var manager: BattleManager = battle.call("get_manager")
	if not manager.has_started():
		battle.call("start_from_game_state")
	_check(manager.get_player().moves == battle_moves, "a batalha usa os 4 de cima da ficha, na ordem")
	battle.queue_free()

	var back := sheet.find_child("BackButton", true, false) as Button
	back.pressed.emit()
	await process_frame
	_check(not bool(panel.call("is_sheet_open")) and frame.visible, "Voltar fecha a ficha e mostra a lista")
	panel.call("open_sheet")
	panel.call("close")
	_check(not bool(panel.call("is_sheet_open")) and not panel.visible and frame.visible,
		"fechar a aba com a ficha aberta fecha tudo")
	# Opcao temporaria de teste (scenes/main.tscn): ao escolher o inicial pela
	# tela de selecao, a partida ganha o rubi do Myrthalis e um totem.
	GameState.clear_selection()
	GameState.clear_souls()
	var inventory: Inventory = main.get("_inventory")
	var totems_before := inventory.get_count(&"farm_totem")
	ui.call("open_monster_selection")
	var selection: Node = ui.call("get_monster_selection")
	selection.call("select_option", MonsterCatalog.NERITH_ID)
	selection.call("request_confirmation")
	selection.call("confirm_selection")
	await process_frame
	_check(GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID
		and GameState.get_soul_inventory().has_soul(&"myrthalis")
		and inventory.get_count(&"farm_totem") == totems_before + 1,
		"ao escolher o inicial vem o rubi do Myrthalis (Água + Grama) e um totem")
	main.queue_free()
	await process_frame
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
