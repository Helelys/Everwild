extends SceneTree
## Capturas das conquistas. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_achievements.gd
## Grava em production/qa/evidence/conquistas_*.png: o aviso dourado ao
## receber o primeiro Lumon e a aba de conquistas com algumas desbloqueadas.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions = main.get_node("Regions")
	var ui = main.get_node("GameUI")
	var player = regions.get_player()
	regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _settle(player)
	ui.open_monster_selection()
	var selection = ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _physics(12)
	await _capture("conquistas_aviso")
	for id: StringName in [&"first_totem", &"totem_keeper", &"first_harvest", &"first_sale", &"first_victory"]:
		Achievements.unlock(id)
	ui.open_achievements_panel()
	await _physics(6)
	await _capture("conquistas_aba")
	Achievements.reset()
	GameState.clear_selection()
	main.queue_free()
	quit(0)


func _face(player: Node, facing: Vector2) -> void:
	var animator = player.get_node_or_null("Sprite")
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", facing)


func _settle(player: Node) -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	await _physics(3)
	if camera != null:
		camera.reset_smoothing()
	await _physics(5)


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = OUT_DIR + name + ".png"
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
