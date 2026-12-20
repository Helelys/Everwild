class_name Player
extends CharacterBody2D
## Personagem jogável (movimentação top-down em oito direções).
## Segurando Shift (ação "run") ele corre a RUN_SPEED em vez de MAX_SPEED.
##
## O script cuida apenas da física e da direção do movimento.
## A escolha das animações é delegada ao PlayerAnimator, para que os sprites
## possam ser substituídos sem alterar a lógica de movimentação.

## Velocidade máxima de caminhada (pixels por segundo).
const MAX_SPEED: float = 84.0
## Velocidade máxima correndo, com a ação "run" (Shift) segurada.
const RUN_SPEED: float = 140.0
## Ação de correr (Shift no Input Map).
const RUN_ACTION: StringName = &"run"
## Aceleração usada ao começar/alterar o movimento (pixels por segundo²).
const ACCELERATION: float = 900.0
## Desaceleração usada ao soltar os controles (pixels por segundo²).
const FRICTION: float = 1100.0

@onready var _animator: PlayerAnimator = $Sprite
## Golpe de ferramenta (machadinho / picareta), criado em _ready.
var _tool_swing: ToolSwing

## Enquanto falso, o personagem ignora o teclado e permanece parado (usado
## durante a selecao inicial do monstro). A fisica continua ativa para frear.
var _control_enabled: bool = true


func _ready() -> void:
	_tool_swing = ToolSwing.new()
	_tool_swing.name = "ToolSwing"
	add_child(_tool_swing)


func _physics_process(delta: float) -> void:
	var input_direction: Vector2 = Vector2.ZERO
	var running := false
	if _control_enabled and not is_swinging():
		input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		running = input_direction != Vector2.ZERO and Input.is_action_pressed(RUN_ACTION)
	velocity = _apply_acceleration(velocity, input_direction, delta, running)
	move_and_slide()
	_update_animations(input_direction, running)


## Liga/desliga o controle do jogador (ex.: bloqueado ate escolher o monstro).
func set_control_enabled(enabled: bool) -> void:
	_control_enabled = enabled


func is_control_enabled() -> bool:
	return _control_enabled


## Golpeia com `tool` (ToolSwing.TOOL_AXE ou TOOL_PICKAXE) na direcao em que o
## jogador olha; ele fica parado durante o golpe. `on_impact` e' chamado no
## instante em que a ferramenta acerta. Devolve false se ja' estava golpeando.
func swing_tool(tool: StringName, duration: float, impact_ratio: float, on_impact: Callable) -> bool:
	if is_swinging():
		return false
	velocity = Vector2.ZERO
	_animator.set_moving(false)
	_tool_swing.impact.connect(on_impact, CONNECT_ONE_SHOT)
	_tool_swing.play(tool, _animator.get_facing(), duration, impact_ratio)
	# Pequeno avanco do corpo no golpe.
	var tween := create_tween()
	var lean := _facing_vector() * 1.0
	tween.tween_property(_animator, "position", lean, duration * impact_ratio)
	tween.tween_property(_animator, "position", Vector2.ZERO, duration * (1.0 - impact_ratio))
	return true


func is_swinging() -> bool:
	return _tool_swing != null and _tool_swing.is_swinging()


func get_tool_swing() -> ToolSwing:
	return _tool_swing


## Vetor unitario da direcao em que o jogador olha.
func _facing_vector() -> Vector2:
	match _animator.get_facing():
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _apply_acceleration(current: Vector2, input_direction: Vector2, delta: float,
		running: bool = false) -> Vector2:
	# Input.get_vector() já normaliza o vetor (diagonais não ficam mais rápidas).
	var target_velocity: Vector2 = input_direction * (RUN_SPEED if running else MAX_SPEED)
	if input_direction == Vector2.ZERO:
		return current.move_toward(Vector2.ZERO, FRICTION * delta)
	return current.move_toward(target_velocity, ACCELERATION * delta)


func _update_animations(input_direction: Vector2, running: bool = false) -> void:
	_animator.set_running(running)
	if input_direction == Vector2.ZERO:
		_animator.set_moving(false)
		return
	_animator.set_facing(input_direction)
	_animator.set_moving(true)
