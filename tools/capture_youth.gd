extends SceneTree
## Fotografa os jovens da vila no jogo. Com janela:
##   godot --path . --script res://tools/capture_youth.gd [-- pasta]

var _out := "res://production/qa/evidence"
var _main: Node
var _regions: RegionManager
var _clock: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		_out = OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _frames(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get_node("DayClock")
	# [nome, regiao, chegada, minuto, onde fica o jogador]
	for shot: Array in [["taverna-dia", &"tavern", &"from_town", 480, Vector2(224, 130)], ["taverna-noite", &"tavern", &"from_town", 1290, Vector2(224, 190)],
			["hospital", &"hospital", &"from_town", 480, Vector2(150, 140)], ["ferraria", &"smithy", &"from_town", 460, Vector2(150, 150)],
			["casa-rosa", &"house_a", &"from_town", 385, Vector2(190, 146)], ["praia", &"beach", &"from_town", 600, Vector2(610, 310)],
			["floresta", &"forest", &"from_farm", 600, Vector2(630, 430)], ["praca-musica", &"town", &"from_farm", 1000, Vector2(580, 400)],
			["poco", &"town", &"from_farm", 930, Vector2(400, 690)], ["jardim", &"town", &"from_farm", 620, Vector2(150, 540)],
			["terreno", &"town", &"from_farm", 600, Vector2(850, 610)], ["jardim-leste", &"town", &"from_farm", 960, Vector2(850, 540)]]:
		_clock.call("set_time", 2, shot[3])
		_regions.change_region(shot[1], shot[2])
		await _frames(4)
		_regions.get_player().global_position = shot[4]
		await _frames(90)
		await _save(shot[0])
	_clock.call("set_time", 3, 600)
	var ui := _main.get("_ui") as Node
	for shot: Array in [["conversa-sandy", &"tavern", "Npc_Sandy", Vector2(266, 124)], ["conversa-emily", &"hospital", "Npc_Emily", Vector2(122, 146)],
			["conversa-alana", &"smithy", "Npc_Alana", Vector2(140, 150)]]:
		_clock.call("set_time", 3, 460)
		_regions.change_region(shot[1], &"from_town")
		await _frames(4)
		_regions.get_player().global_position = shot[3]
		await _frames(30)
		(_regions.get_current_instance().find_child(shot[2], true, false) as Npc).talk()
		await _frames(150)
		await _save(shot[0])
		(ui.call("get_dialog_box") as Control).call("close")
		await _frames(10)
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-27-jovens-%s.png" % [_out, file])
