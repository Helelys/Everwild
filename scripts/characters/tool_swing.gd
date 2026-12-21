class_name ToolSwing
extends Node
## Golpe de ferramenta do jogador (2026-12-20, refeito): toca no proprio
## sprite do protagonista a animacao de golpe com o corpo inteiro
## ("axe_down", "pickaxe_left"... de tools/player_swing_art.gd): prepara,
## levanta a ferramenta acima da cabeca, golpeia inclinando o corpo e
## recupera. Avisa o impacto no quadro do golpe e o fim da animacao.

const TOOL_AXE: StringName = &"axe"
const TOOL_PICKAXE: StringName = &"pickaxe"
## Regador: inclina e derrama agua (animacao propria, mesmo numero de quadros).
const TOOL_WATERING_CAN: StringName = &"watering_can"
## Quadro em que a ferramenta acerta (igual a player_swing_art.IMPACT_FRAME).
const IMPACT_FRAME := 3

## Emitido no instante do impacto.
signal impact
## Emitido quando o golpe termina.
signal finished

var tool: StringName = TOOL_AXE
var _swinging: bool = false
var _animator: PlayerAnimator
var _impact_sent: bool = false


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
