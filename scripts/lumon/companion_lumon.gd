class_name CompanionLumon
extends MapLumon
## O 1o Lumon da equipe andando atras do jogador na fazenda (2026-12-28). Segue
## as pegadas dele (nunca atravessa parede) e para a um passo. A ajuda de cada
## elemento e' decidida em FarmLumons.

const GAP := 30.0
## Longe assim (mudou de mapa, porta) ele aparece ao lado.
const LOST := 160.0
const CRUMB := 6.0
const CATCH_UP := 3.2

var player: Node2D
var _trail := PackedVector2Array()


## Aparece atras do jogador, sem andar.
func snap() -> void:
	_trail.clear()
	if player != null:
		global_position = player.global_position + Vector2(-26, -2)


func set_night(_night_time: bool) -> void:
	pass


func step(delta: float) -> void:
	if _state == State.WORK:
		_wait -= delta
		if _wait <= 0.0:
			_state = State.REST
	if player == null or not is_instance_valid(player):
		return
	var here := player.global_position
	if global_position.distance_to(here) > LOST:
		snap()
	if _trail.is_empty() or _trail[-1].distance_to(here) > CRUMB:
		_trail.append(here)
	if _state == State.WORK:
		return
	if global_position.distance_to(here) <= GAP:
		_trail = PackedVector2Array([here])
		_stand()
		return
	# Quanto mais longe, mais depressa.
	_path = _trail
	_walk(delta, LumonWorkConfig.shared().walk_speed * minf(CATCH_UP, 1.0 + global_position.distance_to(here) / GAP))
	_trail = _path


## Mostra o golpe dele virado para `at`.
func act(at: Vector2) -> void:
	focus = at
	_work()


## De dia ou de noite ele acompanha.
func _sleep() -> void:
	_rest()
