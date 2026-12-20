extends SceneTree
## Capturas da primeira missao. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_quest.gd
## Grava em production/qa/evidence/missao_*.png: o inicio na cabana com a
## placa da missao, o centro de pesquisa na cidade, a Professora Iara, a
## conversa, a escolha do inicial aberta por ela e a missao cumprida.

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
	await _settle(player)
	await _capture("missao_inicio_cabana")

	regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _settle(player)
	player.global_position = Vector2(600, 520)
	_face(player, Vector2.UP)
	await _settle(player)
	await _capture("missao_centro_pesquisa")

	regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _settle(player)
	var iara = regions.get_current_instance().find_child("Npc_Iara", true, false)
	player.global_position = iara.global_position + Vector2(0, 40)
	_face(player, Vector2.UP)
	await _settle(player)
	await _capture("missao_interior")
	iara.talk()
	await _physics(60)
	await _capture("missao_conversa")
	var box = ui.get_dialog_box()
	while box.is_open():
		box.advance()
		box.advance()
		await _physics(2)
	await _physics(6)
	await _capture("missao_escolha")
	var selection = ui.get_monster_selection()
	selection.select_option(MonsterCatalog.SYLVARN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _physics(10)
	await _capture("missao_cumprida")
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
