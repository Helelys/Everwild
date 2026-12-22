class_name DayClock
extends Node
## Relogio do jogo: dia corrente e hora (minutos desde a meia-noite).
##
## O no vive em main.tscn e recebe a configuracao por @export (DayCycleConfig),
## sem singleton: os testes criam um DayClock solto e chamam advance(delta).
## Quem decide se o tempo corre e' main.gd (pausa em batalha, menus e na
## transicao de dormir) pela propriedade `paused`.
##
## Formulas (valores do .tres):
##   passos = floor(tempo_acumulado / seconds_per_tick)
##   minuto = start_minute + passos * tick_minutes
##   desmaio quando minuto >= end_minute
##   penalidade = min(floor(moedas * pass_out_penalty_percent / 100), pass_out_penalty_max)

## A hora mudou (a cada passo do relogio e ao comecar um dia).
signal time_changed(day: int, minute: int)
## Um dia novo comecou (depois de dormir ou desmaiar).
signal day_started(day: int)
## Chegou a hora limite sem dormir: quem ouve faz o desmaio.
signal day_ended(day: int)

const DEFAULT_CONFIG_PATH := "res://assets/data/day_cycle.tres"

@export var config: DayCycleConfig

var day: int = 1
var minute: int = 360
var paused: bool = false
var _accumulated: float = 0.0
var _ended: bool = false


func _ready() -> void:
	_ensure_config()
	minute = config.start_minute


func _process(delta: float) -> void:
	advance(delta)


## Anda o relogio em `delta` segundos reais. Devolve quantos passos andou.
func advance(delta: float) -> int:
	_ensure_config()
	if paused or _ended or delta <= 0.0:
		return 0
	_accumulated += delta
	var steps := 0
	while _accumulated >= config.seconds_per_tick and not _ended:
		_accumulated -= config.seconds_per_tick
		minute = mini(minute + config.tick_minutes, config.end_minute)
		steps += 1
		time_changed.emit(day, minute)
		if minute >= config.end_minute:
			_ended = true
			day_ended.emit(day)
	return steps


## Comeca o dia seguinte as start_minute (dormir ou desmaiar).
func start_next_day() -> void:
	_ensure_config()
	day += 1
	minute = config.start_minute
	_accumulated = 0.0
	_ended = false
	day_started.emit(day)
	time_changed.emit(day, minute)


## Coloca o relogio num dia e hora (testes e, no futuro, o salvamento).
func set_time(new_day: int, new_minute: int) -> void:
	_ensure_config()
	day = maxi(1, new_day)
	minute = clampi(new_minute, 0, config.end_minute)
	_accumulated = 0.0
	_ended = minute >= config.end_minute
	time_changed.emit(day, minute)


func has_ended() -> bool:
	return _ended


## Minuto em que a noite comeca (20:00 no padrao).
func night_start() -> int:
	_ensure_config()
	return config.night_start_minute


func is_night() -> bool:
	_ensure_config()
	return minute >= config.night_start_minute


## Texto do relogio ("6:00", "13:40", "1:30" depois da meia-noite).
func get_time_text() -> String:
	return format_minute(minute)


static func format_minute(value: int) -> String:
	var hour: int = (value / 60) % 24
	return "%d:%02d" % [hour, value % 60]


## Moedas perdidas no desmaio.
func pass_out_penalty(coins: int) -> int:
	_ensure_config()
	if coins <= 0:
		return 0
	return mini(coins * config.pass_out_penalty_percent / 100, config.pass_out_penalty_max)


## Cor de iluminacao do mundo neste minuto (interpolada entre os pares do .tres).
func tint_at(value: int) -> Color:
	_ensure_config()
	var keys: PackedInt32Array = config.tint_minutes
	var colors: PackedColorArray = config.tint_colors
	var count: int = mini(keys.size(), colors.size())
	if count == 0:
		return Color.WHITE
	if value <= keys[0]:
		return colors[0]
	for i in range(1, count):
		if value <= keys[i]:
			var t: float = float(value - keys[i - 1]) / float(maxi(1, keys[i] - keys[i - 1]))
			return colors[i - 1].lerp(colors[i], t)
	return colors[count - 1]


func current_tint() -> Color:
	return tint_at(minute)


func _ensure_config() -> void:
	if config == null:
		config = load(DEFAULT_CONFIG_PATH) as DayCycleConfig
		if config == null:
			config = DayCycleConfig.new()
