extends SceneTree
## Validacao da praca (2026-12-21): sentar, cidade maior com fonte, bancos e
## postes, rotina dos moradores, menu com craft, baus e bancada, e o replantio
## de arvores.
## Uso: godot --headless --path . --script res://tools/validate_stage25.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CRAFTING := preload("res://assets/data/crafting.tres")
const GATHERING := preload("res://assets/data/gathering.tres")
const HAND: Array[StringName] = [&"chest_wood", &"chest_stone", &"workbench_wood", &"feed",
	&"path_stone_1", &"path_stone_2", &"path_stone_3", &"path_stone_4", &"path_stone_5", &"path_stone_6"]
const TABLE_ONLY: Array[StringName] = [&"chest_copper", &"chest_emerald", &"chest_obsidian",
	&"fertilizer", &"sprinkler_copper", &"sprinkler_emerald", &"sprinkler_obsidian", &"farm_totem", &"totem_dig", &"totem_battle"]

var _failures := 0
var _main: Node2D
var _regions: RegionManager
var _inventory: Inventory
var _player: Player
var _clock: DayClock
var _ui: CanvasLayer
var _placer: PlaceablePlacer
var _hotbar: Hotbar


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_clock = _main.call("get_day_clock") as DayClock
	_placer = _main.call("get_placeable_placer") as PlaceablePlacer
	_hotbar = _main.call("get_hotbar") as Hotbar
	_player = _regions.get_player() as Player
	_ui = _main.get("_ui")
	await _check_sitting()
	await _check_town()
	await _check_routes()
	await _check_routine()
	await _check_quest_hold()
	await _check_menu()
	await _check_crafting()
	await _check_placing()
	await _check_saplings()
	_main.queue_free()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


# ------------------------------------------------------------------ sentar

func _check_sitting() -> void:
	print("--- Sentar ---")
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(4)
	# O item da mesa tambem usa a tecla E: sai do caminho antes.
	var item := _regions.get_current_instance().get_node("Entities/TablePickup")
	item.free()
	var chair := _regions.get_current_instance().get_node("Entities/ChairLeft") as Furniture
	var seat: Dictionary = Seating.seats_of(chair)[0]
	var before := chair.global_position + Vector2(0, 8)
	await _stand(before, Vector2.UP)
	_check(not (_main.call("get_seating") as Seating).find_seat().is_empty(), "perto da cadeira aparece o E")
	await _key(KEY_E)
	var sprite := _player.get_node("Sprite") as AnimatedSprite2D
	_check(_player.is_sitting() and _player.global_position == seat["position"], "E senta na cadeira")
	_check(String(sprite.animation).begins_with("sit_"), "pose sentada (%s)" % sprite.animation)
	_check(_main.call("get_furniture_placer").take(chair)["action"] == "blocked", "a cadeira em uso não vai para a mochila")
	_check(bool(_main.call("_can_time_flow")), "o relógio continua com o jogador sentado")
	await _key(KEY_E)
	_check(not _player.is_sitting() and _player.global_position.distance_to(before) < 2.0, "E levanta no mesmo lugar")
	await _stand(before, Vector2.UP)
	await _key(KEY_E)
	await _key(KEY_S)
	_check(not _player.is_sitting() and not Seating.is_taken(seat), "andar também levanta e libera a cadeira")
	# Os 18 assentos do catalogo, nas quatro direcoes; armario e mesa nao servem.
	var wrong: Array[String] = []
	var piece := (load("res://scenes/furniture/furniture.tscn") as PackedScene).instantiate() as Furniture
	for id in FurnitureCatalog.ids():
		if FurnitureCatalog.is_bed(id):
			continue
		for side in FurnitureCatalog.ORIENTATIONS:
			piece.piece_id = id
			piece.orientation = side
			root.add_child(piece)
			var seats := Seating.seats_of(piece)
			var kind := FurnitureCatalog.kind_of(id)
			var expected := 2 if kind == &"bench" else 0 if kind in [&"storage", &"table", &"decor"] else 1
			if seats.size() != expected:
				wrong.append("%s/%d" % [id, side])
			root.remove_child(piece)
	piece.free()
	_check(wrong.is_empty(), "todo assento da loja serve para sentar; banco tem 2 lugares %s" % [wrong])


# ------------------------------------------------------------------ cidade

func _check_town() -> void:
	print("--- Cidade ---")
	_clock.set_time(1, 600)
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(4)
	var town := _town()
	_check(town.get_map_rect().size == Vector2(64, 46) * 16, "cidade maior: 64x46 tiles")
	var fountain := town.get_node_or_null("Entities/Fountain") as Node2D
	var center := town.get_map_rect().get_center()
	_check(fountain != null and absf(fountain.position.x - center.x) < 16.0, "a fonte fica no meio da cidade")
	_check((fountain.get_node("Sprite") as AnimatedSprite2D).is_playing(), "a água da fonte se mexe")
	var benches := 0
	for body in Seating.seat_bodies(town):
		if body.position.distance_to(fountain.position) < 170.0 and Seating.seats_of(body).size() == 2:
			benches += 1
	_check(benches == 8, "8 bancos de dois lugares em volta da fonte (%d)" % benches)
	var rows := {}
	for building: String in ["Shop", "Smithy", "Hospital", "FurnitureShop", "HouseA", "HouseB", "HouseC"]:
		rows[(town.get_node("Entities/%s" % building) as Node2D).position.y] = true
	_check(rows.size() == 7, "nenhum prédio na mesma fileira de outro")
	# Fonte enche o regador.
	_inventory.add_item(ItemData.WATERING_CAN, 1)
	_select(ItemData.WATERING_CAN)
	_main.call("set_can_water", 0)
	await _stand(fountain.position + Vector2(0, 8), Vector2.UP)
	var refill: Dictionary = _main.call("use_tool")
	_check(bool(refill.get("refilled", false)) and int(_main.call("get_can_water")) > 0, "a fonte enche o regador")
	_inventory.clear()
	# Banco da praca com o proprio teclado.
	var bench := town.get_node("Entities/Bench_01") as Furniture
	await _stand(bench.global_position + Vector2(-8, 9), Vector2.UP)
	await _key(KEY_E)
	_check(_player.is_sitting(), "senta no banco da praça")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_town")
	await _physics(3)
	_check(not _player.is_sitting(), "trocar de mapa levanta")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(3)
	# Postes.
	var lamps := get_nodes_in_group(LampPost.GROUP)
	_check(lamps.size() >= 8 and lamps.size() <= 15, "%d postes" % lamps.size())
	_check(not lamps.any(func(l: LampPost) -> bool: return l.is_lit()), "de dia ficam apagados")
	_clock.set_time(1, 1200)
	await _physics(2)
	_check(lamps.all(func(l: LampPost) -> bool: return l.is_lit()), "as 20:00 acendem sozinhos")
	_clock.set_time(2, 400)
	await _physics(2)
	_check(not lamps.any(func(l: LampPost) -> bool: return l.is_lit()), "de manhã apagam")


## Todo lugar de rotina tem ponto na cidade e caminho ate' ele, e todo morador
## consegue sair de onde trabalha ate' a porta.
func _check_routes() -> void:
	print("--- Caminhos ---")
	var town := _town()
	var grid := WalkGrid.build(town)
	var missing: Array[String] = []
	for spot in NpcSchedule.spots():
		var marker := town.get_node_or_null("Spots/%s" % spot) as Marker2D
		if marker == null:
			missing.append("%s (sem ponto)" % spot)
			continue
		if not grid.is_free(marker.position):
			missing.append("%s (ocupado)" % spot)
		for id: StringName in NpcSchedule.HOMES:
			var door := town.get_spawn_position(NpcSchedule.town_door(NpcSchedule.home_of(id)))
			if grid.path(door, marker.position).is_empty():
				missing.append("%s até %s" % [id, spot])
	_check(missing.is_empty(), "todas as portas ligam a todos os lugares %s" % [missing])
	var stuck: Array[String] = []
	for id: StringName in NpcSchedule.HOMES:
		_clock.set_time(1, 370)
		var way_out := NpcSchedule.exit_spawn(NpcSchedule.home_of(id))
		_regions.change_region(NpcSchedule.home_of(id), way_out)
		await _physics(2)
		var inside := _regions.get_current_instance() as RegionBase
		var npc := _npc(id)
		if npc == null or not npc.is_present():
			stuck.append("%s ausente" % id)
			continue
		var route := WalkGrid.build(inside).path(npc.home_position, inside.get_spawn_position(way_out))
		if route.is_empty() or route[0].distance_to(npc.home_position) > 16.0:
			stuck.append(String(id))
	_check(stuck.is_empty(), "todos saem de dentro de casa andando %s" % [stuck])


func _check_routine() -> void:
	print("--- Rotina ---")
	_clock.set_time(1, 370)
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(3)
	_check(_walkers().is_empty(), "as 6:10 todos ainda estão em casa")
	_check(_present().is_empty(), "e ninguém aparece na rua")
	_clock.set_time(1, 390)
	await _physics(3)
	var lia := _npc(&"lia")
	var start := lia.global_position
	await _physics(60)
	_check(lia.is_present() and lia.is_walking() and lia.global_position.distance_to(start) > 20.0,
		"as 6:30 a Lia sai andando (%.0f px em 1 s)" % lia.global_position.distance_to(start))
	_check((lia.get_node("Sprite") as AnimatedSprite2D).animation.begins_with("walk_"), "com a animação de andar")
	# Acelera a caminhada para ver a chegada.
	lia.walk_speed = 900.0
	await _physics(90)
	var well := _town().get_node("Spots/well") as Marker2D
	_check(not lia.is_walking() and lia.global_position.distance_to(well.position) < 2.0, "e chega ao poço")
	lia.walk_speed = 36.0
	# Meio-dia: Lauro e Lia nos bancos; entrar na cidade ja' os encontra la'.
	_regions.change_region(&"shop", &"from_town")
	_clock.set_time(1, 775)
	await _physics(2)
	_check(_npc(&"lauro").is_walking(), "as 12:55 o Lauro sai da venda andando")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_shop")
	await _physics(2)
	var lauro := _npc(&"lauro")
	_check(lauro.is_present() and lauro.is_sitting(), "ele está sentado na praça")
	_check(lauro.service == Npc.SERVICE_SHOP, "e atende de lá mesmo")
	_check((lauro.get_node("Sprite") as AnimatedSprite2D).animation.begins_with("sit_"), "na pose sentada")
	# Conversa para o morador; dois nunca dividem o mesmo assento.
	_clock.set_time(1, 1150)
	await _physics(2)
	_regions.change_region(RegionCatalog.FARM_ID, &"from_town")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(2)
	var clashes := 0
	for body in Seating.seat_bodies(_town()):
		var owners := {}
		for seat in Seating.seats_of(body):
			var who := Seating.sitter_of(seat)
			if who != null and owners.has(who):
				clashes += 1
			owners[who] = true
	_check(clashes == 0, "um assento por pessoa")
	# O dia inteiro, de 10 em 10 minutos: ninguem fica preso nem some a toa.
	var lost: Array[String] = []
	for npc in _all_npcs():
		npc.walk_speed = 4000.0
	for minute in range(380, 1560, 10):
		_clock.set_time(2, minute)
		await _physics(12)
		for npc in _all_npcs():
			var spot: StringName = NpcSchedule.entry_at(npc.routine_id, minute)["spot"]
			var inside := NpcSchedule.region_of(npc.routine_id, spot) != RegionCatalog.TOWN_ID
			if not npc.is_walking() and npc.is_present() == inside:
				lost.append("%s %d" % [npc.routine_id, minute])
	# Os ultimos a sair da taverna ainda estao a caminho de casa.
	for i in 400:
		if _walkers().is_empty():
			break
		await _physics(1)
	for npc in _all_npcs():
		npc.walk_speed = 36.0
	_check(lost.is_empty(), "um dia inteiro: cada um onde deveria estar %s" % [lost.slice(0, 5)])
	_check(_present().is_empty(), "de madrugada a rua fica vazia")


func _check_quest_hold() -> void:
	print("--- Primeira missão ---")
	GameState.clear_selection()
	_clock.set_time(3, 980)
	_regions.change_region(RegionCatalog.HOUSE_C_ID, &"from_town")
	await _physics(3)
	_check(_npc(&"iara").is_present(), "sem Lumon, a Professora Iara espera no centro de pesquisa")
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	_clock.set_time(3, 990)
	await _physics(3)
	_check(_npc(&"iara").is_walking() or not _npc(&"iara").is_present(), "depois da missão ela também passeia")


# ------------------------------------------------------------------ menu

func _check_menu() -> void:
	print("--- Menu ---")
	_clock.set_time(3, 600)
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _physics(3)
	await _key(KEY_ESCAPE)
	_check(_ui.is_inventory_open(), "Esc abre o inventário")
	await _key(KEY_ESCAPE)
	_check(not _ui.is_inventory_open(), "Esc fecha")
	await _key(KEY_I)
	_check(_ui.is_inventory_open(), "I também abre")
	var tabs: Array[StringName] = [&"bag", &"monsters", &"achievements", &"craft", &"system"]
	var frame: Node = _ui.get_inventory_panel().get_node("Frame")
	_check(tabs.all(func(t: StringName) -> bool: return frame.has_node("Tab_%s" % t)), "cinco abas: %s" % [tabs])
	await _click(frame.get_node("Tab_craft") as Control)
	_check(_ui.is_craft_panel_open() and not _ui.is_inventory_open(), "a aba Craft abre com um clique")
	await _click(_ui.get_craft_panel().get_node("Frame/Tab_system") as Control)
	var system: Control = _ui.get_system_panel()
	_check(_ui.is_system_panel_open() and not _ui.is_craft_panel_open(), "a aba Menu abre")
	system.activate(&"title")
	_check(not String(system.get_warning_text()).is_empty(), "sair para a tela inicial pede confirmação")
	await _click(system.get_node("Frame/Button_options") as Control)
	_check(system.is_options_open(), "Opções abre a tela de opções")
	await _key(KEY_ESCAPE)
	_check(not system.is_options_open() and _ui.is_system_panel_open(), "Esc volta das opções para o menu")
	await _key(KEY_ESCAPE)
	_check(not _ui.is_panel_open(), "e outro Esc volta ao jogo")
	_player.set_control_enabled(false)
	await _key(KEY_ESCAPE)
	_check(not _ui.is_inventory_open(), "com o jogador preso (batalha, sono) o Esc não abre nada")
	_player.set_control_enabled(true)


func _check_crafting() -> void:
	print("--- Craft ---")
	_inventory.clear()
	var panel: Control = _ui.get_craft_panel()
	_ui.open_craft_panel()
	await _physics(2)
	_check(panel.get_recipe_ids() == HAND, "a mão: baú de madeira, baú de pedra e bancada")
	_check(CRAFTING.recipe_for(&"workbench_wood")["cost"] == {&"wood": 5, &"stone": 5}, "a bancada custa 5 madeiras e 5 pedras")
	_check(panel.get_craft_button(&"workbench_wood").disabled, "sem materiais o botão fica apagado")
	_inventory.add_item(ItemData.WOOD, 5)
	_inventory.add_item(ItemData.STONE, 5)
	await _physics(2)
	await _click(panel.get_craft_button(&"workbench_wood"))
	_check(_inventory.get_count(&"workbench_wood") == 1 and _inventory.get_count(ItemData.WOOD) == 0
		and _inventory.get_count(ItemData.STONE) == 0, "um clique cria a bancada e gasta os materiais")
	for id in TABLE_ONLY:
		_check(not CRAFTING.craft(_inventory, id, false)["performed"], "%s não sai sem a bancada" % id)
	# Mochila cheia: nada e' gasto.
	_inventory.clear()
	_inventory.add_item(ItemData.WOOD, 20)
	for i in 29:
		_inventory.add_item(ItemData.AXE, 1)
	var full := CRAFTING.craft(_inventory, &"chest_wood", false) as Dictionary
	_check(not full["performed"] and _inventory.get_count(ItemData.WOOD) == 20, "mochila cheia: os materiais voltam")
	_inventory.clear()
	_ui.close_panels()


func _check_placing() -> void:
	print("--- Baús e bancada no chão ---")
	for id: StringName in [&"chest_wood", &"chest_stone", &"workbench_wood"]:
		_inventory.add_item(id, 1)
	# Na cidade nao pode.
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(3)
	_select(&"chest_wood")
	await _check_grid(false, "na cidade")
	_check(_main.call("use_tool")["performed"] == false and _inventory.has_item(&"chest_wood"), "na cidade não dá para colocar")
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(3)
	await _stand(Vector2(110, 140), Vector2.LEFT)
	_select(&"chest_wood")
	var result: Dictionary = _main.call("use_tool")
	await _physics(2)
	var chest := result.get("placed") as Chest
	_check(chest != null and not _inventory.has_item(&"chest_wood"), "F coloca o baú a frente do jogador")
	if chest == null:
		return
	_check(chest.storage.capacity == 30, "baú de madeira com 30 espacos")
	_check(is_zero_approx(fmod(chest.position.x - 8, 16)) and is_zero_approx(fmod(chest.position.y, 16)),
		"o baú encaixa numa casa da grade %s" % chest.position)
	_check_sizes()
	_check(_placer.get_blocker(_regions.get_current_instance(), &"chest_stone", chest.position) != "", "um baú não entra no outro")
	await _key(KEY_E)
	_check(_ui.is_chest_panel_open(), "E abre o baú")
	_inventory.add_item(ItemData.CARROT, 2)
	_ui.get_chest_panel().store(ItemData.CARROT, 2)
	await _key(KEY_ESCAPE)
	_hotbar.select(9)
	_check(_placer.take(chest)["action"] == "blocked", "baú com itens não sai do lugar")
	_check(chest.storage.get_count(ItemData.CARROT) == 2, "e nada se perde")
	chest.storage.clear()
	var taken: Dictionary = _placer.click_at(chest.global_position - Vector2(0, 8))
	_check(taken["action"] == "taken" and _inventory.has_item(&"chest_wood"), "vazio, um clique o devolve para a mochila")
	await _physics(2)
	_select(&"chest_stone")
	var stone := _main.call("use_tool").get("placed") as Chest
	_check(stone != null and stone.storage.capacity == 30, "baú de pedra também com 30")
	await _physics(2)
	# Bancada: E abre todas as receitas.
	await _stand(Vector2(230, 142), Vector2.UP)
	_select(&"workbench_wood")
	var bench := _main.call("use_tool").get("placed") as Workbench
	await _physics(3)
	_check(bench != null, "bancada colocada em casa")
	if bench == null:
		return
	await _key(KEY_E)
	var panel: Control = _ui.get_craft_panel()
	_check(_ui.is_craft_panel_open() and panel.is_at_table(), "E abre a bancada")
	_check(panel.get_recipe_ids() == HAND + TABLE_ONLY, "nela aparecem os baús de minério, os irrigadores e os totens")
	_inventory.add_item(ItemData.WOOD, 5)
	_inventory.add_item(ItemData.COPPER_ORE, 5)
	_check(panel.craft(&"chest_copper")["performed"], "com 5 cobres e 5 madeiras sai o baú de cobre")
	await _key(KEY_E)
	_check(not _ui.is_panel_open(), "E fecha a bancada")
	var broken: Array[StringName] = []
	for id: StringName in PlaceableCatalog.ids():
		if PlaceableCatalog.texture(id) == null or ItemData.icon(id) == null or not ItemData.has_item(id):
			broken.append(id)
	_check(PlaceableCatalog.ids().size() == 22 and broken.is_empty(), "5 baús, 5 bancadas, a semente, 3 irrigadores 2 plantas e 6 caminhos no catálogo %s" % [broken])


func _check_sizes() -> void:
	var wrong: Array[StringName] = []
	for id: StringName in PlaceableCatalog.ids():
		var kind := PlaceableCatalog.kind_of(id)
		if kind in [PlaceableCatalog.KIND_SAPLING, PlaceableCatalog.KIND_SPRINKLER, PlaceableCatalog.KIND_BUILDING, PlaceableCatalog.KIND_PATH]:
			continue
		var chest := kind == PlaceableCatalog.KIND_CHEST
		var cells := PlaceableCatalog.cells(id)
		var art := PlaceableCatalog.texture(id).get_size() / Vector2(2 if chest else 1, 1)
		# O bau fechado cabe na casa; aberto, a tampa sobe 3 px.
		if cells != (Vector2i(1, 1) if chest else Vector2i(2, 1)) or art.x != cells.x * 16 or art.y > (17 if chest else 16):
			wrong.append(id)
	_check(wrong.is_empty(), "todo baú ocupa 1x1 e toda bancada 2x1 na grade %s" % [wrong])


func _check_grid(shown: bool, where: String) -> void:
	await _physics(3)
	var grid := _placer.get_grid()
	_check((grid != null and grid.is_visible_in_tree()) == shown, "%s a grade %s" % [where, "aparece" if shown else "não aparece"])


func _check_saplings() -> void:
	print("--- Replantio ---")
	_inventory.clear()
	_inventory.add_item(PlaceableCatalog.TREE_SEED, 2)
	_select(PlaceableCatalog.TREE_SEED)
	await _stand(Vector2(150, 120), Vector2.LEFT)
	_main.call("use_tool")
	_check(_inventory.get_count(PlaceableCatalog.TREE_SEED) == 2, "dentro de casa a semente não é plantada")
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _physics(3)
	var farm := _regions.get_current_instance() as RegionBase
	var spot := _free_spot(farm)
	await _stand(spot, Vector2.DOWN)
	await _check_grid(true, "na fazenda, com a semente na mão,")
	_check(not _placer.get_grid().get_marks().values().has(true) or _placer.get_ghost().position.distance_to(spot) <= PlaceablePlacer.REACH,
		"longe do jogador a casa fica vermelha")
	var sapling := _main.call("use_tool").get("placed") as Sapling
	_check(sapling != null and _inventory.get_count(PlaceableCatalog.TREE_SEED) == 1, "F planta a semente na fazenda")
	if sapling == null:
		return
	var at := sapling.global_position
	_check(sapling.get_stage() == 0, "começa como um brotinho")
	await _main.call("sleep")
	_check(sapling.get_stage() == 1, "depois de uma noite cresce")
	for i in GATHERING.sapling_days - 1:
		await _main.call("sleep")
	await _physics(2)
	var tree: Node2D = null
	for child in farm.get_entities().get_children():
		if Gathering.kind_of(child) == Gathering.KIND_WOOD and (child as Node2D).global_position == at:
			tree = child
	_check(tree != null and not is_instance_valid(sapling), "em %d noites vira uma árvore que dá para cortar" % GATHERING.sapling_days)


# ------------------------------------------------------------------ apoio

## Ponto da fazenda com chao livre em volta para o jogador e a semente.
func _free_spot(farm: RegionBase) -> Vector2:
	var center := farm.get_map_rect().get_center()
	for ring in range(0, 20):
		for dx: int in [-ring, ring]:
			var spot := center + Vector2(dx, ring % 5) * 16.0
			_player.global_position = spot
			if _placer.get_blocker(farm, PlaceableCatalog.TREE_SEED, spot + Vector2(0, 13)).is_empty() \
					and _placer.get_blocker(farm, PlaceableCatalog.TREE_SEED, spot + Vector2(0, 24)).is_empty():
				return spot
	return center


func _town() -> RegionBase:
	return _regions.get_instance(RegionCatalog.TOWN_ID) as RegionBase


func _all_npcs() -> Array[Npc]:
	return (_main.call("get_town_life") as TownLife).residents()


func _npc(id: StringName) -> Npc:
	for npc in _all_npcs():
		if npc.routine_id == id:
			return npc
	return null


func _present() -> Array[Npc]:
	return _all_npcs().filter(func(n: Npc) -> bool: return n.is_present())


func _walkers() -> Array[Npc]:
	return _all_npcs().filter(func(n: Npc) -> bool: return n.is_walking())


func _select(id: StringName) -> void:
	for i in Hotbar.SLOTS:
		if _hotbar.get_slot_item(i) == id:
			_hotbar.select(i)


func _stand(at: Vector2, facing: Vector2) -> void:
	_player.global_position = at
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(facing)
	await _physics(3)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _physics(2)


## Clique de verdade no meio de um controle.
func _click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = pressed
		root.push_input(event, true)
		await _physics(1)
	await _physics(2)


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
