extends SceneTree
## Gera a cabana da fazenda em duas fases (as texturas precisam ser
## importadas entre elas):
##   godot --headless --path . --script res://tools/generate_cabin.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_cabin.gd -- scenes
## "art": PNGs de tools/cabin_art.gd. "scenes": tileset do interior, cenas da
## porta, cabana, cama, mesa, bau e do interior, e aplica a cabana na fazenda
## (tools/cabin_layout.gd), sem mexer no resto do mapa.
## "room-art" e "interior" refazem so' a sala da casa (2026-12-22): use estes
## para mudar a decoracao, porque "scenes" reescreve cama, bau e fazenda.

const CabinArt := preload("res://tools/cabin_art.gd")
const CabinLayout := preload("res://tools/cabin_layout.gd")
const Palette := preload("res://scripts/art/palette.gd")

const CABIN_PNG := "res://assets/objects/cabin.png"
const BED_PNG := "res://assets/objects/bed.png"
const TABLE_PNG := "res://assets/objects/table.png"
const CHEST_PNG := "res://assets/objects/chest.png"
const ROOM_PNG := "res://assets/objects/cabin_room.png"
const RUG_PNG := "res://assets/objects/rug.png"
const ATLAS_PNG := "res://assets/environment/cabin_atlas.png"

const TILESET_PATH := "res://assets/environment/cabin_tileset.tres"
const DOOR_SCENE := "res://scenes/world/door.tscn"
const BED_SCENE := "res://scenes/world/props/bed.tscn"
const TABLE_SCENE := "res://scenes/world/props/table.tscn"
const FURNITURE_SCENE := "res://scenes/furniture/furniture.tscn"
const CHEST_SCENE := "res://scenes/objects/chest.tscn"
const FARM_SCENE := "res://scenes/world/demo_world.tscn"

const REGION_EXIT_SCRIPT := "res://scripts/world/region_exit.gd"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"
const HOUSE_EXTERIOR_SCRIPT := "res://scripts/home/house_exterior.gd"
## Interior com os comodos da reforma (2026-12-21).
const CABIN_INTERIOR_SCRIPT := "res://scripts/home/cabin_interior.gd"
const PICKUP_SCRIPT := "res://scripts/objects/table_pickup.gd"
const CHEST_SCRIPT := "res://scripts/objects/chest.gd"
const INVENTORY_SCRIPT := "res://scripts/inventory/inventory.gd"

var _failures := 0


func _initialize() -> void:
	var phase: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	match phase:
		"art":
			_build_art()
		"room-art":
			_save_png(CabinArt.room(), ROOM_PNG)
		"interior":
			_build_interior()
		"scenes":
			_build_tileset()
			_build_door()
			_build_furniture()
			_build_chest()
			_build_cabin()
			_build_interior()
			_apply_to_farm()
		_:
			push_error("Use -- art, scenes, room-art ou interior")
			_failures += 1
	quit(1 if _failures > 0 else 0)


func _build_art() -> void:
	_save_png(CabinArt.cabin(), CABIN_PNG)
	_save_png(CabinArt.bed(), BED_PNG)
	_save_png(CabinArt.table(), TABLE_PNG)
	_save_png(CabinArt.chest(), CHEST_PNG)
	_save_png(CabinArt.rug(), RUG_PNG)
	_save_png(CabinArt.interior_atlas(), ATLAS_PNG)
	_save_png(CabinArt.room(), ROOM_PNG)


func _save_png(img: Image, path: String) -> void:
	var err := img.save_png(ProjectSettings.globalize_path(path))
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1
	root.free()


func _own(node: Node, root: Node) -> void:
	if node != root:
		node.owner = root
	for child in node.get_children():
		if child.owner == null:
			_own(child, root)


# ---------------------------------------------------------------- recursos

func _build_tileset() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(CabinArt.TILE, CabinArt.TILE)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(ATLAS_PNG)
	atlas.texture_region_size = Vector2i(CabinArt.TILE, CabinArt.TILE)
	for column in CabinArt.ATLAS_COLUMNS:
		atlas.create_tile(Vector2i(column, 0))
	tileset.add_source(atlas, 0)
	var err := ResourceSaver.save(tileset, TILESET_PATH)
	print("%s: %s" % [TILESET_PATH, error_string(err)])
	if err != OK:
		_failures += 1


## Rotulo "E" acima de um objeto interativo (mesmo visual da porteira).
func _prompt(top: float) -> Label:
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.visible = false
	prompt.offset_left = -20.0
	prompt.offset_top = top
	prompt.offset_right = 20.0
	prompt.offset_bottom = top + 14.0
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.text = "E"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return prompt


func _rect_shape(size: Vector2, position: Vector2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = size
	var node := CollisionShape2D.new()
	node.name = "CollisionShape2D"
	node.shape = shape
	node.position = position
	return node


## Porta: passagem entre regioes sem colisao propria (region_exit.gd).
func _build_door() -> void:
	var root := StaticBody2D.new()
	root.name = "Door"
	root.collision_layer = 0
	root.collision_mask = 0
	root.set_script(load(REGION_EXIT_SCRIPT))
	root.add_to_group(&"region_exits", true)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	root.add_child(sprite)
	root.add_child(_prompt(-40.0))
	_own(root, root)
	_save_scene(root, DOOR_SCENE)


func _prop(name: String, texture_path: String, shape_size: Vector2, shape_pos: Vector2) -> StaticBody2D:
	var root := StaticBody2D.new()
	root.name = name
	root.collision_mask = 0
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(texture_path)
	sprite.offset = Vector2(0, -sprite.texture.get_height() * 0.5)
	root.add_child(sprite)
	root.add_child(_rect_shape(shape_size, shape_pos))
	return root


func _build_furniture() -> void:
	var bed := _prop("Bed", BED_PNG, Vector2(14, 28), Vector2(0, -14))
	_own(bed, bed)
	_save_scene(bed, BED_SCENE)
	var table := _prop("Table", TABLE_PNG, Vector2(30, 12), Vector2(0, -6))
	_own(table, table)
	_save_scene(table, TABLE_SCENE)


func _build_chest() -> void:
	var root := StaticBody2D.new()
	root.name = "Chest"
	root.collision_mask = 0
	root.set_script(load(CHEST_SCRIPT))
	root.add_to_group(&"chests", true)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(CHEST_PNG)
	sprite.hframes = 2
	sprite.offset = Vector2(0, -8)
	root.add_child(sprite)
	root.add_child(_rect_shape(Vector2(12, 6), Vector2(0, -3)))
	root.add_child(_prompt(-34.0))
	var storage := Node.new()
	storage.name = "Storage"
	storage.set_script(load(INVENTORY_SCRIPT))
	root.add_child(storage)
	_own(root, root)
	_save_scene(root, CHEST_SCENE)


func _build_cabin() -> void:
	var root := _prop("Cabin", CABIN_PNG, Vector2(88, 40), Vector2(0, -20))
	# Troca o desenho com o nivel da casa (reforma da marceneira, 2026-12-21).
	root.set_script(load(HOUSE_EXTERIOR_SCRIPT))
	var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node2D
	door.name = "Door"
	door.position = Vector2(0, 2)
	door.set("target_region", CabinLayout.CABIN_REGION)
	door.set("target_spawn", CabinLayout.FROM_FARM_SPAWN_ID)
	root.add_child(door)
	for child in root.get_children():
		child.owner = root
	_save_scene(root, CabinLayout.CABIN_SCENE_PATH)


# ---------------------------------------------------------------- interior

func _build_interior() -> void:
	var root := Node2D.new()
	root.name = "CabinInterior"
	root.set_script(load(CABIN_INTERIOR_SCRIPT))
	root.set("region_id", CabinLayout.CABIN_REGION)
	root.set_meta(&"furniture_area", CabinLayout.FURNITURE_AREA)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(TILESET_PATH)
	root.add_child(ground)
	_paint_interior(ground)
	var art := Sprite2D.new()
	art.name = "RoomArt"
	art.texture = load(ROOM_PNG)
	art.centered = false
	root.add_child(art)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	_instance(entities, BED_SCENE, "Bed", CabinLayout.BED_POSITION).set("piece_id", CabinLayout.BED_PIECE)
	for i in CabinLayout.CHAIRS.size():
		var chair := _instance(entities, FURNITURE_SCENE, ["ChairLeft", "ChairRight"][i], CabinLayout.CHAIRS[i][0])
		chair.set("piece_id", CabinLayout.CHAIRS[i][1])
		chair.set("orientation", CabinLayout.CHAIRS[i][2])
	_instance(entities, TABLE_SCENE, "Table", CabinLayout.TABLE_POSITION)
	var pickup := Node2D.new()
	pickup.name = "TablePickup"
	pickup.set_script(load(PICKUP_SCRIPT))
	pickup.position = CabinLayout.PICKUP_POSITION
	entities.add_child(pickup)
	for decor: Array in CabinLayout.DECOR:
		_instance(entities, decor[1], decor[0], decor[2])
	# O bau tambem pode ser recolhido depois de esvaziado (PlaceablePlacer).
	var chest := _instance(entities, CHEST_SCENE, "Chest", CabinLayout.CHEST_POSITION)
	chest.set("item_id", CabinLayout.CHEST_ITEM)
	chest.set("starting_items", CabinLayout.CHEST_ITEMS)
	chest.set_meta(&"placed_item", CabinLayout.CHEST_ITEM)
	var exit := _instance(entities, DOOR_SCENE, "ExitToFarm", CabinLayout.INTERIOR_EXIT)
	exit.set("target_region", CabinLayout.FARM_REGION)
	exit.set("target_spawn", CabinLayout.FROM_CABIN_SPAWN_ID)
	exit.set("walk_through", true)
	exit.set("trigger_size", CabinLayout.INTERIOR_EXIT_TRIGGER)
	root.add_child(_walls())
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	for id in [&"default", CabinLayout.FROM_FARM_SPAWN_ID]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = CabinLayout.INTERIOR_SPAWN
		marker.rotation = CabinLayout.INTERIOR_SPAWN_FACING
		spawns.add_child(marker)
	var wake := Marker2D.new()
	wake.name = "bed"
	wake.position = CabinLayout.WAKE_SPAWN
	wake.rotation = CabinLayout.WAKE_FACING
	spawns.add_child(wake)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, CabinLayout.INTERIOR_SCENE_PATH)


func _own_local(node: Node, root: Node) -> void:
	node.owner = root
	if not node.scene_file_path.is_empty():
		return
	for child in node.get_children():
		_own_local(child, root)


func _instance(parent: Node, path: String, node_name: String, position: Vector2) -> Node2D:
	var node := (load(path) as PackedScene).instantiate() as Node2D
	node.name = node_name
	node.position = position
	parent.add_child(node)
	return node


## O chao so' da' o tamanho do mapa a' camera; quem aparece e' o RoomArt.
func _paint_interior(ground: TileMapLayer) -> void:
	for y in CabinLayout.INTERIOR_SIZE.y:
		for x in CabinLayout.INTERIOR_SIZE.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(CabinArt.TILE_VOID, 0))


## Colisao das paredes: topo (viga + parede), laterais e base.
func _walls() -> StaticBody2D:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	walls.collision_mask = 0
	var room := CabinLayout.ROOM_RECT
	var t := CabinArt.TILE
	var left := room.position.x * t
	var right := room.end.x * t
	var top := room.position.y * t
	var bottom := room.end.y * t
	var width := right - left
	var specs := [
		[Vector2(width, 2 * t), Vector2(left + width * 0.5, top + t)],
		[Vector2(t, bottom - top), Vector2(left + t * 0.5, (top + bottom) * 0.5)],
		[Vector2(t, bottom - top), Vector2(right - t * 0.5, (top + bottom) * 0.5)],
		[Vector2(width, t), Vector2(left + width * 0.5, bottom - t * 0.5)],
	]
	for i in specs.size():
		var shape := _rect_shape(specs[i][0], specs[i][1])
		shape.name = "Wall%d" % i
		walls.add_child(shape)
	return walls


# ---------------------------------------------------------------- fazenda

func _apply_to_farm() -> void:
	var packed := load(FARM_SCENE) as PackedScene
	var root := packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	CabinLayout.apply_to_farm(root)
	_save_scene(root, FARM_SCENE)
