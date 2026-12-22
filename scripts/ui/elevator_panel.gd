extends Control
## Elevador da caverna (2026-12-21): abre na entrada da caverna quando o
## jogador ja' alcancou o andar 5 ou mais. Um botao por parada (1, 5, 10, ...
## ate' o andar mais alto visitado, CaveRules.elevator_stops); escolher uma
## emite floor_chosen. Fecha com E/Esc ou no X.

signal floor_chosen(floor_number: int)
signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_WIDTH := 236.0
const COLUMNS := 4
const BUTTON_SIZE := Vector2(48, 20)
const GAP := 6.0
const TOP := 30.0
const CAVE_CONFIG := preload("res://assets/data/cave.tres")
## Texto da parada do topo (o vulcao: CaveRules.summit_stop).
const TOP_LABEL := "Topo"

var _frame: Control
var _stops: Array[int] = []


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(stops: Array[int]) -> void:
	_stops = stops.duplicate()
	_build()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func close() -> void:
	if not visible:
		return
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	closed.emit()


func is_open() -> bool:
	return visible


func get_stops() -> Array[int]:
	return _stops


## Escolhe a parada (botao; usado tambem pelos testes).
func choose(floor_number: int) -> void:
	if floor_number not in _stops:
		return
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	floor_chosen.emit(floor_number)


func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var rows := ceili(float(_stops.size()) / COLUMNS)
	var height := TOP + rows * (BUTTON_SIZE.y + GAP) + 22.0
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -height / 2.0
	_frame.offset_bottom = height / 2.0
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_WIDTH - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	var title := BackpackUi.ink_label("Title", "Elevador da caverna", UiTheme.FONT_SIZE_TITLE)
	title.position = Vector2(12, 8)
	title.size = Vector2(FRAME_WIDTH - 24, 12)
	_frame.add_child(title)
	var grid_width := COLUMNS * BUTTON_SIZE.x + (COLUMNS - 1) * GAP
	for i in _stops.size():
		var stop := _stops[i]
		var button := Button.new()
		button.name = "Floor_%d" % stop
		button.text = TOP_LABEL if stop > CAVE_CONFIG.floors else "Andar %d" % stop
		UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(choose.bind(stop))
		_frame.add_child(button)
		button.position = Vector2((FRAME_WIDTH - grid_width) * 0.5 + (i % COLUMNS) * (BUTTON_SIZE.x + GAP),
			TOP + (i / COLUMNS) * (BUTTON_SIZE.y + GAP))
		button.size = BUTTON_SIZE
	var footer := BackpackUi.ink_label("FooterHint", "E / Esc: fechar", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.position = Vector2(12, height - 16)
	footer.size = Vector2(FRAME_WIDTH - 24, 10)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(footer)
