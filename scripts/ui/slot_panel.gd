extends Control
## Lista dos 3 espacos de jogo salvo no menu principal (2026-12-22).
##
## Modo NEW ("Novo jogo"): escolher um espaco vazio comeca ali; um ocupado
## pergunta antes de apagar. Modo CONTINUE ("Continuar"): so os ocupados abrem.
## Cada espaco ocupado tem "Apagar", com confirmacao. Esc ou o X fecham.
## Emite chosen(slot) com o espaco pronto (jogo novo zerado ou jogo carregado).

signal chosen(slot: int)
signal closed

enum Mode { NEW, CONTINUE }

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ConfirmPanelScript := preload("res://scripts/ui/confirm_panel.gd")

const FRAME_WIDTH := 300.0
const FRAME_HEIGHT := 196.0
const ROW_HEIGHT := 44.0
const BUTTON_SIZE := Vector2(70, 18)

var mode: Mode = Mode.NEW
var _frame: Control
var _confirm: Control
## Acao esperando a confirmacao: {"kind": "overwrite"|"delete", "slot": n}.
var _asking: Dictionary = {}


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm = ConfirmPanelScript.new()
	_confirm.name = "Confirm"
	add_child(_confirm)
	_confirm.answered.connect(_on_confirm_answered)


func open(new_mode: Mode) -> void:
	mode = new_mode
	_asking = {}
	_build()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func is_open() -> bool:
	return visible


func is_confirm_open() -> bool:
	return _confirm.call("is_open")


func get_confirm() -> Control:
	return _confirm


func close() -> void:
	if not visible:
		return
	if is_confirm_open():
		_confirm.call("close")
		return
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Clique num espaco (botoes; os testes chamam direto).
func pick(slot: int) -> void:
	if mode == Mode.CONTINUE:
		if SaveGame.load_slot(slot):
			_finish(slot)
		return
	if SaveGame.has_slot(slot):
		var info := SaveGame.summary(slot)
		_ask("overwrite", slot, "Substituir jogo?",
			"Começar um jogo novo aqui apaga o jogo de %s. Isso não pode ser desfeito." % _owner(info))
		return
	SaveGame.start_new(slot)
	_finish(slot)


## "Apagar" de um espaco (pede confirmacao).
func ask_delete(slot: int) -> void:
	if not SaveGame.has_slot(slot):
		return
	var info := SaveGame.summary(slot)
	_ask("delete", slot, "Apagar jogo?", "Apagar o jogo de %s? Isso não pode ser desfeito." % _owner(info))


func _ask(kind: String, slot: int, title: String, text: String) -> void:
	_asking = {"kind": kind, "slot": slot}
	_confirm.call("open", title, text, "Sim, apagar", "Cancelar")


func _on_confirm_answered(yes: bool) -> void:
	var asking := _asking
	_asking = {}
	if not yes or asking.is_empty():
		return
	var slot := int(asking["slot"])
	if asking["kind"] == "overwrite":
		SaveGame.start_new(slot)
		_finish(slot)
	else:
		SaveGame.delete_slot(slot)
		_build()


func _finish(slot: int) -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	chosen.emit(slot)


static func _label(info: Dictionary) -> String:
	return "%s  ·  %s" % [str(info.get("nome", "?")), str(info.get("fazenda", "?"))]


## "Íris (Sítio Maré, dia 12)", para as perguntas de apagar.
static func _owner(info: Dictionary) -> String:
	return "%s (%s, dia %d)" % [str(info.get("nome", "?")), str(info.get("fazenda", "?")), int(info.get("dia", 1))]


func _build() -> void:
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
	move_child(_frame, 0)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_WIDTH - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	var title := BackpackUi.ink_label("Title", "Novo jogo: escolha um espaço" if mode == Mode.NEW else "Continuar",
		UiTheme.FONT_SIZE_TITLE)
	title.position = Vector2(12, 8)
	title.size = Vector2(FRAME_WIDTH - 24, 12)
	_frame.add_child(title)
	for slot in SaveGame.SLOTS:
		_build_row(slot, 30.0 + slot * (ROW_HEIGHT + 8.0))


func _build_row(slot: int, top: float) -> void:
	var info := SaveGame.summary(slot)
	var used := not info.is_empty()
	var line1 := "Espaço %d — %s" % [slot + 1, _label(info) if used else "vazio"]
	var line2 := "Dia %d  ·  %d moedas" % [int(info.get("dia", 1)), int(info.get("moedas", 0))] if used else ""
	var name_label := BackpackUi.ink_label("Slot%dName" % (slot + 1), line1, UiTheme.FONT_SIZE_SMALL)
	name_label.position = Vector2(14, top + 4)
	name_label.size = Vector2(FRAME_WIDTH - 110, 12)
	name_label.clip_text = true
	_frame.add_child(name_label)
	if used:
		var detail := BackpackUi.ink_label("Slot%dInfo" % (slot + 1), line2, UiTheme.FONT_SIZE_SMALL)
		detail.position = Vector2(14, top + 20)
		detail.size = Vector2(FRAME_WIDTH - 110, 12)
		_frame.add_child(detail)
	var pick_text := "Abrir" if mode == Mode.CONTINUE else ("Substituir" if used else "Começar")
	var pick_button := _button("Slot%dPick" % (slot + 1), pick_text, Vector2(FRAME_WIDTH - BUTTON_SIZE.x - 12, top))
	pick_button.disabled = mode == Mode.CONTINUE and not used
	pick_button.pressed.connect(pick.bind(slot))
	if used:
		var delete_button := _button("Slot%dDelete" % (slot + 1), "Apagar",
			Vector2(FRAME_WIDTH - BUTTON_SIZE.x - 12, top + BUTTON_SIZE.y + 4))
		delete_button.pressed.connect(ask_delete.bind(slot))


func _button(node_name: String, text: String, pos: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	button.focus_mode = Control.FOCUS_NONE
	_frame.add_child(button)
	button.position = pos
	button.size = BUTTON_SIZE
	return button
