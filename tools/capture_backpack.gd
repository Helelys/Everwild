extends SceneTree
## Capturas da mochila, da tela de monstros e da noite na partida real.
## Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_backpack.gd
## Grava em production/qa/evidence/mochila_*.png: a mochila com pilhas (99 + 21
## cenouras) e o detalhe de um item, a tela de monstros com 3 capturados e a
## ficha do primeiro, a tela de monstros vazia e a fazenda as 22:00.

const ItemData = preload("res://scripts/inventory/item_data.gd")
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
	await _physics(10)
	var regions = main.get_node("Regions")
	var ui = main.get_node("GameUI")
	var clock: DayClock = main.call("get_day_clock")
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	var player = regions.get_player()
	player.global_position += Vector2(0, 40)
	_snap(player)
	await _physics(6)

	ui.toggle_soul_panel()
	await _frames(4)
	await _capture("monstros_vazio")
	ui.close_soul_panel()

	var bag: Inventory = main.get("_inventory")
	bag.add_item(ItemData.CARROT, 120)
	for id: StringName in [MonsterCatalog.NERITH_ID, MonsterCatalog.SYLVARN_ID, MonsterCatalog.ZARVETH_ID]:
		GameState.get_soul_inventory().add_soul(id)
	clock.set_time(3, 13 * 60)
	await _physics(4)
	ui.toggle_inventory()
	await _frames(4)
	var panel = ui.get_node("InventoryPanel")
	panel.call("_show_detail", 0)
	await _frames(2)
	await _capture("mochila")

	ui.toggle_soul_panel()
	await _frames(4)
	await _capture("monstros")
	ui.get_soul_panel().select_slot(2)
	await _frames(3)
	await _capture("monstros_ficha_zarveth")
	ui.close_panels()

	clock.set_time(3, 22 * 60)
	await _physics(6)
	await _capture("noite_2200")
	quit(0)


func _snap(player: Node) -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path: String = OUT_DIR + "mochila_" + name + ".png"
	img.save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
