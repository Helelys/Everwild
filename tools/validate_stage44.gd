extends SceneTree
## Validacao dos caminhos de pedra (2026-12-23): craft so com pedra, colocar,
## arrastar, emendar, andar por cima, recolher e salvar.
## Uso: godot --headless --path . --script res://tools/validate_stage44.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CRAFT := preload("res://assets/data/crafting.tres")
const CELL := Vector2i(33, 23)
const PATHS: Array[StringName] = [&"path_stone_1", &"path_stone_2", &"path_stone_3", &"path_stone_4", &"path_stone_5", &"path_stone_6"]

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _inventory: Inventory
var _player: Node2D
var _placer: PlaceablePlacer


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_inventory = _main.get("_inventory")
	_player = get_first_node_in_group(&"player") as Node2D
	_placer = _main.call("get_placeable_placer")
	_check_craft()
	await _check_place()
	await _check_drag()
	await _check_save()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_craft() -> void:
	print("--- Craft ---")
	var bad: Array[StringName] = []
	for id in PATHS:
		_inventory.clear()
		_inventory.add_item(ItemData.STONE, 1)
		var made: bool = CRAFT.craft(_inventory, id, false)["performed"]
		if not made or _inventory.get_count(id) != 2 or _inventory.get_count(ItemData.STONE) != 0 or ItemData.icon(id) == null:
			bad.append(id)
	_check(bad.is_empty(), "os seis saem à mão, 1 pedra faz 2 %s" % [bad])


func _check_place() -> void:
	print("--- Colocar ---")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _wait(3)
	_hold(PATHS[0], 20)
	_check(_placer.get_blocker(_regions.get_current_instance(), PATHS[0], _player.global_position) == PlaceablePlacer.STONE_PATH_NOTICE, "na vila não dá")
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _wait(3)
	_player.global_position = Vector2(CELL * 16) + Vector2(8, 12)
	await _wait(2)
	var farm := _regions.get_current_instance()
	_check(_placer.click_at(_middle(CELL)).get("action") == "placed" and _inventory.get_count(PATHS[0]) == 19, "vai até debaixo do jogador")
	await _wait(2)
	_check(StonePathLayer.has_path(farm, CELL) and not _player.test_move(_player.global_transform, Vector2(16, 0)), "e não segura quem anda")
	var layer := farm.get_node(StonePathLayer.NODE_NAME)
	_check(layer.get_index() < farm.get_node("Entities").get_index() and layer.get_index() > farm.get_node("Ground").get_index(), "desenhado no chão, por baixo de tudo")
	_check(_placer.click_at(_middle(CELL)).get("action") == "blocked" and _inventory.get_count(PATHS[0]) == 19, "não empilha")
	_check(not _main.call("can_till", CELL) and _main.call("can_till", CELL + Vector2i(1, 0)), "a enxada não ara o caminho")
	_check(String(_main.call("_totem_area_blocker", farm, farm.get_node("FarmingField"), CELL)).contains("caminho"), "o totem também não vai em cima")
	var front := CELL + Vector2i(2, 0)
	_placer.click_at(_middle(front))
	await _wait(2)
	_hold(&"tree_seed", 1)
	_check(_placer.click_at(_middle(front)).get("action") == "blocked", "semente de árvore não nasce na pedra")
	_hold(&"chest_wood", 1)
	_check(_placer.click_at(_middle(front)).get("action") == "placed", "baú pode ficar em cima")
	_hold(&"", 0)
	(_main.call("get_hotbar") as Hotbar).select(5)
	await _wait(2)
	_check(_placer.placed_at(_middle(front)) is Chest, "o clique pega o baú primeiro")
	_placer.click_at(_middle(front))
	await _wait(2)
	_check(_placer.click_at(_middle(front)).get("action") == "taken" and _inventory.get_count(PATHS[0]) == 1, "e depois o caminho volta para a mochila")
	await _wait(2)
	_check(not StonePathLayer.has_path(farm, front) and StonePathLayer.has_path(farm, CELL), "só aquela casa some")


func _check_drag() -> void:
	print("--- Arrastar ---")
	var farm := _regions.get_current_instance()
	_hold(PATHS[3], 10)
	var before := StonePathLayer.paths_in(farm).size()
	_placer.set("_painting", true)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	_placer.set("_painting", true)
	for i in 3:
		_placer.set("_mouse", _placer.get_canvas_transform() * _middle(CELL + Vector2i(i - 1, 1)))
		_placer.call("_paint")
	press = press.duplicate()
	press.pressed = false
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	_placer.set("_mouse", _placer.get_canvas_transform() * _middle(CELL + Vector2i(2, 1)))
	_placer.call("_paint")
	await _wait(2)
	_check(StonePathLayer.paths_in(farm).size() >= before + 3 and not StonePathLayer.has_path(farm, CELL + Vector2i(2, 1)), "segurar o botão vai colocando; soltar para")


func _check_save() -> void:
	print("--- Salvar ---")
	var farm := _regions.get_current_instance()
	var path := _regions.get_region_data(RegionCatalog.FARM_ID).scene_path
	var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.snapshot_region(farm, path)))
	var before := {}
	for cell: Vector2i in StonePathLayer.paths_in(farm):
		before[cell] = (StonePathLayer.paths_in(farm)[cell] as StonePath).item_id
	var copy := (load(path) as PackedScene).instantiate()
	copy.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(copy)
	SaveGame.restore_region(copy, saved, Callable())
	await _wait(2)
	var after := {}
	for cell: Vector2i in StonePathLayer.paths_in(copy):
		after[cell] = (StonePathLayer.paths_in(copy)[cell] as StonePath).item_id
	_check(before.size() >= 4 and before == after and StonePathLayer.has_path(copy, CELL), "os %d voltam no mesmo lugar e desenho" % before.size())
	copy.queue_free()


func _middle(cell: Vector2i) -> Vector2:
	return PlacementGrid.cell_rect(cell).get_center()


## Mochila so' com este item, escolhido na barra.
func _hold(item: StringName, amount: int) -> void:
	_inventory.clear()
	if amount > 0:
		_inventory.add_item(item, amount)
	(_main.call("get_hotbar") as Hotbar).select(0)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, text: String) -> void:
	print("[ OK ] " if ok else "[FALHA] ", text)
	if not ok:
		_failures += 1
