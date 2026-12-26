extends SceneTree
## Fotografa o mapa do vale e o reflexo na poca (evidencia de QA). Com janela:
##   godot --path . --script res://tools/capture_map.gd -- <pasta de saida>

var _out := "res://production/qa/evidence"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		_out = OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	PlayerProfile.look.colors = {&"skin": 0, &"hair": 2, &"shirt": 4, &"pants": 4}
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	var regions := main.get_node("Regions") as RegionManager
	var ui := main.get("_ui") as Node
	var map: Control = ui.call("get_map_panel")
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	await _shoot(ui, map, &"", "vale")
	await _shoot(ui, map, &"farm", "fazenda")
	regions.change_region(&"town", &"default")
	await _shoot(ui, map, &"town", "vila")
	await _shoot(ui, map, &"forest", "floresta")
	await _shoot(ui, map, &"beach", "praia")
	await _shoot(ui, map, &"mountain", "montanha")
	regions.change_region(&"volcano", &"default")
	GameState.set_volcano_visited(true)
	GameState.set_thalassor_stage(ThalassorQuest.Stage.BOAT)
	await _shoot(ui, map, &"", "vale-descoberto")
	regions.change_region(&"beach", &"default")
	var puddle := regions.get_current_instance().get_node("Puddles").get_child(1) as Sprite2D
	regions.get_player().global_position = puddle.global_position + puddle.texture.get_size() * Vector2(0.5, 0.4)
	for i in 60:
		await process_frame
	await _save("reflexo")
	quit()


func _shoot(ui: Node, map: Control, id: StringName, file: String) -> void:
	for i in 5:
		await physics_frame
	ui.call("open_map_panel")
	map.call("show_region", id)
	for i in 5:
		await process_frame
	await _save("mapa-" + file)
	ui.call("close_panels")


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-24-%s.png" % [_out, file])
