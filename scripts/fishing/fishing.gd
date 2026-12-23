class_name Fishing
extends Node2D
## A pescaria (2026-12-23): arremessa, espera e fisga. Tres estados num enum:
## IDLE (parado) -> WAITING (boia na agua) -> BITING (a boia afunda e aparece o
## "!") -> IDLE. F na hora da mordida ja' pega o peixe; F antes recolhe a linha.
## Andar, abrir um painel ou trocar de item tambem recolhe (`can_fish`).
## Este no' so' desenha e conta o tempo: quem gasta energia e guarda o peixe e'
## main.gd.

signal bitten
signal caught(item: StringName)
signal escaped

enum State { IDLE, WAITING, BITING }

const Palette := preload("res://scripts/art/palette.gd")
const BOBBER := preload("res://art/fishing/sprites/bobber.png")
## Quanto o jogador pode se mexer (px) sem recolher a linha.
const SLACK := 2.0
const HAND_HEIGHT := 9.0
const ROD_LENGTH := 13.0
const FLIGHT_TIME := 0.45

var state: State = State.IDLE
## Segundos que faltam no estado atual.
var time_left: float = 0.0
var rng := RandomNumberGenerator.new()

var _config: FishingConfig
var _player: Node2D
var _can_fish: Callable
var _options: Array[Dictionary] = []
var _rod_level: int = 0
var _from := Vector2.ZERO
var _facing := Vector2.DOWN
var _bobber := Vector2.ZERO
var _clock: float = 0.0
var _mark: Label


func _init() -> void:
	z_index = 4


## `can_fish` diz se o jogador continua livre e com a vara na mao.
func bind(config: FishingConfig, can_fish: Callable, mark: Label) -> void:
	_config = config
	_can_fish = can_fish
	_mark = mark
	_mark.visible = false
	add_child(_mark)


func is_active() -> bool:
	return state != State.IDLE


## Joga a linha em `at`. `options`: peixes que podem morder agora.
func cast(player: Node2D, facing: Vector2, at: Vector2, options: Array[Dictionary], rod_level: int) -> void:
	_player = player
	_from = player.global_position
	_facing = facing
	_bobber = at
	_options = options
	_rod_level = rod_level
	_clock = 0.0
	state = State.WAITING
	time_left = rng.randf_range(_config.wait_min, _config.wait_max)
	queue_redraw()


## F com a linha na agua: fisga se o peixe mordeu, senao recolhe. Devolve o
## item pescado (&"" se nada veio).
func pull() -> StringName:
	var hooked := state == State.BITING
	stop()
	if not hooked:
		return &""
	var item := CropQuality.item_for(_config.pick(_options, rng), CropQuality.roll_chance(_config.quality_of_rod(_rod_level)))
	caught.emit(item)
	return item


## Recolhe a linha sem peixe.
func stop() -> void:
	state = State.IDLE
	_mark.visible = false
	queue_redraw()


func get_bobber_position() -> Vector2:
	return _bobber


func _physics_process(delta: float) -> void:
	if state == State.IDLE:
		return
	if not is_instance_valid(_player) or _player.global_position.distance_to(_from) > SLACK or not bool(_can_fish.call()):
		stop()
		return
	_clock += delta
	time_left -= delta
	if time_left <= 0.0:
		if state == State.WAITING:
			state = State.BITING
			time_left = _config.bite_time
			# De costas, o "!" vai para o lado, para nao cobrir a boia.
			var aside := -16.0 if _facing == Vector2.UP else 0.0
			_mark.position = _from + Vector2(-_mark.size.x * 0.5 + aside, -46)
			_mark.visible = true
			bitten.emit()
		else:
			stop()
			escaped.emit()
	queue_redraw()


func _draw() -> void:
	if state == State.IDLE:
		return
	var side := Vector2(5, 0) if _facing.x == 0.0 else _facing * 5.0
	var hand := _from + Vector2(0, -HAND_HEIGHT) + side
	var tip := hand + (_facing * 0.8 + Vector2(0, -0.8)).normalized() * ROD_LENGTH
	var flight := clampf(_clock / FLIGHT_TIME, 0.0, 1.0)
	var bobber := tip.lerp(_bobber, flight) + Vector2(0, -sin(flight * PI) * 14.0)
	if state == State.BITING:
		bobber += Vector2(roundf(sin(_clock * 38.0)), 3.0 + roundf(sin(_clock * 22.0)))
	elif flight >= 1.0:
		bobber.y += roundf(sin(_clock * 3.0))
	draw_line(hand.round(), tip.round(), Palette.WOOD_DEEP, 3.0)
	draw_line(hand.round(), tip.round(), Palette.WOOD_LIGHT, 1.0)
	var middle := (tip + bobber) * 0.5 + Vector2(0, 3)
	draw_polyline(PackedVector2Array([tip.round(), middle.round(), bobber.round()]), Palette.PETAL_WHITE, 1.0)
	if flight >= 1.0:
		var ring := fposmod(_clock * (2.5 if state == State.BITING else 0.7), 1.0)
		draw_set_transform(_bobber.round() + Vector2(0, 2), 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, 3.0 + ring * 7.0, 0.0, TAU, 20, Color(Palette.PETAL_WHITE, 0.8 * (1.0 - ring)), 1.0)
		draw_set_transform(Vector2.ZERO)
	draw_texture(BOBBER, (bobber - BOBBER.get_size() * 0.5).round())
	if state == State.BITING:
		# So' a ponta da boia fica fora d'agua.
		draw_rect(Rect2((bobber + Vector2(-3, 2)).round(), Vector2(6, 2)), Color(Palette.PETAL_WHITE, 0.55))
