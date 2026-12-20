extends SceneTree
## Capturas do dia e noite na partida real. Executar SEM --headless:
##   godot --path . --script res://tools/capture_day_night.gd
## Grava em production/qa/evidence/dia_noite_*.png: partida nova dentro da
## cabana (selecao aberta), a cama com o aviso "E Dormir", a fazenda as 9:00,
## 18:30 e 23:00 e o despertar depois de dormir.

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
	await _physics(10)
	var regions = main.get_node("Regions")
	var ui = main.get_node("GameUI")
	var clock: DayClock = main.call("get_day_clock")
	await _frames(6)
	await _capture("01_inicio_cabana_selecao")

	ui.open_monster_selection()  # sem Lumon, a selecao so abre pela pesquisadora

	var selection = ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _physics(6)
	var player = regions.get_player()
	_snap(player)
	await _physics(4)
	await _capture("02_cabana_ao_lado_da_cama")

	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	player = regions.get_player()
	player.global_position += Vector2(0, 40)
	_snap(player)
	for pair in [[9 * 60, "03_fazenda_0900"], [18 * 60 + 30, "04_fazenda_1830"], [23 * 60, "05_fazenda_2300"]]:
		clock.set_time(1, pair[0])
		await _physics(4)
		await _capture(pair[1])

	regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(4)
	main.call("sleep")
	var guard := 0
	while bool(main.call("is_sleeping")) and guard < 600:
		await process_frame
		guard += 1
	await _physics(6)
	await _capture("06_acordou_dia_2")
	quit(0)


func _snap(player: Node) -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path: String = OUT_DIR + "dia_noite_" + name + ".png"
	img.save_png(ProjectSettings.globalize_path(path))
	print("Captura: ", path)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
