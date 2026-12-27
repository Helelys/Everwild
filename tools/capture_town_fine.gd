extends SceneTree
## Fotos da vila em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_town_fine.gd -- <prefixo de saida>
## Grava <prefixo>-praca, -venda, -ferraria, -moveis, -taverna, -marcenaria, -pesquisa,
## -casas, -poco, -outono, -festival, -obras, -estufa e -noite (.png), e escreve os ms por quadro.

const SPOTS := {"praca": Vector2(480, 420), "venda": Vector2(330, 290), "hospital": Vector2(540, 250), "ferraria": Vector2(850, 340),
	"moveis": Vector2(700, 290), "taverna": Vector2(420, 610), "marcenaria": Vector2(640, 610), "pesquisa": Vector2(820, 580),
	"casas": Vector2(200, 610), "rosa": Vector2(170, 250), "poco": Vector2(430, 680)}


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
	var clock := main.get_node("DayClock") as Node
	clock.call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _frames(20)
	var town := regions.get_current_instance() as RegionBase
	for key: String in SPOTS:
		regions.get_player().global_position = SPOTS[key]
		await _shot("%s-%s.png" % [prefix, key])
	var start := Time.get_ticks_usec()
	await _frames(120)
	print("ms por quadro: %.2f" % ((Time.get_ticks_usec() - start) / 120000.0))
	regions.get_player().global_position = SPOTS["rosa"]
	SeasonalTrees.apply(town, Season.AUTUMN)
	await _shot(prefix + "-outono.png")
	SeasonalTrees.apply(town, Season.SPRING)
	for stage: VillageProjects.Stage in [VillageProjects.Stage.BUILDING, VillageProjects.Stage.DONE]:
		for id: StringName in [VillageProjects.GREENHOUSE, VillageProjects.RESEARCH, VillageProjects.FESTIVAL]:
			GameState.set_village_project(id, {"stage": stage})
		VillageYard.refresh(town, RegionCatalog.TOWN_ID)
		regions.get_player().global_position = Vector2(800, 690)
		await _shot(prefix + ("-obras.png" if stage == VillageProjects.Stage.BUILDING else "-estufa.png"))
	regions.get_player().global_position = Vector2(500, 330)
	await _shot(prefix + "-festival.png")
	regions.get_player().global_position = Vector2(540, 470)
	await _shot(prefix + "-arco.png")
	clock.call("set_time", 1, 1200)
	regions.get_player().global_position = SPOTS["praca"]
	await _shot(prefix + "-noite.png")
	quit()


func _shot(path: String) -> void:
	await _frames(45)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
