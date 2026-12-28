extends SceneTree
## Etapa 84 (2026-12-28): o mouse escolhe o lado da enxada e do regador; botao
## esquerdo usa a ferramenta; botao direito age como o E e come o alimento.
##   godot --headless --path . --script res://tools/validate_stage84.gd
## Sem --headless e com "-- foto", grava as fotos em production/qa/evidence/.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CONFIG: GatheringConfig = preload("res://assets/data/gathering.tres")
const OUT := "res://production/qa/evidence/mouse_%s.png"

var _failures := 0
var _main: Node
var _ui: Node
var _player: Player
var _field: Node
var _regions: RegionManager
var _inventory: Inventory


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
	_regions = _main.get_node("Regions") as RegionManager
	_inventory = _main.get_node("Inventory") as Inventory
	_ui = _main.get_node("GameUI")
	_ui.call("close_panels")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(6)
	(_main.get_node("DayClock") as DayClock).set_time(1, 720)
	_player = _regions.get_player() as Player
	_field = _regions.get_current_instance().find_child("FarmingField", true, false)
	for id: StringName in [ItemData.HOE, ItemData.WATERING_CAN, ItemData.CARROT]:
		_inventory.add_item(id, 3 if id == ItemData.CARROT else 1)
	_main.call("set_can_water", CONFIG.watering_can_capacity)
	await _check_sides()
	await _check_food()
	await _check_talk()
	_main.queue_free()
	await _physics(2)
	GameState.reset_progress()
	GameState.clear_selection()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_sprinkler(c: Vector2i) -> void:
	# Irrigador: a picareta tira do chao e ele volta para a mochila.
	var pack := _main.get_node("Inventory") as Inventory
	var wet := c + Vector2i(1, -1)
	pack.add_item(Sprinkler.COPPER, 1)
	_select(Sprinkler.COPPER)
	var put_tool := _main.get_node("PlaceablePlacer") as PlaceablePlacer
	var put: Dictionary = put_tool.place_at(Sprinkler.COPPER, PlacementGrid.base_of(Rect2i(wet, Vector2i.ONE)))
	_check(put.get("action", "") == "placed" and pack.get_count(Sprinkler.COPPER) == 0, "irrigador colocado (%s)" % put.get("message", ""))
	_select(ItemData.PICKAXE)
	await _point(_center(wet))
	_check((_field.get_node("Cursor") as Node2D).global_position == _center(wet), "a marca dourada fica no irrigador")
	await _photo("irrigador_antes")
	# Mochila cheia: fica no lugar, sem gastar energia.
	var filled := 0
	while pack.add_item(ItemData.AXE, 1) == 1:
		filled += 1
	var stamina := _main.get_node("Energy") as PlayerEnergy
	var had := stamina.get_energy()
	await _click(MOUSE_BUTTON_LEFT, _center(wet))
	await _wait(CONFIG.swing_duration + 0.1)
	_check(is_instance_valid(put["node"]) and stamina.get_energy() == had, "mochila cheia: o irrigador fica e a energia não é gasta")
	pack.remove_item(ItemData.AXE, filled)
	_select(ItemData.PICKAXE)
	await _point(_center(wet))
	await _click(MOUSE_BUTTON_LEFT, _center(wet))
	await _wait(CONFIG.swing_duration + 0.1)
	_check(not is_instance_valid(put["node"]) and pack.get_count(Sprinkler.COPPER) == 1, "a picareta tira o irrigador e ele volta para a mochila")
	_check(_field.call("get_plot_at", c) != null, "os lotes em volta ficam")
	await _photo("irrigador_depois")


func _check_sides() -> void:
	print("--- Mouse em volta do jogador ---")
	var c := _free_block()
	_check(c.x >= 0, "trecho livre em %s" % c)
	_player.global_position = Vector2(c * 16) + Vector2(8, 12)
	_player.velocity = Vector2.ZERO
	var sprite := _player.get_animator()
	sprite.set_facing(Vector2.DOWN)
	_select(ItemData.HOE)
	await _physics(20)
	_check(_main.call("get_hoe_cells") == [c + Vector2i.DOWN], "sem mexer o mouse, vale para onde ele olha")
	var around: Array[Vector2i] = []
	for i in 9:
		around.append(Vector2i(i % 3 - 1, i / 3 - 1))
	for side in around:
		await _point(_center(c + side))
		_check(_main.call("get_hoe_cells") == [c + side], "mouse em %s: marca só aquele bloco" % side)
		await _click(MOUSE_BUTTON_LEFT, _center(c + side))
		_check(_player.is_swinging() and (side.x * side.y != 0 or side == Vector2i.ZERO or sprite.get_facing_vector() == Vector2(side)), "clique esquerdo golpeia e vira o personagem")
		await _wait(CONFIG.swing_duration + 0.1)
	var tilled := 0
	for i in 9:
		var plot: Node2D = _field.call("get_plot_at", c + Vector2i(i % 3 - 1, i / 3 - 1))
		if plot != null:
			tilled += 1
			plot.call("plant", &"carrot")
	_check(tilled == 9, "os 9 blocos arados sem andar (%d)" % tilled)
	_select(ItemData.WATERING_CAN)
	await _point(_center(c + Vector2i.LEFT))
	_check(_main.call("get_water_plots") == [_field.call("get_plot_at", c + Vector2i.LEFT)], "o regador marca só o da esquerda")
	await _photo("rega_esquerda")
	# Segurar o botao e passar o mouse em volta rega tudo.
	var water: int = _main.call("get_can_water")
	await _press(MOUSE_BUTTON_LEFT, true, _center(c + Vector2i.LEFT))
	for side in around:
		await _point(_center(c + side))
		await _wait(CONFIG.watering_duration * 2.0 + 0.2)
	var wet := 0
	for i in 9:
		wet += int(bool((_field.call("get_plot_at", c + Vector2i(i % 3 - 1, i / 3 - 1)) as Node2D).get("watered")))
	_check(wet == 9, "segurando o botão e passando o mouse em volta, rega os 9 (%d)" % wet)
	_check(water - int(_main.call("get_can_water")) == 9, "uma regada por bloco, sem gastar água onde já está molhado (%d)" % (water - int(_main.call("get_can_water"))))
	await _press(MOUSE_BUTTON_LEFT, false, _center(c))
	await _photo("regado")
	# Picareta: quebra o lote plantado que o mouse aponta, um por clique.
	(_main.get_node("Inventory") as Inventory).add_item(ItemData.PICKAXE, 1)
	_select(ItemData.PICKAXE)
	await _point(_center(c + Vector2i(1, -1)))
	await _photo("picareta_antes")
	await _press(MOUSE_BUTTON_LEFT, true, _center(c + Vector2i(1, -1)))
	await _wait(CONFIG.swing_duration * 2.5)
	await _press(MOUSE_BUTTON_LEFT, false, _center(c + Vector2i(1, -1)))
	_check(_field.call("get_plot_at", c + Vector2i(1, -1)) == null, "a picareta quebra o lote plantado que o mouse aponta")
	var left := around.filter(func(at: Vector2i) -> bool: return _field.call("get_plot_at", c + at) != null).size()
	_check(left == 8, "segurar o botão não sai quebrando os outros (%d)" % left)
	await _photo("picareta_depois")
	await _check_sprinkler(c)
	# Sem nenhum lote por perto, os cantos dourados somem junto com o ultimo.
	(_main.call("get_energy") as PlayerEnergy).refill()
	_select(ItemData.PICKAXE)
	var stuck := 0
	for side in around:
		if _field.call("get_plot_at", c + side) == null:
			continue
		await _click(MOUSE_BUTTON_LEFT, _center(c + side))
		await _wait(CONFIG.swing_duration + 0.1)
		stuck += int(_field.call("get_target_plot") == null and (_field.get_node("Cursor") as Sprite2D).visible)
	_check(around.all(func(at: Vector2i) -> bool: return _field.call("get_plot_at", c + at) == null), "a picareta limpa os lotes que sobraram")
	_check(stuck == 0 and not (_field.get_node("Cursor") as Sprite2D).visible, "a marca dourada some com o lote")
	await _photo("picareta_sem_marca")
	await _point(_center(c + Vector2i(6, 0)))
	sprite.set_facing(Vector2.UP)
	_check(_main.call("get_front_line", 1) == _line(c, Vector2i.UP), "mouse longe: vale para onde ele olha")
	await _point(_center(c + Vector2i.LEFT))
	Input.action_press(&"move_right")
	await _physics(3)
	Input.action_release(&"move_right")
	_check(not bool(_main.get("_mouse_aims")), "andar solta a mira até o mouse mexer de novo")
	# Clique com ferramenta nao recolhe objetos colocados.
	_inventory.add_item(&"chest_wood", 1)
	var placer := _main.call("get_placeable_placer") as PlaceablePlacer
	_select(&"chest_wood")
	await _physics(2)
	var spot := _center(c + Vector2i(3, 2))
	_check(bool(placer.click_at(spot).get("used", false)) and placer.placed_at(spot) != null, "baú colocado perto")
	_select(ItemData.WATERING_CAN)
	_check(not bool(placer.click_at(spot).get("used", false)) and placer.placed_at(spot) != null,
		"com ferramenta na mão o clique não recolhe o baú")


func _check_food() -> void:
	print("--- Comer com o botão direito ---")
	var energy := _main.call("get_energy") as PlayerEnergy
	energy.set_energy(50)
	_select(ItemData.CARROT)
	await _physics(2)
	var far := _player.global_position + Vector2(60, 0)
	await _click(MOUSE_BUTTON_RIGHT, far)
	var feed: Control = _ui.get("_feed_panel")
	_check(feed.call("is_open"), "cenoura na barra: o botão direito abre o Usar")
	await _photo("comer")
	var before := _inventory.get_count(ItemData.CARROT)
	feed.call("eat")
	_check(_inventory.get_count(ItemData.CARROT) == before - 1 and energy.get_energy() > 50, "e come a cenoura")
	_ui.call("close_panels")
	await _physics(2)


func _check_talk() -> void:
	print("--- Conversar com o botão direito ---")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(6)
	var npc: Npc = null
	for node in get_nodes_in_group(Npc.GROUP):
		if (node as Npc).is_visible_in_tree() and _regions.get_current_instance().is_ancestor_of(node) and bool(node.get("_present")):
			npc = node as Npc
			break
	_check(npc != null, "há um morador na cidade")
	if npc == null:
		return
	npc.set_physics_process(false)
	_select(ItemData.HOE)
	_player.global_position = npc.global_position + Vector2(18, 2)
	_player.velocity = Vector2.ZERO
	_player.get_animator().set_facing(Vector2.RIGHT)
	await _physics(20)
	npc.set("_player", _player)
	_check(not npc.can_talk(), "de costas para o morador o E não responde")
	await _point(npc.global_position + Vector2(0, -14))
	await _click(MOUSE_BUTTON_LEFT, npc.global_position + Vector2(0, -14))
	_check(not npc.is_talking(), "botão esquerdo não conversa")
	await _wait(CONFIG.swing_duration + 0.2)
	await _click(MOUSE_BUTTON_RIGHT, npc.global_position + Vector2(0, -14))
	_check(npc.is_talking() and _player.get_animator().get_facing_vector() == Vector2.LEFT, "botão direito no morador vira para ele e conversa")
	await _photo("conversa")
	var box: Control = _ui.call("get_dialog_box")
	_check(box.call("is_open"), "abre a caixa de conversa")
	for i in 40:
		if not box.call("is_open") or box.call("is_choosing"):
			break
		await _click(MOUSE_BUTTON_RIGHT, npc.global_position)
	_check(not box.call("is_open") or box.call("is_choosing"), "o botão direito também passa as falas")


# ------------------------------------------------------------------ ajudas

func _line(feet: Vector2i, side: Vector2i) -> Array[Vector2i]:
	var across := Vector2i(side.y, side.x).abs()
	return [feet + side - across, feet + side, feet + side + across]


func _center(cell: Vector2i) -> Vector2:
	return Vector2(cell * 16) + Vector2(8, 8)


func _screen(world: Vector2) -> Vector2:
	return root.get_canvas_transform() * world


func _point(world: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = _screen(world)
	move.global_position = move.position
	root.push_input(move, true)
	await _physics(2)


func _press(button: MouseButton, down: bool, world: Vector2) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = button
	click.pressed = down
	click.position = _screen(world)
	click.global_position = click.position
	if button == MOUSE_BUTTON_LEFT:
		# O estado "segurado" vem do Input; o clique, da tela.
		if down:
			Input.action_press(&"use_tool")
		else:
			Input.action_release(&"use_tool")
	root.push_input(click, true)
	await _physics(2)


func _click(button: MouseButton, world: Vector2) -> void:
	await _press(button, true, world)
	await _press(button, false, world)


func _select(id: StringName) -> void:
	for i in 10:
		var slot: Variant = _inventory.get_slot(i)
		if slot != null and slot["id"] == id:
			(_main.call("get_hotbar") as Hotbar).select(i)
			return
	_check(false, "%s está na barra" % id)


## Meio de um trecho livre de 7x7.
func _free_block() -> Vector2i:
	for y in range(12, 36):
		for x in range(12, 46):
			var free := true
			for i in 49:
				var cell := Vector2i(x + i % 7 - 3, y + i / 7 - 3)
				free = free and _main.call("can_till", cell) and _field.call("get_plot_at", cell) == null
			if free:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _photo(tag: String) -> void:
	if not "foto" in OS.get_cmdline_user_args():
		return
	await create_timer(0.15, true).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT % tag))
