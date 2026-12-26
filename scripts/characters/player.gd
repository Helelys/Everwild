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

## Sentou ou levantou (seating.gd).
signal sitting_changed(sitting: bool)

const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]

@onready var _animator: PlayerAnimator = $Sprite
## Golpe de ferramenta (machadinho / picareta), criado em _ready.
var _tool_swing: ToolSwing
## Som dos passos (main.gd diz o chao em Footsteps.surface).
var _footsteps: Footsteps

## Enquanto falso, o personagem ignora o teclado e permanece parado (usado
## durante a selecao inicial do monstro). A fisica continua ativa para frear.
var _control_enabled: bool = true
## Assento em uso (ver Seating.seats_of) e onde o jogador estava antes.
var _seat: Dictionary = {}
var _stand_position: Vector2 = Vector2.ZERO
## Em cutscene (CutscenePlayer): o teclado e a fisica param, sem colisao (as
## saidas de mapa nao disparam) e a cena move o corpo e escolhe as animacoes.
var _puppet: bool = false
var _puppet_layers: Vector2i = Vector2i.ZERO
## Animacoes originais do player.tscn (a aparencia troca as folhas a partir delas).
var _base_frames: SpriteFrames


func _ready() -> void:
	_base_frames = _animator.sprite_frames
	apply_look(PlayerProfile.look)
	_tool_swing = ToolSwing.new()
	_tool_swing.name = "ToolSwing"
	add_child(_tool_swing)
	_tool_swing.setup(_animator)
	_footsteps = Footsteps.new()
	_footsteps.name = "Footsteps"
	add_child(_footsteps)
	_footsteps.setup(self)


func _physics_process(delta: float) -> void:
	if _puppet:
		return
	if is_sitting():
		_check_stand_up()
		return
	var input_direction: Vector2 = Vector2.ZERO
	var running := false
	if _control_enabled and not is_swinging():
		input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		running = input_direction != Vector2.ZERO and Input.is_action_pressed(RUN_ACTION)
	velocity = _apply_acceleration(velocity, input_direction, delta, running)
	move_and_slide()
	_update_animations(input_direction, running)


## Aparencia da criacao de personagem: folhas do penteado/corpo e troca de cores.
func apply_look(look: PlayerLook) -> void:
	if look != null and _base_frames != null:
		look.apply(_animator, _base_frames)


func get_animator() -> PlayerAnimator:
	return _animator


func set_puppet(on: bool) -> void:
	if on == _puppet:
		return
	_puppet = on
	velocity = Vector2.ZERO
	if on:
		_puppet_layers = Vector2i(collision_layer, collision_mask)
		collision_layer = 0
		collision_mask = 0
	else:
		collision_layer = _puppet_layers.x
		collision_mask = _puppet_layers.y
	_control_enabled = not on
	_animator.set_moving(false)


func is_puppet() -> bool:
	return _puppet


## True se `node` e' o jogador no meio de uma cutscene: nada aceita interacao
## nem mostra o "E" enquanto a cena conduz o personagem.
static func in_cutscene(node: Node) -> bool:
	return node is Player and (node as Player).is_puppet()


## Cena: olha para `direction` (se nao for zero) e anda ou fica parado.
func puppet_step(direction: Vector2, moving: bool) -> void:
	if direction != Vector2.ZERO:
		_animator.set_facing(direction)
	_animator.set_moving(moving)


## Liga/desliga o controle do jogador (ex.: bloqueado ate escolher o monstro).
func set_control_enabled(enabled: bool) -> void:
	_control_enabled = enabled


func is_control_enabled() -> bool:
	return _control_enabled


## Golpeia com `tool` (ToolSwing.TOOL_*) na direcao em que o
## jogador olha: o corpo inteiro faz o golpe (animacao propria) e ele fica
## parado. `on_impact` e' chamado no quadro em que a ferramenta acerta.
## Devolve false se ja' estava golpeando.
func swing_tool(tool: StringName, duration: float, on_impact: Callable) -> bool:
	if is_swinging():
		return false
	velocity = Vector2.ZERO
	_animator.set_moving(false)
	_tool_swing.impact.connect(on_impact, CONNECT_ONE_SHOT)
	_tool_swing.play(tool, _animator.get_facing(), duration)
	if tool != ToolSwing.TOOL_WATERING_CAN:
		SfxPlayer.play(&"sickle" if tool == ToolSwing.TOOL_SICKLE else &"swing")
	return true


## Senta num assento livre: o corpo vai para o lugar e fica parado. Devolve
## false se o assento ja' estiver ocupado.
func sit(seat: Dictionary) -> bool:
	if is_sitting() or is_swinging() or not Seating.occupy(seat, self):
		return false
	_seat = seat
	_stand_position = global_position
	velocity = Vector2.ZERO
	global_position = seat["position"]
	_animator.set_moving(false)
	_animator.set_facing(seat["facing"])
	_animator.set_sitting(true)
	_animator.position.y = -float(seat["lift"])
	sitting_changed.emit(true)
	return true


## Levanta. Com `go_back`, volta para onde estava antes de sentar.
func stand_up(go_back: bool = true) -> void:
	if not is_sitting():
		return
	Seating.release(_seat)
	_seat = {}
	_animator.set_sitting(false)
	_animator.position.y = 0.0
	if go_back:
		global_position = _stand_position
	sitting_changed.emit(false)


func is_sitting() -> bool:
	return not _seat.is_empty()


## Qualquer tecla de andar levanta.
func _check_stand_up() -> void:
	if not _control_enabled:
		return
	for action in MOVE_ACTIONS:
		if Input.is_action_just_pressed(action):
			stand_up()
			return


func is_swinging() -> bool:
	return _tool_swing != null and _tool_swing.is_swinging()


func get_tool_swing() -> ToolSwing:
	return _tool_swing


func get_footsteps() -> Footsteps:
	return _footsteps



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
