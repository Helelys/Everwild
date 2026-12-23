extends Control
## Venda do fazendeiro da floresta (2026-12-22): um Lumon de criacao por linha,
## com quantos ja' moram no predio. Precisa do predio pronto (Dalva). Abre
## depois da conversa (main.gd) e fecha com E/Esc ou no X. Regras em Ranch.

signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_WIDTH := 300.0
const ROW := Vector2(276, 40)
const PICTURE := Vector2(46, 38)

var _economy: Economy
var _frame: Control
var _coins: Label
var _message: Label
var _rows: Dictionary = {}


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


func get_row(house: StringName) -> OfferRow:
	return _rows.get(house)


## Compra um Lumon para o predio (botao Comprar; usado tambem pelos testes).
func buy(house: StringName) -> Dictionary:
	var result := Ranch.buy_lumon(house, _economy)
	_refresh()
	if _message != null:
		_message.text = String(result["message"])
	return result


func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var height := 28.0 + ROW.y * Ranch.HOUSES.size() + 36.0
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -height / 2.0
	_frame.offset_bottom = height / 2.0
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
	_add_label("Title", title, Rect2(12, 8, 180, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_coins = _add_label("CoinsLabel", "", Rect2(FRAME_WIDTH - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.clear()
	for house: StringName in Ranch.HOUSES:
		var picture := Ranch.config(house).lumon_frames.get_frame_texture(&"walk_side", 0)
		var row := OfferRow.create("Row_%s" % house, picture, PICTURE, ROW, "Comprar", func() -> void: buy(house))
		row.position = Vector2(12, 26 + ROW.y * _rows.size())
		_frame.add_child(row)
		_rows[house] = row
	_message = _add_label("MessageLabel", "", Rect2(12, height - 31, 276, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(12, height - 18, 276, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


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
	for house: StringName in _rows:
		var data := Ranch.config(house)
		var reason := Ranch.lumon_blocker(house, _economy)
		var detail := reason if not Ranch.is_built(house) \
			else "%s: %d de %d" % [data.house_name, Ranch.lumons(house), data.capacity]
		(_rows[house] as OfferRow).show_offer("%s  %d moedas" % [data.lumon_name, data.lumon_price], detail, reason)
