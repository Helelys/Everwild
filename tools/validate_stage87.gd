extends SceneTree
## Etapa 87 (2026-12-28): Lumons na fazenda (totens novos, Lumon andando,
## companheiro, ajudantes e expedicoes) e colheitas que pagam mais.
##   godot --headless --path . --script res://tools/validate_stage87.gd [-- foto]

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const CENTER := Vector2i(22, 31)

var _failures := 0
var _main: Node
var _regions: RegionManager
var _farm: Node2D
var _field: Node2D
var _player: Node2D
var _bag: Inventory
var _souls: SoulInventory


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_prices()
	_check_art()
	_check_ores()
	await _open_farm()
	await _check_totems()
	await _check_board()
	_check_jobs()
	await _check_companion()
	_check_save()
	await _check_night()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


## 24 lotes de qualquer cultura pagam de 7 a 14 mil por estacao.
func _check_prices() -> void:
	var poor: Array[String] = []
	for crop: StringName in CropData.ids():
		if ItemData.sell_price(CropData.harvest_item(crop)) < ItemData.buy_price(CropData.seed_item(crop)) * 1.4:
			poor.append(String(crop))
	_check(poor.is_empty(), "toda colheita paga bem mais que a semente %s" % [poor])
	var dishes: Array[String] = []
	for dish in CookingConfig.shared().dishes:
		var cost := 0
		for item: StringName in dish.get("mix", []):
			cost += ItemData.sell_price(item)
		if cost > 0 and int(dish["sell"]) <= cost:
			dishes.append(String(dish["id"]))
	_check(dishes.is_empty(), "todo prato vale mais que os ingredientes %s" % [dishes])


func _check_art() -> void:
	var missing: Array[String] = []
	var count := 0
	for id: StringName in MonsterCatalog.monster_ids():
		var data := MonsterCatalog.get_monster(id)
		for look in data.variant_count():
			count += 1
			var frames := MapLumon.frames_of(id, look)
			if frames == null or not frames.has_animation(&"work") or not frames.has_animation(&"sleep"):
				missing.append("%s_%d" % [id, look])
	var steps := MapLumon.frames_of(MonsterCatalog.VARKHAN_ID)
	_check(steps.has_animation(&"side") and steps.get_frame_count(&"side") == 8 and steps.has_animation(&"idle")
		and steps.get_animation_loop_mode(&"sleep") == SpriteFrames.LOOP_NONE, "o Varkhan tem passos de lado, frente e costas")
	var dark := MapLumon.frames_of(&"rokthar_dark")
	_check(dark != null and dark.has_animation(&"side") and dark != MapLumon.frames_of(MonsterCatalog.ROKTHAR_ID),
		"o Rokthar sombrio tem passos com as cores dele")
	_check(missing.is_empty() and count >= 34, "%d Lumons com desenho pequeno %s" % [count, missing])


func _check_ores() -> void:
	GameState.reset_progress()
	_check(LumonJobs.mine_ores().is_empty(), "sem ter subido a mina, só pedra")
	var seen: Array = []
	for floor_number in [10, 16, 25, 40, 50]:
		GameState.set_cave_floor(floor_number)
		seen.append(LumonJobs.mine_ores().keys())
	_check(seen[0] == [ItemData.COPPER_ORE] and seen[1] == [ItemData.COPPER_ORE] and seen[2] == [ItemData.EMERALD_ORE]
		and seen[3] == [ItemData.OBSIDIAN_ORE] and seen[4].size() == 3, "minério pelo andar mais alto %s" % [seen])
	GameState.reset_progress()


func _open_farm() -> void:
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _frames(10)
	_regions = _main.get_node("Regions") as RegionManager
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _frames(5)
	_farm = _regions.get_current_instance()
	_field = _farm.get_node("FarmingField")
	_player = _regions.get_player()
	_bag = _main.call("get_inventory") if _main.has_method("get_inventory") else _main.get("_inventory")
	_souls = GameState.get_soul_inventory()
	_souls.clear()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame


## Finca pela mesma mira do jogador.
func _place(item: StringName, cell: Vector2i) -> FarmTotem:
	_bag.add_item(item, 1)
	_main.call("_start_totem_aim", item)
	var aim: TotemAim = _main.call("get_totem_aim")
	aim.aim_at(Vector2(cell * 16) + Vector2(8, 8))
	var result := aim.confirm()
	if not result["performed"]:
		print("  ", result)
	return result.get("totem")


func _check_totems() -> void:
	# Tira arvores e pedras do lugar do teste.
	for child in _farm.get_node("Entities").get_children():
		if Gathering.kind_of(child) != &"" and (child as Node2D).global_position.distance_to(Vector2(CENTER * 16)) < 190.0:
			child.free()
	_player.global_position = Vector2(CENTER * 16) + Vector2(8, -56)
	await _frames(2)
	var plant := _place(ItemData.FARM_TOTEM, CENTER)
	var dig := _place(ItemData.TOTEM_DIG, CENTER + Vector2i(5, 0))
	var battle := _place(ItemData.TOTEM_BATTLE, CENTER + Vector2i(-5, 0))
	_check(plant != null and dig is WorkTotem and battle is WorkTotem, "os três totens fincados")
	_check(plant.get_plots().size() == 24 and dig.get_plots().is_empty(), "só o de plantação faz lotes")
	for id in [MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID, MonsterCatalog.ROKTHAR_ID]:
		_souls.add_soul(id)
	_check(not plant.insert_soul(MonsterCatalog.VARKHAN_ID)["performed"] and not dig.insert_soul(MonsterCatalog.VARKHAN_ID)["performed"]
		and not battle.insert_soul(MonsterCatalog.NERITH_ID)["performed"] and _souls.count() == 3, "elemento errado é recusado e o rubi fica")
	for crop_seed in [ItemData.CARROT_SEEDS]:
		plant.add_seeds(24, CropData.crop_for_seed(crop_seed))
	_check(plant.insert_soul(MonsterCatalog.NERITH_ID)["performed"] and dig.insert_soul(MonsterCatalog.ROKTHAR_ID)["performed"]
		and battle.insert_soul(MonsterCatalog.VARKHAN_ID)["performed"] and _souls.is_empty(), "Água planta, Pedra escava, Fogo treina")
	await _frames(3)
	_check(plant.get_worker() != null and dig.get_worker() != null and battle.get_worker() != null, "cada totem mostra o seu Lumon")
	var worker := dig.get_worker()
	var states := {}
	var far := 0.0
	for i in 600:
		worker.step(0.05)
		states[worker.get_state()] = true
		far = maxf(far, worker.global_position.distance_to(dig.global_position))
	_check(states.has(MapLumon.State.WALK) and states.has(MapLumon.State.WORK) and far < 32.0, "ele anda em volta e trabalha")
	var names: Array[String] = []
	for entry: Dictionary in SaveGame.snapshot_region(_farm, _regions.get_region_data(RegionCatalog.FARM_ID).scene_path)["objetos"]:
		names.append(String(entry["n"]))
	_check(names.filter(func(n: String) -> bool: return n.begins_with("FarmTotem")).size() == 3
		and names.filter(func(n: String) -> bool: return n.begins_with("Worker") or n.begins_with("Helper") or n.begins_with("Lumon") or n == "Companion").is_empty(),
		"o jogo salvo leva os totens, não os desenhos andando")
	GameState.set_cave_floor(12)
	var lead := GameState.get_lead()
	var before := [lead.level, lead.xp]
	dig.advance_day()
	battle.advance_day()
	_check(dig.take_harvest() == {ItemData.COPPER_ORE: 6, ItemData.STONE: 4}, "a escavação rendeu 6 cobres e 4 pedras")
	_check([lead.level, lead.xp] != before, "a batalha deu XP: %s -> %s" % [before, [lead.level, lead.xp]])
	for i in 5:
		battle.advance_day()
	_check(lead.level == int(before[0]) + 1 or lead.level == int(before[0]) + 2, "cinco dias rendem perto de um nível")
	var panel: Control = _main.get("_ui").get_totem_panel()
	_player.global_position = dig.global_position + Vector2(0, 14)
	_main.get("_ui").open_totem_panel(dig)
	await _frames(2)
	_check(not panel.get("_add_seeds").visible and panel.get("_title").text == "Totem de escavação", "o painel troca sementes por minério")
	await _photo("totem_escavacao_painel")
	panel.close()
	_player.global_position = battle.global_position + Vector2(0, 14)
	_main.get("_ui").open_totem_panel(battle)
	await _frames(2)
	await _photo("totem_batalha_painel")
	panel.close()
	_player.global_position = plant.global_position + Vector2(0, 54)
	await _photo("totens_lumons_trabalhando", 2.4)
	# O rubi sai mesmo com o bau quase cheio, e nunca some.
	_souls.add_soul(MonsterCatalog.NERITH_ID)
	_check(not plant.remove_soul()["performed"] and plant.has_soul(), "rubi repetido no baú: o do totem não some")
	_souls.clear()


func _check_board() -> void:
	var lumons: FarmLumons = _main.call("get_farm_lumons")
	var board := lumons.get_board()
	_check(board != null, "quadro dos Lumons na fazenda")
	var clear := true
	for child in _farm.get_node("Entities").get_children():
		if child is StaticBody2D and child != board and (child as Node2D).global_position.distance_to(board.global_position) < 22.0:
			clear = false
			print("  perto do quadro: ", child.name)
	_check(clear, "nada em cima do quadro")
	var reach := RanchYard.reachable(_farm as RegionBase, board.global_position + Vector2(0, 14))
	_check(reach.size() >= 4, "dá para chegar ao quadro %s" % [reach])
	_player.global_position = board.global_position + Vector2(0, 14)
	await _frames(3)
	board.use()
	await _frames(2)
	var panel: Control = _main.get("_ui").get_lumon_board_panel()
	_check(panel.is_open() and _main.get("_ui").is_panel_open(), "E abre o quadro")
	for id in [MonsterCatalog.SYLVARN_ID, MonsterCatalog.NERITH_ID, MonsterCatalog.ROKTHAR_ID, MonsterCatalog.RAVOK_ID, MonsterCatalog.ELARION_ID]:
		_souls.add_soul(id)
	panel.open()
	panel.choose_ruby(MonsterCatalog.RAVOK_ID)
	_check(panel.press(LumonJobs.GATHER)["performed"] and _souls.count() == 4, "Ravok junta materiais")
	panel.choose_ruby(MonsterCatalog.ELARION_ID)
	panel.press(LumonJobs.CARRY)
	await _frames(2)
	await _photo("quadro_ajudantes")
	panel.show_trips(true)
	panel.choose_ruby(MonsterCatalog.SYLVARN_ID)
	panel.press(&"trip_forest")
	await _frames(2)
	await _photo("quadro_expedicoes")
	_check(LumonJobs.is_away(&"trip_forest"), "Sylvarn foi para a floresta")
	panel.close()
	await _frames(3)
	_check(lumons.get_helper(LumonJobs.GATHER) != null and lumons.get_helper(LumonJobs.CARRY) != null
		and lumons.get_helper(LumonJobs.RANCH) == null, "os dois ajudantes andam na fazenda")
	var helper := lumons.get_helper(LumonJobs.GATHER)
	var from := helper.global_position
	var worked := false
	for i in 900:
		helper.step(0.05)
		worked = worked or helper.get_state() == MapLumon.State.WORK
	_check(worked, "o ajudante chega às árvores e trabalha (%s -> %s)" % [from, helper.global_position])
	helper.global_position = from + Vector2(20, 16)
	_player.global_position = board.global_position + Vector2(-24, 40)
	await _photo("ajudantes_na_fazenda", 1.5)


func _check_jobs() -> void:
	var economy: Economy = _main.get("_economy")
	var totems := get_nodes_in_group(FarmTotem.GROUP)
	var plant: FarmTotem = totems.filter(func(t: FarmTotem) -> bool: return t.grows_crops())[0]
	plant.restore_harvest(ItemData.CARROT, 5)
	var boxed := economy.shipped_total()
	var xp := GameState.get_lead().xp + GameState.get_lead().level * 100000
	var news := LumonJobs.advance_day(3, economy, totems)
	_check(LumonJobs.stock(LumonJobs.GATHER) == {ItemData.WOOD: 8, ItemData.STONE: 6}, "juntou 8 madeiras e 6 pedras")
	_check(economy.shipped_total() - boxed == 5 * ItemData.sell_price(ItemData.CARROT) and plant.get_harvest_count() == 0,
		"a colheita do totem foi para a caixa de vendas")
	var loot := LumonJobs.stock(&"trip_forest")
	_check(not LumonJobs.is_away(&"trip_forest") and loot.has(ItemData.WOOD) and news.size() == 2, "a expedição voltou: %s %s" % [loot, news])
	_check(GameState.get_lead().xp + GameState.get_lead().level * 100000 > xp, "a expedição deu XP para a equipe")
	var plain := 0
	var better := 0
	for day in 40:
		better += int(LumonJobs.roll_loot(&"trip_forest", MonsterCatalog.SYLVARN_ID, day).get(ItemData.WOOD, 0))
		plain += int(LumonJobs.roll_loot(&"trip_forest", MonsterCatalog.VARKHAN_ID, day).get(ItemData.WOOD, 0))
	_check(better > plain * 1.2, "o elemento do lugar traz mais (%d contra %d)" % [better, plain])
	var bad: Array = []
	for trip in LumonWorkConfig.shared().trips:
		for entry: Dictionary in trip["loot"]:
			if not ItemData.has_item(entry["item"]):
				bad.append(entry["item"])
	_check(bad.is_empty(), "todo item das expedições existe %s" % [bad])
	var wood := _bag.get_count(ItemData.WOOD)
	_check(LumonJobs.send_again(&"trip_forest", _bag)["performed"] and _bag.get_count(ItemData.WOOD) == wood + int(loot[ItemData.WOOD])
		and LumonJobs.is_away(&"trip_forest"), "De novo: pega tudo e parte outra vez")
	GameState.reset_progress()
	_souls.clear()
	_souls.add_soul(MonsterCatalog.ROKTHAR_ID)
	_check(not LumonJobs.assign(&"trip_cave", MonsterCatalog.ROKTHAR_ID)["performed"], "caverna só depois de entrar nela")
	GameState.set_cave_floor(20)
	_check(LumonJobs.assign(&"trip_cave", MonsterCatalog.ROKTHAR_ID)["performed"], "depois, pode")
	LumonJobs.advance_day(4, economy, [])
	_check(LumonJobs.stock(&"trip_cave").has(ItemData.EMERALD_ORE) or LumonJobs.stock(&"trip_cave").has(ItemData.COPPER_ORE), "traz o minério do seu andar")
	for id in [MonsterCatalog.VARKHAN_ID, MonsterCatalog.SYLVARN_ID, MonsterCatalog.NERITH_ID, MonsterCatalog.RAVOK_ID, MonsterCatalog.ELARION_ID]:
		_souls.add_soul(id)
	_check(not LumonJobs.recall(&"trip_cave")["performed"] and LumonJobs.is_busy(&"trip_cave"), "baú cheio: o Lumon espera na vaga")
	_souls.remove_soul(MonsterCatalog.VARKHAN_ID)
	_check(LumonJobs.recall(&"trip_cave")["performed"] and _souls.has_soul(MonsterCatalog.ROKTHAR_ID)
		and not LumonJobs.stock(&"trip_cave").is_empty(), "o rubi volta e os itens continuam lá")
	# Animais.
	_souls.clear()
	_souls.add_soul(MonsterCatalog.NERITH_ID)
	GameState.set_ranch(Ranch.COOP, {"stage": Ranch.Stage.BUILT, "x": 0.0, "y": 0.0, "lumons": 2, "stock": 0})
	LumonJobs.assign(LumonJobs.RANCH, MonsterCatalog.NERITH_ID)
	_bag.add_item(ItemData.FEED, 2)
	LumonJobs.feed_animals(_bag)
	Ranch.advance_day()
	LumonJobs.advance_day(5, economy, [])
	_check(LumonJobs.stock(LumonJobs.RANCH) == {ItemData.HAXE_EGG: 2} and Ranch.stock(Ranch.COOP) == 0 and not _bag.has_item(ItemData.FEED),
		"o ajudante deu ração e recolheu os ovos")
	GameState.reset_progress()


func _lead(id: StringName) -> void:
	GameState.get_lead().species_id = id


func _check_companion() -> void:
	var lumons: FarmLumons = _main.call("get_farm_lumons")
	var base := CENTER + Vector2i(0, 5)
	for x in range(-2, 3):
		_field.call("add_plot", base + Vector2i(x, 0)).call("plant", CropData.CARROT)
	_player.global_position = Vector2(base * 16) + Vector2(8, 24)
	_lead(MonsterCatalog.NERITH_ID)
	await _frames(3)
	var companion := lumons.get_companion()
	_check(companion != null and companion.get_lumon() == MonsterCatalog.NERITH_ID, "o 1º da equipe acompanha")
	var middle: Node2D = _field.call("get_plot_at", base)
	middle.call("water")
	var wet := lumons.help_water(_field, [middle])
	_check(wet.size() == 2 and wet.all(func(p: Node2D) -> bool: return bool(p.get("watered"))), "Água rega mais 2 lotes ao lado")
	await _photo("companheiro_agua", 0.2)
	_lead(MonsterCatalog.SYLVARN_ID)
	await _frames(3)
	for x in range(-2, 3):
		var plot: Node2D = _field.call("get_plot_at", base + Vector2i(x, 0))
		for i in 12:
			plot.call("water")
			plot.call("advance_day")
	_field.call("harvest_cells", [base] as Array[Vector2i])
	await _frames(3)
	var left := 0
	for x in range(-2, 3):
		left += int(bool((_field.call("get_plot_at", base + Vector2i(x, 0)) as Node2D).call("is_mature")))
	_check(left == 2, "Grama colhe mais 2 junto (sobraram %d)" % left)
	_lead(MonsterCatalog.ROKTHAR_ID)
	await _frames(3)
	_check(lumons.stone_hits(_player.global_position) == 1, "Pedra dá um golpe a mais")
	_lead(MonsterCatalog.VARKHAN_ID)
	await _frames(3)
	_check(lumons.stone_hits(_player.global_position) == 0 and lumons.help_water(_field, [middle]).is_empty(), "Fogo só acompanha")
	companion = lumons.get_companion()
	for i in 60:
		_player.global_position += Vector2(1.5, 0)
		companion.step(1.0 / 60.0)
	for i in 60:
		companion.step(1.0 / 60.0)
	_check(companion.global_position.distance_to(_player.global_position) < 30.0, "segue o jogador de perto")
	GameState.set_companion_out(false)
	await _frames(3)
	_check(lumons.get_companion() == null, "dá para deixá-lo descansando")
	GameState.set_companion_out(true)
	_regions.change_region(RegionCatalog.FOREST_ID)
	await _frames(3)
	_check(lumons.get_companion() == null, "fora da fazenda ele não aparece")
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _frames(3)
	_check(lumons.get_companion() != null, "de volta à fazenda, ele reaparece")


func _check_save() -> void:
	_souls.clear()
	_souls.add_soul(MonsterCatalog.RAVOK_ID)
	LumonJobs.assign(LumonJobs.GATHER, MonsterCatalog.RAVOK_ID)
	LumonJobs.advance_day(9, _main.get("_economy"), [])
	GameState.set_companion_out(false)
	var text := JSON.stringify(GameState.to_save())
	GameState.reset_progress()
	_check(not LumonJobs.is_busy(LumonJobs.GATHER), "partida nova: vagas vazias")
	GameState.load_save(JSON.parse_string(text) as Dictionary)
	_check(LumonJobs.worker(LumonJobs.GATHER) == MonsterCatalog.RAVOK_ID and LumonJobs.stock(LumonJobs.GATHER) == {ItemData.WOOD: 8, ItemData.STONE: 6}
		and not GameState.is_companion_out(), "ajudante, itens e companheiro voltam do jogo salvo")
	GameState.set_companion_out(true)
	var dig := WorkTotem.create(WorkTotem.DIG)
	var state := dig.save_state()
	dig.free()
	_check(state["tipo"] == "dig", "o totem salva o tipo")


## A noite inteira pelo caminho de verdade (dormir).
func _check_night() -> void:
	MapLumon.night_now = false
	var worker: MapLumon = null
	for totem: FarmTotem in get_nodes_in_group(FarmTotem.GROUP):
		if totem.get_worker() != null:
			worker = totem.get_worker()
			break
	worker.set_night(true)
	for i in 200:
		worker.step(0.05)
	_check(worker.get_state() == MapLumon.State.SLEEP, "de noite o Lumon do totem dorme")
	worker.set_night(false)
	var dig: FarmTotem = null
	for totem: FarmTotem in get_nodes_in_group(FarmTotem.GROUP):
		if totem.item_id() == ItemData.TOTEM_DIG:
			dig = totem
	dig.take_harvest()
	await _main.call("_end_day", false)
	_check(dig.get_harvest_count() > 0, "dormir faz o totem de escavação render")


## Foto da tela (so' com "-- foto").
func _photo(photo_name: String, wait: float = 0.3) -> void:
	if not OS.get_cmdline_user_args().has("foto"):
		return
	var clock: Node = _main.get("_clock")
	clock.call("set_time", clock.get("day"), 12 * 60)
	var scenery := not bool(_main.get("_ui").is_panel_open())
	var hidden: Array[Node] = []
	if scenery:
		for layer in _main.find_children("*", "CanvasLayer", true, false):
			if (layer as CanvasLayer).visible:
				hidden.append(layer)
				(layer as CanvasLayer).visible = false
	await create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://production/qa/evidence/%s.png" % photo_name)
	for layer in hidden:
		(layer as CanvasLayer).visible = true
