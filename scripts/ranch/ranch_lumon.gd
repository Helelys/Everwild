class_name RanchLumon
extends Node2D
## Um Lumon de criacao solto na sala (galinheiro, celeiro) (2026-12-22): passeia, cisca e, de noite, vai
## para a palha dormir. Nao tem colisao (nunca prende o jogador na sala) e anda
## em linha reta dentro de `bounds`, que nao tem moveis.

enum State { REST, WALK, SLEEP }

## Quantos sorteios tenta para nao parar em cima de outro.
const TARGET_TRIES := 60
const ANIM_REST: StringName = &"peck"
const ANIM_SLEEP: StringName = &"sleep"

## Area do passeio (coordenadas do pai).
var bounds := Rect2()
## Lugar dele na palha.
var bed := Vector2.ZERO
var speed := 14.0
var rest_time := Vector2(1.0, 3.5)
var personal_space := 30.0

var _state := State.REST
var _target := Vector2.ZERO
var _wait := 0.0
var _night := false
var _frames: SpriteFrames
var _rng := RandomNumberGenerator.new()
## Todos os da sala (a mesma lista da RanchInterior).
var _flock: Array[RanchLumon] = []

@onready var _sprite: AnimatedSprite2D = $Sprite


## Prepara o Lumon (a sala chama antes de por na arvore). `seed_value` fixa o passeio.
func setup(bed_position: Vector2, config: RanchConfig, seed_value: int, flock: Array[RanchLumon] = []) -> void:
	_flock = flock
	bounds = config.wander_area
	_frames = config.lumon_frames
	personal_space = config.personal_space
	bed = bed_position
	speed = config.walk_speed
	rest_time = config.rest_time
	_rng.seed = seed_value
	position = _random_point()
	_target = position


## Solta o Lumon noutra area (o cercado do fazendeiro).
func pen_in(area: Rect2, bed_position: Vector2) -> void:
	bounds = area
	bed = bed_position
	position = _random_point()
	_target = position


func _ready() -> void:
	FineSprite.dress(_sprite, _frames)
	if not FineSprite.is_fine(_frames):
		# Pes no fundo do quadro, qualquer que seja o tamanho dele.
		var height := _frames.get_frame_texture(ANIM_REST, 0).get_height()
		_sprite.offset = Vector2(0, 1.0 - height * 0.5)
	if _night:
		_sleep()
	else:
		_rest()


func _physics_process(delta: float) -> void:
	step(delta)


## Anda `delta` segundos (os testes chamam direto).
func step(delta: float) -> void:
	match _state:
		State.REST:
			_wait -= delta
			if _wait <= 0.0:
				_walk_to(bed if _night else _random_point())
		State.WALK:
			position = position.move_toward(_target, speed * delta)
			if position.is_equal_approx(_target):
				if _night:
					_sleep()
				else:
					_rest()


## Noite: vai para a palha (`at_once`: ja' aparece dormindo). Dia: acorda.
func set_night(night: bool, at_once: bool = false) -> void:
	if night == _night and not (at_once and night and _state != State.SLEEP):
		return
	_night = night
	if not is_node_ready():
		return
	if not night:
		_rest()
	elif at_once:
		_sleep()
	else:
		_walk_to(bed)


func is_sleeping() -> bool:
	return _state == State.SLEEP


func is_walking() -> bool:
	return _state == State.WALK


## Para onde ele esta' indo (ou onde parou).
func get_target() -> Vector2:
	return _target


## Ponto sorteado longe de onde os outros vao parar (o ultimo sorteio vale).
func _random_point() -> Vector2:
	var point := Vector2.ZERO
	for i in TARGET_TRIES:
		point = Vector2(_rng.randf_range(bounds.position.x, bounds.end.x),
			_rng.randf_range(bounds.position.y, bounds.end.y)).round()
		if _is_free(point):
			break
	return point


func _is_free(point: Vector2) -> bool:
	for other in _flock:
		if other != self and other.get_target().distance_to(point) < personal_space:
			return false
	return true


func _rest() -> void:
	_state = State.REST
	_wait = _rng.randf_range(rest_time.x, rest_time.y)
	_sprite.play(ANIM_REST)


func _sleep() -> void:
	_state = State.SLEEP
	position = bed
	_target = bed
	_sprite.play(ANIM_SLEEP)


func _walk_to(point: Vector2) -> void:
	_state = State.WALK
	_target = point
	var way := point - position
	if absf(way.x) >= absf(way.y):
		# A folha olha para a esquerda.
		_sprite.flip_h = way.x > 0.0
		_sprite.play(&"walk_side")
	else:
		_sprite.play(&"walk_down" if way.y > 0.0 else &"walk_up")
