extends SceneTree
## Validacao do cemiterio (2026-12-27): ida e volta pela praia, noite permanente,
## nevoa que segue o jogador, arbustos de encontro, muros, mapa, som e batalha.
## Uso: godot --headless --path . --script res://tools/validate_stage72.gd

const ID := RegionCatalog.CEMETERY_ID
const TILE := 16.0

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_data()
	await _check_world()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_data() -> void:
	print("--- Dados ---")
	var config := RegionCatalog.get_encounter_config(ID)
	for night: bool in [false, true]:
		var ids: Array = []
		for entry: Dictionary in config.get_entries(night):
			ids.append(entry["monster_id"])
		ids.sort()
		var wanted: Array = MonsterCatalog.GRAVEYARD_IDS.duplicate()
		wanted.sort()
		_check(config.total_weight(night) == 100 and ids == wanted, "os quatro Lumons do cemitério, pesos somam 100 (noite: %s)" % night)
	_check(RegionCatalog.is_always_night(ID) and not RegionCatalog.is_always_night(RegionCatalog.BEACH_ID), "só o cemitério vive de noite")
	_check(WorldMap.levels(ID) == Vector2i(30, 40), "Lumons selvagens de nível 30 a 40")
	_check(WorldMap.region_name(ID) == "Cemitério" and WorldMap.is_known(ID), "o mapa conhece o cemitério")
	_check(ResourceLoader.exists(WorldMap.PICTURE % ID) and ResourceLoader.exists(WorldMap.PICTURE_SMALL % ID), "desenhos do mapa existem")
	var rect := WorldMap.valley_rect(ID)
	var clear := Rect2(Vector2.ZERO, WorldMap.SHEET).encloses(rect)
	for other: StringName in WorldMap.AREAS:
		clear = clear and (other == ID or not WorldMap.valley_rect(other).intersects(rect))
	_check(clear, "no vale, não cobre outra região")
	for song: StringName in Soundscape.songs(ID, true):
		_check(MusicPlayer.TRACKS.has(song) and ResourceLoader.exists(MusicPlayer.TRACKS[song]["path"]), "música %s existe" % song)
	_check(Soundscape.songs(ID, true) == Soundscape.songs(ID, false) and Soundscape.ambience(ID, false) == &"wind", "a mesma trilha o dia todo, com vento")
	_check(BattleSceneField.style_for(ID) == BattleSceneField.STYLE_CEMETERY and ResourceLoader.exists("res://art/battle/cemetery.png"), "cenário de batalha próprio")


const BattleSceneField := preload("res://scripts/combat/battle_field.gd")


func _check_world() -> void:
	print("--- No jogo ---")
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	var clock: DayClock = main.get("_clock")
	var tint := main.get_node("DayTint") as CanvasModulate
	# Pela trilha leste da praia, andando.
	regions.change_region(RegionCatalog.BEACH_ID, &"from_cemetery")
	await _physics(4)
	_check(regions.get_current_region_id() == RegionCatalog.BEACH_ID, "a chegada na praia não devolve o jogador na mesma hora")
	var player := regions.get_player() as Player
	var from := player.global_position
	_check(await _walk(player, &"move_right", regions, ID, 90), "andando para leste na trilha, chega ao cemitério (de %s)" % from)
	await _physics(4)
	player = regions.get_player() as Player
	var place := regions.get_current_instance() as RegionBase
	_check(regions.get_current_region_id() == ID and place.get_map_rect().size == Vector2(1024, 832), "mapa de 1024 x 832")
	var beach_size: Vector2 = WorldMap.AREAS[ID]["size"]
	_check(beach_size == place.get_map_rect().size, "o mapa do vale usa o tamanho certo")

	# Sempre noite.
	var tints: Array[Color] = []
	for minute in [360, 720, 1080, 1320]:
		clock.set("minute", minute)
		main.call("_refresh_time_of_day")
		tints.append(tint.color)
	_check(tints.all(func(c: Color) -> bool: return c == clock.config.cemetery_tint) and tints[0].get_luminance() < 0.4, "ao meio-dia é tão escuro quanto à noite")
	clock.set("minute", 720)
	main.call("_refresh_time_of_day")
	var grass := place.get_node("GrassEncounters") as GrassEncounter
	_check(grass.night, "ao meio-dia os encontros são os da noite")
	var light: BattleLight = main.call("_battle_light")
	_check(light != null and not light.is_day() and light.darkness > 0.6, "a batalha também é de noite")

	# Arbustos: livres de coisa solida e ligados ao portao.
	_check(grass.patch_cells.size() > 300, "%d casas de arbusto morto" % grass.patch_cells.size())
	var reach := _reachable(place, player)
	var lost := 0
	for cell: Vector2 in grass.patch_cells:
		lost += int(not reach.has(Vector2i(cell)))
	_check(lost < grass.patch_cells.size() * 0.06, "dá para chegar aos arbustos a pé (%d casas atrás de algo)" % lost)
	var outside := 0
	for cell: Vector2i in reach:
		outside += int(cell.x < 3 or cell.x > 60 or cell.y < 6 or (cell.y > 47 and (cell.x < 29 or cell.x > 34)))
	_check(outside == 0, "a grade segura o jogador: %d casas alcançáveis fora dela" % outside)
	var art := (place.get_node("DeadGrass") as Sprite2D).texture.get_image()
	var bare := 0
	for cell: Vector2 in grass.patch_cells:
		var filled := 0
		for y in 32:
			for x in 32:
				filled += int(art.get_pixel(int(cell.x) * 32 + x, int(cell.y) * 32 + y).a > 0.5)
		bare += int(filled < 60)
	_check(bare == 0, "toda casa de encontro tem arbusto desenhado (%d vazias)" % bare)

	# Nevoa.
	var fog := place.get_node("Fog") as CemeteryFog
	var hud := main.get("_ui") as Node
	_check(fog.area == place.get_map_rect().size and fog.z_index > 0 and hud is CanvasLayer, "a névoa cobre o mapa e fica abaixo da HUD")
	player.global_position = Vector2(512, 500)
	await _physics(3)
	await _wait(3)
	_check(fog.get_clear_center().distance_to(Vector2(512, 500)) < 2.0, "a clareira pula com o jogador num salto longo")
	player.global_position += Vector2(60, 0)
	await create_timer(0.9).timeout
	_check(fog.get_clear_center().distance_to(player.global_position) < 4.0, "e segue os passos dele")
	_check(fog.lamps.size() == 11 and fog.lamps.size() <= CemeteryFog.MAX_LAMPS, "a névoa afina perto das %d luzes" % fog.lamps.size())
	_check(place.find_children("*", "PointLight2D", true, false).size() <= 16, "luzes dentro do limite de 16 do motor")
	_check(StepSurface.at(place, ID, Vector2(512, 560)) == StepSurface.STONE or StepSurface.at(place, ID, Vector2(520, 566)) == StepSurface.STONE, "o passo na laje soa como pedra")

	# Cripta e volta.
	var crypt := place.get_node("Entities/Crypt_001") as NoticeSign
	var said: Array[String] = []
	crypt.message.connect(func(text: String) -> void: said.append(text))
	player.global_position = crypt.global_position + Vector2(0, 14)
	await _physics(2)
	_check(crypt.can_interact(), "dá para ler a porta da cripta")
	crypt.interact()
	_check(said.size() == 1 and said[0].contains("selada"), "a porta está selada")
	player.global_position = place.get_spawn_position(&"from_beach")
	await _physics(2)
	_check(await _walk(player, &"move_down", regions, RegionCatalog.BEACH_ID, 90), "andando para baixo na trilha, volta à praia")
	await _physics(3)
	_check(tint.color != clock.config.cemetery_tint, "fora do cemitério volta a ser dia")
	var beach_grass := regions.get_current_instance().get_node("GrassEncounters") as GrassEncounter
	_check(not beach_grass.night, "e os encontros da praia voltam para os do dia")

	# Luta de verdade.
	regions.change_region(ID, &"from_beach")
	await _physics(4)
	main.call("_on_wild_encounter_requested", MonsterCatalog.UMBRAX_ID)
	await _wait(4)
	var battle := main.get("_battle") as Node
	var level: int = battle.get("opponent_level") if battle != null else 0
	_check(battle != null and level >= 30 and level <= 40, "o Umbrax selvagem vem no nível %d" % level)
	_check(battle != null and battle.get("field_style") == &"cemetery", "a luta acontece no cemitério")


## Casas onde o corpo do jogador cabe, a partir de onde ele esta'.
func _reachable(place: RegionBase, player: Player) -> Dictionary:
	var solids: Array[Rect2] = []
	for shape: CollisionShape2D in place.get_node("Entities").find_children("*", "CollisionShape2D", true, false):
		if shape.shape is RectangleShape2D and shape.get_parent() is StaticBody2D:
			var size := (shape.shape as RectangleShape2D).size
			solids.append(Rect2(place.to_local(shape.global_position) - size * 0.5, size).grow(4.0))
	var start := Vector2i((place.to_local(player.global_position) / TILE).floor())
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if seen.has(next) or not Rect2i(0, 0, 64, 52).has_point(next):
				continue
			var at := Vector2(next) * TILE + Vector2.ONE * TILE * 0.5
			if solids.any(func(r: Rect2) -> bool: return r.has_point(at)):
				continue
			seen[next] = true
			queue.append(next)
	return seen


## Segura a tecla ate' trocar para `goal` (ou acabar o tempo).
func _walk(_player: Player, action: StringName, regions: RegionManager, goal: StringName, frames: int) -> bool:
	Input.action_press(action)
	for i in frames:
		await physics_frame
		if regions.get_current_region_id() == goal:
			break
	Input.action_release(action)
	return regions.get_current_region_id() == goal


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame


func _check(ok: bool, label: String) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALHA", label])
	if not ok:
		_failures += 1
