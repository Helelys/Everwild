extends SceneTree
## Etapa 61 (2026-12-26): vulcao em pixel fino, com o mesmo mapa, as mesmas
## colisoes da lava e os mesmos pontos de pedra.
##   godot --headless --path . --script res://tools/validate_stage61.gd

const FINE := "res://art/farm/"
const OLD_DIR := "res://art/volcano/"
## Parte da lava que pode ficar fora da colisao (beirada).
const MAX_OPEN_LAVA := 0.06

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	var volcano := (load(RegionCatalog.VOLCANO_SCENE_PATH) as PackedScene).instantiate() as VolcanoRegion
	root.add_child(volcano)
	volcano.refresh_rocks(1)
	await _physics(3)
	_check(volcano.fine_art, "o vulcão usa o pixel fino")
	_check(volcano.get_map_rect() == Rect2(0, 0, 1024, 640), "mapa do mesmo tamanho")
	_check_textures(volcano)
	_check_sizes()
	_check_lava(volcano)
	_check_free_spots(volcano)
	volcano.queue_free()
	await _physics(2)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_textures(volcano: Node) -> void:
	var old: Array[String] = []
	for node: Node2D in volcano.find_children("*", "Sprite2D", true, false) + volcano.find_children("*", "AnimatedSprite2D", true, false):
		var paths: Array[String] = []
		if node is Sprite2D:
			paths.append((node as Sprite2D).texture.resource_path)
		else:
			var frames := (node as AnimatedSprite2D).sprite_frames
			for i in frames.get_frame_count(&"default"):
				paths.append(frames.get_frame_texture(&"default", i).resource_path)
		for path in paths:
			if not path.begins_with(FINE) or node.global_scale.abs() != FineSprite.SCALE:
				old.append("%s: %s" % [node.get_path(), path.get_file()])
	_check(old.is_empty(), "nenhum desenho antigo %s" % [old.slice(0, 4)])
	var moving := true
	for sprite: AnimatedSprite2D in volcano.find_children("*", "AnimatedSprite2D", true, false):
		moving = moving and sprite.is_playing() and sprite.sprite_frames.get_frame_count(&"default") >= 6
	_check(moving, "lava, cascatas e erupção animadas")


func _check_sizes() -> void:
	var wrong: Array[String] = []
	for file in ResourceLoader.list_directory(OLD_DIR):
		if not file.ends_with(".png") or "_erupt" in file or file == "blank.png":
			continue
		var fine := load(FINE + "volcano/" + file) as Texture2D
		if fine == null or fine.get_size() * FineSprite.SCALE != (load(OLD_DIR + file) as Texture2D).get_size():
			wrong.append(file)
	_check(wrong.is_empty(), "peças do tamanho das antigas %s" % [wrong])


## A lava desenhada fica dentro da colisao: ninguem pisa nela.
func _check_lava(volcano: Node) -> void:
	for body in volcano.get_node("Lava").get_children():
		if not body is StaticBody2D:
			continue
		var image := (body.get_node("Sprite") as AnimatedSprite2D).sprite_frames.get_frame_texture(&"default", 0).get_image()
		var total := 0
		var open := 0
		for y in range(0, image.get_height(), 2):
			for x in range(0, image.get_width(), 2):
				var color := image.get_pixel(x, y)
				if color.a < 0.5 or color.r < 0.75 or color.b > 0.4:
					continue
				total += 1
				var inside := false
				for shape in body.get_children():
					if shape is CollisionPolygon2D:
						inside = inside or Geometry2D.is_point_in_polygon(Vector2(x, y) * FineSprite.SCALE - shape.position, shape.polygon)
				open += int(not inside)
		_check(total > 0 and float(open) / total <= MAX_OPEN_LAVA, "%s: lava dentro da colisão (%d de %d fora)" % [body.name, open, total])


func _check_free_spots(volcano: VolcanoRegion) -> void:
	var space := volcano.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	query.shape = circle
	for rock in volcano.get_rocks():
		query.exclude += [(rock as CollisionObject2D).get_rid()] if rock is CollisionObject2D else []
	var stuck: Array[Vector2] = []
	for spot: Vector2 in [volcano.get_spawn_position(&"from_cave"), volcano.get_spawn_position(&"default")]:
		query.transform = Transform2D(0.0, spot)
		if not space.intersect_shape(query, 1).is_empty():
			stuck.append(spot)
	_check(stuck.is_empty(), "chegada livre %s" % [stuck])
	var covered := 0
	for spot in volcano.rock_spots:
		for ridge in volcano.get_entities().get_children():
			if String(ridge.name).begins_with("Ridge") and spot.y < 92.0 and absf(spot.x - ridge.position.x) < 72.0:
				covered += 1
	_check(covered == 0 and volcano.rock_spots.size() == 44, "os 44 pontos de pedra continuam livres")


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
