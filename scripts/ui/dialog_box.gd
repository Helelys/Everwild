extends Control
## Caixa de dialogo dos moradores (embaixo da tela, moldura de madeira).
##
## Mostra uma fala por vez com efeito de maquina de escrever; E, Enter ou um
## clique revelam a fala inteira e, no segundo toque, passam para a proxima.
## Depois da ultima fala emite `finished` (main.gd devolve o controle ao
## jogador ou abre a loja/hospital). Esc fecha na hora.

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

var _frame: Control
var _portrait_frame: Control
var _portrait: TextureRect
var _name_label: Label
var _text_label: Label
var _hint: Label
var _lines: PackedStringArray = PackedStringArray()
var _index := 0
var _shown := 0.0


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
	# Pintura em resolucao maior que a da interface: reduzida com suavizacao.
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_frame.add_child(_portrait)


## Abre a conversa com as falas do morador.
func open(speaker: String, lines: PackedStringArray) -> void:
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
	finished.emit()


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


func _process(delta: float) -> void:
	if not visible or is_line_complete():
		return
	var before := int(_shown) / CHARS_PER_BLIP
	_shown += delta * CHARS_PER_SECOND
	if int(_shown) / CHARS_PER_BLIP != before:
		_blip()
	_text_label.visible_characters = mini(int(_shown), _text_label.text.length())
	if _text_label.visible_characters >= _text_label.text.length():
		_text_label.visible_characters = -1


func _on_frame_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
