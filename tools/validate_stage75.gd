extends SceneTree
## Etapa 75 (2026-12-27): os jovens da vila e o Valentim: dados, casa, rotina,
## conversa do dia, quem ja' se conhece e o jogo salvo.
##   godot --headless --path . --script res://tools/validate_stage75.gd

const DAY_MINUTES := 1560
const LINE_LIMIT := 120

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_data()
	_check_lines()
	_check_schedule()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions")
	_clock = _main.call("get_day_clock") as DayClock
	await _check_homes()
	await _check_town_walk()
	await _check_talk()
	_check_save()
	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)


func _check_data() -> void:
	print("--- Dados ---")
	for id in YouthYard.IDS:
		var data := YouthYard.data_of(id)
		_check(data != null and data.id == id and data.frames != null and Portraits.of(data.npc_name) != null
			and data.intro.size() >= 2 and data.daily.size() >= 5, "%s: quadros, retrato, apresentação e falas" % id)
		var dines: bool = NpcSchedule.DAYS[id].any(func(step: Array) -> bool: return String(step[1]).begins_with(NpcSchedule.TAVERN_PREFIX))
		_check(dines == not data.tavern.is_empty(), "%s: fala de mesa só para quem senta na taverna" % id)
		var long: Array[String] = []
		for talk: PackedStringArray in [data.intro] + data.daily + data.tavern:
			for line in PlayerProfile.fmt_lines(talk):
				if line.is_empty() or line.length() > LINE_LIMIT or line.contains("{"):
					long.append(line)
		_check(long.is_empty(), "%s: falas cabem na caixa %s" % [id, long])
	_check(YouthYard.data_of(&"lauro") == null and not YouthYard.has(&"lauro"), "os outros moradores não mudam")


func _check_lines() -> void:
	print("--- Conversa do dia ---")
	var data := YouthYard.data_of(&"emily")
	_check(data.lines_for(3, false, false) == data.intro, "na primeira vez ela se apresenta")
	var seen := {}
	for day in range(1, data.daily.size() + 1):
		seen[data.lines_for(day, true, false)] = true
	_check(seen.size() == data.daily.size(), "uma conversa diferente por dia, sem repetir na volta")
	_check(data.lines_for(4, true, false) == data.lines_for(4, true, false), "no mesmo dia a conversa é a mesma")
	_check(data.tavern.has(data.lines_for(4, true, true)), "na mesa da taverna ela fala de outra coisa")


## Nenhum deles divide o lugar com outra pessoa.
func _check_schedule() -> void:
	print("--- Horários ---")
	var clash: Array[String] = []
	for minute in range(360, DAY_MINUTES, 10):
		var taken := {}
		for id: StringName in NpcSchedule.HOMES:
			var spot: StringName = NpcSchedule.entry_at(id, minute)["spot"]
			if spot == NpcSchedule.HOME or String(spot).begins_with("bench"):
				continue
			if taken.has(spot) and (YouthYard.has(id) or YouthYard.has(taken[spot])):
				clash.append("%s e %s em %s às %d" % [id, taken[spot], spot, minute])
			taken[spot] = id
	_check(clash.is_empty(), "ninguém divide o mesmo lugar %s" % [clash.slice(0, 4)])
	_check(NpcSchedule.entry_at(&"martim", 900)["spot"] == &"well_2" and NpcSchedule.entry_at(&"caique", 900)["spot"] == &"well_3",
		"o Martim e o Caíque se encontram no poço à tarde")


func _check_homes() -> void:
	print("--- Em casa ---")
	_clock.set_time(1, 370)
	for id in YouthYard.IDS:
		var home := NpcSchedule.home_of(id)
		_regions.change_region(home, NpcSchedule.exit_spawn(home))
		await _wait(4)
		var npc := _npc(id)
		_check(npc != null and npc.is_present() and npc.global_position.distance_to(YouthYard.data_of(id).home_position) < 2.0,
			"%s está em casa (%s)" % [id, home])
		if npc != null:
			_check(WalkGrid.build(_regions.get_current_instance()).is_free(npc.position), "%s não está dentro de um móvel" % id)
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(3)
	var before := _regions.get_current_instance().find_children("Npc_*", "", true, false).size()
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(3)
	_check(_regions.get_current_instance().find_children("Npc_*", "", true, false).size() == before, "voltar não duplica ninguém")
	var solid := YouthYard.IDS.filter(func(id: StringName) -> bool:
		var npc := _npc(id)
		return npc != null and npc.is_present() == (npc.get_node("CollisionShape2D") as CollisionShape2D).disabled)
	_check(solid.is_empty(), "quem está na sala tem corpo; quem saiu, não %s" % [solid])


## Cada um sai pela porta (ou estrada) certa e chega ao primeiro lugar do dia.
func _check_town_walk() -> void:
	print("--- Na cidade ---")
	for id in YouthYard.IDS:
		var step: Array = NpcSchedule.DAYS[id].filter(func(s: Array) -> bool: return s[1] != NpcSchedule.HOME)[0]
		_clock.set_time(2, step[0] - 10)
		_regions.change_region(RegionCatalog.FARM_ID, &"from_town")
		_regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
		await _wait(3)
		var npc := _npc(id)
		_clock.set_time(2, step[0])
		await _wait(2)
		var town := _regions.get_current_instance() as RegionBase
		var door := town.get_spawn_position(NpcSchedule.town_door(NpcSchedule.home_of(id)))
		var left := npc.is_walking() and npc.global_position.distance_to(door) < 40.0
		npc.walk_speed = 4000.0
		for i in 400:
			if not npc.is_walking():
				break
			await _wait(1)
		npc.walk_speed = 36.0
		var goal := town.get_node("Spots/%s" % step[1]) as Marker2D
		_check(left and npc.is_present() and npc.global_position.distance_to(goal.global_position) < 2.0, "%s vai até %s" % [id, step[1]])


func _check_talk() -> void:
	print("--- Conversar ---")
	_clock.set_time(3, 460)
	_regions.change_region(&"hospital", &"from_town")
	await _wait(4)
	var ui: Node = _main.get("_ui")
	var data := YouthYard.data_of(&"emily")
	var box := ui.call("get_dialog_box") as Control
	_check(not GameState.has_met(&"emily"), "ainda não se conhecem")
	_npc(&"emily").talk()
	await _wait(3)
	_check(box.visible and box.call("has_portrait") and GameState.has_met(&"emily"), "conversar abre a caixa com o retrato")
	box.call("close")
	await _wait(3)
	_check(YouthYard.talk(_npc(&"emily"), 3) == data.lines_for(3, true, false), "depois vem a conversa do dia")


func _check_save() -> void:
	print("--- Jogo salvo ---")
	var save: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	_check(not GameState.has_met(&"emily"), "jogo novo: ninguém se conhece")
	GameState.load_save(save)
	_check(GameState.has_met(&"emily") and not GameState.has_met(&"davi"), "o jogo salvo lembra quem já se conhece")
	save.erase("conhecidos")
	GameState.load_save(save)
	_check(not GameState.has_met(&"emily"), "jogo salvo antigo abre sem ninguém conhecido")


func _npc(id: StringName) -> Npc:
	for npc in (_main.call("get_town_life") as TownLife).residents():
		if npc.routine_id == id:
			return npc
	return null


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", label])
	if not ok:
		_failures += 1
