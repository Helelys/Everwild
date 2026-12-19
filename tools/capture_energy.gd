extends SceneTree
## Captura da barra de energia na HUD (cheia e em 40%). Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_energy.gd
## Grava em production/qa/evidence/energia_cheia.png e energia_40.png.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions = main.get_node("Regions")
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	var player = regions.get_player()
	player.global_position += Vector2(0, 40)
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	await _physics(6)
	await _capture("energia_cheia")
	(main.call("get_energy") as PlayerEnergy).spend(60)
	await _physics(2)
	await _capture("energia_40")
	quit(0)


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = OUT_DIR + name + ".png"
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
