extends "res://tools/validate_stage78.gd"
## Etapa 80 (2026-12-27): vida de casal: regras de encontro e visita, textos,
## os 16 encontros jogados e as visitas a' fazenda.
##   godot --headless --path . --script res://tools/validate_stage80.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const DATE_STEPS := ["pass"]
## O desmaio de cansaço.
const END_MINUTE := 1560
const ALL: Array[StringName] = [&"sandy", &"emily", &"jheny", &"alana", &"martim", &"caique", &"davi", &"ravi"]


func _who() -> Array[StringName]:
	return []


func _check_more() -> void:
	for id in ALL:
		_check_texts(id)
	_check_rules()
	_check_panel()
	Engine.time_scale = SPEED
	for index in ALL.size():
		await _check_dates(ALL[index], 20 + index * 14)
	await _check_visits()
	Engine.time_scale = 1.0


func _court(id: StringName, bond: StringName = Friendship.BOND_ROMANCE) -> void:
	var record := GameState.friend_record(id)
	record["cenas"] = _config.scene_levels.size()
	record["laco"] = bond
	GameState.meet(id)


func _reset() -> void:
	for id in ALL:
		GameState.friend_record(id).clear()


func _check_texts(id: StringName) -> void:
	print("--- Textos de casal: %s ---" % id)
	var data := YouthYard.data_of(id)
	_check(data.romance.size() >= 7 and data.dates.size() == 2 and data.visits.size() == 3, "7 falas de namoro, 2 encontros e 3 visitas")
	_check_lines("falas de namoro", data.romance)
	for visit in data.visits:
		_check(ItemData.has_item(visit["item"]) and int(visit["amount"]) > 0, "a visita traz %s" % visit["item"])
		_check_lines("visita", [visit["lines"]])
	for date in data.dates:
		var texts: Array = []
		var options: Array = []
		var bad: Array = []
		for step: Dictionary in date["steps"]:
			if not step["do"] in STEPS + DATE_STEPS:
				bad.append(step["do"])
			for key: String in ["frames", "texture"]:
				if step.has(key) and not ResourceLoader.exists(step[key]):
					bad.append(step[key])
			texts.append(step.get("lines", []))
			for option: Dictionary in step.get("options", []):
				texts.append(option["lines"])
				options.append(option["text"])
		_check(bad.is_empty() and options.size() >= 4, "\"%s\": passos conhecidos e escolhas %s" % [date["title"], bad])
		_check(options.all(func(text: String) -> bool: return PlayerProfile.fmt(text).length() <= CHOICE_LIMIT), "\"%s\": botões cabem" % date["title"])
		_check_lines(date["title"], texts)
		_check(int(date["to"]) + _config.date_minutes < END_MINUTE, "\"%s\": volta antes do desmaio" % date["title"])
		var free := range(int(date["from"]), int(date["to"]), 10).filter(func(minute: int) -> bool:
			return NpcSchedule.region_of(id, NpcSchedule.entry_at(id, minute)["spot"]) != &"")
		_check(free.size() >= 6, "\"%s\": dá para encontrar a pessoa nesse horário" % date["title"])


func _check_rules() -> void:
	print("--- Regras ---")
	_reset()
	_check(Couple.visitor(3) == &"" and Couple.date_now(&"sandy", 3, 600).is_empty(), "sem namoro não há visita nem encontro")
	_court(&"davi", Friendship.BOND_FRIEND)
	_check(Couple.visitor(3) == &"" and Couple.date_now(&"davi", 3, 600).is_empty(), "amizade não vira encontro")
	_court(&"sandy")
	_check(not Couple.date_now(&"sandy", 1, 600).is_empty() and not Couple.date_now(&"sandy", 1, 1100).is_empty(), "há encontro de dia e de noite")
	_check(Couple.date_now(&"sandy", 1, 400).is_empty() and Couple.date_now(&"sandy", 1, 1400).is_empty(), "cedo demais ou tarde demais, não")
	Couple.live_date(&"sandy", Couple.date_now(&"sandy", 1, 600)["title"], 1)
	_check(Couple.date_now(&"sandy", 2, 600).is_empty(), "um encontro por semana")
	_check(not Couple.date_now(&"sandy", 8, 600).is_empty(), "na outra semana pode de novo")
	_court(&"ravi")
	_check(not Couple.date_now(&"ravi", 2, 600).is_empty(), "sair com um não impede sair com outro")
	var seen := {}
	for day in range(1, 13):
		if Couple.visitor(day) != &"":
			seen[day] = Couple.visitor(day)
	_check(seen.size() == 4 and seen[3] != seen[6] and seen[3] == seen[9], "os pares se revezam a cada três dias %s" % seen)
	_check(Couple.next_visit(&"sandy", 1) != Couple.next_visit(&"ravi", 1) and Couple.next_visit(&"davi", 1) == 0, "o painel sabe quem vem e quando")


func _check_panel() -> void:
	print("--- Painel ---")
	var panel := load("res://scripts/ui/friends_panel.gd") as GDScript
	var text: String = panel.next_step(&"sandy", 8)
	_check(text.contains("Convide para sair") and text.contains("Visita a fazenda"), "o painel diz quando convidar e quando vem a visita: %s" % text.replace("\n", " / "))
	_check(panel.next_step(&"davi", 1) == panel.ALL_LIVED, "na amizade, a história completa")


## Os dois encontros, pelo convite de verdade: conversa, botao, cena e volta.
func _check_dates(id: StringName, first_day: int) -> void:
	print("--- Encontros: %s ---" % id)
	_reset()
	_court(id)
	var dates := YouthYard.data_of(id).dates
	for index in dates.size():
		var date: Dictionary = dates[index]
		var title := String(date["title"])
		var day := first_day + index * 7
		if Couple.visitor(day) == id:
			day += 1
		var minute := _minute_for(id, date)
		var where := NpcSchedule.region_of(id, NpcSchedule.entry_at(id, minute)["spot"])
		var npc := await _meet(id, {"region": where, "from": minute - LEAVE_MARGIN}, day)
		(_main.get("_energy") as Node).call("set_energy", 10)
		_player().global_position = npc.global_position + Vector2(-22, 6)
		var before := _clock.minute
		npc.talk()
		for i in 40:
			if _box.is_choosing() or not _box.is_open():
				break
			_box.advance()
		_check(_box.is_choosing() and _box.get_choices()[1] == FriendTalk.DATE_ASK, "\"%s\": aparece o convite" % title)
		_box.choose(1)
		await process_frame
		var doubled := await _play_through(id, index)
		await _until(func() -> bool: return _player().is_control_enabled())
		_check(Couple.times_dated(id, title) == 1 and doubled.is_empty(), "\"%s\": vivido, sem ninguém em dobro %s" % [title, doubled])
		_check(_player().is_control_enabled() and _all_visible(), "\"%s\": o controle volta" % title)
		_check(_clock.day == day and _clock.minute >= before + _config.date_minutes and _clock.minute < END_MINUTE, "\"%s\": o tempo passou (%d para %d)" % [title, before, _clock.minute])
		_check(int((_main.get("_energy") as Node).call("get_energy")) >= 10 + _config.date_energy, "\"%s\": devolve energia" % title)
		_check(Couple.date_now(id, day, _clock.minute).is_empty(), "\"%s\": só na outra semana" % title)


## Uma hora do encontro em que a pessoa ja' esta' parada no lugar dela.
func _minute_for(id: StringName, date: Dictionary) -> int:
	for minute in range(int(date["from"]) + 60, int(date["to"]), 10):
		if NpcSchedule.entry_at(id, minute)["spot"] == NpcSchedule.entry_at(id, minute - 40)["spot"]:
			return minute
	return int(date["from"]) + 60


func _check_visits() -> void:
	print("--- Visitas ---")
	_reset()
	_court(&"sandy")
	_court(&"ravi")
	var inventory := _main.get("_inventory") as Inventory
	inventory.clear()
	var guest := Couple.visitor(3)
	var other := Couple.visitor(6)
	var npc := await _visit(guest, 3)
	_check(npc != null and npc.is_present() and npc.global_position.distance_to(YouthYard.VISIT_AT) < 2.0, "o par espera ao lado da cabana")
	_check(_find(other) == null, "só vem um de cada vez")
	var visit := Couple.visit_of(guest)
	for slot in 200:
		if inventory.space_for(visit["item"]) <= 0:
			break
		inventory.add_item(ItemData.WOOD, 99)
	npc.talk()
	await _wait(6)
	_check(Couple.visit_pending(guest, 3) and _player().is_control_enabled(), "de mochila cheia, o presente espera")
	inventory.clear()
	await _receive(npc)
	_check(inventory.get_count(visit["item"]) == int(visit["amount"]) and not Couple.visit_pending(guest, 3), "entrega %s" % visit["item"])
	await _receive(npc)
	_check(inventory.get_count(visit["item"]) == int(visit["amount"]), "uma vez por visita")
	_check(Couple.visit_of(guest) != visit, "a próxima visita é outra")
	_clock.set_time(3, _config.visit_to + 5)
	_town_life().call("snap")
	await _wait(4)
	_check(not npc.is_present(), "às 9h a pessoa vai embora")
	npc = await _visit(other, 6)
	_check(npc != null and npc.is_present() and _find(guest) == null, "na visita seguinte vem o outro")
	_check((await _visit(guest, 7)) == null and _find(other) == null, "em dia sem visita não há ninguém")
	var saved := GameState.to_save()
	var visits := int(GameState.friend_record(guest).get("visitas", 0))
	Couple.live_date(guest, YouthYard.data_of(guest).dates[0]["title"], 7)
	saved = GameState.to_save()
	GameState.reset_progress()
	GameState.load_save(JSON.parse_string(JSON.stringify(saved)))
	_check(int(GameState.friend_record(guest).get("visitas", 0)) == visits and Couple.dated_this_week(guest, 7)
		and Couple.times_dated(guest, YouthYard.data_of(guest).dates[0]["title"]) == 1, "encontros e visitas ficam salvos")


func _visit(id: StringName, day: int) -> Npc:
	_regions.change_region(RegionCatalog.CABIN_ID, &"bed")
	_clock.set_time(day, _config.visit_from + 10)
	await _wait(4)
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _wait(4)
	_town_life().call("snap")
	await _wait(2)
	return _find(id)


func _receive(npc: Npc) -> void:
	npc.talk()
	for i in 60:
		if _box.is_choosing():
			_box.choose(0)
		elif _box.is_open():
			_box.advance()
		await process_frame
	await _until(func() -> bool: return _player().is_control_enabled())
