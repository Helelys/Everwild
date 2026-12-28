extends SceneTree
## Validacao da Etapa 36 (2026-12-22): irrigadores.
## Confere: os 3 irrigadores (cobre, esmeralda, obsidiana) estao no catalogo com
## desenho e saem da bancada com minerio + pedra / minerio anterior; o alcance e'
## 8 / 24 / 48 lotes; colocado na fazenda ele rega na hora e de novo na manha
## seguinte; nao vai para a vila nem em cima de um lote; volta do jogo salvo e
## pode ser recolhido para a mochila.
## Uso: godot --headless --path . --script res://tools/validate_stage36.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const CRAFTING: CraftingConfig = preload("res://assets/data/crafting.tres")
const TILE := 16

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _placer: PlaceablePlacer
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 36 (irrigadores) ===")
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
	Season.today = 1
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
		quit(1)


func _check_catalog() -> void:
	print("--- Catálogo e receitas ---")
	var ok := true
	for id: StringName in Sprinkler.IDS:
		ok = ok and PlaceableCatalog.has_placeable(id) and PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SPRINKLER \
			and PlaceableCatalog.texture(id) != null and ItemData.icon(id) != null and PlaceableCatalog.cells(id) == Vector2i(1, 1)
	_check(ok, "3 irrigadores com desenho e ícone, 1 casa cada")
	_check(ItemData.display_name(Sprinkler.EMERALD) == "Irrigador de esmeralda", "nome com acento certo")
	_check(Sprinkler.offsets(Sprinkler.COPPER).size() == 8 and Sprinkler.offsets(Sprinkler.EMERALD).size() == 24
		and Sprinkler.offsets(Sprinkler.OBSIDIAN).size() == 48, "alcance 8 / 24 / 48 lotes")
	_check(Sprinkler.offsets(Sprinkler.COPPER).has(Vector2i(1, 1)), "o de cobre rega também as diagonais")
	var bag := Inventory.new()
	bag.add_item(ItemData.COPPER_ORE, 5)
	bag.add_item(ItemData.STONE, 5)
	_check(not CRAFTING.craft(bag, Sprinkler.COPPER, false)["performed"], "sem a bancada não sai")
	_check(CRAFTING.craft(bag, Sprinkler.COPPER, true)["performed"] and bag.get_count(Sprinkler.COPPER) == 1
		and bag.get_count(ItemData.COPPER_ORE) == 0 and bag.get_count(ItemData.STONE) == 0,
		"na bancada, 5 cobre + 5 pedra viram 1 irrigador de cobre")
	bag.clear()
	bag.add_item(&"emerald_ore", 5)
	bag.add_item(ItemData.COPPER_ORE, 5)
	_check(CRAFTING.craft(bag, Sprinkler.EMERALD, true)["performed"], "5 esmeraldite + 5 cobre = irrigador de esmeralda")
	bag.clear()
	bag.add_item(&"obsidian_ore", 5)
	bag.add_item(&"emerald_ore", 4)
	_check(not CRAFTING.craft(bag, Sprinkler.OBSIDIAN, true)["performed"], "faltando esmeraldite, o de obsidiana não sai")
	bag.add_item(&"emerald_ore", 1)
	_check(CRAFTING.craft(bag, Sprinkler.OBSIDIAN, true)["performed"], "5 obsidianita + 5 esmeraldite = irrigador de obsidiana")
	bag.free()


func _check_game() -> void:
	print("--- Na fazenda ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_placer = _main.call("get_placeable_placer") as PlaceablePlacer
	var hotbar = _main.call("get_hotbar")

	# Vila: nao coloca.
	_inventory.clear()
	_inventory.add_item(Sprinkler.OBSIDIAN, 1)
	_inventory.add_item(Sprinkler.COPPER, 1)
	hotbar.select(0)
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _wait_physics(4)
	_player = _regions.get_player() as Player
	var town_spot := _player.global_position + Vector2(0, 32)
	var town: Dictionary = _placer.place_at(Sprinkler.OBSIDIAN, _placer.base_for(Sprinkler.OBSIDIAN, town_spot))
	_check(String(town.get("message", "")) == PlaceablePlacer.SPRINKLER_NOTICE, "na vila não coloca (%s)" % town.get("message", ""))

	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(4)
	_player = _regions.get_player() as Player
	var farm := _regions.get_current_instance()
	var field := farm.get_node("FarmingField")
	# Uma casa livre com o jogador ao lado.
	var cell := Vector2i(-1, -1)
	for candidate: Vector2i in [Vector2i(36, 27), Vector2i(40, 30), Vector2i(30, 30), Vector2i(44, 26), Vector2i(26, 28)]:
		_player.global_position = Vector2(candidate * TILE) + Vector2(TILE * 3.5, TILE * 0.5)
		await _wait_physics(2)
		if _placer.is_cell_free(farm, candidate) and field.get_plot_at(candidate) == null:
			cell = candidate
			break
	_check(cell != Vector2i(-1, -1), "achou uma casa livre na fazenda (%s)" % cell)
	# Lotes em volta (7x7), preparados e secos.
	for offset in Sprinkler.offsets(Sprinkler.OBSIDIAN):
		var plot: Node2D = field.add_plot(cell + offset, false)
		plot.call("prepare")
	var base := PlacementGrid.base_of(Rect2i(cell, Vector2i(1, 1)))
	# Cobre e esmeralda primeiro: regam so' o proprio alcance.
	_inventory.add_item(Sprinkler.EMERALD, 1)
	for id: StringName in [Sprinkler.COPPER, Sprinkler.EMERALD]:
		hotbar.select(1 if id == Sprinkler.COPPER else 2)
		var other := _placer.place_at(id, base)
		await _wait_physics(2)
		var wet := _count_watered(field, cell, Sprinkler.OBSIDIAN)
		_check(wet == Sprinkler.offsets(id).size() and wet == _count_watered(field, cell, id), "%s: rega %d lotes e nenhum a mais" % [id, wet])
		_placer.take(other.get("node") as Node2D)
		await _wait_physics(2)
		for offset in Sprinkler.offsets(Sprinkler.OBSIDIAN):
			field.get_plot_at(cell + offset).set("watered", false)
	hotbar.select(0)
	var placed: Dictionary = _placer.place_at(Sprinkler.OBSIDIAN, base)
	_check(String(placed.get("action", "")) == "placed" and _inventory.get_count(Sprinkler.OBSIDIAN) == 0,
		"o de obsidiana é colocado e sai da mochila (%s)" % placed.get("message", ""))
	var sprinkler := placed.get("node") as Sprinkler
	_check(sprinkler != null and sprinkler.get_cell() == cell, "ele fica na casa escolhida")
	await _wait_physics(2)
	_check(_count_watered(field, cell, Sprinkler.OBSIDIAN) == 48, "rega os 48 lotes em volta na hora (%d)" % _count_watered(field, cell, Sprinkler.OBSIDIAN))

	# Em cima de um lote nao vai.
	hotbar.select(1)
	var on_plot: Dictionary = _placer.place_at(Sprinkler.COPPER, PlacementGrid.base_of(Rect2i(cell + Vector2i(1, 0), Vector2i(1, 1))))
	_check(String(on_plot.get("action", "")) == "blocked", "em cima de um lote não coloca")
	hotbar.select(0)

	# Manha seguinte.
	for offset in Sprinkler.offsets(Sprinkler.OBSIDIAN):
		var plot: Node2D = field.get_plot_at(cell + offset)
		plot.call("plant", CropData.CARROT)
	await _main.call("_end_day", false)
	await _wait_physics(4)
	_check(_count_watered(field, cell, Sprinkler.OBSIDIAN) == 48, "na manhã seguinte os 48 lotes estão regados de novo")
	var grown := 0
	for offset in Sprinkler.offsets(Sprinkler.OBSIDIAN):
		if int(field.get_plot_at(cell + offset).get("growth_stage")) > 0:
			grown += 1
	_check(grown == 48, "e as cenouras cresceram com a rega do irrigador (%d)" % grown)

	# Jogo salvo.
	var snap := SaveGame.snapshot_region(farm, farm.scene_file_path)
	var found := false
	for entry: Variant in snap.get("objetos", []):
		if entry is Dictionary and str((entry as Dictionary).get("s", "")) == PlaceableCatalog.SCENES[PlaceableCatalog.KIND_SPRINKLER]:
			found = (entry as Dictionary)["props"].get("item_id") != null
	_check(found, "o irrigador entra no jogo salvo")

	# Recolher.
	_player.global_position = sprinkler.global_position + Vector2(TILE * 3, 0)
	await _wait_physics(2)
	var taken: Dictionary = _placer.take(sprinkler)
	_check(String(taken.get("action", "")) == "taken" and _inventory.get_count(Sprinkler.OBSIDIAN) == 1,
		"recolher devolve o irrigador para a mochila (%s)" % taken.get("message", ""))


func _count_watered(field: Node, cell: Vector2i, id: StringName) -> int:
	var n := 0
	for offset in Sprinkler.offsets(id):
		var plot: Node = field.get_plot_at(cell + offset)
		if plot != null and bool(plot.get("watered")):
			n += 1
	return n
