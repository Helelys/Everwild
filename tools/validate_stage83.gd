extends SceneTree
## Etapa 83 (2026-12-28): enxada e regador usam um bloco por vez; o regador de
## bronze (primeira melhoria do ferreiro) molha tres blocos lado a lado.
##   godot --headless --path . --script res://tools/validate_stage83.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CONFIG: GatheringConfig = preload("res://assets/data/gathering.tres")
const OUT := "res://production/qa/evidence/tres_blocos_%s.png"

var _failures := 0
var _main: Node
var _player: Player
var _field: Node
var _energy: PlayerEnergy


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print(("[ OK ] " if ok else "[FALHA] ") + text)
	if not ok:
		_failures += 1


func _run() -> void:
	GameState.reset_progress()
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _physics(8)
	var regions := _main.get_node("Regions") as RegionManager
	(_main.get_node("GameUI")).call("close_panels")
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(6)
	(_main.get_node("DayClock") as DayClock).set_time(1, 720)
	_player = regions.get_player() as Player
	_field = regions.get_current_instance().find_child("FarmingField", true, false)
	_energy = _main.call("get_energy") if _main.has_method("get_energy") else _main.get("_energy")
	for id: StringName in [ItemData.HOE, ItemData.WATERING_CAN]:
		(_main.get_node("Inventory") as Inventory).add_item(id, 1)
	_main.call("set_can_water", CONFIG.watering_can_capacity)
	var b := _free_block()
	_check(b.x >= 0, "trecho livre na fazenda em %s" % b)
	var line: Array[Vector2i] = [b + Vector2i.UP, b, b + Vector2i.DOWN]

	print("--- Enxada olhando para o lado ---")
	await _stand(b + Vector2i.LEFT, Vector2.RIGHT, ItemData.HOE)
	_check(_main.call("get_hoe_cells") == [b], "parado diante do bloco B, a enxada marca só o B")
	await _photo("enxada")
	_energy.refill()
	var before := _energy.get_energy()
	_main.call("use_tool")
	await _wait(CONFIG.swing_duration + 0.15)
	_check(_count(line, func(p: Node2D) -> bool: return int(p.get("state")) == 1) == 1, "um golpe ara um bloco")
	_check(before - _energy.get_energy() == CONFIG.hoe_energy, "com a energia de um golpe")
	for cell in line:
		_field.call("add_plot", cell)

	print("--- Regador comum ---")
	await _stand(b + Vector2i.LEFT, Vector2.RIGHT, ItemData.WATERING_CAN)
	_check(_cursors() == _centers([b]), "o regador comum marca só o bloco B")
	(_field.call("get_plot_at", b) as Node2D).call("plant", &"carrot")
	_main.call("use_tool")
	await _wait(CONFIG.watering_duration * 1.3)
	_check(_count(line, func(p: Node2D) -> bool: return bool(p.get("watered"))) == 1, "e molha só ele")

	print("--- Regador de bronze ---")
	_field.call("remove_plot", b)
	_field.call("add_plot", b)
	var inventory := _main.get_node("Inventory") as Inventory
	inventory.add_item(&"copper_ore", 4)
	(_main.get_node("Economy") as Economy).add_coins(1000)
	var upgraded: Dictionary = (_main.call("get_upgrades") as ToolUpgrades).upgrade(ItemData.WATERING_CAN, inventory, _main.get_node("Economy") as Economy)
	_check(upgraded["performed"], "o ferreiro melhora o regador (%s)" % upgraded["message"])
	for cell in line:
		(_field.call("get_plot_at", cell) as Node2D).call("plant", &"carrot")
	await _stand(b + Vector2i.LEFT, Vector2.RIGHT, ItemData.WATERING_CAN)
	_check(_cursors() == _centers(line), "os cantos dourados marcam A, B e C")
	await _photo("regador")
	_energy.refill()
	before = _energy.get_energy()
	var water: int = _main.call("get_can_water")
	_main.call("use_tool")
	await _wait(CONFIG.watering_duration * 0.62)
	await _photo("regando")
	await _wait(CONFIG.watering_duration * 0.6)
	_check(_count(line, func(p: Node2D) -> bool: return bool(p.get("watered"))) == 3, "uma regada molha os três")
	_check(_main.call("get_can_water") == water - 1 and before - _energy.get_energy() == CONFIG.water_energy,
		"gastando uma regada e a energia de uma")
	await _photo("regado")
	_field.call("remove_plot", b)
	await _physics(2)
	_check(_cursors().size() == 2, "sem o bloco B, ainda alcança A e C")
	_field.call("add_plot", b)
	await _stand(b + Vector2i.LEFT, Vector2.RIGHT, &"")
	_check(_cursors() == _centers([b]), "sem o regador na mão, a marca volta a ser uma só")
	await _stand(b + Vector2i.LEFT, Vector2.LEFT, ItemData.WATERING_CAN)
	_check((_main.call("get_water_plots") as Array).is_empty(), "de costas não alcança")

	print("--- Olhando para baixo ---")
	for cell in line:
		_field.call("remove_plot", cell)
	await _stand(b + Vector2i.UP, Vector2.DOWN, ItemData.HOE)
	_check(_main.call("get_hoe_cells") == [b], "olhando para baixo, também um só")
	var row: Array[Vector2i] = [b + Vector2i.LEFT, b, b + Vector2i.RIGHT]
	for cell in row:
		_field.call("add_plot", cell)
	await _stand(b + Vector2i.UP, Vector2.DOWN, ItemData.WATERING_CAN)
	_check(_cursors() == _centers(row), "o de bronze, olhando para baixo, marca uma fileira de três")
	for cell in row:
		_field.call("remove_plot", cell)

	print("--- Obstáculos ---")
	var rock := StaticBody2D.new()
	rock.collision_layer = 1
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(12, 12)
	rock.add_child(shape)
	_field.get_parent().add_child(rock)
	rock.global_position = Vector2(b + Vector2i.UP) * 16.0 + Vector2(8, 8)
	await _stand(b + Vector2i.LEFT, Vector2.RIGHT, ItemData.WATERING_CAN)
	_field.call("add_plot", b)
	_field.call("add_plot", b + Vector2i.UP)
	_check(not _field.call("get_plot_at", b + Vector2i.UP) in _main.call("get_water_plots"), "a água não atravessa a pedra")
	rock.queue_free()

	_main.queue_free()
	await _physics(2)
	GameState.reset_progress()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


## Centro de um trecho livre de 5x5.
func _free_block() -> Vector2i:
	for y in range(12, 36):
		for x in range(12, 46):
			var free := true
			for i in 25:
				var cell := Vector2i(x + i % 5 - 2, y + i / 5 - 2)
				free = free and _main.call("can_till", cell) and _field.call("get_plot_at", cell) == null
			if free:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _stand(cell: Vector2i, facing: Vector2, tool: StringName) -> void:
	_player.global_position = Vector2(cell * 16) + Vector2(8, 12)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(facing)
	var inventory := _main.get_node("Inventory") as Inventory
	var hotbar := _main.call("get_hotbar") as Hotbar
	for i in 10:
		var slot: Variant = inventory.get_slot(i)
		if (slot["id"] if slot != null else &"") == tool:
			hotbar.select(i)
			break
	await _physics(4)


func _count(cells: Array[Vector2i], test: Callable) -> int:
	return cells.filter(func(cell: Vector2i) -> bool:
		var plot: Node2D = _field.call("get_plot_at", cell)
		return plot != null and test.call(plot)).size()


func _centers(cells: Array) -> Array:
	return cells.map(func(cell: Vector2i) -> Vector2: return Vector2(cell * 16) + Vector2(8, 8))


## Onde estao as marcas douradas visiveis.
func _cursors() -> Array:
	var spots := _field.get_children().filter(func(node: Node) -> bool: return "Cursor" in String(node.name) and node.visible) \
		.map(func(node: Node2D) -> Vector2: return node.global_position)
	spots.sort()
	return spots


func _physics(n: int) -> void:
	for i in n:
		await physics_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _photo(tag: String) -> void:
	if not "foto" in OS.get_cmdline_user_args():
		return
	await _wait(0.1)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT % tag))
