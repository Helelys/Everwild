extends SceneTree
## Validacao das bordas dos mapas (2026-12-22): em todas as regioes ha' um muro
## em volta, sem nenhum vao, e as saidas de borda continuam funcionando em toda
## a largura da abertura.
##
## Uso: godot --headless --path . --script res://tools/validate_stage40.gd

const STEP := 4
## Distancia da borda de onde o jogador parte, e quanto ele tenta andar.
const START := 24.0
const PUSH := 80.0

var _failures: int = 0
var _main: Node
var _regions: RegionManager
var _player: CharacterBody2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _wait(10)
	(_main.get("_clock") as DayClock).paused = true
	_regions = _main.get("_regions")
	_player = get_first_node_in_group(&"player") as CharacterBody2D
	for data: RegionData in _regions.get_regions():
		await _check_edges(data.id)
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	_regions.change_region(RegionCatalog.CABIN_ID, &"default")
	await _wait(3)
	var forest_edge := _regions.get_instance(RegionCatalog.FOREST_ID).get_node("MapEdge") as StaticBody2D
	_check(forest_edge.collision_layer == 0, "o muro de um mapa parado não atrapalha os outros")
	await _check_exits()
	await _check_arrivals()
	print("")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


## O corpo do jogador nao cabe em nenhum ponto logo depois do limite, a cada 4 px.
func _check_edges(id: StringName) -> void:
	_regions.change_region(id, &"default")
	await _wait(3)
	var region := _regions.get_current_instance() as RegionBase
	var rect := region.get_map_rect()
	_check(_player.global_position.distance_to(region.get_spawn_position(&"default")) < 0.5 and not _player.test_move(_player.global_transform, Vector2.ZERO), "%s: chega no lugar certo, sem ficar preso no muro" % id)
	var gaps: Array[Vector2] = []
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var length := int(rect.size.y if side.x != 0.0 else rect.size.x)
		for along in range(0, length + 1, STEP):
			var edge := _edge_point(rect, side, along)
			for at: Vector2 in [edge + side * 6.0, edge + side * 16.0]:
				if not _player.test_move(Transform2D(0.0, at), Vector2.ZERO):
					gaps.append(at)
	_check(gaps.is_empty(), "%s: ninguém passa do limite do mapa %s" % [id, gaps.slice(0, 5)])


## Anda de verdade para fora por cada ponto livre das aberturas.
func _check_exits() -> void:
	for id: StringName in [&"farm", &"town", &"forest", &"beach", &"mountain"]:
		_regions.change_region(id, &"default")
		await _wait(3)
		var region := _regions.get_current_instance() as RegionBase
		var rect := region.get_map_rect()
		for node in region.find_children("ExitTo*", "StaticBody2D", true, false):
			if not bool(node.get("walk_through")):
				continue
			var at := (node as Node2D).global_position
			var side := _nearest_side(rect, at)
			var target: StringName = node.get("target_region")
			var center := int(at.y if side.x != 0.0 else at.x)
			var tried := 0
			var missed: Array[int] = []
			var size: Vector2 = node.get("trigger_size")
			var half := int(size.y if side.x != 0.0 else size.x) / 2 - STEP
			for along in range(center - half, center + half + 1, STEP):
				var from := _edge_point(rect, side, along) - side * START
				# So' os pontos de onde a borda esta' livre de obstaculos.
				if _player.test_move(Transform2D(0.0, from), side * (START - 12.0)) \
						or _player.test_move(Transform2D(0.0, from), Vector2.ZERO):
					continue
				tried += 1
				# Zera a pausa entre duas trocas pela mesma saida.
				node.set("_last_walk", -100.0)
				_player.global_position = from
				await _wait(2)
				_player.move_and_collide(side * PUSH)
				await _wait(3)
				if _regions.get_current_region_id() != target:
					missed.append(along)
				_regions.change_region(id, &"default")
				await _wait(2)
			_check(tried > 0 and missed.is_empty(), "%s -> %s: a abertura inteira leva ao outro mapa (%d pontos) %s" % [id, target, tried, missed])


## Os paredoes do mapa anterior nao empurram quem chega no novo.
func _check_arrivals() -> void:
	var moved: Array[String] = []
	for from: StringName in [&"farm", &"town", &"mountain", &"cave", &"tidal_grotto", &"volcano"]:
		for to: StringName in [&"farm", &"town", &"forest", &"beach", &"mountain", &"coop", &"shop"]:
			if from == to:
				continue
			_regions.change_region(from, &"default")
			await _wait(2)
			_regions.change_region(to, &"default")
			await _wait(3)
			var spawn := (_regions.get_current_instance() as RegionBase).get_spawn_position(&"default")
			if _player.global_position.distance_to(spawn) > 0.5:
				moved.append("%s -> %s" % [from, to])
	_check(moved.is_empty(), "ninguém é empurrado ao trocar de mapa %s" % [moved])


func _edge_point(rect: Rect2, side: Vector2, along: float) -> Vector2:
	match side:
		Vector2.LEFT:
			return Vector2(rect.position.x, rect.position.y + along)
		Vector2.RIGHT:
			return Vector2(rect.end.x, rect.position.y + along)
		Vector2.UP:
			return Vector2(rect.position.x + along, rect.position.y)
	return Vector2(rect.position.x + along, rect.end.y)


func _nearest_side(rect: Rect2, at: Vector2) -> Vector2:
	var distances := {
		Vector2.LEFT: at.x - rect.position.x, Vector2.RIGHT: rect.end.x - at.x,
		Vector2.UP: at.y - rect.position.y, Vector2.DOWN: rect.end.y - at.y,
	}
	var best := Vector2.LEFT
	for side: Vector2 in distances:
		if distances[side] < distances[best]:
			best = side
	return best


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		print("[OK] ", label)
	else:
		_failures += 1
		print("[FALHA] ", label)
