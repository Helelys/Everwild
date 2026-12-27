extends SceneTree
## Fotos da floresta em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_forest_fine.gd -- <prefixo de saida>
## Grava <prefixo>-entrada.png, -trilha.png, -mato.png, -lago.png, -tiao.png,
## -altar.png, -pagina.png, -musgo.png, -outono.png e -noite.png, e escreve os quadros por segundo.

const SPOTS := {"entrada": Vector2(60, 560), "trilha": Vector2(300, 540), "mato": Vector2(488, 440), "lago": Vector2(536, 660),
	"altar": Vector2(1000, 226), "pagina": Vector2(392, 712), "musgo": Vector2(230, 640)}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var prefix := OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	while MainQuest.step() != MainQuest.Step.PAGE:
		MainQuest.advance()
	var clock := main.get_node("DayClock") as Node
	clock.call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _frames(8)
	var forest := regions.get_current_instance() as RegionBase
	(forest.get_node("GrassEncounters") as Node).set("encounter_chance", 0.0)
	var spots := SPOTS.duplicate()
	spots["tiao"] = (forest.get_node("Entities/RancherYard") as Node2D).global_position + Vector2(0, 40)
	for key: String in spots:
		regions.get_player().global_position = spots[key]
		await _shot("%s-%s.png" % [prefix, key])
	print("quadros por segundo: ", Engine.get_frames_per_second())
	regions.get_player().global_position = SPOTS["trilha"]
	SeasonalTrees.apply(forest, Season.AUTUMN)
	await _shot(prefix + "-outono.png")
	SeasonalTrees.apply(forest, Season.SPRING)
	clock.call("set_time", 1, 1320)
	regions.get_player().global_position = SPOTS["lago"]
	await _shot(prefix + "-noite.png")
	quit()


func _shot(path: String) -> void:
	await _frames(70)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
