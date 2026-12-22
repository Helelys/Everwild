extends Control
## Pergunta de sim ou nao (2026-12-22), no mesmo quadro de madeira do elevador
## da caverna: titulo, texto e os botoes "Sim" e "Nao". Responder emite
## answered(yes); Esc ou o X contam como "Nao". Usado no alerta de missao do
## barco do pescador ("Quer mesmo ir?").

signal answered(yes: bool)
signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_WIDTH := 252.0
const FRAME_HEIGHT := 112.0
const BUTTON_SIZE := Vector2(76, 20)

var _frame: Control
var _title := ""
var _text := ""
## Ultima resposta: 1 = primeiro botao, 0 = segundo, -1 = fechou sem escolher.
var last_answer: int = -1
## True: Esc/X contam como o segundo botao. False: so' fecham (os dois botoes
## sao escolhas, como na cama: "Até amanhã" / "Até a noite").
var cancel_answers_no: bool = true


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Abre a pergunta (o texto quebra em linhas sozinho).
func open(title: String, text: String, yes_text: String = "Sim", no_text: String = "Não",
		cancel_is_no: bool = true) -> void:
	cancel_answers_no = cancel_is_no
	last_answer = -1
	_title = title
	_text = text
	_build(yes_text, no_text)
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func is_open() -> bool:
	return visible


func get_title() -> String:
	return _title


func get_text() -> String:
	return _text


## Responde (botoes; os testes chamam direto).
func answer(yes: bool) -> void:
	if not visible:
		return
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_answer = 1 if yes else 0
	answered.emit(yes)
	closed.emit()


## Fecha sem escolher: conta como "Nao" (ou so' fecha, com cancel_answers_no false).
func close() -> void:
	if cancel_answers_no:
		answer(false)
		return
	if not visible:
		return
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_answer = -1
	closed.emit()


func _build(yes_text: String, no_text: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -FRAME_HEIGHT / 2.0
	_frame.offset_bottom = FRAME_HEIGHT / 2.0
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
	var title := BackpackUi.ink_label("Title", _title, UiTheme.FONT_SIZE_TITLE)
	title.position = Vector2(12, 8)
	title.size = Vector2(FRAME_WIDTH - 24, 12)
	_frame.add_child(title)
	var body := BackpackUi.ink_label("Text", _text, UiTheme.FONT_SIZE_SMALL)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.position = Vector2(12, 26)
	body.size = Vector2(FRAME_WIDTH - 24, 44)
	_frame.add_child(body)
	var gap := 14.0
	var left := (FRAME_WIDTH - BUTTON_SIZE.x * 2.0 - gap) / 2.0
	for i in 2:
		var button := Button.new()
		button.name = "YesButton" if i == 0 else "NoButton"
		button.text = yes_text if i == 0 else no_text
		UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(answer.bind(i == 0))
		_frame.add_child(button)
		button.position = Vector2(left + i * (BUTTON_SIZE.x + gap), FRAME_HEIGHT - BUTTON_SIZE.y - 14.0)
		button.size = BUTTON_SIZE
