extends SceneTree
## Fotos das batalhas ao longo do dia (com janela):
##   godot --path . --script res://tools/capture_battle_night.gd -- <prefixo de saida>

const SHOTS := [["floresta-dia", &"forest", 720], ["floresta-tarde", &"forest", 1110], ["floresta-noite", &"forest", 1320],
	["praia-noite", &"beach", 1320], ["vulcao-noite", &"volcano", 1320], ["floresta-amanhecer", &"forest", 390]]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var config := load("res://assets/data/day_cycle.tres") as DayCycleConfig
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var clock := DayClock.new()
	for shot: Array in SHOTS:
		clock.set_time(1, shot[2])
		var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
		battle.set("opponent_id", MonsterCatalog.MORVANE_ID)
		battle.set("field_style", shot[1])
		battle.set("light", BattleLight.at(clock.current_tint(), config, shot[1]))
		root.add_child(battle)
		await create_timer(1.6).timeout
		var fx := battle.call("get_fx") as BattleFx
		fx.set_process(false)
		fx.shoot(Vector2(260, 190), Vector2(405, 125), MonsterData.Element.FIRE, 0.32)
		for i in 8:
			fx.call("_process", 0.02)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [OS.get_cmdline_user_args()[0], shot[0]])
		battle.queue_free()
		await process_frame
	clock.free()
	quit()
