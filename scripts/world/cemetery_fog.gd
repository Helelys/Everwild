class_name CemeteryFog
extends Node2D
## Nevoa do cemiterio (2026-12-27): cobre o mapa por cima das entidades e por
## baixo da HUD. Atrapalha a vista de longe, mas abre uma clareira que segue o
## jogador e afina perto dos lampioes (assets/shaders/cemetery_fog.gdshader).

const PLAYER_GROUP: StringName = &"player"
## Limite do vetor `lamps` no shader.
const MAX_LAMPS := 16

## Tamanho (px) coberto, a partir da posicao deste no.
@export var area: Vector2 = Vector2(1024, 832)
## Lampioes: x, y (px da regiao) e alcance da luz na nevoa.
@export var lamps: PackedVector3Array = PackedVector3Array()
## Velocidade (por segundo) com que a clareira alcanca o jogador.
@export var follow_speed: float = 7.0

var _player: Node2D
var _center := Vector2.INF


func _ready() -> void:
	var paint := material as ShaderMaterial
	if paint == null:
		return
	paint.set_shader_parameter(&"lamps", lamps.slice(0, MAX_LAMPS))
	paint.set_shader_parameter(&"lamp_count", mini(lamps.size(), MAX_LAMPS))
	refresh(0.0)


func _process(delta: float) -> void:
	refresh(delta)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, area), Color.WHITE)


## Leva a clareira ate' os pes do jogador; de uma vez na primeira vez ou depois
## de um salto (porta, volta de batalha).
func refresh(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		return
	var goal := to_local(_player.global_position)
	if _center.is_finite() and _center.distance_to(goal) < 160.0:
		_center = _center.lerp(goal, 1.0 - exp(-follow_speed * delta))
	else:
		_center = goal
	(material as ShaderMaterial).set_shader_parameter(&"clear_center", _center)


## Centro da clareira (px da regiao).
func get_clear_center() -> Vector2:
	return _center
