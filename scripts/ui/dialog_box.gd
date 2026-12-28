extends Control
## Caixa de dialogo dos moradores (embaixo da tela, moldura de madeira).
##
## Mostra uma fala por vez com efeito de maquina de escrever; E, Enter ou um
## clique revelam a fala inteira e, no segundo toque, passam para a proxima.
## Depois da ultima fala emite `finished` (main.gd devolve o controle ao
## jogador ou abre a loja/hospital). Esc fecha na hora.
##
## Com `choices` (2026-12-27), a ultima fala mostra botoes acima da caixa: clique,
## numero ou setas/W/S e E. A resposta fica em get_choice() quando `finished` sai
## (-1 = fechou sem escolher).

## Fim da conversa (ultima fala lida ou Esc).
signal finished

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const BOX_SIZE := Vector2(336, 70)
const BOTTOM_MARGIN := 10.0
## Moldura de madeira do retrato e o espaco entre ela e a caixa.
const PORTRAIT_BORDER := 5.0
const PORTRAIT_GAP := 4.0
## Letras por segundo do efeito de maquina de escrever.
const CHARS_PER_SECOND := 60.0
## Voz: letras por "blip" e a faixa de altura entre a mais grave e a mais aguda.
const CHARS_PER_BLIP := 5
const VOICE_LOW := 0.75
const VOICE_HIGH := 1.45

const CHOICE_SIZE := Vector2(300, 18)
const CHOICE_GAP := 3.0
const CHOICE_BORDER := 7.0
## Segundos em que as escolhas novas ignoram as teclas (o E de avancar a fala).
const CHOICE_GUARD := 0.25

var _frame: Control
var _portrait_frame: Control
var _portrait: TextureRect
var _name_label: Label
var _text_label: Label
var _hint: Label
var _lines: PackedStringArray = PackedStringArray()
var _index := 0
var _shown := 0.0
var _choices: PackedStringArray = PackedStringArray()
var _choice_required := false
var _choice := -1
var _choice_focus := 0
var _choice_guard := 0.0
var _choice_frame: Control
var _choice_buttons: Array[Button] = []


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.divider_y = -1
	_frame.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_frame.offset_left = -BOX_SIZE.x / 2.0
	_frame.offset_right = BOX_SIZE.x / 2.0
	_frame.offset_top = -BOX_SIZE.y - BOTTOM_MARGIN
	_frame.offset_bottom = -BOTTOM_MARGIN
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.gui_input.connect(_on_frame_input)
	add_child(_frame)
	_build_portrait()
	_name_label = BackpackUi.ink_label("NameLabel", "", UiTheme.FONT_SIZE_SECTION, Palette.WOOD_SHADE)
	_name_label.position = Vector2(14, 8)
	_name_label.size = Vector2(200, 12)
	_frame.add_child(_name_label)
	_text_label = BackpackUi.ink_label("TextLabel", "", UiTheme.FONT_SIZE_BODY)
	_text_label.position = Vector2(14, 23)
	_text_label.size = Vector2(BOX_SIZE.x - 28, 34)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_text_label)
	_hint = BackpackUi.ink_label("HintLabel", "E: continuar", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	_hint.position = Vector2(BOX_SIZE.x - 114, BOX_SIZE.y - 16)
	_hint.size = Vector2(100, 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_hint)


## Retrato de quem fala, em pe' ao lado da caixa (some para quem nao tem).
func _build_portrait() -> void:
	var outer := Portraits.SIZE + Vector2.ONE * PORTRAIT_BORDER * 2.0
	_portrait_frame = BackpackUi.FrameArt.new()
	_portrait_frame.name = "PortraitFrame"
	_portrait_frame.position = Vector2(-outer.x - PORTRAIT_GAP, BOX_SIZE.y - outer.y)
	_portrait_frame.size = outer
	_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.visible = false
	_frame.add_child(_portrait_frame)
	_portrait = TextureRect.new()
	_portrait.name = "Portrait"
	_portrait.position = Vector2.ONE * PORTRAIT_BORDER
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.size = Portraits.SIZE
	# Pixel art no tamanho da tela: sem suavizar.
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.add_child(_portrait)


## Abre a conversa com as falas do morador. `choices`: botoes na ultima fala;
## `required`: Esc nao fecha sem escolher.
func open(speaker: String, lines: PackedStringArray, choices: PackedStringArray = PackedStringArray(), required: bool = false) -> void:
	_drop_choices()
	_choices = choices
	_choice_required = required
	_choice = -1
	_lines = lines if not lines.is_empty() else PackedStringArray(["..."])
	_index = 0
	_name_label.text = speaker
	_portrait.texture = Portraits.of(speaker)
	_portrait_frame.visible = _portrait.texture != null
	visible = true
	_show_line()


func close() -> void:
	if not visible:
		return
	visible = false
	_drop_choices()
	finished.emit()


## Esc na conversa: fecha, menos quando a pergunta precisa de resposta.
func cancel() -> void:
	if not (_choice_required and not _choices.is_empty()):
		close()


## Escolha feita na ultima conversa (-1 = nenhuma).
func get_choice() -> int:
	return _choice


## True com os botoes de escolha na tela.
func is_choosing() -> bool:
	return visible and _choice_frame != null


func get_choices() -> PackedStringArray:
	return _choices


## Escolhe e fecha (botao, numero ou E).
func choose(index: int) -> void:
	if not is_choosing() or index < 0 or index >= _choices.size():
		return
	_choice = index
	close()


## Teclas durante a escolha: setas/W/S mudam, E/Enter confirma, 1 a 9 escolhe.
func handle_choice_key(event: InputEvent) -> void:
	if _choice_guard > 0.0 or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		_focus_choice(_choice_focus - 1)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		_focus_choice(_choice_focus + 1)
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept"):
		choose(_choice_focus)
	elif event is InputEventKey:
		choose((event as InputEventKey).physical_keycode - KEY_1)


func is_open() -> bool:
	return visible


func get_speaker() -> String:
	return _name_label.text


## True se quem fala tem retrato na tela.
func has_portrait() -> bool:
	return _portrait_frame.visible


## Fala atual (inteira, mesmo durante a maquina de escrever).
func get_current_line() -> String:
	return _lines[_index] if _index < _lines.size() else ""


func get_line_index() -> int:
	return _index


func is_line_complete() -> bool:
	return _text_label.visible_characters < 0 or _text_label.visible_characters >= _text_label.text.length()


## E/clique: completa a fala ou passa para a proxima (fecha depois da ultima).
func advance() -> void:
	if not visible:
		return
	if not is_line_complete():
		_text_label.visible_characters = -1
		_show_choices_if_due()
		return
	if is_choosing():
		return
	_index += 1
	if _index >= _lines.size():
		close()
		return
	_show_line()


## Voz de quem fala: um "blip" a cada tantas letras, sempre na mesma altura
## para o mesmo nome.
func _blip() -> void:
	SfxPlayer.play(&"voice", 0.0, voice_pitch(get_speaker()))


static func voice_pitch(speaker: String) -> float:
	return lerpf(VOICE_LOW, VOICE_HIGH, float(speaker.hash() % 100) / 99.0)


func _show_line() -> void:
	_text_label.text = _lines[_index]
	_text_label.visible_characters = 0
	_shown = 0.0
	_hint.text = "E: continuar" if _index < _lines.size() - 1 else "E: fechar"


## Ultima fala inteira na tela: entram os botoes.
func _show_choices_if_due() -> void:
	if _choices.is_empty() or _choice_frame != null or _index < _lines.size() - 1:
		return
	_choice_guard = CHOICE_GUARD
	_hint.text = "W/S e E, ou clique"
	var height := CHOICE_BORDER * 2.0 + CHOICE_SIZE.y * _choices.size() + CHOICE_GAP * (_choices.size() - 1)
	_choice_frame = BackpackUi.FrameArt.new()
	_choice_frame.name = "Choices"
	_choice_frame.size = Vector2(CHOICE_SIZE.x + CHOICE_BORDER * 2.0, height)
	_choice_frame.position = Vector2(BOX_SIZE.x - _choice_frame.size.x, -height - PORTRAIT_GAP)
	_choice_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.add_child(_choice_frame)
	for index in _choices.size():
		var button := Button.new()
		button.name = "Choice_%d" % index
		button.focus_mode = Control.FOCUS_NONE
		button.position = Vector2(CHOICE_BORDER, CHOICE_BORDER + (CHOICE_SIZE.y + CHOICE_GAP) * index)
		button.size = CHOICE_SIZE
		button.pressed.connect(choose.bind(index))
		button.mouse_entered.connect(_focus_choice.bind(index))
		_choice_frame.add_child(button)
		var label := BackpackUi.ink_label("Label", "%d. %s" % [index + 1, _choices[index]], UiTheme.FONT_SIZE_BODY)
		button.add_child(label)
		label.position = Vector2(8, 3)
		label.size = Vector2(CHOICE_SIZE.x - 16, 12)
		_choice_buttons.append(button)
	_focus_choice(0)


func _focus_choice(index: int) -> void:
	_choice_focus = posmod(index, _choice_buttons.size())
	for i in _choice_buttons.size():
		for state: String in ["normal", "hover", "pressed"]:
			_choice_buttons[i].add_theme_stylebox_override(state, UiTheme.paper_card_box(i == _choice_focus, state != "normal"))


func _drop_choices() -> void:
	if _choice_frame != null:
		_frame.remove_child(_choice_frame)
		_choice_frame.queue_free()
	_choice_frame = null
	_choice_buttons.clear()


func _process(delta: float) -> void:
	_choice_guard = maxf(0.0, _choice_guard - delta)
	if not visible or is_line_complete():
		return
	var before := int(_shown) / CHARS_PER_BLIP
	_shown += delta * CHARS_PER_SECOND
	if int(_shown) / CHARS_PER_BLIP != before:
		_blip()
	_text_label.visible_characters = mini(int(_shown), _text_label.text.length())
	if _text_label.visible_characters >= _text_label.text.length():
		_text_label.visible_characters = -1
		_show_choices_if_due()


func _on_frame_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
