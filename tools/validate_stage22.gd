extends SceneTree
## Validacao da Etapa 22 (2026-12-21): a venda nova com a casa do Lauro dentro,
## a ferraria do Mestre Bras, as melhorias das ferramentas e as salas novas do
## hospital e do Centro de Pesquisa.
##   godot --headless --path . --script res://tools/validate_stage22.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const GATHERING := preload("res://assets/data/gathering.tres")
const UPGRADES := preload("res://assets/data/tool_upgrades.tres")
const MATERIALS: Array[StringName] = [ItemData.COPPER_ORE, ItemData.EMERALD_ORE, ItemData.OBSIDIAN_ORE,
	ItemData.WOOD, ItemData.STONE]
## Passo da busca de caminho (px) e raio dos pes do jogador.
const STEP := 4

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	print("[ OK ] " if condition else "[FALHA] ", description)
	if not condition:
		_failures += 1


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _run() -> void:
	print("=== Validação da Etapa 22 (ferreiro e venda) ===")
	_check_rules()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(6)
	var regions := main.get_node("Regions") as RegionManager
	await _check_civic(regions)
	await _check_rooms(regions)
	await _check_smith(main, regions)
	main.queue_free()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_rules() -> void:
	print("--- Regras ---")
	for ore in OreCatalog.ALL:
		var id := StringName("%s_ore" % ore)
		_check(ItemData.has_item(id) and ItemData.icon(id) != null, "minério %s é um item, com ícone" % id)
	var upgrades := ToolUpgrades.new(UPGRADES)
	_check(upgrades.tools() == ([ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN, ItemData.HOE,
		ItemData.SICKLE, ItemData.FISHING_ROD] as Array[StringName]),
		"as cinco ferramentas e a vara podem ser melhoradas")
	var valid := true
	var ores_needed := true
	for tool_id in upgrades.tools():
		for step: Dictionary in UPGRADES.tools[tool_id]:
			var has_ore := false
			for material: StringName in step["materials"]:
				valid = valid and ItemData.has_item(material)
				has_ore = has_ore or String(material).ends_with("_ore")
			ores_needed = ores_needed and has_ore
			for property: StringName in step["changes"]:
				valid = valid and property in GATHERING
	_check(valid, "todos os materiais e efeitos do arquivo existem")
	_check(ores_needed, "toda melhoria pede minério")

	var inventory := Inventory.new()
	var economy := Economy.new()
	root.add_child(inventory)
	root.add_child(economy)
	economy.remove_coins(economy.get_coins())
	_check(not upgrades.upgrade(ItemData.AXE, inventory, economy)["performed"], "sem a ferramenta, nada feito")
	inventory.add_item(ItemData.AXE)
	economy.add_coins(1000)
	inventory.add_item(ItemData.WOOD, 10)
	var refused := upgrades.upgrade(ItemData.AXE, inventory, economy)
	_check(not refused["performed"] and economy.get_coins() == 1000 and inventory.get_count(ItemData.WOOD) == 10,
		"sem minério: recusa e não gasta nada (%s)" % refused["message"])
	inventory.add_item(ItemData.COPPER_ORE, 5)
	economy.remove_coins(900)
	_check(not upgrades.upgrade(ItemData.AXE, inventory, economy)["performed"]
		and inventory.get_count(ItemData.COPPER_ORE) == 5, "sem moedas: recusa e não gasta os materiais")
	economy.add_coins(900)
	var done := upgrades.upgrade(ItemData.AXE, inventory, economy)
	_check(done["performed"] and economy.get_coins() == 850 and inventory.get_count(ItemData.COPPER_ORE) == 0
		and inventory.get_count(ItemData.WOOD) == 0 and inventory.get_count(ItemData.AXE) == 1,
		"melhoria cobra moedas e materiais e devolve o machado")
	_check(upgrades.gathering(GATHERING).tree_hits == 3 and GATHERING.tree_hits == 4,
		"machado nível 2: 3 golpes por árvore; o arquivo original não muda")

	for material in MATERIALS:
		inventory.add_item(material, 60)
	inventory.add_item(ItemData.PICKAXE)
	inventory.add_item(ItemData.WATERING_CAN)
	inventory.add_item(ItemData.HOE)
	inventory.add_item(ItemData.SICKLE)
	inventory.add_item(ItemData.FISHING_ROD)
	economy.add_coins(5000)
	for tool_id in upgrades.tools():
		while not upgrades.is_maxed(tool_id):
			if not upgrades.upgrade(tool_id, inventory, economy)["performed"]:
				break
	var best := upgrades.gathering(GATHERING)
	_check(best.tree_hits == 2 and best.medium_rock_hits == 1 and best.watering_can_capacity == 50 and best.boulders_breakable,
		"tudo no máximo: árvore 2 golpes, pedra média 1, regador 50, rochedos quebram")
	_check(best.hoe_length == 3 and best.sickle_side_plots == 2 and best.sickle_rows == 2 and GATHERING.hoe_length == 1,
		"enxada ara 3 em linha e foice colhe 2 fileiras de 5")
	_check(best.water_side_plots == 1 and GATHERING.water_side_plots == 0, "só o regador melhorado (de bronze) molha 3 blocos")
	_check(not upgrades.upgrade(ItemData.AXE, inventory, economy)["performed"], "nível máximo não sobe mais")

	for row: int in [4, 5]:
		var rock := (load("res://scenes/world/props/rock.tscn") as PackedScene).instantiate() as WorldRock
		rock.row = row
		root.add_child(rock)
		_check(Gathering.is_unbreakable(rock, GATHERING) and not Gathering.hit(rock, GATHERING)["broken"],
			"rochedo da linha %d resiste a picareta comum" % row)
		var hits := 0
		var broken := false
		while not broken and hits < 20:
			broken = Gathering.hit(rock, best)["broken"]
			hits += 1
		_check(broken and hits == Gathering.hits_needed(rock, best)
			and Gathering.roll_drop_count(rock, best, RandomNumberGenerator.new()) > GATHERING.medium_rock_stone,
			"com a picareta no máximo, a linha %d quebra em %d golpes" % [row, hits])
		rock.free()
	inventory.queue_free()
	economy.queue_free()


## Anda pela sala a partir da entrada (busca em grade) e confere o que se alcanca.
func _check_rooms(regions: RegionManager) -> void:
	print("--- Salas ---")
	var player := regions.get_player() as Player
	regions.change_region(&"shop", &"from_town")
	await _physics(4)
	var shop := regions.get_current_instance()
	var lauro := shop.find_child("Npc_Lauro", true, false) as Npc
	var reach := _reachable(shop, player)
	_check(_near(reach, lauro.global_position + Vector2(0, 36), 10.0), "da entrada chega-se ao balcão do Lauro")
	_check(_near(reach, Vector2(300, 120), 6.0), "pela passagem entra-se na casa do Lauro")
	_check(_near(reach, Vector2(384, 120), 6.0), "dá para andar pela casa, até a cama")
	_check(_near(reach, Vector2(144, 162), 6.0), "e voltar para a porta da rua")
	var outside := false
	for point: Vector2 in reach:
		outside = outside or not Rect2(16, 56, 416, 136).has_point(point)
	_check(not outside, "ninguém atravessa as paredes da venda")
	for prop_name: String in ["ShopCounter", "HomeBed", "HomeStove", "HomeTable"]:
		_check(shop.find_child(prop_name, true, false) != null, "%s na sala" % prop_name)
	_check(get_nodes_in_group(&"beds").filter(func(n: Node) -> bool: return shop.is_ancestor_of(n)).is_empty(),
		"a cama do Lauro não serve para o jogador dormir")

	regions.change_region(&"smithy", &"from_town")
	await _physics(4)
	var smithy := regions.get_current_instance()
	var bras := smithy.find_child("Npc_Bras", true, false) as Npc
	reach = _reachable(smithy, player)
	_check(bras != null and _near(reach, bras.global_position + Vector2(0, 36), 10.0), "da entrada chega-se ao balcão do ferreiro")
	outside = false
	for point: Vector2 in reach:
		outside = outside or not Rect2(48, 56, 224, 136).has_point(point)
	_check(not outside, "ninguém atravessa as paredes da ferraria")
	var forge := smithy.find_child("Forge", true, false)
	_check(forge != null and (forge.get_node("Sprite") as AnimatedSprite2D).is_playing(), "o fogo da forja está aceso")


## Hospital e Centro de Pesquisa novos: mesma planta, tudo alcancavel.
func _check_civic(regions: RegionManager) -> void:
	print("--- Hospital e Centro de Pesquisa ---")
	var player := regions.get_player() as Player
	var rooms := {
		&"hospital": ["Npc_Clara", ["HospitalCounter", "HospitalBed3", "HealingCradle", "MedicineCabinet"],
			[Vector2(120, 100), Vector2(272, 122), Vector2(72, 146)]],
		&"house_c": ["Npc_Iara", ["LabCounter", "LabBookcase", "LabIncubator", "LabNests", "LabTelescope"],
			[Vector2(120, 100), Vector2(284, 144), Vector2(276, 100), Vector2(72, 146)]],
	}
	for id: StringName in rooms:
		regions.change_region(id, &"from_town")
		await _physics(4)
		var room := regions.get_current_instance()
		var npc := room.find_child(rooms[id][0], true, false) as Npc
		var reach := _reachable(room, player)
		_check(npc != null and _near(reach, npc.global_position + Vector2(0, 36), 10.0), "%s: chega-se ao balcão" % id)
		for prop_name: String in rooms[id][1]:
			_check(room.find_child(prop_name, true, false) != null, "%s: %s na sala" % [id, prop_name])
		for spot: Vector2 in rooms[id][2]:
			_check(_near(reach, spot, 8.0), "%s: dá para andar até %s" % [id, spot])
		var outside := false
		for point: Vector2 in reach:
			outside = outside or not Rect2(16, 56, 320, 136).has_point(point)
		_check(not outside, "%s: ninguém atravessa as paredes" % id)
		player.global_position = npc.global_position + Vector2(0, 36)
		player.get_node("Sprite").call("set_facing", Vector2.UP)
		await _physics(4)
		_check(npc.can_talk(), "%s: do balcão dá para conversar" % id)


func _reachable(region: Node2D, player: Player) -> Dictionary:
	var shape := (player.get_node("CollisionShape2D") as CollisionShape2D)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape.shape
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	var space := region.get_world_2d().direct_space_state
	var start := player.global_position.snapped(Vector2(STEP, STEP))
	var seen := {start: true}
	var open: Array[Vector2] = [start]
	while not open.is_empty() and seen.size() < 8000:
		var at: Vector2 = open.pop_back()
		for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var next := at + dir * STEP
			if seen.has(next):
				continue
			query.transform = Transform2D(0.0, next + shape.position)
			if space.intersect_shape(query, 1).is_empty():
				seen[next] = true
				open.append(next)
	return seen


func _near(points: Dictionary, target: Vector2, distance: float) -> bool:
	for point: Vector2 in points:
		if point.distance_to(target) <= distance:
			return true
	return false


func _check_smith(main: Node, regions: RegionManager) -> void:
	print("--- Ferreiro ---")
	var ui: CanvasLayer = main.get_node("GameUI")
	var inventory := main.get_node("Inventory") as Inventory
	var economy := main.get_node("Economy") as Economy
	var player := regions.get_player() as Player
	var bras := regions.get_current_instance().find_child("Npc_Bras", true, false) as Npc
	player.global_position = bras.global_position + Vector2(0, 36)
	player.get_node("Sprite").call("set_facing", Vector2.UP)
	await _physics(4)
	_check(bras.can_talk() and bras.service == Npc.SERVICE_SMITH, "do balcão dá para falar com o ferreiro")
	bras.talk()
	await _physics(2)
	var box: Control = ui.call("get_dialog_box")
	for i in 20:
		if not box.call("is_open"):
			break
		box.call("advance")
	await _physics(2)
	var panel: Control = ui.call("get_smith_panel")
	_check(panel.call("is_open") and ui.call("is_panel_open"), "depois da conversa abre o painel de melhorias")
	var button := panel.find_child("Row_watering_can", true, false).get_node("UpgradeButton") as Button
	_check(button.disabled, "sem minério o botão fica apagado")
	var frame := panel.get_node("Frame") as Control
	_check(frame.get_global_rect().encloses(button.get_global_rect()), "os botões cabem na moldura do painel")
	var last := (panel.find_child("Row_fishing_rod", true, false).get_node("UpgradeButton") as Button).get_global_rect()
	var hotbar := main.call("get_hotbar") as Control
	_check(frame.get_global_rect().encloses(last) and not frame.get_global_rect().intersects(hotbar.get_global_rect()),
		"as seis linhas cabem no painel, sem cobrir a barra")
	inventory.add_item(ItemData.WATERING_CAN)
	inventory.add_item(ItemData.COPPER_ORE, 4)
	economy.add_coins(500)
	await _physics(1)
	_check(not button.disabled, "com tudo na mochila o botão acende")
	main.call("set_can_water", 3)
	button.pressed.emit()
	await _physics(1)
	_check(int(main.call("get_can_water")) == 35 and is_equal_approx(float(main.call("get_can_water_ratio")), 1.0),
		"o regador melhorado leva 35 regadas e volta cheio")
	_check(button.disabled and String(panel.call("get_message_text")).contains("subiu de nível"), "o painel avisa e pede o próximo nível")
	panel.call("close")
	await _physics(2)
	_check(not bras.is_talking() and player.is_control_enabled() and not ui.call("is_panel_open"),
		"fechar o painel encerra a conversa e solta o jogador")
