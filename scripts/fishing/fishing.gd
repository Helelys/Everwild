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
const BOBBER := preload("res://art/effects/bobber.png")
## Quanto o jogador pode se mexer (px) sem recolher a linha.
const SLACK := 2.0
const HAND_HEIGHT := 13.0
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
			_mark.position = _from + Vector2(-_mark.size.x * 0.5 + aside, -56)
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
		bobber += Vector2(sin(_clock * 38.0), 3.0 + sin(_clock * 22.0))
	elif flight >= 1.0:
		bobber.y += sin(_clock * 3.0)
	# Vara: cabo grosso e ponta fina, com contorno e um fio de luz.
	var middle := hand.lerp(tip, 0.45)
	FineFx.strand(self, hand - Vector2(0.5, 0.5), middle - Vector2(0.5, 0.5), 0.0, Palette.INK_DARK, 4.0)
	FineFx.strand(self, middle - Vector2(0.5, 0.5), tip - Vector2(0.5, 0.5), 0.0, Palette.INK_DARK, 3.0)
	FineFx.strand(self, hand, middle, 0.0, Palette.WOOD_MID, 2.0)
	FineFx.strand(self, middle, tip, 0.0, Palette.WOOD_LIGHT, 1.0)
	# Linha: estica quando o peixe morde.
	FineFx.strand(self, tip, bobber - Vector2(0, BOBBER.get_height() * FineFx.UNIT * 0.5), 0.5 if state == State.BITING else 4.0,
		Color(Palette.PETAL_WHITE, 0.85))
	if flight >= 1.0:
		var ring := fposmod(_clock * (2.5 if state == State.BITING else 0.7), 1.0)
		FineFx.ripple(self, _bobber + Vector2(0, 2), ring, 0.9 * (1.0 - ring))
	# Fisgada: so' a ponta da boia fica fora d'agua.
	var shown := BOBBER.get_size() * Vector2(1.0, 0.7 if state == State.BITING else 1.0)
	draw_texture_rect_region(BOBBER, Rect2(FineFx.snap(bobber - BOBBER.get_size() * FineFx.UNIT * 0.5), shown * FineFx.UNIT),
		Rect2(Vector2.ZERO, shown))
	if state == State.BITING:
		for i in 3:
			var hop := fposmod(_clock * 3.0 + i * 0.33, 1.0)
			FineFx.particle(self, bobber + Vector2((i - 1) * 7.0 * hop, 1.0 - sin(hop * PI) * 7.0), FineFx.Kind.DROP, 3.0 * (1.0 - hop), _clock)
