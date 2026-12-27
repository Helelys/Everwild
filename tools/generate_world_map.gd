extends SceneTree
## Desenha as regioes abertas para o mapa do vale (WorldMap): fotografa cada
## cena do jogo inteira e salva reduzida em res://art/map/. Rode de novo quando
## o cenario de uma regiao mudar. Precisa de janela (sem --headless):
##   godot --path . --script res://tools/generate_world_map.gd -- [regioes, ex.: farm town]
## Sem nomes, refaz todas.

const OUT := "res://art/map/%s.png"
const OUT_SMALL := "res://art/map/%s_small.png"
## O desenho guarda 2 pixels por pixel da tela, como a arte em pixel fino.
const DENSITY := 2
## Somem da foto: gente, bichos e itens mudam de lugar.
const HIDDEN_GROUPS: Array[StringName] = [&"npcs", &"player"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/map"))
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	(main.get_node("DayTint") as CanvasItem).visible = false
	var regions := main.get_node("Regions") as RegionManager
	var camera := SubViewport.new()
	camera.world_2d = root.world_2d
	camera.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(camera)
	var only := OS.get_cmdline_user_args()
	for id: StringName in WorldMap.AREAS:
		if not only.is_empty() and String(id) not in only:
			continue
		regions.change_region(id, &"default")
		var region := regions.get_current_instance() as RegionBase
		var rect := region.get_map_rect()
		camera.size = Vector2i(rect.size) * DENSITY
		camera.canvas_transform = Transform2D(0.0, Vector2.ONE * DENSITY, 0.0, (-region.global_position - rect.position) * DENSITY)
		for i in 6:
			await process_frame
		for group in HIDDEN_GROUPS:
			for node in get_nodes_in_group(group):
				(node as CanvasItem).visible = false
		var fog := region.get_node_or_null(^"Fog") as CanvasItem # a nevoa do cemiterio esconderia o desenho
		if fog != null:
			fog.visible = false
		await process_frame
		await RenderingServer.frame_post_draw
		var photo := camera.get_texture().get_image()
		photo.convert(Image.FORMAT_RGB8)
		_save(photo, WorldMap.detail_size(rect.size), OUT % id)
		_save(photo, WorldMap.valley_rect(id).size, OUT_SMALL % id)
	quit()


func _save(photo: Image, size: Vector2, path: String) -> void:
	var copy := photo.duplicate() as Image
	copy.resize(int(size.x) * DENSITY, int(size.y) * DENSITY, Image.INTERPOLATE_LANCZOS)
	copy.save_png(path)
	print("mapa: ", path, " ", copy.get_size())
