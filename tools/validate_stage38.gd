extends SceneTree
## Validacao da fase 2 do roteiro (2026-12-22): o computador dos Lumons, na
## cabana e no centro de pesquisa, guarda quem esta' fora da equipe e e' o unico
## lugar de troca. Tambem o salvamento e o Haxe (fora do catalogo).
## Uso: godot --headless --path . --script res://tools/validate_stage38.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	LumonProgression.config().starter_max_level = false
	LumonProgression.config().starter_level = 1
	_check_haxe()
	await _check_computer()
	LumonProgression.config().starter_max_level = true
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_haxe() -> void:
	print("--- Haxe ---")
	var haxe := load("res://assets/monsters/haxe.tres") as MonsterData
	var frames := load("res://art/haxe/haxe_world_frames.tres") as SpriteFrames
	_check(haxe != null and haxe.display_name == "Haxe" and haxe.get_element_name() == "Normal",
		"o Haxe existe (Normal)")
	_check(not MonsterCatalog.has_monster(&"haxe") and MonsterCatalog.monster_ids().size() == 36,
		"o Haxe ainda não entrou no jogo (fora do catálogo)")
	_check(frames != null and frames.has_animation(&"walk_side") and frames.has_animation(&"walk_up")
		and frames.has_animation(&"walk_down") and frames.get_frame_count(&"walk_side") == 4,
		"o Haxe tem a folha de andar (4 direções com espelho)")
	_check(ResourceLoader.exists("res://art/haxe/haxe_frames.tres") and ResourceLoader.exists("res://art/haxe/haxe_portrait.png"),
		"o Haxe tem as poses de batalha e o retrato")


func _check_computer() -> void:
	print("--- Computador dos Lumons ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	var regions := main.get_node("Regions") as RegionManager
	var ui: Node = main.get("_ui")
	var panel: Control = ui.call("get_computer_panel")
	var player := get_first_node_in_group(&"player") as Node2D
	for place: Array in [[&"cabin", &"from_farm", "na cabana"], [&"house_c", &"from_town", "no centro de pesquisa"]]:
		regions.change_region(place[0], place[1])
		for i in 4:
			await physics_frame
		var spot := regions.get_current_instance().get_node_or_null("Entities/LumonComputer") as InteractSpot
		_check(spot != null, "tem computador %s" % place[2])
		if spot == null:
			continue
		_check(not spot.can_interact(), "de longe ele não abre")
		player.global_position = spot.global_position + Vector2(0, 12)
		await physics_frame
		await physics_frame
		_check(not (player as CharacterBody2D).test_move(player.global_transform, Vector2.ZERO)
			and (spot.get_node("Prompt") as Label).visible, "dá para chegar na frente e aparece o E")
		var press := InputEventAction.new()
		press.action = &"interact"
		press.pressed = true
		root.push_input(press)
		_check(panel.call("is_open") and ui.call("is_panel_open"), "E abre o computador")
		ui.call("close_panels")
		_check(not panel.call("is_open"), "e ele fecha")

	ui.call("open_computer_panel")
	panel.call("select_team", 0)
	_check(not panel.call("use_button") and GameState.get_team_size() == 1, "o último da equipe não pode ser guardado")
	for id: StringName in [&"nerith", &"sylvarn", &"rokthar", &"kaedron", &"zarveth"]:
		GameState.add_lumon(LumonInstance.create(id, 3))
	var awakened_in_team := GameState.add_lumon(LumonInstance.create(&"morvane", 5))
	_check(not awakened_in_team and GameState.get_reserve().size() == 1, "com a equipe cheia, o novo vai para o computador")
	ui.call("open_computer_panel")
	ui.call("close_panels")
	ui.call("open_computer_panel")
	_check(panel.call("get_stored_text") == "Guardados: 1", "o computador conta os guardados")
	panel.call("select_stored", 0)
	_check(panel.call("get_button_text") == "Trocar", "equipe cheia: o botão é Trocar")
	panel.call("use_button")
	_check(panel.call("is_swapping") and panel.call("get_button_text") == "Cancelar", "pede quem fica no lugar")
	panel.call("use_button")
	_check(not panel.call("is_swapping") and GameState.get_reserve_member(0).species_id == &"morvane", "dá para cancelar")
	panel.call("use_button")
	panel.call("select_team", 1)
	_check(GameState.get_team_member(1).species_id == &"morvane" and GameState.get_team_member(1).level == 5
		and GameState.get_reserve_member(0).species_id == &"nerith" and GameState.get_team_size() == 6,
		"a troca põe um no lugar do outro, com o nível")
	panel.call("use_button")
	_check(GameState.get_team_size() == 5 and GameState.get_reserve().size() == 2, "Guardar tira da equipe")
	panel.call("select_stored", 0)
	_check(panel.call("get_button_text") == "Levar na equipe" and bool(panel.call("use_button"))
		and GameState.get_team_member(5).species_id == &"nerith", "com vaga, Levar na equipe")

	for i in 30:
		GameState.add_lumon(LumonInstance.create(&"ravok"))
	ui.call("close_panels")
	ui.call("open_computer_panel")
	_check(GameState.get_reserve().size() == 31 and bool(panel.call("select_stored", 30)), "cabem mais de 30 (sem limite)")
	ui.call("close_panels")

	ui.call("open_soul_panel")
	var soul: Control = ui.call("get_soul_panel")
	_check(soul.find_child("ReserveButton", true, false) == null and soul.find_child("JoinButton", true, false) == null
		and soul.find_child("BenchButton", true, false) == null, "a aba Lumons não troca com os guardados")
	_check((soul.find_child("StoredLabel", true, false) as Label).text.contains("31"), "a aba Lumons diz quantos estão guardados")
	ui.call("close_panels")

	var saved: Dictionary = GameState.to_save()
	GameState.clear_selection()
	GameState.load_save(saved)
	_check(GameState.get_reserve().size() == 31 and GameState.get_team_size() == 6, "os guardados ficam no jogo salvo")
	main.queue_free()
	await process_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
