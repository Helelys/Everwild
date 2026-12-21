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

var _failures := 0
var _main: Node
var _regions: RegionManager
var _inventory: Inventory
var _player: Player
var _energy: PlayerEnergy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 19 (barra, ferramentas e regador) ===")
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
	print("--- Catalogo ---")
	for id: StringName in [ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN]:
		_check(ItemData.has_item(id) and ItemData.icon(id) != null, "%s no catalogo com icone" % id)
		_check(ItemData.max_stack(id) == 1, "%s ocupa um espaco por unidade" % id)
	_check(ItemData.tool_of(ItemData.AXE) == ToolSwing.TOOL_AXE and ItemData.tool_of(ItemData.PICKAXE) == ToolSwing.TOOL_PICKAXE
		and ItemData.tool_of(ItemData.WATERING_CAN) == ToolSwing.TOOL_WATERING_CAN, "cada ferramenta tem sua acao")
	_check(ItemData.tool_of(ItemData.CARROT) == &"" and ItemData.max_stack(ItemData.CARROT) == 99,
		"itens comuns nao sao ferramentas e empilham ate' 99")
	var inv := Inventory.new()
	inv.add_item(ItemData.AXE, 2)
	_check(inv.get_used_slots() == 2, "dois machados ocupam dois espacos")
	inv.free()


func _check_animations() -> void:
	print("--- Animacoes ---")
	var frames := load(FRAMES_PATH) as SpriteFrames
	for tool: StringName in [&"axe", &"pickaxe", &"watering_can"]:
		for dir in ["down", "left", "right", "up"]:
			var anim := StringName("%s_%s" % [tool, dir])
			_check(frames.has_animation(anim) and frames.get_frame_count(anim) == SwingArt.FRAMES,
				"animacao %s com %d quadros" % [anim, SwingArt.FRAMES])
	# Cada ferramenta tem a sua animacao (os quadros de impacto sao diferentes).
	var axe := SwingArt.build_frame(&"axe", "left", SwingArt.IMPACT_FRAME)
	var pick := SwingArt.build_frame(&"pickaxe", "left", SwingArt.IMPACT_FRAME)
	var can := SwingArt.build_frame(&"watering_can", "left", SwingArt.IMPACT_FRAME)
	_check(axe.get_data() != pick.get_data() and pick.get_data() != can.get_data() and axe.get_data() != can.get_data(),
		"machado, picareta e regador tem quadros proprios")
	var water := 0
	for y in can.get_height():
		for x in can.get_width():
			if can.get_pixel(x, y).is_equal_approx(Palette_.ELEM_WATER):
				water += 1
	_check(water >= 4, "o regador derrama agua no quadro de impacto (%d px)" % water)


const Palette_ := preload("res://scripts/art/palette.gd")


func _check_chest() -> void:
	print("--- Bau da cabana ---")
	var cabin := _regions.get_current_instance()
	var chest: Chest = null
	for node in cabin.find_children("*", "Chest", true, false):
		chest = node as Chest
	_check(chest != null, "a cabana tem o bau")
	if chest == null:
		return
	for id: StringName in [ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN]:
		_check(chest.storage.get_count(id) == 1, "o bau guarda 1 %s" % ItemData.display_name(id))
	# Pegar as ferramentas (o que o painel do bau faz).
	for id: StringName in [ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN]:
		chest.storage.remove_item(id, 1)
		_inventory.add_item(id, 1)
	_check(_inventory.has_item(ItemData.AXE) and _inventory.has_item(ItemData.PICKAXE)
		and _inventory.has_item(ItemData.WATERING_CAN), "as tres ferramentas vao para a mochila")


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
	_check(hotbar.get_selected_index() == 0, "roda do mouse para baixo da' a volta para o 1o")
	_wheel(MOUSE_BUTTON_WHEEL_UP)
	await _wait_physics(1)
	_check(hotbar.get_selected_index() == 9, "roda do mouse para cima volta ao 10o")
	# Mao vazia (espaco sem ferramenta): F nao faz nada.
	_select_empty_slot()
	var result: Dictionary = _main.call("use_tool")
	_check(not result["performed"] and String(result["message"]).is_empty() and not _player.is_swinging(),
		"mao vazia: F nao faz nada")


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
	_check(not bool(plot.get("watered")), "E no lote plantado nao rega")
	# Machado no lote: nada acontece com o lote.
	_equip(ItemData.AXE)
	_main.call("use_tool")
	await _wait_seconds(CONFIG.swing_duration + 0.05)
	_check(not bool(plot.get("watered")), "o machado nao rega")
	# Regador: rega no fim da animacao, gasta 1 regada e energia.
	_equip(ItemData.WATERING_CAN)
	_energy.refill()
	var water_before: int = _main.call("get_can_water")
	var energy_before := _energy.get_energy()
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and _player.is_swinging() and _player.get_tool_swing().tool == ToolSwing.TOOL_WATERING_CAN,
		"F com o regador toca a animacao de regar")
	_check(not bool(plot.get("watered")), "o lote ainda esta' seco antes da agua cair")
	await _wait_seconds(CONFIG.watering_duration + 0.1)
	_check(bool(plot.get("watered")), "a agua cai e o lote fica regado")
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


func _check_well() -> void:
	print("--- Poco ---")
	var farm := _regions.get_current_instance()
	var well := farm.find_child("Well", true, false) as Node2D
	_check(well != null, "a fazenda tem um poco")
	if well == null:
		return
	_player.global_position = well.global_position + Vector2(0, 14)
	_player.velocity = Vector2.ZERO
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await _wait_physics(3)
	_check(_main.call("get_well_target") == well, "o poco esta' a frente do jogador")
	_equip(ItemData.WATERING_CAN)
	var result: Dictionary = _main.call("use_tool")
	_check(result["performed"] and bool(result.get("refilled", false)), "usar o regador no poco enche o regador")
	_check(_main.call("get_can_water") == CONFIG.watering_can_capacity,
		"regador cheio (%d regadas)" % CONFIG.watering_can_capacity)
	var fx := 0
	for node in farm.find_children("ToolFx_water", "", true, false):
		fx += 1
	_check(fx >= 1, "respingo de agua ao encher")
