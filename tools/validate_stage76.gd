extends SceneTree
## Etapa 76 (2026-12-27): amizade com os jovens da vila: pontos, presentes,
## escolhas na conversa, cenas da Sandy, fim da historia, painel e jogo salvo.
##   godot --headless --path . --script res://tools/validate_stage76.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const LINE_LIMIT := 120
const CHOICE_LIMIT := 56
const SANDY: StringName = &"sandy"
const STEPS := ["say", "choice", "wait", "fade", "card", "region", "spawn", "move", "walk", "face", "music"]

var _failures := 0
var _main: Node
var _ui: Node
var _regions: RegionManager
var _clock: DayClock
var _inventory: Inventory
var _box: Control
var _config := FriendshipConfig.shared()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_points()
	_check_gifts()
	_check_story_gate()
	_check_data()
	_check_save()
	GameState.reset_progress()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_ui = _main.get("_ui")
	_regions = _main.get_node("Regions")
	_clock = _main.call("get_day_clock") as DayClock
	_inventory = _main.get("_inventory")
	_box = _ui.call("get_dialog_box")
	await _check_choice_box()
	await _check_talk_and_gift()
	await _check_scenes()
	await _check_ending()
	await _check_panel()
	await _check_shop()
	print("PASSARAM TODAS" if _failures == 0 else "FALHARAM %d" % _failures)
	quit(0 if _failures == 0 else 1)


func _check_points() -> void:
	print("--- Pontos ---")
	_check(Friendship.ids().size() == 8 and not Friendship.has(&"valentim"), "são 8 amizades; o Valentim fica de fora")
	_check(Friendship.level(SANDY) == 0 and Friendship.points(SANDY) == 0, "começa do zero")
	_check(Friendship.talk(SANDY, 1) == _config.talk and Friendship.talk(SANDY, 1) == 0, "conversar vale uma vez por dia")
	_check(Friendship.talk(SANDY, 2) == _config.talk, "e de novo no dia seguinte")
	Friendship.add_points(SANDY, -999)
	_check(Friendship.points(SANDY) == 0, "nunca fica negativa")


func _check_gifts() -> void:
	print("--- Presentes ---")
	_check(Friendship.taste(SANDY, ItemData.VINYL) == Friendship.LOVED and Friendship.taste(SANDY, ItemData.WINE) == Friendship.HATED
		and Friendship.taste(SANDY, ItemData.CANDY) == Friendship.LIKED and Friendship.taste(SANDY, ItemData.WOOD) == Friendship.COMMON, "a Sandy tem gostos")
	_check(Friendship.taste(&"davi", &"strawberry_gold") == Friendship.LOVED, "a colheita de ouro vale como a comum")
	for item: StringName in [ItemData.AXE, ItemData.CARROT_SEEDS, ItemData.FARM_TOTEM, &"bed_blue_diamond", &"nada"]:
		_check(not Friendship.is_giftable(item), "%s não é presente" % item)
	_check(ItemData.GIFTS.all(Friendship.is_giftable) and Friendship.is_giftable(ItemData.CARROT), "presentes da loja e colheitas são")
	var loved := Friendship.give(SANDY, ItemData.VINYL, 3)
	_check(loved["points"] == _config.loved and Friendship.gift_block(SANDY, 3) == &"", "o primeiro presente da semana")
	Friendship.give(SANDY, ItemData.WINE, 4)
	_check(Friendship.points(SANDY) == _config.loved + _config.hated, "o que ela detesta tira pontos")
	_check(Friendship.gift_block(SANDY, 7) == Friendship.BLOCK_WEEK and Friendship.gift_block(SANDY, 8) == &"", "2 por semana, e a semana vira no dia 8")
	_check(Friendship.known_tastes(SANDY) == {"vinyl": "loved", "wine": "hated"}, "os gostos descobertos ficam guardados")


func _check_story_gate() -> void:
	print("--- A história segura a amizade ---")
	Friendship.add_points(SANDY, 5000)
	_check(Friendship.level(SANDY) == 2 and Friendship.is_waiting(SANDY), "para no nível 2 até viver a cena")
	_check(Friendship.gift_block(SANDY, 20) == Friendship.BLOCK_STORY and Friendship.talk(SANDY, 20) == 0, "presente e conversa não pulam a história")
	var scene := Friendship.next_scene(SANDY)
	_check(Friendship.scene_here(SANDY, scene["region"], scene["from"]) == scene, "a cena acontece no lugar e na hora dela")
	_check(Friendship.scene_here(SANDY, &"farm", scene["from"]).is_empty() and Friendship.scene_here(SANDY, scene["region"], scene["to"]).is_empty(),
		"e não em outro lugar ou hora")
	Friendship.live_scene(SANDY, 20)
	_check(not Friendship.is_waiting(SANDY) and Friendship.cap(SANDY) == 400, "depois dela o caminho abre até o nível 4")
	Friendship.add_points(SANDY, -999)
	_check(Friendship.level(SANDY) == 2, "uma cena vivida não se perde")
	_check(Friendship.take_after(SANDY, 20).is_empty() and Friendship.take_after(SANDY, 21) == scene["after"]
		and Friendship.take_after(SANDY, 22).is_empty(), "no primeiro encontro depois ela comenta, uma vez")
	var stories := _without_story(&"davi")
	Friendship.add_points(&"davi", 5000)
	_check(Friendship.is_waiting(&"davi") and Friendship.next_scene(&"davi").is_empty(), "sem cena escrita, a amizade só espera")
	YouthYard.data_of(&"davi").scenes = stories


func _check_data() -> void:
	print("--- Textos ---")
	for id in Friendship.ids():
		var data := YouthYard.data_of(id)
		var wrong: Array = (data.loves + data.likes + data.hates).filter(func(item: StringName) -> bool: return not Friendship.is_giftable(item))
		_check(wrong.is_empty() and data.loves.size() >= 3 and not data.hates.is_empty(), "%s: gostos existem %s" % [id, wrong])
		_check([&"loved", &"liked", &"common", &"hated"].all(func(taste: StringName) -> bool: return not data.gift_lines.get(String(taste), []).is_empty()),
			"%s: responde a qualquer presente" % id)
		var texts: Array = data.gift_lines.values() + data.close + data.friend + data.romance + data.several
		_check_lines(id, texts)
	var sandy := YouthYard.data_of(SANDY)
	_check(sandy.scenes.size() == _config.scene_levels.size(), "a Sandy tem uma cena por nível de história")
	for scene in sandy.scenes:
		var texts: Array = [scene["after"], [scene["hint"], scene["title"]]]
		var options: Array = []
		var unknown: Array = []
		for step: Dictionary in scene["steps"]:
			if not step["do"] in STEPS:
				unknown.append(step["do"])
			texts.append(step.get("lines", []))
			for option: Dictionary in step.get("options", []):
				texts.append(option["lines"])
				options.append(option["text"])
		_check(unknown.is_empty() and not options.is_empty(), "\"%s\" tem escolhas e passos conhecidos %s" % [scene["title"], unknown])
		_check(options.all(func(text: String) -> bool: return text.length() <= CHOICE_LIMIT), "\"%s\": botões cabem" % scene["title"])
		_check_lines(scene["title"], texts)
		_check(_sandy_is_at(scene), "\"%s\": ela está lá nesse horário" % scene["title"])


func _sandy_is_at(scene: Dictionary) -> bool:
	return range(int(scene["from"]), int(scene["to"]), 10).any(func(minute: int) -> bool:
		return NpcSchedule.region_of(SANDY, NpcSchedule.entry_at(SANDY, minute)["spot"]) == scene["region"])


func _check_lines(owner_name: String, texts: Array) -> void:
	var long: Array[String] = []
	for group: Variant in texts:
		for line in PlayerProfile.fmt_lines(PackedStringArray(group)):
			if line.is_empty() or line.length() > LINE_LIMIT or line.contains("{"):
				long.append(line)
	_check(long.is_empty(), "%s: falas cabem na caixa %s" % [owner_name, long])


func _check_save() -> void:
	print("--- Jogo salvo ---")
	Friendship.set_bond(SANDY, Friendship.BOND_ROMANCE)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	var points := Friendship.points(SANDY)
	GameState.reset_progress()
	_check(Friendship.points(SANDY) == 0 and Friendship.bond(SANDY) == &"", "jogo novo começa do zero")
	GameState.load_save(saved)
	_check(Friendship.points(SANDY) == points and Friendship.scenes_lived(SANDY) == 1 and Friendship.bond(SANDY) == Friendship.BOND_ROMANCE
		and Friendship.known_tastes(SANDY).size() == 2, "pontos, cenas, laço e gostos voltam")
	saved.erase("amizades")
	GameState.load_save(saved)
	_check(Friendship.points(SANDY) == 0, "um jogo salvo antigo abre sem amizades")


func _check_choice_box() -> void:
	print("--- Escolhas na caixa ---")
	_ui.call("open_dialog", "Sandy", PackedStringArray(["Um.", "Dois."]), PackedStringArray(["A", "B", "C"]), true)
	_box.advance()
	_check(not _box.is_choosing(), "os botões esperam a última fala")
	_box.advance()
	_box.advance()
	_check(_box.is_choosing() and _box.find_child("Choice_2", true, false) != null, "na última fala aparecem os botões")
	_box.advance()
	_box.cancel()
	_check(_box.is_choosing(), "nem E nem Esc pulam uma pergunta obrigatória")
	await _seconds(0.4)
	await _press(&"move_down")
	await _press(&"interact")
	_check(not _box.is_open() and _box.get_choice() == 1, "S desce e E confirma")
	_ui.call("open_dialog", "Sandy", PackedStringArray(["Um."]), PackedStringArray(["A", "B"]))
	_box.advance()
	_box.cancel()
	_check(not _box.is_open() and _box.get_choice() == -1, "Esc fecha uma pergunta comum sem escolher")
	_ui.call("open_dialog", "Sandy", PackedStringArray(["Um."]))
	_check(_box.get_choices().is_empty(), "a conversa seguinte não herda botões")
	_box.close()
	await _wait(2)


func _check_talk_and_gift() -> void:
	print("--- Conversa e presente no jogo ---")
	var npc := await _meet(&"tavern", 5, 600)
	_talk(npc)
	_check(_box.get_current_line() == PlayerProfile.fmt(YouthYard.data_of(SANDY).intro[0]), "primeiro ela se apresenta, mesmo com presente na mão")
	_finish_box()
	await _wait(2)
	_check(Friendship.points(SANDY) == _config.talk and not npc.is_talking() and _player().is_control_enabled(), "a conversa valeu e o controle voltou")
	_inventory.add_item(ItemData.COFFEE, 3)
	_hold(ItemData.COFFEE)
	_talk(npc)
	_box.advance()
	_check(_box.is_choosing() and _box.get_choices().size() == 2, "segurando café, o jogo pergunta antes de dar")
	_box.choose(1)
	_check(_box.is_open() and _inventory.get_count(ItemData.COFFEE) == 3, "\"só conversar\" não gasta o item")
	_finish_box()
	await _wait(2)
	for given in _config.gifts_per_week:
		_talk(npc)
		_box.advance()
		_box.choose(0)
		_finish_box()
		await _wait(2)
	_check(_inventory.get_count(ItemData.COFFEE) == 1 and Friendship.points(SANDY) == _config.talk + _config.loved * 2, "dois cafés dados, dois amados")
	_talk(npc)
	_box.advance()
	_check(not _box.get_choices().has(FriendTalk.JUST_TALK), "o terceiro da semana nem é oferecido")
	_finish_box()
	await _wait(2)
	_check(_player().is_control_enabled(), "o controle volta sempre")


func _check_scenes() -> void:
	print("--- Cenas ---")
	var day := 10
	for index in _config.scene_levels.size():
		Friendship.add_points(SANDY, 5000)
		var scene := Friendship.next_scene(SANDY)
		var minute := int(scene["from"]) + 80 if index == 4 else int(scene["from"]) + 30
		var npc := await _meet(scene["region"], day, minute)
		_check(npc != null and npc.is_present(), "\"%s\": ela está no lugar" % scene["title"])
		_talk(npc)
		_check(_main.call("is_cutscene_running"), "\"%s\": falar com ela começa a cena" % scene["title"])
		if index == 3:
			await _play_through(index)
			_check(_regions.get_current_region_id() == &"town", "a cena do dia um termina do lado de fora")
		elif index == 4:
			(_main.get("_cutscene") as CutscenePlayer).skip()
		else:
			await _play_through(index)
		await _until(func() -> bool: return not _main.call("is_cutscene_running") and Friendship.scenes_lived(SANDY) == index + 1)
		_check(Friendship.scenes_lived(SANDY) == index + 1, "\"%s\" foi vivida" % scene["title"])
		if index < 4:
			await _until(func() -> bool: return _player().is_control_enabled())
			_check(_player().is_control_enabled() and npc.modulate == Color.WHITE, "o controle volta e ela aparece de novo")
		day += 3


## Passa as falas e escolhe sempre uma opcao diferente.
func _play_through(pick: int) -> void:
	var until := Time.get_ticks_msec() + 40000
	while _main.call("is_cutscene_running") and Time.get_ticks_msec() < until:
		if _box.is_choosing():
			_box.choose(pick % _box.get_choices().size())
		elif _box.is_open():
			_box.advance()
		await process_frame


func _check_ending() -> void:
	print("--- Fim da história ---")
	await _until(func() -> bool: return _box.is_open())
	_check(Friendship.must_choose(SANDY) and _box.get_choices().size() == 2, "mesmo pulando a cena, a pergunta final aparece")
	_reach_choice()
	_box.cancel()
	_check(_box.is_choosing(), "Esc não pula essa pergunta")
	_box.choose(1)
	_finish_box()
	await _wait(3)
	_check(Friendship.bond(SANDY) == Friendship.BOND_FRIEND and _player().is_control_enabled(), "escolher amizade guarda a amizade")
	var npc := await _meet(&"tavern", 40, 600)
	_check(YouthYard.talk(npc, 40) == YouthYard.data_of(SANDY).scenes[4]["after"], "no outro dia ela comenta a música")
	_talk(npc)
	_reach_choice()
	_check(_box.get_choices().has(YouthYard.data_of(SANDY).ending["again_option"]), "quem é amigo pode voltar a falar sobre os dois")
	_box.choose(1)
	_reach_choice()
	_box.choose(0)
	_finish_box()
	await _wait(2)
	_check(Friendship.bond(SANDY) == Friendship.BOND_ROMANCE and Friendship.partners() == [SANDY], "e a amizade vira namoro")
	_check(Friendship.gift_block(SANDY, 60) == Friendship.BLOCK_FULL and Friendship.level(SANDY) == _config.max_level, "no nível máximo")
	var alone := Friendship.extra_talks(SANDY).size()
	Friendship.set_bond(&"emily", Friendship.BOND_ROMANCE)
	_check(Friendship.extra_talks(SANDY).size() == alone + YouthYard.data_of(SANDY).several.size(), "com dois namoros, ela sabe e fala disso")
	Friendship.set_bond(&"emily", &"")


func _check_panel() -> void:
	print("--- Painel ---")
	await _press(&"toggle_friends")
	var panel := _ui.call("get_friends_panel") as Control
	_check(panel.is_open() and _ui.call("is_panel_open"), "K abre as amizades")
	panel.select(SANDY)
	_check((panel.find_child("LevelLabel", true, false) as Label) != null and panel.next_step(SANDY).contains("Visita a fazenda"), "a Sandy viveu tudo e, no namoro, o painel fala da visita")
	_check(panel.find_child("Item_coffee", true, false) != null, "o café aparece nos gostos dela")
	panel.select(&"emily")
	_check((panel.find_child("Detail", true, false).get_node("NameLabel") as Label).text == panel.UNKNOWN, "quem não se conhece aparece como ???")
	var stories := _without_story(&"davi")
	GameState.meet(&"davi")
	Friendship.add_points(&"davi", 5000)
	_check(panel.next_step(&"davi") == panel.STORY_SOON, "história não escrita: em breve")
	YouthYard.data_of(&"davi").scenes = stories
	await _press(&"toggle_friends")
	_check(not panel.is_open(), "K fecha")


func _check_shop() -> void:
	print("--- Loja ---")
	_regions.change_region(&"shop", &"from_town")
	await _wait(4)
	var lauro := _regions.get_current_instance().find_child("Npc_Lauro", true, false) as Npc
	_check(ItemData.GIFTS.all(func(id: StringName) -> bool: return lauro.stock.has(id) and ItemData.buy_price(id) > 0), "o Lauro vende os 13 presentes")
	_ui.call("open_shop_panel", "Venda do Lauro", lauro.stock)
	await _wait(2)
	var frame := (_ui.call("get_shop_panel") as Control).get_node("Frame") as Control
	_check(frame.size.y <= 340.0 and frame.find_child("RowsScroll", true, false) != null, "a lista comprida rola e cabe na tela")
	_ui.call("close_panels")


# ------------------------------------------------------------------- ajuda

func _meet(region: StringName, day: int, minute: int) -> Npc:
	_clock.set_time(day, minute)
	_regions.change_region(region, &"from_town" if region != &"town" else &"from_farm")
	await _wait(4)
	_clock.set_time(day, minute)
	_main.get("_town_life").call("snap")
	await _wait(2)
	return _regions.get_current_instance().find_child("Npc_Sandy", true, false) as Npc


func _talk(npc: Npc) -> void:
	npc.talk()


func _hold(item: StringName) -> void:
	var bar := _main.call("get_hotbar") as Hotbar
	for index in Hotbar.SLOTS:
		bar.call("select", index)
		if bar.get_selected_item() == item:
			return
	_check(false, "%s na barra" % item)


func _reach_choice() -> void:
	for i in 40:
		if _box.is_choosing() or not _box.is_open():
			return
		_box.advance()


func _finish_box() -> void:
	for i in 60:
		if not _box.is_open():
			return
		if _box.is_choosing():
			_box.choose(0)
		else:
			_box.advance()


func _player() -> Player:
	return get_first_node_in_group(&"player") as Player


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := (InputMap.action_get_events(action)[0] as InputEventKey).duplicate() as InputEventKey
		event.pressed = pressed
		Input.parse_input_event(event)
		await _wait(2)


func _until(ready: Callable) -> void:
	var limit := Time.get_ticks_msec() + 15000
	while not ready.call() and Time.get_ticks_msec() < limit:
		await process_frame


func _seconds(time: float) -> void:
	await create_timer(time).timeout


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check(ok: bool, text: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FALHA", text])
	if not ok:
		_failures += 1


## Tira as cenas de `id` por um momento, como se ainda faltasse escrever; devolve-as.
func _without_story(id: StringName) -> Array[Dictionary]:
	var scenes := YouthYard.data_of(id).scenes
	YouthYard.data_of(id).scenes = []
	return scenes
