class_name FocusPause
extends CanvasLayer
## Pausa ao sair da janela (2026-12-28): com Alt+Tab o jogo inteiro congela
## (mundo, relogio, batalha, conversas) e o som se cala. Ao voltar, um clique ou
## uma tecla continua de onde parou, sem valer como comando do jogo.
##
## Congela pelo Engine.time_scale, e nao por SceneTree.paused: o paused ja' para
## so' o mundo quando uma tela abre (main.gd), e a batalha roda mesmo com ele.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const PLATE_SIZE := Vector2(210, 50)
const TITLE := "Pausado"
const HINT := "Clique ou aperte uma tecla para continuar"

var _time_scale := 1.0
var _was_muted := false


func _ready() -> void:
	name = "FocusPause"
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var root := Control.new()
	root.name = "Root"
	root.theme = UiTheme.shared()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(Palette.INK_DARK, 0.6)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var plate := Panel.new()
	plate.name = "Plate"
	plate.add_theme_stylebox_override("panel", UiTheme.panel_stylebox())
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.set_anchors_preset(Control.PRESET_CENTER)
	plate.offset_left = -PLATE_SIZE.x / 2.0
	plate.offset_right = PLATE_SIZE.x / 2.0
	plate.offset_top = -PLATE_SIZE.y / 2.0
	plate.offset_bottom = PLATE_SIZE.y / 2.0
	root.add_child(plate)
	_add_label(plate, "Title", TITLE, UiTheme.ROLE_TITLE, 9.0)
	_add_label(plate, "Hint", HINT, UiTheme.ROLE_SMALL, 27.0)


func _add_label(plate: Control, label_name: String, text: String, role: String, top: float) -> void:
	var label := Label.new()
	label.name = label_name
	label.text = text
	label.label_settings = UiTheme.label_settings(role)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, top)
	label.size = Vector2(PLATE_SIZE.x, 13)
	plate.add_child(label)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and GameSettings.owns_window(get_tree()):
		pause()


func _exit_tree() -> void:
	resume()


func is_paused() -> bool:
	return visible


## Congela o jogo e mostra o aviso. O mouse fica solto ate' continuar.
func pause() -> void:
	if visible:
		return
	visible = true
	_time_scale = Engine.time_scale
	Engine.time_scale = 0.0
	_was_muted = AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, true)
	# Por ultimo entre os irmaos: recebe os comandos antes da batalha e das telas.
	if get_parent() != null:
		get_parent().move_child(self, -1)
	_refresh_mouse(true)


func resume() -> void:
	if not visible:
		return
	visible = false
	Engine.time_scale = _time_scale
	AudioServer.set_bus_mute(0, _was_muted)
	_refresh_mouse(false)


func _refresh_mouse(free: bool) -> void:
	var settings := GameSettings.instance(self)
	if settings != null:
		settings.set_mouse_free(free)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) \
			and event.is_pressed() and not event.is_echo():
		resume()
