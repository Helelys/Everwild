extends SceneTree
## Capturas da HUD e do capim alto na partida real. Executar SEM --headless:
##   godot --path . --script res://tools/capture_hud_grass.gd -- <prefixo>
## Grava em production/qa/evidence/<prefixo>_hud_farm.png, _hud_forest.png
## (jogador ao lado do capim, com aviso de recompensa) e _grass_zoom.png.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const PATCH_CELL := Vector2i(30, 27)
const TILE := 16.0

var _prefix := "atual"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_prefix = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions = main.get_node("Regions")
	var ui = main.get_node("GameUI")
	var hud = ui.get_node("HUD")
	hud.show_coins(1250)
	hud.show_souls(2, 5)
	await _frames(4)
	await _capture("hud_farm")
	regions.change_region(RegionCatalog.FOREST_ID)
	await _physics(8)
	var forest = regions.get_current_instance()
	var grass = forest.get_node("GrassEncounters")
	grass.encounter_chance = 0.0
	var player = regions.get_player()
	player.global_position = Vector2(PATCH_CELL) * TILE + Vector2(TILE, TILE) * 0.5 + Vector2(-8, 0)
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	hud.show_notice("Vitoria! +12 moedas e 1 alma de Zarveth")
	await _physics(6)
	await _capture("hud_forest")
	if camera != null:
		var zoom_before: Vector2 = camera.zoom
		camera.zoom = zoom_before * 2.0
		camera.reset_smoothing()
		await _frames(4)
		await _capture("grass_zoom")
	quit(0)


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path: String = OUT_DIR + _prefix + "_" + name + ".png"
	img.save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
