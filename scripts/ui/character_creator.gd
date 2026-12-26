extends Control
## Criacao de personagem (2026-12-21), entre o menu principal e o jogo: nome do
## jogador, nome da fazenda, pronome (ajusta as falas) e aparencia, com o
## personagem girando numa previa. "Comecar" guarda o perfil
## (PlayerProfile.save_to), marca a abertura (PlayerProfile.intro_pending) e
## abre o jogo; "Voltar" (ou Esc) volta ao menu principal.
##
## Abre preenchida com o ultimo perfil salvo. Monta a tela em codigo, com a
## moldura de madeira da mochila sobre o fundo do menu principal.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const GAME_SCENE_PATH := "res://scenes/main.tscn"
const MENU_SCENE_PATH := "res://scenes/ui/main_menu.tscn"

const FRAME_SIZE := Vector2(560, 316)
const PREVIEW_BOX := Rect2(20, 40, 150, 200)
const PREVIEW_SCALE := 3.0
const ROW_TOP := 40.0
const ROW_HEIGHT := 26.0
## Altura dos campos e botoes das linhas.
const CONTROL_HEIGHT := 22.0
const LABEL_X := 188.0
const FIELD_X := 300.0
const FIELD_WIDTH := 236.0
## Passo da previa: um quadro de caminhada a cada WALK_STEP; vira de lado a cada TURN_TIME.
const WALK_STEP := 0.125
const TURN_TIME := 2.4
## Linhas da folha na ordem do giro: baixo, esquerda, cima, direita.
const TURN_ROWS: Array[int] = [0, 1, 3, 2]
const WALK_COLUMNS: Array[int] = [2, 3, 4, 5, 6, 7]
const FADE_TIME := 0.25

## Seletores "< valor >": [id do grupo em PlayerLook.cycle, rotulo].
const PICKERS: Array = [
	[&"style_body", "Corpo"], [&"style_hair", "Cabelo"], [&"hair", "Cor do cabelo"],
	[&"skin", "Pele"], [&"shirt", "Camiseta"], [&"pants", "Calça"],
]

var _look: PlayerLook
var _pronoun: int = PlayerProfile.PRONOUN_HE
var _frame: Control
var _name_edit: LineEdit
var _farm_edit: LineEdit
var _pronoun_buttons: Array[Button] = []
var _picker_values: Dictionary = {}
var _picker_labels: Dictionary = {}
var _preview: TextureRect
var _preview_atlas: AtlasTexture
var _hint: Label
var _start_button: Button
var _time: float = 0.0
var _leaving: bool = false


func _ready() -> void:
	theme = UiTheme.shared()
	PlayerProfile.load_from()
	_look = PlayerProfile.look.duplicate_look()
	_pronoun = PlayerProfile.pronoun
	_build()
	_name_edit.text = PlayerProfile.player_name
	_farm_edit.text = PlayerProfile.farm_name
	_refresh()
	_name_edit.grab_focus()
	_name_edit.caret_column = _name_edit.text.length()


func _process(delta: float) -> void:
	_time += delta
	var row: int = TURN_ROWS[int(_time / TURN_TIME) % TURN_ROWS.size()]
	var col: int = WALK_COLUMNS[int(_time / WALK_STEP) % WALK_COLUMNS.size()]
	_preview_atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT, col, row)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ escolhas

func get_look() -> PlayerLook:
	return _look


func get_pronoun() -> int:
	return _pronoun


func set_pronoun(value: int) -> void:
	_pronoun = clampi(value, 0, 2)
	_refresh()


func cycle(group: StringName, step: int) -> void:
	_look.cycle(group, step)
	_refresh()


## Sorteia a aparencia (os nomes ficam).
func randomize_look(rng: RandomNumberGenerator = null) -> void:
	var dice := rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		dice.randomize()
	_look.hair = dice.randi_range(0, PlayerLook.HAIR_IDS.size() - 1)
	_look.body = dice.randi_range(0, PlayerLook.BODY_IDS.size() - 1)
	for group: StringName in PlayerLook.COLOR_GROUPS:
		_look.colors[group] = dice.randi_range(0, PlayerLook.option_count(group) - 1)
	_refresh()


func set_names(player_name: String, farm_name: String) -> void:
	_name_edit.text = player_name
	_farm_edit.text = farm_name
	_refresh()


func can_start() -> bool:
	return not PlayerProfile.clean_name(_name_edit.text).is_empty() \
		and not PlayerProfile.clean_name(_farm_edit.text).is_empty()


## Guarda o perfil e abre o jogo com a abertura. Devolve false sem os nomes.
func start_game(change_scene: bool = true) -> bool:
	if _leaving or not can_start():
		_refresh()
		return false
	PlayerProfile.player_name = PlayerProfile.clean_name(_name_edit.text)
	PlayerProfile.farm_name = PlayerProfile.clean_name(_farm_edit.text)
	PlayerProfile.pronoun = _pronoun
	PlayerProfile.look = _look.duplicate_look()
	PlayerProfile.intro_pending = true
	PlayerProfile.save_to()
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	if change_scene:
		_leave_to(GAME_SCENE_PATH)
	return true


# ------------------------------------------------------------------ montagem

func _build() -> void:
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.divider_y = -1
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_SIZE.x / 2.0
	_frame.offset_right = FRAME_SIZE.x / 2.0
	_frame.offset_top = -FRAME_SIZE.y / 2.0
	_frame.offset_bottom = FRAME_SIZE.y / 2.0
	add_child(_frame)
	var title := BackpackUi.ink_label("Title", "Crie seu personagem", UiTheme.FONT_SIZE_TITLE, Palette.WOOD_SHADE)
	title.position = Vector2(20, 14)
	title.size = Vector2(FRAME_SIZE.x - 40, 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frame.add_child(title)
	_build_preview()
	var y := ROW_TOP
	_name_edit = _line_edit("NameEdit", "Seu nome", y)
	_row_label("Seu nome", y)
	y += ROW_HEIGHT
	_farm_edit = _line_edit("FarmEdit", "Nome da fazenda", y)
	_row_label("Fazenda", y)
	y += ROW_HEIGHT
	_row_label("Pronome", y)
	for i in PlayerProfile.PRONOUN_NAMES.size():
		var button := _button("Pronoun%d" % i, PlayerProfile.PRONOUN_NAMES[i], Vector2(FIELD_X + i * 80, y), Vector2(76, CONTROL_HEIGHT))
		var index := i
		button.pressed.connect(func() -> void: set_pronoun(index))
		_pronoun_buttons.append(button)
	y += ROW_HEIGHT
	for picker: Array in PICKERS:
		_build_picker(picker[0], picker[1], y)
		y += ROW_HEIGHT
	_hint = BackpackUi.ink_label("Hint", "", UiTheme.FONT_SIZE_SMALL, Palette.BERRY)
	_hint.position = Vector2(LABEL_X, y + 2)
	_hint.size = Vector2(FIELD_X + FIELD_WIDTH - LABEL_X, 10)
	_frame.add_child(_hint)
	var bottom := FRAME_SIZE.y - 34
	var random := _button("RandomButton", "Sortear visual", Vector2(PREVIEW_BOX.position.x, PREVIEW_BOX.end.y + 8), Vector2(PREVIEW_BOX.size.x, 20))
	random.pressed.connect(func() -> void: randomize_look())
	var back := _button("BackButton", "Voltar", Vector2(FIELD_X, bottom), Vector2(110, 22))
	back.pressed.connect(_on_back)
	_start_button = _button("StartButton", "Começar", Vector2(FIELD_X + FIELD_WIDTH - 110, bottom), Vector2(110, 22))
	_start_button.pressed.connect(func() -> void: start_game())
	_name_edit.text_submitted.connect(func(_t: String) -> void: _farm_edit.grab_focus())
	_farm_edit.text_submitted.connect(func(_t: String) -> void: start_game())


func _build_preview() -> void:
	var ground := ColorRect.new()
	ground.name = "PreviewGround"
	ground.position = PREVIEW_BOX.position
	ground.size = PREVIEW_BOX.size
	ground.color = Palette.GRASS_BASE
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(ground)
	var lawn := ColorRect.new()
	lawn.name = "PreviewLight"
	lawn.position = PREVIEW_BOX.position + Vector2(4, 4)
	lawn.size = PREVIEW_BOX.size - Vector2(8, 8)
	lawn.color = Palette.GRASS_LIGHT
	lawn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(lawn)
	_preview_atlas = AtlasTexture.new()
	_preview_atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT)
	_preview = TextureRect.new()
	_preview.name = "Preview"
	_preview.texture = _preview_atlas
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var preview_size := PlayerLook.BODY_RECT.size * PREVIEW_SCALE
	_preview.position = PREVIEW_BOX.get_center() - preview_size / 2.0
	_preview.size = preview_size
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_preview)


func _row_label(text: String, y: float) -> Label:
	var label := BackpackUi.ink_label("Label_" + text.replace(" ", "_"), text, UiTheme.FONT_SIZE_BODY)
	label.position = Vector2(LABEL_X, y + 4)
	label.size = Vector2(FIELD_X - LABEL_X - 6, 12)
	_frame.add_child(label)
	return label


func _line_edit(node_name: String, placeholder: String, y: float) -> LineEdit:
	var edit := LineEdit.new()
	edit.name = node_name
	edit.placeholder_text = placeholder
	edit.max_length = PlayerProfile.NAME_MAX
	edit.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	edit.add_theme_color_override("font_color", Palette.HUD_INK)
	edit.add_theme_color_override("font_placeholder_color", Palette.TEXT_DIM)
	edit.add_theme_color_override("caret_color", Palette.HUD_INK)
	edit.add_theme_stylebox_override("normal", UiTheme.make_button_box(Palette.TEXT_LIGHT))
	edit.add_theme_stylebox_override("focus", UiTheme.make_button_box(Palette.PETAL_WHITE))
	_tighten(edit, ["normal", "focus"])
	edit.text_changed.connect(func(_t: String) -> void: _refresh())
	_frame.add_child(edit)
	edit.position = Vector2(FIELD_X, y)
	edit.size = Vector2(FIELD_WIDTH, CONTROL_HEIGHT)
	return edit


func _button(node_name: String, text: String, pos: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
	_tighten(button, ["normal", "hover", "pressed", "disabled"])
	_frame.add_child(button)
	button.position = pos
	button.size = button_size
	return button


## Margens internas pequenas, para os controles caberem na altura da linha.
func _tighten(control: Control, styles: Array) -> void:
	for style: String in styles:
		var box := control.get_theme_stylebox(style)
		if box != null:
			box = box.duplicate() as StyleBox
			box.content_margin_top = 2.0
			box.content_margin_bottom = 2.0
			box.content_margin_left = 6.0
			box.content_margin_right = 6.0
			control.add_theme_stylebox_override(style, box)


func _build_picker(group: StringName, text: String, y: float) -> void:
	_picker_labels[group] = _row_label(text, y)
	var prev := _button("Prev_" + String(group), "<", Vector2(FIELD_X, y), Vector2(24, CONTROL_HEIGHT))
	prev.pressed.connect(func() -> void: cycle(group, -1))
	var value := BackpackUi.ink_label("Value_" + String(group), "", UiTheme.FONT_SIZE_BODY)
	value.position = Vector2(FIELD_X + 28, y + 4)
	value.size = Vector2(FIELD_WIDTH - 56, 12)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frame.add_child(value)
	_picker_values[group] = value
	var next := _button("Next_" + String(group), ">", Vector2(FIELD_X + FIELD_WIDTH - 24, y), Vector2(24, CONTROL_HEIGHT))
	next.pressed.connect(func() -> void: cycle(group, 1))


# ------------------------------------------------------------------ estado

func _refresh() -> void:
	for group: StringName in _picker_values:
		(_picker_values[group] as Label).text = _value_text(group)
	(_picker_labels[&"pants"] as Label).text = "Saia" if _look.body == 1 else "Calça"
	for i in _pronoun_buttons.size():
		var chosen := i == _pronoun
		_pronoun_buttons[i].add_theme_stylebox_override("normal",
			UiTheme.make_button_box(Palette.BUTTON_PRESSED if chosen else Palette.BUTTON_NORMAL))
		_tighten(_pronoun_buttons[i], ["normal"])
		_pronoun_buttons[i].add_theme_color_override("font_color", Palette.TEXT_GOLD if chosen else Palette.TEXT_LIGHT)
	_preview_atlas.atlas = load(PlayerLook.sheet_path(_look.hair, _look.body)) as Texture2D
	_preview.material = _look.make_material()
	var ready := can_start()
	_start_button.disabled = not ready
	_hint.text = "" if ready else "Escreva o seu nome e o da fazenda para começar."


func _value_text(group: StringName) -> String:
	match group:
		&"style_hair":
			return PlayerLook.HAIR_NAMES[_look.hair]
		&"style_body":
			return PlayerLook.BODY_NAMES[_look.body]
	return PlayerLook.option_name(group, int(_look.colors[group]))


func _on_back() -> void:
	if not _leaving:
		_leave_to(MENU_SCENE_PATH)


func _leave_to(scene_path: String) -> void:
	_leaving = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(scene_path))
