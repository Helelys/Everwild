extends SceneTree
## Etapa 52 (2026-12-24): mapa do vale (tecla M).
##   godot --headless --path . --script res://tools/validate_stage52.gd

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", label])
	if not ok:
		_failures += 1


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await process_frame


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	_check(WorldMap.objective()["region"] == &"town", "sem Lumon, o objetivo é o Centro de Pesquisa, na vila")
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 6:
		await physics_frame
	var regions := main.get_node("Regions") as RegionManager
	var ui := main.get("_ui") as Node
	var map: Control = ui.call("get_map_panel")

	# Tecla M: abre, para o mundo e fecha.
	await _press(&"toggle_map")
	_check(map.call("is_open") and paused, "M abre o mapa e o mundo para")
	_check(map.call("get_player_place")["region"] == &"farm", "o alfinete do jogador está na fazenda")
	_check(map.call("get_objective")["at"] == MainQuestYard.TREE_AT, "o objetivo aponta a árvore de pedra")
	await _press(&"toggle_map")
	_check(not map.call("is_open") and not paused, "M de novo fecha e o mundo volta")
	await _press(&"toggle_map")
	await _press(&"ui_cancel")
	_check(not map.call("is_open"), "Esc também fecha")
	ui.call("open_diary_panel")
	await _press(&"toggle_map")
	_check(not map.call("is_open"), "com outra tela aberta, M não abre o mapa por cima")
	ui.call("close_panels")

	# Os dados do mapa batem com as cenas.
	var sheet := Rect2(Vector2.ZERO, WorldMap.SHEET)
	var rects: Array[Rect2] = [WorldMap.CAVE_RECT]
	for id: StringName in WorldMap.AREAS:
		var region := regions.ensure_region(id) as RegionBase
		_check(region.get_map_rect() == Rect2(Vector2.ZERO, WorldMap.AREAS[id]["size"]), "%s: tamanho igual ao da cena" % id)
		_check(ResourceLoader.exists(WorldMap.PICTURE % id) and ResourceLoader.exists(WorldMap.PICTURE_SMALL % id),
			"%s: tem as duas fotos" % id)
		var rect := WorldMap.valley_rect(id)
		_check(sheet.encloses(rect) and not rects.any(func(other: Rect2) -> bool: return other.intersects(rect)),
			"%s: cabe na folha sem cobrir outra região" % id)
		rects.append(rect)
		for place: Dictionary in WorldMap.PLACES[id]:
			var marker := region.get_node_or_null("Spawns/from_%s" % place.get("inside", place.get("exit", &"")))
			if marker != null:
				_check((marker as Node2D).position.distance_to(place["at"]) <= 100.0, "%s: %s está no lugar certo" % [id, place["name"]])

	# Dentro de casa o alfinete fica na porta.
	regions.change_region(&"shop", &"default")
	await physics_frame
	ui.call("open_map_panel")
	var here: Dictionary = map.call("get_player_place")
	_check(here["region"] == &"town" and here["inside"] == &"shop", "na venda, o alfinete aparece na vila")
	for region in RegionCatalog.build_all():
		if region.id != RegionCatalog.CITY_ID:
			_check(not WorldMap.locate(region.id, Vector2.ZERO).is_empty(), "%s tem lugar no mapa" % region.id)

	# De perto, conhecidas e desconhecidas.
	map.call("show_region", &"forest")
	_check(map.call("get_view") == &"forest" and "nível 2 a 6" in map.call("get_region_text"), "a floresta abre de perto e diz o nível")
	map.call("show_region", &"volcano")
	_check(map.call("get_view") == &"forest", "o vulcão desconhecido não abre")
	map.call("show_region", &"")
	map.call("hover_region", &"volcano")
	_check("ainda não descobriu" in map.call("get_region_text"), "e aparece como desconhecido")
	map.call("hover_region", &"cave")
	_check("nível 11 a 20" in map.call("get_region_text"), "a caverna diz o nível")
	ui.call("close_panels")

	# Todo passo da historia aponta para um lugar do mapa.
	var steps := 0
	var lost: Array[String] = []
	while not MainQuest.is_done() and steps < 60:
		var goal := WorldMap.objective()
		if goal.is_empty() or not WorldMap.AREAS.has(goal["region"]):
			lost.append(MainQuest.quest_text())
		MainQuest.advance()
		steps += 1
	_check(lost.is_empty() and MainQuest.is_done(), "todas as %d etapas têm um ponto no mapa %s" % [steps, lost])
	while not FifthQuest.is_done() and steps < 60:
		var goal := WorldMap.objective()
		if goal.is_empty() or not WorldMap.AREAS.has(goal["region"]):
			lost.append(FifthQuest.quest_text())
		FifthQuest.advance()
		steps += 1
	_check(lost.is_empty() and FifthQuest.is_done(), "e as do Quinto Guardião também %s" % [lost])
	_check(WorldMap.objective().is_empty(), "com a história completa, não há marcador")

	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)
