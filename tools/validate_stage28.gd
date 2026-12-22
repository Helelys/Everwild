extends SceneTree
## Validacao da caverna (2026-12-21): regras dos minerios por andar, paradas
## do elevador, luz por andar, gerador procedural (andares sempre diferentes,
## tudo alcancavel, uma chave por andar) e o jogo: entrar, escada trancada,
## chave, subir, sair, elevador, minerio caindo e o topo.
## Uso: godot --headless --path . --script res://tools/validate_stage28.gd

const CONFIG := preload("res://assets/data/cave.tres")
const Mountain := preload("res://tools/generate_mountain.gd")
const GATHERING := preload("res://assets/data/gathering.tres")
const ItemData := preload("res://scripts/inventory/item_data.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_rules()
	_check_layouts()
	_check_ore_rock()
	await _check_in_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_rules() -> void:
	var c := CONFIG
	var copper: Array[StringName] = [OreCatalog.COPPER]
	var emerald: Array[StringName] = [OreCatalog.EMERALD]
	var obsidian: Array[StringName] = [OreCatalog.OBSIDIAN]
	var none: Array[StringName] = []
	var ok := true
	for f in range(1, 6):
		ok = ok and CaveRules.ores_for(f, c) == none
	_check(ok, "andares 1-5: so' pedra")
	ok = true
	for f in range(6, 16):
		ok = ok and CaveRules.ores_for(f, c) == copper
	_check(ok and CaveRules.variants_for(6, c) == [1, 2, 3, 4] and CaveRules.variants_for(9, c) == [1, 2, 3, 4],
		"andares 6-9: cobre pequeno e medio")
	_check(CaveRules.variants_for(10, c) == [1, 2, 3, 4, 5, 6] and CaveRules.variants_for(15, c) == [1, 2, 3, 4, 5, 6],
		"andares 10-15: tambem cobre grande e gigante")
	ok = true
	for f in range(16, 21):
		ok = ok and CaveRules.ores_for(f, c) == none
	for f in range(21, 31):
		ok = ok and CaveRules.ores_for(f, c) == emerald
	_check(ok and CaveRules.variants_for(24, c).size() == 4 and CaveRules.variants_for(25, c).size() == 6,
		"esmeraldite: 16-20 so' pedra, 21-24 pequenas/medias, 25-30 grandes/gigantes")
	ok = true
	for f in range(31, 36):
		ok = ok and CaveRules.ores_for(f, c) == none
	for f in range(36, 46):
		ok = ok and CaveRules.ores_for(f, c) == obsidian
	_check(ok and CaveRules.variants_for(39, c).size() == 4 and CaveRules.variants_for(40, c).size() == 6,
		"obsidianita: 31-35 so' pedra, 36-39 pequenas/medias, 40-45 grandes/gigantes")
	ok = true
	for f in range(46, 51):
		ok = ok and CaveRules.ores_for(f, c).size() == 3 and CaveRules.variants_for(f, c).size() == 6
	_check(ok, "andares 46-50: os tres minerios misturados")
	_check(CaveRules.row_for_variant(1) == 2 and CaveRules.row_for_variant(4) == 3 and CaveRules.row_for_variant(5) == 4 \
		and CaveRules.row_for_variant(6) == 5, "minerio grande e gigante quebram como rochedos (picareta maxima)")
	_check(CaveRules.elevator_stops(0, c) == [1] and CaveRules.elevator_stops(4, c) == [1], "elevador: so' o andar 1 no comeco")
	_check(CaveRules.elevator_stops(25, c) == [1, 5, 10, 15, 20, 25], "elevador: visitou o 25 -> 1, 5, 10, 15, 20, 25")
	_check(CaveRules.elevator_stops(50, c).size() == 11 and CaveRules.elevator_stops(99, c).back() == 50,
		"elevador: ate' o topo (andar 50)")
	var lum := func(col: Color) -> float: return col.get_luminance()
	var rising := true
	for f in range(1, 50):
		rising = rising and lum.call(CaveRules.tint_for(f + 1, c)) > lum.call(CaveRules.tint_for(f, c))
	_check(rising and lum.call(CaveRules.tint_for(1, c)) < 0.2, "andar 1 bem escuro; clareia a cada andar ate' o topo")
	_check(CaveRules.is_top(50, c) and not CaveRules.is_top(49, c), "andar 50 e' o topo")


func _check_layouts() -> void:
	var start := Time.get_ticks_msec()
	var sizes_ok := true
	var reach_ok := true
	var key_ok := true
	var ore_ok := true
	var walls_ok := true
	var big_ore_seen := false
	var stones_only_ok := true
	var different := true
	var count := 0
	for f in range(1, CONFIG.floors + 1):
		var a := CaveLayout.generate(f, 1000 + f, CONFIG)
		var b := CaveLayout.generate(f, 5000 + f, CONFIG)
		count += 2
		different = different and a["open"] != b["open"]
		for layout: Dictionary in [a, b]:
			var size: Vector2i = layout["size"]
			sizes_ok = sizes_ok and size.x >= CONFIG.min_size.x and size.y >= CONFIG.min_size.y \
				and size.x <= CONFIG.max_size.x and size.y <= CONFIG.max_size.y
			var hard := {}
			for key: Vector2i in layout["blocked"]:
				hard[key] = true
			var keys := 0
			for rock: Dictionary in layout["rocks"]:
				if int(rock["row"]) >= 4:
					for cell: Vector2i in rock["cells"]:
						hard[cell] = true
				if bool(rock["key"]):
					keys += 1
					key_ok = key_ok and int(rock["row"]) in [2, 3]
				var ore := StringName(rock["ore"])
				if ore != &"":
					ore_ok = ore_ok and ore in CaveRules.ores_for(f, CONFIG) \
						and int(rock["variant"]) in CaveRules.variants_for(f, CONFIG)
					big_ore_seen = big_ore_seen or (f >= 10 and f <= 15 and int(rock["variant"]) >= 5)
				elif f <= 5:
					pass
				if f <= 5 and ore != &"":
					stones_only_ok = false
			key_ok = key_ok and keys == 1
			var spawn_cell := CaveLayout.cell_of(layout["spawn"])
			var seen := _flood(layout, spawn_cell, hard)
			var exit_cell := CaveLayout.cell_of(layout["exit"] + Vector2(0, 4))
			var all := seen.has(exit_cell)
			for y in size.y:
				for x in size.x:
					var cell := Vector2i(x, y)
					if CaveLayout.is_open(layout, cell) and not hard.has(cell) and not seen.has(cell):
						all = false
			for rock: Dictionary in layout["rocks"]:
				if bool(rock["key"]):
					var near := false
					for cell: Vector2i in rock["cells"]:
						for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
							near = near or seen.has(cell + d)
					all = all and near
			reach_ok = reach_ok and all
			for wall: Dictionary in layout["walls"]:
				var pos: Vector2 = wall["pos"]
				walls_ok = walls_ok and pos.y > 0.0 and pos.y <= size.y * 16 + 60 and pos.x >= -40.0 \
					and pos.x <= size.x * 16 + 40
	var ms := Time.get_ticks_msec() - start
	_check(sizes_ok, "andares no tamanho configurado (%d andares gerados)" % count)
	_check(different, "mesmo andar com outra semente sai diferente")
	_check(reach_ok, "todo o chao, a saida e a pedra da chave alcancaveis sem quebrar rochedos")
	_check(key_ok, "uma chave por andar, numa pedra pequena ou media")
	_check(ore_ok and stones_only_ok, "minerios so' nos andares e tamanhos da regra")
	_check(big_ore_seen, "cobre grande/gigante aparece nos andares 10-15")
	_check(walls_ok, "pecas de parede dentro do mapa")
	_check(ms / count < 250, "gerar um andar leva %d ms em media" % (ms / count))


func _check_ore_rock() -> void:
	var rock := (load("res://scenes/world/props/rock.tscn") as PackedScene).instantiate() as WorldRock
	rock.row = CaveRules.row_for_variant(6)
	rock.ore = OreCatalog.EMERALD
	rock.variant = 6
	root.add_child(rock)
	var sprite := rock.get_node("Sprite") as Sprite2D
	_check(sprite.texture.resource_path == OreCatalog.texture_path(OreCatalog.EMERALD, 6), "pedra de minerio usa a imagem do minerio")
	_check(Gathering.is_unbreakable(rock, GATHERING) and Gathering.drop_item(rock, Gathering.KIND_STONE) == ItemData.EMERALD_ORE \
		and Gathering.roll_drop_count(rock, GATHERING, RandomNumberGenerator.new()) == GATHERING.ore_giant_drop,
		"esmeralda gigante: so' picareta maxima, solta esmeralda")
	rock.row = 2
	rock.variant = 1
	_check(not Gathering.is_unbreakable(rock, GATHERING) and Gathering.roll_drop_count(rock, GATHERING,
		RandomNumberGenerator.new()) == GATHERING.ore_small_drop, "minerio pequeno quebra com qualquer picareta")
	rock.free()


func _check_in_game() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	GameState.reset_progress()
	PlayerProfile.reset()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var ui: Node = main.get_node("GameUI")
	regions.change_region(RegionCatalog.MOUNTAIN_ID, &"default")
	await _physics(4)
	var entrance := regions.get_current_instance().get_node("Entities/CaveEntrance") as CaveEntrance
	entrance.interact()
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	_check(regions.get_current_region_id() == RegionCatalog.CAVE_ID and GameState.get_cave_floor() == 1,
		"primeira entrada: direto no andar 1 (sem elevador)")
	var cave := regions.get_current_instance() as CaveFloor
	var player := regions.get_player() as Player
	_check(cave.get_floor() == 1 and player.global_position.distance_to(cave.get_layout()["spawn"]) < 4.0,
		"jogador surge na escada de chegada")
	var tint := (main.get_node("DayTint") as CanvasModulate).color
	_check(tint.is_equal_approx(CaveRules.tint_for(1, CONFIG)), "andar 1 escuro (luz do mundo)")
	var light: PointLight2D = main.get_cave_light()
	_check(light != null and light.enabled and light.get_parent() == player, "halo de luz no jogador")
	var walls := cave.get_node("Walls") as TileMapLayer
	_check(walls.get_used_cells().size() > 100 and walls.tile_set.get_physics_layers_count() > 0, "rocha macica com colisao")
	# Escada trancada.
	var messages: Array[String] = []
	cave.message.connect(func(t: String) -> void: messages.append(t))
	cave.get_up_stairs().interact()
	await _physics(2)
	_check(GameState.get_cave_floor() == 1 and messages.back() == CaveFloor.LOCKED_TEXT and cave.get_up_stairs().locked,
		"sem a chave a escada nao abre")
	# Quebrar a pedra da chave solta a chave; pegar destranca.
	var key_rock := cave.get_key_rock()
	_check(key_rock != null and int(key_rock.row) in [2, 3], "uma pedra quebravel guarda a chave")
	main._break_gatherable(key_rock, Gathering.KIND_STONE)
	await _physics(2)
	var key := cave.get_entities().get_node_or_null("Key") as CaveKey
	_check(key != null, "a chave pula da pedra quebrada")
	if key != null:
		key.pick()
	_check(cave.has_key() and not cave.get_up_stairs().locked and messages.back() == CaveFloor.KEY_TEXT,
		"pegar a chave destranca a escada")
	var first_open: PackedByteArray = cave.get_layout()["open"]
	cave.get_up_stairs().interact()
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	_check(GameState.get_cave_floor() == 2 and cave.get_floor() == 2 and GameState.get_cave_best_floor() == 2,
		"subir leva ao andar 2")
	_check(cave.get_layout()["open"] != first_open and cave.get_up_stairs().locked, "andar novo, com a escada trancada de novo")
	_check(regions.get_player().global_position.distance_to(cave.get_layout()["spawn"]) < 4.0, "chega na escada do andar 2")
	_check((main.get_node("DayTint") as CanvasModulate).color.get_luminance() > tint.get_luminance(), "andar 2 um pouco mais claro")
	# Minerio no andar 7: cobre cai no chao.
	main.enter_cave(7)
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	var ore_rock: WorldRock = null
	for child in cave.get_entities().get_children():
		if child is WorldRock and (child as WorldRock).ore != &"" and (child as WorldRock).row <= 3:
			ore_rock = child
	_check(ore_rock != null and ore_rock.ore == OreCatalog.COPPER, "andar 7 tem pedras de cobre")
	if ore_rock != null:
		main._break_gatherable(ore_rock, Gathering.KIND_STONE)
		await _physics(2)
		var copper := 0
		for child in cave.get_entities().get_children():
			if child is ItemDrop and String(child.name).begins_with("Drop_") and child.get("item_id") == ItemData.COPPER_ORE:
				copper += 1
		_check(copper >= 1, "quebrar cobre solta minerio de cobre (%d)" % copper)
	# Sair pela escada de chegada.
	cave.get_down_stairs().interact()
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	_check(regions.get_current_region_id() == RegionCatalog.MOUNTAIN_ID, "escada de chegada volta para a montanha")
	_check(regions.get_player().global_position.distance_to(Mountain.FROM_CAVE_SPAWN) < 4.0, "sai na frente da caverna")
	_check(not main.get_cave_light().enabled, "fora da caverna o halo apaga")
	# Elevador depois do andar 25.
	GameState.set_cave_floor(25)
	entrance.interact()
	await _physics(2)
	var panel: Control = ui.get_elevator_panel()
	_check(ui.is_elevator_panel_open() and panel.get_stops() == [1, 5, 10, 15, 20, 25], "elevador abre com as paradas 1..25")
	panel.choose(20)
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	_check(regions.get_current_region_id() == RegionCatalog.CAVE_ID and cave.get_floor() == 20 and not ui.is_elevator_panel_open(),
		"elevador leva direto ao andar 20")
	# Topo.
	main.enter_cave(50)
	await _until(func() -> bool: return not main.is_cave_moving(), 4.0)
	cave.get_up_stairs().locked = false
	cave.get_up_stairs().interact()
	await _physics(2)
	_check(cave.get_floor() == 50 and messages.back() == CaveFloor.TOP_TEXT, "andar 50: a escada do topo ainda esta' fechada")
	main.queue_free()
	await process_frame


func _flood(layout: Dictionary, from: Vector2i, blocked: Dictionary) -> Dictionary:
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	var next := 0
	while next < queue.size():
		var cell := queue[next]
		next += 1
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n := cell + d
			if seen.has(n) or blocked.has(n) or not CaveLayout.is_open(layout, n):
				continue
			seen[n] = true
			queue.append(n)
	return seen


func _until(condition: Callable, timeout: float) -> void:
	var limit := Time.get_ticks_msec() + int(timeout * 1000.0)
	await _physics(2)
	while not bool(condition.call()) and Time.get_ticks_msec() < limit:
		await physics_frame
	await _physics(2)


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
