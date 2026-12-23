extends Control
## Vendas de ontem (2026-12-23): de manha, uma linha por produto da caixa de
## vendas e o total pago. So' mostra; o pagamento ja' foi feito (Economy.settle).
## Fecha com E/Esc, no botao ou no X.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const FRAME_WIDTH := 260.0
const ROW_HEIGHT := 20.0
## Linhas visiveis; com mais produtos a lista rola.
const MAX_ROWS := 9
const BUTTON := Vector2(56, 16)

var _frame: Control


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `report`: o que Economy.settle() devolveu.
func open(report: Dictionary) -> void:
	_build(report)
	visible = true


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


func get_total_text() -> String:
	return (_frame.get_node("TotalLabel") as Label).text if _frame != null else ""


func get_row(item_id: StringName) -> Control:
	return _frame.get_node_or_null("Scroll/Rows/Row_%s" % item_id) as Control if _frame != null else null


func _build(report: Dictionary) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var lines: Array = report["lines"]
	var list_height := ROW_HEIGHT * mini(lines.size(), MAX_ROWS)
	var height := 26.0 + list_height + 32.0
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -floorf(height / 2.0)
	_frame.offset_bottom = _frame.offset_top + height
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
	_label(_frame, "Title", "Vendas de ontem", Rect2(12, 8, 200, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = Vector2(12, 25)
	scroll.size = Vector2(FRAME_WIDTH - 24, list_height)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_frame.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	rows.add_theme_constant_override("separation", 0)
	scroll.add_child(rows)
	var width := FRAME_WIDTH - 24.0 - (8.0 if lines.size() > MAX_ROWS else 0.0)
	for line: Dictionary in lines:
		rows.add_child(_row(line, width))
	_label(_frame, "TotalLabel", "Total: +%d moedas" % int(report["total"]), Rect2(12, height - 25, 170, 12),
		UiTheme.FONT_SIZE_SECTION, Palette.GOLD_SHADE)
	var button := Button.new()
	button.name = "OkButton"
	button.text = "Ótimo!"
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	# So' dentro da arvore o botao ja' usa a fonte pequena do tema.
	button.ready.connect(func() -> void: button.size = BUTTON)
	button.position = Vector2(FRAME_WIDTH - BUTTON.x - 12, height - 26)
	button.pressed.connect(close)
	_frame.add_child(button)
	button.size = BUTTON


func _row(line: Dictionary, width: float) -> Control:
	var row := Control.new()
	row.name = "Row_%s" % line["id"]
	row.custom_minimum_size = Vector2(width, ROW_HEIGHT)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var icon := TextureRect.new()
	icon.texture = ItemData.icon(line["id"])
	icon.position = Vector2(0, 2)
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	_label(row, "NameLabel", "%s x%d" % [ItemData.display_name(line["id"]), line["count"]],
		Rect2(22, 4, width - 72, 12), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	var coins := _label(row, "CoinsLabel", "+%d" % line["coins"], Rect2(width - 50, 4, 50, 12),
		UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return row


func _label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	parent.add_child(label)
	return label
