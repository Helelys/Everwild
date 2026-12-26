extends SceneTree
## Validacao da comida (2026-12-23): dados dos pratos, comer cru, misturar e
## descobrir receitas, fogao simples e cozinha do Casarao, dar comida aos
## Lumons, prato favorito, bonus ate' dormir (tambem na batalha) e jogo salvo.
## Uso: godot --headless --path . --script res://tools/validate_stage41.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const STATS: Array[StringName] = [&"hp", &"attack", &"sp_attack", &"speed", &"sp_defense", &"defense"]

var _failures := 0
var _main: Node
var _regions: RegionManager
var _player: CharacterBody2D
var _inventory: Inventory
var _config: CookingConfig
var _ui: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	_config = CookingConfig.shared()
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_check_data()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_player = get_first_node_in_group(&"player") as CharacterBody2D
	(_main.get("_clock") as DayClock).paused = true
	_inventory = _main.get("_inventory")
	_ui = _main.get("_ui")
	_check_mixing()
	_check_feeding()
	await _check_eat_panel()
	await _check_stoves()
	await _check_battle()
	await _check_sleep()
	_check_save()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Pratos ---")
	var bad: Array[String] = []
	var mixes := {}
	for id: StringName in _config.dish_ids():
		if ItemData.icon(id) == null or not ItemData.has_item(id) or not ItemData.is_usable(id) or _config.energy_of(id) <= 0:
			bad.append(id)
	for id: StringName in _config.recipe_ids():
		var mix: Array = (_config.dish(id)["mix"] as Array).duplicate()
		var cost := 0
		for item: StringName in mix:
			cost += ItemData.sell_price(item)
			if not ItemData.has_item(item):
				bad.append("%s usa %s" % [id, item])
		if mix.size() < 2 or mix.size() > _config.pan_size or ItemData.sell_price(id) <= cost:
			bad.append("%s: tamanho ou preço" % id)
		mix.sort()
		if mixes.has(str(mix)):
			bad.append("%s repete a mistura" % id)
		mixes[str(mix)] = true
	_check(bad.is_empty() and _config.recipe_ids().size() == 20,
		"16 receitas diferentes, com ícone, e cada prato vale mais que os ingredientes %s" % [bad])
	_check(STATS.all(func(stat: StringName) -> bool: return _config.recipe_ids().any(
		func(id: StringName) -> bool: return _config.stat_of(id) == stat)), "há um prato para cada um dos 6 atributos")
	_check(ItemData.CropData.ids().all(func(id: StringName) -> bool: return _config.is_food(id) and _config.is_ingredient(id)),
		"toda colheita se come crua e entra em alguma receita")
	_check(MonsterCatalog.get_all().all(func(m: MonsterData) -> bool: return _config.recipe_ids().has(_config.favorite_of(m.id))),
		"todo Lumon tem um prato favorito que existe")


func _check_mixing() -> void:
	print("--- Panela ---")
	_inventory.clear()
	_inventory.add_item(&"tomato", 5)
	_inventory.add_item(&"haxe_egg", 5)
	_inventory.add_item(&"terrabell_milk", 5)
	_inventory.add_item(&"carrot", 5)
	var made := Cooking.cook(_inventory, [&"tomato", &"haxe_egg"], false)
	_check(made["performed"] and made["discovered"] and _inventory.get_count(&"omelet") == 1 and _inventory.get_count(&"tomato") == 4,
		"tomate + ovo, em qualquer ordem: descobre o omelete")
	made = Cooking.cook(_inventory, [&"haxe_egg", &"tomato"], false)
	_check(made["performed"] and not made["discovered"], "da segunda vez a receita já é conhecida")
	made = Cooking.cook(_inventory, [&"carrot", &"haxe_egg", &"terrabell_milk"], false)
	_check(not made["performed"] and _inventory.get_count(&"carrot") == 5 and not GameState.knows_recipe(&"carrot_cake"),
		"prato forte no fogão simples: avisa e não gasta nada")
	made = Cooking.cook(_inventory, [&"carrot", &"haxe_egg", &"terrabell_milk"], true)
	_check(made["performed"] and _inventory.get_count(&"carrot_cake") == 1, "na cozinha do Casarão sai o bolo")
	made = Cooking.cook(_inventory, [&"carrot", &"tomato"], true)
	_check(made["performed"] and made["dish"] == &"mush" and _inventory.get_count(&"carrot") == 3, "mistura errada vira gororoba")
	_check(not _config.is_close([&"carrot", &"tomato"]) and _config.is_close([&"carrot", &"haxe_egg"]) and not _config.is_close([&"tomato", &"grape"]),
		"'foi quase' só com 2 dos 3 ingredientes certos")
	made = Cooking.cook(_inventory, [&"corn", &"corn"], true)
	_check(not made["performed"], "sem o ingrediente não cozinha")
	_inventory.clear()
	_inventory.add_item(&"corn", 1)
	_check(not Cooking.cook(_inventory, [&"corn", &"corn"], true)["performed"] and _inventory.get_count(&"corn") == 1,
		"receita com ingrediente repetido pede os dois")
	_inventory.clear()
	_inventory.add_item(&"corn", 3)
	_inventory.add_item(&"wood", 99 * (_inventory.capacity - 1))
	_check(not Cooking.cook(_inventory, [&"corn", &"corn"], true)["performed"] and _inventory.get_count(&"corn") == 3,
		"mochila cheia: devolve os ingredientes")


func _check_feeding() -> void:
	print("--- Dar aos Lumons ---")
	_inventory.clear()
	var member := LumonInstance.create(MonsterCatalog.RAVOK_ID, 5)
	GameState.add_lumon(member)
	for id: StringName in [&"carrot", &"omelet", &"carrot_cake", &"corn_chowder", &"eggplant_lasagna"]:
		_inventory.add_item(id, 3)
	_check(not Cooking.feed(_inventory, member, &"carrot")["performed"] and _inventory.get_count(&"carrot") == 3,
		"de vida cheia não gasta a cenoura")
	member.set_hp(1)
	var fed := Cooking.feed(_inventory, member, &"carrot")
	_check(fed["performed"] and member.get_hp() == 1 + _config.heal_of(&"carrot"), "cenoura crua cura %d" % _config.heal_of(&"carrot"))
	member.set_level(20)
	member.set_hp(1)
	_check(not GameState.knows_favorite(member.species_id), "o favorito começa desconhecido")
	fed = Cooking.feed(_inventory, member, &"omelet")
	_check(fed["favorite"] and member.get_hp() == 1 + roundi(_config.heal_of(&"omelet") * _config.favorite_multiplier)
		and GameState.knows_favorite(member.species_id), "o prato favorito rende 50% a mais e fica conhecido")
	member.set_level(5)
	fed = Cooking.feed(_inventory, member, &"carrot_cake")
	_check(int(fed["xp"]) == _config.xp_of(&"carrot_cake"), "bolo dá %d de XP" % _config.xp_of(&"carrot_cake"))
	member.set_level(LumonProgression.max_level())
	_check(not Cooking.feed(_inventory, member, &"carrot_cake")["performed"], "no nível máximo e de vida cheia, o bolo não é gasto")
	member.set_hp(member.get_max_hp())
	var base := member.get_max_hp()
	Cooking.feed(_inventory, member, &"corn_chowder")
	_check(member.get_max_hp() == base + roundi(base * 0.1) and member.is_hp_full(), "creme de milho: HP %d -> %d" % [base, member.get_max_hp()])
	Cooking.feed(_inventory, member, &"eggplant_lasagna")
	_check(member.meal_stat == &"attack" and member.get_max_hp() == base and member.get_hp() == base,
		"um prato novo troca o bônus, e a vida volta ao normal")


func _check_eat_panel() -> void:
	print("--- Quem come? ---")
	_inventory.clear()
	_inventory.add_item(&"carrot", 2)
	var energy: PlayerEnergy = _main.get("_energy")
	energy.set_energy(50)
	_main.call("_on_item_use_requested", &"carrot")
	var panel: Control = _ui.call("get_feed_panel")
	_check(panel.call("is_open") and _ui.call("is_panel_open"), "usar uma colheita abre 'quem come?'")
	_check(panel.call("get_row", -1) != null and panel.call("get_row", 1) != null, "uma linha para você e uma para cada Lumon")
	(panel.call("get_row", -1) as OfferRow).button.pressed.emit()
	await _wait(2)
	_check(energy.get_energy() == 60 and _inventory.get_count(&"carrot") == 1, "comer a cenoura devolve 10 de energia")
	GameState.get_team_member(1).set_hp(1)
	panel.call("open", &"carrot")
	(panel.call("get_row", 1) as OfferRow).button.pressed.emit()
	await _wait(2)
	_check(_inventory.get_count(&"carrot") == 0 and (panel.call("get_row", -1) as OfferRow).button.disabled,
		"dar a última ao Lumon desliga os botões")
	await _press(&"ui_cancel")
	_check(not panel.call("is_open"), "Esc fecha")


func _check_stoves() -> void:
	print("--- Fogoes ---")
	_regions.change_region(RegionCatalog.CABIN_ID, &"from_farm")
	await _wait(4)
	var panel: Control = _ui.call("get_cook_panel")
	var cabin := _regions.get_current_instance() as CabinInterior
	var storage := (cabin.get_node("Entities/Chest") as Chest).storage
	var stock := int(_main.get("test_chest_food"))
	var foods := ItemData.item_ids().filter(func(id: StringName) -> bool: return _config.is_ingredient(id))
	_check(stock == 0 or (foods.size() == 19 and foods.all(func(id: StringName) -> bool: return storage.get_count(id) == stock)
		and storage.get_count(ItemData.AXE) == 1), "teste: o baú da casa traz %d de cada um dos %d ingredientes, e as ferramentas" % [stock, foods.size()])
	await _stand(cabin.get_node("Entities/Stove") as Node2D)
	await _press(&"interact")
	_check(panel.call("is_open") and not panel.call("is_kitchen"), "E no fogão da sala abre os pratos simples")
	await _press(&"interact")
	_check(not panel.call("is_open"), "E de novo fecha")
	# A reforma fica pronta com o jogador dentro de casa.
	GameState.set_house_level(2)
	cabin.refresh_house()
	await _wait(4)
	await _stand(cabin.get_node("Entities/Wing_Kitchen_Stove") as Node2D)
	await _press(&"interact")
	_check(panel.call("is_open") and panel.call("is_kitchen"), "o fogão do Casarão abre todos os pratos, mesmo logo após a reforma")
	_inventory.clear()
	_inventory.add_item(&"kale", 1)
	_inventory.add_item(&"tomato", 2)
	_inventory.add_item(&"wood", 3)
	panel.call("open", true)
	_check(panel.call("get_ingredients") == ([&"tomato", &"kale"] as Array[StringName]), "só aparecem os ingredientes")
	_check(panel.call("add_to_pan", &"kale") and not panel.call("add_to_pan", &"kale"), "não dá para pôr mais do que se tem")
	panel.call("add_to_pan", &"tomato")
	_check(((panel.call("get_recipe_row", &"green_salad") as Control).get_node("Title") as Label).text == "???", "receita desconhecida: ???")
	panel.call("cook")
	_check(((panel.call("get_recipe_row", &"green_salad") as Control).get_node("Title") as Label).text == "Salada verde",
		"depois de acertar, a receita fica no caderno")
	_check(not panel.call("fill_recipe", &"green_salad"), "sem couve, a receita não monta a panela")
	_inventory.add_item(&"kale", 1)
	_check(panel.call("fill_recipe", &"green_salad") and (panel.call("get_mix") as Array).size() == 2, "clicar na receita monta a panela")
	_ui.call("close_panels")


func _check_battle() -> void:
	print("--- Batalha ---")
	var lead := GameState.get_lead()
	var changed: Array[StringName] = []
	for stat: StringName in STATS:
		lead.set_meal(stat, 0.1)
		var copy := BattleMonster.from_monster_data(lead.get_monster(), lead.level)
		var field: StringName = &"max_hp" if stat == &"hp" else stat
		var before: int = copy.get(field)
		copy.apply_meal(lead)
		if int(copy.get(field)) == before + roundi(before * 0.1):
			changed.append(stat)
	_check(changed == STATS, "os 6 bônus valem na batalha")
	lead.set_meal(&"attack", 0.1)
	var battle: Node = (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	battle.set("opponent_id", MonsterCatalog.NERITH_ID)
	root.add_child(battle)
	await _wait(2)
	battle.call("start_from_game_state")
	var plain := BattleMonster.from_monster_data(lead.get_monster(), lead.level)
	var fighter: BattleMonster = (battle.call("get_manager") as BattleManager).get_player()
	_check(fighter != null and fighter.attack > plain.attack and fighter.defense == plain.defense, "o Lumon entra na luta com o bônus")
	battle.queue_free()
	await _wait(2)


func _check_sleep() -> void:
	print("--- Dormir ---")
	var lead := GameState.get_lead()
	lead.set_meal(&"hp", 0.1)
	lead.set_hp(lead.get_max_hp())
	await _main.call("_end_day", false)
	_check(lead.meal_stat == &"" and lead.get_hp() == lead.get_max_hp(), "o bônus acaba ao dormir e a vida cabe no máximo")


func _check_save() -> void:
	print("--- Jogo salvo ---")
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	var recipes := GameState.recipe_count()
	GameState.reset_progress()
	_check(GameState.recipe_count() == 0, "jogo novo começa sem receitas")
	GameState.load_save(data)
	_check(recipes == 3 and GameState.recipe_count() == recipes and GameState.knows_recipe(&"omelet")
		and GameState.knows_favorite(MonsterCatalog.RAVOK_ID), "receitas e favoritos voltam do jogo salvo")
	data.erase("receitas")
	data.erase("favoritos")
	GameState.load_save(data)
	_check(GameState.recipe_count() == 0, "jogo salvo antigo abre normalmente")


func _stand(spot: Node2D) -> void:
	_player.global_position = spot.global_position + Vector2(0, 14)
	await _wait(3)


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
