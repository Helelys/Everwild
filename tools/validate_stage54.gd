extends SceneTree
## Etapa 54 (2026-12-26): a fazenda em pixel fino (chao, natureza, construcoes,
## lago, paredao, plantas, muda, adubo e irrigadores).
##   godot --headless --path . --script res://tools/validate_stage54.gd

const FINE := "res://art/farm/"
const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FARM_ID, &"default")
	await _physics(6)
	var farm := regions.get_current_instance() as RegionBase
	_check_ground(farm)
	_check_trees(farm)
	_check_nature(farm)
	_check_buildings(farm)
	_check_crops(farm)
	_check_ranch_outside(farm)
	await _check_house(regions)
	await _check_ranch_inside(regions)
	# Todas as regioes ja' foram refeitas (cada uma tem a sua etapa, 55 a 64). Galinheiro e
	# celeiro nao usam fine_art (nao tem natureza) e sao conferidos em _check_ranch_inside.
	var missing: Array[StringName] = []
	for data: RegionData in RegionCatalog.build_all():
		var region := (load(data.scene_path) as PackedScene).instantiate() as RegionBase
		if not region.fine_art and not data.id in [Ranch.COOP, Ranch.BARN]:
			missing.append(data.id)
		region.free()
	_check(missing.is_empty(), "todas as regiões em pixel fino %s" % [missing])
	main.queue_free()
	await _physics(2)
	print("TODOS OS TESTES PASSARAM" if _failures == 0 else "%d TESTES FALHARAM" % _failures)
	quit(mini(_failures, 1))


func _check_ground(farm: RegionBase) -> void:
	var size := farm.get_map_rect().size
	var ok := true
	for layer: String in ["DirtOverlay", "GrassOverlay"]:
		var sprite := farm.get_node(layer) as Sprite2D
		ok = ok and sprite.texture.get_size() * sprite.scale == size
	_check(ok, "terra e grama cobrem o mapa todo, com 2 pixels por pixel do mundo")
	# As trilhas continuam onde estavam: o passo soa como terra ou grama nos mesmos lugares.
	var before := (load("res://assets/environment/grass/farm_grass.png") as Texture2D).get_image()
	var same := 0
	var total := 0
	for y in range(4, int(size.y), 8):
		for x in range(4, int(size.x), 8):
			total += 1
			var grass := StepSurface.at(farm, &"farm", farm.to_global(Vector2(x, y))) == StepSurface.GRASS
			same += int(grass == (before.get_pixel(x, y).a > 0.5))
	_check(float(same) / total > 0.97, "trilhas e clareiras no mesmo lugar (%.1f%%)" % (100.0 * same / total))
	var plot := farm.get_node("FarmingField").call("add_plot", Vector2i(26, 25)) as Node2D
	var soil := plot.get_node("Soil") as Sprite2D
	_check(soil.get_rect().size * soil.scale == Vector2(16, 16), "o canteiro ocupa um quadrado de 16 px")


func _check_trees(farm: RegionBase) -> void:
	var fine := true
	var feet := true
	for season: StringName in [Season.SUMMER, Season.AUTUMN, Season.WINTER, Season.SPRING]:
		SeasonalTrees.apply(farm, season)
		for sprite in _seasonal(farm):
			var original: Texture2D = sprite.get_meta(SeasonalTrees.ORIGINAL_META)
			var base: Vector2 = sprite.get_meta(SeasonalTrees.OFFSET_META)
			var foot := (sprite.offset.y + sprite.texture.get_height() * 0.5) * sprite.scale.y
			feet = feet and absf(base.y + original.get_height() * 0.5 - foot) <= 0.5
			fine = fine and sprite.scale.abs() == FineSprite.SCALE \
				and sprite.texture.resource_path.begins_with("%strees/%s_" % [FINE, season])
	_check(not _seasonal(farm).is_empty() and fine, "nas 4 estações, as árvores da época usam o desenho novo")
	_check(feet, "o pé de cada árvore fica no mesmo lugar ao trocar de estação")


func _check_nature(farm: RegionBase) -> void:
	# Pedras: desenho novo, luz da esquerda e a mesma colisao de antes.
	var ok := true
	var body := true
	for rock in _rocks(farm):
		var sprite := rock.get_node("Sprite") as Sprite2D
		var old := load(WorldRock.TEXTURE_PATH % [rock.row, rock.col]) as Texture2D
		ok = ok and _is_dressed(sprite, 2.0)
		var shape := (rock.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
		body = body and shape.size == WorldRock.base_size(rock.row, old.get_width())
	_check(not _rocks(farm).is_empty() and ok, "as %d pedras da fazenda usam o desenho novo, com a luz da esquerda" % _rocks(farm).size())
	_check(body, "a colisão das pedras não mudou")
	var made := 0
	for row in WorldRock.ROW_COUNTS.size():
		for col in WorldRock.ROW_COUNTS[row]:
			made += int(not FineNature.path_for(WorldRock.TEXTURE_PATH % [row + 1, col + 1]).is_empty())
	_check(made == 32, "as 32 pedras têm desenho novo (%d)" % made)
	_check_ores(farm)
	var plants := 0
	var plants_ok := true
	for child in farm.get_entities().get_children():
		for kind: String in ["Pine_", "Bush_"]:
			if String(child.name).begins_with(kind):
				plants += 1
				plants_ok = plants_ok and _is_dressed(child.get_node("Sprite") as Sprite2D, 0.0)
	_check(plants > 40 and plants_ok, "pinheiros e arbustos usam o desenho novo (%d)" % plants)
	var tree := MainQuestYard.tree_of(farm)
	var stages := true
	for stage in 6:
		MainQuestYard.show_tree(tree, stage)
		var sprite := tree.get_node("Sprite") as Sprite2D
		stages = stages and _is_dressed(sprite, 2.0) and sprite.texture.resource_path.ends_with("tree_%d.png" % stage)
	MainQuestYard.show_tree(tree, MainQuestYard.tree_stage())
	_check(stages, "a árvore de pedra tem as 6 fases no desenho novo")


## Minerios do Guardiao de Pedra e a mira do canteiro.
func _check_ores(farm: RegionBase) -> void:
	var dressed := true
	var body := true
	for ore: StringName in OreCatalog.ALL:
		for variant in range(1, OreCatalog.VARIANTS + 1):
			var rock := MainQuestYard.ROCK_SCENE.instantiate() as WorldRock
			rock.ore = ore
			rock.variant = variant
			rock.row = CaveRules.row_for_variant(variant)
			farm.get_entities().add_child(rock)
			dressed = dressed and _is_dressed(rock.get_node("Sprite") as Sprite2D, 2.0)
			var old := load(OreCatalog.texture_path(ore, variant)) as Texture2D
			var shape := (rock.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
			body = body and shape.size == WorldRock.base_size(rock.row, old.get_width())
			rock.free()
	_check(dressed, "as 18 pedras de minério usam o desenho novo na fazenda")
	_check(body, "a colisão das pedras de minério não mudou")
	var cursor := farm.get_node("FarmingField/Cursor") as Sprite2D
	_check(cursor.texture.resource_path.begins_with(FINE) and cursor.scale == FineSprite.SCALE \
		and cursor.texture.get_size() * cursor.scale == Vector2(18, 18), "a mira do canteiro usa o desenho novo e abraça a casa")


func _check_buildings(farm: RegionBase) -> void:
	var entities := farm.get_entities()
	var house := entities.get_node("Cabin") as HouseExterior
	var house_ok := true
	for level in HouseExterior.LEVEL_ART.size():
		GameState.set_house_level(level)
		house.refresh_house()
		var sprite := house.get_node("Sprite") as Sprite2D
		var box := (house.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
		house_ok = house_ok and _is_dressed(sprite, 0.0) and house.get_shown_level() == level \
			and sprite.texture.resource_path.get_file() == HouseExterior.LEVEL_ART[level].get_file() \
			and box.size == HouseExterior.LEVEL_BODY[level]
	GameState.set_house_level(0)
	house.refresh_house()
	_check(house_ok, "a casa tem desenho novo nos 3 níveis, com a mesma colisão")
	_check(_is_dressed(entities.get_node("Well/Sprite") as Sprite2D, 0.0) and _is_dressed(entities.get_node("SellBox/Sprite") as Sprite2D, 2.0),
		"poço e caixa de venda usam o desenho novo")
	var cliffs := farm.get_node("Cliffs") as TileMapLayer
	var wall := farm.get_node("CliffsOverlay") as Sprite2D
	_check(wall.texture.get_size() * wall.scale == farm.get_map_rect().size and not cliffs.visible, "o paredão novo cobre o mapa todo")
	# O paredao antigo ficou escondido, mas continua barrando o jogador.
	var query := PhysicsPointQueryParameters2D.new()
	query.collision_mask = 1
	var solid := true
	var image := wall.texture.get_image()
	var drawn := 0
	for cell in cliffs.get_used_cells():
		query.position = farm.to_global(cliffs.map_to_local(cell))
		solid = solid and not farm.get_world_2d().direct_space_state.intersect_point(query).is_empty()
		drawn += int(image.get_pixelv(Vector2i(cliffs.map_to_local(cell) * 2.0)).a > 0.9)
	_check(solid, "o paredão continua sólido em todas as células")
	_check(float(drawn) / cliffs.get_used_cells().size() > 0.9, "há pedra desenhada onde ele é sólido (%d de %d)" % [drawn, cliffs.get_used_cells().size()])
	var water := farm.get_node("Pond/Water") as AnimatedSprite2D
	var frames := water.sprite_frames
	var pond_ok := frames.get_frame_count(&"default") == 5 and water.scale == FineSprite.SCALE
	for i in frames.get_frame_count(&"default"):
		pond_ok = pond_ok and frames.get_frame_texture(&"default", i).resource_path.begins_with(FINE)
	_check(pond_ok, "o lago tem os 5 quadros no desenho novo")
	var totem := FarmTotem.new()
	var post := totem.get_node("Sprite") as Sprite2D
	_check(post.texture.get_size() * post.scale == Vector2(16, 32), "o totem novo ocupa o mesmo espaço do antigo")
	totem.free()


func _check_crops(farm: RegionBase) -> void:
	var plot := farm.get_node("FarmingField").call("add_plot", Vector2i(27, 25)) as Node2D
	var crop := plot.get_node("Crop") as Sprite2D
	var ok := true
	var foot := true
	var drawn := true
	for id: StringName in CropData.ids():
		plot.set("crop_id", id)
		plot.set("state", 3)
		var pictures := {}
		for stage: int in [CropData.Stage.SEED, CropData.Stage.GROWING, CropData.Stage.MATURE]:
			plot.set("growth_stage", stage)
			plot.call("_refresh_visuals")
			ok = ok and crop.visible and crop.texture.resource_path == FINE + "crops/%s_stages.png" % id \
				and crop.texture.get_size() == Vector2(120, 56) and crop.scale == FineSprite.SCALE and crop.frame == stage
			foot = foot and crop.position.y + crop.get_rect().end.y * crop.scale.y == 8.0
			var picture := crop.texture.get_image().get_region(Rect2i(stage * 40, 0, 40, 56))
			drawn = drawn and picture.get_used_rect().get_area() > 100
			pictures[picture.get_data()] = true
		drawn = drawn and pictures.size() == 3
	_check(ok, "as 12 culturas usam o desenho novo nas 3 fases")
	var field := farm.get_node("FarmingField")
	for cell: Vector2i in [Vector2i(28, 27), Vector2i(29, 24), Vector2i(28, 26), Vector2i(28, 25)]:
		field.call("add_plot", cell)
	var sorted_rows := true
	var last := -INF
	for child in field.get_children():
		if child.is_in_group(&"plots"):
			sorted_rows = sorted_rows and (child as Node2D).position.y >= last
			last = (child as Node2D).position.y
	_check(sorted_rows, "a fileira de baixo é desenhada por cima, em qualquer ordem de arar")
	_check(foot, "cada planta termina na beirada de baixo do canteiro")
	_check(drawn, "cada fase de cada cultura tem um desenho próprio")
	plot.call("wither")
	_check(crop.texture.resource_path == FINE + "crops/withered.png" and crop.hframes == 1, "a planta seca usa o desenho novo")
	plot.call("clear_withered")
	plot.call("fertilize", &"fertilizer")
	var grains := plot.get_node("Fertilizer") as Sprite2D
	_check(grains.get_rect().size * grains.scale == Vector2(16, 16), "o adubo cobre um canteiro")
	var tools_ok := true
	var ghost := Sprite2D.new()
	for id: StringName in [PlaceableCatalog.TREE_SEED] + Array(Sprinkler.IDS):
		PlaceableCatalog.dress_sprite(ghost, id)
		tools_ok = tools_ok and ghost.texture.resource_path.begins_with(FINE) and ghost.scale == FineSprite.SCALE \
			and ghost.get_rect().end.y == 0.0
	_check(tools_ok, "muda e irrigadores usam o desenho novo no chão")
	var chests_ok := true
	for id: StringName in PlaceableCatalog.ids():
		if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_CHEST:
			PlaceableCatalog.dress_sprite(ghost, id)
			chests_ok = chests_ok and ghost.texture.resource_path.begins_with(FINE) and ghost.hframes == 2 \
				and ghost.scale == FineSprite.SCALE and ghost.get_rect().end.y == 0.0
	_check(chests_ok, "os 5 baús usam o desenho novo, fechados e abertos")
	PlaceableCatalog.dress_sprite(ghost, &"path_stone_1")
	_check(ghost.scale == Vector2.ONE, "a prévia volta ao tamanho normal ao trocar para um caminho")
	ghost.free()


## Galinheiro e celeiro por fora: obra, pronto e a previa da planta.
func _check_ranch_outside(farm: RegionBase) -> void:
	var ok := true
	var ghost := Sprite2D.new()
	for house: StringName in [Ranch.COOP, Ranch.BARN]:
		var building := (load("res://scenes/%s/%s.tscn" % [house, house]) as PackedScene).instantiate() as RanchBuilding
		farm.get_entities().add_child(building)
		var sprite := building.get_node("Sprite") as Sprite2D
		for picture: Texture2D in [building.site_texture, building.built_texture]:
			sprite.texture = picture
			sprite.offset = Vector2(0, 2.0 - picture.get_height() * 0.5)
			ok = ok and _is_dressed(sprite, 1.0)
		building.refresh()
		ok = ok and _is_dressed(sprite, 1.0)
		PlaceableCatalog.dress_sprite(ghost, Ranch.plan_item(house))
		ok = ok and _is_dressed(ghost, 1.0 - RanchYard.FRONT.y)
		building.free()
	ghost.free()
	_check(ok, "galinheiro e celeiro: obra, prédio e prévia no desenho novo, no mesmo lugar")


func _check_house(regions: RegionManager) -> void:
	GameState.set_house_level(2)
	regions.change_region(&"cabin", &"from_farm")
	await _physics(6)
	var house := regions.get_current_instance() as RegionBase
	var rooms: Array[Node] = [house.get_node("RoomArt")]
	rooms.append_array(house.get_node(CabinInterior.WING_NODE).get_children())
	var rooms_ok := rooms.size() == 3
	for room: Sprite2D in rooms:
		rooms_ok = rooms_ok and room.scale == FineSprite.SCALE and room.texture.get_height() == 384
	_check(rooms_ok, "sala, quarto e cozinha no desenho novo")
	var old: Array[String] = []
	var count := 0
	for child in house.get_entities().get_children():
		var sprite := child.get_node_or_null("Sprite") as Sprite2D
		if sprite == null or sprite.texture == null or child.is_in_group(&"region_exits"):
			continue
		count += 1
		if not sprite.texture.resource_path.begins_with(FINE) or sprite.scale != FineSprite.SCALE:
			old.append(String(child.name))
	_check(count >= 15 and old.is_empty(), "os %d móveis da casa usam o desenho novo %s" % [count, old])
	var ghost := Sprite2D.new()
	Furniture.dress_sprite(ghost, &"bed_blue_diamond", 1)
	_check(ghost.scale == FineSprite.SCALE and ghost.get_rect().end.y == 0.0, "o móvel girado fica com a base no chão")
	var wrong: Array[String] = []
	for id in FurnitureCatalog.ids():
		Furniture.dress_sprite(ghost, id, 0)
		var front := FurnitureCatalog.front_texture(id)
		if not ghost.texture.resource_path.begins_with(FINE) or ghost.texture.get_width() % 3 != 0 \
				or front.get_height() > ghost.texture.get_height() or ItemData.icon(id).get_size() != Vector2(32, 32):
			wrong.append(id)
	for id: StringName in [&"workbench_wood", &"workbench_stone", &"workbench_copper", &"workbench_emerald", &"workbench_obsidian"]:
		PlaceableCatalog.dress_sprite(ghost, id)
		if not ghost.texture.resource_path.begins_with(FINE) or ghost.scale != FineSprite.SCALE:
			wrong.append(id)
	_check(wrong.is_empty(), "os 52 móveis da loja e as 5 bancadas no desenho novo %s" % [wrong])
	ghost.free()
	GameState.set_house_level(0)


func _check_ranch_inside(regions: RegionManager) -> void:
	for house: StringName in [Ranch.COOP, Ranch.BARN]:
		regions.change_region(house, &"from_farm")
		await _physics(6)
		var room := regions.get_current_instance() as RegionBase
		var art := room.get_node("RoomArt") as Sprite2D
		var day := art.texture.get_size() * art.scale
		var config := Ranch.config(house)
		_check(day == room.get_map_rect().size and config.night_art.get_size() == config.day_art.get_size() \
			and config.day_art.resource_path.begins_with(FINE) and config.night_art.resource_path.begins_with(FINE),
			"%s: sala de dia e de noite no desenho novo, do tamanho do chão" % house)
		var spot := room.get_node("Entities/Products") as ProductSpot
		spot.show_products(config.slots)
		var ok := true
		for child in room.get_entities().get_children():
			var sprite := child.get_node_or_null("Sprite") as Sprite2D
			if sprite != null and not child.is_in_group(&"region_exits"):
				ok = ok and _is_dressed(sprite, 1.0)
		for item: Node in spot.get_children():
			if String(item.name).begins_with("Product"):
				ok = ok and (item as Sprite2D).scale == FineSprite.SCALE and (item as Sprite2D).texture.resource_path.begins_with(FINE)
		_check(ok, "%s: cochos, fenos e produtos no desenho novo" % house)
		spot.show_products(0)


## Desenho novo, pe' em `bottom` (px do mundo) e sem espelhar a luz.
func _is_dressed(sprite: Sprite2D, bottom: float) -> bool:
	var foot := (sprite.offset.y + sprite.texture.get_height() * 0.5) * sprite.scale.y
	return sprite.texture.resource_path.begins_with(FINE) and sprite.scale.abs() == FineSprite.SCALE \
		and sprite.global_scale.x > 0.0 and absf(foot - bottom) <= 0.5


func _rocks(region: RegionBase) -> Array[WorldRock]:
	var out: Array[WorldRock] = []
	for child in region.get_entities().get_children():
		if child is WorldRock and (child as WorldRock).ore == &"":
			out.append(child as WorldRock)
	return out


func _seasonal(region: Node) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for node in region.find_children("*", "Sprite2D", true, false):
		if node.has_meta(SeasonalTrees.ORIGINAL_META):
			out.append(node as Sprite2D)
	return out


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
