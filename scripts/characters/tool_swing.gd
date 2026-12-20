class_name ToolSwing
extends Node2D
## Golpe de ferramenta do jogador (2026-12-20): um machadinho (arvores) ou
## uma picareta (pedras) desenhados em pixel art, que giram num arco a frente
## do jogador. So' cores da paleta. Player.swing_tool() toca o golpe.

const Palette := preload("res://scripts/art/palette.gd")

const TOOL_AXE: StringName = &"axe"
const TOOL_PICKAXE: StringName = &"pickaxe"

## Emitido no instante do impacto (impact_ratio do golpe).
signal impact
## Emitido quando o golpe termina.
signal finished

var tool: StringName = TOOL_AXE
var _swinging: bool = false

## Arco (graus) por direcao: de onde a ferramenta sai e onde termina.
const ARCS := {
	"down": [-150.0, 10.0],
	"up": [-30.0, -190.0],
	"left": [-60.0, -200.0],
	"right": [-120.0, 20.0],
}
## Ponto de giro (a mao) por direcao, relativo aos pes do jogador.
const HANDS := {
	"down": Vector2(3, -9),
	"up": Vector2(-3, -16),
	"left": Vector2(-3, -9),
	"right": Vector2(3, -9),
}


func _ready() -> void:
	visible = false


func is_swinging() -> bool:
	return _swinging


## Toca o golpe para `facing` ("down", "up", "left", "right").
func play(tool_id: StringName, facing: String, duration: float, impact_ratio: float) -> void:
	tool = tool_id
	_swinging = true
	var arc: Array = ARCS.get(facing, ARCS["down"])
	position = HANDS.get(facing, HANDS["down"])
	# Sempre por cima do corpo, para o golpe ficar visivel em qualquer direcao.
	z_index = 1
	rotation_degrees = arc[0]
	visible = true
	queue_redraw()
	var wind := duration * impact_ratio
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees", arc[1], wind).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void: impact.emit())
	tween.tween_interval(duration - wind)
	tween.tween_callback(_end)


func _end() -> void:
	visible = false
	_swinging = false
	finished.emit()


func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


## A ferramenta aponta para +x a partir da mao (0,0): cabo de 12 px e a
## cabeca na ponta.
func _draw() -> void:
	# Cabo de madeira com contorno.
	_r(0, -1.5, 12, 3, Palette.INK_DARK)
	_r(0, -0.5, 11, 1, Palette.WOOD_LIGHT)
	if tool == TOOL_PICKAXE:
		# Cabeca de picareta: barra curva de pedra cinza, pontas para os dois lados.
		_r(9, -7, 4, 14, Palette.INK_DARK)
		_r(10, -6, 2, 12, Palette.ROCK_LIGHT)
		_r(11, -6, 1, 12, Palette.ROCK_MID)
		_r(8, -8, 2, 2, Palette.INK_DARK)
		_r(8, 6, 2, 2, Palette.INK_DARK)
	else:
		# Cabeca de machadinho: lamina larga de um lado, com fio claro.
		_r(9, -6, 5, 8, Palette.INK_DARK)
		_r(10, -5, 3, 6, Palette.ROCK_MID)
		_r(10, -5, 1, 6, Palette.ROCK_LIGHT)
		_r(13, -5, 1, 6, Palette.TEXT_LIGHT)
