extends SceneTree
## Validacao da criacao (2026-12-22): comprar a planta com a Dalva, escolher o
## lugar na grade da fazenda, a obra que fica pronta de manha, comprar Haxe e
## Terrabell com o Tiao na floresta, a sala, o produto diario e o jogo salvo.
## Uso: godot --headless --path . --script res://tools/validate_stage39.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
## Lugar livre na fazenda (base da planta) para cada predio, nos testes.
const SPOTS := {&"coop": Vector2(600, 400), &"barn": Vector2(504, 400)}

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: CharacterBody2D
var _clock: DayClock
var _inventory: Inventory
var _economy: Economy
var _placer: PlaceablePlacer


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_terrabell()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_player = get_first_node_in_group(&"player") as CharacterBody2D
	_clock = _main.get("_clock")
	_clock.paused = true
	_inventory = _main.get("_inventory")
	_economy = _main.get("_economy")
	# O jogo comeca com poucas moedas; este teste compra bastante.
	_economy.add_coins(10000)
	_placer = _main.get("_placer")
	await _check_empty_farm()
	await _check_plans()
	await _check_placing()
	await _check_built()
	await _check_rancher()
	for house: StringName in Ranch.HOUSES:
		await _check_house(house)
	await _check_days()
	_check_save()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_terrabell() -> void:
	print("--- Terrabell ---")
	var data := load("res://assets/monsters/terrabell.tres") as MonsterData
	_check(data != null and data.get_element_names() == (["Normal", "Pedra"] as Array[String]), "Terrabell é Normal e Pedra")
	_check(data.sprite != null and ResourceLoader.exists("res://art/terrabell/terrabell_frames.tres")
		and ResourceLoader.exists("res://art/terrabell/terrabell_back_frames.tres"), "tem retrato e poses de batalha")
	_check(not MonsterCatalog.has_monster(&"terrabell"), "é de criação: fora do catálogo de batalha, como o Haxe")


func _check_empty_farm() -> void:
	print("--- Fazenda no comeco ---")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait(3)
	var farm := _regions.get_current_instance() as RegionBase
	_check(farm.find_children("*", "RanchBuilding", true, false).is_empty() and not farm.has_spawn(&"from_coop"), "sem galinheiro nem celeiro")
	_check(Ranch.HOUSES.keys().all(func(house: StringName) -> bool: return Ranch.lumons(house) == 0 and Ranch.stock(house) == 0),
		"sem animais e sem produtos")
	Ranch.advance_day()
	_check(Ranch.stage(&"coop") == Ranch.Stage.NONE and Ranch.stock(&"coop") == 0, "uma noite não muda nada")


func _check_plans() -> void:
	print("--- Dalva ---")
	var panel: Control = (_main.get("_ui") as Node).call("get_house_panel")
	(_main.get("_ui") as Node).call("open_house_panel", "Marcenaria da Dalva")
	_economy.remove_coins(_economy.get_coins())
	_check((panel.call("get_build_row", &"coop") as OfferRow).button.disabled and not panel.call("buy_plan", &"coop")["performed"], "sem moedas não constrói")
	_economy.add_coins(20000)
	_check(not panel.call("buy_plan", &"coop")["performed"], "sem madeira não constrói")
	_inventory.add_item(ItemData.WOOD, 180)
	_check(String(panel.call("buy_plan", &"coop")["message"]) == "Falta pedra.", "sem pedra não constrói")
	_inventory.add_item(ItemData.STONE, 80)
	for house: StringName in Ranch.HOUSES:
		var config := Ranch.config(house)
		var before := [_economy.get_coins(), _inventory.get_count(ItemData.WOOD), _inventory.get_count(ItemData.STONE)]
		_check(panel.call("buy_plan", house)["performed"], "%s: a Dalva entrega a planta" % config.house_name)
		_check(_economy.get_coins() == before[0] - config.build_coins and _inventory.get_count(ItemData.WOOD) == before[1] - config.build_wood
			and _inventory.get_count(ItemData.STONE) == before[2] - config.build_stone, "cobra moedas, madeira e pedra")
		_check(_inventory.get_count(Ranch.plan_item(house)) == 1 and not panel.call("buy_plan", house)["performed"], "uma planta só")
		_check(ItemData.icon(Ranch.plan_item(house)) != null and ItemData.sell_price(Ranch.plan_item(house)) == 0, "a planta tem desenho e não se vende")
	(_main.get("_ui") as Node).call("close_panels")
	await _wait(2)


func _check_placing() -> void:
	print("--- Escolher o lugar ---")
	var farm := _regions.get_current_instance() as RegionBase
	var rock := farm.get_node("Entities/Rock_001") as Node2D
	_placer.hold(&"plan_coop")
	_player.global_position = rock.position + Vector2(0, 24)
	await _wait(2)
	_check(_placer.get_held_item() == &"plan_coop", "a planta fica na mão")
	_check(_placer.get_blocker(farm, &"plan_coop", _placer.base_for(&"plan_coop", rock.position)) == PlaceablePlacer.BLOCKED_NOTICE,
		"em cima da pedra não pode")
	_check(String(_placer.click_at(rock.position)["action"]) == "blocked" and Ranch.stage(&"coop") == Ranch.Stage.PLAN
		and _inventory.get_count(&"plan_coop") == 1, "clicar ali não gasta a planta")
	_mouse_to(rock.position)
	await _wait(3)
	var marks := _placer.get_grid().get_marks()
	_check(marks.size() == 20 and marks.values().has(false) and marks.values().has(true), "quadrados: vermelho na pedra, verde no que está livre")
	_mouse_to(Vector2(rock.position.x + 600, rock.position.y))
	await _wait(2)
	_check(_placer.get_blocker(farm, &"plan_coop", _player.position + Vector2(400, 0)) == PlaceablePlacer.FAR_NOTICE, "longe demais não pode")
	for house: StringName in SPOTS:
		var id := Ranch.plan_item(house)
		_placer.hold(id)
		_player.global_position = SPOTS[house] + Vector2(0, 24)
		await _wait(2)
		# A camera ainda desliza: o mouse acompanha ate' ela parar.
		for i in 90:
			_mouse_to(SPOTS[house] - Vector2(0, 32))
			await _wait(1)
		_check(not _placer.get_grid().get_marks().values().has(false), "%s: lugar livre fica todo verde" % house)
		_check(String(_placer.click_at(SPOTS[house] - Vector2(0, 32))["action"]) == "placed" and Ranch.stage(house) == Ranch.Stage.SITE
			and _inventory.get_count(id) == 0, "o clique começa a obra")
		await _wait(2)
		var site := RanchYard.building(farm, house)
		_check(site != null and site.is_site() and not bool(site.get_node("Door").call("is_visible_in_tree")), "aparece o canteiro, sem porta")
	_hold_empty()
	var coop := RanchYard.building(farm, &"coop")
	_player.global_position = coop.position + Vector2(0, 24)
	_check(String(_placer.click_at(coop.position - Vector2(0, 10))["action"]) == "taken" and Ranch.stage(&"coop") == Ranch.Stage.PLAN
		and _inventory.get_count(&"plan_coop") == 1 and RanchYard.building(farm, &"coop") == null, "no mesmo dia dá para desfazer a obra")
	_placer.hold(&"plan_coop")
	await _wait(2)
	_check(String(_placer.click_at(SPOTS[&"coop"] - Vector2(0, 32))["action"]) == "placed", "e colocar de novo")
	var objects: Array = SaveGame.snapshot_region(farm, "res://scenes/world/demo_world.tscn")["objetos"]
	_check(not objects.any(func(entry: Dictionary) -> bool: return String(entry["n"]).begins_with("Ranch_")), "o prédio não é gravado duas vezes")


func _check_built() -> void:
	print("--- Obra pronta ---")
	await _main.call("_end_day", false)
	_clock.paused = true
	_check(Ranch.is_built(&"coop") and Ranch.is_built(&"barn"), "de manhã os dois estão prontos")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait(3)
	var farm := _regions.get_current_instance() as RegionBase
	for house: StringName in Ranch.HOUSES:
		var building := RanchYard.building(farm, house)
		_check((building.get_node("Sprite") as Sprite2D).texture == Ranch.config(house).exterior, "%s: mostra o prédio" % house)
	_hold_empty()
	_player.global_position = SPOTS[&"coop"] + Vector2(0, 8)
	_check(not bool(_placer.click_at(SPOTS[&"coop"] - Vector2(0, 32)).get("used", false)) and Ranch.is_built(&"coop"), "pronto, não se recolhe mais")
	_regions.change_region(&"coop", &"from_farm")
	await _wait(3)
	_check((_regions.get_current_instance() as RanchInterior).get_lumons().is_empty() and int(_main.call("collect_products")) == 0, "o prédio novo vem vazio")


func _check_rancher() -> void:
	print("--- Fazendeiro Tião ---")
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _wait(3)
	var forest := _regions.get_current_instance() as RegionBase
	var npc := forest.get_node_or_null("Entities/Npc_Tiao") as Npc
	_check(npc != null and npc.service == Npc.SERVICE_RANCHER, "ele fica na floresta")
	_player.global_position = npc.position + Vector2(0, 22)
	await _wait(2)
	_check(not _player.test_move(_player.global_transform, Vector2.ZERO), "dá para parar na frente dele")
	_check(_walks_to(forest.get_spawn_position(&"from_farm")), "dá para ir a pé da entrada da floresta até ele")
	var pen := forest.get_node("Entities/RancherYard/Pen") as LumonPen
	_check(pen.get_lumons().size() == 2, "um de cada no cercado")
	var inside := true
	for i in 1200:
		for lumon in pen.get_lumons():
			lumon.step(0.05)
			inside = inside and pen.area.grow(0.5).has_point(lumon.position)
	_check(inside, "eles não saem do cercado")
	_player.global_position = npc.position + Vector2(0, 22)
	_player.get_node("Sprite").call("set_facing", Vector2.UP)
	await _wait(2)
	var ui: Node = _main.get("_ui")
	_press()
	await _wait(2)
	_check(bool(ui.call("is_dialog_open")), "E abre a conversa")
	for i in 12:
		if bool(ui.call("is_dialog_open")):
			(ui.call("get_dialog_box") as Node).call("advance")
	await _wait(2)
	var panel: Control = ui.call("get_rancher_panel")
	_check(panel.is_open(), "e depois a venda")
	for house: StringName in Ranch.HOUSES:
		var config := Ranch.config(house)
		var coins := _economy.get_coins()
		for i in 3:
			_check(panel.call("buy", house)["performed"], "%s %d comprado" % [config.lumon_name, i + 1])
		_check(_economy.get_coins() == coins - 3 * config.lumon_price, "cobra o preço de cada um")
		_check(not panel.call("buy", house)["performed"] and Ranch.lumons(house) == 3 and (panel.call("get_row", house) as OfferRow).button.disabled,
			"com três, o prédio está cheio")
	panel.close()
	var saved := GameState.get_ranch(&"coop")
	GameState.set_ranch(&"coop", {})
	_check(Ranch.lumon_blocker(&"coop", _economy).contains("galinheiro"), "sem galinheiro ele não vende o Haxe")
	GameState.set_ranch(&"coop", saved)
	_fill_troughs()
	await _main.call("_end_day", false)
	_clock.paused = true


## Racao para todos (a fome e' testada na Etapa 43).
func _fill_troughs() -> void:
	for house: StringName in Ranch.HOUSES:
		_inventory.add_item(ItemData.FEED, 9)
		Ranch.fill_trough(house, _inventory)
		_inventory.remove_item(ItemData.FEED, _inventory.get_count(ItemData.FEED))


func _check_house(house: StringName) -> void:
	var config := Ranch.config(house)
	print("--- %s (%s) ---" % [_regions.get_region_data(house).display_name, config.lumon_name])
	var spawn := StringName("from_%s" % house)
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _wait(3)
	var farm := _regions.get_current_instance() as RegionBase
	var building := RanchYard.building(farm, house)
	_player.global_position = farm.get_spawn_position(spawn)
	await _wait(2)
	_check(not _player.test_move(_player.global_transform, Vector2.ZERO)
		and _player.test_move(_player.global_transform, Vector2(0, -24)), "dá para parar na frente, e a parede segura")
	_check(_walks_to(farm.get_spawn_position(&"from_town")), "dá para ir a pé da estrada da vila até a porta")
	_player.get_node("Sprite").call("set_facing", Vector2.UP)
	await _wait(2)
	_check(bool(building.get_node("Door").call("can_interact")), "a porta responde ao E")
	_press()
	await _wait(4)
	_check(_regions.get_current_region_id() == house, "E entra")
	if _regions.get_current_region_id() != house:
		return

	var room := _regions.get_current_instance() as RanchInterior
	var lumons := room.get_lumons()
	_check(lumons.size() == 3, "três moradores")
	var shape := RectangleShape2D.new()
	shape.size = config.wander_area.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, config.wander_area.get_center())
	query.exclude = [_player.get_rid()]
	_check(room.get_world_2d().direct_space_state.intersect_shape(query).is_empty(), "a área do passeio não tem móveis")
	var starts := lumons.map(func(lumon: RanchLumon) -> Vector2: return lumon.position)
	var inside := true
	var walked := 0
	var close := 0
	for i in 2400:
		for lumon in lumons:
			lumon.step(0.05)
			walked += int(lumon.is_walking())
			inside = inside and config.wander_area.grow(0.5).has_point(lumon.position)
		for a in 3:
			for b in a:
				close += int(lumons[a].get_target().distance_to(lumons[b].get_target()) < config.personal_space - 1.0)
	_check(close == 0, "dois nunca param um em cima do outro")
	_check(inside and walked > 0, "em dois minutos eles andam e não saem da área")
	_check(range(3).all(func(i: int) -> bool: return lumons[i].position != starts[i]), "todos mudaram de lugar")
	var asleep := func(lumon: RanchLumon) -> bool: return lumon.is_sleeping()
	room.set_night(true)
	_check(not lumons.any(asleep), "de noite eles vão andando para a palha")
	for i in 600:
		for lumon in lumons:
			lumon.step(0.05)
	_check(lumons.all(asleep) and (room.get_node("RoomArt") as Sprite2D).texture == config.night_art,
		"dormem, e as janelas escurecem")
	room.set_night(false)
	_check(not lumons.any(asleep), "de manhã acordam")

	var spot := room.get_products()
	var inventory := _inventory
	_check(Ranch.stock(house) == 3 and spot.shown_products() == 3, "três produtos na manhã seguinte à compra")
	_player.global_position = spot.global_position + Vector2(0, 16)
	await _wait(2)
	_check(not _player.test_move(_player.global_transform, Vector2.ZERO) and spot.can_interact(), "dá para chegar neles")
	_press()
	await _wait(1)
	_check(inventory.get_count(config.product) == 3 and Ranch.stock(house) == 0 and spot.shown_products() == 0,
		"E pega os três")
	_check(int(_main.call("collect_products")) == 0 and inventory.get_count(config.product) == 3, "vazio não dá nada")
	_check(ItemData.sell_price(config.product) > 0 and ItemData.icon(config.product) != null, "tem desenho e preço de venda")

	_regions.change_region(RegionCatalog.FARM_ID, spawn)
	var minute := _clock.minute
	_clock.set_time(_clock.day, 1260)
	_regions.change_region(house, &"from_farm")
	await _wait(3)
	_check(lumons.all(asleep), "quem entra de noite já acha todos dormindo")
	_clock.set_time(_clock.day, minute)
	for exit: Node2D in get_nodes_in_group(&"region_exits"):
		if room.is_ancestor_of(exit):
			_player.global_position = exit.global_position - Vector2(0, 14)
	# Andando de verdade para baixo, como o jogador faz.
	Input.action_press(&"move_down")
	await _wait(20)
	Input.action_release(&"move_down")
	_check(_regions.get_current_region_id() == RegionCatalog.FARM_ID
		and _player.global_position.distance_to(farm.get_spawn_position(spawn)) < 40.0, "encostar na saída volta para a fazenda")


func _check_days() -> void:
	print("--- Dias ---")
	_fill_troughs()
	await _main.call("_end_day", false)
	_check(Ranch.HOUSES.keys().all(func(house: StringName) -> bool: return Ranch.stock(house) == 3),
		"dormir traz três produtos novos em cada prédio")
	Ranch.advance_day()
	Ranch.advance_day()
	for house: StringName in Ranch.HOUSES:
		_check(Ranch.stock(house) == Ranch.config(house).slots, "%s: sem pegar, para em seis" % house)
		_regions.change_region(house, &"from_farm")
		await _wait(3)
		_check((_regions.get_current_instance() as RanchInterior).get_products().shown_products() == 6, "e os seis aparecem")


func _check_save() -> void:
	print("--- Jogo salvo ---")
	var saved := JSON.parse_string(JSON.stringify(GameState.to_save())) as Dictionary
	var base := Ranch.position_of(&"coop")
	GameState.reset_progress()
	_check(Ranch.stage(&"coop") == Ranch.Stage.NONE, "jogo novo começa sem nada")
	GameState.load_save(saved)
	_check(Ranch.is_built(&"coop") and Ranch.position_of(&"coop") == base and Ranch.lumons(&"barn") == 3 and Ranch.stock(&"barn") == 6,
		"prédios, lugar, animais e produtos voltam do jogo salvo")
	saved["criacao"] = {"coop": 3, "barn": 3}
	GameState.reset_progress()
	GameState.load_save(saved)
	_check(Ranch.stage(&"coop") == Ranch.Stage.NONE and Ranch.stage(&"barn") == Ranch.Stage.NONE, "um jogo salvo do teste abre sem os prédios prontos")


## Busca em passos de 8 px, com o corpo do jogador, de onde ele esta' ate' `goal`.
func _walks_to(goal: Vector2) -> bool:
	var open: Array[Vector2] = [_player.global_position]
	var seen := {open[0]: true}
	while not open.is_empty() and seen.size() < 20000:
		var at: Vector2 = open.pop_front()
		if at.distance_to(goal) < 12.0:
			return true
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var next := at + way * 8.0
			if not seen.has(next) and not _player.test_move(Transform2D(0.0, at), way * 8.0):
				seen[next] = true
				open.append(next)
	return false


func _hold_empty() -> void:
	var hotbar: Hotbar = _main.call("get_hotbar")
	for i in Hotbar.SLOTS:
		if _inventory.get_slot(i) == null:
			hotbar.select(i)
			return


## Leva o mouse a um ponto do mapa (direto no placer: sem janela nao ha' mouse).
func _mouse_to(point: Vector2) -> void:
	_placer.set("_mouse", _placer.get_canvas_transform() * point)


func _press() -> void:
	var press := InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	root.push_input(press)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	print(("[OK] " if condition else "[FALHA] ") + message)
	if not condition:
		_failures += 1
