extends SceneTree
## Validacao da Etapa 24 (2026-12-21): moveis. Com cliques de mouse de verdade
## (eventos de janela, passando pela interface) confere pegar, colocar e girar a
## cama e as cadeiras de casa; dormir e desmaiar com a cama em outro lugar ou na
## mochila; a loja de moveis; e as moedas do inicio.
##   godot --headless --path . --script res://tools/validate_stage24.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const BED: StringName = &"bed_blue_diamond"
const CHAIR: StringName = &"chair_wood"

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _economy: Economy
var _placer: FurniturePlacer
var _player: Player
var _ui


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
	print("=== Validação da Etapa 24 (móveis) ===")
	_check_catalog()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_economy = _main.get_node("Economy") as Economy
	# O jogo comeca com poucas moedas; este teste compra bastante.
	_economy.add_coins(20000)
	_placer = _main.call("get_furniture_placer") as FurniturePlacer
	_player = _regions.get_player() as Player
	_ui = _main.get("_ui")
	_check_coins()
	_check_cells()
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(80)
	await _check_move_bed()
	await _check_rotate()
	await _check_old_saves()
	await _check_blocked()
	await _check_sleep()
	await _check_full_bag()
	await _check_lower_slot()
	await _check_shop()
	_main.queue_free()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	print("--- Catálogo ---")
	var beds := 0
	var broken: Array[StringName] = []
	for id in FurnitureCatalog.ids():
		beds += int(FurnitureCatalog.is_bed(id))
		var fine: bool = FurnitureCatalog.texture(id) != null and ItemData.has_item(id) and ItemData.buy_price(id) > 0 \
			and ItemData.icon(id) != null
		for facing in FurnitureCatalog.ORIENTATIONS:
			fine = fine and FurnitureCatalog.view_size(id, facing).x > 0
		if not fine:
			broken.append(id)
	_check(FurnitureCatalog.ids().size() == 52 and beds == 16, "52 móveis: 16 camas, 18 assentos, 8 armários, 8 mesas e 2 enfeites (camas: %d)" % beds)
	_check(broken.is_empty(), "todos com desenho, ícone, preço e 4 direções %s" % [broken])


func _check_coins() -> void:
	print("--- Moedas do início (teste) ---")
	var total := 0
	for id in FurnitureCatalog.ids():
		total += ItemData.buy_price(id)
	_check(_economy.get_coins() >= 20000 and _economy.get_coins() > total,
		"com %d moedas dá para testar; a loja inteira custa %d" % [_economy.get_coins(), total])


func _check_move_bed() -> void:
	print("--- Pegar e colocar ---")
	_check(_pieces().size() == 3 and _bed() != null, "a casa começa com 1 cama e 2 cadeiras")
	_inventory.add_item(ItemData.CARROT, 3)
	await _click(_middle(_bed()))
	var slot = _inventory.get_slot(1)
	_check(_bed() == null and slot != null and slot["id"] == BED, "um clique: a cama vai para o primeiro espaco vazio")
	_check(_placer.get_held_item() == BED, "a cama fica na mão")
	await _move(Vector2(216, 104))
	_check(_placer.get_ghost().visible, "a prévia aparece sob o mouse")
	_check_grid(true, Vector2i(1, 3), "a cama de solteiro")
	await _move(Vector2(160, 104))
	_check_grid(false, Vector2i(1, 3), "a cama sobre a mesa")
	await _move(Vector2(216, 104))
	await _click(Vector2(216, 104))
	_check(_bed() != null and _middle(_bed()).distance_to(Vector2(216, 104)) <= 4.0 and _inventory.get_count(BED) == 0,
		"outro clique: a cama é colocada ali e sai da mochila")
	await _physics(2)
	_check(not _placer.get_ghost().visible and not _placer.get_grid().visible, "sem móvel na mão, sem prévia e sem grade")
	_check(_inventory.get_count(ItemData.CARROT) == 3, "os outros itens não mudam")


func _check_rotate() -> void:
	print("--- Girar ---")
	var bed := _bed()
	var seen: Array[int] = []
	var from := bed.position
	for i in 4:
		await _click(_middle(bed), MOUSE_BUTTON_RIGHT)
		seen.append(bed.orientation)
	_check(seen == [1, 2, 3, 0], "botão direito gira a cama 90 graus por clique, dando a volta %s" % [seen])
	_check(bed.position == from, "quatro giros deixam a cama no mesmo lugar")
	var chair := _chair()
	var before := chair.orientation
	await _click(_middle(chair), MOUSE_BUTTON_RIGHT)
	_check(chair.orientation == (before + 1) % 4, "botão direito gira a cadeira")
	await _click(_middle(chair))
	_check(_placer.get_held_item() == CHAIR and _placer.get_orientation() == (before + 1) % 4,
		"a cadeira na mão mantem a direção")
	await _click(Vector2(110, 136), MOUSE_BUTTON_RIGHT)
	await _click(Vector2(110, 136))
	var placed := _piece_near(Vector2(110, 136))
	_check(placed != null and placed.orientation == (before + 2) % 4, "girar com o móvel na mão vale ao colocar")


## Jogos salvos com as camas de duas casas (antes de 2026-12-27).
func _check_old_saves() -> void:
	print("--- Camas de jogos antigos ---")
	var bed := _bed()
	var home := bed.position
	var cabin := _region() as Node2D
	bed.position = Vector2(72, 80)
	_placer.refit_beds(cabin)
	_check(bed.position == Vector2(72, 96) and bed.orientation == 0, "a cama antiga cresce para baixo, com a cabeceira no lugar")
	var chair := _chair()
	var chair_at := chair.position
	bed.position = Vector2(72, 80)
	chair.position = Vector2(72, 96)
	_placer.refit_beds(cabin)
	_check(_placer.get_blocker(cabin, BED, bed.orientation, bed.position, bed, false).is_empty() and chair.position == Vector2(72, 96),
		"com uma cadeira no caminho, a cama vai para um lugar livre %s" % bed.position)
	chair.position = chair_at
	# O caminho inteiro: arquivo da versao 1 e retrato da cabana.
	bed.position = Vector2(72, 80)
	bed.set_orientation(0)
	var dir := SaveGame.base_dir
	SaveGame.base_dir = "user://saves_test_beds"
	SaveGame.write_slot(0, {"regioes": {"cabin": SaveGame.snapshot_region(cabin, cabin.scene_file_path)}}, 1, 0)
	var data := SaveGame.read_slot(0)
	_check(int(data["versao"]) == SaveGame.VERSION, "o jogo salvo agora e' da versão %d" % SaveGame.VERSION)
	SaveGame.load_slot(0)
	_check(not ((SaveGame.pending_world["regioes"] as Dictionary)["cabin"] as Dictionary).has(SaveGame.SHORT_BEDS),
		"jogo novo não passa pelo ajuste")
	data["versao"] = 1
	var file := FileAccess.open(SaveGame.slot_path(0), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	SaveGame.load_slot(0)
	(_main.get("_saved_regions") as Dictionary)["cabin"] = (SaveGame.pending_world["regioes"] as Dictionary)["cabin"]
	# Ao carregar, a cabana nasce so' com os moveis da cena original.
	var authored := SaveGame.baseline_entities(cabin.scene_file_path)
	for piece in _pieces():
		if not authored.has(String(piece.name)):
			piece.free()
	_main.call("_on_region_instance_created", RegionCatalog.CABIN_ID, cabin)
	_check(_bed() != null and _bed().position == Vector2(72, 96), "carregar um jogo antigo arruma a cama %s" % _bed().position)
	SaveGame.delete_slot(0)
	DirAccess.remove_absolute(SaveGame.base_dir)
	SaveGame.base_dir = dir
	SaveGame.pending_world = {}
	SaveGame.current_slot = -1
	_bed().position = home
	await _physics(2)


func _check_blocked() -> void:
	print("--- Lugares proibidos ---")
	await _click(_middle(_piece_near(Vector2(110, 136))))
	var spots := {"a mesa": Vector2(160, 104), "a parede": Vector2(100, 40), "o jogador": _player.global_position - Vector2(0, 10),
		"a porta": Vector2(160, 150)}
	for what: String in spots:
		_check(not _placer.get_blocker(_region(), CHAIR, 0, _placer.base_for(CHAIR, 0, spots[what])).is_empty(),
			"não dá para colocar em cima de: %s" % what)
	await _click(spots["a mesa"])
	_check(_inventory.get_count(CHAIR) == 1, "clique em lugar proibido: a cadeira continua na mochila")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(80)
	var pieces := get_nodes_in_group(&"furniture").size()
	await _click(_player.global_position + Vector2(40, 40))
	_check(_inventory.get_count(CHAIR) == 1 and get_nodes_in_group(&"furniture").size() == pieces,
		"fora de casa o móvel não é colocado")
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(80)
	_check(_bed() != null and _middle(_bed()).distance_to(Vector2(216, 104)) <= 20.0, "a arrumação continua ao sair e voltar")
	await _click(Vector2(110, 136))
	_check(_inventory.get_count(CHAIR) == 0, "de volta em casa, a cadeira é colocada")


func _check_sleep() -> void:
	print("--- Dormir ---")
	var clock = _main.get("_clock")
	var bed := _bed()
	var side := bed.get_footprint()
	_player.global_position = Vector2(side.position.x - 10, side.get_center().y)
	await _physics(3)
	var day: int = clock.day
	bed.request_sleep()
	_main.get_node("GameUI").get_confirm_panel().call("answer", true)  # "Até amanhã"
	await _wait_sleep()
	_check(clock.day == day + 1, "dormir na cama que mudou de lugar passa o dia")
	_check(FurniturePlacer.distance_to_rect(bed.get_footprint(), _player.global_position) <= Bed.SIDE_RANGE
		and _player_is_free(), "acorda ao lado da cama nova, fora dos móveis")
	await _click(_middle(bed))
	_check(_inventory.get_count(BED) == 1, "cama guardada na mochila")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	clock.set_time(clock.day, 1550)
	clock.advance(7.0)
	await _wait_sleep()
	_check(_regions.get_current_region_id() == RegionCatalog.CABIN_ID and _player_is_free() and _player.is_control_enabled(),
		"desmaio sem cama em casa: acorda na cabana, em lugar livre")
	await _physics(80)
	_player.global_position = Vector2(160, 150)
	await _physics(80)
	_select(BED)
	await _click(Vector2(216, 104))
	_check(_bed() != null, "a cama volta para o lugar")


func _check_full_bag() -> void:
	print("--- Mochila cheia ---")
	_inventory.add_item(ItemData.CARROT, 99 * 40)
	var count := _pieces().size()
	await _click(_middle(_bed()))
	_check(_bed() != null and _pieces().size() == count, "mochila cheia: a cama fica no lugar")
	_check(String(_ui.get_hud().call("get_notice_text")).contains("Mochila cheia"), "e aparece o aviso")


func _check_lower_slot() -> void:
	print("--- Barra cheia ---")
	_inventory.remove_item(ItemData.CARROT, 99 * 5)
	var expected := _inventory.first_empty_slot()
	_check(expected >= 10, "só há espaco abaixo da barra (%d)" % expected)
	await _click(_middle(_bed()))
	_check(_placer.get_held_slot() == expected and _placer.get_held_item() == BED,
		"a cama vai para baixo e mesmo assim fica na mão")
	await _click(Vector2(216, 104))
	_check(_bed() != null and _inventory.get_count(BED) == 0, "e o próximo clique coloca")
	_inventory.remove_item(ItemData.CARROT, _inventory.get_count(ItemData.CARROT))


func _check_shop() -> void:
	print("--- Loja de móveis ---")
	_regions.change_region(RegionCatalog.FURNITURE_SHOP_ID, &"from_town")
	await _physics(80)
	var npc: Npc = null
	for node in get_nodes_in_group(&"npcs"):
		if _region().is_ancestor_of(node):
			npc = node
	_check(npc != null and npc.stock == FurnitureCatalog.ids(), "a Lena vende todos os móveis do catálogo")
	var shown := _pieces()
	_check(shown.size() >= 10, "a loja tem móveis expostos (%d)" % shown.size())
	await _click(_middle(shown[0]))
	_check(_pieces().size() == shown.size(), "os móveis expostos não podem ser levados")
	_ui.open_shop_panel(npc.service_title, npc.stock)
	await _physics(3)
	var panel = _ui.get_shop_panel()
	_check(panel.is_showcase(), "a loja abre em vitrine")
	var before := _economy.get_coins()
	var button := panel.find_child("Row_%s" % npc.stock[0], true, false).get_node("BuyButton") as Button
	await _click_screen(button.get_global_rect().get_center())
	_check(_inventory.get_count(npc.stock[0]) == 1 and _economy.get_coins() == before - ItemData.buy_price(npc.stock[0]),
		"clicar em Comprar entrega o móvel e cobra o preço")
	var refused := 0
	for id in npc.stock.slice(1):
		if _inventory.first_empty_slot() < 0:
			_inventory.take_from_slot(29)
		refused += int(not panel.buy(id, 1)["performed"])
	_check(refused == 0, "20000 moedas compram a loja inteira (sobram %d)" % _economy.get_coins())
	panel.close()
	await _physics(3)
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _physics(80)
	_select(npc.stock[1])
	var beds := _pieces().size()
	await _click(Vector2(100, 90))
	_check(_pieces().size() == beds + 1, "o móvel comprado pode ser colocado em casa")


func _check_cells() -> void:
	print("--- Casas da grade ---")
	var bad: Array[String] = []
	for id in FurnitureCatalog.ids():
		for o in 4:
			var cells := FurnitureCatalog.cells(id, o)
			var room := Rect2(-cells.x * 8, -cells.y * 16, cells.x * 16, cells.y * 16)
			if not room.encloses(FurnitureCatalog.footprint(id, o)) or FurnitureCatalog.view_size(id, o).x > cells.x * 16:
				bad.append("%s/%d" % [id, o])
	_check(bad.is_empty(), "todo móvel cabe na largura das casas que ocupa %s" % [bad])


## A grade do chao esta' visivel e as casas sob o movel tem a cor certa.
func _check_grid(free: bool, size: Vector2i, what: String) -> void:
	var grid := _placer.get_grid()
	var marks := grid.get_marks() if grid != null else {}
	_check(grid != null and grid.is_visible_in_tree() and grid.get_cells().size() == 12 * 7
		and marks.size() == size.x * size.y and marks.values().has(false) != free,
		"grade no chão: %s fica %s" % [what, "verde" if free else "vermelha"])


# ------------------------------------------------------------------ apoio

func _region() -> Node2D:
	return _regions.get_current_instance()


func _pieces() -> Array[Furniture]:
	var out: Array[Furniture] = []
	for child in _region().get_node("Entities").get_children():
		if child is Furniture and not child.is_queued_for_deletion():
			out.append(child)
	return out


func _bed() -> Bed:
	for piece in _pieces():
		if piece is Bed:
			return piece
	return null


func _chair() -> Furniture:
	for piece in _pieces():
		if piece.piece_id == CHAIR:
			return piece
	return null


func _middle(piece: Furniture) -> Vector2:
	return piece.position - Vector2(0, FurnitureCatalog.cells(piece.piece_id, piece.orientation).y * 8)


func _piece_near(point: Vector2) -> Furniture:
	for piece in _pieces():
		if _middle(piece).distance_to(point) <= 6.0:
			return piece
	return null


func _player_is_free() -> bool:
	var body := Rect2(_player.global_position - Vector2(5, 6), Vector2(10, 6))
	for piece in _pieces():
		if piece.get_footprint().intersects(body):
			return false
	return (_region().get_meta(&"furniture_area") as Rect2).encloses(body)


## Deixa o item escolhido na barra (troca de espaco se preciso).
func _select(id: StringName) -> void:
	for i in 10:
		var slot = _inventory.get_slot(i)
		if slot != null and slot["id"] == id:
			_main.call("get_hotbar").select(i)
			return


func _wait_sleep() -> void:
	await _physics(2)
	var guard := 0
	while bool(_main.call("is_sleeping")) and guard < 600:
		await process_frame
		guard += 1
	await _physics(2)


func _move(world: Vector2) -> void:
	await _move_screen(root.get_canvas_transform() * world)


func _move_screen(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	root.push_input(event, true)
	await _physics(2)


func _click(world: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	await _click_screen(root.get_canvas_transform() * world, button)


func _click_screen(at: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	await _move_screen(at)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = at
		root.push_input(event, true)
	await _physics(2)
