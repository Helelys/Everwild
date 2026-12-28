extends SceneTree
## Validacao da taverna (2026-12-23): receitas do dia sem repeticao, compra,
## jogo salvo, moradores sentados e conversando a noite, volta para casa e
## janelas noturnas em todos os interiores.
## Uso: godot --headless --path . --script res://tools/validate_stage42.gd

const NIGHT := 1290
const ROOMS: Array[StringName] = [&"shop", &"smithy", &"hospital", &"furniture_shop", &"house_c", &"carpentry", &"tavern", &"cabin", &"house_a", &"house_b", &"greenhouse", &"atelier"]

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _economy: Economy
var _ui: Node
var _player: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_rotation()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_economy = _main.get("_economy")
	# O jogo comeca com poucas moedas; este teste compra bastante.
	_economy.add_coins(10000)
	_ui = _main.get("_ui")
	_player = get_first_node_in_group(&"player") as Node2D
	await _check_shop()
	await _check_night()
	await _check_walk()
	await _check_windows()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_rotation() -> void:
	print("--- Cardápio ---")
	var all := CookingConfig.shared().recipe_ids()
	var bad: Array[String] = []
	var orders := {}
	for save_seed in range(1, 41):
		GameState.set_tavern_seed(save_seed)
		var shown: Array[StringName] = []
		for day in range(1, 49):
			var today := RecipeShop.offers(day)
			if today.size() != 5:
				bad.append("semente %d dia %d: %d receitas" % [save_seed, day, today.size()])
			for id in today:
				if today.count(id) > 1:
					bad.append("semente %d dia %d repete %s" % [save_seed, day, id])
			shown.append_array(today)
		for start in range(0, shown.size() - all.size() + 1, all.size()):
			var seen := {}
			for id in shown.slice(start, start + all.size()):
				seen[id] = true
			if seen.size() != all.size():
				bad.append("semente %d volta %d" % [save_seed, start / all.size()])
		orders[str(shown.slice(0, 5))] = true
	_check(bad.is_empty(), "5 por dia e nenhuma volta antes de todas as %d aparecerem %s" % [all.size(), bad.slice(0, 3)])
	_check(orders.size() > 30, "cada partida tem a sua ordem (%d de 40)" % orders.size())
	GameState.reset_progress()
	var before := RecipeShop.offers(3)
	var save: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	GameState.set_tavern_seed(7)
	GameState.load_save(save)
	_check(RecipeShop.offers(3) == before, "reabrir o jogo não muda o cardápio")
	save.erase("taverna")
	GameState.load_save(save)
	_check(RecipeShop.offers(1).size() == 5, "jogo salvo antigo abre normalmente")


func _check_shop() -> void:
	print("--- Venda ---")
	_clock.set_time(2, 720)
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(4)
	var keeper := _regions.get_current_instance().find_child("Npc_Nilo", true, false) as Npc
	_check(keeper != null and keeper.is_present() and keeper.service == Npc.SERVICE_TAVERN, "o Nilo atende de dia")
	_check(not _residents().any(func(n: Npc) -> bool: return n.is_sitting()), "de dia as mesas estão vazias")
	_player.global_position = Vector2(224, 118)
	await _wait(4)
	await _press(&"interact")
	for i in 12:
		if _ui.get_recipe_panel().is_open():
			break
		await _press(&"interact")
	var panel: Control = _ui.get_recipe_panel()
	_check(panel.is_open() and panel.get_offer_ids() == RecipeShop.offers(2), "falar com ele no balcão abre as 5 receitas do dia")
	_check(_ui.is_panel_open(), "o jogo sabe que há um painel aberto")
	var id := RecipeShop.offers(2)[0]
	var cost := RecipeShop.price(id)
	var coins := _economy.get_coins()
	_check(cost > 0 and cost % 10 == 0, "preço redondo: %d" % cost)
	var bought: Dictionary = panel.buy(id)
	_check(bought["performed"] and GameState.knows_recipe(id) and _economy.get_coins() == coins - cost, "comprar cobra e ensina a receita")
	_check(panel.get_row(id).button.disabled and not panel.buy(id)["performed"] and _economy.get_coins() == coins - cost,
		"a que já sabe não é cobrada de novo")
	var other := RecipeShop.offers(3).filter(func(r: StringName) -> bool: return not RecipeShop.offers(2).has(r))[0] as StringName
	_check(not panel.buy(other)["performed"], "a de outro dia não está à venda")
	_economy.remove_coins(_economy.get_coins())
	var poor: Dictionary = panel.buy(RecipeShop.offers(2)[1])
	_check(not poor["performed"] and not GameState.knows_recipe(RecipeShop.offers(2)[1]), "sem moedas não compra")
	await _press(&"interact")
	_check(not panel.is_open(), "E fecha")
	await _wait(4)


func _check_night() -> void:
	print("--- Noite na taverna ---")
	_player.global_position = Vector2(224, 204)
	_clock.set_time(2, NIGHT)
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	await _wait(4)
	_check(_residents().is_empty(), "às 21:30 não há ninguém na rua")
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(4)
	var here := _residents().filter(func(n: Npc) -> bool: return n.routine_spot != NpcSchedule.HOME)
	var expected := NpcSchedule.HOMES.keys().filter(func(id: StringName) -> bool:
		return String(NpcSchedule.entry_at(id, NIGHT)["spot"]).begins_with(NpcSchedule.TAVERN_PREFIX))
	_check(here.size() == expected.size() and here.size() == 14, "os %d que jantam fora estão na taverna" % here.size())
	_check(here.all(func(n: Npc) -> bool: return n.is_sitting()), "e todos sentados")
	var tavern := _regions.get_current_instance() as TavernInterior
	var seated := 0
	var alone := 0
	for table in tavern.tables():
		var guests := tavern.guests(table)
		seated += guests.size()
		alone += int(guests.size() < 2)
	_check(seated == here.size() and alone == 0, "divididos nas %d mesas, ninguém sozinho" % tavern.tables().size())
	for table in tavern.tables():
		var speaker := tavern.chat(table)
		_check(speaker != null and speaker.has_node(SpeechBubble.NODE_NAME), "na %s alguém fala" % table.name)
	_check(here.all(func(n: Npc) -> bool: return not n.lines.is_empty()), "todos têm o que dizer")
	await create_timer(6.0).timeout
	_check(here.any(func(n: Npc) -> bool: return n.has_node(SpeechBubble.NODE_NAME)), "a conversa continua sozinha")
	# Iara so' sai de casa depois da primeira missao.
	GameState.clear_selection()
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(3)
	_check(not _residents().any(func(n: Npc) -> bool: return n.routine_id == &"iara"), "antes da primeira missão a Iara fica no trabalho")
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)


func _check_walk() -> void:
	print("--- Ida e volta ---")
	# Quem sai da taverna anda ate' a porta e some.
	_clock.set_time(2, 1370)
	await _wait(3)
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(3)
	var lena := _resident(&"lena")
	var clara := _resident(&"clara")
	var first := lena if NpcSchedule.entry_at(&"lena", 1385)["spot"] == NpcSchedule.HOME else clara
	_check(first.is_sitting(), "às 22:50 ainda está na mesa")
	_clock.set_time(2, 1385)
	await _wait(3)
	_check(first.is_walking() and not first.is_sitting(), "depois se levanta e sai andando")
	first.walk_speed = 900.0
	await _arrival(first)
	_check(not first.is_present(), "e some pela porta")
	first.walk_speed = 36.0
	# Todos atravessam a cidade da taverna ate' em casa.
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	var stuck: Array[String] = []
	for id: StringName in NpcSchedule.HOMES:
		var dines: bool = NpcSchedule.DAYS[id].any(func(step: Array) -> bool: return String(step[1]).begins_with(NpcSchedule.TAVERN_PREFIX))
		if not dines or NpcSchedule.home_of(id) == RegionCatalog.TAVERN_ID:
			continue
		var leave := 0
		for step: Array in NpcSchedule.DAYS[id]:
			if step[1] == NpcSchedule.HOME:
				leave = step[0]
		_clock.set_time(3, leave - 10)
		_regions.change_region(RegionCatalog.FARM_ID, &"from_town")
		_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
		await _wait(2)
		_clock.set_time(3, leave)
		await _wait(2)
		var npc := _any(id)
		var door := (_regions.get_current_instance() as RegionBase).get_spawn_position(&"from_tavern")
		if npc == null or not npc.is_walking() or npc.global_position.distance_to(door) > 60.0:
			stuck.append(String(id))
			continue
		var length := 0.0
		var home := (_regions.get_current_instance() as RegionBase).get_spawn_position(StringName("from_%s" % NpcSchedule.home_of(id)))
		var route := WalkGrid.build(_regions.get_current_instance()).path(npc.global_position, home)
		for i in range(1, route.size()):
			length += route[i - 1].distance_to(route[i])
		var minutes := length / npc.walk_speed / _clock.config.seconds_per_tick * _clock.config.tick_minutes
		if leave + minutes >= 1560:
			stuck.append("%s chegaria às %d" % [id, leave + minutes])
		npc.walk_speed = 4000.0
		await _arrival(npc)
		if npc.is_present():
			stuck.append("%s não chegou" % id)
		npc.walk_speed = 36.0
	_check(stuck.is_empty(), "cada um sai da porta da taverna e chega em casa antes das 2:00 %s" % [stuck])
	# Todo lugar da taverna tem caminho desde a porta.
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(3)
	var tavern := _regions.get_current_instance() as RegionBase
	var grid := WalkGrid.build(tavern)
	var lost: Array[String] = []
	for spot in NpcSchedule.spots(RegionCatalog.TAVERN_ID):
		var marker := tavern.get_node_or_null("Spots/%s" % spot) as Marker2D
		if marker == null or grid.path(tavern.get_spawn_position(&"from_town"), marker.position).is_empty():
			lost.append(String(spot))
	_check(lost.is_empty() and NpcSchedule.spots(RegionCatalog.TAVERN_ID).size() == 14, "14 lugares com caminho desde a porta %s" % [lost])


func _check_windows() -> void:
	print("--- Janelas ---")
	GameState.set_house_level(9)
	var bad: Array[String] = []
	for id in ROOMS:
		_clock.set_time(4, 700)
		_regions.change_region(id, &"from_farm" if id == &"cabin" else &"from_town")
		await _wait(4)
		var sprites := _backgrounds()
		var day := sprites.map(func(s: Sprite2D) -> Texture2D: return s.texture)
		if sprites.is_empty() or day.any(func(t: Texture2D) -> bool: return t.resource_path.begins_with(NightRooms.DIR)):
			bad.append("%s de dia" % id)
		_clock.set_time(4, NIGHT)
		await _wait(3)
		for sprite: Sprite2D in sprites:
			if not sprite.texture.resource_path.begins_with(NightRooms.DIR):
				bad.append("%s de noite (%s)" % [id, sprite.texture.resource_path.get_file()])
		_clock.set_time(5, 700)
		await _wait(3)
		if sprites.map(func(s: Sprite2D) -> Texture2D: return s.texture) != day:
			bad.append("%s não voltou" % id)
	_check(bad.is_empty(), "%d salas: sol de dia, lua à noite, sol de novo %s" % [ROOMS.size(), bad])


## Fundos com janela (sala e comodos da reforma) da regiao atual.
func _backgrounds() -> Array:
	var region := _regions.get_current_instance()
	var out := [region.get_node("RoomArt")]
	var wings := region.get_node_or_null(CabinInterior.WING_NODE)
	if wings != null:
		out.append_array(wings.get_children().filter(func(n: Node) -> bool: return n is Sprite2D))
	return out


## Espera quem esta' andando chegar (um ponto do caminho por quadro).
func _arrival(npc: Npc) -> void:
	for i in 400:
		if not npc.is_walking():
			return
		await _wait(1)


func _residents() -> Array[Npc]:
	return (_main.call("get_town_life") as TownLife).residents().filter(func(n: Npc) -> bool: return n.is_present())


func _any(id: StringName) -> Npc:
	for npc in (_main.call("get_town_life") as TownLife).residents():
		if npc.routine_id == id:
			return npc
	return null


func _resident(id: StringName) -> Npc:
	return _any(id)


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await _wait(3)
	var release := InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	await _wait(2)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame
		await process_frame


func _check(ok: bool, text: String) -> void:
	print(("OK    " if ok else "FALHA ") + text)
	if not ok:
		_failures += 1
