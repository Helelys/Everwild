extends SceneTree
## Validacao da trilha da montanha (2026-12-21): passagem norte da fazenda,
## mapa da montanha (patamares, escadas, trilha livre ate' a caverna), boca da
## caverna fechada e as duas saidas.
## Uso: godot --headless --path . --script res://tools/validate_stage27.gd

const CliffArt := preload("res://tools/cliff_art.gd")
const Mountain := preload("res://tools/generate_mountain.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_catalog()
	_check_map()
	await _check_in_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check_catalog() -> void:
	var data: RegionData = null
	for region: RegionData in RegionCatalog.build_all():
		if region.id == RegionCatalog.MOUNTAIN_ID:
			data = region
	_check(data != null and data.scene_path == RegionCatalog.MOUNTAIN_SCENE_PATH and ResourceLoader.exists(data.scene_path),
		"trilha da montanha no catalogo, com cena")


func _check_map() -> void:
	var farm := (load(RegionCatalog.FARM_SCENE_PATH) as PackedScene).instantiate() as Node2D
	var farm_cliffs := farm.get_node("Cliffs") as TileMapLayer
	var gap_open := true
	for x in range(FarmLayout.NORTH_GAP_COLS.x, FarmLayout.NORTH_GAP_COLS.y + 1):
		for y in CliffArt.TOP_ROWS:
			gap_open = gap_open and farm_cliffs.get_cell_source_id(Vector2i(x, y)) == -1
	_check(gap_open, "paredao norte da fazenda aberto nas colunas 30..33")
	_check(farm_cliffs.get_cell_source_id(Vector2i(29, 2)) != -1 and farm_cliffs.get_cell_source_id(Vector2i(34, 2)) != -1,
		"paredao continua dos dois lados da passagem")
	var exit := farm.get_node_or_null("Entities/ExitToMountain")
	_check(exit != null and exit.get("target_region") == RegionCatalog.MOUNTAIN_ID and exit.get("target_spawn") == &"from_farm",
		"fazenda: saida norte leva a' montanha")
	_check(farm.get_node_or_null("Spawns/from_mountain") != null, "fazenda: ponto de chegada de quem desce")
	_check(_props_on(farm, GrassOverlay_cells(FarmLayout.PATHS)) == 0, "nenhuma arvore ou pedra na trilha da fazenda")
	farm.free()

	var mountain := (load(RegionCatalog.MOUNTAIN_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	_check(mountain.get_map_rect().size == Vector2(Mountain.SIZE * 16), "montanha com 40x52 tiles")
	var cliffs := mountain.get_node("Cliffs") as TileMapLayer
	var ridges: Array = CliffArt.MAPS[Mountain.MAP]["ridges"]
	var ok_ridges := true
	for ridge: Dictionary in ridges:
		var open: Vector2i = ridge["open"]
		ok_ridges = ok_ridges and cliffs.get_cell_source_id(Vector2i(open.x - 1, ridge["row"])) != -1 \
			and cliffs.get_cell_source_id(Vector2i(open.x + 1, int(ridge["row"]) + 1)) == -1
	_check(ok_ridges, "3 faixas de pedra com abertura para a escada")
	_check(mountain.get_node("Stairs").get_child_count() == ridges.size(), "uma escada em cada abertura")
	# Andando so' por celulas sem parede nem props, a chegada alcanca a caverna.
	var solid := {}
	for cell in cliffs.get_used_cells():
		solid[cell] = true
	for node in mountain.get_node("Entities").get_children():
		if node is StaticBody2D and not String(node.name).begins_with("Exit"):
			solid[Vector2i((node as Node2D).position / 16.0)] = true
	var start := Vector2i(Mountain.FROM_FARM_SPAWN / 16.0)
	var goal := Vector2i((Mountain.CAVE_POSITION + Vector2(0, 14)) / 16.0)
	_check(_reach(solid, start, goal, Mountain.SIZE), "da chegada da' para subir ate' a frente da caverna")
	_check(_props_on(mountain, GrassOverlay_cells(Mountain.PATHS)) == 0, "nenhuma arvore ou pedra na trilha da montanha")
	var exit_back := mountain.get_node_or_null("Entities/ExitToFarm")
	_check(exit_back != null and exit_back.get("target_region") == RegionCatalog.FARM_ID \
		and exit_back.get("target_spawn") == &"from_mountain", "montanha: saida sul volta para a fazenda")
	_check(mountain.get_node_or_null("Entities/CaveEntrance") is CaveEntrance, "boca da caverna no alto")
	mountain.free()


func _check_in_game() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	PlayerProfile.reset()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FARM_ID, &"from_mountain")
	await _physics(4)
	var player := regions.get_player() as Player
	# Subindo pela passagem norte.
	player.global_position = FarmLayout.MOUNTAIN_GATE + Vector2(0, 30)
	player.velocity = Vector2.ZERO
	await _walk(player, Vector2.UP, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.MOUNTAIN_ID, "andar pela passagem norte leva a' montanha")
	player = regions.get_player() as Player
	_check(player.global_position.distance_to(Mountain.FROM_FARM_SPAWN) < 40.0, "chega no pe' da trilha")
	# Na frente da caverna, olhando para cima.
	var cave := regions.get_current_instance().get_node("Entities/CaveEntrance") as CaveEntrance
	player.global_position = Mountain.CAVE_POSITION + Vector2(0, 22)
	await _walk(player, Vector2.UP, 12)
	_check(player.global_position.y > Mountain.CAVE_POSITION.y - 2.0, "a boca da caverna nao deixa entrar")
	_check(cave.can_interact(), "E na frente da caverna")
	var got := [""]
	cave.message.connect(func(t: String) -> void: got[0] = t, CONNECT_ONE_SHOT)
	cave.interact()
	_check(got[0] == CaveEntrance.CLOSED_TEXT and cave.is_connected(&"message", Callable(main, "_on_cave_message")),
		"caverna fechada so' avisa (aviso ligado na HUD)")
	# Descendo de volta.
	player.global_position = Mountain.GATE_POSITION + Vector2(0, -34)
	await _walk(player, Vector2.DOWN, 60, regions)
	_check(regions.get_current_region_id() == RegionCatalog.FARM_ID, "descer pela saida sul volta para a fazenda")
	player = regions.get_player() as Player
	_check(player.global_position.distance_to(FarmLayout.FROM_MOUNTAIN_SPAWN) < 40.0, "chega na passagem norte da fazenda")
	main.queue_free()
	await process_frame


## Anda na direcao por ate' `frames` quadros; com `regions`, para ao trocar de mapa.
func _walk(player: Player, direction: Vector2, frames: int, regions: RegionManager = null) -> void:
	var action := {Vector2.UP: &"move_up", Vector2.DOWN: &"move_down"}[direction] as StringName
	var region := regions.get_current_region_id() if regions != null else &""
	Input.action_press(action)
	for i in frames:
		await physics_frame
		if regions != null and regions.get_current_region_id() != region:
			break
	Input.action_release(action)
	await _physics(4)


static func GrassOverlay_cells(rects: Array[Rect2i]) -> Dictionary:
	var out := {}
	for r: Rect2i in rects:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				out[Vector2i(x, y)] = true
	return out


static func _props_on(region: Node, cells: Dictionary) -> int:
	var count := 0
	for node in region.get_node("Entities").get_children():
		var kind := String(node.name).get_slice("_", 0)
		if kind in ["Tree", "TreeBig", "Pine", "Bush", "Rock", "RockMossy", "Stone"] \
				and cells.has(Vector2i((node as Node2D).position / 16.0)):
			count += 1
	return count


static func _reach(solid: Dictionary, start: Vector2i, goal: Vector2i, size: Vector2i) -> bool:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if cell == goal:
			return true
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n := cell + d
			if n.x < 0 or n.y < 0 or n.x >= size.x or n.y >= size.y or seen.has(n) or solid.has(n):
				continue
			seen[n] = true
			queue.append(n)
	return false


func _physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("[%s] %s" % [" OK " if ok else "FALHA", what])
	if not ok:
		_failures += 1
