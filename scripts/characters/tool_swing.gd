class_name ToolSwing
extends Node
## Golpe de ferramenta do jogador (2026-12-20, refeito): toca no proprio
## sprite do protagonista a animacao de golpe com o corpo inteiro
## ("axe_down", "pickaxe_left"... de tools/player_swing_art.gd): prepara,
## levanta a ferramenta acima da cabeca, golpeia inclinando o corpo e
## recupera. Avisa o impacto no quadro do golpe e o fim da animacao.

const TOOL_AXE: StringName = &"axe"
const TOOL_PICKAXE: StringName = &"pickaxe"
## Enxada: ara o chao. Foice: colhe varrendo a frente.
const TOOL_HOE: StringName = &"hoe"
const TOOL_SICKLE: StringName = &"sickle"
## Regador: inclina e derrama agua (animacao propria, mesmo numero de quadros).
const TOOL_WATERING_CAN: StringName = &"watering_can"
## Quadro em que a ferramenta acerta (igual a player_swing_art.IMPACT_FRAME).
const IMPACT_FRAME := 4
## Tempo (s) de cada balanco do tremor.
const RECOIL_STEP := 0.035

## Emitido no instante do impacto.
signal impact
## Emitido quando o golpe termina.
signal finished

var tool: StringName = TOOL_AXE
var _swinging: bool = false
var _animator: PlayerAnimator
var _impact_sent: bool = false
var _recoiling: bool = false


func setup(animator: PlayerAnimator) -> void:
	_animator = animator
	_animator.frame_changed.connect(_on_frame_changed)
	_animator.animation_finished.connect(_on_animation_finished)


func is_swinging() -> bool:
	return _swinging


## Toca o golpe de `tool_id` para `facing`, durando `duration` segundos.
func play(tool_id: StringName, facing: String, duration: float) -> void:
	tool = tool_id
	_swinging = true
	_impact_sent = false
	_animator.play_action(StringName("%s_%s" % [tool_id, facing]), duration)


## Trava a pose do impacto por `duration` segundos com o corpo tremendo, como
## quem bateu em algo duro demais; depois o golpe termina normalmente.
func recoil(duration: float, strength: float) -> void:
	if not _swinging or _recoiling:
		return
	_recoiling = true
	_animator.pause()
	var base := _animator.position
	var steps := maxi(4, roundi(duration / RECOIL_STEP))
	var tween := create_tween()
	for i in steps:
		var fade := 1.0 - float(i) / float(steps)
		var side := 1.0 if i % 2 == 0 else -1.0
		# Pixels inteiros: treme forte no comeco e vai parando.
		var shake := Vector2(side * maxf(1.0, roundf(strength * fade)), -1.0 if i % 4 == 1 else 0.0)
		tween.tween_callback(_animator.set_position.bind(base + shake))
		tween.tween_interval(RECOIL_STEP)
	tween.tween_callback(func() -> void:
		_animator.position = base
		_recoiling = false
		_animator.play())


## Tremendo depois de bater num rochedo.
func is_recoiling() -> bool:
	return _recoiling


func _on_frame_changed() -> void:
	if _swinging and not _impact_sent and _animator.frame >= IMPACT_FRAME:
		_impact_sent = true
		impact.emit()


func _on_animation_finished() -> void:
	if not _swinging:
		return
	if not _impact_sent:
		_impact_sent = true
		impact.emit()
	_swinging = false
	_animator.end_action()
	finished.emit()
