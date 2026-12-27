extends SceneTree
## Fotos da fazenda em pixel fino, no jogo (com janela):
##   godot --path . --script res://tools/capture_farm_fine.gd -- <prefixo de saida> [plantas|estacoes|criacao|moveis|minerios]
## Com um desses nomes, tira so' essas fotos.
## Grava <prefixo>-trilha.png, -casa.png, -roca.png, -arvores.png, -coracao.png, -pedras.png,
## -plantas.png, -cabana.png, -lago.png, -paredao.png, -totem.png, -verao.png, -outono.png,
## -inverno.png, -casa1.png e -casa2.png. "criacao": -predios.png, -obras.png, -galinheiro.png,
## -celeiro.png (e -noite), -sala.png, -quarto.png, -cozinha.png e -sala-noite.png.
## "moveis": -armarios.png, -mesas.png, -camas.png, -assentos.png, -loja.png, -vitrine1.png a
## -vitrine4.png e -bancadas.png. "minerios": -minerios.png e -mira.png.


const CropData := preload("res://scripts/farming/crop_data.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var prefix := OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	var regions := main.get_node("Regions") as RegionManager
	if OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "criacao":
		await _ranch_and_house(main, regions, prefix)
		quit()
		return
	if OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "moveis":
		await _furniture(main, regions, prefix)
		quit()
		return
	if OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "minerios":
		await _ores(regions, prefix)
		quit()
		return
	regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _frames(8)
	var field := regions.get_current_instance().get_node("FarmingField")
	for y in 0 if OS.get_cmdline_user_args().size() > 1 else 3:
		for x in 5:
			var plot := field.call("add_plot", Vector2i(26 + x, 25 + y), x > 0) as Node
			if plot != null:
				plot.set("watered", x > 2)
				plot.call("_refresh_visuals")
	main.call("_spawn_totem", regions.get_current_instance(), field, Vector2i(31, 19))
	var spots := {"trilha": Vector2(512, 352), "casa": Vector2(400, 190), "roca": Vector2(456, 470), "arvores": Vector2(700, 200),
		"coracao": Vector2(335, 352), "pedras": Vector2(640, 262),
		"cabana": Vector2(384, 152), "lago": Vector2(638, 470), "paredao": Vector2(512, 70), "totem": Vector2(470, 330)}
	var only_some := OS.get_cmdline_user_args().size() > 1
	for key: String in ({} if only_some else spots):
		regions.get_player().global_position = spots[key]
		await _frames(70)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [prefix, key])
	if not only_some or OS.get_cmdline_user_args()[1] == "estacoes":
		regions.get_player().global_position = spots["arvores"]
		for season: Array in [[&"summer", "verao"], [&"autumn", "outono"], [&"winter", "inverno"], [&"spring", ""]]:
			SeasonalTrees.apply(regions.get_current_instance(), season[0])
			if season[1] != "":
				await _frames(40)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s-%s.png" % [prefix, season[1]])
		if only_some:
			quit()
			return
	# Uma coluna por cultura, uma linha por fase; embaixo, planta seca, adubos, irrigadores e mudas.
	var crops: Array = CropData.ids()
	for i in crops.size():
		for stage in 3:
			var plot := field.call("add_plot", Vector2i(25 + i, 25 + stage)) as Node
			plot.set("crop_id", crops[i])
			plot.set("growth_stage", stage)
			plot.set("state", 3 if stage == 2 else 2)
			plot.set("watered", stage == 1)
			plot.call("_refresh_visuals")
	var dry := field.call("add_plot", Vector2i(25, 29)) as Node
	dry.set("state", 2)
	dry.call("wither")
	for i in 2:
		(field.call("add_plot", Vector2i(26 + i, 29)) as Node).call("fertilize", [&"fertilizer", &"fertilizer_rich"][i])
	for i in 6:
		var id: StringName = Sprinkler.IDS[i] if i < 3 else PlaceableCatalog.TREE_SEED
		var thing := (load(PlaceableCatalog.SCENES[PlaceableCatalog.kind_of(id)]) as PackedScene).instantiate() as Node2D
		thing.set("item_id", id)
		if i > 2:
			thing.set("days", i - 3)
		(regions.get_current_instance() as RegionBase).get_entities().add_child(thing)
		thing.global_position = Vector2(29 + i + (i - 2 if i > 2 else 0), 30) * 16.0 + Vector2(8, 0)
	# Sem as arvores e pedras da frente nem a interface, para ver todas as plantas.
	var hidden: Array[CanvasItem] = []
	for child in (regions.get_current_instance() as RegionBase).get_entities().get_children():
		var item := child as CanvasItem
		if item != null and item.visible and not item is Sapling and not item is Sprinkler and child != regions.get_player() \
				and Rect2(384, 350, 224, 190).has_point((child as Node2D).global_position):
			item.hide()
			hidden.append(item)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).hide()
	regions.get_player().global_position = Vector2(496, 500)
	await _frames(70)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-plantas.png" % prefix)
	if only_some:
		quit()
		return
	for item in hidden:
		item.show()
	# A casa depois de cada reforma da marceneira.
	regions.get_player().global_position = spots["cabana"]
	for level: int in [1, 2]:
		GameState.set_house_level(level)
		get_nodes_in_group(HouseUpgrades.VIEWS_GROUP).map(func(view: Node) -> void: view.call("refresh_house") if view is HouseExterior else null)
		await _frames(70)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-casa%d.png" % [prefix, level])
	quit()


## Galinheiro, celeiro e a casa por dentro, de dia e de noite.
func _ranch_and_house(main: Node, regions: RegionManager, prefix: String) -> void:
	var clock := main.get_node("DayClock") as Node
	var shot := func(key: String) -> void:
		await _frames(70)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [prefix, key])
	var bases := {Ranch.COOP: Vector2(400, 480), Ranch.BARN: Vector2(540, 480)}
	for built in [false, true]:
		for house: StringName in bases:
			GameState.set_ranch(house, {"stage": Ranch.Stage.BUILT if built else Ranch.Stage.SITE,
				"x": bases[house].x, "y": bases[house].y, "lumons": 3, "stock": 5, "feed": 4})
		regions.change_region(RegionCatalog.FARM_ID, &"default")
		await _frames(6)
		RanchYard.refresh(regions.get_current_instance() as RegionBase)
		regions.get_player().global_position = Vector2(470, 500)
		await shot.call("predios" if built else "obras")
	GameState.set_house_level(2)
	for night in [false, true]:
		clock.call("set_time", 1, 1320 if night else 720)
		for room: Array in [[Ranch.COOP, "galinheiro", Vector2(160, 150)], [Ranch.BARN, "celeiro", Vector2(176, 156)],
				[&"cabin", "sala", Vector2(160, 145)], [&"cabin", "quarto", Vector2(370, 130)], [&"cabin", "cozinha", Vector2(-70, 145)]]:
			if night and room[1] in ["quarto", "cozinha"]:
				continue
			regions.change_region(room[0], &"from_farm")
			await _frames(6)
			regions.get_player().global_position = regions.get_current_instance().to_global(room[2])
			await shot.call("%s%s" % [room[1], "-noite" if night else ""])


## Moveis da loja arrumados na sala da casa ([movel, casa de cima a esquerda, direcao]).
func _furniture(main: Node, regions: RegionManager, prefix: String) -> void:
	var shot := func(key: String) -> void:
		await _frames(70)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [prefix, key])
	regions.change_region(&"cabin", &"from_farm")
	await _frames(8)
	var cabin := regions.get_current_instance() as RegionBase
	# So' os moveis: os fixos da casa saem da foto.
	for child in cabin.get_entities().get_children():
		if child is StaticBody2D and not child.is_in_group(&"region_exits"):
			child.free()
	var floor_cell := Vector2i((cabin.get_meta(FurniturePlacer.AREA_META) as Rect2).position / PlacementGrid.CELL)
	var sets := {
		"armarios": [["wardrobe_wood", 0, 0, 0], ["wardrobe_mirror", 2, 0, 0], ["wardrobe_green", 4, 0, 0], ["wardrobe_royal", 6, 0, 0],
			["bookcase_wood", 8, 0, 0], ["china_cabinet", 10, 0, 0], ["dresser_wood", 0, 3, 0], ["dresser_blue", 2, 3, 0], ["nightstand", 4, 3, 0],
			["lamp_floor", 8, 3, 0], ["plant_tall", 9, 3, 0], ["wardrobe_green", 0, 5, 3], ["bookcase_wood", 10, 4, 1], ["wardrobe_wood", 2, 6, 2]],
		"mesas": [["table_wood", 0, 0, 0], ["table_white", 3, 0, 0], ["table_stone", 6, 0, 0], ["desk_wood", 9, 0, 0], ["table_long", 0, 3, 0],
			["table_round", 4, 2, 0], ["coffee_table", 7, 2, 0], ["chair_red", 0, 2, 0], ["chair_red", 2, 2, 0], ["chair_blue", 0, 5, 2],
			["table_white", 11, 2, 1], ["desk_wood", 9, 2, 3], ["bench_red", 7, 1, 0]],
		"camas": [["bed_red", 0, 0, 0], ["bed_cream", 1, 0, 0], ["bed_iron_blue", 2, 0, 0], ["bed_iron_violet", 3, 0, 0], ["bed_leaf", 4, 0, 0],
			["bed_pine", 5, 0, 0], ["bed_gold_star", 6, 0, 0], ["bed_gold_green", 7, 0, 0], ["bed_royal", 8, 0, 0], ["bed_double_blue", 10, 0, 0],
			["bed_canopy_cream", 0, 4, 0], ["bed_canopy_dark", 1, 4, 0], ["bed_cream_stripe", 3, 4, 1], ["bed_royal", 8, 4, 3], ["bed_green", 11, 4, 2]],
		"assentos": [["chair_wood", 0, 0, 0], ["chair_red", 1, 0, 0], ["chair_green", 2, 0, 0], ["chair_blue", 3, 0, 0], ["chair_carved", 4, 0, 0],
			["chair_tall", 5, 0, 0], ["throne", 7, 0, 0], ["armchair_red", 0, 2, 0], ["armchair_blue", 2, 2, 0], ["armchair_green", 4, 2, 0],
			["armchair_cream", 6, 2, 0], ["armchair_wood_green", 8, 2, 0], ["bench_blue", 0, 4, 0], ["bench_red", 3, 4, 0], ["stool_wood", 6, 4, 0],
			["stool_green", 7, 4, 0], ["stool_red", 8, 4, 0], ["stool_blue", 9, 4, 0], ["bench_blue", 11, 2, 1]]}
	for key: String in sets:
		var pieces: Array[Node] = []
		for entry: Array in sets[key]:
			var id := StringName(entry[0])
			var piece := (load("res://scenes/furniture/furniture.tscn") as PackedScene).instantiate() as Furniture
			piece.piece_id = id
			piece.orientation = entry[3]
			piece.position = PlacementGrid.base_of(Rect2i(floor_cell + Vector2i(entry[1], entry[2]), FurnitureCatalog.cells(id, entry[3])))
			cabin.get_entities().add_child(piece)
			pieces.append(piece)
		regions.get_player().global_position = cabin.to_global(Vector2(floor_cell * PlacementGrid.CELL) + Vector2(102, 108))
		await shot.call(key)
		for piece in pieces:
			piece.free()
	regions.change_region(RegionCatalog.FURNITURE_SHOP_ID, &"from_town")
	await shot.call("loja")
	var lena: Npc = null
	for node in get_nodes_in_group(&"npcs"):
		if regions.get_current_instance().is_ancestor_of(node):
			lena = node
	var ui: Node = main.get("_ui")
	ui.call("open_shop_panel", lena.service_title, lena.stock)
	await _frames(5)
	var panel := ui.call("get_shop_panel") as Node
	var number := 1
	for jump: String in ["Camas", "Cadeiras", "Armários", "Mesas"]:
		(panel.find_child("Jump%s" % jump, true, false) as Button).pressed.emit()
		await shot.call("vitrine%d" % number)
		number += 1
	panel.call("close")
	regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _frames(8)
	var x := 400
	for id: StringName in [&"workbench_wood", &"workbench_stone", &"workbench_copper", &"workbench_emerald", &"workbench_obsidian"]:
		var bench := (load("res://scenes/objects/workbench.tscn") as PackedScene).instantiate() as Node2D
		bench.set("item_id", id)
		(regions.get_current_instance() as RegionBase).get_entities().add_child(bench)
		bench.global_position = Vector2(x, 464)
		x += 48
	regions.get_player().global_position = Vector2(496, 484)
	await shot.call("bancadas")


## As pedras de minerio (as do sitio, 1 a 4, e as grandes) e a mira no canteiro.
func _ores(regions: RegionManager, prefix: String) -> void:
	regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _frames(8)
	var farm := regions.get_current_instance() as RegionBase
	var area := Rect2(380, 380, 270, 170)
	for child in farm.get_entities().get_children():
		if child != regions.get_player() and child is Node2D and area.has_point((child as Node2D).position):
			(child as Node2D).hide()
	for j in OreCatalog.ALL.size():
		for i in OreCatalog.VARIANTS:
			var rock := MainQuestYard.ROCK_SCENE.instantiate() as WorldRock
			rock.ore = OreCatalog.ALL[j]
			rock.variant = i + 1
			rock.row = CaveRules.row_for_variant(i + 1)
			rock.position = Vector2([400, 428, 460, 498, 552, 612][i], 424 + j * 52)
			farm.get_entities().add_child(rock)
	regions.get_player().global_position = Vector2(522, 494)
	await _frames(70)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-minerios.png" % prefix)
	var field := farm.get_node("FarmingField")
	for y in 3:
		for x in 5:
			var plot := field.call("add_plot", Vector2i(26 + x, 18 + y), true) as Node
			plot.set("watered", x > 2)
			plot.call("_refresh_visuals")
	regions.get_player().global_position = Vector2(456, 346)
	Input.action_press(&"move_up")
	await _frames(3)
	Input.action_release(&"move_up")
	await _frames(70)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-mira.png" % prefix)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
