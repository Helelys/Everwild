extends SceneTree
## Validacao dos predios de criacao (2026-12-22): galinheiro (Haxe) e celeiro
## (Terrabell). Para cada um: o predio na fazenda, a sala, os Lumons passeando e
## dormindo, o produto diario, a venda e o jogo salvo. Tambem a Terrabell.
## Uso: godot --headless --path . --script res://tools/validate_stage39.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
## Por predio: nome na fazenda, metade da largura e altura do desenho.
const BUILDINGS := {&"coop": ["Coop", 46.0, 84.0], &"barn": ["Barn", 58.0, 108.0]}

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: CharacterBody2D
var _clock: DayClock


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


func _check_house(house: StringName) -> void:
	var config := Ranch.config(house)
	print("--- %s (%s) ---" % [_regions.get_region_data(house).display_name, config.lumon_name])
	var spawn := StringName("from_%s" % house)
	var info: Array = BUILDINGS[house]
	_regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _wait(3)
	var farm := _regions.get_current_instance() as RegionBase
	var building := farm.get_node_or_null("Entities/%s" % info[0]) as StaticBody2D
	_check(building != null, "está na fazenda")
	var solid := building.get_node("CollisionShape2D") as CollisionShape2D
	var size := (solid.shape as RectangleShape2D).size
	var body := Rect2(solid.global_position - size * 0.5, size).grow(4.0)
	var crossed: Array = farm.get_entities().get_children().filter(func(node: Node) -> bool:
		return node is Node2D and node != building and node != _player and body.has_point((node as Node2D).position))
	_check(crossed.is_empty(), "nada da fazenda fica no meio dele %s" % [crossed])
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
	var inventory: Inventory = _main.get("_inventory")
	_check(Ranch.stock(house) == 3 and spot.shown_products() == 3, "três produtos no primeiro dia")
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
	GameState.set_ranch_stock(&"coop", 2)
	GameState.set_ranch_stock(&"barn", 5)
	var saved := JSON.parse_string(JSON.stringify(GameState.to_save())) as Dictionary
	GameState.reset_progress()
	GameState.load_save(saved)
	_check(Ranch.stock(&"coop") == 2 and Ranch.stock(&"barn") == 5, "os produtos vão para o jogo salvo")
	saved.erase("criacao")
	GameState.load_save(saved)
	_check(Ranch.stock(&"coop") == 3 and Ranch.stock(&"barn") == 3, "um jogo salvo de antes abre com os do primeiro dia")


## Busca em passos de 8 px, com o corpo do jogador, de onde ele esta' ate' `goal`.
func _walks_to(goal: Vector2) -> bool:
	var open: Array[Vector2] = [_player.global_position]
	var seen := {open[0]: true}
	while not open.is_empty() and seen.size() < 6000:
		var at: Vector2 = open.pop_front()
		if at.distance_to(goal) < 12.0:
			return true
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var next := at + way * 8.0
			if not seen.has(next) and not _player.test_move(Transform2D(0.0, at), way * 8.0):
				seen[next] = true
				open.append(next)
	return false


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
