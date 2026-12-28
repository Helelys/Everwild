extends Control
## Provador do atelie (2026-12-27): as roupas em cartoes, as cores das duas pecas
## e o jogador vestido, girando. Provar e trocar de cor nao custa nada; o botao
## compra a roupa ou veste a que ja' e' do jogador. Abre depois da conversa com o
## Valentim (main.gd) e fecha com E/Esc ou no X. Regras em Wardrobe.

signal closed
## O jogador vestiu outra roupa ou outra cor (main.gd troca o sprite).
signal look_changed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const Creator := preload("res://scripts/ui/character_creator.gd")

const FRAME_SIZE := Vector2(372, 262)
const CARD := Vector2(56, 64)
const CARD_STEP := Vector2(59, 67)
const COLUMNS := 4
const LEFT := 12.0
const TOP := 26.0
const COLORS_TOP := 192.0
const SWATCHES := {&"shirt": 12.0, &"pants": 140.0}
const STAGE := Rect2(258, 26, 102, 182)
const HINT := "Provar é de graça."
const OWNED_TEXT := "Sua"

var _economy: Economy
var _trial: PlayerLook = PlayerLook.new()
var _frame: Control
var _coins: Label
var _name_label: Label
var _text_label: Label
var _message: Label
var _button: Button
var _preview: TextureRect
var _atlas: AtlasTexture
var _cards: Array[Card] = []
var _swatches: Dictionary = {}
var _color_labels: Dictionary = {}
var _time := 0.0


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if not visible or _atlas == null:
		return
	_time += delta
	var row: int = Creator.TURN_ROWS[int(_time / Creator.TURN_TIME) % Creator.TURN_ROWS.size()]
	var column: int = Creator.WALK_COLUMNS[int(_time / Creator.WALK_STEP) % Creator.WALK_COLUMNS.size()]
	_atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT, column, row)


func bind(economy: Economy) -> void:
	_economy = economy
	if _economy != null and not _economy.coins_changed.is_connected(_on_coins_changed):
		_economy.coins_changed.connect(_on_coins_changed)


func open(title: String) -> void:
	_trial = PlayerProfile.look.duplicate_look()
	_time = 0.0
	_build(title)
	visible = true
	_refresh()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_trial() -> PlayerLook:
	return _trial


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Prova a roupa `index` (clique no cartao).
func try_on(index: int) -> void:
	_trial.body = clampi(index, 0, PlayerLook.BODY_IDS.size() - 1)
	_message.text = HINT
	_refresh()


## Prova a cor `index` de &"shirt" ou &"pants".
func pick_color(group: StringName, index: int) -> void:
	_trial.colors[group] = clampi(index, 0, PlayerLook.option_count(group) - 1)
	_refresh()


## O botao: compra (e ja' sai vestido) ou so' veste. {performed, message}.
func confirm() -> Dictionary:
	var id := PlayerLook.BODY_IDS[_trial.body]
	var result := {"performed": true, "message": "Ficou ótimo!"}
	if not Wardrobe.owns(id):
		result = Wardrobe.buy(id, _economy)
	if bool(result["performed"]) and Wardrobe.wear(_trial):
		look_changed.emit()
	_refresh()
	_message.text = String(result["message"])
	return result


func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_SIZE.x / 2.0
	_frame.offset_right = FRAME_SIZE.x / 2.0
	_frame.offset_top = -FRAME_SIZE.y / 2.0
	_frame.offset_bottom = FRAME_SIZE.y / 2.0
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_SIZE.x - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	_add_label("Title", title, Rect2(LEFT, 8, 220, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_coins = _add_label("CoinsLabel", "", Rect2(FRAME_SIZE.x - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_build_cards()
	_name_label = _add_label("NameLabel", "", Rect2(LEFT, 163, 236, 11), UiTheme.FONT_SIZE_SECTION, Palette.HUD_INK)
	_text_label = _add_label("TextLabel", "", Rect2(LEFT, 176, 240, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	for group: StringName in SWATCHES:
		_build_swatches(group, SWATCHES[group])
	_build_preview()
	_message = _add_label("MessageLabel", HINT, Rect2(LEFT, 240, 240, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(STAGE.position.x, 240, STAGE.size.x, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _build_cards() -> void:
	_cards.clear()
	for i in PlayerLook.BODY_IDS.size():
		var card := Card.new()
		card.name = "Card_%s" % PlayerLook.BODY_IDS[i]
		card.focus_mode = Control.FOCUS_NONE
		card.pressed.connect(try_on.bind(i))
		_frame.add_child(card)
		card.position = Vector2(LEFT, TOP) + CARD_STEP * Vector2(i % COLUMNS, i / COLUMNS)
		card.size = CARD
		var atlas := AtlasTexture.new()
		atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT)
		card.figure = _figure(card, atlas, PlayerLook.BODY_RECT.size * 0.5, Vector2((CARD.x - 20.0) / 2.0, 4))
		card.tag = BackpackUi.ink_label("Tag", "", UiTheme.FONT_SIZE_SMALL)
		card.add_child(card.tag)
		card.tag.position = Vector2(0, CARD.y - 14)
		card.tag.size = Vector2(CARD.x, 10)
		card.tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cards.append(card)


func _build_swatches(group: StringName, x: float) -> void:
	_color_labels[group] = _add_label("Color_%s" % group, "", Rect2(x, COLORS_TOP, 116, 10), UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
	var row: Array[Creator.SwatchArt] = []
	for i in PlayerLook.option_count(group):
		var swatch := Creator.SwatchArt.new()
		swatch.name = "Swatch_%s_%d" % [group, i]
		swatch.color = PlayerLook.ramp(group, i)[Creator.SWATCH_TONE]
		swatch.tooltip_text = PlayerLook.option_name(group, i)
		swatch.focus_mode = Control.FOCUS_NONE
		swatch.pressed.connect(pick_color.bind(group, i))
		_frame.add_child(swatch)
		swatch.position = Vector2(x + i * Creator.SWATCH_STEP, COLORS_TOP + 13)
		swatch.size = Vector2(Creator.SWATCH_STEP, Creator.SWATCH_STEP + 2)
		row.append(swatch)
	_swatches[group] = row


func _build_preview() -> void:
	var stage := Creator.PieceArt.new()
	stage.name = "Stage"
	stage.piece = &"sunny_stage"
	_frame.add_child(stage)
	stage.position = STAGE.position
	stage.size = STAGE.size
	_atlas = AtlasTexture.new()
	_atlas.region = PlayerLook.cell_region(PlayerLook.BODY_RECT)
	var figure_size := PlayerLook.BODY_RECT.size * Creator.PREVIEW_SCALE
	_preview = _figure(stage, _atlas, figure_size, (STAGE.size - figure_size) / 2.0)
	_button = Button.new()
	_button.name = "ConfirmButton"
	UiTheme.style_button(_button, UiTheme.FONT_SIZE_BODY)
	_button.focus_mode = Control.FOCUS_NONE
	_button.pressed.connect(confirm)
	_frame.add_child(_button)
	_button.position = Vector2(STAGE.position.x, STAGE.end.y + 6)
	_button.size = Vector2(STAGE.size.x, 20)


func _figure(parent: Control, atlas: AtlasTexture, figure_size: Vector2, at: Vector2) -> TextureRect:
	var figure := TextureRect.new()
	figure.name = "Figure"
	figure.texture = atlas
	# A troca de cores exige a cor exata: com filtro linear, as bordas nao trocam.
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(figure)
	figure.size = figure_size
	figure.position = at
	return figure


func _add_label(label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	_frame.add_child(label)
	return label


func _on_coins_changed(_value: int) -> void:
	_refresh()


func _refresh() -> void:
	if _frame == null or not visible:
		return
	_coins.text = "%d moedas" % (_economy.get_coins() if _economy != null else 0)
	var material := _trial.make_material()
	for i in _cards.size():
		var id := PlayerLook.BODY_IDS[i]
		var card := _cards[i]
		(card.figure.texture as AtlasTexture).atlas = load(PlayerLook.sheet_path(_trial.hair, i)) as Texture2D
		card.figure.material = material
		card.tag.text = OWNED_TEXT if Wardrobe.owns(id) else str(Wardrobe.price(id))
		card.tag.add_theme_color_override("font_color", Palette.WOOD_MID if Wardrobe.owns(id) else Palette.GOLD_SHADE)
		card.chosen = i == _trial.body
		card.queue_redraw()
	var chosen := PlayerLook.BODY_IDS[_trial.body]
	var outfit := OutfitConfig.shared().outfit(chosen)
	_name_label.text = String(outfit["name"])
	_text_label.text = String(outfit["text"])
	for group: StringName in _swatches:
		var part := String(outfit["top" if group == &"shirt" else "bottom"])
		(_color_labels[group] as Label).text = "Cor %s: %s" % [part, PlayerLook.option_name(group, int(_trial.colors[group])).to_lower()]
		var row: Array[Creator.SwatchArt] = _swatches[group]
		for i in row.size():
			row[i].chosen = i == int(_trial.colors[group])
			row[i].queue_redraw()
	_atlas.atlas = load(PlayerLook.sheet_path(_trial.hair, _trial.body)) as Texture2D
	_preview.material = material
	if Wardrobe.owns(chosen):
		_button.disabled = Wardrobe.is_worn(_trial)
		_button.text = "Vestindo" if _button.disabled else "Vestir"
	else:
		_button.text = "Comprar (%d)" % Wardrobe.price(chosen)
		_button.disabled = not Wardrobe.blocker(chosen, _economy).is_empty()
		if _button.disabled:
			_message.text = Wardrobe.blocker(chosen, _economy)


## Cartao de uma roupa.
class Card:
	extends Button

	var figure: TextureRect
	var tag: Label
	var chosen := false

	func _ready() -> void:
		FineBox.bare(self)

	func _draw() -> void:
		draw_style_box(UiTheme.paper_card_box(chosen, is_hovered()), Rect2(Vector2.ZERO, size))
