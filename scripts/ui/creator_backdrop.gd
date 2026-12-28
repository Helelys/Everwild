extends Control
## Fundo da criacao de personagem (2026-12-27): o sitio de dia, com nuvens
## passando, folhas caindo das arvores e brilhos no riacho.
##
## A arte e' de 1280x720 em pixel fino (art/ui/creator/, feita por
## art_src/scenery/creator.mjs), mostrada pela metade. Semente fixa: o cenario
## e' sempre o mesmo.

const Palette := preload("res://scripts/art/palette.gd")
const DIR := "res://art/ui/creator/"
const VIEW_SIZE := Vector2(640, 360)
const LAYOUT_SEED := 20261227
## Nuvens soltas: [arquivo, x inicial, y, velocidade em px por segundo].
const CLOUDS: Array = [["cloud_big", 250.0, 14.0, 3.2], ["cloud_small", 470.0, 34.0, 2.0], ["cloud_small", 150.0, 52.0, 1.6]]
const LEAF_COUNT := 12
## Faixas das copas (x inicial e final) de onde as folhas caem.
const LEAF_BANDS: Array[Vector2] = [Vector2(0, 130), Vector2(500, 640)]
const LEAF_TOP := 90.0
const LEAF_FALL := 240.0
const LEAF_SPEED := 0.07
## Pontos do riacho que brilham, em pixels da tela.
const GLINTS: Array[Vector2] = [Vector2(414, 330), Vector2(432, 345), Vector2(456, 322), Vector2(470, 351), Vector2(424, 314), Vector2(446, 338)]
const GLINT_SPEED := 1.7

var _time: float = 0.0
var _clouds: Array[TextureRect] = []
var _leaves: Array[Vector3] = []
var _fx: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_add_layer("sky")
	for entry: Array in CLOUDS:
		var cloud := _add_layer(entry[0])
		cloud.position = Vector2(entry[1], entry[2])
		_clouds.append(cloud)
	_add_layer("landscape")
	_fx = Control.new()
	_fx.name = "Fx"
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	var rng := RandomNumberGenerator.new()
	rng.seed = LAYOUT_SEED
	for i in LEAF_COUNT:
		var band := LEAF_BANDS[i % LEAF_BANDS.size()]
		_leaves.append(Vector3(rng.randf_range(band.x, band.y), rng.randf(), rng.randf_range(0.7, 1.3)))


func _process(delta: float) -> void:
	_time += delta
	for i in _clouds.size():
		var cloud := _clouds[i]
		cloud.position.x -= float(CLOUDS[i][3]) * delta
		if cloud.position.x < -cloud.size.x:
			cloud.position.x = VIEW_SIZE.x
	_fx.queue_redraw()


func _add_layer(file: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(DIR + file + ".png") as Texture2D
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.size = rect.texture.get_size() * FineBox.UNIT
	FineBox.dress(rect)
	add_child(rect)
	return rect


func _draw_fx() -> void:
	for i in _leaves.size():
		var leaf := _leaves[i]
		var fall := fposmod(leaf.y + _time * LEAF_SPEED * leaf.z, 1.0)
		var at := Vector2(leaf.x + 9.0 * sin(_time * 1.3 * leaf.z + i), LEAF_TOP + LEAF_FALL * fall)
		var alpha := minf(1.0, minf(fall, 1.0 - fall) * 8.0)
		var color := Palette.LEAF_HIGHLIGHT if i % 3 else Palette.GOLD
		# A folha gira: ora larga, ora de lado.
		var wide := sin(_time * 3.0 * leaf.z + i) > 0.0
		_fx.draw_rect(Rect2(at.snappedf(0.5), Vector2(2.5, 1.0) if wide else Vector2(1.0, 2.0)), Color(color, alpha))
	for i in GLINTS.size():
		var shine := sin(_time * GLINT_SPEED + i * 1.9)
		if shine > 0.55:
			var color := Color(Color.WHITE, (shine - 0.55) * 2.0)
			_fx.draw_rect(Rect2(GLINTS[i] - Vector2(1.5, 0), Vector2(3.5, 0.5)), color)
			_fx.draw_rect(Rect2(GLINTS[i] - Vector2(0, 1.0), Vector2(0.5, 2.5)), color)
