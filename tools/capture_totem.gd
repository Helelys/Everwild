extends SceneTree
## Capturas do totem de plantacao. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_totem.gd
## Grava em production/qa/evidence/totem_*.png: a mesa da cabana com os itens,
## a mochila com o botao Usar, o campo 3x3 recem-fincado, o campo cuidado por
## uma criatura de Agua e o painel do totem.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const STAND_CELL := Vector2i(33, 23)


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
	# partida nova: comeca na cabana; escolhe o inicial pela tela de selecao
	ui.open_monster_selection()  # sem Lumon, a selecao so abre pela pesquisadora
	var selection = ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _physics(6)
	var player = regions.get_player()
	var cabin = regions.get_instance(RegionCatalog.CABIN_ID)
	for i in 120:
		if cabin != null:
			break
		await _physics(1)
		cabin = regions.get_instance(RegionCatalog.CABIN_ID)
		if cabin == null:
			cabin = regions.get_current_instance()
	if cabin == null:
		push_error("cabana não carregou")
		quit(1)
		return
	var pickup = cabin.find_child("TablePickup", true, false)
	player.global_position = pickup.global_position + Vector2(0, 22)
	_face(player, Vector2.UP)
	await _settle(player)
	await _capture("totem_mesa")
	main.call("_on_pickup_requested", pickup)
	var panel = ui.get_inventory_panel()
	panel.open()
	panel.select_slot(1)
	await _physics(3)
	await _capture("totem_mochila_usar")
	panel.close()
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(3)
	player.global_position = Vector2(STAND_CELL * 16) + Vector2(8, 8)
	_face(player, Vector2.DOWN)
	await _physics(3)
	var totem = main.call("place_totem").get("totem")
	await _settle(player)
	await _capture("totem_campo_arado")
	GameState.get_soul_inventory().add_soul(MonsterCatalog.NERITH_ID)
	totem.insert_soul(MonsterCatalog.NERITH_ID)
	var inventory = main.get_node("Inventory")
	inventory.add_item(&"carrot_seeds", 20)
	player.global_position = totem.global_position + Vector2(0, -18)
	_face(player, Vector2.DOWN)
	await _settle(player)
	ui.open_totem_panel(totem)
	ui.get_totem_panel().store_seeds()
	await _physics(3)
	await _capture("totem_painel")
	ui.close_totem_panel()
	for night in 2:
		for plot in totem.get_plots():
			plot.advance_day()
		totem.advance_day()
	await _physics(3)
	await _capture("totem_campo_nerith")
	quit(0)


func _face(player: Node, facing: Vector2) -> void:
	var animator = player.get_node_or_null("Sprite")
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", facing)


func _settle(player: Node) -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	await _physics(2)
	if camera != null:
		camera.reset_smoothing()
	await _physics(4)


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = OUT_DIR + name + ".png"
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
