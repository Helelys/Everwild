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
	print("=== Validação da Etapa 18 (cortar árvores e quebrar pedras) ===")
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
	await _check_bush()
	await _check_hold()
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
	_check(CONFIG.tree_hits == 4 and CONFIG.small_rock_hits == 1 and CONFIG.medium_rock_hits == 3 and CONFIG.energy_per_hit == 2,
		"árvore 4 golpes, pedra pequena 1, média 3, 2 de energia por golpe (gathering.tres)")
	_check(CONFIG.wood_min == 3 and CONFIG.wood_max == 5 and CONFIG.small_rock_stone == 1 and CONFIG.medium_rock_stone == 3,
		"madeira 3-5, pedra 1 (pequena) ou 3 (média)")
	_check(InputMap.has_action(&"use_tool"), "ação use_tool no Input Map")
	var has_f := false
	for ev in InputMap.action_get_events(&"use_tool"):
		if ev is InputEventKey and (ev as InputEventKey).physical_keycode == KEY_F:
			has_f = true
	_check(has_f, "use_tool na tecla F")
	_check(ItemData.has_item(ItemData.WOOD) and ItemData.has_item(ItemData.STONE)
		and ResourceLoader.exists(ItemData.icon_path(ItemData.WOOD))
		and ResourceLoader.exists(ItemData.icon_path(ItemData.STONE)), "itens Madeira e Pedra com ícones")
	var tree := (load("res://scenes/world/props/tree.tscn") as PackedScene).instantiate()
	var rock := (load("res://scenes/world/props/rock.tscn") as PackedScene).instantiate()
	var bush := (load("res://scenes/world/props/bush.tscn") as PackedScene).instantiate()
	_check(Gathering.kind_of(tree) == Gathering.KIND_WOOD and Gathering.kind_of(rock) == Gathering.KIND_STONE
		and Gathering.kind_of(bush) == Gathering.KIND_BUSH
		and Gathering.roll_drop_count(bush, CONFIG, RandomNumberGenerator.new()) == 0, "árvore dá madeira, pedra dá pedra, arbusto nada")
	(rock as WorldRock).row = 3
	var broken: Array[bool] = []
	for i in 3:
		broken.append(bool(Gathering.hit(rock, CONFIG)["broken"]))
	_check(broken == [false, false, true] and Gathering.kind_of(rock) == &"",
		"pedra média quebra no terceiro golpe e deixa de ser alvo")
	for n in [tree, rock, bush]:
		n.free()


## Arbusto da fazenda: uma machadada, nada cai; com a picareta ele nao e' alvo.
func _check_bush() -> void:
	print("--- Arbusto ---")
	var bush := _find(Gathering.KIND_BUSH, "Bush_")
	_check(bush != null, "há arbustos na fazenda")
	var where := bush.global_position
	await _stand_below(bush)
	_equip(ItemData.PICKAXE)
	_check(_main.call("get_gather_target") != bush, "com a picareta o arbusto não é alvo")
	_equip(ItemData.AXE)
	_check(_main.call("get_gather_target") == bush, "com o machado, sim")
	var pack := _inventory.get_slots().duplicate(true)
	var before := _energy.get_energy()
	var bush_name := String(bush.name)
	_check(_main.call("use_tool")["performed"], "o machado golpeia o arbusto")
	if "foto" in OS.get_cmdline_user_args():
		await _wait_seconds(CONFIG.swing_duration * 0.75)
		await _photo("arbusto_machadada")
	await _wait_seconds(CONFIG.swing_duration + 0.5)
	_check(not is_instance_valid(bush) and before - _energy.get_energy() == CONFIG.energy_per_hit, "some com 1 golpe, pela energia de sempre")
	var drops := _regions.get_current_instance().find_children("*", "ItemDrop", true, false).filter(func(drop: Node) -> bool:
		return (drop as Node2D).global_position.distance_to(where) < 40.0)
	_check(drops.is_empty() and _inventory.get_slots() == pack, "não cai nada")
	var farm := _regions.get_current_instance()
	_check(bush_name in SaveGame.snapshot_region(farm, farm.scene_file_path).get("removidos", []), "e não volta no jogo salvo")
	await _photo("arbusto_quebrado")


func _photo(tag: String) -> void:
	if not "foto" in OS.get_cmdline_user_args():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://production/qa/evidence/%s.png" % tag)


func _check_farm_stones() -> void:
	print("--- Pedras na fazenda ---")
	var farm := _regions.get_current_instance()
	var stones := 0
	for child in farm.get_node(RegionBase.ENTITIES_NODE).get_children():
		if String(child.name).begins_with("Stone_") and Gathering.kind_of(child) == Gathering.KIND_STONE:
			stones += 1
	_check(stones >= 20, "pedras quebráveis espalhadas na fazenda (%d)" % stones)


## Coloca o jogador logo abaixo de `target`, olhando para cima.
func _stand_below(target: Node2D) -> void:
	_player.global_position = target.global_position + Vector2(0, 14)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await _wait_physics(3)


## `row`: so' pedras dessa linha (0 = qualquer).
func _find(kind: StringName, prefix: String, row: int = 0) -> Node2D:
	var farm := _regions.get_current_instance()
	var best: Node2D
	for child in farm.get_node(RegionBase.ENTITIES_NODE).get_children():
		if String(child.name).begins_with(prefix) and Gathering.kind_of(child) == kind \
				and (row == 0 or Gathering.rock_row(child) == row):
			var n := child as Node2D
			# Alvo com espaco livre embaixo (nada colado), para o jogador ficar ali.
			if best == null or n.position.y > best.position.y:
				best = n
	return best


## Poe a ferramenta no 1o espaco da barra e escolhe esse espaco (como o
## jogador faria pegando a ferramenta no bau e apertando 1). Desde 2026-12-20
## cada alvo precisa da ferramenta certa.
func _equip(item_id: StringName) -> void:
	if not _inventory.has_item(item_id):
		_inventory.add_item(item_id, 1)
	for i in _inventory.get_slots().size():
		var slot = _inventory.get_slot(i)
		if slot != null and slot["id"] == item_id:
			_inventory.swap_slots(i, 0)
			break
	var hotbar: Hotbar = _main.call("get_hotbar")
	hotbar.select(1)
	hotbar.select(0)


## Golpeia `target` ate' quebrar; devolve quantos golpes foram dados.
func _break(target: Node2D, item_id: StringName) -> Dictionary:
	_equip(ItemData.AXE if item_id == ItemData.WOOD else ItemData.PICKAXE)
	await _stand_below(target)
	var found: Node2D = _main.call("get_gather_target")
	_check(found == target, "o alvo a frente do jogador é %s" % target.name)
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
	print("--- Árvore ---")
	var tree := _find(Gathering.KIND_WOOD, "Tree_")
	if tree == null:
		_check(false, "árvore na fazenda")
		return
	# Ferramenta errada: aviso e nada gasto.
	await _stand_below(tree)
	_equip(ItemData.PICKAXE)
	var energy_before := _energy.get_energy()
	var wrong: Dictionary = _main.call("use_tool")
	_check(not wrong["performed"] and String(wrong["message"]).contains("machado") and not _player.is_swinging(),
		"picareta na árvore: aviso \"%s\" e nenhum golpe" % wrong["message"])
	_check(_energy.get_energy() == energy_before and Gathering.hits_taken(tree) == 0, "ferramenta errada não gasta energia")
	var r: Dictionary = await _break(tree, ItemData.WOOD)
	_check(r["swings"] == CONFIG.tree_hits, "árvore derrubada em %d golpes" % r["swings"])
	_check(r["tool_ok"], "golpe com o machadinho")
	_check(r["energy_used"] == CONFIG.tree_hits * CONFIG.energy_per_hit, "gastou %d de energia" % r["energy_used"])
	# Alem da madeira, cada arvore deixa a semente para replantar.
	var wood: int = int(r["drops"]) - CONFIG.seeds_per_tree
	_check(wood >= CONFIG.wood_min and wood <= CONFIG.wood_max, "caiu %d madeira no chão" % wood)
	await _wait_seconds(0.4)
	_check(not is_instance_valid(tree), "a árvore some (não renasce)")
	await _wait_seconds(1.6)
	var got := _inventory.get_count(ItemData.WOOD) - int(r["count_before"])
	_check(_inventory.get_count(&"tree_seed") == CONFIG.seeds_per_tree, "a árvore deixou 1 semente")
	_check(got == wood, "a madeira foi atraida para a mochila (%d)" % got)


func _check_stone() -> void:
	print("--- Pedra ---")
	var stone := _find(Gathering.KIND_STONE, "Stone_", 3)
	if stone == null:
		_check(false, "pedra na fazenda")
		return
	await _stand_below(stone)
	_equip(ItemData.AXE)
	var wrong: Dictionary = _main.call("use_tool")
	_check(not wrong["performed"] and String(wrong["message"]).contains("picareta"),
		"machado na pedra: aviso \"%s\"" % wrong["message"])
	var r: Dictionary = await _break(stone, ItemData.STONE)
	_check(r["swings"] == CONFIG.medium_rock_hits, "pedra quebrada em %d golpes" % r["swings"])
	_check(r["tool_ok"], "golpe com a picareta")
	_check(r["energy_used"] == CONFIG.medium_rock_hits * CONFIG.energy_per_hit, "gastou %d de energia" % r["energy_used"])
	_check(r["drops"] == CONFIG.medium_rock_stone, "caiu %d pedra no chão" % r["drops"])
	await _wait_seconds(2.0)
	var got := _inventory.get_count(ItemData.STONE) - int(r["count_before"])
	_check(got == r["drops"], "a pedra foi atraida para a mochila (%d)" % got)


## Segurar F: os golpes se emendam ate' a arvore cair; soltar para.
func _check_hold() -> void:
	print("--- Segurar F ---")
	_energy.refill()
	var tree := _find(Gathering.KIND_WOOD, "Tree_")
	if tree == null:
		_check(false, "outra árvore na fazenda")
		return
	_equip(ItemData.AXE)
	await _stand_below(tree)
	_check(_main.call("get_gather_target") == tree, "o alvo é %s" % tree.name)
	var energy_before := _energy.get_energy()
	_press_tool(true)
	var waited := 0.0
	while is_instance_valid(tree) and Gathering.kind_of(tree) != &"" and waited < 4.0:
		await _wait_seconds(0.1)
		waited += 0.1
	_check(Gathering.kind_of(tree) == &"", "segurando F a árvore cai sozinha (%.1f s)" % waited)
	_check(waited <= CONFIG.swing_duration * CONFIG.tree_hits + 0.6,
		"golpes emendados, sem pausa entre eles (%.1f s para %d golpes)" % [waited, CONFIG.tree_hits])
	_check(energy_before - _energy.get_energy() >= CONFIG.tree_hits * CONFIG.energy_per_hit,
		"cada golpe gastou energia")
	_press_tool(false)
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	var after_release := _energy.get_energy()
	await _wait_seconds(CONFIG.swing_duration * 2.0)
	_check(not _main.call("is_tool_held") and not _player.is_swinging(), "soltando F os golpes param")
	_check(_energy.get_energy() == after_release, "parado, não gasta mais energia")
	# Sem energia, segurar F para de tentar (aviso uma vez so').
	var stone := _find(Gathering.KIND_STONE, "Stone_", 3)
	if stone != null:
		_equip(ItemData.PICKAXE)
		await _stand_below(stone)
		_energy.set_energy(3)
		_press_tool(true)
		await _wait_seconds(CONFIG.swing_duration * 3.0)
		_check(_energy.get_energy() == 1 and not _main.call("is_tool_held"),
			"segurando F sem energia: golpeia o que dá e para")
		_press_tool(false)
	_energy.refill()
	await _wait_seconds(2.0)


## Aperta (ou solta) a tecla de golpear como o jogador faria.
func _press_tool(pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = &"use_tool"
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _check_tired() -> void:
	print("--- Sem energia ---")
	var stone := _find(Gathering.KIND_STONE, "Stone_", 3)
	if stone == null:
		return
	_equip(ItemData.PICKAXE)
	await _stand_below(stone)
	_energy.set_energy(1)
	var hits_before := Gathering.hits_taken(stone)
	var result: Dictionary = _main.call("use_tool")
	_check(not result["performed"] and String(result["message"]).contains("cansado"), "sem energia não golpeia")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(Gathering.hits_taken(stone) == hits_before and _energy.get_energy() == 1, "a pedra não leva golpe e a energia não muda")
	_energy.refill()
	# Clareira do ponto inicial (21..29 x 17..24): nada para golpear.
	_player.global_position = Vector2(25 * 16 + 8, 19 * 16 + 8)
	await _wait_physics(3)
	_check(_main.call("get_gather_target") == null, "na clareira não há alvo")
	var before := _energy.get_energy()
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(_energy.get_energy() == before, "golpe no ar não gasta energia")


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
	_check(_main.call("get_gather_target") == null, "na floresta as árvores não podem ser cortadas")
