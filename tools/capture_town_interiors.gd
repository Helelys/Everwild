extends SceneTree
## Fotos dos interiores da vila em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_town_interiors.gd -- <prefixo> <dia|noite> [salas...]
## Grava <prefixo>-<sala>-<dia|noite>.png (sem lista de salas, todas).

const ROOMS: Array[StringName] = [&"shop", &"smithy", &"hospital", &"furniture_shop", &"carpentry", &"tavern", &"house_a", &"house_b", &"house_c", &"greenhouse", &"atelier"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var night := args[1] == "noite"
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	(main.get_node("DayClock") as Node).call("set_time", 2, 1230 if night else 660)
	var regions := main.get_node("Regions") as RegionManager
	for id: StringName in (ROOMS if args.size() < 3 else args.slice(2)):
		regions.change_region(id, &"from_town")
		await _shot("%s-%s-%s.png" % [args[0], id, args[1]])
		if id == &"shop" or id == &"tavern":
			regions.get_player().global_position += Vector2(200, -40) if id == &"shop" else Vector2(0, -110)
			await _shot("%s-%s-%s-2.png" % [args[0], id, args[1]])
	quit()


func _shot(path: String) -> void:
	await _frames(40)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
