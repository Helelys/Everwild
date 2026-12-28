extends SceneTree
## Etapa 62 (2026-12-26): Gruta das Mares em pixel fino, com o mesmo mapa, as
## mesmas colisoes e o barco e o pedestal no lugar.
##   godot --headless --path . --script res://tools/validate_stage62.gd

const FINE := "res://art/farm/"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	var grotto := (load(RegionCatalog.TIDAL_GROTTO_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	root.add_child(grotto)
	await _physics(3)
	_check(grotto.fine_art, "a gruta usa o pixel fino")
	_check(grotto.get_map_rect() == Rect2(0, 0, 480, 352), "mapa do mesmo tamanho")
	var walls := grotto.get_node("Walls") as TileMapLayer
	_check(not walls.visible and not grotto.get_ground().visible and walls.collision_enabled, "camadas antigas só com a colisão")
	var paint := grotto.get_node("Paint") as Sprite2D
	_check(paint.texture.get_size() * paint.scale == grotto.get_map_rect().size, "o chão pintado cobre o mapa todo")
	_check_textures(grotto)
	_check_walls(grotto)
	_check_ways(grotto)
	grotto.queue_free()
	await _physics(2)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_textures(grotto: Node) -> void:
	var old: Array[String] = []
	for sprite: Sprite2D in grotto.find_children("*", "Sprite2D", true, false):
		if not sprite.texture.resource_path.begins_with(FINE) or sprite.global_scale != FineSprite.SCALE:
			old.append(String(sprite.get_path()))
	var moving := 0
	for water: AnimatedSprite2D in grotto.get_node("Water").get_children():
		var frames := water.sprite_frames
		moving += int(water.is_playing() and frames.get_frame_count(&"default") >= 6)
		for i in frames.get_frame_count(&"default"):
			if not frames.get_frame_texture(&"default", i).resource_path.begins_with(FINE):
				old.append(String(water.get_path()))
	_check(old.is_empty(), "nenhum desenho antigo %s" % [old.slice(0, 4)])
	_check(moving == 2, "lago e canal animados")


## As paredes sao as pedras da caverna, todas em cima de rocha.
func _check_walls(grotto: Node) -> void:
	var rim := grotto.get_node("Rim") as CaveRim
	var walls := grotto.get_node("Walls") as TileMapLayer
	var stones := rim.get_stones()
	_check(rim.map_size * 16 == Vector2i((grotto as RegionBase).get_map_rect().size), "as pedras cobrem o mapa todo")
	_check(stones.size() > 100 and stones.all(func(stone: Dictionary) -> bool:
		return walls.get_cell_source_id(CaveLayout.cell_of(stone["pos"] - Vector2(0, CaveWalls.FOOT))) != -1),
		"paredes de pedra em cima da rocha (%d)" % stones.size())


## Da chegada da' para andar ate' o pedestal; o lago e o canal seguram o jogador.
func _check_ways(grotto: RegionBase) -> void:
	var space := grotto.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	query.shape = circle
	var free := true
	for y in range(190, 271, 8):
		query.transform = Transform2D(0.0, Vector2(240, y))
		free = free and space.intersect_shape(query, 1).is_empty()
	_check(free, "caminho livre da chegada até o pedestal")
	var held := true
	for spot: Vector2 in [Vector2(240, 104), Vector2(200, 104), Vector2(285, 104), Vector2(215, 320), Vector2(8, 176)]:
		query.transform = Transform2D(0.0, spot)
		held = held and not space.intersect_shape(query, 1).is_empty()
	_check(held, "lago, canal e paredes com colisão")
	var boat := grotto.get_node("Entities/Boat") as InteractSpot
	var pedestal := grotto.get_node("Entities/Pedestal") as InteractSpot
	_check(boat.position == Vector2(240, 334) and pedestal.position == Vector2(240, 176), "barco e pedestal no lugar")


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
