extends Control
## Painel da marceneira (2026-12-21): o nivel atual da casa, o proximo, o que
## a reforma traz, o preco e o botao Reformar. Abre depois da conversa com a
## Dalva (main.gd) e fecha com E/Esc ou no X. As regras ficam em HouseUpgrades.

## O painel fechou (main.gd encerra a conversa com a marceneira).
signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_SIZE := Vector2(300, 132)
const BUTTON_SIZE := Vector2(72, 18)

var _economy: Economy
var _frame: Control
var _coins: Label
var _level: Label
var _next: Label
var _description: Label
var _cost: Label
var _button: Button
var _message: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(economy: Economy) -> void:
	_economy = economy
	if _economy != null and not _economy.coins_changed.is_connected(_on_coins_changed):
		_economy.coins_changed.connect(_on_coins_changed)


func open(title: String) -> void:
	_build(title)
	visible = true
	_message.text = ""
	_refresh()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Faz a proxima reforma (botao Reformar; usado tambem pelos testes).
func upgrade() -> Dictionary:
	var result := HouseUpgrades.upgrade(_economy, get_tree())
	_refresh()
	if _message != null:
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
	_add_label("Title", title, Rect2(12, 8, 180, 12), UiTheme.FONT_SIZE_TITLE)
	_coins = _add_label("CoinsLabel", "", Rect2(FRAME_SIZE.x - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_level = _add_label("LevelLabel", "", Rect2(12, 28, 276, 11), UiTheme.FONT_SIZE_BODY)
	_next = _add_label("NextLabel", "", Rect2(12, 42, 276, 11), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_description = _add_label("DescriptionLabel", "", Rect2(12, 55, 276, 24), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cost = _add_label("CostLabel", "", Rect2(12, 86, 180, 11), UiTheme.FONT_SIZE_BODY)
	_button = Button.new()
	_button.name = "UpgradeButton"
	_button.text = "Reformar"
	_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(_button, UiTheme.FONT_SIZE_SMALL)
	_button.pressed.connect(func() -> void: upgrade())
	_frame.add_child(_button)
	_button.position = Vector2(FRAME_SIZE.x - BUTTON_SIZE.x - 12, 82)
	_button.size = BUTTON_SIZE
	_message = _add_label("MessageLabel", "", Rect2(12, FRAME_SIZE.y - 30, 276, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(12, FRAME_SIZE.y - 18, 276, 10),
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_label(label_name: String, text: String, rect: Rect2, font_size: int, color: Color = Palette.HUD_INK) -> Label:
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
	var level := HouseUpgrades.level()
	_level.text = "Sua casa: %s (nivel %d de %d)" % [HouseUpgrades.level_name(level), level + 1, HouseUpgrades.max_level() + 1]
	if HouseUpgrades.is_maxed():
		_next.text = "Sua casa ja' esta' no maior tamanho!"
		_description.text = ""
		_cost.text = ""
		_button.disabled = true
		return
	_next.text = "Reforma: %s" % HouseUpgrades.level_name(level + 1)
	_description.text = HouseUpgrades.next_description()
	var cost := HouseUpgrades.next_cost()
	_cost.text = "Custo: gratis (fica pronta na hora)" if cost == 0 else "Custo: %d moedas" % cost
	var reason := HouseUpgrades.blocker(_economy)
	_cost.add_theme_color_override("font_color", Palette.HUD_INK if reason.is_empty() else Palette.BERRY)
	_button.disabled = not reason.is_empty()
