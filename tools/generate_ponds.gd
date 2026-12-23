extends SceneTree
## Lagos de pesca da fazenda e da floresta (2026-12-23): a agua do mar da praia
## (art/beach/sea_N.png), mais verde e calma, dentro de um contorno irregular
## com margem de terra. Gera os quadros e as cenas; as cenas das regioes so'
## apontam para elas.
## Uso: godot --headless --path . --script res://tools/generate_ponds.gd
##      (rode com --import antes da segunda vez, para as cenas acharem os quadros)

const OUT := "res://art/fishing/ponds/"
const FRAMES := 5
const FPS := 3.0
const POINTS := 40
const PONDS := {
	&"farm": {"size": Vector2i(100, 66), "wobble": [0.06, 0.05, 1.2, 0.4], "tint": Color("3f8f9e")},
	&"forest": {"size": Vector2i(116, 68), "wobble": [0.07, 0.06, 2.6, 1.9], "tint": Color("2f7a78")},
}
const BANK := Color("8a6444")
const BANK_LIGHT := Color("ab8058")
const BANK_DARK := Color("4f3726")
const DEEP := Color("1f4f63")
const LILY := Color("5fae4c")
const LILY_DARK := Color("2f6a33")
const FLOWER := Color("f0a8c8")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for id: StringName in PONDS:
		for f in FRAMES:
			_frame(id, f).save_png(ProjectSettings.globalize_path("%s%s_%d.png" % [OUT, id, f]))
	if ResourceLoader.exists("%sfarm_0.png" % OUT):
		for id: StringName in PONDS:
			_scene(id)
	else:
		print("quadros gerados; importe e rode de novo para as cenas")
	quit()


## Contorno da agua, com o centro em zero. `grow`: px para fora.
func _shore(id: StringName, grow: float) -> PackedVector2Array:
	var data: Dictionary = PONDS[id]
	var half := Vector2(data["size"]) * 0.5 - Vector2(8, 8) + Vector2(grow, grow)
	var w: Array = data["wobble"]
	var out := PackedVector2Array()
	for i in POINTS:
		var a := TAU * i / POINTS
		var r: float = 1.0 - w[0] - w[1] + w[0] * sin(3.0 * a + w[2]) + w[1] * sin(5.0 * a + w[3])
		out.append((Vector2(cos(a), sin(a)) * half * r).snappedf(0.1))
	return out


func _frame(id: StringName, f: int) -> Image:
	var data: Dictionary = PONDS[id]
	var size: Vector2i = data["size"]
	var sea := Image.load_from_file(ProjectSettings.globalize_path("res://art/beach/sea_%d.png" % f))
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var water := _shore(id, 0.0)
	var bank := _shore(id, 4.0)
	var rim := _shore(id, 5.5)
	for y in size.y:
		for x in size.x:
			var p := Vector2(x + 0.5, y + 0.5) - Vector2(size) * 0.5
			if Geometry2D.is_point_in_polygon(p, water):
				var c := sea.get_pixel(200 + x, 60 + y)
				c = c.lerp(data["tint"], 0.55)
				# Sombra da margem de cima dentro da agua.
				if not Geometry2D.is_point_in_polygon(p - Vector2(0, 3), water):
					c = DEEP
				elif not Geometry2D.is_point_in_polygon(p + Vector2(0, 2), water):
					c = c.lightened(0.25)
				image.set_pixel(x, y, c)
			elif Geometry2D.is_point_in_polygon(p, bank):
				image.set_pixel(x, y, BANK_LIGHT if Geometry2D.is_point_in_polygon(p + Vector2(0, 2), water) or p.y > 0.0 and Geometry2D.is_point_in_polygon(p - Vector2(0, 2), water) else BANK)
			elif Geometry2D.is_point_in_polygon(p, rim):
				image.set_pixel(x, y, BANK_DARK)
	for at: Vector2i in [Vector2i(-24, -7), Vector2i(-14, -3), Vector2i(18, 8)]:
		_lily(image, size / 2 + at, at.x < -20)
	return image


func _lily(image: Image, at: Vector2i, flower: bool) -> void:
	for y in range(-2, 3):
		for x in range(-4, 5):
			if x * x / 16.0 + y * y / 4.0 <= 1.05 and not (x > 1 and y == 0):
				image.set_pixelv(at + Vector2i(x, y), LILY_DARK if y == 2 or x == -4 else LILY)
	if flower:
		for p: Vector2i in [Vector2i(-1, -1), Vector2i(0, -2), Vector2i(1, -1), Vector2i(0, 0)]:
			image.set_pixelv(at + p, FLOWER)
		image.set_pixelv(at + Vector2i(0, -1), Color("fff0b0"))


func _scene(id: StringName) -> void:
	var root := FishingWater.new()
	root.name = "Pond"
	root.place = id
	root.shore = _shore(id, 0.0)
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", FPS)
	for f in FRAMES:
		frames.add_frame(&"default", load("%s%s_%d.png" % [OUT, id, f]))
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Water"
	sprite.sprite_frames = frames
	sprite.autoplay = "default"
	root.add_child(sprite)
	var body := StaticBody2D.new()
	body.name = "Body"
	body.collision_mask = 0
	root.add_child(body)
	var shape := CollisionPolygon2D.new()
	shape.name = "Shape"
	shape.polygon = _shore(id, 3.0)
	body.add_child(shape)
	for node: Node in [sprite, body, shape]:
		node.owner = root
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/world/props/pond_%s.tscn" % id)
	root.free()
