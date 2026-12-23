extends Control
## Painel da caixa de vendas.
##
## Em cima, os produtos vendaveis da mochila (icone, nome, estoque e valor
## unitario), com a quantidade a colocar (1..estoque) ou tudo. Embaixo, o que ja'
## esta' na caixa: um clique devolve a' mochila. O pagamento vem de manha
## (2026-12-23). Tudo e' pedido ao sistema economico (Economy.ship/take_back).

const ItemData = preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ROW_HEIGHT := 24
const SLOT := Vector2(22, 22)
const HINT := "Você recebe de manhã. Clique num item da caixa para tirar."

@onready var _list: VBoxContainer = $Frame/Scroll/ProductsList
@onready var _box: GridContainer = $Frame/BoxScroll/Box
@onready var _total: Label = $Frame/TotalLabel
@onready var _message: Label = $Frame/MessageLabel
@onready var _close_button: Button = $Frame/CloseButton

var _inventory: Inventory
var _economy: Economy
var _rows: Dictionary = {}     # StringName -> {"quantity": int}


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	UiTheme.style_button(_close_button, UiTheme.FONT_SIZE_SMALL)
	_close_button.pressed.connect(close)


## Liga o painel aos sistemas (feito por game_ui.gd).
func bind(inventory: Inventory, economy: Economy) -> void:
	if _inventory != null and _inventory.changed.is_connected(_on_inventory_changed):
		_inventory.changed.disconnect(_on_inventory_changed)
	if _economy != null and _economy.shipped_changed.is_connected(_refresh_box):
		_economy.shipped_changed.disconnect(_refresh_box)
	_inventory = inventory
	_economy = economy
	if _economy != null:
		_economy.shipped_changed.connect(_refresh_box)
	if _inventory != null:
		_inventory.changed.connect(_on_inventory_changed)
	_rebuild()


func open() -> void:
	visible = true
	_show_message(HINT, false)
	_rebuild()
	_refresh_box()


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


## Produtos listados (somente itens vendaveis com estoque > 0).
func get_row_count() -> int:
	return _rows.size()


## Quantidade selecionada (0 se o item nao esta na lista).
func get_quantity(item_id: StringName) -> int:
	var row: Dictionary = _rows.get(item_id, {})
	return int(row.get("quantity", 0))


## Define a quantidade a colocar, limitada entre 1 e o estoque disponivel.
func set_quantity(item_id: StringName, quantity: int) -> int:
	if not _rows.has(item_id) or _inventory == null:
		return 0
	var owned: int = _inventory.get_count(item_id)
	var clamped: int = clampi(quantity, 1, maxi(1, owned))
	_rows[item_id]["quantity"] = clamped
	_update_row_controls(item_id)
	return clamped


## Poe na caixa a quantidade selecionada (botao "Colocar").
func confirm_ship(item_id: StringName) -> Dictionary:
	return ship_quantity(item_id, get_quantity(item_id))


## Poe na caixa todas as unidades do item (botao "Tudo").
func ship_all(item_id: StringName) -> Dictionary:
	var owned: int = _inventory.get_count(item_id) if _inventory != null else 0
	return ship_quantity(item_id, owned)


## Tira da caixa e devolve a' mochila (clique no espaco).
func take_back(item_id: StringName) -> int:
	var added := _economy.take_back(item_id)
	if added > 0:
		_show_message("%s x%d de volta na mochila." % [ItemData.display_name(item_id), added], true)
	else:
		_show_message("Mochila cheia!", false)
	return added


func get_total_text() -> String:
	return _total.text


## Pede ao sistema economico e atualiza a mensagem do painel.
func ship_quantity(item_id: StringName, quantity: int) -> Dictionary:
	if _economy == null:
		return {"performed": false, "message": "Sistema economico indisponível."}
	var result: Dictionary = _economy.ship(item_id, quantity)
	_show_message(String(result.get("message", "")), bool(result.get("performed", false)))
	if _rows.has(item_id) and _inventory != null:
		var owned: int = _inventory.get_count(item_id)
		_rows[item_id]["quantity"] = clampi(int(_rows[item_id].get("quantity", 1)), 1, maxi(1, owned))
		_update_row_controls(item_id)
	return result


func _show_message(text: String, good: bool) -> void:
	_message.text = text
	_message.add_theme_color_override("font_color", Palette.TEXT_GOLD if good else Palette.TEXT_DIM)


## Espacos da caixa e o total de amanha.
func _refresh_box() -> void:
	if _box == null or _economy == null:
		return
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	var shipped := _economy.get_shipped()
	for id: StringName in shipped:
		_box.add_child(_box_slot(id, int(shipped[id])))
	_total.text = "Na caixa: vazia" if shipped.is_empty() else "Na caixa: +%d moedas de manhã" % _economy.shipped_total()


func _box_slot(id: StringName, count: int) -> Control:
	var slot := BackpackUi.make_slot("Box_%s" % id, SLOT)
	slot.custom_minimum_size = SLOT
	slot.mouse_filter = Control.MOUSE_FILTER_PASS
	slot.tooltip_text = "%s: clique para tirar" % ItemData.display_name(id)
	var icon := TextureRect.new()
	icon.texture = ItemData.icon(id)
	icon.position = Vector2(3, 3)
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	if count > 1:
		var label := Label.new()
		label.name = "Count"
		label.text = str(count)
		label.position = Vector2(2, -1)
		label.size = Vector2(SLOT.x - 3, SLOT.y)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTheme.style_slot_count(label)
		slot.add_child(label)
	slot.gui_input.connect(_on_box_click.bind(id))
	return slot


## Deferido: o clique refaz os espacos, inclusive o que foi clicado.
func _on_box_click(event: InputEvent, id: StringName) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		take_back.call_deferred(id)


func _on_inventory_changed() -> void:
	_rebuild()


func _rebuild() -> void:
	if _list == null:
		return
	var previous: Dictionary = {}
	for item_id: StringName in _rows:
		previous[item_id] = int((_rows[item_id] as Dictionary).get("quantity", 1))
	_rows.clear()
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var entries: Array[Dictionary] = _inventory.get_items() if _inventory != null else []
	var added := 0
	for entry in entries:
		var item_id: StringName = entry["id"]
		var price: int = _economy.price_of(item_id) if _economy != null else 0
		if price <= 0:
			continue
		_rows[item_id] = {"quantity": clampi(int(previous.get(item_id, 1)), 1, int(entry["count"]))}
		_list.add_child(_create_row(item_id, int(entry["count"]), price))
		# Depois de entrar na lista, a linha ja pode ter seus controles ajustados.
		_update_row_controls(item_id)
		added += 1
	if added == 0:
		var empty := Label.new()
		empty.name = "EmptyLabel"
		empty.text = "Nenhum produto para vender."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.custom_minimum_size = Vector2(0, ROW_HEIGHT)
		empty.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
		empty.add_theme_color_override("font_color", Palette.TEXT_DIM)
		_list.add_child(empty)


func _create_row(item_id: StringName, owned: int, price: int) -> Control:
	var row := HBoxContainer.new()
	row.name = "Row_" + String(item_id)
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = ItemData.icon(item_id)
	icon.custom_minimum_size = Vector2(16, 16)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)

	var info := VBoxContainer.new()
	info.name = "Info"
	info.custom_minimum_size = Vector2(112, 0)
	info.add_theme_constant_override("separation", 0)
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = ItemData.display_name(item_id)
	name_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	name_label.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	info.add_child(name_label)
	var price_label := Label.new()
	price_label.name = "PriceLabel"
	price_label.text = "%d moedas cada" % price
	price_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	price_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	info.add_child(price_label)
	row.add_child(info)

	var owned_label := Label.new()
	owned_label.name = "OwnedLabel"
	owned_label.text = "x%d" % owned
	owned_label.custom_minimum_size = Vector2(22, 0)
	owned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	owned_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	owned_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	owned_label.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	row.add_child(owned_label)

	var minus_button := _make_button("MinusButton", "-", Vector2(14, 14))
	minus_button.pressed.connect(_on_minus_pressed.bind(item_id))
	row.add_child(minus_button)

	var quantity_label := Label.new()
	quantity_label.name = "QuantityLabel"
	quantity_label.text = str(int(_rows.get(item_id, {}).get("quantity", 1)))
	quantity_label.custom_minimum_size = Vector2(16, 0)
	quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quantity_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quantity_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	quantity_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	row.add_child(quantity_label)

	var plus_button := _make_button("PlusButton", "+", Vector2(14, 14))
	plus_button.pressed.connect(_on_plus_pressed.bind(item_id))
	row.add_child(plus_button)

	var ship_button := _make_button("ShipButton", "Colocar", Vector2(46, 14))
	ship_button.pressed.connect(confirm_ship.bind(item_id))
	row.add_child(ship_button)

	var ship_all_button := _make_button("ShipAllButton", "Tudo", Vector2(34, 14))
	ship_all_button.pressed.connect(ship_all.bind(item_id))
	row.add_child(ship_all_button)

	_update_row_controls(item_id)
	return row


func _update_row_controls(item_id: StringName) -> void:
	if not _rows.has(item_id) or _inventory == null:
		return
	var row_node := _list.get_node_or_null("Row_" + String(item_id))
	if row_node == null:
		return
	var owned: int = _inventory.get_count(item_id)
	var quantity: int = clampi(int(_rows[item_id].get("quantity", 1)), 1, maxi(1, owned))
	_rows[item_id]["quantity"] = quantity
	var owned_label := row_node.get_node_or_null("OwnedLabel") as Label
	if owned_label != null:
		owned_label.text = "x%d" % owned
	var quantity_label := row_node.get_node_or_null("QuantityLabel") as Label
	if quantity_label != null:
		quantity_label.text = str(quantity)
	var minus_button := row_node.get_node_or_null("MinusButton") as Button
	if minus_button != null:
		minus_button.disabled = quantity <= 1
	var plus_button := row_node.get_node_or_null("PlusButton") as Button
	if plus_button != null:
		plus_button.disabled = quantity >= owned


func _make_button(node_name: String, text: String, min_size: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = min_size
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	return button


func _on_minus_pressed(item_id: StringName) -> void:
	set_quantity(item_id, get_quantity(item_id) - 1)


func _on_plus_pressed(item_id: StringName) -> void:
	set_quantity(item_id, get_quantity(item_id) + 1)

