extends SceneTree
## Capturas do corte de arvores e da quebra de pedras. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_gathering.gd
## Grava em production/qa/evidence/coleta_*.png: o machadinho no meio do golpe,
## a madeira caindo, a picareta na pedra e as pedras espalhadas na fazenda.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const CONFIG := preload("res://assets/data/gathering.tres")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions = main.get_node("Regions")
	var player = regions.get_player()
	main.get_node("GameUI").close_panels()
	main.call("set_gather_seed", 7)
	var clock = main.call("get_day_clock")
	clock.minute = 10 * 60
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _settle(player)
	var entities = regions.get_current_instance().get_node(RegionBase.ENTITIES_NODE)
	var tree: Node2D = entities.get_node("Tree_106")
	player.global_position = tree.global_position + Vector2(14, -1)
	_face(player, Vector2.LEFT)
	await _settle(player)
	# Os quatro tempos do golpe, um por captura.
	main.call("use_tool")
	var animator: AnimatedSprite2D = player.get_node("Sprite")
	animator.pause()
	for f in 4:
		animator.frame = f
		await _physics(2)
		await _capture("coleta_machadinho_%d" % f)
	animator.play()
	await create_timer(CONFIG.swing_duration + 0.1, true, true).timeout
	for i in CONFIG.tree_hits - 1:
		main.call("use_tool")
		await create_timer(CONFIG.swing_duration + 0.05, true, true).timeout
	await create_timer(0.3, true, true).timeout
	await _capture("coleta_madeira_no_chao")
	await create_timer(2.0, true, true).timeout
	var stone: Node2D = _open_stone(entities)
	player.global_position = stone.global_position + Vector2(-14, -1)
	_face(player, Vector2.RIGHT)
	await _settle(player)
	main.call("use_tool")
	var anim2: AnimatedSprite2D = player.get_node("Sprite")
	anim2.pause()
	anim2.frame = 1
	await _physics(2)
	await _capture("coleta_picareta_alto")
	anim2.frame = 2
	await _physics(2)
	await _capture("coleta_picareta_golpe")
	anim2.play()
	await create_timer(2.5, true, true).timeout
	main.get_node("GameUI").toggle_inventory()
	await _physics(6)
	await _capture("coleta_mochila")
	main.queue_free()
	quit(0)


## Pedra sem arvore por perto (para a captura nao ficar escondida por copas).
func _open_stone(entities: Node) -> Node2D:
	for child in entities.get_children():
		if not String(child.name).begins_with("Stone_"):
			continue
		var clear := true
		for other in entities.get_children():
			if Gathering.kind_of(other) == Gathering.KIND_WOOD and (other as Node2D).position.distance_to(child.position) < 48.0:
				clear = false
				break
		if clear:
			return child
	return entities.get_node("Stone_001")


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
