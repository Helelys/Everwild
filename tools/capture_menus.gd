extends SceneTree
## Fotos de todos os menus. Executar SEM --headless:
##   godot --path . --script res://tools/capture_menus.gd -- <prefixo>

const ItemData := preload("res://scripts/inventory/item_data.gd")
const STOCK: Array[StringName] = [&"carrot_seeds", &"potato_seeds", &"strawberry_seeds", &"fertilizer_rich", &"potion", &"feed"]
const BAG: Array[StringName] = [&"axe", &"pickaxe", &"hoe", &"sickle", &"watering_can", &"fishing_rod", &"potion", &"carrot_seeds",
	&"carrot", &"potato_silver", &"strawberry_gold", &"tomato", &"golden_koi", &"fruit_salad", &"wood", &"stone", &"chest_wood"]

var _ui: Node


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String, close: bool = true) -> void:
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [OS.get_cmdline_user_args()[0], title])
	if close:
		_ui.close_panels()
		await process_frame


func _run() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(&"varkhan")
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await create_timer(0.5).timeout
	var inventory := main.get_node("Inventory") as Inventory
	for id in BAG:
		inventory.add_item(id, 1 if ItemData.max_stack(id) == 1 else 7)
	(main.get_node("Regions") as RegionManager).change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await create_timer(0.3).timeout
	_ui = main.get_node("GameUI")
	await _shot("00-jogo")
	_ui.toggle_inventory()
	await _shot("01-mochila")
	_ui.open_soul_panel()
	await _shot("02-lumons")
	_ui.open_lumonario_panel()
	await _shot("03-lumonario")
	_ui.open_achievements_panel()
	await _shot("04-conquistas")
	_ui.open_craft_panel()
	await _shot("05-craft")
	_ui.open_system_panel()
	await _shot("06-menu")
	_ui.open_shop_panel("Venda do Lauro", STOCK)
	await _shot("07-venda")
	_ui.open_smith_panel("Ferraria")
	await _shot("08-ferreiro")
	_ui.open_projects_panel()
	await _shot("09-quadro")
	_ui.open_diary_panel()
	await _shot("10-diario")
	_ui.open_map_panel()
	await _shot("11-mapa")
	_ui.open_cook_panel(true)
	await _shot("12-cozinha")
	_ui.open_sell_panel()
	await _shot("13-caixa")
	_ui.open_computer_panel()
	await _shot("14-computador")
	_ui.open_dialog("Seu Lauro", PackedStringArray(["Bom dia! Chegaram sementes novas."]))
	await create_timer(0.8).timeout
	await _shot("15-conversa")
	_ui.open_recipe_panel("Taverna", 1)
	await _shot("16-receitas")
	(_ui.find_child("DialogBox", true, false) as Control).call("close")
	var chest := (load("res://scenes/objects/chest.tscn") as PackedScene).instantiate() as Chest
	chest.global_position = (get_first_node_in_group("player") as Node2D).global_position + Vector2(20, 0)
	main.add_child(chest)
	chest.storage.add_item(&"wood", 12)
	_ui.open_chest_panel(chest)
	await _shot("17-bau")
	_ui.show_achievement(&"first_harvest")
	_ui.open_confirm("Dormir", "Quer dormir até amanhã?")
	await _shot("18-confirmar")
	var options := (load("res://scripts/ui/options_menu.gd") as GDScript).new() as Control
	_ui.add_child(options)
	options.call("open")
	await _shot("19-opcoes")
	options.queue_free()
	_ui.open_monster_selection()
	await _shot("20-escolha", false)
	quit()
