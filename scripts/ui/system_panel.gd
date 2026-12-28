extends Control
## Aba "Menu" (2026-12-21): voltar ao jogo, opcoes, tela inicial e sair, no
## mesmo caderno das outras abas. A partida so' e' salva ao dormir, entao sair pede
## um segundo clique.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_SIZE := Vector2(268, 226)
const TITLE_SCENE := "res://scenes/ui/main_menu.tscn"
const BUTTON_SIZE := Vector2(150, 30)
const WARNING := "O jogo salva ao dormir: o que você fez hoje será perdido. Clique de novo para confirmar."
const ACTIONS := {&"resume": "Voltar ao jogo", &"options": "Opções", &"title": "Tela inicial", &"quit": "Sair do jogo"}

signal tab_requested(tab: StringName)

var _frame: Control
var _warning: Label
var _options: OptionsMenu
var _pending: StringName = &""


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, 0, BackpackUi.TAB_SYSTEM,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	var title := BackpackUi.ink_label("Title", "Menu", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(180, 12)
	_frame.add_child(title)
	var y := 32.0
	for action: StringName in ACTIONS:
		var button := Button.new()
		button.name = "Button_%s" % action
		button.text = ACTIONS[action]
		UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
		button.position = Vector2((FRAME_SIZE.x - BUTTON_SIZE.x) * 0.5, y)
		button.size = BUTTON_SIZE
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(activate.bind(action))
		_frame.add_child(button)
		y += BUTTON_SIZE.y + 6.0
	_warning = BackpackUi.ink_label("Warning", "", UiTheme.FONT_SIZE_SMALL, Palette.BERRY)
	_warning.position = Vector2(20, y + 4)
	_warning.size = Vector2(FRAME_SIZE.x - 40, 30)
	_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frame.add_child(_warning)
	_options = OptionsMenu.new()
	_options.name = "OptionsMenu"
	_options.visible = false
	add_child(_options)
	_options.closed.connect(func() -> void: _frame.visible = true)


func open() -> void:
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.visible = true
	_set_pending(&"")


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_options.visible = false


func is_open() -> bool:
	return visible


## Tela de opcoes aberta por cima da aba (ela trata o proprio Esc).
func is_options_open() -> bool:
	return visible and _options.visible


func get_warning_text() -> String:
	return _warning.text


## Botao apertado. Sair (de qualquer jeito) precisa de confirmacao.
func activate(action: StringName) -> void:
	match action:
		&"resume":
			close()
		&"options":
			_set_pending(&"")
			_frame.visible = false
			_options.open()
		_:
			if _pending != action:
				_set_pending(action)
			elif action == &"title":
				get_tree().change_scene_to_file(TITLE_SCENE)
			else:
				get_tree().quit()


func _set_pending(action: StringName) -> void:
	_pending = action
	_warning.text = WARNING if action != &"" else ""
