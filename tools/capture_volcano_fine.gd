extends SceneTree
## Fotos do vulcao em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_volcano_fine.gd -- <prefixo> <dia|noite> [pontos...]
## Grava <prefixo>-<ponto>-<dia|noite>.png (sem lista de pontos, todos).

const SPOTS := {"chegada": Vector2(512, 574), "cratera": Vector2(512, 330), "cascata": Vector2(690, 178), "lago": Vector2(330, 480),
	"capim": Vector2(150, 520), "crista": Vector2(900, 190)}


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
	regions.change_region(RegionCatalog.VOLCANO_ID, &"from_cave")
	await _frames(4)
	for spot: String in (SPOTS.keys() if args.size() < 3 else Array(args.slice(2))):
		regions.get_player().global_position = SPOTS[spot]
		await _frames(40)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s-%s.png" % [args[0], spot, args[1]])
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame
