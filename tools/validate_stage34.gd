extends SceneTree
## Validacao do vulcao no topo da montanha (2026-12-22): a escada do andar 50
## leva ao topo, o elevador ganha a parada "Topo", a lava nao deixa passar, a
## grama cinzenta tem os Lumons de Fogo (niveis altos), as pedras vulcanicas
## quebram e voltam a cada dia, e a escada do vulcao desce para o andar 50.
## Uso: godot --headless --path . --script res://tools/validate_stage34.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CAVE_CONFIG := preload("res://assets/data/cave.tres")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_rules()
	await _check_in_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_rules() -> void:
	print("--- Regras ---")
	var data: RegionData = null
	if data == null:
		for region: RegionData in RegionCatalog.build_all():
			if region.id == RegionCatalog.VOLCANO_ID:
				data = region
	_check(data != null and data.scene_path == RegionCatalog.VOLCANO_SCENE_PATH, "vulcão no catálogo de regiões")
	var config := RegionCatalog.get_encounter_config(RegionCatalog.VOLCANO_ID)
	var all_fire := true
	var ids: Array[StringName] = []
	for night in [false, true]:
		_check(config.total_weight(night) == 100, "pesos do vulcão somam 100 (%s)" % ("noite" if night else "dia"))
		for id in config.get_monster_ids(night):
			ids.append(id)
			var monster := MonsterCatalog.get_monster(id)
			all_fire = all_fire and monster != null and monster.has_element(MonsterData.Element.FIRE)
	_check(all_fire and ids.has(MonsterCatalog.ZARVETH_ID) and ids.has(MonsterCatalog.CALDRAK_ID) and ids.has(MonsterCatalog.DRAEVEN_ID),
		"grama cinzenta: Zarveth, Caldrak e Draeven, todos de Fogo")
	_check(LumonProgression.wild_levels(RegionCatalog.VOLCANO_ID, false).x >= CaveConfig.new().draknid_level_top and LumonProgression.wild_levels(RegionCatalog.VOLCANO_ID, false).y <= LumonProgression.max_level(),
		"Lumons do vulcão a partir do nível do topo da caverna (%s)" % LumonProgression.wild_levels(RegionCatalog.VOLCANO_ID, false))
	_check(CaveRules.summit_stop(CAVE_CONFIG) == CAVE_CONFIG.floors + 1, "parada do topo depois do último andar")
	var scene := (load(RegionCatalog.VOLCANO_SCENE_PATH) as PackedScene).instantiate()
	_check(scene is VolcanoRegion, "a cena do vulcão é uma VolcanoRegion")
	var volcano := scene as VolcanoRegion
	_check(volcano.rock_spots.size() >= volcano.stone_count + volcano.ore_count, "pontos de pedra suficientes (%d)" % volcano.rock_spots.size())
	var crater := scene.find_child("Crater", true, false) as StaticBody2D
	var shapes := 0
	if crater != null:
		for child in crater.get_children():
			if child is CollisionPolygon2D:
				shapes += 1
	_check(crater != null and shapes > 0, "a cratera tem colisão (a lava não deixa passar)")
	var grass := scene.get_node("GrassEncounters")
	_check(grass != null and (grass.get("patch_cells") as PackedVector2Array).size() > 100
		and (grass.get("fringe_light") as Color).s < 0.15, "grama cinzenta com encontros (%d casas)" % (grass.get("patch_cells") as PackedVector2Array).size())
	_check(scene.get_node_or_null("Ash") is CPUParticles2D and scene.get_node_or_null("Embers") is CPUParticles2D, "cinzas caindo e brasas subindo")
	var lava_frames := (scene.find_child("Sprite", true, false) as AnimatedSprite2D)
	_check(lava_frames != null and lava_frames.sprite_frames.get_frame_count(&"default") >= 3, "lava animada")
	scene.free()


func _check_in_game() -> void:
	print("--- No jogo ---")
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var ui := main.get_node("GameUI")
	var clock := main.call("get_day_clock") as DayClock
	_check(not GameState.is_volcano_visited(), "o topo começa não visitado")
	main.call("enter_cave", 50)
	await _until(func() -> bool: return not main.call("is_cave_moving"), 4.0)
	var cave := regions.get_current_instance() as CaveFloor
	cave.get_up_stairs().locked = false
	cave.get_up_stairs().interact()
	await _until(func() -> bool: return not main.call("is_cave_moving"), 4.0)
	_check(regions.get_current_region_id() == RegionCatalog.VOLCANO_ID and GameState.is_volcano_visited(),
		"a escada do andar 50 leva ao topo da montanha")
	var volcano := regions.get_current_instance() as VolcanoRegion
	var player := main.get_tree().get_first_node_in_group(&"player") as Node2D
	_check(player.global_position.distance_to(volcano.get_spawn_position(&"from_cave")) < 2.0, "chega ao lado da escada de descida")
	_check(String(ui.get_hud().call("get_notice_text")).contains("Topo"), "aviso de topo da montanha")
	var rocks := volcano.get_rocks()
	var ores := 0
	var ore_ok := true
	for rock in rocks:
		if rock.ore != &"":
			ores += 1
			ore_ok = ore_ok and rock.ore in [OreCatalog.COPPER, OreCatalog.OBSIDIAN]
	_check(rocks.size() == volcano.stone_count + volcano.ore_count and ores == volcano.ore_count and ore_ok,
		"pedras do dia: %d comuns e %d de cobre ou obsidianita" % [rocks.size() - ores, ores])
	var names_day1 := rocks.map(func(r: WorldRock) -> String: return "%s@%s" % [r.ore, r.position])
	volcano.refresh_rocks(clock.day)
	_check(volcano.get_rocks().map(func(r: WorldRock) -> String: return "%s@%s" % [r.ore, r.position]) == names_day1,
		"no mesmo dia as pedras não mudam")
	# Picareta: as pedras do vulcao podem ser quebradas (como na caverna).
	var stone: WorldRock = null
	for rock in volcano.get_rocks():
		if rock.ore == &"" and rock.row <= 3:
			stone = rock
	var target: Node2D = null
	if stone != null:
		for dy in [12.0, 14.0, 16.0, 10.0]:
			player.global_position = stone.global_position + Vector2(0, dy)
			await _physics(2)
			target = main.call("get_gather_target")
			if target == stone:
				break
	_check(stone != null and target == stone, "a picareta alcança as pedras do vulcão")
	volcano.refresh_rocks(clock.day + 1)
	await _physics(2)
	_check(volcano.get_rocks().map(func(r: WorldRock) -> String: return "%s@%s" % [r.ore, r.position]) != names_day1,
		"no dia seguinte nascem pedras novas")
	# Lumon de Fogo da grama cinzenta: nivel alto e cenario de rocha.
	main.call("_on_wild_encounter_requested", MonsterCatalog.CALDRAK_ID)
	await _physics(3)
	var battle: Node = main.get("_battle")
	var level := int(battle.get("opponent_level")) if battle != null else 0
	_check(battle != null and level >= LumonProgression.wild_levels(RegionCatalog.VOLCANO_ID, false).x and level <= LumonProgression.wild_levels(RegionCatalog.VOLCANO_ID, false).y,
		"Caldrak do vulcão no nível %d" % level)
	var field: Node = battle.get_node_or_null("Field") if battle != null else null
	_check(field != null and StringName(field.get("style")) == &"volcano", "batalha no vulcão usa o cenário do vulcão")
	main.call("_on_wild_battle_return_requested", BattleManager.Outcome.FLED)
	await _physics(3)
	_check(regions.get_current_region_id() == RegionCatalog.VOLCANO_ID, "depois da batalha continua no vulcão")
	# Noite: a lava ilumina (a luz nunca fica tao escura quanto na fazenda).
	clock.set_time(clock.day, 23 * 60)
	await _physics(2)
	var tint := (main.get_node("DayTint") as CanvasModulate).color
	_check(tint.r >= clock.config.volcano_min_tint.r - 0.01 and tint.r > clock.current_tint().r,
		"de noite a lava avermelha a escuridão (%.2f)" % tint.r)
	clock.set_time(clock.day, 12 * 60)
	# Escada do vulcao: desce para o andar 50.
	volcano.get_stairs().interact()
	await _until(func() -> bool: return not main.call("is_cave_moving"), 4.0)
	cave = regions.get_current_instance() as CaveFloor
	_check(cave != null and cave.get_floor() == CAVE_CONFIG.floors, "a escada do vulcão desce para o andar 50")
	# Elevador: a parada "Topo".
	main.call("leave_cave")
	await _until(func() -> bool: return not main.call("is_cave_moving"), 4.0)
	main.call("_on_cave_enter_requested")
	await _physics(2)
	var panel: Control = ui.get_elevator_panel()
	var stops: Array[int] = panel.get_stops()
	_check(stops.back() == CaveRules.summit_stop(CAVE_CONFIG), "o elevador ganha a parada do topo (%s)" % [stops])
	var top_button := panel.find_child("Floor_%d" % CaveRules.summit_stop(CAVE_CONFIG), true, false) as Button
	_check(top_button != null and top_button.text == "Topo", "o botão diz Topo")
	panel.choose(CaveRules.summit_stop(CAVE_CONFIG))
	await _until(func() -> bool: return not main.call("is_cave_moving"), 4.0)
	_check(regions.get_current_region_id() == RegionCatalog.VOLCANO_ID, "o elevador leva direto ao topo")
	_check(bool(GameState.to_save().get("vulcao", false)), "o topo visitado vai para o jogo salvo")
	main.queue_free()
	await _physics(3)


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
