extends SceneTree
## Validacao da praia (2026-12-22): catalogo e encontros de Agua, mapa
## (coqueiros, mar, saidas, placa), a estrada sul da vila e a trilha leste da
## floresta, os cocos (1/4 por dia, um por coqueiro), o coco devolvendo
## energia, o botao direito do mouse fazendo o mesmo que F e nada quebrando
## fora da fazenda (so' na caverna).
## Uso: godot --headless --path . --script res://tools/validate_stage31.gd

const Beach := preload("res://tools/generate_beach.gd")
const Town := preload("res://tools/generate_town.gd")
const CliffArt := preload("res://tools/cliff_art.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	CropQuality.fixed_roll = 1.0  # colheita sempre normal
	_check_catalog()
	_check_maps()
	_check_coconut_rules()
	await _check_in_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	var data: RegionData = null
	for region: RegionData in RegionCatalog.build_all():
		if region.id == RegionCatalog.BEACH_ID:
			data = region
	_check(data != null and ResourceLoader.exists(data.scene_path), "praia no catálogo, com cena")
	var config := RegionCatalog.get_encounter_config(RegionCatalog.BEACH_ID)
	var all_water := config != null and not config.daytime_entries.is_empty() and not config.nighttime_entries.is_empty()
	var ids := {}
	for entry: Dictionary in config.daytime_entries + config.nighttime_entries:
		var monster := MonsterCatalog.get_monster(entry.monster_id)
		ids[entry.monster_id] = true
		all_water = all_water and monster != null and (monster.element == MonsterData.Element.WATER \
			or monster.secondary_element == MonsterData.Element.WATER)
	_check(all_water, "na praia só aparecem Lumons de Água")
	_check(not ids.has(MonsterCatalog.THALASSOR_ID) and ids.has(MonsterCatalog.NYMBRYALIS_ID) and ids.has(MonsterCatalog.MYRTHALIS_ID),
		"Nymbryalis e Myrthalis aparecem na praia (o Thalassor só na gruta)")
	_check(_sum(config.daytime_entries) == 100 and _sum(config.nighttime_entries) == 100, "pesos de dia e de noite somam 100")
	var bag := ItemData.ITEMS.get(ItemData.COCONUT, {}) as Dictionary
	_check(ItemData.is_usable(ItemData.COCONUT) and ItemData.energy_amount(ItemData.COCONUT) > 0 \
		and ItemData.icon(ItemData.COCONUT) != null and not bag.is_empty(), "item Coco: usável, devolve energia, com ícone")
	var left_click := false
	for event in InputMap.action_get_events(&"use_tool"):
		left_click = left_click or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
	_check(left_click, "botão esquerdo do mouse também é a ação de ferramenta (como F)")


func _check_maps() -> void:
	var beach := (load(RegionCatalog.BEACH_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	_check(beach.get_map_rect().size == Vector2(Beach.SIZE * 16), "praia com 70x44 tiles")
	var palms := 0
	var with_coconuts := 0
	var ids := {}
	for node in beach.get_node("Entities").get_children():
		if node is CoconutPalm:
			palms += 1
			ids[(node as CoconutPalm).palm_id] = true
			with_coconuts += int((node as CoconutPalm).has_coconuts)
			if (node as Node2D).position.y > Beach.SEA_TOP_Y - 8:
				_check(false, "coqueiro dentro do mar: %s" % node.name)
	_check(palms >= 30, "muitos coqueiros na areia (%d)" % palms)
	_check(ids.size() == palms, "cada coqueiro com o seu id")
	_check(with_coconuts > 0 and with_coconuts < palms, "alguns coqueiros tem cocos (%d de %d)" % [with_coconuts, palms])
	var sea := beach.get_node_or_null("Sea") as AnimatedSprite2D
	_check(sea != null and sea.sprite_frames.get_frame_count(&"default") >= Beach.SEA_FRAMES, "mar animado (espuma na beira)")
	var to_town := beach.get_node_or_null("Entities/ExitToTown")
	var to_forest := beach.get_node_or_null("Entities/ExitToForest")
	_check(to_town != null and to_town.get("target_region") == RegionCatalog.TOWN_ID and to_town.get("target_spawn") == &"from_beach",
		"praia: saída norte volta para a vila")
	_check(to_forest != null and to_forest.get("target_region") == RegionCatalog.FOREST_ID \
		and to_forest.get("target_spawn") == &"from_beach", "praia: saída oeste vai para a floresta")
	_check(beach.has_spawn(&"from_town") and beach.has_spawn(&"from_forest"), "praia: chegadas da vila e da floresta")
	var sign_node := beach.get_node_or_null("Entities/CemeterySign") as NoticeSign
	_check(sign_node != null and sign_node.text.contains("Cemitério"), "placa do cemitério na trilha leste")
	var grass := beach.get_node_or_null("GrassEncounters") as GrassEncounter
	_check(grass != null and grass.region_id == RegionCatalog.BEACH_ID and grass.patch_cells.size() > 60,
		"encontros da praia nas poças (%d células)" % (grass.patch_cells.size() if grass != null else 0))
	_check(beach.get_node_or_null("TallGrass") == null, "a praia não tem mais capim alto")
	var puddles := beach.get_node("Puddles").get_children()
	_check(puddles.size() == Beach.PUDDLES.size() and puddles.all(func(p: Node) -> bool: return p is Puddle),
		"%d poças d'água na areia" % puddles.size())
	var in_water := true
	for cell: Vector2 in grass.patch_cells:
		var px := cell * 16.0 + Vector2(8, 8)
		var inside := false
		for p: Puddle in puddles:
			var local := p.transform.affine_inverse() * px
			var img := p.texture.get_image()
			inside = inside or (local.x >= 0 and local.y >= 0 and local.x < img.get_width() and local.y < img.get_height() \
				and img.get_pixel(int(local.x), int(local.y)).a > 0.5)
		in_water = in_water and inside
	_check(in_water, "toda célula de encontro é água de uma poça")
	_check(not grass.draw_front_fringe and grass.rustle_sounds.is_empty(), "na poça: sem folhas nos pes nem farfalhar")
	var crossing := true
	for node in beach.get_node("Entities").get_children():
		if node is CollisionObject2D and not String(node.name).begins_with("Exit") and node.name != &"Bounds":
			for p: Puddle in puddles:
				if Rect2(p.position, p.world_size()).grow(4).has_point((node as Node2D).position):
					crossing = false
	_check(crossing, "nada sólido dentro das poças (o jogador passa por cima)")
	var sea_img := (sea.sprite_frames.get_frame_texture(&"default", 0)).get_image()
	var top_clear := 0
	for x in sea_img.get_width():
		top_clear += int(sea_img.get_pixel(x, 0).a < 0.5)
	_check(top_clear > sea_img.get_width() / 4, "beira do mar recortada pela espuma (sem faixa reta de cor)")
	beach.free()

	var town := (load(RegionCatalog.TOWN_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	var cliffs := town.get_node("Cliffs") as TileMapLayer
	var open := true
	for x in range(30, 34):
		open = open and cliffs.get_cell_source_id(Vector2i(x, Town.SIZE.y - 1)) == -1
	_check(open and cliffs.get_cell_source_id(Vector2i(29, Town.SIZE.y - 1)) != -1, "paredão sul da vila aberto nas colunas 30..33")
	var town_exit := town.get_node_or_null("Entities/ExitToBeach")
	_check(town_exit != null and town_exit.get("target_region") == RegionCatalog.BEACH_ID and town.has_spawn(&"from_beach"),
		"vila: saída sul para a praia e chegada de volta")
	town.free()

	var forest := (load(RegionCatalog.FOREST_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	var forest_exit := forest.get_node_or_null("Entities/ExitToBeach")
	_check(forest_exit != null and forest_exit.get("target_region") == RegionCatalog.BEACH_ID and forest.has_spawn(&"from_beach"),
		"floresta: saída leste para a praia e chegada de volta")
	var blocked := 0
	for node in forest.get_node("Entities").get_children():
		if node is StaticBody2D and not String(node.name).begins_with("Exit") \
				and Rect2(Vector2(Beach.FOREST_TRAIL.position * 16), Vector2(Beach.FOREST_TRAIL.size * 16)).has_point((node as Node2D).position):
			blocked += 1
	_check(blocked == 0, "nenhuma árvore na trilha leste da floresta")
	forest.free()


func _check_coconut_rules() -> void:
	GameState.reset_progress()
	var palm := CoconutPalm.new()
	palm.palm_id = &"teste"
	var hits := 0
	for day in range(1, 801):
		hits += int(palm.has_coconut(day))
	_check(hits > 140 and hits < 260, "coco em ~1/4 dos dias (%d de 800)" % hits)
	var day := 1
	while not palm.has_coconut(day):
		day += 1
	_check(palm.has_coconut(day) == palm.has_coconut(day), "o sorteio do dia não muda ao tentar de novo")
	_check(palm.harvest(day) and not palm.has_coconut(day), "colhido, só no dia seguinte")
	palm.has_coconuts = false
	_check(not palm.has_coconut(day + 1) and not palm.harvest(day + 1), "coqueiro sem cocos nunca dá coco")
	palm.free()
	GameState.reset_progress()


func _check_in_game() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	PlayerProfile.reset()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var inventory := main.get("_inventory") as Inventory

	# Vila -> praia pela estrada sul, e de volta.
	regions.change_region(RegionCatalog.TOWN_ID, &"from_beach")
	await _physics(4)
	var player := regions.get_player() as Player
	player.global_position = Town.BEACH_GATE_POSITION + Vector2(0, -34)
	await _walk(player, Vector2.DOWN, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.BEACH_ID, "descer pela estrada sul da vila leva à praia")
	player = regions.get_player() as Player
	_check(player.global_position.distance_to(Beach.FROM_TOWN_SPAWN) < 40.0, "chega no alto da praia")
	await _walk(player, Vector2.UP, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.TOWN_ID, "subir pela trilha norte volta para a vila")

	# Floresta -> praia pela trilha leste, e de volta.
	regions.change_region(RegionCatalog.FOREST_ID, &"from_beach")
	await _physics(4)
	player = regions.get_player() as Player
	player.global_position = Beach.FOREST_EXIT + Vector2(-40, 0)
	await _walk(player, Vector2.RIGHT, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.BEACH_ID, "andar para a direita na trilha da floresta leva à praia")
	player = regions.get_player() as Player
	_check(player.global_position.distance_to(Beach.FROM_FOREST_SPAWN) < 40.0, "chega na beira oeste da praia")
	await _walk(player, Vector2.LEFT, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.FOREST_ID, "andar para a esquerda volta para a floresta")

	# O mar nao deixa passar.
	regions.change_region(RegionCatalog.BEACH_ID, &"from_town")
	await _physics(4)
	player = regions.get_player() as Player
	player.global_position = Vector2(860, Beach.SEA_TOP_Y - 10)
	await _walk(player, Vector2.DOWN, 50)
	_check(player.global_position.y < Beach.SEA_TOP_Y + 20, "o mar não deixa entrar")

	# Coco: olhando para um coqueiro com cocos, num dia em que ele tem coco.
	var beach := regions.get_current_instance()
	var palm: CoconutPalm = null
	for node in beach.get_node("Entities").get_children():
		if node is CoconutPalm and (node as CoconutPalm).has_coconuts:
			palm = node
			break
	var clock := main.call("get_day_clock") as DayClock
	var day := clock.day
	while not palm.has_coconut(day):
		day += 1
	clock.day = day
	player.global_position = palm.global_position + Vector2(0, 20)
	await _walk(player, Vector2.UP, 14)
	_check(main.call("get_palm_in_front") == palm, "o coqueiro fica à frente do jogador")
	var before := inventory.get_count(ItemData.COCONUT)
	var picked: Dictionary = main.call("use_tool")
	_check(bool(picked.get("coconut", false)) and inventory.get_count(ItemData.COCONUT) == before + 1, "F no coqueiro: pega um coco")
	var again: Dictionary = main.call("use_tool")
	_check(not bool(again.get("performed", true)) and inventory.get_count(ItemData.COCONUT) == before + 1,
		"no mesmo dia o coqueiro não dá outro coco")
	# Botao direito do mouse: tambem colhe com a mao.
	clock.day = day + 1
	while not palm.has_coconut(clock.day):
		clock.day += 1
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	Input.parse_input_event(click)
	await _physics(3)
	var release := click.duplicate() as InputEventMouseButton
	release.pressed = false
	Input.parse_input_event(release)
	await _physics(3)
	_check(inventory.get_count(ItemData.COCONUT) == before + 2, "botão direito no coqueiro também pega o coco")

	# Comer o coco devolve energia.
	var energy := main.get("_energy") as PlayerEnergy
	energy.set_energy(40)
	var eaten: Dictionary = main.call("eat_item", ItemData.COCONUT)
	_check(bool(eaten.get("eaten", false)) and energy.get_energy() == 40 + ItemData.energy_amount(ItemData.COCONUT),
		"comer o coco devolve %d de energia" % ItemData.energy_amount(ItemData.COCONUT))
	energy.set_energy(energy.get_max())
	var full: Dictionary = main.call("eat_item", ItemData.COCONUT)
	_check(not bool(full.get("eaten", true)) and inventory.get_count(ItemData.COCONUT) == before + 1,
		"com a energia cheia o coco não é gasto")

	# O coqueiro balanca ao ser usado (com ou sem coco).
	var palm_sprite := palm.get_node("Sprite") as Node2D
	main.call("use_tool")
	await _physics(4)
	_check(palm.is_swaying() and absf(palm_sprite.rotation) > 0.001, "o coqueiro balança ao ser clicado")
	await create_timer(palm.sway_time + 0.3).timeout
	_check(not palm.is_swaying() and is_zero_approx(palm_sprite.rotation), "e volta para o lugar")

	# Reflexo na poca: so' com o jogador em cima ou na beira.
	var puddle := beach.get_node("Puddles").get_child(0) as Puddle
	player.global_position = puddle.global_position + puddle.world_size() / 2.0
	await _physics(4)
	await process_frame
	var reflection := puddle.get_node("Reflection") as Sprite2D
	var animator := player.get_node("Sprite") as AnimatedSprite2D
	_check(puddle.is_reflecting() and reflection.flip_v, "o jogador aparece refletido na poça")
	_check(reflection.texture == animator.sprite_frames.get_frame_texture(animator.animation, animator.frame),
		"o reflexo copia o quadro atual do jogador")
	var painted := PlayerLook.new()
	painted.colors[&"hair"] = 2
	(player as Player).apply_look(painted)
	await process_frame
	var mirror := reflection.material as ShaderMaterial
	_check(int(mirror.get_shader_parameter(&"swap_count")) == painted.swap_pairs().size() and painted.swap_pairs().size() > 0,
		"o reflexo usa as cores escolhidas para o personagem")
	(player as Player).apply_look(PlayerLook.new())
	await process_frame
	_check(int(mirror.get_shader_parameter(&"swap_count")) == 0, "e volta às originais com a aparência padrão")
	_check(puddle.clip_children == CanvasItem.CLIP_CHILDREN_AND_DRAW, "o reflexo fica recortado no formato da poça")
	var grass_node := beach.get_node("GrassEncounters") as GrassEncounter
	_check(grass_node.is_in_patch_at(player.global_position), "no meio da poça pode aparecer Lumon de Água")
	player.global_position = puddle.global_position + Vector2(-60, -60)
	await _physics(4)
	await process_frame
	_check(not puddle.is_reflecting(), "longe da poça, sem reflexo")

	# Placa do cemiterio.
	var sign_node := beach.get_node("Entities/CemeterySign") as NoticeSign
	var said: Array[String] = []
	sign_node.message.connect(func(text: String) -> void: said.append(text))
	sign_node.interact()
	_check(said.size() == 1 and said[0].contains("nível 30"), "a placa avisa dos Lumons fortes do cemitério")

	# Fora da fazenda nada quebra: a pedra da montanha nao e' alvo.
	regions.change_region(RegionCatalog.MOUNTAIN_ID, &"from_farm")
	await _physics(4)
	player = regions.get_player() as Player
	var stone: Node2D = null
	for node in regions.get_current_instance().get_node("Entities").get_children():
		if node is StaticBody2D and Gathering.kind_of(node) == Gathering.KIND_STONE and not Gathering.is_pebble(node):
			stone = node
			break
	if stone != null:
		player.global_position = stone.global_position + Vector2(0, 20)
		await _walk(player, Vector2.UP, 14)
		_check(main.call("get_gather_target") == null, "na montanha a pedra não quebra")
	else:
		_check(false, "achar uma pedra na montanha para o teste")
	main.queue_free()
	await process_frame
	GameState.reset_progress()


## Anda na direcao por ate' `frames` quadros; com `regions`, para ao trocar de mapa.
func _walk(player: Player, direction: Vector2, frames: int, regions: RegionManager = null) -> void:
	var action := {Vector2.UP: &"move_up", Vector2.DOWN: &"move_down", Vector2.LEFT: &"move_left",
		Vector2.RIGHT: &"move_right"}[direction] as StringName
	var region := regions.get_current_region_id() if regions != null else &""
	Input.action_press(action)
	for i in frames:
		await physics_frame
		if regions != null and regions.get_current_region_id() != region:
			break
	Input.action_release(action)
	await _physics(4)


static func _sum(entries: Array) -> int:
	var total := 0
	for entry: Dictionary in entries:
		total += int(entry.weight)
	return total


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
