extends SceneTree
## Andares inteiros da caverna, claros e de longe, para conferir a forma:
##   godot --path . --script res://tools/capture_cave_map.gd -- <prefixo> <andar:semente[:planta[:e]]> [...]

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.reset_progress()
	var view := SubViewport.new()
	view.size = Vector2i(1200, 800)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var cave := (load("res://scenes/world/regions/cave.tscn") as PackedScene).instantiate() as CaveFloor
	view.add_child(cave)
	var camera := Camera2D.new()
	view.add_child(camera)
	for i in range(1, args.size()):
		var spec := args[i].split(":")
		if spec.size() > 2:
			cave.show_layout(CaveLayout.build(StringName(spec[2]), spec.size() > 3, int(spec[0]), int(spec[1]), CaveFloor.CONFIG))
		else:
			cave.build(int(spec[0]), int(spec[1]))
		var size := Vector2(cave.get_layout()["size"] * 16)
		camera.position = size * 0.5
		camera.zoom = Vector2.ONE * minf(1200.0 / size.x, 800.0 / size.y)
		camera.make_current()
		for n in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_png("%s-%s.png" % [args[0], "-".join(spec)])
	quit()
