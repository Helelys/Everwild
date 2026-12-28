class_name MapLumon
extends Node2D
## Lumon pequeno que anda pelo mapa (2026-12-28): no campo de um totem, como
## ajudante solto ou atras do jogador (CompanionLumon). Anda, para,
## faz o servico no lugar e segue. De noite dorme. Sem colisao (nunca prende o
## jogador) e so' visual: quem trabalha de verdade sao as regras da manha.
##
## Arte: art/<id>/<id>_walk_sheet.png, com passos desenhados de lado, frente e
## costas (art_src/lumons/andar.mjs). Quem ainda nao tem usa a provisoria
## <id>_map_sheet.png (mapa.mjs), que so' tem frente e costas e anda pulando.

enum State { REST, WALK, WORK, SLEEP }

const Palette := preload("res://scripts/art/palette.gd")
const GROUP: StringName = &"map_lumons"
const FRAME := Vector2i(100, 72)
const COLUMNS := 6
## Linhas da folha.
const ANIMS: Array[StringName] = [&"front", &"back", &"work", &"sleep"]
const FPS := {&"front": 8.0, &"back": 8.0, &"work": 8.0, &"sleep": 2.0}
## Folha com passos.
const WALK_FRAME := Vector2i(96, 80)
const WALK_COLUMNS := 8
const WALK_ANIMS: Array[StringName] = [&"side", &"front", &"back", &"work", &"sleep", &"idle"]
const WALK_FPS := {&"side": 12.0, &"front": 12.0, &"back": 12.0, &"work": 8.0, &"sleep": 5.0, &"idle": 7.0}
const WALK_FEET := Vector2(0, -36)
## Na diagonal, prefere o lado ate' esta inclinacao.
const SIDE_BIAS := 0.8
## Do meio do quadro ate' os pes, em pixels finos.
const FEET := Vector2(0, -32)
const HOP_HEIGHT := 3.0
const HOP_RATE := 11.0
const SHADOW_SIZE := Vector2(10, 3.5)
const SHADOW_ALPHA := 0.22

## Noite agora (main.gd atualiza): quem nasce de noite ja' aparece dormindo.
static var night_now := false
static var _frames: Dictionary = {}

## () -> Array[Vector2]: lugares de servico, em coordenadas globais.
var spots: Callable
## (de, ate') -> PackedVector2Array; vazio ou sem ligar = linha reta.
var route: Callable
## Para onde olhar trabalhando (o totem no meio); null = como chegou.
var focus: Variant = null
## Efeito do servico (ToolFx.KIND_*; &"" = nenhum).
var fx: StringName = &""
## Onde dorme (global).
var bed := Vector2.ZERO

var _id: StringName = &""
var _look := 0
var _state := State.REST
var _wait := 0.0
var _path := PackedVector2Array()
var _hop := 0.0
var _worked := false
var _night := false
var _rng := RandomNumberGenerator.new()
var _sprite: AnimatedSprite2D


## Quadros do Lumon pequeno (montados uma vez por desenho). null sem folha.
static func frames_of(id: StringName, look: int = 0) -> SpriteFrames:
	var data := MonsterCatalog.get_monster(id)
	if data == null:
		return null
	var art := data.art_id(look)
	if _frames.has(art):
		return _frames[art]
	var frames := _cut("res://art/%s/%s_walk_sheet.png" % [art, art], WALK_ANIMS, WALK_FPS, WALK_FRAME, WALK_COLUMNS, WALK_FEET)
	if frames != null:
		# Deita uma vez e fica deitado.
		frames.set_animation_loop_mode(&"sleep", SpriteFrames.LOOP_NONE)
	else:
		frames = _cut("res://art/%s/%s_map_sheet.png" % [art, art], ANIMS, FPS, FRAME, COLUMNS, FEET)
	if frames != null:
		_frames[art] = frames
	return frames


static func _cut(path: String, anims: Array[StringName], fps: Dictionary, size: Vector2i, columns: int, feet: Vector2) -> SpriteFrames:
	if not ResourceLoader.exists(path, "Texture2D"):
		return null
	var sheet := load(path) as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for row in anims.size():
		frames.add_animation(anims[row])
		frames.set_animation_speed(anims[row], fps[anims[row]])
		for column in columns:
			var piece := AtlasTexture.new()
			piece.atlas = sheet
			piece.region = Rect2(Vector2(column, row) * Vector2(size), size)
			frames.add_frame(anims[row], piece)
	frames.set_meta(FineSprite.META_OFFSET, feet)
	return frames


## Tem passos desenhados (senao, anda pulando).
func has_steps() -> bool:
	return _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"side")


func setup(id: StringName, look: int, at: Vector2) -> void:
	_id = id
	_look = look
	_rng.seed = hash("%s_%d_%d" % [id, roundi(at.x), roundi(at.y)])
	position = at
	bed = at


func _ready() -> void:
	add_to_group(GROUP)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	add_child(_sprite)
	var frames := frames_of(_id, _look)
	if frames != null:
		FineSprite.dress(_sprite, frames)
	_night = night_now
	if _night:
		_sleep()
	else:
		_rest()


func get_lumon() -> StringName:
	return _id


func get_look() -> int:
	return _look


func get_state() -> State:
	return _state


func _physics_process(delta: float) -> void:
	step(delta)


## Vive `delta` segundos (os testes chamam direto).
func step(delta: float) -> void:
	match _state:
		State.REST:
			_wait -= delta
			if _wait <= 0.0:
				_go_somewhere()
		State.WORK:
			_wait -= delta
			if not _worked and _wait <= LumonWorkConfig.shared().work_time * 0.5:
				_worked = true
				if fx != &"":
					ToolFx.spawn(get_parent(), global_position + _work_offset(), fx)
			if _wait <= 0.0:
				_rest()
		State.WALK:
			_walk(delta, LumonWorkConfig.shared().walk_speed)
			if _path.is_empty():
				if _night:
					_sleep()
				else:
					_work()


## Noite: volta para dormir. Dia: acorda.
func set_night(night: bool) -> void:
	if night == _night:
		return
	_night = night
	if not is_node_ready():
		return
	if night:
		walk_to(bed)
	else:
		_rest()


## Vai ate' `point` (global), pelo caminho de `route` se houver.
func walk_to(point: Vector2) -> void:
	_path = route.call(global_position, point) if route.is_valid() else PackedVector2Array()
	if _path.is_empty():
		_path = PackedVector2Array([point])
	_state = State.WALK


func _go_somewhere() -> void:
	var places: Array = spots.call() if spots.is_valid() else []
	if places.is_empty():
		_rest()
		return
	walk_to(places[_rng.randi_range(0, places.size() - 1)])


## Anda ate' `speed * delta` pelo caminho, virando.
func _walk(delta: float, speed: float) -> void:
	var left := speed * delta
	while left > 0.0 and not _path.is_empty():
		var way := _path[0] - global_position
		if way.length() <= left:
			left -= way.length()
			global_position = _path[0]
			_path.remove_at(0)
			continue
		_face(way)
		global_position += way.normalized() * left
		left = 0.0
	if has_steps():
		# Passos no ritmo da velocidade: os pes nao patinam.
		_sprite.speed_scale = maxf(1.0, speed / LumonWorkConfig.shared().walk_speed)
		return
	_hop += delta * HOP_RATE
	_sprite.position.y = -absf(sin(_hop)) * HOP_HEIGHT


func _face(way: Vector2) -> void:
	if has_steps():
		if absf(way.x) >= absf(way.y) * SIDE_BIAS:
			_play(&"side")
			_sprite.flip_h = way.x > 0.0
		else:
			_play(&"back" if way.y < 0.0 else &"front")
			_sprite.flip_h = false
		return
	var up := way.y < 0.0 and absf(way.y) > absf(way.x)
	_play(&"back" if up else &"front")
	if absf(way.x) > 0.5:
		# De frente, a folha olha para a esquerda; de costas, para a direita.
		_sprite.flip_h = (way.x > 0.0) != up


func _play(anim: StringName) -> void:
	if _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(anim):
		_sprite.speed_scale = 1.0
		_sprite.play(anim)


## Parado no lugar.
func _stand() -> void:
	_sprite.position.y = 0.0
	_play(&"idle" if has_steps() else &"front")


func _rest() -> void:
	var time := LumonWorkConfig.shared().rest_time
	_state = State.REST
	_wait = _rng.randf_range(time.x, time.y)
	_stand()


func _work() -> void:
	_state = State.WORK
	_wait = LumonWorkConfig.shared().work_time
	_worked = false
	_sprite.position.y = 0.0
	if focus is Vector2:
		_sprite.flip_h = (focus as Vector2).x > global_position.x
	_play(&"work")


func _sleep() -> void:
	_state = State.SLEEP
	_path.clear()
	global_position = bed
	_sprite.position.y = 0.0
	_play(&"sleep")


## Onde sai o efeito: entre ele e o que trabalha.
func _work_offset() -> Vector2:
	if focus is Vector2:
		return ((focus as Vector2) - global_position) * 0.6 + Vector2(0, -4)
	return Vector2(10.0 if _sprite.flip_h else -10.0, -2)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, SHADOW_SIZE.y / SHADOW_SIZE.x))
	draw_circle(Vector2(0, -4), SHADOW_SIZE.x, Color(Palette.INK_DARK, SHADOW_ALPHA))
