extends SceneTree
## Capturas da cidade. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_town.gd
## Grava em production/qa/evidence/cidade_*.png: a rua (oeste, praca e leste),
## a venda, o hospital, uma casa, a conversa com um morador, o painel da venda,
## o hospital curando e a passagem sul da fazenda para a floresta.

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
	ui.open_monster_selection()  # sem Lumon, a selecao so abre pela pesquisadora
	var selection = ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _physics(6)
	main.get_node("Economy").add_coins(200)
	var player = regions.get_player()

	regions.change_region(RegionCatalog.FARM_ID, &"from_forest")
	await _settle(player)
	await _capture("cidade_fazenda_passagem_sul")

	regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _settle(player)
	await _capture("cidade_entrada")
	for spot in [[Vector2(300, 260), "cidade_venda_hospital"], [Vector2(420, 380), "cidade_praca"],
			[Vector2(620, 300), "cidade_leste"]]:
		player.global_position = spot[0]
		await _settle(player)
		await _capture(spot[1])

	# Venda: conversa e painel.
	regions.change_region(&"shop", &"from_town")
	await _settle(player)
	var lauro = regions.get_current_instance().find_child("Npc_Lauro", true, false)
	player.global_position = lauro.global_position + Vector2(0, 40)
	_face(player, Vector2.UP)
	await _settle(player)
	await _capture("cidade_venda_interior")
	lauro.talk()
	await _physics(40)
	await _capture("cidade_conversa")
	var box = ui.get_dialog_box()
	while box.is_open():
		box.advance()
		box.advance()
		await _physics(2)
	await _physics(3)
	ui.get_shop_panel().buy(&"carrot_seeds", 5)
	await _physics(3)
	await _capture("cidade_venda_painel")
	ui.get_shop_panel().close()
	await _physics(2)

	# Hospital: monstro machucado e cura.
	GameState.set_monster_hp(4)
	regions.change_region(&"hospital", &"from_town")
	await _settle(player)
	var clara = regions.get_current_instance().find_child("Npc_Clara", true, false)
	player.global_position = clara.global_position + Vector2(0, 40)
	_face(player, Vector2.UP)
	await _settle(player)
	await _capture("cidade_hospital_interior")
	clara.talk()
	await _physics(4)
	while box.is_open():
		box.advance()
		box.advance()
		await _physics(2)
	await _physics(3)
	await _capture("cidade_hospital_painel")
	ui.get_shop_panel().heal()
	await _physics(3)
	await _capture("cidade_hospital_curado")
	ui.get_shop_panel().close()
	await _physics(2)

	regions.change_region(&"house_a", &"from_town")
	await _settle(player)
	await _capture("cidade_casa_interior")

	# Tela de monstros: vida do parceiro e "Usar pocao".
	GameState.set_monster_hp(9)
	main.get_node("Inventory").add_item(&"potion", 3)
	ui.open_soul_panel()
	await _physics(4)
	await _capture("cidade_monstros_pocao")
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
