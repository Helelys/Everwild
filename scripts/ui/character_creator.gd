extends Control
## Criacao de personagem (2026-12-21), entre o menu principal e o jogo: nome do
## jogador, nome da fazenda, pronome (ajusta as falas) e aparencia, com o
## personagem girando numa previa. "Comecar" guarda o perfil
## (PlayerProfile.save_to), marca a abertura (PlayerProfile.intro_pending) e
## abre o jogo; "Voltar" (ou Esc) volta ao menu principal.
##
## Refeita em 2026-12-27: dois paineis sobre o sitio de dia (creator_backdrop.gd).
## A esquerda, quem e' o personagem; a direita, as cores em amostras e a previa.
## Abre preenchida com o ultimo perfil salvo. Monta a tela em codigo, com as
## pecas "sunny_*" de art_src/scenery/creator_ui.mjs.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const GAME_SCENE_PATH := "res://scenes/main.tscn"
const MENU_SCENE_PATH := "res://scenes/ui/main_menu.tscn"

## Paineis, em pixels da tela de 640x360 (a sombra desce mais 3).
const FORM_RECT := Rect2(104, 47, 188, 262)
const LOOK_RECT := Rect2(300, 58, 236, 240)
## Espessura da madeira e respiro ate' o conteudo.
const PADDING := 12.0
const HEADER_HEIGHT := 34.0
const RIBBON_SIZE := Vector2(166, 36)
## Painel da esquerda: rotulo pequeno em cima e controle embaixo.
const FORM_TOP := 39.0
const FORM_STEP := 36.0
const LABEL_HEIGHT := 11.0
const CONTROL_HEIGHT := 20.0
const BUTTON_HEIGHT := 22.0
const GAP := 5.0
## Painel da direita: secoes de cor e a caixa da previa.
const COLORS_WIDTH := 112.0
const SECTION_STEP := 46.0
const SWATCH_STEP := 14.0
const SWATCH_SIZE := 10.0
const RING_SIZE := 16.0
const STAGE_RECT := Rect2(130, 12, 94, 180)
const PREVIEW_SCALE := 2.0
## Passo da previa: um quadro de caminhada a cada WALK_STEP; vira de lado a cada TURN_TIME.
const WALK_STEP := 0.125
const TURN_TIME := 2.4
## Linhas da folha na ordem do giro: baixo, esquerda, cima, direita.
const TURN_ROWS: Array[int] = [0, 1, 3, 2]
const WALK_COLUMNS: Array[int] = [2, 3, 4, 5, 6, 7]
const FADE_TIME := 0.25
## Tom da rampa (0 a 4, do escuro ao claro) mostrado na amostra de cor.
const SWATCH_TONE := 3
## A pele mostra o tom do rosto, que e' o mais claro.
const SKIN_TONE := 4

## Seletores "< valor >" da esquerda: [id do grupo em PlayerLook.cycle, rotulo].
const PICKERS: Array = [[&"style_body", "Roupa"], [&"style_hair", "Penteado"]]
## Secoes de amostras da direita: [grupo de cor, titulo].
const COLOR_SECTIONS: Array = [[&"skin", "Pele"], [&"hair", "Cabelo"], [&"shirt", "Camiseta"], [&"pants", "Calça"]]

var _look: PlayerLook
var _pronoun: int = PlayerProfile.PRONOUN_HE
var _form: Control
var _look_panel: Control
var _name_edit: LineEdit
var _farm_edit: LineEdit
var _pronoun_buttons: Array[Button] = []
var _picker_values: Dictionary = {}
## Titulo, nome da cor e amostras de cada grupo.
var _section_titles: Dictionary = {}
var _color_names: Dictionary = {}
var _swatches: Dictionary = {}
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


## Escolhe direto a cor `index` de um grupo (clique na amostra).
func pick_color(group: StringName, index: int) -> void:
	_look.colors[group] = clampi(index, 0, PlayerLook.option_count(group) - 1)
	_refresh()


## Sorteia a aparencia (os nomes ficam).
func randomize_look(rng: RandomNumberGenerator = null) -> void:
	var dice := rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		dice.randomize()
	_look.hair = dice.randi_range(0, PlayerLook.HAIR_IDS.size() - 1)
	_look.body = dice.randi_range(0, PlayerLook.STARTER_BODIES - 1)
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
	_form = _panel("FormPanel", &"sunny_frame", FORM_RECT)
	_look_panel = _panel("LookPanel", &"sunny_frame_brown", LOOK_RECT)
	_build_header()
	var width := FORM_RECT.size.x - PADDING * 2.0
	var y := FORM_TOP
	_field_label("Seu nome", y)
	_name_edit = _line_edit("NameEdit", "Seu nome", y + LABEL_HEIGHT, width)
	y += FORM_STEP
	_field_label("Nome da fazenda", y)
	_farm_edit = _line_edit("FarmEdit", "Nome da fazenda", y + LABEL_HEIGHT, width)
	y += FORM_STEP
	_field_label("Pronome", y)
	var count := PlayerProfile.PRONOUN_NAMES.size()
	var each := (width - GAP * (count - 1)) / count
	for i in count:
		var button := _button(_form, "Pronoun%d" % i, PlayerProfile.PRONOUN_NAMES[i],
			Rect2(PADDING + i * (each + GAP), y + LABEL_HEIGHT, each, CONTROL_HEIGHT), &"sunny_field")
		button.pressed.connect(set_pronoun.bind(i))
		_pronoun_buttons.append(button)
	y += FORM_STEP
	for picker: Array in PICKERS:
		_field_label(picker[1], y)
		_build_picker(picker[0], y + LABEL_HEIGHT, width)
		y += FORM_STEP
	var half := (width - GAP) / 2.0
	var bottom := FORM_RECT.size.y - PADDING - BUTTON_HEIGHT + 2.0
	var back := _button(_form, "BackButton", "Voltar", Rect2(PADDING, bottom, half, BUTTON_HEIGHT), &"sunny_brown")
	back.pressed.connect(_on_back)
	_start_button = _button(_form, "StartButton", "Começar", Rect2(PADDING + half + GAP, bottom, half, BUTTON_HEIGHT), &"sunny_green")
	_start_button.pressed.connect(func() -> void: start_game())
	_build_look_panel()
	_name_edit.text_submitted.connect(func(_t: String) -> void: _farm_edit.grab_focus())
	_farm_edit.text_submitted.connect(func(_t: String) -> void: start_game())


func _panel(node_name: String, piece: StringName, rect: Rect2) -> Control:
	var panel := PieceArt.new()
	panel.name = node_name
	panel.piece = piece
	panel.overflow = 3.0
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	panel.position = rect.position
	panel.size = rect.size
	return panel


func _piece(parent: Control, node_name: String, piece: StringName, rect: Rect2) -> PieceArt:
	var art := PieceArt.new()
	art.name = node_name
	art.piece = piece
	parent.add_child(art)
	art.position = rect.position
	art.size = rect.size
	return art


## Faixa laranja com a fita de papel do titulo.
func _build_header() -> void:
	_piece(_form, "Header", &"sunny_header", Rect2(3, 3, FORM_RECT.size.x - 6, HEADER_HEIGHT))
	var ribbon := Rect2(Vector2((FORM_RECT.size.x - RIBBON_SIZE.x) / 2.0, 1), RIBBON_SIZE)
	_piece(_form, "Ribbon", &"sunny_ribbon", ribbon).whole = true
	var title := _label(_form, "Title", "Novo jogo".to_upper(), UiTheme.FONT_SIZE_DISPLAY, Rect2(ribbon.position + Vector2(0, 5), Vector2(ribbon.size.x, 20)))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _build_look_panel() -> void:
	var y := PADDING
	for section: Array in COLOR_SECTIONS:
		_build_colors(section[0], section[1], y)
		y += SECTION_STEP
	_build_preview()
	var random := _button(_look_panel, "RandomButton", "Sortear visual",
		Rect2(PADDING, LOOK_RECT.size.y - PADDING - BUTTON_HEIGHT + 2.0, LOOK_RECT.size.x - PADDING * 2.0, BUTTON_HEIGHT), &"sunny_brown")
	random.pressed.connect(func() -> void: randomize_look())
	_hint = _label(self, "Hint", "", UiTheme.FONT_SIZE_BODY, Rect2(0, FORM_RECT.end.y + 12, size.x, 12))
	_hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_KEEP_HEIGHT)
	_hint.offset_top = FORM_RECT.end.y + 12
	_hint.offset_bottom = _hint.offset_top + 12
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	_hint.add_theme_color_override("font_outline_color", Palette.HUD_INK)
	_hint.add_theme_constant_override("outline_size", UiTheme.OUTLINE_LEGACY)


## Titulo entre dois riscos, a fila de amostras e o nome da cor escolhida.
func _build_colors(group: StringName, text: String, y: float) -> void:
	var rule := RuleArt.new()
	rule.name = "Title_" + String(group)
	rule.text = text
	_look_panel.add_child(rule)
	rule.position = Vector2(PADDING, y)
	rule.size = Vector2(COLORS_WIDTH, 11)
	_section_titles[group] = rule
	var count := PlayerLook.option_count(group)
	var x := PADDING + (COLORS_WIDTH - count * SWATCH_STEP) / 2.0
	var row: Array[SwatchArt] = []
	for i in count:
		var swatch := SwatchArt.new()
		swatch.name = "Swatch_%s_%d" % [group, i]
		swatch.color = PlayerLook.ramp(group, i)[SKIN_TONE if group == &"skin" else SWATCH_TONE]
		swatch.tooltip_text = PlayerLook.option_name(group, i)
		swatch.focus_mode = Control.FOCUS_NONE
		swatch.pressed.connect(pick_color.bind(group, i))
		_look_panel.add_child(swatch)
		swatch.position = Vector2(x + i * SWATCH_STEP, y + 12)
		swatch.size = Vector2(SWATCH_STEP, SWATCH_STEP + 2)
		row.append(swatch)
	_swatches[group] = row
	var chosen := _label(_look_panel, "Value_" + String(group), "", UiTheme.FONT_SIZE_SMALL, Rect2(PADDING, y + 29, COLORS_WIDTH, 10))
	chosen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chosen.add_theme_color_override("font_color", Palette.WOOD_MID)
	_color_names[group] = chosen


func _build_preview() -> void:
	_piece(_look_panel, "PreviewStage", &"sunny_stage", STAGE_RECT)
	_preview_atlas = AtlasTexture.new()
	_preview_atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT)
	_preview = TextureRect.new()
	_preview.name = "Preview"
	_preview.texture = _preview_atlas
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_look_panel.add_child(_preview)
	_preview.size = PlayerLook.BODY_RECT.size * PREVIEW_SCALE
	_preview.position = STAGE_RECT.get_center() - _preview.size / 2.0


func _label(parent: Control, node_name: String, text: String, font_size: int, rect: Rect2) -> Label:
	var label := BackpackUi.ink_label(node_name, text, font_size)
	parent.add_child(label)
	label.position = rect.position
	label.size = rect.size
	return label


func _field_label(text: String, y: float) -> void:
	_label(_form, "Label_" + text.replace(" ", "_"), text.to_upper(), UiTheme.FONT_SIZE_SMALL,
		Rect2(PADDING + 1, y, FORM_RECT.size.x - PADDING * 2.0, LABEL_HEIGHT))


func _line_edit(node_name: String, placeholder: String, y: float, width: float) -> LineEdit:
	var edit := LineEdit.new()
	edit.name = node_name
	edit.placeholder_text = placeholder
	edit.max_length = PlayerProfile.NAME_MAX
	edit.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	edit.add_theme_color_override("font_color", Palette.HUD_INK)
	edit.add_theme_color_override("font_placeholder_color", Palette.TEXT_DIM)
	edit.add_theme_color_override("caret_color", Palette.HUD_INK)
	edit.add_theme_stylebox_override("normal", FineBox.create(&"sunny_field", Vector2(7, 2)))
	edit.add_theme_stylebox_override("focus", FineBox.create(&"sunny_field_on", Vector2(7, 2)))
	edit.text_changed.connect(func(_t: String) -> void: _refresh())
	_form.add_child(edit)
	edit.position = Vector2(PADDING, y)
	edit.size = Vector2(width, CONTROL_HEIGHT)
	return edit


func _button(parent: Control, node_name: String, text: String, rect: Rect2, piece: StringName) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
	_dress_button(button, piece)
	parent.add_child(button)
	button.position = rect.position
	button.size = rect.size
	return button


## Caixas de um botao: verde e marrom tem os tres estados; os campos claros, um so'.
func _dress_button(button: Button, piece: StringName) -> void:
	var pale := piece == &"sunny_field" or piece == &"sunny_choice"
	var margin := Vector2(4, 2)
	button.add_theme_stylebox_override("normal", FineBox.create(piece, margin))
	button.add_theme_stylebox_override("hover", FineBox.create(&"sunny_field_on" if pale else StringName(piece + "_hover"), margin))
	var down := FineBox.create(&"sunny_choice" if pale else StringName(piece + "_pressed"), margin)
	if not pale:
		# O texto desce junto com a chapa.
		down.content_margin_top += 2.0
	button.add_theme_stylebox_override("pressed", down)
	button.add_theme_stylebox_override("disabled", FineBox.create(&"sunny_off", margin))
	button.add_theme_color_override("font_disabled_color", Palette.HUD_PAPER_LIGHT)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, Palette.HUD_INK if pale else Palette.HUD_PAPER_LIGHT)


func _build_picker(group: StringName, y: float, width: float) -> void:
	_piece(_form, "Field_" + String(group), &"sunny_field", Rect2(PADDING, y, width, CONTROL_HEIGHT))
	var value := _label(_form, "Value_" + String(group), "", UiTheme.FONT_SIZE_BODY, Rect2(PADDING + CONTROL_HEIGHT, y, width - CONTROL_HEIGHT * 2.0, CONTROL_HEIGHT))
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_picker_values[group] = value
	for step: int in [-1, 1]:
		var arrow := ArrowArt.new()
		arrow.name = ("Prev_" if step < 0 else "Next_") + String(group)
		arrow.piece = &"chevron_left" if step < 0 else &"chevron_right"
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.pressed.connect(cycle.bind(group, step))
		_form.add_child(arrow)
		arrow.position = Vector2(PADDING if step < 0 else PADDING + width - CONTROL_HEIGHT, y)
		arrow.size = Vector2(CONTROL_HEIGHT, CONTROL_HEIGHT)


# ------------------------------------------------------------------ estado

func _refresh() -> void:
	(_picker_values[&"style_body"] as Label).text = PlayerLook.BODY_NAMES[_look.body]
	(_picker_values[&"style_hair"] as Label).text = PlayerLook.HAIR_NAMES[_look.hair]
	for group: StringName in _swatches:
		var chosen := int(_look.colors[group])
		(_color_names[group] as Label).text = PlayerLook.option_name(group, chosen)
		var row: Array[SwatchArt] = _swatches[group]
		for i in row.size():
			row[i].chosen = i == chosen
			row[i].queue_redraw()
	var pants := _section_titles[&"pants"] as RuleArt
	pants.text = "Saia" if _look.body == 1 else "Calça"
	pants.queue_redraw()
	for i in _pronoun_buttons.size():
		_dress_button(_pronoun_buttons[i], &"sunny_choice" if i == _pronoun else &"sunny_field")
		if i != _pronoun:
			_pronoun_buttons[i].add_theme_color_override("font_color", Palette.WOOD_LIGHT)
	_preview_atlas.atlas = load(PlayerLook.sheet_path(_look.hair, _look.body)) as Texture2D
	_preview.material = _look.make_material()
	var ready := can_start()
	_start_button.disabled = not ready
	_hint.text = "" if ready else "Escreva o seu nome e o da fazenda para começar."


func _on_back() -> void:
	if not _leaving:
		_leave_to(MENU_SCENE_PATH)


func _leave_to(scene_path: String) -> void:
	_leaving = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(scene_path))


# ------------------------------------------------------------------ desenho

## Uma peca de FineBox: esticada no tamanho do no', ou inteira (`whole`).
class PieceArt:
	extends Control

	var piece: StringName
	var whole := false
	## Quanto a sombra passa do no' para baixo.
	var overflow := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		FineBox.dress(self)
		resized.connect(queue_redraw)

	func _draw() -> void:
		if whole:
			FineBox.stamp(get_canvas_item(), piece, Vector2.ZERO)
		else:
			FineBox.paint(get_canvas_item(), piece, Rect2(Vector2.ZERO, size + Vector2(0, overflow)))


## Titulo de secao entre dois riscos.
class RuleArt:
	extends Control

	var text := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var font := get_theme_default_font()
		var caption := text.to_upper()
		var wide := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE_BODY).x
		var side := (size.x - wide) / 2.0 - 5.0
		var line := Color(Palette.WOOD_MID, 0.45)
		draw_rect(Rect2(0, 5, side, 0.5), line)
		draw_rect(Rect2(size.x - side, 5, side, 0.5), line)
		draw_string(font, Vector2((size.x - wide) / 2.0, 8.5), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)


## Amostra de cor; a escolhida ganha a moldura em volta.
class SwatchArt:
	extends Button

	var color := Color.WHITE
	var chosen := false

	func _ready() -> void:
		FineBox.bare(self)

	func _draw() -> void:
		var middle := size / 2.0
		var side := SWATCH_SIZE - (1.0 if button_pressed and not chosen else 0.0)
		FineBox.paint(get_canvas_item(), &"swatch", Rect2(middle - Vector2(side, side) / 2.0, Vector2(side, side)), color)
		if chosen or is_hovered():
			FineBox.stamp(get_canvas_item(), &"swatch_ring", middle - Vector2(RING_SIZE, RING_SIZE) / 2.0, Color(Color.WHITE, 1.0 if chosen else 0.45))


## Seta "<" ou ">" de um seletor.
class ArrowArt:
	extends Button

	var piece: StringName

	func _ready() -> void:
		FineBox.bare(self)

	func _draw() -> void:
		var name_now := StringName(piece + "_lit") if is_hovered() else piece
		FineBox.stamp(get_canvas_item(), name_now, size / 2.0 - Vector2(4, 4))
