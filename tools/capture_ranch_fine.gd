extends SceneTree
## Fotos do Haxe e da Terrabell andando no mapa e do painel do fazendeiro (com janela):
##   godot --path . --script res://tools/capture_ranch_fine.gd -- <prefixo de saida>
## Grava <prefixo>-coop.png, -barn.png, -cercado.png e -painel.png.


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
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	for house: StringName in Ranch.HOUSES:
		Ranch._change(house, "lumons", 3)
		regions.change_region(house, &"")
		await _shot("%s-%s.png" % [prefix, house])
	regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _frames(8)
	var yard := regions.get_current_instance().get_node("Entities/RancherYard") as Node2D
	regions.get_player().global_position = yard.global_position + Vector2(0, 40)
	await _shot(prefix + "-cercado.png")
	(main.get_node("GameUI").find_child("RancherPanel", true, false) as Control).call("open", "Fazendeiro")
	await _shot(prefix + "-painel.png")
	quit()


func _shot(path: String) -> void:
	await _frames(70)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
