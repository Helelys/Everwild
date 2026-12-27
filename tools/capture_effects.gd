extends SceneTree
## Fotos dos efeitos em pixel fino: golpes de cada elemento, ferramentas e pesca (com janela).
##   godot --path . --script res://tools/capture_effects.gd -- <prefixo de saida>

const ELEMENTS := {"normal": MonsterData.Element.NORMAL, "fogo": MonsterData.Element.FIRE, "agua": MonsterData.Element.WATER,
	"grama": MonsterData.Element.GRASS, "pedra": MonsterData.Element.STONE,
	"fantasma": MonsterData.Element.GHOST, "dark": MonsterData.Element.DARK}
const TOOLS: Array[StringName] = [ToolFx.KIND_WOOD, ToolFx.KIND_STONE, ToolFx.KIND_DIRT, ToolFx.KIND_LEAF, ToolFx.KIND_WATER]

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
	GameState.confirm_monster_selection(MonsterCatalog.AQUARION_ID)
	var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.ROKTHAR_ID)
	root.add_child(battle)
	await create_timer(1.6).timeout
	var fx := battle.call("get_fx") as BattleFx
	fx.set_process(false)
	var from := Vector2(260, 190)
	var to := Vector2(405, 125)
	for key: String in ELEMENTS:
		fx.shoot(from, to, ELEMENTS[key], 0.32)
		for i in 3:
			fx.call("_process", 0.02)
		fx.burst(to, ELEMENTS[key], 24, 1.0)
		for i in 5:
			fx.call("_process", 0.02)
		await _shot("golpe-" + key)
		for i in 60:
			fx.call("_process", 0.05)
	fx.dust(Vector2(405, 170), 26)
	fx.ring(Vector2(235, 185), Color.WHITE, 44.0)
	fx.aura(Vector2(405, 130), [Color.PALE_GREEN, Color.WHITE])
	for i in 8:
		fx.call("_process", 0.02)
	await _shot("golpe-apoio")
	battle.queue_free()
	await process_frame
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await process_frame
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	regions.get_player().global_position = Vector2(300, 540)
	await create_timer(0.8).timeout
	for i in TOOLS.size():
		var spark := ToolFx.spawn(regions.get_current_instance(), Vector2(220 + i * 40, 510), TOOLS[i])
		spark.set_process(false)
		for n in 8:
			spark.call("_process", 0.02)
	await _shot("ferramentas")
	regions.get_player().global_position = Vector2(536, 660)
	await create_timer(0.8).timeout
	await _fish(main, regions.get_player())
	quit()


func _fish(main: Node, player: Node2D) -> void:
	var fishing := main.get("_fishing") as Fishing
	fishing.set("_can_fish", func() -> bool: return true)
	fishing.cast(player, Vector2.UP, player.global_position + Vector2(0, -34), [], 1)
	await create_timer(0.9).timeout
	await _shot("pesca-1")
	fishing.time_left = 0.0
	await create_timer(0.2).timeout
	await _shot("pesca-2")
	fishing.stop()
	fishing.cast(player, Vector2.LEFT, player.global_position + Vector2(-40, 2), [], 1)
	await create_timer(0.9).timeout
	await _shot("pesca-3")
