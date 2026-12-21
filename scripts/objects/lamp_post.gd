class_name LampPost
extends StaticBody2D
## Poste de luz da cidade: acende sozinho ao anoitecer e apaga de manha. Quem
## avisa a hora e' main.gd (set_lit), pelo grupo GROUP.

const GROUP: StringName = &"lamps"
const FRAME_OFF := 0
const FRAME_ON := 1
## Tempo (s) para a luz crescer ate' a forca total.
const WARM_UP := 0.8

## Forca da luz acesa.
@export var energy: float = 0.9

@onready var _sprite: Sprite2D = $Sprite
@onready var _light: PointLight2D = $Light

var _lit := false


func _ready() -> void:
	add_to_group(GROUP)
	_light.energy = 0.0
	_light.enabled = false


## Acende ou apaga. `instant` pula o clarear (ao entrar na regiao).
func set_lit(lit: bool, instant: bool = false) -> void:
	if lit == _lit:
		return
	_lit = lit
	_sprite.frame = FRAME_ON if lit else FRAME_OFF
	_light.enabled = lit
	if not lit:
		_light.energy = 0.0
	elif instant or not is_visible_in_tree():
		_light.energy = energy
	else:
		create_tween().tween_property(_light, "energy", energy, WARM_UP).from(0.0)


func is_lit() -> bool:
	return _lit
