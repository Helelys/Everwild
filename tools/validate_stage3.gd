extends SceneTree
## Validacao automatizada da Etapa 3 (sem interface grafica).
##
## Cobre: movimentacao sobre lotes/plantacoes (grade 3x3, inclusive o centro),
## selecao/rega dos 9 lotes, obstaculos que bloqueiam interacao, colisao de
## arvores/pedras, inventario, carteira/economia, caixa de vendas, HUD, paineis
## de inventario/venda e o fluxo completo preparar -> vender.
##
## Uso: godot --headless --path . --script res://tools/validate_stage3.gd

const TestFarmFixture := preload("res://tools/test_farm_fixture.gd")
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CropData = preload("res://scripts/farming/crop_data.gd")
const Plot = preload("res://scripts/farming/plot.gd")
const InventoryScript = preload("res://scripts/inventory/inventory.gd")
const EconomyScript = preload("res://scripts/economy/economy.gd")
const WalletScript = preload("res://scripts/economy/wallet.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")

const TILE_SIZE := 16
# Grade 3x3 usada nos testes de movimentacao/interacao (dentro do canteiro 4x3).
const GRID_ORIGIN := Vector2i(33, 25)
const GRID_COLUMNS := 3
const GRID_ROWS := 3
# Lote reservado para o fluxo completo (fora da grade 3x3, no canteiro).
const FLOW_CELL := Vector2i(36, 26)
const SELL_BOX_CELL := Vector2i(28, 8)  # ao lado (direita) da casa, desde 2026-12-20
const ROCK_CELL := Vector2i(16, 20)
const TREE_CELL := Vector2i(36, 20)

var _failures := 0
var _main: Node
var _world: Node
var _field: Node2D
var _player: CharacterBody2D
var _animator: Node
var _cursor: Sprite2D
var _inventory: Node
var _economy: Node
var _ui: Node
var _hud: Control
var _inventory_panel: Control
var _sell_panel: Control
var _sell_box: StaticBody2D
var _plots: Array[Node2D] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	# Etapa 5: a selecao inicial de monstro antecede a fazenda. Este teste
	# representa uma partida ja iniciada, entao a escolha e' confirmada antes.
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	print("=== Validação da Etapa 3 (movimentação, inventário, economia) ===")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	_check(main_scene != null, "cena principal carregada")
	if main_scene == null:
		_finish()
		return
	_main = main_scene.instantiate()
	root.add_child(_main)
	await _wait_physics(6)

	_world = _main.get_node_or_null("DemoWorld")
	_check(_world != null, "DemoWorld presente em main.tscn")
	if _world == null:
		_finish()
		return
	_check_structure()
	if _field == null or _player == null or _sell_box == null or _inventory == null \
			or _economy == null or _ui == null or _inventory_panel == null or _sell_panel == null:
		_finish()
		return
	# O crescimento e' testado manualmente (advance_time) para ser deterministico.
	for plot in _plots:
		plot.set_process(false)

	print("--- Parte 1: movimentação e interação nos canteiros ---")
	_check_input_map()
	await _check_walk_over_prepared()
	await _check_walk_over_crops()
	await _check_grid_3x3_selection()
	await _check_grid_3x3_watering()
	await _check_obstacle_blocks_interaction()
	await _check_props_collision()

	print("--- Parte 2: inventário e economia (unidade) ---")
	_check_inventory_unit()
	await _check_economy_unit()

	print("--- Parte 3: integração (fluxo completo) e interface ---")
	await _check_full_integration_flow()
	await _check_sell_panel_ui()
	await _check_inventory_ui()
	await _check_sell_box_solid()

	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	_finish()


func _finish() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check_structure() -> void:
	_field = _world.get_node_or_null("FarmingField") as Node2D
	TestFarmFixture.seed_legacy_grid(_field)
	var entities := _world.get_node_or_null("Entities") as Node2D
	_check(_field != null and entities != null, "FarmingField e Entities presentes em DemoWorld")
	if _field == null or entities == null:
		return
	_check(_field.get_index() < entities.get_index(), "FarmingField desenhado antes de Entities")
	_cursor = _field.get_node_or_null("Cursor") as Sprite2D
	for child in _field.get_children():
		if child.has_method("interact"):
			_plots.append(child as Node2D)
	_check(_plots.size() == 12, "12 lotes no canteiro (encontrados: %d)" % _plots.size())
	var movable_ok := true
	for plot in _plots:
		if _plot_has_collision(plot):
			movable_ok = false
	_check(movable_ok, "nenhum lote tem corpo de colisão (todos caminháveis)")

	_player = _world.find_child("Player", true, false) as CharacterBody2D
	_animator = _player.get_node_or_null("Sprite") if _player != null else null
	_check(_player != null and _animator != null, "Player e animator encontrados")

	_sell_box = entities.get_node_or_null("SellBox") as StaticBody2D
	_check(_sell_box != null, "caixa de vendas (SellBox) presente em Entities")
	if _sell_box != null:
		var expected_pos := Vector2(SELL_BOX_CELL.x * TILE_SIZE + 8, SELL_BOX_CELL.y * TILE_SIZE + 8 + 5)
		_check(_sell_box.global_position.distance_to(expected_pos) < 0.5,
			"caixa de vendas na célula %s (pos %s)" % [SELL_BOX_CELL, _sell_box.global_position])
		var sprite := _sell_box.get_node_or_null("Sprite") as Sprite2D
		_check(sprite != null and sprite.texture != null, "caixa de vendas com sprite próprio")
		_check(_sell_box.is_in_group("sell_boxes"), "caixa de vendas no grupo sell_boxes")
		var shape := _sell_box.get_node_or_null("CollisionShape2D") as CollisionShape2D
		_check(_sell_box.collision_layer == 1 and shape != null and shape.shape != null,
			"caixa de vendas é obstáculo sólido na camada World")
		var prompt := _sell_box.get_node_or_null("Prompt") as Label
		_check(prompt != null and not prompt.visible, "indicador E oculto com o jogador longe da caixa")

	_inventory = _main.get_node_or_null("Inventory")
	_economy = _main.get_node_or_null("Economy")
	_ui = _main.get_node_or_null("GameUI")
	_check(_inventory != null and _economy != null and _ui != null,
		"Inventory, Economy e GameUI presentes em main.tscn")
	if _ui != null:
		_hud = _ui.get_node_or_null("HUD") as Control
		_inventory_panel = _ui.get_node_or_null("InventoryPanel") as Control
		_sell_panel = _ui.get_node_or_null("SellPanel") as Control
	_check(_hud != null and _inventory_panel != null and _sell_panel != null,
		"HUD, InventoryPanel e SellPanel presentes em GameUI")
	if _hud != null and _economy != null:
		_check(_hud.get_displayed_coins() == str(_economy.get_coins()),
			"HUD inicia mostrando o saldo configurado (%s)" % _hud.get_displayed_coins())
	if _inventory_panel != null and _sell_panel != null:
		_check(not _inventory_panel.visible and not _sell_panel.visible, "painéis de UI começam fechados")


func _check_input_map() -> void:
	_check(InputMap.has_action("toggle_inventory"), "ação 'toggle_inventory' registrada no InputMap")
	var has_i := false
	for event in InputMap.action_get_events("toggle_inventory"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_I:
			has_i = true
	_check(has_i, "ação 'toggle_inventory' vinculada a tecla I")
	var probe := InputEventKey.new()
	probe.physical_keycode = KEY_I
	_check(InputMap.event_is_action(probe, &"toggle_inventory"),
		"InputMap reconhece a tecla I como 'toggle_inventory'")
	var cancel_probe := InputEventKey.new()
	cancel_probe.keycode = KEY_ESCAPE
	cancel_probe.physical_keycode = KEY_ESCAPE
	_check(InputMap.event_is_action(cancel_probe, &"ui_cancel"), "Esc mapeado em 'ui_cancel'")


func _place_player(target: Vector2, facing: Vector2) -> void:
	_player.global_position = target
	_player.velocity = Vector2.ZERO
	if _animator != null and _animator.has_method("set_facing"):
		_animator.call("set_facing", facing)
	await _wait_physics(3)


func _place_actor_cell(cell: Vector2i, facing: Vector2) -> void:
	var position := Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)
	await _place_player(position, facing)


func _place_near_sell_box() -> void:
	await _place_player(_sell_box.global_position + Vector2(-14, 2), Vector2.RIGHT)
	await _wait_physics(2)


func _press_key(key: int) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)
	var release := InputEventKey.new()
	release.keycode = key
	release.physical_keycode = key
	release.pressed = false
	Input.parse_input_event(release)
	# Entrega ja o evento: so aguardar physics_frame nao garante um quadro de
	# processamento, e o evento ficava no buffer (falhas intermitentes).
	Input.flush_buffered_events()
	await _wait_physics(2)


func _press_interact() -> void:
	await _press_key(KEY_E)


func _check_walk_over_prepared() -> void:
	# Prepara os 9 lotes da grade 3x3 e caminha pela coluna central, de cima a baixo.
	var prepared_ok := true
	for row in GRID_ROWS:
		for column in GRID_COLUMNS:
			var plot := _field.get_plot_at(GRID_ORIGIN + Vector2i(column, row)) as StaticBody2D
			if not plot.prepare()["performed"]:
				prepared_ok = false
	_check(prepared_ok, "9 lotes da grade 3x3 preparados")
	# Celula (34,24): corredor logo acima da grade.
	await _place_actor_cell(GRID_ORIGIN + Vector2i(1, -1), Vector2.DOWN)
	var start_y: float = _player.position.y
	var collisions := 0
	Input.action_press("move_down")
	for i in 50:
		await physics_frame
		collisions += _player.get_slide_collision_count()
	Input.action_release("move_down")
	await _wait_physics(8)
	var last_row_y: float = (GRID_ORIGIN.y + GRID_ROWS - 1) * TILE_SIZE + TILE_SIZE * 0.5
	_check(_player.position.y > last_row_y + 8.0,
		"jogador caminha sobre os terrenos preparados e atravessa a grade 3x3 (y %.1f -> %.1f)"
		% [start_y, _player.position.y])
	_check(collisions == 0, "nenhuma colisão ao caminhar sobre os lotes preparados")


func _check_walk_over_crops() -> void:
	# Planta nos 9 lotes e caminha pela linha do meio, de oeste a leste.
	var crops_ok := true
	for row in GRID_ROWS:
		for column in GRID_COLUMNS:
			var plot := _field.get_plot_at(GRID_ORIGIN + Vector2i(column, row)) as StaticBody2D
			plot.plant(CropData.CARROT)
			var crop := plot.get_node("Crop") as Sprite2D
			if plot.state != Plot.State.PLANTED or not crop.visible:
				crops_ok = false
	_check(crops_ok, "9 lotes da grade plantados (cenouras visíveis)")
	# Celula (32,26): corredor a oeste da grade.
	await _place_actor_cell(GRID_ORIGIN + Vector2i(-1, 1), Vector2.RIGHT)
	var start_x: float = _player.position.x
	var collisions := 0
	Input.action_press("move_right")
	for i in 50:
		await physics_frame
		collisions += _player.get_slide_collision_count()
	Input.action_release("move_right")
	await _wait_physics(8)
	var last_col_x: float = (GRID_ORIGIN.x + GRID_COLUMNS - 1) * TILE_SIZE + TILE_SIZE * 0.5
	_check(_player.position.x > last_col_x + 6.0,
		"jogador atravessa a plantação 3x3 (x %.1f -> %.1f)" % [start_x, _player.position.x])
	_check(collisions == 0, "plantações não funcionam como obstáculos (nenhuma colisão)")


func _check_grid_3x3_selection() -> void:
	var all_selected := true
	var all_cursor := true
	for row in GRID_ROWS:
		for column in GRID_COLUMNS:
			var cell := GRID_ORIGIN + Vector2i(column, row)
			var plot := _field.get_plot_at(cell) as Node2D
			# Um tile ao norte (corredor ou outro lote) olhando para baixo.
			await _place_actor_cell(cell + Vector2i.UP, Vector2.DOWN)
			if _field.get_target_plot() != plot:
				all_selected = false
				print("  seleção falhou em ", cell)
			if not (_cursor.visible and _cursor.global_position == plot.global_position):
				all_cursor = false
	_check(all_selected, "todos os 9 lotes da grade 3x3 podem ser selecionados")
	_check(all_cursor, "indicador acompanha o lote selecionado em toda a grade")

	var center_cell := GRID_ORIGIN + Vector2i(1, 1)
	var center_plot := _field.get_plot_at(center_cell) as Node2D
	var below_center := _field.get_plot_at(center_cell + Vector2i.DOWN) as Node2D
	await _place_actor_cell(center_cell + Vector2i.DOWN, Vector2.UP)
	_check(_field.get_target_plot() == center_plot,
		"lote central selecionado olhando para cima a partir do lote abaixo")
	await _place_actor_cell(center_cell, Vector2.DOWN)
	_check(_field.get_target_plot() == below_center,
		"de pé no lote central, olhando para baixo: seleciona o lote a frente")
	await _place_actor_cell(center_cell + Vector2i.DOWN, Vector2.DOWN)
	_check(_field.get_target_plot() == below_center,
		"sem lote a frente: o lote sob os pes vira alvo (borda da grade)")
	await _place_actor_cell(GRID_ORIGIN + Vector2i(1, GRID_ROWS), Vector2.DOWN)
	_check(_field.get_target_plot() == null and not _cursor.visible,
		"corredor abaixo da grade olhando para fora: sem alvo")


func _check_grid_3x3_watering() -> void:
	var all_watered := true
	for row in GRID_ROWS:
		for column in GRID_COLUMNS:
			var cell := GRID_ORIGIN + Vector2i(column, row)
			var plot := _field.get_plot_at(cell) as StaticBody2D
			await _place_actor_cell(cell + Vector2i.UP, Vector2.DOWN)
			_field.call("water_target")
			if not plot.watered:
				all_watered = false
				print("  rega falhou em ", cell)
	_check(all_watered, "todos os 9 lotes da grade 3x3 podem ser regados com o regador")
	var center_plot := _field.get_plot_at(GRID_ORIGIN + Vector2i(1, 1)) as StaticBody2D
	var center_soil := center_plot.get_node("Soil") as Sprite2D
	var center_crop := center_plot.get_node("Crop") as Sprite2D
	_check(center_plot.watered and center_soil.frame == 2 and center_crop.visible,
		"lote central utilizado normalmente (regado, solo molhado, cultura visível)")


func _check_obstacle_blocks_interaction() -> void:
	var plot_a := _field.get_plot_at(Vector2i(33, 25)) as Node2D
	var plot_b := _field.get_plot_at(Vector2i(33, 26)) as Node2D
	await _place_actor_cell(Vector2i(33, 25), Vector2.DOWN)
	_check(_field.get_target_plot() == plot_b, "sem obstáculo: lote a frente selecionado")
	# Obstaculo solido temporario exatamente entre o jogador e o lote.
	var obstacle := StaticBody2D.new()
	obstacle.name = "TestObstacle"
	obstacle.collision_layer = 1
	obstacle.collision_mask = 0
	var collision := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 4)
	collision.shape = rect
	obstacle.add_child(collision)
	obstacle.position = (plot_a.global_position + plot_b.global_position) * 0.5
	_world.add_child(obstacle)
	await _wait_physics(3)
	_check(_field.get_target_plot() == null and not _cursor.visible,
		"obstáculo sólido bloqueia a interação através dele")
	obstacle.queue_free()
	await _wait_physics(3)
	_check(_field.get_target_plot() == plot_b,
		"removido o obstáculo: o lote a frente volta a ser selecionado")


func _check_props_collision() -> void:
	# Pedra (mesma referencia da Etapa 1).
	var rock := _find_prop_near("Rock_", Vector2(ROCK_CELL.x * TILE_SIZE + 8, ROCK_CELL.y * TILE_SIZE + 13), 6.0)
	_check(rock != null, "pedra de referência encontrada perto de %s" % ROCK_CELL)
	if rock != null:
		await _place_player(rock.global_position + Vector2(0, 26), Vector2.UP)
		Input.action_press("move_up")
		await _wait_physics(50)
		var blocked_y: float = _player.position.y
		await _wait_physics(30)
		_check(_player.get_slide_collision_count() > 0, "pedra continua bloqueando (colisão detectada)")
		_check(absf(_player.position.y - blocked_y) < 0.5
			and absf(_player.position.y - (rock.global_position.y + 7.0)) < 1.5,
			"jogador para na pedra sem atravessar (y=%.1f)" % _player.position.y)
		Input.action_release("move_up")
		await _wait_physics(10)

	# Arvore: tronco logo acima da trilha principal (celula 36,20), vindo de baixo.
	var tree := _find_prop_near("Tree_", Vector2(TREE_CELL.x * TILE_SIZE + 8, TREE_CELL.y * TILE_SIZE + 12), 8.0)
	_check(tree != null, "árvore de referência encontrada perto de %s" % TREE_CELL)
	if tree != null:
		await _place_player(tree.global_position + Vector2(0, 28), Vector2.UP)
		Input.action_press("move_up")
		await _wait_physics(50)
		var tree_blocked_y: float = _player.position.y
		await _wait_physics(30)
		_check(_player.get_slide_collision_count() > 0, "árvore continua bloqueando (colisão detectada)")
		_check(absf(_player.position.y - tree_blocked_y) < 0.5
			and absf(_player.position.y - (tree.global_position.y + 8.0)) < 1.5,
			"jogador para no tronco sem atravessar (y=%.1f, árvore y=%.1f)"
			% [_player.position.y, tree.global_position.y])
		Input.action_release("move_up")
		await _wait_physics(10)


func _check_inventory_unit() -> void:
	var inv: Node = InventoryScript.new()
	root.add_child(inv)
	var events := {"count": 0}
	inv.changed.connect(func() -> void: events["count"] += 1)
	_check(inv.get_count(ItemData.CARROT) == 0 and inv.get_items().is_empty(), "inventário começa vazio")
	_check(inv.add_item(ItemData.CARROT, 3) == 3 and inv.get_count(ItemData.CARROT) == 3,
		"adicionar cenouras (3)")
	_check(events["count"] == 1, "sinal changed emitido ao adicionar")
	var items: Array = inv.get_items()
	_check(items.size() == 1 and items[0]["id"] == ItemData.CARROT and items[0]["count"] == 3,
		"get_items lista a cenoura com quantidade 3")
	_check(inv.remove_item(ItemData.CARROT, 2) and inv.get_count(ItemData.CARROT) == 1,
		"remover cenouras (2 -> resta 1)")
	_check(not inv.remove_item(ItemData.CARROT, 2) and inv.get_count(ItemData.CARROT) == 1,
		"impede remover mais do que existe (estoque intacto)")
	_check(not inv.remove_item(ItemData.CARROT, 0) and not inv.remove_item(ItemData.CARROT, -1),
		"impede remover quantidade zero ou negativa")
	_check(inv.add_item(ItemData.CARROT, 0) == 0 and inv.get_count(ItemData.CARROT) == 1,
		"impede adicionar quantidade zero")
	_check(inv.add_item(&"ruby", 2) == 0 and not inv.has_item(&"ruby"),
		"item fora do catálogo é rejeitado")
	_check(inv.can_remove(ItemData.CARROT, 1) and not inv.can_remove(ItemData.CARROT, 2),
		"can_remove confere o estoque")
	inv.clear()
	_check(inv.get_total_items() == 0 and inv.get_items().is_empty(), "clear esvazia o inventário")
	root.remove_child(inv)
	inv.queue_free()


func _check_economy_unit() -> void:
	# Carteira isolada.
	var wallet: RefCounted = WalletScript.new(30)
	_check(wallet.get_coins() == 30, "carteira inicia com saldo configurável (30)")
	_check(WalletScript.new(-50).get_coins() == 0, "saldo inicial negativo é tratado como zero")
	_check(wallet.add_coins(15) and wallet.get_coins() == 45, "carteira adiciona moedas")
	_check(wallet.remove_coins(20) and wallet.get_coins() == 25, "carteira remove moedas")
	_check(not wallet.remove_coins(26) and wallet.get_coins() == 25, "carteira impede saldo negativo")
	_check(not wallet.remove_coins(-5) and not wallet.add_coins(0) and not wallet.add_coins(-1),
		"carteira rejeita valores inválidos")
	_check(wallet.can_afford(25) and not wallet.can_afford(26), "can_afford confere o saldo")

	# Economia isolada com inventario proprio.
	var inv: Node = InventoryScript.new()
	root.add_child(inv)
	var eco: Node = EconomyScript.new()
	eco.starting_coins = 35
	root.add_child(eco)
	await _wait_physics(1)
	_check(eco.get_coins() == 35, "economia inicia com saldo configurado (35)")
	var events := {"count": 0, "last": -1}
	eco.coins_changed.connect(func(coins: int) -> void:
		events["count"] += 1
		events["last"] = coins)
	_check(eco.add_coins(15) and eco.get_coins() == 50 and events["last"] == 50,
		"adicionar moedas atualiza saldo e notifica (sinal coins_changed)")
	_check(eco.remove_coins(20) and eco.get_coins() == 30, "remover moedas atualiza o saldo")
	_check(not eco.remove_coins(31) and eco.get_coins() == 30, "economia impede saldo negativo")
	_check(not eco.remove_coins(-1) and eco.get_coins() == 30, "remoção negativa rejeitada")

	eco.bind_inventory(inv)
	_check(ItemData.sell_price(ItemData.CARROT) == 20 and eco.price_of(ItemData.CARROT) == 20,
		"preço unitário da cenoura configurável = 20 moedas")
	inv.add_item(ItemData.CARROT, 5)
	var result: Dictionary = eco.ship(ItemData.CARROT, 1)
	_check(result["performed"] and result["total"] == 20
		and inv.get_count(ItemData.CARROT) == 4 and eco.get_coins() == 30 and eco.shipped_total() == 20,
		"1 cenoura na caixa: -1 estoque, 20 moedas a receber e saldo igual")
	result = eco.ship(ItemData.CARROT, 3)
	_check(result["performed"] and result["total"] == 60
		and inv.get_count(ItemData.CARROT) == 1 and eco.shipped_total() == 80,
		"várias cenouras (3): -3 estoque e mais 60 a receber")
	var coins_before: int = eco.get_coins()
	result = eco.ship(ItemData.CARROT, 2)
	_check(not result["performed"] and inv.get_count(ItemData.CARROT) == 1
		and eco.get_coins() == coins_before,
		"venda sem estoque suficiente é bloqueada sem alterar nada")
	result = eco.ship(ItemData.CARROT, 0)
	_check(not result["performed"] and result["message"] != "", "quantidade zero rejeitada")
	result = eco.ship(ItemData.CARROT, -2)
	_check(not result["performed"], "quantidade negativa rejeitada")
	result = eco.ship(&"ruby", 1)
	_check(not result["performed"] and eco.price_of(&"ruby") == 0,
		"item sem preço não pode ser vendido")
	result = eco.ship(ItemData.CARROT, 1)
	_check(result["performed"] and inv.get_count(ItemData.CARROT) == 0 and eco.shipped_total() == 100,
		"todas as cenouras restantes na caixa")
	result = eco.ship(ItemData.CARROT, 1)
	_check(not result["performed"] and eco.shipped_total() == 100, "sem estoque é bloqueado")
	_check(eco.take_back(ItemData.CARROT) == 5 and inv.get_count(ItemData.CARROT) == 5 and eco.shipped_total() == 0,
		"dá para tirar tudo de volta antes de dormir")
	eco.ship(ItemData.CARROT, 5)
	var report: Dictionary = eco.settle()
	_check(report["total"] == 100 and eco.get_coins() == 130 and eco.get_shipped().is_empty(),
		"de manhã a caixa paga 100 moedas e esvazia")
	_check(eco.settle()["total"] == 0 and eco.get_coins() == 130, "caixa vazia não paga de novo")
	root.remove_child(inv)
	inv.queue_free()
	root.remove_child(eco)
	eco.queue_free()


func _check_full_integration_flow() -> void:
	# Fluxo completo: prepare -> plante -> regue -> cresca -> colha -> venda.
	var plot := _field.get_plot_at(FLOW_CELL) as StaticBody2D
	# De pe no lote ao norte (36,25) olhando para o lote do fluxo (36,26).
	await _place_actor_cell(FLOW_CELL + Vector2i.UP, Vector2.DOWN)
	_check(_field.get_target_plot() == plot, "lote do fluxo selecionado (de pé na grade olhando para baixo)")
	_check(plot.state == Plot.State.UNPREPARED, "lote do fluxo começa intacto")
	await _press_interact()
	_check(plot.state == Plot.State.PREPARED, "fluxo 1/9: E prepara o terreno")
	await _press_interact()
	_check(plot.state == Plot.State.PLANTED and plot.growth_stage == CropData.Stage.SEED,
		"fluxo 2/9: E planta a cenoura")
	_field.call("water_target")
	_check(plot.watered, "fluxo 3/9: o regador rega")
	var seed_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED)
	var growing_time: float = CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING)
	plot.advance_time(seed_time + 0.1)
	_check(plot.growth_stage == CropData.Stage.GROWING and not plot.watered,
		"fluxo 4/9: crescimento avança e consome a água")
	_field.call("water_target")
	_check(plot.watered, "fluxo 4b/9: o regador rega novamente")
	plot.advance_time(growing_time + 0.1)
	_check(plot.state == Plot.State.MATURE and plot.is_mature(), "fluxo 4c/9: cenoura madura")
	var before_count: int = _inventory.get_count(ItemData.CARROT)
	await _press_interact()
	_check(plot.state == Plot.State.PREPARED, "fluxo 5/9: E colhe a cenoura")
	await _wait_physics(1)
	_check(_inventory.get_count(ItemData.CARROT) == before_count + 1,
		"fluxo 6/9: cenoura entrou no inventário (+1)")
	_check(_field.get_node_or_null("HarvestFeedback") != null, "feedback visual da colheita criado")

	# Ir ate a caixa de vendas e interagir com E.
	await _place_near_sell_box()
	_check(_sell_box.is_player_in_range(), "jogador ao lado da caixa de vendas")
	var prompt := _sell_box.get_node_or_null("Prompt") as Label
	_check(prompt != null and prompt.visible, "indicador E visível perto da caixa")
	await _press_interact()
	_check(_ui.is_sell_panel_open(), "fluxo 7/9: E na caixa abre a interface de venda")
	_check(_sell_panel.get_row_count() == 1 and _sell_panel.get_quantity(ItemData.CARROT) >= 1,
		"interface lista a cenoura")
	var price_label := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/Info/PriceLabel") as Label
	_check(price_label != null and price_label.text == "20 moedas cada",
		"valor unitário exibido no painel (20 moedas cada)")
	var owned_label := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/OwnedLabel") as Label
	_check(owned_label != null and owned_label.text == "x%d" % (before_count + 1),
		"quantidade disponível exibida no painel")
	var icon := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/Icon") as TextureRect
	_check(icon != null and icon.texture != null, "ícone do produto exibido no painel")
	_sell_panel.set_quantity(ItemData.CARROT, 1)
	var coins_before: int = _economy.get_coins()
	var sale: Dictionary = _sell_panel.confirm_ship(ItemData.CARROT)
	_check(sale["performed"] and sale["total"] == 20, "fluxo 8/9: cenoura na caixa (20 moedas a receber)")
	_check(_inventory.get_count(ItemData.CARROT) == before_count, "fluxo 9/9: inventário atualizado (-1)")
	_check(_economy.get_coins() == coins_before and _economy.shipped_total() == 20, "fluxo 10/10: o saldo só muda de manhã")
	var message := _sell_panel.get_node_or_null("Frame/MessageLabel") as Label
	_check(message != null and message.text.contains("+20"), "mensagem de venda exibida no painel")
	_economy.settle()
	_check(_hud.get_displayed_coins() == str(coins_before + 20), "HUD mostra o saldo depois do pagamento")
	# E com a venda aberta e' consumido pela UI (nao interage com o mundo).
	await _press_interact()
	_check(_ui.is_sell_panel_open(), "E com a venda aberta não fecha nem reabre o painel")
	await _press_key(KEY_ESCAPE)
	_check(not _ui.is_sell_panel_open(), "Esc fecha a interface de venda")


func _check_sell_panel_ui() -> void:
	# Reabre o painel pelo E para testar seletor de quantidade e botoes.
	_inventory.add_item(ItemData.CARROT, 3)
	await _place_near_sell_box()
	await _press_interact()
	_check(_ui.is_sell_panel_open(), "painel de venda reabre com E")
	_check(_sell_panel.get_row_count() == 1 and _sell_panel.get_quantity(ItemData.CARROT) == 1,
		"quantidade selecionada começa em 1")
	var name_label := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/Info/NameLabel") as Label
	_check(name_label != null and name_label.text == "Cenoura", "nome do produto exibido no painel")
	var qty_label := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/QuantityLabel") as Label
	var minus_button := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/MinusButton") as Button
	var plus_button := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/PlusButton") as Button
	_check(qty_label != null and qty_label.text == "1", "seletor exibe quantidade 1")
	_check(minus_button != null and minus_button.disabled, "botão - desabilitado na quantidade mínima")
	_check(plus_button != null and not plus_button.disabled, "botão + habilitado com estoque")
	plus_button.pressed.emit()
	plus_button.pressed.emit()
	_check(_sell_panel.get_quantity(ItemData.CARROT) == 3 and qty_label.text == "3",
		"botão + aumenta a quantidade (3)")
	_check(plus_button.disabled, "botão + desabilitado ao atingir o estoque")
	minus_button.pressed.emit()
	_check(_sell_panel.get_quantity(ItemData.CARROT) == 2 and qty_label.text == "2",
		"botão - diminui a quantidade (2)")
	_check(_sell_panel.set_quantity(ItemData.CARROT, 99) == 3,
		"quantidade limitada ao estoque disponível")
	_check(_sell_panel.set_quantity(ItemData.CARROT, 0) == 1
		and _sell_panel.set_quantity(ItemData.CARROT, -5) == 1,
		"quantidade mínima = 1")
	_sell_panel.set_quantity(ItemData.CARROT, 2)
	var coins_before: int = _economy.get_coins()
	var ship_button := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/ShipButton") as Button
	_check(ship_button != null, "botão Colocar presente")
	ship_button.pressed.emit()
	_check(_inventory.get_count(ItemData.CARROT) == 1 and _economy.get_coins() == coins_before and _economy.shipped_total() == 40,
		"botão Colocar põe a quantidade escolhida (2 -> 40 a receber)")
	_check(_sell_panel.get_quantity(ItemData.CARROT) == 1,
		"quantidade reiniciada para 1 após a venda")
	_inventory.add_item(ItemData.CARROT, 2)
	var coins_before_all: int = _economy.get_coins()
	var ship_all_button := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/Row_carrot/ShipAllButton") as Button
	_check(ship_all_button != null, "botão Tudo presente")
	ship_all_button.pressed.emit()
	_check(_inventory.get_count(ItemData.CARROT) == 0
		and _economy.get_coins() == coins_before_all and _economy.shipped_total() == 100,
		"Tudo põe todas as unidades na caixa")
	_check(_sell_panel.get_row_count() == 0, "sem estoque: produto sai da lista")
	var empty_label := _sell_panel.get_node_or_null("Frame/Scroll/ProductsList/EmptyLabel") as Label
	_check(empty_label != null and empty_label.text.contains("Nenhum produto"),
		"lista vazia mostra aviso")
	_check(_hud.get_displayed_coins() == str(_economy.get_coins()),
		"HUD acompanha o saldo após as vendas")
	await _press_key(KEY_ESCAPE)
	_check(not _ui.is_sell_panel_open(), "Esc fecha o painel de venda")
	# De costas para a caixa (olhando para o canteiro) ela nao reage nem mostra E.
	await _place_player(_sell_box.global_position + Vector2(-14, 2), Vector2.LEFT)
	await _wait_physics(2)
	var prompt_after := _sell_box.get_node_or_null("Prompt") as Label
	_check(not _sell_box.can_interact(),
		"olhando para o canteiro (de costas para a caixa): caixa não reage")
	_check(prompt_after != null and not prompt_after.visible,
		"indicador E some quando o jogador não está olhando para a caixa")


func _check_inventory_ui() -> void:
	# A fixture deu sementes para o plantio a mao; esta parte confere a mochila vazia.
	_inventory.remove_item(ItemData.CARROT_SEEDS, _inventory.get_count(ItemData.CARROT_SEEDS))
	_check(not _ui.is_inventory_open() and not _inventory_panel.visible,
		"painel de inventário começa fechado")
	await _press_key(KEY_I)
	_check(_ui.is_inventory_open() and _inventory_panel.visible, "tecla I abre o inventário")
	_check(_inventory_panel.get_slot_count() == 0 and _inventory.get_total_items() == 0,
		"inventário vazio: nenhum espaco exibido")
	var empty_label := _inventory_panel.get_node_or_null("Frame/EmptyLabel") as Label
	_check(empty_label != null and empty_label.visible, "aviso 'Nenhum item' visível com inventário vazio")
	_inventory.add_item(ItemData.CARROT, 4)
	await _wait_physics(1)
	_check(_inventory_panel.get_slot_count() == 1, "adicionar item cria espaco na interface")
	_check(_inventory_panel.get_displayed_count(ItemData.CARROT) == 4,
		"quantidade exibida na interface = 4")
	var icon := _inventory_panel.get_node_or_null("Frame/ItemsGrid/Slot_1/Icon") as TextureRect
	_check(icon != null and icon.texture != null, "ícone da cenoura exibido no espaco")
	_check(not empty_label.visible, "aviso some quando há itens")
	_inventory.remove_item(ItemData.CARROT, 1)
	await _wait_physics(1)
	_check(_inventory_panel.get_displayed_count(ItemData.CARROT) == 3,
		"interface atualiza após remoção (3)")
	_check(_hud.get_displayed_coins() == str(_economy.get_coins()),
		"remoção de item não altera o saldo exibido no HUD")

	# Movimento continua funcionando com o inventario aberto (nao trava o jogo).
	await _place_actor_cell(GRID_ORIGIN + Vector2i(1, -1), Vector2.DOWN)
	var start_y: float = _player.position.y
	Input.action_press("move_down")
	await _wait_physics(12)
	Input.action_release("move_down")
	await _wait_physics(6)
	_check(_player.position.y > start_y + 5.0,
		"jogador continua se movendo com o inventário aberto (y %.1f -> %.1f)"
		% [start_y, _player.position.y])
	await _press_key(KEY_I)
	_check(not _ui.is_inventory_open(), "tecla I fecha o inventário")
	await _press_key(KEY_I)
	await _press_key(KEY_ESCAPE)
	_check(not _ui.is_inventory_open(), "Esc também fecha o inventário")

	_inventory.remove_item(ItemData.CARROT, 3)
	await _wait_physics(1)
	_check(_inventory_panel.get_slot_count() == 0 and empty_label.visible,
		"remover todo o estoque esvazia a interface e mostra o aviso")


func _check_sell_box_solid() -> void:
	# A caixa de vendas e' um obstaculo solido (nao da para atravessar).
	await _place_player(_sell_box.global_position + Vector2(-20, 0), Vector2.RIGHT)
	Input.action_press("move_right")
	await _wait_physics(30)
	_check(_player.get_slide_collision_count() > 0, "caixa de vendas bloqueia o jogador (colisão detectada)")
	_check(_player.position.x > _sell_box.global_position.x - 12.0
		and _player.position.x < _sell_box.global_position.x - 4.0,
		"jogador para na frente da caixa sem atravessar (x=%.1f, caixa x=%.1f)"
		% [_player.position.x, _sell_box.global_position.x])
	Input.action_release("move_right")
	await _wait_physics(10)


func _plot_has_collision(plot: Node) -> bool:
	if plot.get_node_or_null("CollisionShape2D") != null:
		return true
	if plot is CollisionObject2D:
		var body := plot as CollisionObject2D
		for owner_id in body.get_shape_owners():
			if body.shape_owner_get_shape_count(owner_id) > 0:
				return true
	return false


func _find_prop_near(prefix: String, expected: Vector2, tolerance: float = 6.0) -> Node2D:
	var entities := _world.get_node("Entities")
	var best: Node2D = null
	var best_distance := INF
	for child in entities.get_children():
		if not (child is Node2D) or not String(child.name).begins_with(prefix):
			continue
		var distance: float = (child as Node2D).global_position.distance_to(expected)
		if distance < best_distance:
			best_distance = distance
			best = child as Node2D
	return best if best_distance <= tolerance else null