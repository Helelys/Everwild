class_name PlayerAnimator
extends AnimatedSprite2D
## Traduz direção/movimento do personagem em nomes de animação.
##
## As animações seguem o padrão "<prefixo>_<direção>", por exemplo:
## "idle_down", "walk_left". Basta manter esse padrão no SpriteFrames para
## trocar os sprites do personagem sem mexer na lógica de movimentação.

const IDLE_PREFIX: String = "idle_"
const WALK_PREFIX: String = "walk_"

const DIRECTION_DOWN: String = "down"
const DIRECTION_LEFT: String = "left"
const DIRECTION_RIGHT: String = "right"
const DIRECTION_UP: String = "up"

## Correndo, a caminhada toca mais rapido (8 fps -> ~13 fps), na mesma
## proporcao da velocidade (Player.RUN_SPEED / MAX_SPEED).
const RUN_ANIMATION_SCALE: float = 1.65

var _facing: String = DIRECTION_DOWN
var _is_moving: bool = false
var _is_running: bool = false


## Atualiza a direção "olhada" pelo personagem a partir do vetor de entrada.
func set_facing(direction: Vector2) -> void:
	var new_facing: String = _facing_for(direction)
	if new_facing == _facing:
		return
	_facing = new_facing
	_play_current_animation()


## Alterna entre animação de caminhada e animação de idle.
func set_moving(moving: bool) -> void:
	if moving == _is_moving:
		return
	_is_moving = moving
	_play_current_animation()


## Correndo: acelera a animacao de caminhada (idle nao muda).
func set_running(running: bool) -> void:
	if running == _is_running:
		return
	_is_running = running
	speed_scale = RUN_ANIMATION_SCALE if running else 1.0


func is_running() -> bool:
	return _is_running


func get_facing() -> String:
	return _facing


func _facing_for(direction: Vector2) -> String:
	# Em diagonais o eixo dominante define a direção; no empate vale o eixo vertical.
	if absf(direction.x) > absf(direction.y):
		return DIRECTION_RIGHT if direction.x > 0.0 else DIRECTION_LEFT
	return DIRECTION_DOWN if direction.y > 0.0 else DIRECTION_UP


func _play_current_animation() -> void:
	var prefix: String = WALK_PREFIX if _is_moving else IDLE_PREFIX
	var animation_name: StringName = StringName(prefix + _facing)
	if animation != animation_name or not is_playing():
		play(animation_name)
