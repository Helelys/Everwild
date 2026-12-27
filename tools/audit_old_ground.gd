extends SceneTree
## O chao-molde antigo (TileMapLayer "Ground") aparece em algum canto? Pinta-o de
## magenta, afasta a camera e conta os pixels magenta de cada regiao; depois tira a
## tinta e diz que cores o jogador ve ali (uma so' = fundo liso, sem desenho antigo).
## Com janela: godot --path . --script res://tools/audit_old_ground.gd


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	(main.get_node("GameUI") as CanvasLayer).visible = false
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = "shader_type canvas_item; void fragment() { COLOR = vec4(1.0, 0.0, 1.0, COLOR.a); }"
	for data in RegionCatalog.build_all():
		regions.change_region(data.id, &"")
		await process_frame
		var region := regions.get_current_instance()
		var ground := region.get_node_or_null("Ground") as TileMapLayer
		if ground == null or not ground.visible:
			print("%s: sem chão-molde à vista" % data.id)
			continue
		ground.material = paint
		var used := Rect2(ground.get_used_rect())
		var tile := Vector2(ground.tile_set.tile_size)
		var area := Rect2(used.position * tile, used.size * tile)
		var camera := Camera2D.new()
		region.add_child(camera)
		camera.zoom = Vector2.ONE * minf(640.0 / area.size.x, 360.0 / area.size.y)
		camera.position = area.get_center()
		camera.make_current()
		for i in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var hits := 0
		var spots: Array[Vector2i] = []
		for y in range(0, img.get_height(), 2):
			for x in range(0, img.get_width(), 2):
				var c := img.get_pixel(x, y)
				if c.r > 0.75 and c.b > 0.75 and c.g < 0.25:
					hits += 1
					spots.append(Vector2i(x, y))
		var colors := {}
		if hits > 0:
			ground.material = null
			await process_frame
			await RenderingServer.frame_post_draw
			img = root.get_texture().get_image()
			for at in spots:
				var html := img.get_pixelv(at).to_html(false)
				colors[html] = int(colors.get(html, 0)) + 1
		print("%s: %d pontos do chão antigo, %d cores %s" % [data.id, hits, colors.size(), str(colors).left(160)])
	quit()
