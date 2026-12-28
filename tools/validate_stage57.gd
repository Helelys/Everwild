extends SceneTree
## Etapa 57 (2026-12-26): interiores da vila em pixel fino (salas de dia e de
## noite, balcoes, estantes e aparelhos), sem mudar paredes, moveis nem saidas.
##   godot --headless --path . --script res://tools/validate_stage57.gd

const FINE := "res://art/farm/"
const ROOMS := {&"shop": "shop_room", &"smithy": "smithy_room", &"hospital": "hospital_room", &"furniture_shop": "furniture_shop_room",
	&"carpentry": "carpentry_room", &"tavern": "tavern_room", &"house_a": "house_a_room", &"house_b": "house_b_room",
	&"house_c": "lab_room", &"greenhouse": "greenhouse_room", &"atelier": "atelier_room"}
## Pastas da arte antiga: nada delas pode sobrar visivel dentro das salas.
const OLD: Array[String] = ["res://assets/town", "res://assets/objects", "res://art/tavern", "res://art/village/sprites"]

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
	var clock := main.get_node("DayClock") as Node
	var regions := main.get_node("Regions") as RegionManager
	for id: StringName in ROOMS:
		clock.call("set_time", 2, 660)
		regions.change_region(id, &"from_town")
		await _physics(4)
		var room := regions.get_current_instance() as RegionBase
		_check_room(id, room)
		_check_furniture(id, room)
		clock.call("set_time", 2, 1230)
		await _physics(3)
		var art := room.get_node("RoomArt") as Sprite2D
		_check(art.texture.resource_path == "%s%s.png" % [NightRooms.DIR, ROOMS[id]] and art.texture.get_size() * art.scale == room.get_map_rect().size,
			"%s: sala de noite no mesmo tamanho" % id)
	_check_fires()
	GameState.reset_progress()
	main.queue_free()
	await _physics(2)
	print("TODOS OS TESTES PASSARAM" if _failures == 0 else "%d TESTES FALHARAM" % _failures)
	quit(mini(_failures, 1))


func _check_room(id: StringName, room: RegionBase) -> void:
	var art := room.get_node("RoomArt") as Sprite2D
	var ok := room.fine_art and art.scale == FineSprite.SCALE and art.texture.resource_path == "%srooms/%s.png" % [FINE, ROOMS[id]]
	_check(ok and art.texture.get_size() * art.scale == room.get_map_rect().size, "%s: sala nova cobre o mapa inteiro" % id)
	# O jogador nasce em cima do piso desenhado, e nao do vazio.
	var image := art.texture.get_image()
	var void_color := image.get_pixel(0, 0)
	var at := Vector2i(room.get_spawn_position(&"from_town") / art.scale)
	_check(image.get_pixelv(at) != void_color, "%s: a entrada fica no piso" % id)


func _check_furniture(id: StringName, room: RegionBase) -> void:
	var old: Array[String] = []
	var wrong: Array[String] = []
	var fine := 0
	for node in room.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture == null or not sprite.is_visible_in_tree():
			continue
		var path := sprite.texture.resource_path
		if path.get_base_dir() in OLD:
			old.append(path.get_file())
		elif path.begins_with(FINE + "home/"):
			fine += 1
			if absf(sprite.scale.x) != FineSprite.SCALE.x or sprite.scale.y != FineSprite.SCALE.y:
				wrong.append(path.get_file())
	_check(old.is_empty() and wrong.is_empty() and (fine > 0 or id == &"greenhouse"), "%s: %d móveis novos, nenhum antigo %s %s" % [id, fine, old, wrong])


## Forja e lareira: quatro quadros no dobro do detalhe, com os pes no mesmo lugar.
func _check_fires() -> void:
	for scene_name: String in ["forge", "tavern_hearth"]:
		var body := (load("res://scenes/town/%s.tscn" % scene_name) as PackedScene).instantiate()
		var sprite := body.get_node("Sprite") as AnimatedSprite2D
		var ok := sprite.scale == FineSprite.SCALE and sprite.sprite_frames.get_frame_count(&"default") == 4
		for i in 4:
			var frame := sprite.sprite_frames.get_frame_texture(&"default", i) as AtlasTexture
			ok = ok and frame.atlas.resource_path == "%shome/%s.png" % [FINE, scene_name] and frame.region == Rect2(i * 112, 0, 112, 128)
		_check(ok and (sprite.offset.y + 64.0) * sprite.scale.y == 0.0, "%s: fogo em 4 quadros novos, com a base no chão" % scene_name)
		body.free()


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
