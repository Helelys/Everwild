extends SceneTree
## Validacao da Etapa 19 (2026-12-20): barra de equipamentos, ferramentas no
## bau da cabana, ferramenta certa para cada acao e o regador.
##   godot --headless --path . --script res://tools/validate_stage19.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const SwingArt := preload("res://tools/player_swing_art.gd")
const CONFIG: GatheringConfig = preload("res://assets/data/gathering.tres")
const FRAMES_PATH := "res://assets/characters/player/player_frames.tres"
## Celula livre na clareira da fazenda para o lote de teste.
const PLOT_CELL := Vector2i(25, 21)
const TOOL_ITEMS: Array[StringName] = [ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN, ItemData.HOE, ItemData.SICKLE]

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _player: Player
var _energy: PlayerEnergy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 19 (barra, ferramentas e regador) ===")
	_check_catalog()
	_check_animations()
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_player = _regions.get_player() as Player
	_energy = _main.call("get_energy")
	_main.get_node("GameUI").close_panels()
	await _check_chest()
	await _check_hotbar()
	await _check_backpack_swap()
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(4)
	await _check_watering()
	await _check_hoe()
	await _check_sickle()
	await _check_upgraded_reach()
	await _check_well()
	_finish()


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[OK] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _finish() -> void:
	if _main != null:
		_main.queue_free()
	await _wait_physics(2)
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	print("--- Catálogo ---")
	for id: StringName in TOOL_ITEMS:
		_check(ItemData.has_item(id) and ItemData.icon(id) != null, "%s no catálogo com ícone" % id)
		_check(ItemData.max_stack(id) == 1, "%s ocupa um espaco por unidade" % id)
	_check(ItemData.tool_of(ItemData.AXE) == ToolSwing.TOOL_AXE and ItemData.tool_of(ItemData.PICKAXE) == ToolSwing.TOOL_PICKAXE
		and ItemData.tool_of(ItemData.WATERING_CAN) == ToolSwing.TOOL_WATERING_CAN, "cada ferramenta tem sua ação")
	_check(ItemData.tool_of(ItemData.CARROT) == &"" and ItemData.max_stack(ItemData.CARROT) == 99,
		"itens comuns não são ferramentas e empilham até 99")
	var inv := Inventory.new()
	inv.add_item(ItemData.AXE, 2)
	_check(inv.get_used_slots() == 2, "dois machados ocupam dois espacos")
	inv.free()


func _check_animations() -> void:
	print("--- Animações ---")
	var frames := load(FRAMES_PATH) as SpriteFrames
	for tool: StringName in SwingArt.TOOLS:
		for dir in ["down", "left", "right", "up"]:
			var anim := StringName("%s_%s" % [tool, dir])
			_check(frames.has_animation(anim) and frames.get_frame_count(anim) == SwingArt.FRAMES,
				"animação %s com %d quadros" % [anim, SwingArt.FRAMES])
	# Cada ferramenta tem a sua animacao (os quadros de impacto sao diferentes).
	var axe := _impact_image(frames, &"axe_left")
	var pick := _impact_image(frames, &"pickaxe_left")
	var can := _impact_image(frames, &"watering_can_left")
	_check(axe.get_data() != pick.get_data() and pick.get_data() != can.get_data() and axe.get_data() != can.get_data(),
		"machado, picareta e regador tem quadros próprios")
	var before := _count_color(frames.get_frame_texture(&"watering_can_left", 0).get_image(), WATER)
	var water := _count_color(can, WATER)
	_check(before == 0 and water >= 4, "o regador derrama água no quadro de impacto (%d px)" % water)


## Azul da agua do regador em art_src/characters/novo/golpes.mjs.
const WATER := Color("8fbfd8")


func _impact_image(frames: SpriteFrames, anim: StringName) -> Image:
	return frames.get_frame_texture(anim, ToolSwing.IMPACT_FRAME).get_image()


func _count_color(img: Image, color: Color) -> int:
	var count := 0
	for y in img.get_height():
		for x in img.get_width():
			count += int(img.get_pixel(x, y).is_equal_approx(color))
	return count


func _check_chest() -> void:
	print("--- Baú da cabana ---")
	var cabin := _regions.get_current_instance()
	var chest: Chest = null
	for node in cabin.find_children("*", "Chest", true, false):
		chest = node as Chest
	_check(chest != null, "a cabana tem o baú")
	if chest == null:
		return
	_check(chest.item_id == &"chest_wood" and chest.storage.capacity == 30, "é o baú de madeira, com 30 espacos")
	for id: StringName in TOOL_ITEMS:
		_check(chest.storage.get_count(id) == 1, "o baú guarda 1 %s" % ItemData.display_name(id))
	# Pegar as ferramentas (o que o painel do bau faz).
	for id: StringName in TOOL_ITEMS:
		chest.storage.remove_item(id, 1)
		_inventory.add_item(id, 1)
	_check(_inventory.has_item(ItemData.AXE) and _inventory.has_item(ItemData.PICKAXE)
		and _inventory.has_item(ItemData.WATERING_CAN) and _inventory.has_item(ItemData.HOE)
		and _inventory.has_item(ItemData.SICKLE), "as cinco ferramentas vão para a mochila")


func _hotbar() -> Hotbar:
	return _main.call("get_hotbar") as Hotbar


func _key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	var up := ev.duplicate() as InputEventKey
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()


func _wheel(button: MouseButton) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _check_hotbar() -> void:
	print("--- Barra de equipamentos ---")
	var hotbar := _hotbar()
	_check(hotbar != null and hotbar.is_visible_in_tree(), "barra de equipamentos na HUD")
	if hotbar == null:
		return
	_check(hotbar.position.y + hotbar.size.y <= 360 and absf(hotbar.position.x + hotbar.size.x / 2.0 - 320.0) <= 1.0,
		"barra centralizada embaixo da tela")
	var ok := true
	for i in Hotbar.SLOTS:
		var slot = _inventory.get_slot(i)
		var expected: StringName = slot["id"] if slot != null else &""
		ok = ok and hotbar.get_slot_item(i) == expected
	_check(ok, "a barra mostra os 10 primeiros espacos da mochila")
	_key(KEY_3)
	await _wait_physics(1)
	_check(hotbar.get_selected_index() == 2, "tecla 3 escolhe o 3o espaco")
	_key(KEY_0)
	await _wait_physics(1)
	_check(hotbar.get_selected_index() == 9, "tecla 0 escolhe o 10o espaco")
	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	await _wait_physics(1)
	_check(hotbar.get_selected_index() == 0, "roda do mouse para baixo dá a volta para o 1o")
	_wheel(MOUSE_BUTTON_WHEEL_UP)
	await _wait_physics(1)
	_check(hotbar.get_selected_index() == 9, "roda do mouse para cima volta ao 10o")
	# Mao vazia (espaco sem ferramenta): F nao faz nada.
	_select_empty_slot()
	var result: Dictionary = _main.call("use_tool")
	_check(not result["performed"] and String(result["message"]).is_empty() and not _player.is_swinging(),
		"mão vazia: F não faz nada")


func _select_empty_slot() -> void:
	for i in Hotbar.SLOTS:
		if _inventory.get_slot(i) == null:
			_hotbar().select(i)
			return


func _equip(item_id: StringName) -> int:
	for i in _inventory.get_slots().size():
		var slot = _inventory.get_slot(i)
		if slot != null and slot["id"] == item_id:
			if i >= Hotbar.SLOTS:
				_inventory.swap_slots(i, 0)
				i = 0
			_hotbar().select(i)
			return i
	return -1


func _check_backpack_swap() -> void:
	print("--- Organizar a mochila ---")
	var panel := _main.get_node("GameUI").call("get_inventory_panel") as Control
	var can_slot := -1
	for i in _inventory.get_slots().size():
		var slot = _inventory.get_slot(i)
		if slot != null and slot["id"] == ItemData.WATERING_CAN:
			can_slot = i
	var target := 9 if can_slot != 9 else 8
	var before = _inventory.get_slot(target)
	_check(panel.call("move_slot", can_slot, target), "arrastar o regador para outro espaco")
	var moved = _inventory.get_slot(target)
	_check(moved != null and moved["id"] == ItemData.WATERING_CAN, "o regador foi para o espaco %d" % (target + 1))
	var back = _inventory.get_slot(can_slot)
	_check((before == null and back == null) or (before != null and back != null and back["id"] == before["id"]),
		"o item do destino foi para o lugar do regador")
	_check(_hotbar().get_slot_item(target) == ItemData.WATERING_CAN, "a barra acompanha a mochila")


func _plot() -> Node2D:
	var field := _regions.get_current_instance().find_child("FarmingField", true, false)
	var plot: Node2D = field.call("add_plot", PLOT_CELL)
	return plot


func _face_plot(plot: Node2D) -> void:
	_player.global_position = plot.global_position + Vector2(0, -16)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.DOWN)
	await _wait_physics(3)


func _check_watering() -> void:
	print("--- Regador ---")
	var plot := _plot()
	plot.call("plant", &"carrot")
	await _face_plot(plot)
	# E nao rega mais.
	var ev := InputEventAction.new()
	ev.action = &"interact"
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await _wait_physics(2)
	_check(not bool(plot.get("watered")), "E no lote plantado não rega")
	# Machado no lote: nada acontece com o lote.
	_equip(ItemData.AXE)
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(not bool(plot.get("watered")), "o machado não rega")
	# Regador: rega no fim da animacao, gasta 1 regada e energia.
	_equip(ItemData.WATERING_CAN)
	_energy.refill()
	var water_before: int = _main.call("get_can_water")
	var energy_before := _energy.get_energy()
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and _player.is_swinging() and _player.get_tool_swing().tool == ToolSwing.TOOL_WATERING_CAN,
		"F com o regador toca a animação de regar")
	_check(not bool(plot.get("watered")), "o lote ainda está seco antes da água cair")
	await _wait_seconds(CONFIG.watering_duration + 0.1)
	_check(bool(plot.get("watered")), "a água cai e o lote fica regado")
	_check(_main.call("get_can_water") == water_before - 1, "gastou 1 regada (%d -> %d)" % [water_before, _main.call("get_can_water")])
	_check(energy_before - _energy.get_energy() == CONFIG.water_energy, "gastou %d de energia" % CONFIG.water_energy)
	var hotbar := _hotbar()
	var can_index := hotbar.get_selected_index()
	var water_bar := hotbar.get_child(can_index).get_node("Water") as ColorRect
	_check(water_bar.visible and water_bar.size.x < Hotbar.SLOT_SIZE.x - 6, "a barrinha azul do regador diminui")
	# Vazio: aviso e nada acontece.
	_main.call("set_can_water", 0)
	var empty: Dictionary = _main.call("use_tool")
	_check(not empty["performed"] and String(empty["message"]).contains("vazio") and not _player.is_swinging(),
		"regador vazio: aviso \"%s\"" % empty["message"])


func _field() -> Node:
	return _regions.get_current_instance().find_child("FarmingField", true, false)


## Fica logo acima da celula, olhando para baixo.
func _face_cell(cell: Vector2i) -> void:
	_player.global_position = Vector2(cell * 16) + Vector2(8, -4)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.DOWN)
	await _wait_physics(3)


func _check_hoe() -> void:
	print("--- Enxada ---")
	var field := _field()
	var cell := PLOT_CELL + Vector2i(3, 0)
	await _face_cell(cell)
	_equip(ItemData.HOE)
	await _wait_physics(2)
	_check(_main.call("get_front_cell") == cell and field.call("get_plot_at", cell) == null, "chão livre a frente")
	var grid: PlacementGrid = _main.call("get_hoe_grid")
	_check(grid != null and grid.visible and grid.get_marks() == {cell: true}, "a casa a frente aparece em verde")
	_energy.refill()
	var before := _energy.get_energy()
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and _player.get_tool_swing().tool == ToolSwing.TOOL_HOE, "F com a enxada toca o golpe")
	_check(field.call("get_plot_at", cell) == null, "o chão só abre no impacto")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	var plot: Node2D = field.call("get_plot_at", cell)
	_check(plot != null and int(plot.get("state")) == 1, "a enxada deixa o lote arado")
	_check(before - _energy.get_energy() == CONFIG.hoe_energy, "gastou %d de energia" % CONFIG.hoe_energy)
	_check(grid.get_marks() == {cell: false}, "lote já arado aparece em vermelho")
	before = _energy.get_energy()
	_check(not _main.call("use_tool")["performed"] and _energy.get_energy() == before, "arar de novo não gasta energia")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	# Plantado, a picareta tambem quebra (2026-12-28).
	plot.call("plant", &"carrot")
	_equip(ItemData.PICKAXE)
	_energy.refill()
	before = _energy.get_energy()
	_check(_main.call("use_tool")["performed"], "a picareta golpeia o lote plantado")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	_check(field.call("get_plot_at", cell) == null, "planta e lote somem, o chão volta ao normal")
	_check(before - _energy.get_energy() == CONFIG.hoe_energy, "com a energia de uma enxadada")
	# Canteiro fixo (totem, estufa): so' a planta sai.
	var fixed: Node2D = field.call("add_plot", cell)
	_check(field.call("can_break", cell), "lote vazio da fazenda quebra")
	var saved: Array = field.call("save_plots")
	field.call("load_plots", saved)
	_check(field.call("can_break", cell), "e continua quebrando depois de carregar o jogo")
	fixed = field.call("get_plot_at", cell)
	var totem := FarmTotem.new()
	totem.center_cell = cell + Vector2i(1, 0)
	totem.set("_field", field)
	totem.add_to_group(FarmTotem.GROUP)
	field.add_child(totem)
	_check(field.call("is_fixed", cell) and not field.call("is_fixed", cell + Vector2i(-2, 0)), "em volta do totem o canteiro é fixo; fora dele, não")
	_check(not field.call("can_break", cell), "canteiro fixo vazio não quebra")
	for state: int in [2, 3, 4]:
		fixed.call("plant", &"carrot")
		fixed.set("state", state)
		_check(field.call("break_plot", cell) and int(fixed.get("state")) == 1 and field.call("get_plot_at", cell) == fixed,
			"canteiro fixo: a planta sai e a terra fica (estado %d)" % state)
	totem.free()
	field.call("remove_plot", cell)
	field.call("till", cell)
	_equip(ItemData.PICKAXE)
	await _wait_physics(2)
	_check(not grid.visible, "a marca some ao guardar a enxada")
	_check(_main.call("use_tool")["performed"], "a picareta desfaz o lote vazio")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	_check(field.call("get_plot_at", cell) == null, "o chão voltou ao normal")
	# Obstaculo: nao ara.
	var well := _regions.get_current_instance().find_child("Well", true, false) as Node2D
	_check(not _main.call("can_till", Vector2i(((well.global_position + Vector2(0, -4)) / 16.0).floor())), "não ara em cima do poço")


func _check_sickle() -> void:
	print("--- Foice ---")
	var field := _field()
	var plots: Array[Node2D] = []
	for i in 3:
		var plot: Node2D = field.call("add_plot", PLOT_CELL + Vector2i(2 + i, 0))
		if i < 2:
			plot.set("state", 3)
		plots.append(plot)
	plots[2].call("plant", &"carrot")
	await _face_cell(PLOT_CELL + Vector2i(3, 0))
	_equip(ItemData.SICKLE)
	_energy.refill()
	var carrots := _inventory.get_count(ItemData.CARROT)
	var before := _energy.get_energy()
	_check(_main.call("use_tool")["performed"], "F com a foice colhe")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	_check(_inventory.get_count(ItemData.CARROT) >= carrots + 2, "um golpe colhe os lotes maduros lado a lado")
	_check(int(plots[0].get("state")) == 1 and int(plots[1].get("state")) == 1, "os lotes colhidos voltam a ficar arados")
	_check(int(plots[2].get("state")) == 2, "a planta que ainda cresce fica inteira")
	_check(before - _energy.get_energy() == CONFIG.sickle_energy, "gastou %d de energia" % CONFIG.sickle_energy)
	before = _energy.get_energy()
	_check(not _main.call("use_tool")["performed"] and _player.is_swinging() and _energy.get_energy() == before,
		"sem nada maduro, golpe no ar sem gastar energia")
	await _wait_seconds(CONFIG.swing_duration + 0.1)


## Enxada e foice no maximo do ferreiro: linha de 3 e 2 fileiras de 5 lotes.
func _check_upgraded_reach() -> void:
	print("--- Enxada e foice melhoradas ---")
	var field := _field()
	var upgrades: ToolUpgrades = _main.call("get_upgrades")
	var economy := _main.get_node("Economy") as Economy
	economy.add_coins(5000)
	for material: StringName in [ItemData.WOOD, ItemData.COPPER_ORE, ItemData.EMERALD_ORE, ItemData.OBSIDIAN_ORE]:
		_inventory.add_item(material, 60)
	for id: StringName in [ItemData.HOE, ItemData.SICKLE]:
		while not upgrades.is_maxed(id):
			if not upgrades.upgrade(id, _inventory, economy)["performed"]:
				break
		_check(upgrades.is_maxed(id), "%s no nível máximo" % ItemData.display_name(id))
	# Procura um trecho livre de 5x4 e fica logo acima dele.
	var origin := Vector2i(-1, -1)
	for y in range(8, 36):
		for x in range(8, 48):
			var free := origin.x < 0
			for dx in 5:
				for dy in 4:
					free = free and _main.call("can_till", Vector2i(x + dx, y + dy)) \
						and field.call("get_plot_at", Vector2i(x + dx, y + dy)) == null
			if free:
				origin = Vector2i(x, y)
	_check(origin.x >= 0, "trecho livre na fazenda em %s" % origin)
	var front := origin + Vector2i(2, 1)
	await _face_cell(front)
	_equip(ItemData.HOE)
	_energy.refill()
	await _wait_physics(2)
	_check((_main.call("get_hoe_grid") as PlacementGrid).get_marks().size() == 3, "a marca mostra os 3 espacos")
	var before := _energy.get_energy()
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	var tilled := 0
	for i in 3:
		tilled += 1 if field.call("get_plot_at", front + Vector2i(0, i)) != null else 0
	_check(tilled == 3 and before - _energy.get_energy() == CONFIG.hoe_energy, "um golpe ara os 3, com a mesma energia")
	for dy in 3:
		for dx in range(-2, 3):
			(field.call("add_plot", front + Vector2i(dx, dy)) as Node2D).set("state", 3)
	_equip(ItemData.SICKLE)
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.1)
	var ripe: Array[int] = []
	for dy in 3:
		var count := 0
		for dx in range(-2, 3):
			count += 1 if int((field.call("get_plot_at", front + Vector2i(dx, dy)) as Node2D).get("state")) == 3 else 0
		ripe.append(count)
	_check(ripe == ([0, 0, 5] as Array[int]), "um golpe colhe 2 fileiras de 5 e deixa a terceira")


func _check_well() -> void:
	print("--- Poço ---")
	var farm := _regions.get_current_instance()
	var well := farm.find_child("Well", true, false) as Node2D
	_check(well != null, "a fazenda tem um poço")
	if well == null:
		return
	_player.global_position = well.global_position + Vector2(0, 14)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await _wait_physics(3)
	_check(_main.call("get_well_target") == well, "o poço está a frente do jogador")
	_equip(ItemData.WATERING_CAN)
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and bool(result.get("refilled", false)), "usar o regador no poço enche o regador")
	_check(_main.call("get_can_water") == CONFIG.watering_can_capacity,
		"regador cheio (%d regadas)" % CONFIG.watering_can_capacity)
	var fx := 0
	for node in farm.find_children("ToolFx_water", "", true, false):
		fx += 1
	_check(fx >= 1, "respingo de água ao encher")
