extends Control
## Receitas do dia na taverna (2026-12-23): uma por linha, com o que o prato faz,
## onde se cozinha e o preco. Os ingredientes so' aparecem depois da compra.
## Abre depois da conversa (main.gd) e fecha com E/Esc ou no X. Regras em
## RecipeShop.

signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const FRAME_WIDTH := 340.0
const ROW := Vector2(316, 34)
const PICTURE := Vector2(30, 30)
const HINT := "Amanhã o Nilo separa outras receitas."

var _economy: Economy
var _day: int = 1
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


func open(title: String, day: int) -> void:
	_day = day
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


func get_row(id: StringName) -> OfferRow:
	return _rows.get(id)


func get_offer_ids() -> Array:
	return _rows.keys()


## Compra uma receita (botao Comprar; usado tambem pelos testes).
func buy(id: StringName) -> Dictionary:
	var result := RecipeShop.buy(id, _day, _economy)
	_refresh()
	_message.text = String(result["message"])
	return result


func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var offers := RecipeShop.offers(_day)
	var height := 28.0 + ROW.y * offers.size() + 36.0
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
	_add_label("Title", title, Rect2(12, 8, 200, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_coins = _add_label("CoinsLabel", "", Rect2(FRAME_WIDTH - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.clear()
	for id in offers:
		var row := OfferRow.create("Row_%s" % id, ItemData.icon(id), PICTURE, ROW, "Comprar", func() -> void: buy(id))
		row.position = Vector2(12, 26 + ROW.y * _rows.size())
		_frame.add_child(row)
		_rows[id] = row
	_message = _add_label("MessageLabel", HINT, Rect2(12, height - 31, 316, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(12, height - 18, 316, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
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
	var config := CookingConfig.shared()
	for id: StringName in _rows:
		var row := _rows[id] as OfferRow
		var known := GameState.knows_recipe(id)
		var where := "Casarão" if bool(config.dish(id)["kitchen"]) else "Qualquer fogão"
		var title := String(config.dish(id)["name"])
		row.show_offer(title if known else "%s  %d moedas" % [title, RecipeShop.price(id)],
			RecipeShop.mix_text(id) if known else "%s. %s" % [where, Cooking.effect_text(id)],
			RecipeShop.blocker(id, _day, _economy))
		row.button.text = "Já sabe" if known else "Comprar"
