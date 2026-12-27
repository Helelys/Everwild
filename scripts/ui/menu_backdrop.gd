extends Control
## Cenario da tela inicial (2026-12-20): crepusculo mistico sobre o vale.
##
## As camadas fixas sao PNGs de 1280x720 em pixel fino, mostrados pela metade
## (art/ui/title/, feitos por art_src/scenery/title.mjs). Aqui ganham movimento:
##   - estrelas que piscam e a aurora que pulsa e desliza devagar;
##   - nuvens atravessando o ceu em duas velocidades (paralaxe);
##   - a cachoeira rolando e a espuma no pe dela;
##   - o Rubi de Alma flutuando entre os pilares, com brilho pulsante e
##     faiscas subindo;
##   - os quatro Lumons iniciais na pedra, respirando em ritmos diferentes;
##   - petalas caindo da arvore, vaga-lumes no capim e a lanterna tremeluzindo.
## Tudo usa semente fixa: o cenario e' sempre o mesmo.

const Palette := preload("res://scripts/art/palette.gd")
const TitleLayout := preload("res://scripts/ui/title_layout.gd")
const DIR := "res://art/ui/title/"

const VIEW_SIZE := Vector2(640, 360)
const FALL_RECT := Rect2(443, 153, 20, 124)
const CRYSTAL_CENTER := Vector2(492, 112)
const LANTERN_CENTER := Vector2(562, 173)
## Quanto os pes dos Lumons afundam na grama (px), para nao parecerem flutuar.
const LUMON_SINK := 2.0
## Lumons na pedra: id, centro x, se fica atras (desenhado antes).
const LUMONS: Array = [
	[&"kaedron", 402.0, true],
	[&"nerith", 566.0, true],
	[&"sylvarn", 452.0, false],
	[&"varkhan", 508.0, false],
]
const STAR_COUNT := 36
const SPARK_COUNT := 14
const PETAL_COUNT := 10
const FIREFLY_COUNT := 18
const CLOUD_SPEED_FAR := 3.0
const CLOUD_SPEED_NEAR := 6.5
const FALL_SPEED := 34.0
const LAYOUT_SEED := 20261220

var _time: float = 0.0
var _aurora: TextureRect
var _clouds: Array[TextureRect] = []
var _cloud_speeds: Array[float] = []
var _crystal: TextureRect
var _crystal_glow: TextureRect
var _lantern_glow: TextureRect
var _lumons: Array[TextureRect] = []
var _lumon_phase: Array[float] = []
var _fx_back: Control
var _fx_fall: Control
var _fx_front: Control
var _fall_texture: Texture2D
var _stars: Array[Vector3] = []
var _sparks: Array[Vector3] = []
var _petals: Array[Vector3] = []
var _fireflies: Array[Vector3] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	var rng := RandomNumberGenerator.new()
	rng.seed = LAYOUT_SEED
	_add_layer("sky")
	_fx_back = _add_fx(_draw_stars)
	_aurora = _add_layer("aurora")
	for i in 4:
		var cloud := _add_layer("cloud_big" if i % 2 == 0 else "cloud_small")
		cloud.position = Vector2(rng.randf_range(0, VIEW_SIZE.x), rng.randf_range(70, 150) if i % 2 == 0 else rng.randf_range(30, 100))
		_clouds.append(cloud)
		_cloud_speeds.append(CLOUD_SPEED_FAR if i % 2 == 1 else CLOUD_SPEED_NEAR)
	_add_layer("landscape")
	_fall_texture = load(DIR + "waterfall.png") as Texture2D
	_fx_fall = _add_fx(_draw_waterfall)
	FineBox.dress(_fx_fall)
	_fx_fall.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_crystal_glow = _add_layer("crystal_glow")
	_crystal = _add_layer("crystal")
	_add_layer("foreground")
	_lantern_glow = _add_layer("lantern_glow")
	_lantern_glow.position = LANTERN_CENTER - _lantern_glow.size / 2.0
	for entry: Array in LUMONS:
		_add_lumon(entry[0], entry[1], rng)
	_fx_front = _add_fx(_draw_front_fx)
	for i in STAR_COUNT:
		_stars.append(Vector3(rng.randf_range(4, VIEW_SIZE.x - 4), rng.randf_range(4, 150), rng.randf_range(0, TAU)))
	for i in SPARK_COUNT:
		_sparks.append(Vector3(rng.randf_range(-14, 14), rng.randf_range(0, 1), rng.randf_range(0.6, 1.4)))
	for i in PETAL_COUNT:
		_petals.append(Vector3(rng.randf_range(0, 1), rng.randf_range(0, 1), rng.randf_range(0.7, 1.3)))
	for i in FIREFLY_COUNT:
		_fireflies.append(Vector3(rng.randf_range(10, 380), rng.randf_range(250, 345), rng.randf_range(0, TAU)))
	_update(0.0)


func _process(delta: float) -> void:
	_update(delta)


func _update(delta: float) -> void:
	_time += delta
	_aurora.modulate.a = 0.75 + 0.25 * sin(_time * 0.6)
	_aurora.position.x = 6.0 * sin(_time * 0.11)
	for i in _clouds.size():
		var cloud := _clouds[i]
		cloud.position.x -= _cloud_speeds[i] * delta
		if cloud.position.x < -cloud.size.x:
			cloud.position.x = VIEW_SIZE.x
	var bob := roundf(3.0 * sin(_time * 1.4))
	_crystal.position = (CRYSTAL_CENTER - _crystal.size / 2.0 + Vector2(0, bob)).round()
	_crystal_glow.position = (CRYSTAL_CENTER - _crystal_glow.size / 2.0 + Vector2(0, bob)).round()
	_crystal_glow.modulate.a = 0.65 + 0.35 * sin(_time * 2.1)
	_lantern_glow.modulate.a = 0.7 + 0.15 * sin(_time * 7.0) + 0.1 * sin(_time * 13.0)
	for i in _lumons.size():
		# Respirar: o corpo estica 1 px de altura, com os pes fixos no chao.
		var breath := 1.0 + 0.025 * sin(_time * 2.2 + _lumon_phase[i])
		_lumons[i].scale = Vector2(1.0, breath)
	_fx_back.queue_redraw()
	_fx_fall.queue_redraw()
	_fx_front.queue_redraw()


func _add_layer(file: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = file.to_pascal_case()
	rect.texture = load(DIR + file + ".png") as Texture2D
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.size = rect.texture.get_size() * FineBox.UNIT
	FineBox.dress(rect)
	add_child(rect)
	return rect


func _add_fx(painter: Callable) -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.size = VIEW_SIZE
	layer.draw.connect(painter.bind(layer))
	add_child(layer)
	return layer


func _add_lumon(id: StringName, center_x: float, rng: RandomNumberGenerator) -> void:
	var path := "res://art/%s/%s_portrait.png" % [id, id]
	if not ResourceLoader.exists(path):
		return
	var rect := TextureRect.new()
	rect.name = "Lumon" + String(id).capitalize()
	LumonArt.show(rect, load(path) as Texture2D)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.position = Vector2(roundf(center_x - rect.size.x / 2.0), roundf(TitleLayout.ground_top(center_x) + LUMON_SINK) - rect.size.y)
	rect.pivot_offset = Vector2(rect.size.x / 2.0, rect.size.y)
	add_child(rect)
	_lumons.append(rect)
	_lumon_phase.append(rng.randf_range(0.0, TAU))


## Quantos Lumons aparecem na tela (para testes).
func get_lumon_count() -> int:
	return _lumons.size()


# --- Efeitos desenhados -----------------------------------------------------

## Encaixa no pixel de arte (meio pixel da tela).
static func _snap(at: Vector2) -> Vector2:
	return at.snappedf(FineBox.UNIT)

func _draw_stars(layer: Control) -> void:
	for star: Vector3 in _stars:
		var a := 0.5 + 0.5 * sin(_time * 1.7 + star.z)
		if a < 0.35:
			continue
		var p := _snap(Vector2(star.x, star.y))
		var col: Color = Palette.PETAL_WHITE
		col.a = a
		layer.draw_rect(Rect2(p, Vector2.ONE * 0.5), col)
		if a > 0.85:
			var glow: Color = Palette.BLUEBELL_LIGHT
			glow.a = a * 0.7
			for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				layer.draw_rect(Rect2(p + d * 0.5, Vector2.ONE * 0.5), glow)


func _draw_waterfall(layer: Control) -> void:
	var scroll := fmod(_time * FALL_SPEED, 64.0)
	layer.draw_texture_rect_region(_fall_texture, FALL_RECT,
		Rect2(Vector2(0, -scroll) / FineBox.UNIT, FALL_RECT.size / FineBox.UNIT))
	# Espuma que borbulha no pe da cachoeira.
	var foam: Color = Palette.PETAL_WHITE
	for i in 9:
		var phase := fmod(_time * 1.3 + i * 0.37, 1.0)
		var x := FALL_RECT.position.x - 6.0 + fmod(i * 5.3, FALL_RECT.size.x + 12.0)
		var y := FALL_RECT.end.y - 1.0 - phase * 6.0
		foam.a = 1.0 - phase
		layer.draw_rect(Rect2(_snap(Vector2(x, y)), Vector2(1.5, 1)), foam)


func _draw_front_fx(layer: Control) -> void:
	# Faiscas do Rubi de Alma subindo e sumindo.
	for spark: Vector3 in _sparks:
		var t := fmod(spark.y + _time * 0.35 * spark.z, 1.0)
		var p := CRYSTAL_CENTER + Vector2(spark.x + 4.0 * sin(t * TAU + spark.x), 18.0 - t * 70.0)
		var col: Color = Palette.RUBY_HIGHLIGHT if int(spark.x) % 2 == 0 else Palette.GOLD_BRIGHT
		col.a = sin(t * PI)
		layer.draw_rect(Rect2(_snap(p), Vector2.ONE), col)
	# Petalas caindo da copa da arvore, levadas pelo vento para a esquerda.
	for petal: Vector3 in _petals:
		var t := fmod(petal.y + _time * 0.07 * petal.z, 1.0)
		var start := Vector2(520.0 + petal.x * 120.0, 60.0 + petal.x * 50.0)
		var p := start + Vector2(-t * 260.0, t * 270.0 + 6.0 * sin(t * 12.0 + petal.x * 5.0))
		var col: Color = Palette.FLOWER_PINK if petal.z > 1.0 else Palette.LEAF_LIGHT
		col.a = 1.0 - smoothstep(0.85, 1.0, t)
		layer.draw_rect(Rect2(_snap(p), Vector2(2, 1) if int(t * 9.0) % 2 == 0 else Vector2(1, 2)), col)
	# Vaga-lumes no capim, piscando devagar.
	for fly: Vector3 in _fireflies:
		var a := 0.5 + 0.5 * sin(_time * 1.3 + fly.z)
		if a < 0.3:
			continue
		var p := Vector2(fly.x + 6.0 * sin(_time * 0.4 + fly.z), fly.y + 4.0 * cos(_time * 0.5 + fly.z))
		var col: Color = Palette.GOLD_BRIGHT
		col.a = a
		layer.draw_rect(Rect2(_snap(p), Vector2.ONE), col)
		if a > 0.8:
			var halo: Color = Palette.GOLD
			halo.a = 0.35
			layer.draw_rect(Rect2(_snap(p) - Vector2.ONE * 0.5, Vector2(2, 2)), halo)
