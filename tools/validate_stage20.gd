extends SceneTree
## Validacao da Etapa 20 (2026-12-21): pedras V2 por linha (pegar, 1 golpe,
## 3 golpes, dura demais) e o tremor do personagem ao bater num rochedo.
##   godot --headless --path . --script res://tools/validate_stage20.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ROCK_SCENE := "res://scenes/world/props/rock.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CONFIG: GatheringConfig = preload("res://assets/data/gathering.tres")
## Clareira livre do ponto inicial da fazenda.
const TEST_POINT := Vector2(25 * 16 + 8, 19 * 16)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _player: Player
var _energy: PlayerEnergy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa 20 (pedras V2 e tremor) ===")
	_check_art()
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_player = _regions.get_player() as Player
	_energy = _main.call("get_energy")
	_main.get_node("GameUI").close_panels()
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(4)
	_check_map("fazenda", 5)
	await _check_pebble()
	await _check_breakable(2, CONFIG.small_rock_hits, CONFIG.small_rock_stone)
	await _check_breakable(3, CONFIG.medium_rock_hits, CONFIG.medium_rock_stone)
	for row: int in [4, 5]:
		await _check_boulder(row, ItemData.PICKAXE)
	await _check_boulder(4, ItemData.AXE)
	await _check_boulder_hold()
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _physics(4)
	_check_map("floresta", 5)
	await _check_forest_pebble()
	_main.queue_free()
	await _physics(2)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	print("[OK] " if condition else "[FALHA] ", description)
	if not condition:
		_failures += 1


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _check_art() -> void:
	print("--- Arte ---")
	var found := 0
	for row in range(1, 6):
		for col in range(1, WorldRock.ROW_COUNTS[row - 1] + 1):
			if ResourceLoader.exists(WorldRock.TEXTURE_PATH % [row, col]):
				found += 1
	_check(found == 32, "as 32 pedras da referência existem (%d)" % found)


func _check_map(label: String, min_rows: int) -> void:
	print("--- Mapa: %s ---" % label)
	var counts := {}
	var flat := true
	for child in _regions.get_current_instance().get_node(RegionBase.ENTITIES_NODE).get_children():
		if child is WorldRock:
			var rock := child as WorldRock
			counts[rock.row] = int(counts.get(rock.row, 0)) + 1
			var texture := (rock.get_node("Sprite") as Sprite2D).texture
			# Nas regioes em pixel fino a pedra usa o desenho novo da mesma linha e coluna.
			var path := WorldRock.TEXTURE_PATH % [rock.row, rock.col]
			if FineNature.applies_to(rock):
				path = FineNature.path_for(path)
			flat = flat and texture != null and texture.resource_path == path
	_check(counts.size() >= min_rows, "%s tem pedras das 5 linhas %s" % [label, counts])
	_check(flat, "cada pedra mostra a imagem da sua linha e coluna")


## Cria uma pedra de teste na clareira, com o jogador embaixo olhando para ela.
func _spawn_rock(row: int) -> WorldRock:
	var rock := (load(ROCK_SCENE) as PackedScene).instantiate() as WorldRock
	rock.row = row
	rock.col = 1
	rock.position = TEST_POINT
	_regions.get_current_instance().get_node(RegionBase.ENTITIES_NODE).add_child(rock)
	await _face_up(rock)
	return rock


func _face_up(target: Node2D) -> void:
	_player.global_position = target.global_position + Vector2(0, 13)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await _physics(3)


func _equip(item_id: StringName) -> void:
	if not _inventory.has_item(item_id):
		_inventory.add_item(item_id, 1)
	var hotbar: Hotbar = _main.call("get_hotbar")
	for i in Hotbar.SLOTS:
		if hotbar.get_slot_item(i) == item_id:
			hotbar.select(i)


func _empty_hand() -> void:
	var hotbar: Hotbar = _main.call("get_hotbar")
	for i in Hotbar.SLOTS:
		if hotbar.get_slot_item(i) == &"":
			hotbar.select(i)
			return


func _check_pebble() -> void:
	print("--- Linha 1: 1 golpe de picareta ---")
	_empty_hand()
	_energy.refill()
	var before := _inventory.get_count(ItemData.STONE)
	var rock := await _spawn_rock(1)
	_check(_main.call("get_gather_target") == rock, "a pedrinha é o alvo")
	_check(not _main.call("use_tool")["performed"] and not rock.has_meta(Gathering.BROKEN_META), "de mão vazia a pedrinha não sai do chão")
	_equip(ItemData.AXE)
	_check(not _main.call("use_tool")["performed"] and not rock.has_meta(Gathering.BROKEN_META), "com o machado também não")
	rock.queue_free()
	await _physics(2)
	_check(_inventory.get_count(ItemData.STONE) == before and _energy.get_energy() == _energy.get_max(), "e nada é gasto nem ganho")
	await _check_breakable(1, 1, CONFIG.pebble_stone)


func _check_breakable(row: int, hits: int, stones: int) -> void:
	print("--- Linha %d: %d golpe(s), %d pedra(s) ---" % [row, hits, stones])
	_equip(ItemData.PICKAXE)
	_energy.refill()
	var before := _inventory.get_count(ItemData.STONE)
	var rock := await _spawn_rock(row)
	var swings := 0
	while is_instance_valid(rock) and Gathering.kind_of(rock) != &"" and swings < 8:
		if not bool((_main.call("use_tool") as Dictionary)["performed"]):
			break
		swings += 1
		await _wait(CONFIG.swing_duration + 0.05)
	_check(swings == hits, "quebrou com %d golpe(s)" % swings)
	_check(_energy.get_max() - _energy.get_energy() == hits * CONFIG.energy_per_hit, "energia gasta por golpe")
	await _wait(1.6)
	_check(_inventory.get_count(ItemData.STONE) - before == stones, "entraram %d pedra(s) na mochila"
		% (_inventory.get_count(ItemData.STONE) - before))


func _check_boulder(row: int, tool_id: StringName) -> void:
	print("--- Linha %d com %s: dura demais ---" % [row, tool_id])
	_equip(tool_id)
	_energy.refill()
	var rock := await _spawn_rock(row)
	var sprite := _player.get_node("Sprite") as PlayerAnimator
	var base := sprite.position
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and bool(result.get("too_hard", false)) and String(result["message"]).contains("dura demais"),
		"aviso: %s" % result["message"])
	var moved := 0
	var sides := {}
	var shook := false
	var waited := 0.0
	while _player.is_swinging() and waited < 3.0:
		await process_frame
		waited += root.get_process_delta_time()
		shook = shook or _player.get_tool_swing().is_recoiling()
		if sprite.position != base:
			moved += 1
			sides[signf(sprite.position.x - base.x)] = true
	_check(shook and moved > 0 and sides.has(1.0) and sides.has(-1.0), "o corpo treme para os dois lados")
	_check(not _player.is_swinging() and sprite.position == base and not sprite.is_in_action(),
		"depois do tremor volta ao normal (%.2f s)" % waited)
	_check(Gathering.kind_of(rock) == Gathering.KIND_STONE and Gathering.hits_taken(rock) == 0, "o rochedo continua inteiro")
	_check(_energy.get_energy() == _energy.get_max(), "bater no rochedo não gasta energia")
	rock.free()
	await _physics(2)


## Segurar F no rochedo: um golpe so' por aperto.
func _check_boulder_hold() -> void:
	print("--- Segurar F no rochedo ---")
	_equip(ItemData.PICKAXE)
	var rock := await _spawn_rock(5)
	_press(true)
	await _wait(CONFIG.swing_duration + CONFIG.recoil_duration + 0.3)
	_check(not _player.is_swinging() and not _main.call("is_tool_held"), "segurar F não fica batendo sem parar")
	_press(false)
	rock.free()
	await _physics(2)


func _press(pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = &"use_tool"
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _check_forest_pebble() -> void:
	print("--- Pedrinha da floresta ---")
	_equip(ItemData.PICKAXE)
	var before := _inventory.get_count(ItemData.STONE)
	var picked := false
	for child in _regions.get_current_instance().get_node(RegionBase.ENTITIES_NODE).get_children():
		if not Gathering.is_pebble(child):
			continue
		await _face_up(child as Node2D)
		if _main.call("get_gather_target") != child:
			continue
		picked = bool((_main.call("use_tool") as Dictionary)["performed"])
		break
	await _wait(1.6)
	_check(picked and _inventory.get_count(ItemData.STONE) == before + 1, "na floresta a picareta também quebra pedrinhas")
