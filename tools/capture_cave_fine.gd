extends SceneTree
## Fotos da caverna em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_cave_fine.gd -- <prefixo> <andar> <semente> [pontos...]
## Pontos: chegada, meio, pedras, saida, aberta. Grava <prefixo>-<andar>-<ponto>.png.

const POINTS: Array[String] = ["chegada", "meio", "pedras", "saida", "aberta"]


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
	GameState.set_cave_floor(int(args[1]))
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.CAVE_ID, &"default")
	await _frames(4)
	var cave := regions.get_current_instance() as CaveFloor
	cave.build(int(args[1]), int(args[2]))
	cave.apply_camera_limits(root.get_camera_2d())
	regions.get_player().get_node("Sprite").call("set_facing", Vector2.UP)
	for point: String in (POINTS if args.size() < 4 else Array(args.slice(3))):
		regions.get_player().global_position = _place(cave, point)
		if point == "aberta":
			cave.reveal_key(Vector2.ZERO).pick()
		await _frames(40)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s-%s.png" % [args[0], args[1], point])
	quit()


func _place(cave: CaveFloor, point: String) -> Vector2:
	var layout := cave.get_layout()
	match point:
		"chegada":
			return layout["spawn"]
		"saida", "aberta":
			return layout["exit"] + Vector2(0, 14)
		"pedras":
			for rock: Dictionary in layout["rocks"]:
				if StringName(rock["ore"]) != &"" and int(rock["row"]) >= 4:
					return rock["pos"] + Vector2(0, 14)
	return (layout["spawn"] as Vector2).lerp(layout["exit"], 0.55)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
