extends SceneTree
## Validacao da fazenda, fase 4 (2026-12-23): qualidade da colheita, caixa que
## paga de manha com o resumo, adubo e racao nos cochos.
## Uso: godot --headless --path . --script res://tools/validate_stage43.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const PlotScene := preload("res://scenes/farming/plot.tscn")
const CRAFT := preload("res://assets/data/crafting.tres")
const CELL := Vector2i(33, 23)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _economy: Economy
var _inventory: Inventory
var _ui: Node
var _player: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_catalog()
	_check_odds()
	await _check_plot()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_economy = _main.get("_economy")
	_inventory = _main.get("_inventory")
	_ui = _main.get("_ui")
	_player = get_first_node_in_group(&"player") as Node2D
	_check_kitchen()
	_check_craft()
	await _check_field()
	_check_totem()
	await _check_box()
	await _check_feed()
	CropQuality.fixed_roll = -1.0
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	print("--- Catálogo ---")
	var bad: Array[StringName] = []
	var ids := ItemData.item_ids()
	for crop in CropData.ids():
		for quality: StringName in [CropQuality.SILVER, CropQuality.GOLD]:
			var id := CropQuality.item_for(crop, quality)
			var factor := 1.25 if quality == CropQuality.SILVER else 1.5
			if not (id in ids and ItemData.has_item(id) and ItemData.icon(id) != null and CropQuality.base_of(id) == crop
					and ItemData.icon_path(id) != ItemData.icon_path(crop)
					and ItemData.sell_price(id) == roundi(ItemData.sell_price(crop) * factor)):
				bad.append(id)
	_check(bad.is_empty(), "prata e ouro das 12 culturas: ícone próprio e preço +25%% e +50%% %s" % [bad])
	_check(CropData.item_entry(&"wood_gold").is_empty() and not ItemData.has_item(&"wood_gold"), "só colheita tem qualidade")
	_check(CropQuality.base_of(ItemData.WOOD) == ItemData.WOOD, "os outros itens ficam como estão")
	var normal := ItemData.energy_amount(&"carrot")
	_check(ItemData.is_usable(&"carrot_gold") and ItemData.energy_amount(&"carrot_gold") == roundi(normal * 1.5)
		and CookingConfig.shared().heal_of(&"carrot_silver") == roundi(CookingConfig.shared().heal_of(&"carrot") * 1.25),
		"crua, a de qualidade dá mais energia e cura mais")


func _check_odds() -> void:
	print("--- Sorteio ---")
	CropQuality.fixed_roll = -1.0
	var gold_rates := {}
	for soil: StringName in [&"", ItemData.FERTILIZER, ItemData.FERTILIZER_RICH]:
		var counts := {&"": 0, &"silver": 0, &"gold": 0}
		for i in 20000:
			counts[CropQuality.roll(soil)] += 1
		var chance: Vector2 = FarmingConfig.shared().fertilizers.get(soil, FarmingConfig.shared().base_chance)
		gold_rates[soil] = counts[&"gold"]
		_check(absf(counts[&"silver"] / 20000.0 - chance.x) < 0.02 and absf(counts[&"gold"] / 20000.0 - chance.y) < 0.02,
			"'%s': prata %.0f%%, ouro %.0f%%" % [soil, counts[&"silver"] / 200.0, counts[&"gold"] / 200.0])
	_check(gold_rates[&""] < gold_rates[ItemData.FERTILIZER] and gold_rates[ItemData.FERTILIZER] < gold_rates[ItemData.FERTILIZER_RICH],
		"quanto melhor o adubo, mais ouro")


func _check_plot() -> void:
	print("--- Lote ---")
	CropQuality.fixed_roll = 0.0
	var plot := PlotScene.instantiate()
	root.add_child(plot)
	await _wait(1)
	_check(not plot.fertilize(ItemData.FERTILIZER)["performed"], "sem arar, o adubo não vai")
	plot.prepare()
	_check(not plot.fertilize(ItemData.WOOD)["performed"] and plot.fertilizer == &"", "madeira não é adubo")
	_check(plot.fertilize(ItemData.FERTILIZER)["performed"] and (plot.get_node("Fertilizer") as Sprite2D).visible, "na terra arada vai, e aparece")
	_check(not plot.fertilize(ItemData.FERTILIZER_RICH)["performed"], "um adubo por vez")
	plot.plant(&"carrot")
	_grow(plot)
	_check(plot.harvest()["item"] == &"carrot_gold" and plot.fertilizer == &"" and not (plot.get_node("Fertilizer") as Sprite2D).visible,
		"colheu ouro, e o adubo acabou junto")
	plot.fertilize(ItemData.FERTILIZER_RICH)
	plot.plant(&"strawberry")
	_check(not plot.fertilize(ItemData.FERTILIZER)["performed"], "com planta, não dá mais")
	_grow(plot)
	plot.harvest()
	_check(plot.fertilizer == ItemData.FERTILIZER_RICH, "no morango, que dá de novo, ele vale até a planta sair")
	plot.wither()
	plot.clear_withered()
	_check(plot.fertilizer == &"", "planta seca removida leva o adubo")
	plot.queue_free()


func _check_kitchen() -> void:
	print("--- Panela ---")
	_inventory.clear()
	_inventory.add_item(&"potato_gold", 1)
	_inventory.add_item(&"potato", 1)
	var dish: StringName = &""
	for id in CookingConfig.shared().recipe_ids():
		if (CookingConfig.shared().dish(id)["mix"] as Array).count(&"potato") > 0:
			dish = id
			break
	var mix: Array[StringName] = []
	mix.assign(CookingConfig.shared().dish(dish)["mix"])
	for id in mix:
		if id != &"potato":
			_inventory.add_item(CropQuality.item_for(id, CropQuality.SILVER) if CropData.has_crop(id) else id, mix.count(id))
	_inventory.add_item(&"potato_gold", 2)
	var wanted := mix.count(&"potato")
	var gold := _inventory.get_count(&"potato_gold")
	var result := Cooking.cook(_inventory, mix, true)
	_check(result["dish"] == dish and _inventory.get_count(dish) == 1, "qualquer qualidade faz o mesmo prato")
	_check(_inventory.get_count(&"potato") == 0 and _inventory.get_count(&"potato_gold") == gold - (wanted - 1), "e a normal vai primeiro")
	_ui.call("open_cook_panel", true)
	_check((_ui.call("get_cook_panel").call("get_ingredients") as Array).count(&"potato") == 1, "no fogão as qualidades aparecem juntas")
	_ui.call("close_panels")


func _check_craft() -> void:
	print("--- Craft ---")
	_inventory.clear()
	_inventory.add_item(&"pumpkin", 1)
	_inventory.add_item(&"carrot_gold", 1)
	_check(CRAFT.craft(_inventory, ItemData.FEED, false)["performed"] and _inventory.get_count(ItemData.FEED) == 3
		and _inventory.get_count(&"pumpkin") == 1 and _inventory.get_count(&"carrot_gold") == 0, "uma colheita vira 3 rações, a mais barata primeiro")
	_inventory.remove_item(&"pumpkin", 1)
	_check(not CRAFT.craft(_inventory, ItemData.FEED, false)["performed"], "sem colheita não faz")
	_inventory.add_item(&"tree_seed", 1)
	_inventory.add_item(ItemData.WOOD, 3)
	_check(not CRAFT.craft(_inventory, ItemData.FERTILIZER, false)["performed"], "adubo só na bancada")
	_check(CRAFT.craft(_inventory, ItemData.FERTILIZER, true)["performed"] and _inventory.get_count(ItemData.FERTILIZER) == 3
		and _inventory.get_count(ItemData.WOOD) == 0, "semente de árvore e 3 madeiras viram 3 adubos")
	_inventory.clear()
	_inventory.add_item(&"pumpkin", 2)
	while _inventory.space_for(&"axe") > 0:
		_inventory.add_item(&"axe", 1)
	_check(not CRAFT.craft(_inventory, ItemData.FEED, false)["performed"] and _inventory.get_count(&"pumpkin") == 2, "mochila cheia não gasta nada")
	_inventory.clear()


func _check_field() -> void:
	print("--- Adubo no campo ---")
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _wait(3)
	var field := _regions.get_current_instance().find_child("FarmingField", true, false)
	var plot: Node2D = field.call("add_plot", CELL)
	_player.global_position = plot.global_position
	_inventory.add_item(ItemData.FERTILIZER_RICH, 2)
	_select(ItemData.FERTILIZER_RICH)
	await _wait(2)
	_check(_main.call("use_tool")["performed"] and plot.get("fertilizer") == ItemData.FERTILIZER_RICH
		and _inventory.get_count(ItemData.FERTILIZER_RICH) == 1, "F com o adubo na barra gasta um")
	_check(not _main.call("use_tool")["performed"] and _inventory.get_count(ItemData.FERTILIZER_RICH) == 1, "na terra adubada não gasta outro")
	var saved: Array = JSON.parse_string(JSON.stringify(field.call("save_plots")))
	field.call("load_plots", saved)
	plot = field.call("get_plot_at", CELL)
	_check(plot.get("fertilizer") == ItemData.FERTILIZER_RICH, "o adubo volta do jogo salvo")
	plot.call("plant", &"carrot")
	_grow(plot)
	CropQuality.fixed_roll = 0.0
	field.call("harvest_cells", [CELL] as Array[Vector2i])
	_check(_inventory.get_count(&"carrot_gold") == 1, "a colheita de ouro entra na mochila")
	field.call("remove_plot", CELL)


func _check_totem() -> void:
	print("--- Totem ---")
	var totem := FarmTotem.new()
	totem.restore_harvest(&"carrot", 2)
	totem.restore_harvest(&"carrot_gold", 1)
	var copy := FarmTotem.new()
	copy.load_state(JSON.parse_string(JSON.stringify(totem.save_state())))
	_check(copy.get_harvest_count() == 3 and copy.get_harvest_item() == &"carrot"
		and copy.take_harvest() == {&"carrot": 2, &"carrot_gold": 1}, "o totem guarda as qualidades separadas, e salva")
	copy.load_state({"cultura": "potato", "colheita": 4, "item_colheita": "potato"})
	_check(copy.take_harvest() == {&"potato": 4}, "jogo salvo antigo ainda abre")
	totem.free()
	copy.free()


func _check_box() -> void:
	print("--- Caixa de vendas ---")
	_inventory.clear()
	_inventory.add_item(&"carrot", 5)
	_inventory.add_item(&"carrot_gold", 2)
	var coins := _economy.get_coins()
	_ui.call("open_sell_panel")
	var panel: Control = _ui.get_node("SellPanel")
	panel.call("ship_all", &"carrot")
	panel.call("ship_all", &"carrot_gold")
	_check(_economy.get_coins() == coins and _economy.shipped_total() == 361 and _inventory.get_count(&"carrot") == 0,
		"5 cenouras e 2 de ouro esperam na caixa (361)")
	_check(String(panel.call("get_total_text")).contains("361") and panel.get_node_or_null("Frame/BoxScroll/Box/Box_carrot_gold") != null, "o painel mostra o que está na caixa")
	panel.call("take_back", &"carrot")
	_check(_inventory.get_count(&"carrot") == 5 and _economy.shipped_total() == 136, "dá para tirar de volta")
	panel.call("ship_all", &"carrot")
	var world: Dictionary = JSON.parse_string(JSON.stringify(_main.call("build_save_world")))
	_economy.load_shipped({})
	_check(_economy.shipped_total() == 0, "caixa esvaziada para o teste")
	_economy.load_shipped(world["caixa"])
	_check(_economy.shipped_total() == 361, "a caixa volta do jogo salvo")
	await _main.call("_end_day", false)
	_clock.paused = true
	var sales: Control = _ui.call("get_sales_panel")
	_check(_economy.get_coins() == coins + 361 and _economy.get_shipped().is_empty(), "de manhã ela paga tudo")
	_check(sales.is_open() and String(sales.call("get_total_text")).contains("361") and sales.call("get_row", &"carrot_gold") != null, "e aparece o resumo das vendas")
	_press()
	await _wait(2)
	_check(not sales.is_open(), "E fecha o resumo")
	await _main.call("_end_day", false)
	_clock.paused = true
	_check(not sales.is_open() and _economy.get_coins() == coins + 361, "sem vendas não aparece nada")


func _check_feed() -> void:
	print("--- Ração ---")
	_inventory.clear()
	var rancher: Control = _ui.call("get_rancher_panel")
	rancher.call("open", "Sítio do Tião")
	var coins := _economy.get_coins()
	_check(rancher.call("buy_feed")["performed"] and _inventory.get_count(ItemData.FEED) == 5 and _economy.get_coins() == coins - 50, "o Tião vende 5 por 50")
	_economy.remove_coins(_economy.get_coins())
	_check(not rancher.call("buy_feed")["performed"] and (rancher.call("get_feed_row") as OfferRow).button.disabled, "sem moedas não vende")
	rancher.call("close")
	for house: StringName in Ranch.HOUSES:
		_inventory.clear()
		GameState.set_ranch(house, {"stage": Ranch.Stage.BUILT, "x": 0, "y": 0, "lumons": 3, "stock": 0})
		_regions.change_region(house, &"from_farm")
		await _wait(3)
		var room := _regions.get_current_instance() as RanchInterior
		var trough := room.get_trough()
		var sprite := trough.get_node("Sprite") as Sprite2D
		_check(sprite.texture == trough.empty_texture, "%s: cocho começa vazio" % house)
		_player.global_position = trough.global_position + Vector2(0, -13)
		await _wait(3)
		_check(trough.can_interact() and not room.get_products().can_interact()
			and not _player.test_move(_player.global_transform, Vector2.ZERO), "dá para chegar nele")
		_press()
		await _wait(2)
		_check(Ranch.feed(house) == 0, "sem ração na mochila não põe nada")
		_inventory.add_item(ItemData.FEED, 2)
		_press()
		await _wait(2)
		_check(Ranch.feed(house) == 2 and _inventory.get_count(ItemData.FEED) == 0 and sprite.texture == trough.full_texture, "E põe as duas")
		_check(Ranch.advance_day() >= 1 and Ranch.stock(house) == 2 and Ranch.feed(house) == 0, "dois comeram: dois produtos, e um ficou sem")
		Ranch.advance_day()
		_check(Ranch.stock(house) == 2 and Ranch.lumons(house) == 3, "sem ração ninguém produz, mas todos continuam lá")
		_inventory.add_item(ItemData.FEED, 20)
		_check(int(_main.call("fill_trough")) == 9 and _inventory.get_count(ItemData.FEED) == 11, "cabem 9 no cocho")
		_check(int(_main.call("fill_trough")) == 0, "cheio não aceita mais")
		var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
		GameState.load_save(saved)
		_check(Ranch.feed(house) == 9, "a ração volta do jogo salvo")


## Rega e passa os dias ate' a planta ficar madura.
func _grow(plot: Node) -> void:
	for i in 40:
		if plot.is_mature():
			return
		plot.water()
		plot.advance_day()


func _select(item: StringName) -> void:
	var hotbar: Hotbar = _main.call("get_hotbar")
	for i in 10:
		hotbar.select(i)
		if hotbar.get_selected_item() == item:
			return


func _press() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, text: String) -> void:
	print("[ OK ] " if ok else "[FALHA] ", text)
	if not ok:
		_failures += 1
