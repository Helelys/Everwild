extends SceneTree
## Gruta das Mares (2026-12-22): a caverna da ilha onde mora o Thalassor.
## Uso (o PNG precisa ser importado entre "art" e "scenes"):
##   godot --headless --path . --script res://tools/generate_grotto.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_grotto.gd -- scenes
##
## "art": a agua do lago e do canal (as faixas da arte de ondas do usuario,
## mais escuras: agua funda de caverna) em res://art/beach/.
## "scenes": scenes/world/regions/tidal_grotto.tscn. Uma camara oval com o chao
## e o paredao da caverna (o mesmo gerador de paredes dos andares, CaveLayout),
## o lago no alto (onde o Thalassor surge), o pedestal na frente dele, e o
## canal embaixo com o barco do pescador, que volta para o pier da praia.

const CaveLayout := preload("res://scripts/cave/cave_layout.gd")
const BeachArt := preload("res://tools/beach_art.gd")
const FisherArt := preload("res://tools/fisher_art.gd")
const Palette := preload("res://scripts/art/palette.gd")

const T := 16
const SIZE := Vector2i(30, 22)
const SEED := 20261222
const SCENE := "res://scenes/world/regions/tidal_grotto.tscn"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"
const SPOT_SCRIPT := "res://scripts/world/interact_spot.gd"
const TILESET := "res://assets/environment/cave/tiles.tres"
const SOLID_TILE := Vector2i(4, 0)
const FLOOR_VARIANTS := 4
const POOL_PNG := BeachArt.OUT_DIR + "grotto_pool.png"
const CHANNEL_PNG := BeachArt.OUT_DIR + "grotto_channel.png"
const BOAT_PNG := BeachArt.OUT_DIR + "boat.png"
const PEDESTAL_PNG := BeachArt.OUT_DIR + "tide_pedestal.png"

## Camara (celulas): elipse aberta e o canal ate' a borda de baixo.
const ROOM_CENTER := Vector2(15.0, 10.0)
const ROOM_RADIUS := Vector2(12.6, 8.4)
const CHANNEL := Rect2i(13, 16, 4, 6)
## Lago (px): centro e raios; o Thalassor surge no meio dele.
const POOL_CENTER := Vector2(240, 104)
const POOL_RADIUS := Vector2(66, 34)
## Agua do canal (px) e o barco dentro dela.
const CHANNEL_WATER := Rect2(208, 290, 64, 62)
const BOAT_POS := Vector2(240, 334)
const PEDESTAL_POS := Vector2(240, 176)
const FROM_BOAT_SPAWN := Vector2(240, 270)
const THALASSOR_SPOT := Vector2(240, 94)

var _failures := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("art"):
		_art()
	if args.has("scenes"):
		_scene()
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- arte

func _art() -> void:
	var strips: Array = BeachArt.wave_rows()[2]
	var pool_size := Vector2i(POOL_RADIUS * 2.0) + Vector2i(4, 4)
	_save(_water(strips, pool_size, func(p: Vector2) -> bool:
		var d := (p - Vector2(pool_size) / 2.0) / POOL_RADIUS
		var a := d.angle()
		return d.length() < 1.0 + 0.05 * sin(a * 4.0) + 0.03 * sin(a * 7.0 + 1.0)), POOL_PNG)
	_save(_water(strips, Vector2i(CHANNEL_WATER.size), func(p: Vector2) -> bool:
		return p.y > 3.0 + 2.0 * sin(p.x * 0.3)), CHANNEL_PNG)


## Agua funda: as faixas de onda escurecidas, so' onde `inside` diz; borda de
## cima mais clara (o brilho da luz que entra) e de baixo mais escura.
static func _water(strips: Array, size: Vector2i, inside: Callable) -> Image:
	var base := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	base.fill((strips[0] as Image).get_pixel(2, 2))
	var y := -6
	var row := 0
	while y < size.y:
		var x := -((row * 23) % 40)
		var i := row
		while x < size.x:
			var strip: Image = strips[i % strips.size()]
			base.blend_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(x, y))
			x += strip.get_width() - 6
			i += 1
		y += 16
		row += 1
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for py in size.y:
		for px in size.x:
			var p := Vector2(px + 0.5, py + 0.5)
			if not inside.call(p):
				continue
			var c := base.get_pixel(px, py).darkened(0.28)
			if not inside.call(p + Vector2(0, -2)):
				c = c.lightened(0.4)
			elif not inside.call(p + Vector2(0, 2)):
				c = c.darkened(0.25)
			img.set_pixel(px, py, c)
	return img


# ---------------------------------------------------------------- cena

static func _open() -> PackedByteArray:
	var open := PackedByteArray()
	open.resize(SIZE.x * SIZE.y)
	for y in SIZE.y:
		for x in SIZE.x:
			var d := (Vector2(x + 0.5, y + 0.5) - ROOM_CENTER) / ROOM_RADIUS
			var inside := d.length() < 1.0 or CHANNEL.has_point(Vector2i(x, y))
			open[y * SIZE.x + x] = 1 if inside else 0
	return open


func _scene() -> void:
	var root := Node2D.new()
	root.name = "TidalGrotto"
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", &"tidal_grotto")
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(TILESET)
	root.add_child(ground)
	var walls := TileMapLayer.new()
	walls.name = "Walls"
	walls.tile_set = load(TILESET)
	root.add_child(walls)
	var water := Node2D.new()
	water.name = "Water"
	root.add_child(water)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	var open := _open()
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, Vector2i(rng.randi_range(0, FLOOR_VARIANTS - 1), 0))
			if open[y * SIZE.x + x] == 0:
				walls.set_cell(cell, 0, SOLID_TILE)
	var index := 0
	for wall: Dictionary in CaveLayout._walls(open, SIZE, {"cell": Vector2i(-99, -99), "span": Vector2.ZERO}, rng):
		index += 1
		var sprite := Sprite2D.new()
		sprite.name = "Wall_%03d" % index
		sprite.texture = load(CaveLayout.wall_texture(wall["piece"]))
		sprite.centered = false
		sprite.region_enabled = true
		var region: Rect2i = wall["region"]
		sprite.region_rect = Rect2(region)
		sprite.position = wall["pos"]
		sprite.offset = Vector2(0, -region.size.y)
		sprite.flip_h = bool(wall["flip"])
		entities.add_child(sprite)

	# Lago (com colisao: o jogador fica na beira) e o canal do barco.
	var pool := Sprite2D.new()
	pool.name = "Pool"
	pool.texture = load(POOL_PNG)
	pool.position = POOL_CENTER
	water.add_child(pool)
	var channel := Sprite2D.new()
	channel.name = "Channel"
	channel.texture = load(CHANNEL_PNG)
	channel.centered = false
	channel.position = CHANNEL_WATER.position
	water.add_child(channel)
	var shores := StaticBody2D.new()
	shores.name = "Shores"
	shores.collision_mask = 0
	var poly := CollisionPolygon2D.new()
	poly.name = "PoolShape"
	var points := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		points.append(POOL_CENTER + Vector2(cos(a) * (POOL_RADIUS.x - 2.0), sin(a) * (POOL_RADIUS.y - 4.0)))
	poly.polygon = points
	shores.add_child(poly)
	var channel_shape := CollisionShape2D.new()
	channel_shape.name = "ChannelShape"
	var rect := RectangleShape2D.new()
	rect.size = CHANNEL_WATER.size - Vector2(0, 6)
	channel_shape.shape = rect
	channel_shape.position = CHANNEL_WATER.get_center() + Vector2(0, 3)
	shores.add_child(channel_shape)
	entities.add_child(shores)

	var marker := Marker2D.new()
	marker.name = "ThalassorSpot"
	marker.position = THALASSOR_SPOT
	root.add_child(marker)

	entities.add_child(_spot("Pedestal", &"altar", PEDESTAL_POS, PEDESTAL_PNG, FisherArt.PEDESTAL_SIZE,
		Vector2(16, 8), 28.0, &"", &""))
	entities.add_child(_spot("Boat", &"boat", BOAT_POS, BOAT_PNG, FisherArt.BOAT_SIZE,
		Vector2(18, 30), 56.0, &"beach", &"from_boat"))
	for id: String in ["default", "from_boat"]:
		var spawn := Marker2D.new()
		spawn.name = id
		spawn.position = FROM_BOAT_SPAWN
		spawn.rotation = -PI * 0.5
		spawns.add_child(spawn)
	for child in root.get_children():
		_own(child, root)
	_save_scene(root, SCENE)


static func _spot(spot_name: String, kind: StringName, at: Vector2, png: String, size: Vector2i,
		body: Vector2, reach: float, region: StringName, spawn: StringName) -> StaticBody2D:
	var spot := StaticBody2D.new()
	spot.name = spot_name
	spot.collision_mask = 0
	spot.set_script(load(SPOT_SCRIPT))
	spot.set("kind", kind)
	spot.set("target_region", region)
	spot.set("target_spawn", spawn)
	spot.set("interact_range", reach)
	spot.position = at
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(png)
	sprite.offset = Vector2(0, -size.y / 2.0 + 2.0)
	spot.add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = body
	shape.shape = rect
	shape.position = Vector2(0, -body.y / 2.0)
	spot.add_child(shape)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.visible = false
	prompt.text = "E"
	prompt.offset_left = -20.0
	prompt.offset_right = 20.0
	prompt.offset_top = -size.y - 14.0
	prompt.offset_bottom = -size.y
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_constant_override("outline_size", 2)
	spot.add_child(prompt)
	return spot


static func _own(node: Node, root: Node) -> void:
	node.owner = root
	for child in node.get_children():
		_own(child, root)


func _save(img: Image, path: String) -> void:
	var err := img.save_png(ProjectSettings.globalize_path(path))
	print("%s: %s" % [path, error_string(err)])
	_failures += int(err != OK)


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	_failures += int(err != OK)
	root.free()
