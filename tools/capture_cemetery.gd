extends SceneTree
## Fotos do cemiterio (2026-12-27): passeio, arbustos, cripta, trilha da praia, mapa e batalha.
##   godot --path . --script res://tools/capture_cemetery.gd -- <prefixo de saida>

const SPOTS := {"entrada": Vector2(512, 768), "praca": Vector2(512, 480), "cripta": Vector2(512, 216),
	"arbustos": Vector2(176, 226), "covas": Vector2(300, 260), "mausoleu": Vector2(850, 290), "leste": Vector2(700, 600)}

var _prefix := ""


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [_prefix, title])


func _run() -> void:
	_prefix = OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 20:
		await physics_frame
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.BEACH_ID, &"from_cemetery")
	await create_timer(0.8).timeout
	await _shot("trilha-da-praia")
	regions.change_region(RegionCatalog.CEMETERY_ID, &"from_beach")
	await create_timer(0.8).timeout
	(regions.get_current_instance().get_node("GrassEncounters") as GrassEncounter).set("encounter_chance", 0.0)
	var player := get_first_node_in_group(&"player") as Node2D
	for title: String in SPOTS:
		player.global_position = SPOTS[title]
		await create_timer(0.5).timeout
		await _shot(title)
	var ui := main.get("_ui") as Node
	ui.call("open_map_panel")
	await create_timer(0.3).timeout
	await _shot("mapa")
	(ui.call("get_map_panel").call("show_region", RegionCatalog.CEMETERY_ID))
	await create_timer(0.3).timeout
	await _shot("mapa-perto")
	ui.call("get_map_panel").call("close")
	await create_timer(0.2).timeout
	main.call("_on_wild_encounter_requested", MonsterCatalog.SPECTRION_ID)
	await create_timer(3.2).timeout
	await _shot("batalha")
	quit()
