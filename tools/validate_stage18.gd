extends SceneTree
## Etapa 18 (2026-12-20): cortar arvores e quebrar pedras com a tecla F.
## Golpes por arvore e pedra, energia gasta, ferramenta certa, materiais que
## caem e sao atraidos para a mochila, pedras na fazenda e os limites (fora
## da fazenda e sem energia nada acontece).
##   godot --headless --path . --script res://tools/validate_stage18.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CONFIG := preload("res://assets/data/gathering.tres")
const GATHER_SEED := 7

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _player: Player
var _energy: PlayerEnergy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 18 (cortar arvores e quebrar pedras) ===")
	_check_static()
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_player = _regions.get_player() as Player
	_energy = _main.call("get_energy")
	_main.call("set_gather_seed", GATHER_SEED)
	_main.get_node("GameUI").close_panels()
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(4)
	_check_farm_stones()
	await _check_tree()
	await _check_stone()
	await _check_tired()
	await _check_outside_farm()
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


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds, true, true).timeout


func _finish() -> void:
	GameState.clear_selection()
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
		quit(1)


func _check_static() -> void:
	print("--- Regras ---")
	_check(CONFIG.tree_hits == 4 and CONFIG.rock_hits == 2 and CONFIG.energy_per_hit == 2,
		"arvore 4 golpes, pedra 2, 2 de energia por golpe (gathering.tres)")
	_check(CONFIG.wood_min == 3 and CONFIG.wood_max == 5 and CONFIG.stone_min == 2 and CONFIG.stone_max == 3,
		"madeira 3-5, pedra 2-3")
	_check(InputMap.has_action(&"use_tool"), "acao use_tool no Input Map")
	var has_f := false
	for ev in InputMap.action_get_events(&"use_tool"):
		if ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_F:
			has_f = true
	_check(has_f, "use_tool na tecla F")
	_check(ItemData.has_item(ItemData.WOOD) and ItemData.has_item(ItemData.STONE)
		and ResourceLoader.exists(ItemData.icon_path(ItemData.WOOD))
		and ResourceLoader.exists(ItemData.icon_path(ItemData.STONE)), "itens Madeira e Pedra com icones")
	var tree := (load("res://scenes/world/props/tree.tscn") as PackedScene).instantiate()
	var rock := (load("res://scenes/world/props/rock.tscn") as PackedScene).instantiate()
	var bush := (load("res://scenes/world/props/bush.tscn") as PackedScene).instantiate()
	_check(Gathering.kind_of(tree) == Gathering.KIND_WOOD and Gathering.kind_of(rock) == Gathering.KIND_STONE
		and Gathering.kind_of(bush) == &"", "arvore da madeira, pedra da pedra, arbusto nada")
	var r1 := Gathering.hit(rock, CONFIG)
	var r2 := Gathering.hit(rock, CONFIG)
	_check(not r1["broken"] and r2["broken"] and Gathering.kind_of(rock) == &"",
		"pedra quebra no segundo golpe e deixa de ser alvo")
	for n in [tree, rock, bush]:
		n.free()


func _check_farm_stones() -> void:
	print("--- Pedras na fazenda ---")
	var farm := _regions.get_current_instance()
	var stones := 0
	for child in farm.get_node(RegionBase.ENTITIES_NODE).get_children():
		if String(child.name).begins_with("Stone_") and Gathering.kind_of(child) == Gathering.KIND_STONE:
			stones += 1
	_check(stones >= 20, "pedras quebraveis espalhadas na fazenda (%d)" % stones)


## Coloca o jogador logo abaixo de `target`, olhando para cima.
func _stand_below(target: Node2D) -> void:
	_player.global_position = target.global_position + Vector2(0, 14)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await _wait_physics(3)


func _find(kind: StringName, prefix: String) -> Node2D:
	var farm := _regions.get_current_instance()
	var best: Node2D
	for child in farm.get_node(RegionBase.ENTITIES_NODE).get_children():
		if String(child.name).begins_with(prefix) and Gathering.kind_of(child) == kind:
			var n := child as Node2D
			# Alvo com espaco livre embaixo (nada colado), para o jogador ficar ali.
			if best == null or n.position.y > best.position.y:
				best = n
	return best


## Golpeia `target` ate' quebrar; devolve quantos golpes foram dados.
func _break(target: Node2D, item_id: StringName) -> Dictionary:
	await _stand_below(target)
	var found: Node2D = _main.call("get_gather_target")
	_check(found == target, "o alvo a frente do jogador e' %s" % target.name)
	var swings := 0
	var energy_before := _energy.get_energy()
	var drops_before := get_nodes_in_group(ItemDrop.GROUP).size()
	var count_before := _inventory.get_count(item_id)
	var tool_ok := true
	while is_instance_valid(target) and Gathering.kind_of(target) != &"" and swings < 10:
		var result: Dictionary = _main.call("use_tool")
		if not bool(result.get("performed", false)):
			break
		swings += 1
		var expected := ToolSwing.TOOL_AXE if item_id == ItemData.WOOD else ToolSwing.TOOL_PICKAXE
		tool_ok = tool_ok and _player.is_swinging() and _player.get_tool_swing().tool == expected
		await _wait_seconds(CONFIG.swing_duration + 0.05)
	var drops := get_nodes_in_group(ItemDrop.GROUP).size() - drops_before
	return {"swings": swings, "energy_used": energy_before - _energy.get_energy(), "drops": drops,
		"count_before": count_before, "tool_ok": tool_ok}


func _check_tree() -> void:
	print("--- Arvore ---")
	var tree := _find(Gathering.KIND_WOOD, "Tree_")
	if tree == null:
		_check(false, "arvore na fazenda")
		return
	var r: Dictionary = await _break(tree, ItemData.WOOD)
	_check(r["swings"] == CONFIG.tree_hits, "arvore derrubada em %d golpes" % r["swings"])
	_check(r["tool_ok"], "golpe com o machadinho")
	_check(r["energy_used"] == CONFIG.tree_hits * CONFIG.energy_per_hit, "gastou %d de energia" % r["energy_used"])
	_check(r["drops"] >= CONFIG.wood_min and r["drops"] <= CONFIG.wood_max, "caiu %d madeira no chao" % r["drops"])
	await _wait_seconds(0.4)
	_check(not is_instance_valid(tree), "a arvore some (nao renasce)")
	await _wait_seconds(1.6)
	var got := _inventory.get_count(ItemData.WOOD) - int(r["count_before"])
	_check(got == r["drops"], "a madeira foi atraida para a mochila (%d)" % got)


func _check_stone() -> void:
	print("--- Pedra ---")
	var stone := _find(Gathering.KIND_STONE, "Stone_")
	if stone == null:
		_check(false, "pedra na fazenda")
		return
	var r: Dictionary = await _break(stone, ItemData.STONE)
	_check(r["swings"] == CONFIG.rock_hits, "pedra quebrada em %d golpes" % r["swings"])
	_check(r["tool_ok"], "golpe com a picareta")
	_check(r["energy_used"] == CONFIG.rock_hits * CONFIG.energy_per_hit, "gastou %d de energia" % r["energy_used"])
	_check(r["drops"] >= CONFIG.stone_min and r["drops"] <= CONFIG.stone_max, "caiu %d pedra no chao" % r["drops"])
	await _wait_seconds(2.0)
	var got := _inventory.get_count(ItemData.STONE) - int(r["count_before"])
	_check(got == r["drops"], "a pedra foi atraida para a mochila (%d)" % got)


func _check_tired() -> void:
	print("--- Sem energia ---")
	var stone := _find(Gathering.KIND_STONE, "Stone_")
	if stone == null:
		return
	await _stand_below(stone)
	_energy.set_energy(1)
	var result: Dictionary = _main.call("use_tool")
	_check(not result["performed"] and String(result["message"]).contains("cansado"), "sem energia nao golpeia")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(Gathering.hits_taken(stone) == 0 and _energy.get_energy() == 1, "a pedra nao leva golpe e a energia nao muda")
	_energy.refill()
	# Clareira do ponto inicial (21..29 x 17..24): nada para golpear.
	_player.global_position = Vector2(25 * 16 + 8, 19 * 16 + 8)
	await _wait_physics(3)
	_check(_main.call("get_gather_target") == null, "na clareira nao ha' alvo")
	var before := _energy.get_energy()
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(_energy.get_energy() == before, "golpe no ar nao gasta energia")


func _check_outside_farm() -> void:
	print("--- Fora da fazenda ---")
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait_physics(4)
	var forest := _regions.get_current_instance()
	var tree: Node2D
	for child in forest.get_node(RegionBase.ENTITIES_NODE).get_children():
		if Gathering.kind_of(child) == Gathering.KIND_WOOD:
			tree = child
			break
	if tree != null:
		await _stand_below(tree)
	_check(_main.call("get_gather_target") == null, "na floresta as arvores nao podem ser cortadas")
