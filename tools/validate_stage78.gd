extends SceneTree
## Etapa 78 (2026-12-27): historias da Emily, da Alana e da Jheny: textos,
## horarios, as 15 cenas jogadas ate' o fim e as duas respostas finais.
##   godot --headless --path . --script res://tools/validate_stage78.gd

const LINE_LIMIT := 120
const CHOICE_LIMIT := 56
const STEPS := ["say", "choice", "wait", "fade", "card", "region", "spawn", "move", "walk", "face", "music", "hide", "prop", "lumon"]
## As cenas correm mais depressa que no jogo, com os mesmos passos.
const SPEED := 6.0
const LEAVE_MARGIN := 20

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _box: Control
var _config := FriendshipConfig.shared()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	for id in _who():
		_check_data(id)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions")
	_clock = _main.call("get_day_clock") as DayClock
	_box = (_main.get("_ui") as Node).call("get_dialog_box")
	Engine.time_scale = SPEED
	for index in _who().size():
		await _check_story(_who()[index], index % 2)
	Engine.time_scale = 1.0
	await _check_more()
	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)


## De quem sao as historias (o teste 79 usa as mesmas verificacoes para os outros).
func _who() -> Array[StringName]:
	return [&"emily", &"alana", &"jheny"]


## Verificacoes proprias de cada teste, com o jogo ja' montado.
func _check_more() -> void:
	pass


func _check_data(id: StringName) -> void:
	print("--- Textos: %s ---" % id)
	var data := YouthYard.data_of(id)
	_check(data.scenes.size() == _config.scene_levels.size(), "uma cena por nível de história")
	_check(not data.close.is_empty() and not data.friend.is_empty() and not data.romance.is_empty() and not data.several.is_empty(), "falas de amizade, namoro e vários namoros")
	_check(["ask", "romance_option", "friend_option", "romance", "friend", "again_option", "again_ask", "again"].all(func(key: String) -> bool: return data.ending.has(key)), "o fim tem todas as partes")
	_check_lines("fim", [data.ending["ask"], data.ending["romance"], data.ending["friend"], data.ending["again_ask"], data.ending["again"]])
	for scene in data.scenes:
		var texts: Array = [scene["after"], [scene["hint"], scene["title"]]]
		var options: Array = [data.ending["romance_option"], data.ending["friend_option"], data.ending["again_option"]]
		var unknown: Array = []
		var choices := 0
		for step: Dictionary in scene["steps"]:
			if not step["do"] in STEPS:
				unknown.append(step["do"])
			for key: String in ["frames", "texture"]:
				if step.has(key) and not ResourceLoader.exists(step[key]):
					unknown.append(step[key])
			texts.append(step.get("lines", []))
			for option: Dictionary in step.get("options", []):
				choices += 1
				texts.append(option["lines"])
				options.append(option["text"])
		_check(unknown.is_empty() and choices >= 2, "\"%s\": escolhas e passos conhecidos %s" % [scene["title"], unknown])
		_check(options.all(func(text: String) -> bool: return text.length() <= CHOICE_LIMIT), "\"%s\": botões cabem" % scene["title"])
		_check_lines(scene["title"], texts)
		var free := range(int(scene["from"]), int(scene["to"]), 10).filter(func(minute: int) -> bool:
			return NpcSchedule.region_of(id, NpcSchedule.entry_at(id, minute)["spot"]) == scene["region"])
		_check(free.size() >= 3, "\"%s\": está lá por pelo menos meia hora" % scene["title"])


func _check_lines(owner_name: String, texts: Array) -> void:
	var long: Array[String] = []
	for group: Variant in texts:
		for line in PlayerProfile.fmt_lines(PackedStringArray(group)):
			if line.is_empty() or line.length() > LINE_LIMIT or line.contains("{"):
				long.append(line)
	_check(long.is_empty(), "%s: falas cabem na caixa %s" % [owner_name, long])


## Vive as cinco cenas e responde a pergunta final com a opcao `answer`.
func _check_story(id: StringName, answer: int) -> void:
	print("--- Cenas: %s ---" % id)
	GameState.meet(id)
	var day := 10
	for index in _config.scene_levels.size():
		Friendship.add_points(id, 5000)
		var scene := Friendship.next_scene(id)
		var npc := await _meet(id, scene, day)
		var title := String(scene["title"])
		_check(npc != null and npc.is_present() and not npc.is_walking(), "\"%s\": chega ao lugar a tempo" % title)
		_player().global_position = npc.global_position + Vector2(-22, 6)
		npc.talk()
		_check(_main.call("is_cutscene_running"), "\"%s\": a conversa começa a cena" % title)
		var doubled := await _play_through(id, index)
		await _until(func() -> bool: return Friendship.scenes_lived(id) == index + 1)
		_check(Friendship.scenes_lived(id) == index + 1 and doubled.is_empty(), "\"%s\": vivida, sem ninguém em dobro %s" % [title, doubled])
		if index < _config.scene_levels.size() - 1:
			await _until(func() -> bool: return _player().is_control_enabled())
			_check(_player().is_control_enabled() and _all_visible(), "\"%s\": o controle volta e todos aparecem" % title)
			_check(Friendship.take_after(id, day + 1) == scene["after"], "\"%s\": comenta no outro dia" % title)
		day += 3
	await _until(func() -> bool: return _box.is_open())
	var here := _find(id)
	_check(here != null and here.is_present() and here.modulate == Color.WHITE and here.global_position.distance_to(_player().global_position) < 60.0,
		"na pergunta final a pessoa está ao lado do jogador")
	for i in 40:
		if _box.is_choosing():
			break
		_box.advance()
	_check(_box.get_choices().size() == 2, "a pergunta final tem as duas respostas")
	_box.choose(answer)
	for i in 40:
		if not _box.is_open():
			break
		_box.advance()
	await _wait(4)
	var wanted := Friendship.BOND_ROMANCE if answer == 0 else Friendship.BOND_FRIEND
	_check(Friendship.bond(id) == wanted and _player().is_control_enabled(), "a resposta fica guardada e o controle volta")


## Passa as falas, uma opcao diferente por cena. Devolve quem apareceu em dobro.
func _play_through(_id: StringName, pick: int) -> Array[String]:
	var doubled: Array[String] = []
	var limit := Time.get_ticks_msec() + 25000
	while _main.call("is_cutscene_running") and Time.get_ticks_msec() < limit:
		if _box.is_choosing():
			_box.choose(pick % _box.get_choices().size())
		elif _box.is_open():
			var actors: Dictionary = (_main.get("_cutscene") as CutscenePlayer).get("_actors")
			for npc in _town_life().call("residents"):
				if actors.has(npc.routine_id) and npc.is_visible_in_tree() and npc.modulate.a > 0.0 and not doubled.has(String(npc.routine_id)):
					doubled.append(String(npc.routine_id))
			_box.advance()
		await process_frame
	return doubled


## Entra no lugar da cena e espera a pessoa chegar ao ponto dela.
func _meet(id: StringName, scene: Dictionary, day: int) -> Npc:
	var minute := int(scene["from"]) + LEAVE_MARGIN
	_clock.set_time(day, minute)
	_regions.change_region(scene["region"], &"from_town" if scene["region"] != &"town" else &"from_farm")
	await _wait(4)
	_clock.set_time(day, minute)
	_town_life().call("snap")
	await _wait(2)
	var npc := _find(id)
	await _until(func() -> bool: return npc == null or not npc.is_walking())
	return npc


func _find(id: StringName) -> Npc:
	return _regions.get_current_instance().find_child("Npc_%s" % String(id).capitalize(), true, false) as Npc


func _all_visible() -> bool:
	return _town_life().call("residents").all(func(npc: Npc) -> bool: return npc.modulate == Color.WHITE)


func _town_life() -> Object:
	return _main.get("_town_life")


func _player() -> Player:
	return get_first_node_in_group(&"player") as Player


func _until(ready: Callable) -> void:
	var limit := Time.get_ticks_msec() + 12000
	while not ready.call() and Time.get_ticks_msec() < limit:
		await process_frame


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check(ok: bool, text: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", text])
	if not ok:
		_failures += 1
