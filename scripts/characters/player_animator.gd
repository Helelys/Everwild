class_name PlayerAnimator
extends AnimatedSprite2D
## Traduz direção/movimento do personagem em nomes de animação.
##
## As animações seguem o padrão "<prefixo>_<direção>", por exemplo:
## "idle_down", "walk_left". Basta manter esse padrão no SpriteFrames para
## trocar os sprites do personagem sem mexer na lógica de movimentação.

const IDLE_PREFIX: String = "idle_"
const WALK_PREFIX: String = "walk_"
const SIT_PREFIX: String = "sit_"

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
var _is_sitting: bool = false
## Acao em curso (golpe de ferramenta): enquanto toca, andar/parado nao trocam
## a animacao.
var _action: StringName = &""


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


## Sentado: a pose fica parada na direcao atual ate levantar.
func set_sitting(sitting: bool) -> void:
	if sitting == _is_sitting:
		return
	_is_sitting = sitting
	_play_current_animation()


## Correndo: acelera a animacao de caminhada (idle nao muda).
func set_running(running: bool) -> void:
	if running == _is_running:
		return
	_is_running = running
	if _action == &"":
		speed_scale = RUN_ANIMATION_SCALE if running else 1.0


func is_running() -> bool:
	return _is_running


func get_facing() -> String:
	return _facing


## A direcao olhada como vetor.
func get_facing_vector() -> Vector2:
	match _facing:
		DIRECTION_UP:
			return Vector2.UP
		DIRECTION_LEFT:
			return Vector2.LEFT
		DIRECTION_RIGHT:
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	# Em diagonais o eixo dominante define a direção; no empate vale o eixo vertical.
	if absf(direction.x) > absf(direction.y):
		return DIRECTION_RIGHT if direction.x > 0.0 else DIRECTION_LEFT
	return DIRECTION_DOWN if direction.y > 0.0 else DIRECTION_UP


## Toca uma animacao de acao (sem repetir) com duracao total `duration` (s).
func play_action(animation_name: StringName, duration: float) -> void:
	if not sprite_frames.has_animation(animation_name):
		return
	_action = animation_name
	var total := 0.0
	for i in sprite_frames.get_frame_count(animation_name):
		total += sprite_frames.get_frame_duration(animation_name, i)
	total /= maxf(0.001, sprite_frames.get_animation_speed(animation_name))
	speed_scale = total / maxf(0.05, duration)
	play(animation_name)


## Fim da acao: volta para parado/andando na direcao atual.
func end_action() -> void:
	_action = &""
	speed_scale = RUN_ANIMATION_SCALE if _is_running else 1.0
	_play_current_animation()


func is_in_action() -> bool:
	return _action != &""


func _play_current_animation() -> void:
	if _action != &"":
		return
	var prefix: String = WALK_PREFIX if _is_moving else IDLE_PREFIX
	if _is_sitting:
		prefix = SIT_PREFIX
	var animation_name: StringName = StringName(prefix + _facing)
	if animation != animation_name or not is_playing():
		play(animation_name)
