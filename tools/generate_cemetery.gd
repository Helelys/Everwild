extends SceneTree
## Monta scenes/world/regions/cemetery.tscn a partir de art_src/scenery/cemetery.json
## (escrito junto com a arte por art_src/scenery/cemetery.mjs). Rode os dois quando
## o mapa mudar; a cena e' refeita do zero:
##   godot --headless --path . --script res://tools/generate_cemetery.gd

const LAYOUT := "res://art_src/scenery/cemetery.json"
const ART := "res://art/farm/cemetery/%s.png"
const SCENE := "res://scenes/world/regions/cemetery.tscn"
const Palette := preload("res://scripts/art/palette.gd")
const TILE := 16
## A arte tem 2 px por px do jogo; o pe' fica 4 px de arte acima do fim da imagem.
const FINE := Vector2(0.5, 0.5)
const FOOT := 4.0
const EXIT_AT := Vector2(512, 824)
const FROM_BEACH := Vector2(512, 792)
const FROM_CRYPT := Vector2(512, 212)
const CRYPT_TEXT := "A porta da cripta está selada.\nUma luz fria respira do outro lado."

var _root: Node2D
var _glows := {}


func _initialize() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
	var size := Vector2(data["size"][0], data["size"][1])
	_root = Node2D.new()
	_root.name = "Cemetery"
	_root.set_script(load("res://scripts/world/region_base.gd"))
	_root.set("region_id", &"cemetery")
	_root.set("fine_art", true)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.visible = false
	ground.tile_set = load("res://assets/environment/ground_tileset.tres")
	for y in int(size.y) / TILE:
		for x in int(size.x) / TILE:
			ground.set_cell(Vector2i(x, y), 0, Vector2i.ZERO)
	_root.add_child(ground)
	for layer: Array in [["Soil", "ground"], ["PlazaFloor", "paving"], ["DeadGrass", "dead_grass"]]:
		var picture := Sprite2D.new()
		picture.name = layer[0]
		picture.texture = load(ART % layer[1])
		picture.centered = false
		picture.scale = FINE
		_root.add_child(picture)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	_root.add_child(entities)
	var bounds := StaticBody2D.new()
	bounds.name = "Bounds"
	bounds.collision_mask = 0
	for wall: Array in data["walls"]:
		_shape(bounds, Rect2(wall[0], wall[1], wall[2], wall[3]))
	entities.add_child(bounds)
	var lamps := PackedVector3Array()
	var count := {}
	for item: Dictionary in data["items"]:
		var art := String(item["art"])
		var kind := art.rstrip("0123456789_")
		count[kind] = int(count.get(kind, 0)) + 1
		var prop := _prop(item)
		prop.name = "%s_%03d" % [kind.to_pascal_case(), count[kind]]
		entities.add_child(prop)
		if item.has("light"):
			var light: Dictionary = item["light"]
			var at := prop.position + Vector2(light["at"][0], light["at"][1])
			lamps.append(Vector3(at.x, at.y, float(light["size"]) * 0.42))
	var way := (load("res://scenes/world/region_exit.tscn") as PackedScene).instantiate() as Node2D
	way.name = "ExitToBeach"
	way.position = EXIT_AT
	way.set("target_region", &"beach")
	way.set("target_spawn", &"from_cemetery")
	way.set("walk_through", true)
	way.set("trigger_size", Vector2(64, 16))
	entities.add_child(way)

	var grass := Node2D.new()
	grass.name = "GrassEncounters"
	grass.set_script(load("res://scripts/world/grass_encounter.gd"))
	grass.set("region_id", &"cemetery")
	grass.set("night", true)
	grass.set("fringe_light", Palette.DIRT_DARK)
	grass.set("fringe_mid", Palette.WOOD_MID)
	grass.set("fringe_highlight", Palette.DIRT_LIGHT)
	var cells := PackedVector2Array()
	for cell: Array in data["patch_cells"]:
		cells.append(Vector2(cell[0], cell[1]))
	grass.set("patch_cells", cells)
	_root.add_child(grass)

	var fog := Node2D.new()
	fog.name = "Fog"
	fog.set_script(load("res://scripts/world/cemetery_fog.gd"))
	fog.z_index = 20
	fog.set("area", size)
	fog.set("lamps", lamps)
	var paint := ShaderMaterial.new()
	paint.shader = load("res://assets/shaders/cemetery_fog.gdshader")
	paint.set_shader_parameter(&"clouds", load(ART % "fog"))
	fog.material = paint
	_root.add_child(fog)

	var spawns := Node2D.new()
	spawns.name = "Spawns"
	for id: String in ["default", "from_beach", "from_crypt"]:
		var marker := Marker2D.new()
		marker.name = id
		marker.position = FROM_CRYPT if id == "from_crypt" else FROM_BEACH
		marker.rotation = PI * 0.5 if id == "from_crypt" else -PI * 0.5
		spawns.add_child(marker)
	_root.add_child(spawns)
	for child in _root.get_children():
		_own(child)
	var packed := PackedScene.new()
	var err := packed.pack(_root)
	if err == OK:
		err = ResourceSaver.save(packed, SCENE)
	print("%s: %s | %d casas de arbusto, %d luzes, %s" % [SCENE, error_string(err), cells.size(), lamps.size(), count])
	_root.free()
	quit(1 if err != OK else 0)


## Objeto em pe': so' desenho, ou corpo solido quando tem "body" [largura, fundo].
func _prop(item: Dictionary) -> Node2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(ART % item["art"])
	sprite.scale = FINE
	sprite.offset = Vector2(0, FOOT - sprite.texture.get_height() * 0.5)
	sprite.flip_h = item.get("flip", false)
	var at := Vector2(item["x"], item["y"])
	if not item.has("body"):
		sprite.position = at
		return sprite
	var body := StaticBody2D.new()
	body.collision_mask = 0
	body.position = at
	sprite.name = "Sprite"
	body.add_child(sprite)
	var solid := Vector2(item["body"][0], item["body"][1])
	_shape(body, Rect2(-solid.x * 0.5, -solid.y, solid.x, solid.y))
	if item.has("light"):
		var data: Dictionary = item["light"]
		var light := PointLight2D.new()
		light.name = "Glow"
		light.position = Vector2(data["at"][0], data["at"][1])
		light.texture = _glow(int(data["size"]))
		light.color = Palette.ELEM_WATER if data["color"] == "ghost" else Palette.GOLD_LIGHT
		light.energy = data["energy"]
		body.add_child(light)
	if item["art"] == "crypt":
		body.set_script(load("res://scripts/world/notice_sign.gd"))
		body.set("text", CRYPT_TEXT)
		body.set("interact_range", 30.0)
		body.add_child(_prompt())
	return body


func _prompt() -> Label:
	var label := Label.new()
	label.name = "Prompt"
	label.visible = false
	label.z_index = 21
	label.position = Vector2(-20, -48)
	label.size = Vector2(40, 14)
	label.add_theme_font_size_override(&"font_size", 8)
	label.add_theme_color_override(&"font_color", Color(1, 0.9019608, 0.5019608, 1))
	label.add_theme_color_override(&"font_outline_color", Color(0.16862746, 0.12156863, 0.101960786, 1))
	label.add_theme_constant_override(&"outline_size", 2)
	label.text = "E"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _glow(size: int) -> GradientTexture2D:
	if not _glows.has(size):
		var gradient := Gradient.new()
		gradient.set_color(0, Color.WHITE)
		gradient.set_color(1, Color(1, 1, 1, 0))
		gradient.add_point(0.45, Color(1, 1, 1, 0.38))
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.width = size
		texture.height = size
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		_glows[size] = texture
	return _glows[size]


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
