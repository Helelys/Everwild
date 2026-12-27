extends SceneTree
## Fotos da praia em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_beach_fine.gd -- <prefixo> <dia|noite> [pontos...]
## Grava <prefixo>-<ponto>-<dia|noite>.png (sem lista de pontos, todos). "vila" = pier do projeto da vila pronto.

const SPOTS := {"cabana": Vector2(120, 545), "poca": Vector2(150, 305), "coqueiros": Vector2(690, 300), "entrada": Vector2(832, 130),
	"placa": Vector2(1010, 180), "mar": Vector2(640, 535), "pier": Vector2(168, 600), "vila": Vector2(536, 560)}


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
	(main.get_node("DayClock") as Node).call("set_time", 2, 1230 if args[1] == "noite" else 660)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.BEACH_ID, &"from_town")
	await _frames(4)
	for spot: String in (SPOTS.keys() if args.size() < 3 else Array(args.slice(2))):
		if spot == "vila":
			for node in regions.get_current_instance().get_children():
				if node.name == &"PierProject":
					node.free()
					break
			VillageYard._build_pier(regions.get_current_instance() as RegionBase, VillageProjects.Stage.DONE)
		regions.get_player().global_position = SPOTS[spot]
		await _frames(40)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s-%s.png" % [args[0], spot, args[1]])
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame
