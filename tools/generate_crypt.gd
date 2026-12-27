extends SceneTree
## Monta scenes/world/regions/crypt.tscn (2026-12-27): a sala debaixo da cripta
## do cemiterio, com a arte de art_src/scenery/crypt.mjs. As medidas batem com
## as de la' (2 px de arte por px do jogo):
##   godot --headless --path . --script res://tools/generate_crypt.gd

const ART := "res://art/farm/crypt/%s.png"
const SCENE := "res://scenes/world/regions/crypt.tscn"
const Palette := preload("res://scripts/art/palette.gd")
const TILE := 16
const SIZE := Vector2i(26, 21)
const FINE := Vector2(0.5, 0.5)
const FOOT := 4.0
## Paredes (px): fundo, lados e frente, com o vao da escada no meio.
const WALLS: Array[Rect2] = [Rect2(0, 0, 416, 78), Rect2(0, 0, 40, 336), Rect2(376, 0, 40, 336),
	Rect2(0, 299, 185, 37), Rect2(231, 299, 185, 37)]
const EXIT_AT := Vector2(208, 330)
const ARRIVE := Vector2(208, 288)
const COFFIN_AT := Vector2(210, 139)
const BRAZIERS: Array[Vector2] = [Vector2(148, 129), Vector2(272, 129)]
const COLUMNS: Array[Vector2] = [Vector2(103, 192), Vector2(313, 192), Vector2(103, 282), Vector2(313, 282)]

var _root: Node2D


func _initialize() -> void:
	_root = Node2D.new()
	_root.name = "Crypt"
	_root.set_script(load("res://scripts/world/region_base.gd"))
	_root.set("region_id", &"crypt")
	_root.set("fine_art", true)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.visible = false
	ground.tile_set = load("res://assets/environment/ground_tileset.tres")
	for y in SIZE.y:
		for x in SIZE.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i.ZERO)
	_root.add_child(ground)
	# Escuro em volta da sala: a camera passa da borda quando o chefe surge.
	var dark := Polygon2D.new()
	dark.name = "Dark"
	dark.color = Palette.INK_DARK
	var around := Rect2(Vector2.ZERO, SIZE * TILE).grow(200.0)
	dark.polygon = PackedVector2Array([around.position, Vector2(around.end.x, around.position.y), around.end, Vector2(around.position.x, around.end.y)])
	_root.add_child(dark)
	var room := Sprite2D.new()
	room.name = "Room"
	room.texture = load(ART % "room")
	room.centered = false
	room.scale = FINE
	_root.add_child(room)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	_root.add_child(entities)
	var bounds := StaticBody2D.new()
	bounds.name = "Bounds"
	bounds.collision_mask = 0
	for wall in WALLS:
		_shape(bounds, wall)
	entities.add_child(bounds)
	for at in COLUMNS:
		entities.add_child(_prop("Column", "column", at, Vector2(30, 10)))
	for at in BRAZIERS:
		var brazier := _prop("Brazier", "brazier", at, Vector2(14, 6))
		brazier.add_child(_glow(260, 1.0, Vector2(0, -28)))
		entities.add_child(brazier)
	var coffin := _prop("Sarcophagus", "sarcophagus", COFFIN_AT, Vector2(78, 24))
	coffin.set_script(load("res://scripts/world/interact_spot.gd"))
	coffin.set("kind", InteractSpot.KIND_SARCOPHAGUS)
	coffin.set("interact_range", 40.0)
	coffin.add_child(_prompt())
	entities.add_child(coffin)
	var stairs := _glow(200, 0.8, Vector2(208, 318))
	stairs.name = "StairLight"
	_root.add_child(stairs)
	var way := (load("res://scenes/world/region_exit.tscn") as PackedScene).instantiate() as Node2D
	way.name = "ExitToCemetery"
	way.position = EXIT_AT
	way.set("target_region", &"cemetery")
	way.set("target_spawn", &"from_crypt")
	way.set("walk_through", true)
	way.set("trigger_size", Vector2(46, 12))
	entities.add_child(way)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	for id: String in ["default", "from_cemetery"]:
		var marker := Marker2D.new()
		marker.name = id
		marker.position = ARRIVE
		marker.rotation = -PI * 0.5
		spawns.add_child(marker)
	_root.add_child(spawns)
	for child in _root.get_children():
		_own(child)
	var packed := PackedScene.new()
	var err := packed.pack(_root)
	if err == OK:
		err = ResourceSaver.save(packed, SCENE)
	print("%s: %s" % [SCENE, error_string(err)])
	_root.free()
	quit(1 if err != OK else 0)


func _prop(node_name: String, art: String, at: Vector2, solid: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = node_name
	body.collision_mask = 0
	body.position = at
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(ART % art)
	sprite.scale = FINE
	sprite.offset = Vector2(0, FOOT - sprite.texture.get_height() * 0.5)
	body.add_child(sprite)
	_shape(body, Rect2(-solid.x * 0.5, -solid.y, solid.x, solid.y))
	return body


func _glow(size: int, energy: float, at: Vector2) -> PointLight2D:
	var light := GlowLight.make("Glow", size, Palette.ELEM_WATER, energy)
	light.position = at
	return light


func _prompt() -> Label:
	var label := Label.new()
	label.name = "Prompt"
	label.visible = false
	label.z_index = 2
	label.position = Vector2(-20, -64)
	label.size = Vector2(40, 12)
	label.add_theme_font_size_override(&"font_size", 8)
	label.add_theme_color_override(&"font_color", Palette.TEXT_GOLD)
	label.add_theme_color_override(&"font_outline_color", Palette.INK_DARK)
	label.add_theme_constant_override(&"outline_size", 2)
	label.text = "E"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _shape(body: Node2D, rect: Rect2) -> void:
	var shape := CollisionShape2D.new()
	shape.name = "Shape_%d" % body.get_child_count()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	body.add_child(shape)


func _own(node: Node) -> void:
	node.owner = _root
	if node.scene_file_path.is_empty():
		for child in node.get_children():
			_own(child)
