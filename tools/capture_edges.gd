extends SceneTree
## Capturas das saidas de borda (sem porteiras). Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_edges.gd
## Grava em production/qa/evidence/bordas_*.png.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const SPOTS: Array = [
	[&"farm", Vector2(904, 352), Vector2.RIGHT, "bordas_fazenda_leste_cidade"],
	[&"farm", Vector2(512, 624), Vector2.DOWN, "bordas_fazenda_sul_floresta"],
	[&"town", Vector2(56, 352), Vector2.LEFT, "bordas_cidade_oeste_fazenda"],
	[&"forest", Vector2(56, 560), Vector2.LEFT, "bordas_floresta_oeste_fazenda"],
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions = main.get_node("Regions")
	var player = regions.get_player()
	for spot: Array in SPOTS:
		regions.change_region(spot[0], &"default")
		await _physics(3)
		player.global_position = spot[1]
		_face(player, spot[2])
		await _settle(player)
		await _capture(spot[3])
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
