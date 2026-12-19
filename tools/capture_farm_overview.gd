extends SceneTree
## Foto do mapa inteiro da fazenda (960x672) para conferencia.
##   godot --path . --script res://tools/capture_farm_overview.gd -- <saida.png>
## Precisa de janela (sem --headless).

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if not args.is_empty() else "res://production/qa/evidence/fazenda_v2_mapa.png"
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 672)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(vp)
	var world := (load("res://scenes/world/demo_world.tscn") as PackedScene).instantiate() as Node2D
	vp.add_child(world)
	for c in world.find_children("*", "Camera2D", true, false):
		(c as Camera2D).enabled = false
	var cam := Camera2D.new()
	cam.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	vp.add_child(cam)
	cam.make_current()
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(out))
	print("Captura: ", out)
	quit()
