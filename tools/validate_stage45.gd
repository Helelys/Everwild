extends SceneTree
## Validacao da pesca (2026-12-23): dados dos peixes, qualidade por vara, vara
## do Anselmo, melhorias, arremesso, fisgada com F e pratos.
## Uso: godot --headless --path . --script res://tools/validate_stage45.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const SAMPLES := 4000

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _inventory: Inventory
var _player: Player
var _fishing: Fishing
var _config := FishingConfig.shared()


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
	_player = get_first_node_in_group(&"player") as Player
	_fishing = _main.call("get_fishing")
	_fishing.rng.seed = 7
	_check_data()
	_check_quality()
	_check_dishes()
	await _check_rod_gift()
	await _check_waters()
	await _check_fishing()
	await _check_cancel()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Peixes ---")
	_check(_config.ids().size() == 15, "são 15 peixes (3 só no píer novo)")
	var bad: Array = []
	for id in _config.ids():
		for quality in CropQuality.ALL:
			var item := CropQuality.item_for(id, quality)
			if not ItemData.has_item(item) or ItemData.icon(item) == null or not item in ItemData.item_ids():
				bad.append(item)
	_check(bad.is_empty(), "cada um existe normal, prata e ouro, com ícone %s" % [bad])
	bad = []
	for place: StringName in [&"beach", &"farm", &"forest"]:
		var here := _config.fish.filter(func(f: Dictionary) -> bool: return f["place"] == place)
		if here.size() != 4 or here.filter(func(f: Dictionary) -> bool: return float(f["weight"]) < 10.0).size() != 1:
			bad.append(place)
		for season: StringName in Season.NAMES:
			for minute: int in [480, 1300]:
				if _config.available(place, season, minute).is_empty():
					bad.append([place, season, minute])
	_check(bad.is_empty(), "4 por lugar, 1 raro em cada, e sempre há o que pescar %s" % [bad])
	_check(_ids(&"beach", &"spring", 720) == [&"sardine", &"flounder"] and _ids(&"beach", &"spring", 1300) == [&"sardine", &"squid"], "linguado só de dia, lula só à noite")
	_check(&"swordfish" in _ids(&"beach", &"winter", 720) and not &"flounder" in _ids(&"beach", &"winter", 720), "a estação muda os peixes")


func _check_quality() -> void:
	print("--- Qualidade por vara ---")
	var seen := []
	for level in 3:
		var count := {CropQuality.NORMAL: 0, CropQuality.SILVER: 0, CropQuality.GOLD: 0}
		for i in SAMPLES:
			count[CropQuality.roll_chance(_config.quality_of_rod(level))] += 1
		seen.append(count)
	_check(seen[0][CropQuality.GOLD] == 0 and seen[0][CropQuality.SILVER] > 0 and seen[0][CropQuality.NORMAL] > seen[0][CropQuality.SILVER], "vara inicial: normal e às vezes prata, nunca ouro")
	_check(seen[1][CropQuality.GOLD] > 0 and seen[1][CropQuality.SILVER] > seen[0][CropQuality.SILVER], "a do meio já pega ouro")
	_check(seen[2][CropQuality.NORMAL] == 0 and seen[2][CropQuality.SILVER] > 0 and seen[2][CropQuality.GOLD] > 0, "a melhor: só prata e ouro")


func _check_dishes() -> void:
	print("--- Pratos ---")
	var cooking := CookingConfig.shared()
	var bad: Array = []
	for id: StringName in [&"grilled_sardine", &"trout_potatoes", &"catfish_broth", &"fish_stew"]:
		if not cooking.is_dish(id) or ItemData.icon(id) == null or not id in cooking.recipe_ids():
			bad.append(id)
	_check(bad.is_empty(), "os 4 pratos existem e o Nilo pode vender a receita %s" % [bad])
	_check(_config.ids().all(func(id: StringName) -> bool: return cooking.is_raw(id) and cooking.is_raw(CropQuality.item_for(id, CropQuality.GOLD))), "todo peixe dá para comer cru")


func _check_rod_gift() -> void:
	print("--- Vara do Anselmo ---")
	_inventory.clear()
	_regions.change_region(RegionCatalog.BEACH_ID, &"from_forest")
	await _wait(4)
	_main.call("_give_rod")
	_main.call("_give_rod")
	_check(_inventory.get_count(ItemData.FISHING_ROD) == 1 and GameState.is_rod_given(), "ele dá uma, uma vez só")
	var saved := GameState.to_save()
	GameState.set_rod_given(false)
	GameState.load_save(saved)
	_check(GameState.is_rod_given(), "e isso fica salvo")


func _check_waters() -> void:
	print("--- Lugares ---")
	var spots := {RegionCatalog.BEACH_ID: [&"beach", Vector2(148, 620), Vector2.LEFT], RegionCatalog.FARM_ID: [&"farm", Vector2(638, 476), Vector2.UP],
		RegionCatalog.FOREST_ID: [&"forest", Vector2(536, 655), Vector2.UP]}
	for region: StringName in spots:
		_regions.change_region(region, &"default")
		await _wait(4)
		var spot := FishingWater.cast_from(self, spots[region][1] + Vector2(8 if region == RegionCatalog.BEACH_ID else 0, 0), spots[region][2], _config)
		_check(spot.get("place", &"") == spots[region][0], "há água para pescar em %s" % region)
		if region != RegionCatalog.BEACH_ID:
			var pond := _regions.get_current_instance().get_node("Pond") as Node2D
			_player.global_position = pond.global_position + Vector2(0, 60)
			await _wait(2)
			if region == RegionCatalog.FARM_ID:
				var cell := Vector2i((pond.global_position / 16.0).floor())
				_check(not _main.call("can_till", cell) and not _main.call("can_till", cell + Vector2i(1, 1)), "a enxada não ara o lago")
			_check(not _player.test_move(_player.global_transform, Vector2.ZERO) and _player.test_move(_player.global_transform, Vector2(0, -40)), "a margem é livre e a água segura quem anda")


func _check_fishing() -> void:
	print("--- Pescar ---")
	await _go_to_pond()
	_hold(ItemData.FISHING_ROD)
	_player.global_position += Vector2(0, 90)
	await _wait(2)
	_check(not _main.call("use_tool")["performed"] and not _fishing.is_active(), "longe da água, só o aviso")
	_player.global_position -= Vector2(0, 90)
	await _wait(2)
	var energy: float = _energy()
	await _press_f()
	_check(_fishing.state == Fishing.State.WAITING and is_equal_approx(energy - _energy(), _config.energy), "F joga a linha e gasta %d de energia" % _config.energy)
	await _press_f()
	_check(not _fishing.is_active() and _fish_count() == 0, "F antes da mordida recolhe sem peixe")
	await _press_f()
	_fishing.time_left = 0.0
	await _wait(2)
	_check(_fishing.state == Fishing.State.BITING, "o peixe morde")
	await _press_f()
	_check(not _fishing.is_active() and _fish_count() == 1, "um F só e o peixe está na mochila")
	await _press_f()
	_fishing.time_left = 0.0
	await _wait(2)
	_fishing.time_left = 0.0
	await _wait(2)
	_check(not _fishing.is_active() and _fish_count() == 1, "demorou: ele escapa")
	var normal := true
	for i in 60:
		_fishing.cast(_player, Vector2.UP, Vector2.ZERO, _config.available(&"farm", &"spring", 720), 2)
		_fishing.state = Fishing.State.BITING
		normal = normal and CropQuality.quality_of(_fishing.pull()) != CropQuality.NORMAL
	_check(normal, "com a vara no máximo, 60 peixes sem nenhum normal")


func _check_cancel() -> void:
	print("--- Recolher sozinho ---")
	await _go_to_pond()
	_inventory.clear()
	_hold(ItemData.FISHING_ROD)
	await _press_f()
	_player.global_position += Vector2(0, 6)
	await _wait(2)
	_check(not _fishing.is_active(), "andar recolhe a linha")
	_player.global_position -= Vector2(0, 6)
	await _wait(2)
	await _press_f()
	var was := _fishing.is_active()
	(_main.call("get_hotbar") as Hotbar).select(5)
	await _wait(2)
	_check(was and not _fishing.is_active(), "trocar de item também")


func _go_to_pond() -> void:
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _wait(4)
	_clock.set_time(1, 720)
	var pond := _regions.get_current_instance().get_node("Pond") as Node2D
	_player.global_position = pond.global_position + Vector2(0, 44)
	_player.get_node("Sprite").call("set_facing", Vector2.UP)
	await _wait(3)


func _ids(place: StringName, season: StringName, minute: int) -> Array:
	return _config.available(place, season, minute).map(func(f: Dictionary) -> StringName: return f["id"])


func _energy() -> float:
	return float((_main.get("_energy") as PlayerEnergy).get_energy())


func _fish_count() -> int:
	var total := 0
	for id in _config.ids():
		for quality in CropQuality.ALL:
			total += _inventory.get_count(CropQuality.item_for(id, quality))
	return total


## Poe um item na primeira casa da barra e escolhe essa casa.
func _hold(id: StringName) -> void:
	_inventory.clear()
	_inventory.add_item(id, 1)
	(_main.call("get_hotbar") as Hotbar).select(0)


func _press_f() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"use_tool"
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _wait(1)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["[ OK ]" if ok else "[FALHA]", what])
	if not ok:
		_failures += 1
