extends SceneTree
## Validacao da Etapa 30 (2026-12-21): reforma da casa e mira do totem.
##   - a marcenaria da Dalva esta' na vila, com a marceneira dentro;
##   - conversar com ela abre o painel; a primeira reforma e' de graca e fica
##     pronta na hora; a segunda custa moedas;
##   - cada nivel troca a fachada e a colisao na fazenda e abre um comodo novo
##     por dentro (quarto a leste, cozinha a oeste), com paredes, corredor e
##     piso para os moveis;
##   - "Usar" o totem mostra a area 5x5 no mouse e o botao direito finca ali;
##     com o totem escolhido na barra, o botao direito mostra e o segundo finca.
## Rodar: godot --headless --path . --script res://tools/validate_stage30.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const TILE := 16
## Campo livre na fazenda (o mesmo da etapa 12).
const FREE_CENTER := Vector2i(33, 25)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _ui: Node
var _inventory: Inventory


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_config()
	await _check_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_config() -> void:
	print("--- Regras ---")
	GameState.reset_progress()
	var config := HouseUpgrades.config()
	_check(config != null and HouseUpgrades.max_level() == 2, "dois níveis de reforma além da cabana")
	_check(config.costs[1] > 0 and config.costs[2] > config.costs[1], "as duas reformas custam moedas, a segunda mais")
	_check(HouseUpgrades.level() == 0 and HouseUpgrades.level_name(0) == "Cabana", "o jogo começa na cabana")
	_check(not HouseUpgrades.blocker(null).is_empty(), "sem carteira não dá para reformar")
	GameState.set_house_level(2)
	GameState.reset_progress()
	_check(HouseUpgrades.level() == 0, "começar de novo volta para a cabana")
	_check(RegionCatalog.TOWN_INTERIORS.has(RegionCatalog.CARPENTRY_ID), "marcenaria no catálogo de regiões")


func _check_game() -> void:
	print("--- Na partida ---")
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node("Regions") as RegionManager
	_ui = _main.get_node("GameUI")
	_inventory = _main.get_node("Inventory") as Inventory
	var economy := _main.find_child("Economy", true, false) as Economy

	# Vila.
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _wait_physics(3)
	var town := _regions.get_current_instance()
	var shop := town.find_child("Carpentry", true, false)
	var door := shop.get_node_or_null("Door") if shop != null else null
	_check(door != null and door.get("target_region") == RegionCatalog.CARPENTRY_ID, "marcenaria na vila, com a porta para dentro")
	_check(town.find_child("from_carpentry", true, false) != null, "saída da marcenaria na rua")

	# Fachada na fazenda.
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(3)
	var farm := _regions.get_current_instance()
	var house := farm.find_child("Cabin", true, false) as HouseExterior
	_check(house != null and house.get_shown_level() == 0, "na fazenda a casa começa como cabana")
	var start_box := ((house.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D).size

	# Interior na cabana: so' a sala.
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _wait_physics(3)
	var cabin := _regions.get_current_instance() as CabinInterior
	_check(cabin != null and cabin.get_extra_areas().is_empty() and not cabin.is_wing_open("Bedroom"),
		"a cabana começa só com a sala")
	var room_width := cabin.get_map_rect().size.x
	_check(_is_wall(cabin, Vector2(264, 112)), "sem reforma a parede da direita está fechada")

	# Conversa com a marceneira.
	_regions.change_region(RegionCatalog.CARPENTRY_ID, &"from_town")
	await _wait_physics(3)
	var workshop := _regions.get_current_instance()
	var dalva := workshop.find_child("Npc_Dalva", true, false) as Npc
	_check(dalva != null and dalva.service == Npc.SERVICE_CARPENTER, "a Dalva está na marcenaria e faz reformas")
	_main.set("_talking_npc", dalva)
	_main.call("_on_dialog_finished")
	await process_frame
	var panel: Control = _ui.call("get_house_panel")
	_check(panel.call("is_open"), "a conversa abre o painel da reforma")
	economy.add_coins(HouseUpgrades.next_cost())
	var coins := economy.get_coins()
	var first: Dictionary = panel.call("upgrade")
	_check(first["performed"] and HouseUpgrades.level() == 1 and economy.get_coins() == coins - HouseUpgrades.config().costs[1],
		"primeira reforma: cobrada e pronta na hora (%s)" % first["message"])
	panel.call("close")

	# Nivel 1: fachada nova e quarto.
	_check(house.get_shown_level() == 1, "a fachada na fazenda virou a casa do nível 1")
	var box := ((house.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D).size
	_check(box.x > start_box.x, "a casa ocupa mais espaco (%d -> %d px)" % [start_box.x, box.x])
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _wait_physics(3)
	_check(cabin.is_wing_open("Bedroom") and not cabin.is_wing_open("Kitchen"), "nível 1 abre o quarto")
	_check(cabin.get_map_rect().size.x > room_width, "a casa ficou maior por dentro (câmera até o quarto)")
	var bedroom := cabin.get_wing_center("Bedroom")
	_check(not _is_wall(cabin, Vector2(264, 112)) and not _is_wall(cabin, bedroom), "o corredor e o quarto são andaveis")
	_check(_is_wall(cabin, Vector2(272, 64)) and _is_wall(cabin, Vector2(456, 112)), "o quarto tem paredes")
	_check(FurniturePlacer.in_home(cabin, Rect2(bedroom, Vector2(16, 16))), "dá para arrumar móveis no quarto")
	_check(not FurniturePlacer.in_home(cabin, Rect2(240, 104, 16, 16)), "a frente do corredor fica livre de móveis")
	_check(not FurniturePlacer.in_home(cabin, Rect2(cabin.get_wing_center("Kitchen"), Vector2(16, 16))),
		"a cozinha ainda não existe")
	_check(cabin.find_child("Wing_Bedroom_Wardrobe", true, false) != null, "o quarto vem com guarda-roupa")

	# Nivel 2: paga e abre a cozinha.
	economy.add_coins(HouseUpgrades.next_cost())
	coins = economy.get_coins()
	var second: Dictionary = HouseUpgrades.upgrade(economy, _main.get_tree())
	_check(second["performed"] and economy.get_coins() == coins - HouseUpgrades.config().costs[2],
		"segunda reforma cobra %d moedas" % HouseUpgrades.config().costs[2])
	await _wait_physics(2)
	_check(cabin.is_wing_open("Kitchen") and cabin.get_extra_areas().size() == 2, "nível 2 abre a cozinha")
	_check(not _is_wall(cabin, Vector2(56, 112)) and not _is_wall(cabin, cabin.get_wing_center("Kitchen")),
		"o corredor da cozinha é andavel")
	_check(house.get_shown_level() == 2, "a fachada virou o casarão")
	_check(HouseUpgrades.is_maxed() and not HouseUpgrades.blocker(economy).is_empty(), "não há reforma depois do casarão")

	# Totem com o mouse.
	print("--- Totem ---")
	_inventory.add_item(ItemData.FARM_TOTEM, 1)
	_main.call("_on_item_use_requested", ItemData.FARM_TOTEM)
	var aim := _main.call("get_totem_aim") as TotemAim
	_check(not aim.is_active(), "dentro de casa o totem não entra na mira")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait_physics(3)
	_main.call("_on_item_use_requested", ItemData.FARM_TOTEM)
	_check(aim.is_active() and aim.visible, "'Usar' o totem mostra a área no mouse")
	aim.aim_at(Vector2(FREE_CENTER * TILE) + Vector2(4, 4))
	_check(aim.get_center() == FREE_CENTER and aim.get_reason().is_empty(), "num lugar livre a área fica verde")
	var placed := aim.confirm()
	_check(placed["performed"] and not aim.is_active() and _inventory.get_count(ItemData.FARM_TOTEM) == 0,
		"o clique finca o totem ali (%s)" % placed["message"])
	var totem := placed.get("totem") as FarmTotem
	_check(totem != null and totem.global_position == Vector2(FREE_CENTER * TILE) + Vector2(8, 8),
		"o totem ficou no meio da área escolhida")
	_inventory.add_item(ItemData.FARM_TOTEM, 1)
	_main.call("_on_item_use_requested", ItemData.FARM_TOTEM)
	aim.aim_at(Vector2((FREE_CENTER + Vector2i(1, 0)) * TILE))
	_check(not aim.get_reason().is_empty(), "por cima de outro campo a área fica vermelha (%s)" % aim.get_reason())
	_check(not aim.confirm()["performed"] and aim.is_active(), "clicar no vermelho não finca")
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	aim._unhandled_input(cancel)
	_check(not aim.is_active() and _inventory.get_count(ItemData.FARM_TOTEM) == 1, "Esc cancela e o totem fica")

	# Pela barra: totem escolhido, botao direito mostra a area, o segundo finca.
	var hotbar = _main.call("get_hotbar")
	var slot := -1
	for i in 10:
		var entry = _inventory.get_slot(i)
		if entry != null and entry["id"] == ItemData.FARM_TOTEM:
			slot = i
	_check(slot >= 0, "o totem está num espaço da barra (%d)" % slot)
	hotbar.select(slot)
	var right := InputEventAction.new()
	right.action = &"use_tool"
	right.pressed = true
	_check(_main.call("_handle_totem_hotbar", right) and aim.is_active(), "botão direito com o totem na barra mostra a área")
	# Primeiro lugar livre perto do primeiro campo (a fazenda e' fixa: sempre o mesmo).
	var spot2 := FREE_CENTER
	for offset: Vector2i in [Vector2i(6, 0), Vector2i(-6, 0), Vector2i(0, 6), Vector2i(0, -6), Vector2i(12, 0), Vector2i(-12, 0)]:
		aim.aim_at(Vector2((FREE_CENTER + offset) * TILE) + Vector2(4, 4))
		if aim.get_reason().is_empty():
			spot2 = FREE_CENTER + offset
			break
	aim.aim_at(Vector2(spot2 * TILE) + Vector2(4, 4))
	var reason2 := aim.get_reason()
	_check(reason2.is_empty(), "o segundo lugar está livre (%s)" % reason2)
	_check(_main.call("_handle_totem_hotbar", right) and not aim.is_active()
		and _inventory.get_count(ItemData.FARM_TOTEM) == 0, "o segundo botão direito finca o totem")
	var field2 = _regions.get_current_instance().find_child("FarmingField", true, false)
	_check(field2.get_plot_at(spot2 + Vector2i(2, 2)) != null and field2.get_plot_at(spot2 + Vector2i(-2, -2)) != null,
		"o campo fincado pela barra é 5x5")

	_main.queue_free()
	await process_frame
	GameState.reset_progress()


func _is_wall(region: Node2D, point: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = 1
	query.collide_with_areas = false
	for hit in region.get_world_2d().direct_space_state.intersect_point(query, 8):
		var body := hit["collider"] as Node
		if body != null and (body.name == "Walls" or body.name == "WingWalls"):
			return true
	return false


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
