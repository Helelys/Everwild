extends SceneTree
## Validacao da Etapa 35 (2026-12-22): culturas e estacoes.
## Confere: o calendario (30 dias por estacao, primavera -> verao -> outono ->
## inverno, ano 2); as 12 culturas (3 por estacao) com arte, nome e preco; o E
## planta as sementes escolhidas na barra so' na estacao delas; morango da' de
## novo depois de colher; na virada para o verao a cenoura murcha e o E limpa o
## lote; a loja vende as sementes da estacao; os carvalhos trocam de copa; o
## totem so' aceita sementes da estacao; lotes secos voltam do jogo salvo.
## Uso: godot --headless --path . --script res://tools/validate_stage35.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const TILE := 16
## Celulas livres da fazenda para os lotes de teste (mesma regiao da Etapa 12).
const CELL_A := Vector2i(33, 23)
const CELL_B := Vector2i(35, 23)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _inventory: Inventory


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 35 (culturas e estações) ===")
	_check_calendar()
	_check_catalog()
	await _check_game()
	_finish()


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _finish() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	Season.today = 1
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
		quit(1)


func _check_calendar() -> void:
	print("--- Calendário ---")
	_check(Season.length() == 30, "cada estação dura 30 dias")
	_check(Season.of_day(1) == Season.SPRING and Season.day_in_season(1) == 1, "o dia 1 é o 1º da primavera")
	_check(Season.of_day(30) == Season.SPRING and Season.of_day(31) == Season.SUMMER and Season.day_in_season(31) == 1,
		"o dia 31 abre o verão")
	_check(Season.of_day(61) == Season.AUTUMN and Season.of_day(91) == Season.WINTER, "depois vêm outono e inverno")
	_check(Season.of_day(121) == Season.SPRING and Season.year(121) == 2, "o dia 121 volta à primavera, no ano 2")
	_check(Season.label(3) == "Primavera 3" and Season.label(31) == "Verão 1" and Season.label(125) == "Primavera 5, ano 2",
		"relógio: \"Primavera 3\", \"Verão 1\", \"Primavera 5, ano 2\"")


func _check_catalog() -> void:
	print("--- Culturas ---")
	_check(CropData.ids().size() == 12, "12 culturas (%d)" % CropData.ids().size())
	for season: StringName in Season.ORDER:
		_check(CropData.for_season(season).size() == 3, "3 culturas %s" % Season.IN_NAMES[season])
	var art_ok := true
	var items_ok := true
	for crop: StringName in CropData.ids():
		for path in [CropData.stages_texture_path(crop), ItemData.icon_path(crop), ItemData.icon_path(CropData.seed_item(crop))]:
			art_ok = art_ok and ResourceLoader.exists(path)
		var seed := CropData.seed_item(crop)
		items_ok = items_ok and ItemData.has_item(crop) and ItemData.has_item(seed) and ItemData.sell_price(crop) > 0 \
			and ItemData.buy_price(seed) > 0 and ItemData.icon(seed) != null and ItemData.display_name(seed).begins_with("Sementes")
	_check(art_ok and ResourceLoader.exists(CropData.WITHERED_TEXTURE), "cada cultura tem estágios, ícone e pacote de sementes")
	_check(items_ok, "colheitas e sementes estão no catálogo de itens com nome, ícone e preço")
	_check(ItemData.display_name(&"melon") == "Melão" and ItemData.display_name(&"red_cabbage_seeds") == "Sementes de repolho-roxo",
		"nomes com acento")
	_check(CropData.crop_for_seed(&"potato_seeds") == CropData.POTATO and CropData.crop_for_seed(&"potato") == &"",
		"sementes apontam para a cultura certa")
	var regrow: Array[StringName] = []
	for crop: StringName in CropData.ids():
		if CropData.regrow_days(crop) > 0:
			regrow.append(crop)
	_check(regrow == [CropData.STRAWBERRY, CropData.TOMATO, CropData.EGGPLANT, CropData.GRAPE],
		"morango, tomate, berinjela e uva dão de novo (%s)" % [regrow])


func _check_game() -> void:
	print("--- Na partida ---")
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_inventory = _main.get_node("Inventory") as Inventory
	_player = _regions.get_player() as Player
	var clock = _main.get("_clock")
	_check(String(_ui.get_hud().call("get_displayed_clock")).begins_with("Primavera 1 "), "a HUD mostra \"Primavera 1\"")

	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(4)
	var farm := _regions.get_current_instance()
	var field := farm.get_node("FarmingField")
	var hotbar = _main.call("get_hotbar")

	# Plantar a semente escolhida na barra.
	_inventory.clear()
	_inventory.add_item(&"potato_seeds", 2)
	_inventory.add_item(&"tomato_seeds", 2)
	var plot: Node2D = field.add_plot(CELL_A, false)
	plot.call("prepare")
	hotbar.select(1)
	_check(hotbar.get_selected_item() == &"tomato_seeds", "tomate escolhido na barra")
	var refused: Dictionary = field.plant_from_bag(plot)
	_check(not refused["performed"] and String(refused["message"]) == "Tomate não cresce na primavera.",
		"tomate na primavera não planta (%s)" % refused["message"])
	_check(_inventory.get_count(&"tomato_seeds") == 2, "e a semente não é gasta")
	hotbar.select(0)
	var planted: Dictionary = field.plant_from_bag(plot)
	_check(planted["performed"] and plot.get("crop_id") == CropData.POTATO and _inventory.get_count(&"potato_seeds") == 1,
		"batata escolhida na barra é plantada e gasta 1 semente")
	hotbar.select(5)
	_check(field.pick_seed() == &"potato_seeds", "sem sementes na mão, o E usa as da estação que estão na mochila")

	# Morango da' de novo.
	var berry: Node2D = field.add_plot(CELL_B, false)
	berry.call("prepare")
	berry.call("plant", CropData.STRAWBERRY)
	for day in CropData.total_days(CropData.STRAWBERRY):
		berry.call("water")
		berry.call("advance_day")
	_check(int(berry.get("state")) == Plot.State.MATURE, "morango maduro em %d dias regados" % CropData.total_days(CropData.STRAWBERRY))
	var picked: Dictionary = berry.call("harvest")
	_check(picked["performed"] and picked["item"] == CropData.STRAWBERRY and int(berry.get("state")) == Plot.State.PLANTED
		and int(berry.get("growth_stage")) == CropData.Stage.GROWING, "colher o morango deixa o pé no lote")
	for day in CropData.regrow_days(CropData.STRAWBERRY):
		berry.call("water")
		berry.call("advance_day")
	_check(int(berry.get("state")) == Plot.State.MATURE, "e ele dá de novo em %d dias" % CropData.regrow_days(CropData.STRAWBERRY))

	# Virada para o verao.
	plot.call("plant", CropData.CARROT)
	clock.set_time(30, clock.minute)
	await _wait_physics(2)
	_check(Season.current() == Season.SPRING, "dia 30 ainda é primavera")
	await _main.call("_end_day", false)
	await _wait_physics(4)
	_check(clock.day == 31 and Season.current() == Season.SUMMER, "dormir no dia 30 acorda no verão")
	_check(String(_ui.get_hud().call("get_displayed_clock")).begins_with("Verão 1 "), "a HUD mostra \"Verão 1\"")
	_check(int(plot.get("state")) == Plot.State.WITHERED and int(berry.get("state")) == Plot.State.WITHERED,
		"cenoura e morango secaram na virada")
	_check(not bool(plot.call("water")["performed"]), "planta seca não é regada")
	var cleared: Dictionary = plot.call("interact")
	_check(cleared["performed"] and int(plot.get("state")) == Plot.State.PREPARED, "E limpa a planta seca")
	hotbar.select(1)
	_check(field.plant_from_bag(plot)["performed"] and plot.get("crop_id") == CropData.TOMATO, "no verão o tomate planta")

	# Loja.
	var stock: Array[StringName] = _main.call("_season_stock", [&"carrot_seeds"] as Array[StringName])
	_check(Array(stock) == [&"tomato_seeds", &"corn_seeds", &"melon_seeds"], "no verão a loja vende tomate, milho e melão")
	var hospital: Array[StringName] = _main.call("_season_stock", [&"potion"] as Array[StringName])
	_check(Array(hospital) == [&"potion"], "outras lojas não mudam")

	# Arvores.
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait_physics(4)
	var forest := _regions.get_current_instance()
	var summer := _drawings(Season.SUMMER)
	var oaks := 0
	var swapped := 0
	var feet_ok := true
	for node in forest.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if not sprite.has_meta(SeasonalTrees.ORIGINAL_META):
			continue
		oaks += 1
		if sprite.texture.resource_path in summer:
			swapped += 1
		var original: Texture2D = sprite.get_meta(SeasonalTrees.ORIGINAL_META)
		var base: Vector2 = sprite.get_meta(SeasonalTrees.OFFSET_META)
		var foot_before := base.y + original.get_height() * 0.5
		var foot_now := (sprite.offset.y + sprite.texture.get_height() * 0.5) * sprite.scale.y
		feet_ok = feet_ok and absf(foot_before - foot_now) <= 0.5
	_check(oaks > 0 and swapped == oaks, "os carvalhos da floresta viraram árvores de verão (%d de %d)" % [swapped, oaks])
	_check(feet_ok, "o pé de cada árvore ficou no mesmo lugar")
	SeasonalTrees.apply(forest, Season.WINTER)
	var winter_drawings := _drawings(Season.WINTER)
	var winter := 0
	for node in forest.find_children("*", "Sprite2D", true, false):
		if (node as Sprite2D).has_meta(SeasonalTrees.ORIGINAL_META) and (node as Sprite2D).texture.resource_path in winter_drawings:
			winter += 1
	_check(winter == oaks, "aplicar de novo troca para o inverno")
	SeasonalTrees.apply(forest, Season.SUMMER)

	# Totem.
	var totem := FarmTotem.new()
	farm.add_child(totem)
	totem.setup(field, Vector2i(40, 30))
	_check(totem.add_seeds(3, CropData.CORN) and totem.crop_id == CropData.CORN, "o totem guarda sementes de milho")
	_check(not totem.add_seeds(2, CropData.MELON), "com milho dentro, não aceita melão")
	_check(totem.get_seed_item() == &"corn_seeds", "devolveria sementes de milho")

	# Jogo salvo.
	berry.call("interact")
	berry.call("plant", CropData.MELON)
	berry.call("wither")
	var saved: Array = field.save_plots()
	field.load_plots(saved)
	var back: Node2D = field.get_plot_at(CELL_B)
	_check(back != null and int(back.get("state")) == Plot.State.WITHERED and back.get("crop_id") == CropData.MELON,
		"um lote seco volta seco do jogo salvo")


## Desenhos das árvores de uma estação em pixel fino (a floresta foi refeita em 2026-12-26).
static func _drawings(season: StringName) -> Array[String]:
	var out: Array[String] = []
	for path in TreeCatalog.textures_for(season):
		for mirrored: bool in [false, true]:
			out.append(FineNature.path_for(path, mirrored))
	return out
