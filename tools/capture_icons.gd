extends SceneTree
## Fotos dos icones na mochila, na venda, na cozinha e no chao. SEM --headless:
##   godot --path . --script res://tools/capture_icons.gd -- <prefixo>

const ItemData := preload("res://scripts/inventory/item_data.gd")
const BAG: Array[StringName] = [&"axe", &"pickaxe", &"hoe", &"sickle", &"watering_can", &"fishing_rod", &"potion", &"carrot_seeds",
	&"sprinkler_copper", &"feed", &"carrot", &"potato_silver", &"strawberry_gold", &"tomato", &"corn", &"pumpkin", &"grape", &"eggplant",
	&"golden_koi", &"tuna", &"lionfish", &"squid", &"fruit_salad", &"carrot_cake", &"fish_stew", &"wood", &"emerald_ore", &"chest_wood",
	&"armchair_red", &"coconut"]


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String) -> void:
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [OS.get_cmdline_user_args()[0], title])


func _run() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(&"varkhan")
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await create_timer(0.5).timeout
	var inventory := main.get_node("Inventory") as Inventory
	for id in BAG:
		inventory.add_item(id, 1 if ItemData.max_stack(id) == 1 else 7)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await create_timer(0.3).timeout
	var ui := main.get_node("GameUI")
	ui.toggle_inventory()
	await _shot("mochila")
	ui.close_panels()
	var stock: Array[StringName] = [&"carrot_seeds", &"potato_seeds", &"strawberry_seeds", &"fertilizer_rich", &"potion", &"feed"]
	ui.open_shop_panel("Venda do Lauro", stock)
	await _shot("venda")
	ui.close_panels()
	ui.open_craft_panel()
	await _shot("bancada")
	ui.close_panels()
	var player := regions.get_player()
	var ids: Array[StringName] = [&"wood", &"stone", &"carrot", &"copper_ore", &"strawberry", &"sardine"]
	for i in ids.size():
		var drop := ItemDrop.new()
		player.get_parent().add_child(drop)
		var at := player.position + Vector2(-60 + i * 24, 34)
		drop.setup(ids[i], null, player, null, at, at)
	await _shot("chao")
	quit()
