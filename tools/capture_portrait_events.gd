extends SceneTree
## Fotografa os retratos de quem so' aparece em evento: a Zuri (festa da vila) e
## a Aurora (cutscene final). Com janela:
##   godot --path . --script res://tools/capture_portrait_events.gd -- <festa|final> <saida.png>


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	if args[0] == "festa":
		await _festival(main)
	else:
		await _finale(main)
	await _frames(90)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[1])
	quit()


func _festival(main: Node) -> void:
	VillageProjects.finish(VillageProjects.FESTIVAL)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.TOWN_ID, &"default")
	await _frames(8)
	var vendor := regions.get_current_instance().find_child(VillageYard.VENDOR_NODE, true, false) as Npc
	regions.get_player().global_position = vendor.global_position + Vector2(0, 22)
	await _frames(40)
	vendor.talk()


func _finale(main: Node) -> void:
	var cutscene := main.call("_ensure_cutscene") as CutscenePlayer
	var fade := Callable(main, "_fade_aurora")
	cutscene.play(HeartCutscene.finale(func() -> void: pass, fade.bind(1.0), fade.bind(0.0)))
	var box := (main.get("_ui") as Node).call("get_dialog_box") as Control
	for i in 200:
		await _frames(10)
		if box.call("is_open"):
			if box.call("get_speaker") == "Aurora":
				return
			box.call("advance")


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
