class_name TotemAim
extends Node2D
## Escolher onde fincar o totem (2026-12-21): depois de "Usar" o totem na
## mochila, a area 3x3 do campo segue o mouse pela fazenda, verde onde cabe e
## vermelha onde nao cabe. O clique esquerdo finca; o direito ou Esc cancela.
## As regras de onde cabe ficam em main.gd (_totem_area_blocker), recebidas
## por `blocker`; quem finca de verdade e' `place`.

const Palette := preload("res://scripts/art/palette.gd")
const TILE := 16
const FILL_ALPHA := 0.28
const LINE_ALPHA := 0.9
const CANCEL_ACTION := &"ui_cancel"

## (center: Vector2i) -> String; "" = cabe.
var blocker: Callable
## (center: Vector2i) -> Dictionary {performed, message}.
var place: Callable
## Mostra um aviso na HUD.
var notify: Callable

var _active := false
var _center := Vector2i.ZERO
var _reason := ""
var _mouse := Vector2(-1000, -1000)


func _ready() -> void:
	z_index = 60
	visible = false


func start() -> void:
	_active = true
	visible = true
	_update(get_global_mouse_position())


func cancel() -> void:
	_active = false
	visible = false


func is_active() -> bool:
	return _active


## Celula do meio da area embaixo do mouse.
func get_center() -> Vector2i:
	return _center


## Motivo para nao fincar ali ("" = cabe).
func get_reason() -> String:
	return _reason


## Mira na celula do mundo `point` (usado pelo mouse e pelos testes).
func aim_at(point: Vector2) -> void:
	_update(point)


## Finca onde esta' mirando. Devolve o resultado de `place`.
func confirm() -> Dictionary:
	if not _active:
		return {"performed": false, "message": ""}
	var result: Dictionary = place.call(_center) if place.is_valid() else {"performed": false, "message": ""}
	if bool(result.get("performed", false)):
		cancel()
	return result


func _process(_delta: float) -> void:
	if _active:
		_update(get_canvas_transform().affine_inverse() * _mouse)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse = (event as InputEventMouse).position
	if not _active:
		return
	if event.is_action_pressed(CANCEL_ACTION):
		cancel()
		_say("Totem guardado.")
		get_viewport().set_input_as_handled()
		return
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_RIGHT:
		cancel()
		_say("Totem guardado.")
		get_viewport().set_input_as_handled()
	elif click.button_index == MOUSE_BUTTON_LEFT:
		_update(get_canvas_transform().affine_inverse() * _mouse)
		_say(String(confirm().get("message", "")))
		get_viewport().set_input_as_handled()


func _update(point: Vector2) -> void:
	_center = Vector2i(floori(point.x / TILE), floori(point.y / TILE))
	_reason = String(blocker.call(_center)) if blocker.is_valid() else ""
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var tone: Color = Palette.ELEM_GRASS if _reason.is_empty() else Palette.HP_LOW
	var area := Rect2(Vector2((_center - Vector2i.ONE) * TILE), Vector2(TILE * 3, TILE * 3))
	draw_rect(area, Color(tone, FILL_ALPHA))
	for i in range(1, 3):
		draw_line(area.position + Vector2(i * TILE, 0), area.position + Vector2(i * TILE, area.size.y), Color(tone, FILL_ALPHA * 1.6))
		draw_line(area.position + Vector2(0, i * TILE), area.position + Vector2(area.size.x, i * TILE), Color(tone, FILL_ALPHA * 1.6))
	draw_rect(area, Color(tone, LINE_ALPHA), false, 1.0)
	# O totem no meio.
	var middle := area.get_center()
	draw_rect(Rect2(middle + Vector2(-2, -9), Vector2(4, 10)), Color(Palette.WOOD_SHADE, LINE_ALPHA))


func _say(text: String) -> void:
	if not text.is_empty() and notify.is_valid():
		notify.call(text)
