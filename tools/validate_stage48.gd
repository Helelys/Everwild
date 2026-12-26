extends SceneTree
## Validacao dos projetos da vila (2026-12-23): entregas, obras, pier, estufa,
## pesquisa, festival, jogo salvo e painel.
## Uso: godot --headless --path . --script res://tools/validate_stage48.gd
## Com janela e uma pasta depois de "--": salva as capturas.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")

var _failures := 0
var _main: Node
var _regions: RegionManager
var _clock: DayClock
var _inventory: Inventory
var _economy: Economy
var _ui: Node
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get("_clock")
	_clock.paused = true
	_clock.set_time(3, 600)
	_inventory = _main.get("_inventory")
	_economy = _main.get("_economy")
	# O jogo comeca com poucas moedas; este teste compra bastante.
	_economy.add_coins(10000)
	_ui = _main.get("_ui")
	_player = get_first_node_in_group(&"player") as Player
	_check_data()
	await _check_before()
	_check_rules()
	await _check_panel()
	await _check_morning()
	await _check_pier()
	await _check_greenhouse()
	await _check_research()
	await _check_festival()
	await _check_save()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Dados ---")
	var bad: Array = []
	var config := VillageConfig.shared()
	for id in config.ids():
		for need: Dictionary in VillageProjects.needs(id):
			if int(need["amount"]) <= 0 or int(need["step"]) <= 0 or (need["kind"] == VillageConfig.KIND_ITEM and not ItemData.has_item(need["item"])):
				bad.append([id, need])
	_check(config.ids().size() == 4 and bad.is_empty(), "quatro projetos com pedidos válidos %s" % [bad])
	bad = config.vendor_stock.filter(func(id: StringName) -> bool:
		return ItemData.buy_price(id) <= ItemData.sell_price(id) or ItemData.icon(id) == null)
	_check(not config.vendor_stock.is_empty() and bad.is_empty(), "a mascate vende tudo mais caro do que você revende %s" % [bad])


func _check_before() -> void:
	print("--- Antes ---")
	await _go(RegionCatalog.TOWN_ID, &"default")
	var town := _regions.get_current_instance() as RegionBase
	var board := town.get_entities().get_node_or_null(VillageYard.BOARD_NODE) as InteractSpot
	_check(board != null and town.get_entities().get_node_or_null("Greenhouse") == null and town.get_entities().get_node_or_null("Mascate") == null,
		"a praça tem o quadro, e nada pronto ainda")
	_check(_unreachable(town).is_empty(), "o quadro não tranca nenhum lugar dos moradores %s" % [_unreachable(town)])
	_player.global_position = VillageYard.BOARD_AT + Vector2(0, 14)
	await _wait(6)
	_check(board.can_interact(), "o quadro responde de perto")
	await _shot("village_board")
	board.use()
	_check(_ui.get_projects_panel().is_open(), "e abre o painel dos projetos")
	_ui.close_panels()
	await _go(RegionCatalog.BEACH_ID, &"default")
	_check(not _regions.get_current_instance().has_node("PierWater"), "a ponte da praia começa quebrada")
	_player.global_position = Vector2(536, 548)
	await _wait(4)
	_check(_player.test_move(_player.global_transform, Vector2(0, 40)), "e o mar não deixa passar")
	await _shot("village_pier_broken")


func _check_rules() -> void:
	print("--- Entregas ---")
	_check(VillageProjects.stage(&"pier") == VillageProjects.Stage.OPEN and VillageProjects.stage(&"greenhouse") == VillageProjects.Stage.OPEN
		and VillageProjects.stage(&"research") == VillageProjects.Stage.LOCKED and VillageProjects.stage(&"festival") == VillageProjects.Stage.LOCKED,
		"ponte e estufa abertas, os outros dois trancados")
	_inventory.clear()
	_check(not VillageProjects.deliver(&"pier", 0, _inventory, _economy)["performed"], "sem madeira não entrega")
	_inventory.add_item(ItemData.WOOD, 13)
	VillageProjects.deliver(&"pier", 0, _inventory, _economy)
	VillageProjects.deliver(&"pier", 0, _inventory, _economy)
	_check(VillageProjects.delivered(&"pier", 0) == 13 and _inventory.get_count(ItemData.WOOD) == 0, "entrega aos poucos: 10 e depois os 3 que sobraram")
	var coins := _economy.get_coins()
	VillageProjects.deliver(&"pier", 2, _inventory, _economy)
	_check(_economy.get_coins() == coins - 100 and VillageProjects.delivered(&"pier", 2) == 100, "100 moedas por clique")
	_inventory.add_item(&"carrot", 5)
	var silver: Dictionary = VillageProjects.needs(&"greenhouse")[0]
	_check(VillageProjects.matching_items(silver, _inventory).is_empty(), "a estufa não aceita colheita normal")
	_inventory.add_item(&"carrot_gold", 3)
	_inventory.add_item(&"potato_silver", 3)
	VillageProjects.deliver(&"greenhouse", 0, _inventory, _economy)
	_check(_inventory.get_count(&"potato_silver") == 0 and _inventory.get_count(&"carrot_gold") == 1 and _inventory.get_count(&"carrot") == 5,
		"a de prata sai antes da de ouro, e a normal fica")
	_check(VillageProjects.matching_items(VillageProjects.needs(&"greenhouse")[1], _inventory) == [&"carrot_gold"], "o pedido de ouro só aceita ouro")
	_inventory.add_item(&"mush", 1)
	_check(VillageProjects.matching_items(VillageProjects.needs(&"festival")[0], _inventory).is_empty(), "a mistura que deu errado não vale como prato")
	_check(not VillageProjects.deliver(&"festival", 2, _inventory, _economy)["performed"], "projeto trancado não recebe")


func _check_panel() -> void:
	print("--- Painel ---")
	await _go(RegionCatalog.TOWN_ID, &"default")
	_give_all(&"pier")
	_main.call("open_projects_board")
	var panel: Control = _ui.get_projects_panel()
	panel.select(&"pier")
	await _wait(4)
	_check(panel.get_row(0) != null and not panel.get_row(0).button.disabled, "a linha da madeira aceita a entrega")
	_check(_fits(panel), "tudo cabe na moldura")
	_check(panel.find_children("Card_*", "Button", true, false).all(func(card: Button) -> bool:
		return card.get_global_rect().encloses((card.get_node("NameLabel") as Control).get_global_rect())), "e cada nome cabe no cartão")
	await _shot("village_panel_pier")
	panel.select(&"research")
	await _wait(3)
	_check(panel.get_row(0) == null, "trancado: mostra o que falta, sem botões")
	await _shot("village_panel_locked")
	panel.select(&"greenhouse")
	await _wait(3)
	_check(_fits(panel), "a estufa também cabe")
	await _shot("village_panel_greenhouse")
	panel.select(&"pier")
	_finish_deliveries(panel)
	_check(VillageProjects.stage(&"pier") == VillageProjects.Stage.BUILDING, "a última entrega começa a obra")
	_give_all(&"greenhouse")
	panel.select(&"greenhouse")
	_finish_deliveries(panel)
	var town := _regions.get_current_instance() as RegionBase
	_check(VillageYard.nodes_of(town, &"greenhouse").size() == 1, "o canteiro da estufa aparece na hora")
	_ui.close_panels()
	_player.global_position = VillageYard.GREENHOUSE_AT + Vector2(-20, 18)
	await _wait(6)
	await _shot("village_greenhouse_site")


func _check_morning() -> void:
	print("--- Manhã seguinte ---")
	await _main.call("_end_day", false)
	_check(VillageProjects.is_done(&"pier") and VillageProjects.is_done(&"greenhouse"), "as obras ficam prontas ao dormir")
	_check(VillageProjects.stage(&"research") == VillageProjects.Stage.OPEN and VillageProjects.stage(&"festival") == VillageProjects.Stage.OPEN,
		"e os outros dois projetos abrem")
	_ui.close_panels()


func _check_pier() -> void:
	print("--- Píer ---")
	_clock.set_time(_clock.day, 720)
	await _go(RegionCatalog.BEACH_ID, &"default")
	_player.global_position = Vector2(536, 548)
	await _wait(4)
	var reached := await _walk(Vector2.DOWN, 90)
	_check(reached.y > 640 and reached.y < 664, "dá para andar até a ponta, e ela segura (%s)" % reached)
	var side := await _walk(Vector2.RIGHT, 40)
	_check(side.x < 568, "sem cair pelo lado (%s)" % side)
	_player.global_position = Vector2(536, 640)
	await _wait(4)
	await _shot("village_pier")
	var config := FishingConfig.shared()
	for facing: Vector2 in [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_check(FishingWater.cast_from(self, Vector2(536, 650), facing, config).get("place", &"") == &"pier", "do píer a linha cai na água funda %s" % facing)
	_check(FishingWater.cast_from(self, Vector2(536, 600), Vector2.DOWN, config).is_empty(), "nas tábuas não se pesca")
	_check(FishingWater.cast_from(self, Vector2(300, 550), Vector2.DOWN, config).get("place", &"") == &"beach", "da areia continua o mar de sempre")
	var day := config.available(&"pier", &"spring", 720).map(func(f: Dictionary) -> StringName: return f["id"])
	var night := config.available(&"pier", &"spring", 1300).map(func(f: Dictionary) -> StringName: return f["id"])
	_check(&"tuna" in day and &"lionfish" in day and &"sardine" in day and &"moon_ray" in night and not &"moon_ray" in day, "atum, peixe-leão de dia e arraia-lua à noite, além dos da praia")
	_check(not &"tuna" in config.available(&"beach", &"spring", 720).map(func(f: Dictionary) -> StringName: return f["id"]), "que só existem ali")


func _check_greenhouse() -> void:
	print("--- Estufa ---")
	await _go(RegionCatalog.TOWN_ID, &"default")
	await _go(RegionCatalog.GREENHOUSE_ID, &"from_town")
	await _go(RegionCatalog.TOWN_ID, &"from_greenhouse")
	var town := _regions.get_current_instance() as RegionBase
	_check(_player.global_position.distance_to(VillageYard.GREENHOUSE_AT + Vector2(0, 16)) < 4.0, "sair da estufa leva à porta dela")
	_check(town.get_entities().has_node("Greenhouse") and _unreachable(town).is_empty(), "ela está na vila sem trancar caminhos %s" % [_unreachable(town)])
	await _shot("village_greenhouse")
	await _go(RegionCatalog.GREENHOUSE_ID, &"from_town")
	var room := _regions.get_current_instance()
	var field := room.get_node("FarmingField")
	_check(field.get_plot_count() == 40, "40 lotes prontos")
	var off := CropData.ids().filter(func(c: StringName) -> bool: return not CropData.grows_in(c, Season.current()))
	_inventory.clear()
	var bed := Vector2i(6, 8)
	_inventory.add_item(CropData.seed_item(off[0]), 2)
	_player.global_position = Vector2(104, 150)
	await _wait(3)
	var done: Dictionary = field.plant_from_bag(field.get_plot_at(bed))
	_check(done["performed"], "%s cresce fora da estação" % CropData.display_name(off[0]))
	_check(not _main.call("can_till", Vector2i(9, 5)), "a enxada não abre outros lotes")
	_inventory.add_item(ItemData.FARM_TOTEM, 1)
	_check(not _main.call("place_totem")["performed"], "e o totem não entra")
	var placer: PlaceablePlacer = _main.get("_placer")
	_check(placer.get_blocker(room, &"path_stone_1", Vector2(152, 112)) == PlaceablePlacer.GREENHOUSE_NOTICE
		and placer.get_blocker(room, &"plan_coop", Vector2(152, 112)) == PlaceablePlacer.GREENHOUSE_NOTICE, "nem caminho nem prédio")
	_check(placer.get_blocker(room, &"sprinkler_copper", placer.base_for(&"sprinkler_copper", Vector2(120, 154))).is_empty(), "mas o irrigador, sim")
	# Um lote de cada para a captura.
	var index := 0
	for cell: Vector2i in [Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5), Vector2i(14, 5)]:
		var plot: Node2D = field.get_plot_at(cell)
		plot.call("plant", CropData.ids()[index])
		plot.set("growth_stage", 1)
		plot.call("water")
		index += 1
	_player.global_position = Vector2(160, 120)
	await _wait(6)
	await _shot("village_greenhouse_inside")
	# Virada de estacao: na estufa nada murcha.
	var last := _clock.day
	while Season.day_in_season(last + 1) != 1:
		last += 1
	_clock.set_time(last, 600)
	await _main.call("_end_day", false)
	_ui.close_panels()
	_check(int(field.get_plot_at(bed).get("state")) != Plot.State.UNPREPARED and StringName(field.get_plot_at(bed).get("crop_id")) == off[0]
		and not _is_withered(field.get_plot_at(bed)), "a virada de estação não seca a estufa")
	var stock: Array[StringName] = [CropData.seed_item(&"carrot")]
	var sold: Array = _main.call("_season_stock", stock)
	_check(sold.size() == CropData.ids().size() and sold[0] == CropData.seed_item(CropData.for_season(Season.current())[0]), "o Lauro vende as sementes de todas, as da estação primeiro")
	_check(_exit_leads(room, RegionCatalog.TOWN_ID, &"from_greenhouse"), "a saída leva à frente da estufa")


func _check_research() -> void:
	print("--- Centro de pesquisa ---")
	_check(VillageProjects.awaken_level() == 5, "antes, a Iara desperta no nível 5")
	_give_all(&"research")
	var souls := GameState.get_soul_inventory()
	var before := souls.count()
	await _go(RegionCatalog.TOWN_ID, &"default")
	_main.call("open_projects_board")
	var panel: Control = _ui.get_projects_panel()
	panel.select(&"research")
	await _wait(3)
	var row: OfferRow = panel.get_row(2)
	var first := row.get_detail_text()
	panel.next_ruby()
	_check(panel.get_row(2).get_detail_text() != first, "o quadro diz qual rubi vai, e dá para trocar (%s / %s)" % [first, panel.get_row(2).get_detail_text()])
	await _wait(2)
	_check(_fits(panel), "a linha do rubi cabe")
	await _shot("village_panel_ruby")
	var named: String = panel.get_row(2).get_detail_text()
	var had := souls.get_souls().map(func(s: Object) -> String: return MonsterCatalog.get_monster(s.get("monster_id")).display_name)
	panel.deliver(2)
	var has := souls.get_souls().map(func(s: Object) -> String: return MonsterCatalog.get_monster(s.get("monster_id")).display_name)
	var gone := had.filter(func(n: String) -> bool: return not n in has)
	_check(souls.count() == before - 1 and gone.size() == 1 and named.contains(gone[0]), "e só ele é gasto %s" % [gone])
	_finish_deliveries(panel)
	_ui.close_panels()
	await _main.call("_end_day", false)
	_ui.close_panels()
	_check(VillageProjects.awaken_level() == 10, "depois, no nível 10")
	GameState.clear_souls()
	souls = GameState.get_soul_inventory()
	_add_souls(1)
	_ui.open_awaken_panel("Professora Iara")
	var awaken: Control = _ui.get_awaken_panel()
	awaken.call("select", 0) if awaken.has_method("select") else awaken.set("_selected", 0)
	await _wait(3)
	await _shot("village_awaken")
	_ui.close_panels()
	var result := GameState.awaken_soul(0, VillageProjects.awaken_level())
	_check(result["performed"] and (result["lumon"] as LumonInstance).level == 10, "o Lumon despertado vem no nível 10")


func _check_festival() -> void:
	print("--- Festival ---")
	_give_all(&"festival")
	await _go(RegionCatalog.TOWN_ID, &"default")
	_main.call("open_projects_board")
	var panel: Control = _ui.get_projects_panel()
	panel.select(&"festival")
	await _wait(3)
	await _shot("village_panel_festival")
	_finish_deliveries(panel)
	_ui.close_panels()
	await _main.call("_end_day", false)
	_ui.close_panels()
	_clock.set_time(_clock.day, 720)
	await _go(RegionCatalog.TOWN_ID, &"default")
	await _wait(4)
	var town := _regions.get_current_instance() as RegionBase
	var vendor := town.get_entities().get_node_or_null(VillageYard.VENDOR_NODE) as Npc
	_check(vendor != null and vendor.frames != null, "a mascate chegou")
	_check(_unreachable(town).is_empty(), "a festa não tranca nenhum lugar %s" % [_unreachable(town)])
	_player.global_position = Vector2(560, 300)
	await _wait(8)
	await _shot("village_festival")
	_player.global_position = Vector2(512, 470)
	await _wait(8)
	await _shot("village_festival_arch")
	_player.global_position = Vector2(866, 545)
	await _wait(8)
	await _shot("village_research")
	_player.global_position = VillageYard.VENDOR_AT + Vector2(0, 16)
	await _wait(4)
	vendor.talk_requested.emit(vendor)
	await _wait(3)
	for i in 6:
		if _ui.is_dialog_open():
			(_ui.get("_dialog_box") as Node).call("advance")
			await _wait(4)
			(_ui.get("_dialog_box") as Node).call("advance") if _ui.is_dialog_open() else null
	_check(_ui.is_shop_panel_open(), "ela conversa e abre a barraca")
	await _wait(3)
	await _shot("village_vendor")
	var coins := _economy.get_coins()
	_ui.get_shop_panel().call("buy", &"emerald_ore", 1)
	_check(_economy.get_coins() == coins - 120, "e vende minério raro")
	_ui.close_panels()


func _check_save() -> void:
	print("--- Jogo salvo ---")
	await _go(RegionCatalog.GREENHOUSE_ID, &"from_town")
	var world: Dictionary = JSON.parse_string(JSON.stringify(_main.call("build_save_world")))
	_check((world["regioes"] as Dictionary).has("greenhouse") and ((world["regioes"]["greenhouse"] as Dictionary)["lotes"] as Array).size() == 40, "os lotes da estufa vão para o arquivo")
	GameState.set_village_project(&"pier", {"stage": VillageProjects.Stage.LOCKED, "given": [13, 0, 100]})
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	GameState.reset_progress()
	_check(not VillageProjects.is_done(&"greenhouse"), "jogo novo começa do zero")
	GameState.load_save(saved)
	_check(VillageProjects.is_done(&"greenhouse") and VillageProjects.is_done(&"festival") and VillageProjects.stage(&"pier") == VillageProjects.Stage.OPEN
		and VillageProjects.delivered(&"pier", 0) == 13 and VillageProjects.delivered(&"pier", 2) == 100, "projetos prontos e entregas parciais voltam")
	# Outra partida aberta: a estufa volta com as plantas, e cresce sem ninguem entrar.
	var planted := _count_planted(_regions.get_current_instance())
	_main.queue_free()
	await _wait(3)
	SaveGame.pending_world = world
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(8)
	_regions = _main.get_node("Regions") as RegionManager
	(_main.get("_clock") as DayClock).paused = true
	_check(_regions.get_instance(RegionCatalog.GREENHOUSE_ID) == null, "a estufa ainda não foi aberta")
	await _main.call("_end_day", false)
	var room := _regions.get_instance(RegionCatalog.GREENHOUSE_ID)
	_check(room != null and planted > 0 and _count_planted(room) == planted, "e as %d plantas passam a noite como as outras" % planted)
	SaveGame.pending_world = {}


# ------------------------------------------------------------------- ajuda

func _go(region: StringName, spawn: StringName) -> void:
	_regions.change_region(region, spawn)
	await _wait(5)


func _walk(direction: Vector2, frames: int) -> Vector2:
	var action := {Vector2.DOWN: &"move_down", Vector2.RIGHT: &"move_right"}[direction] as StringName
	Input.action_press(action)
	await _wait(frames)
	Input.action_release(action)
	await _wait(2)
	return _player.global_position


## Poe na mochila (e no bau de almas) o que falta do projeto.
func _give_all(id: StringName) -> void:
	_inventory.clear()
	for index in VillageProjects.needs(id).size():
		var need: Dictionary = VillageProjects.needs(id)[index]
		var left := VillageProjects.remaining(id, index)
		match need["kind"]:
			VillageConfig.KIND_ITEM:
				_inventory.add_item(need["item"], left)
			VillageConfig.KIND_CROP:
				_inventory.add_item(CropQuality.item_for(&"carrot", need["quality"]), left)
			VillageConfig.KIND_FISH:
				_inventory.add_item(&"sardine", left)
			VillageConfig.KIND_DISH:
				_inventory.add_item(&"baked_potato", left)
			VillageConfig.KIND_RUBY:
				_add_souls(left)


func _add_souls(amount: int) -> void:
	for id: StringName in [&"myrthalis", &"tidepuff", &"marinix", &"aquarion", &"sylvanin"]:
		if GameState.get_soul_inventory().count() < amount:
			GameState.get_soul_inventory().add_soul(id)


func _finish_deliveries(panel: Control) -> void:
	var id: StringName = panel.get_selected()
	for index in VillageProjects.needs(id).size():
		for i in 60:
			if VillageProjects.stage(id) != VillageProjects.Stage.OPEN or VillageProjects.remaining(id, index) == 0:
				break
			panel.deliver(index)
	_check(VillageProjects.stage(id) == VillageProjects.Stage.BUILDING, "%s: tudo entregue pelo painel (%s)" % [id, panel.get_message_text()])


func _fits(panel: Control) -> bool:
	var frame := (panel.get("_frame") as Control).get_global_rect()
	for node in panel.find_children("*", "Control", true, false):
		var control := node as Control
		if control.name != "CloseButton" and control.size.x > 0 and not frame.grow(1).encloses(control.get_global_rect()):
			print("  fora: ", control.name, " ", control.get_global_rect(), " ", frame)
			return false
	return true


## Lugares da rotina e chegadas da vila sem caminho a partir da entrada.
func _unreachable(town: RegionBase) -> Array[String]:
	var grid := WalkGrid.build(town)
	var from := (town.get_node("Spawns/default") as Marker2D).position
	var out: Array[String] = []
	for parent: Node in [town.get_node(TownLife.SPOTS_NODE), town.get_node("Spawns")]:
		for marker: Marker2D in parent.get_children():
			if marker.position.distance_to(from) > 4.0 and grid.path(from, marker.position).is_empty():
				out.append(String(marker.name))
	return out


func _exit_leads(room: Node, region: StringName, spawn: StringName) -> bool:
	var door := room.get_node("Entities/ExitToTown")
	return door.get("target_region") == region and door.get("target_spawn") == spawn


func _count_planted(room: Node) -> int:
	return (room.get_node("FarmingField").call("save_plots") as Array).filter(func(p: Dictionary) -> bool: return int(p["estado"]) == Plot.State.PLANTED).size()


func _is_withered(plot: Node2D) -> bool:
	return Plot.State.has("WITHERED") and int(plot.get("state")) == Plot.State["WITHERED"]


func _shot(title: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	await create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0].path_join(title + ".png"))


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["[ OK ]" if ok else "[FALHA]", what])
	if not ok:
		_failures += 1
