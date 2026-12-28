extends SceneTree
## Validacao da Etapa 12: plantacao criada pelo jogador com o totem.
## Confere: a fazenda comeca sem lotes; a mesa da cabana da' 9 sementes; o
## totem sai da bancada (2026-12-22); "Usar" o totem finca um campo 5x5 arado
## (totem no meio, 24 lotes); plantar a
## mao gasta 1 semente; o rubi sai da lista de monstros ao entrar no totem e
## volta ao sair; o trabalho por elemento (Fogo/Normal so' planta, Agua rega,
## Grama colhe para o totem, Agua+Grama faz tudo); e arrancar o totem vazio.
## Uso: godot --headless --path . --script res://tools/validate_stage12.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const FarmTotemScript := preload("res://scripts/farming/farm_totem.gd")
const CRAFTING := preload("res://assets/data/crafting.tres")
const TILE := 16
## Celula livre da fazenda onde o jogador fica para fincar o totem (olhando
## para baixo, o centro do campo fica 2 celulas abaixo).
const STAND_CELL := Vector2i(33, 23)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _inventory: Inventory
var _souls: SoulInventory


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	print("=== Validação da Etapa 12 (totem de plantação) ===")
	_check_items()
	_check_abilities()
	await _check_game()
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


func _finish() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	if _main != null:
		_main.queue_free()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
		quit(0)
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
		quit(1)


func _check_items() -> void:
	print("--- Itens ---")
	_check(ItemData.icon(ItemData.CARROT_SEEDS) != null and ItemData.display_name(ItemData.CARROT_SEEDS) == "Sementes de cenoura",
		"pacote de sementes de cenoura no catálogo, com ícone")
	_check(ItemData.icon(ItemData.FARM_TOTEM) != null and ItemData.is_usable(ItemData.FARM_TOTEM),
		"totem de plantação no catálogo, usável pela mochila")
	_check(ItemData.is_usable(ItemData.CARROT) and not ItemData.is_usable(ItemData.CARROT_SEEDS),
		"cenoura se come ('Usar'); semente não")


func _check_abilities() -> void:
	print("--- Trabalho por elemento ---")
	var cases := [
		[MonsterCatalog.VARKHAN_ID, false, false, "Fogo só planta"],
		[MonsterCatalog.KAEDRON_ID, false, false, "Normal só planta"],
		[MonsterCatalog.NERITH_ID, true, false, "Água planta e rega"],
		[MonsterCatalog.SYLVARN_ID, false, true, "Grama planta e colhe (não rega)"],
		[MonsterCatalog.MYRTHALIS_ID, true, true, "Água + Grama faz tudo"],
	]
	for c in cases:
		var a: Dictionary = FarmTotemScript.abilities_for(MonsterCatalog.get_monster(c[0]))
		_check(a["plant"] and a["water"] == c[1] and a["harvest"] == c[2], c[3])
	_check(not FarmTotemScript.abilities_for(null)["plant"], "sem rubi ninguém trabalha")


func _check_game() -> void:
	print("--- Na partida ---")
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_inventory = _main.get_node("Inventory") as Inventory
	_souls = GameState.get_soul_inventory()
	_player = _regions.get_player() as Player
	var selection = _ui.get_monster_selection()
	selection.select_option(MonsterCatalog.VARKHAN_ID)
	selection.request_confirmation()
	selection.confirm_selection()
	await _wait_physics(6)

	var farm := _regions.get_instance(RegionCatalog.FARM_ID)
	var field := farm.get_node("FarmingField")
	_check(field.get_plot_count() == 0, "a fazenda começa sem plantação pronta (%d lotes)" % field.get_plot_count())

	# Mesa da cabana.
	var cabin := _regions.get_instance(RegionCatalog.CABIN_ID)
	var pickup := cabin.find_child("TablePickup", true, false) as TablePickup
	_check(pickup != null and not pickup.is_collected() and pickup.get_node_or_null("Icon_carrot_seeds") != null,
		"sementes em cima da mesa da cabana")
	_main.call("_on_pickup_requested", pickup)
	_check(_inventory.get_count(ItemData.CARROT_SEEDS) == 9 and _inventory.get_count(ItemData.FARM_TOTEM) == 0,
		"pegar na mesa: 9 sementes na mochila e nenhum totem")

	# O totem sai da bancada de trabalho.
	var recipe: Dictionary = CRAFTING.recipe_for(ItemData.FARM_TOTEM)
	_check(not recipe.is_empty() and bool(recipe.get("table", false)), "o totem é uma receita da bancada")
	_check(not CRAFTING.craft(_inventory, ItemData.FARM_TOTEM, false)["performed"], "sem bancada o totem não é feito")
	_check(not CRAFTING.craft(_inventory, ItemData.FARM_TOTEM, true)["performed"], "sem materiais o totem não é feito")
	var cost: Dictionary = recipe.get("cost", {})
	for id: StringName in cost:
		_inventory.add_item(id, int(cost[id]))
	var crafted: Dictionary = CRAFTING.craft(_inventory, ItemData.FARM_TOTEM, true)
	_check(crafted["performed"] and _inventory.get_count(ItemData.FARM_TOTEM) == 1,
		"na bancada, com os materiais, sai 1 totem (%s)" % crafted["message"])
	var spent := true
	for id: StringName in cost:
		spent = spent and _inventory.get_count(id) == 0
	_check(spent, "os materiais foram gastos")
	_check(pickup.is_collected() and not pickup.visible, "a mesa fica vazia depois")

	# Fincar fora da fazenda nao pode.
	var refused: Dictionary = _main.call("place_totem")
	_check(not refused["performed"] and _inventory.get_count(ItemData.FARM_TOTEM) == 1,
		"dentro de casa o totem não é fincado (%s)" % refused["message"])

	# Botao Usar na mochila.
	var panel = _ui.get_inventory_panel()
	panel.open()
	panel.select_slot(1)
	_check(panel.get_selected_item() == ItemData.FARM_TOTEM and panel.is_use_available(),
		"mochila: totem selecionado mostra 'Usar'")
	panel.select_slot(0)
	_check(not panel.is_use_available(), "mochila: sementes não mostram 'Usar'")
	panel.close()

	# Fincar na fazenda.
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(3)
	await _stand(STAND_CELL, Vector2.DOWN)
	var center: Vector2i = _main.call("get_totem_target_cell")
	_check(center == STAND_CELL + Vector2i(0, 3), "o meio do totem vai 3 células a frente do jogador")
	var placed: Dictionary = _main.call("place_totem")
	_check(placed["performed"], "totem fincado na fazenda (%s)" % placed["message"])
	var totem := placed.get("totem") as FarmTotem
	if totem == null:
		return
	_check(_inventory.get_count(ItemData.FARM_TOTEM) == 0, "o totem saiu da mochila")
	var plots := totem.get_plots()
	var n := plots.size()
	var all_prepared := n == 24
	for plot in plots:
		all_prepared = all_prepared and plot.state == Plot.State.PREPARED
	_check(all_prepared, "campo 5x5: 24 lotes arados em volta do totem (%d)" % n)
	_check(field.get_plot_at(center + Vector2i(2, 2)) != null and field.get_plot_at(center + Vector2i(-2, -2)) != null
		and field.get_plot_at(center + Vector2i(3, 0)) == null, "os cantos do 5x5 têm lote; fora dele não")
	_check(field.get_plot_at(center) == null and totem.global_position == Vector2(center * TILE) + Vector2(8, 8),
		"o meio do campo é o totem (sem lote)")
	_check(totem.is_in_group(FarmTotemScript.GROUP), "totem no grupo farm_totems")
	var reason: String = _main.call("_totem_area_blocker", farm, field, center + Vector2i(4, 0))
	_check(not reason.is_empty(), "não dá para fincar outro campo por cima (%s)" % reason)

	# Plantar a mao gasta semente.
	var manual: Node2D = field.get_plot_at(center + Vector2i(0, -2))
	await _stand(center + Vector2i(0, -3), Vector2.DOWN)
	await _press_e()
	_check(manual.state == Plot.State.PLANTED and _inventory.get_count(ItemData.CARROT_SEEDS) == 8,
		"plantar a mão (E) gasta 1 semente da mochila")
	var spare := _inventory.get_count(ItemData.CARROT_SEEDS)
	_inventory.remove_item(ItemData.CARROT_SEEDS, spare)
	var dry: Node2D = field.get_plot_at(center + Vector2i(-1, -2))
	await _stand(center + Vector2i(-1, -3), Vector2.DOWN)
	await _press_e()
	_check(dry.state == Plot.State.PREPARED, "sem sementes, E não planta")
	_inventory.add_item(ItemData.CARROT_SEEDS, spare)

	# Rubi de Grama (Sylvarn): planta e colhe, nao rega.
	_souls.add_soul(MonsterCatalog.SYLVARN_ID)
	await _stand(center + Vector2i(0, -1), Vector2.DOWN)
	_check(totem.can_interact(), "ao lado do totem, olhando para ele: E disponível")
	_ui.open_totem_panel(totem)
	await _wait_physics(1)
	var tpanel = _ui.get_totem_panel()
	_check(_ui.is_totem_panel_open(), "E no totem abre o painel do totem")
	_check(tpanel.insert_soul(MonsterCatalog.SYLVARN_ID) and totem.get_soul_id() == MonsterCatalog.SYLVARN_ID,
		"rubi de Sylvarn colocado no totem")
	_check(not _souls.has_soul(MonsterCatalog.SYLVARN_ID), "o rubi saiu da lista de monstros")
	_inventory.add_item(ItemData.CARROT_SEEDS, n - _inventory.get_count(ItemData.CARROT_SEEDS))
	var stored: int = tpanel.store_seeds()
	_check(stored == n and _inventory.get_count(ItemData.CARROT_SEEDS) == 0, "as %d sementes da mochila foram para o totem" % n)
	_check(_count(totem, Plot.State.PLANTED) == n and totem.get_seed_count() == 1,
		"Sylvarn plantou os %d lotes vazios (sobrou 1 semente)" % (n - 1))
	_check(_count_watered(totem) == 0, "Sylvarn (Grama) não rega")
	_check(not totem.can_pull() and not tpanel.request_pull(), "totem com rubi e sementes não pode ser arrancado")

	# O jogador rega; 3 noites e Sylvarn colhe para o totem e replanta.
	for night in 3:
		for plot in totem.get_plots():
			plot.water()
		for plot in totem.get_plots():
			plot.advance_day()
		totem.advance_day()
	_check(totem.get_harvest_count() == n, "Sylvarn colheu as %d cenouras e guardou no totem (%d)" % [n, totem.get_harvest_count()])
	_check(_count(totem, Plot.State.PLANTED) == 1 and totem.get_seed_count() == 0,
		"replantou com a semente que sobrou")
	var taken: int = tpanel.take_harvest()
	_check(taken == n and _inventory.get_count(ItemData.CARROT) == n and totem.get_harvest_count() == 0,
		"pegar colheita: %d cenouras na mochila" % n)

	# Agua (Nerith): rega.
	_check(tpanel.remove_soul() and _souls.has_soul(MonsterCatalog.SYLVARN_ID), "retirar o rubi devolve Sylvarn a lista")
	_souls.add_soul(MonsterCatalog.NERITH_ID)
	_check(tpanel.insert_soul(MonsterCatalog.NERITH_ID), "rubi de Nerith colocado")
	_check(_count_watered(totem) == 1, "Nerith (Água) regou o lote plantado")
	_inventory.add_item(ItemData.CARROT_SEEDS, 3)
	tpanel.store_seeds()
	_check(_count(totem, Plot.State.PLANTED) == 4 and _count_watered(totem) == 4, "Nerith planta e rega as sementes novas")
	for night in 3:
		for plot in totem.get_plots():
			plot.advance_day()
		totem.advance_day()
	_check(_count(totem, Plot.State.MATURE) == 4 and totem.get_harvest_count() == 0,
		"Nerith regou todas as noites, mas não colhe")

	# Fogo (Varkhan): recusado desde 2026-12-28 (so' Agua ou Grama).
	tpanel.remove_soul()
	_souls.add_soul(MonsterCatalog.VARKHAN_ID)
	tpanel.insert_soul(MonsterCatalog.VARKHAN_ID)
	_check(not totem.has_soul() and _souls.has_soul(MonsterCatalog.VARKHAN_ID), "Varkhan (Fogo) é recusado e o rubi fica no baú")
	_souls.remove_soul(MonsterCatalog.VARKHAN_ID)
	_inventory.add_item(ItemData.CARROT_SEEDS, 2)
	tpanel.store_seeds()
	_check(totem.get_seed_count() == 2 and _count(totem, Plot.State.MATURE) == 4, "sem Lumon as sementes esperam no totem")

	# Agua + Grama (Myrthalis): colhe, replanta e rega.
	tpanel.remove_soul()
	_souls.add_soul(MonsterCatalog.MYRTHALIS_ID)
	_inventory.add_item(ItemData.CARROT_SEEDS, 4)
	tpanel.store_seeds()
	tpanel.insert_soul(MonsterCatalog.MYRTHALIS_ID)
	_check(totem.get_harvest_count() == 4 and _count(totem, Plot.State.MATURE) == 0,
		"Myrthalis colheu as 4 maduras")
	_check(_count(totem, Plot.State.PLANTED) == 6 and _count_watered(totem) == 6,
		"Myrthalis replantou e regou tudo")

	# Esvaziar e arrancar.
	tpanel.take_harvest()
	tpanel.take_seeds()
	tpanel.remove_soul()
	_check(totem.can_pull(), "totem vazio pode ser arrancado")
	_check(tpanel.request_pull(), "Arrancar totem pede a main.gd")
	await _wait_physics(2)
	_check(field.get_plot_count() == 0 and not is_instance_valid(totem) or totem.is_queued_for_deletion(),
		"o campo sumiu: o chão voltou ao normal")
	_check(field.get_plot_count() == 0, "nenhum lote sobrou no canteiro")
	_check(_inventory.get_count(ItemData.FARM_TOTEM) == 1, "o totem voltou para a mochila")
	_check(not _ui.is_totem_panel_open(), "o painel do totem fechou")


func _stand(cell: Vector2i, facing: Vector2) -> void:
	_player.global_position = Vector2(cell * TILE) + Vector2(8, 8)
	_player.velocity = Vector2.ZERO
	var animator := _player.get_node_or_null("Sprite")
	if animator != null and animator.has_method("set_facing"):
		animator.call("set_facing", facing)
	await _wait_physics(3)


func _press_e() -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.physical_keycode = KEY_E
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _wait_physics(2)


func _count(totem: FarmTotem, state: int) -> int:
	var n := 0
	for plot in totem.get_plots():
		if plot.state == state:
			n += 1
	return n


func _count_watered(totem: FarmTotem) -> int:
	var n := 0
	for plot in totem.get_plots():
		if plot.state == Plot.State.PLANTED and plot.watered:
			n += 1
	return n
