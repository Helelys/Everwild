extends Control
## Fogao (2026-12-23): `E` no fogao da sala (pratos simples) ou no da cozinha
## do Casarao (todos). A esquerda, os ingredientes da mochila e a panela; a
## direita, o caderno com as receitas ja' descobertas ("???" nas outras).
## Clicar num ingrediente o poe na panela; clicar numa receita a monta. As
## regras ficam em Cooking.cook().

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_SIZE := Vector2(396, 236)
const SLOT := Vector2(22, 22)
const GAP := 2
const COLUMNS := 6
const ROWS := 3
const LEFT := 14.0
const PAN_Y := 124.0
const BOOK_X := 172.0
const BOOK_RECT := Rect2(172, 26, 212, 184)
const RECIPE_HEIGHT := 34
const BUTTON := Vector2(68, 18)
const HINT := "Clique nos ingredientes para misturar."

## Um prato saiu da panela.
signal cooked(dish: StringName)

var _inventory: Inventory
var _kitchen := false
var _mix: Array[StringName] = []
var _frame: Control
var _grid: Control
var _pan: Control
var _result: Label
var _message: Label
var _book_title: Label
var _book: VBoxContainer
var _cook_button: Button
var _empty_button: Button


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory) -> void:
	_inventory = inventory


func open(kitchen: bool) -> void:
	_kitchen = kitchen
	_mix.clear()
	_build()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh()


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return visible


func is_kitchen() -> bool:
	return _kitchen


## O que esta' na panela (copia).
func get_mix() -> Array[StringName]:
	return _mix.duplicate()


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Linha de uma receita no caderno (null fora da tela).
func get_recipe_row(id: StringName) -> Control:
	return _book.get_node_or_null("Recipe_%s" % id) as Control if _book != null else null


## Ingredientes que o jogador tem, na ordem do catalogo (as qualidades juntas).
func get_ingredients() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry in _inventory.get_items():
		var id := CropQuality.base_of(entry["id"])
		if CookingConfig.shared().is_ingredient(id) and not id in out:
			out.append(id)
	return out


## Poe 1 ingrediente na panela (sem tirar da mochila ainda).
func add_to_pan(id: StringName) -> bool:
	if _mix.size() >= CookingConfig.shared().pan_size or CropQuality.count(_inventory, id) <= _mix.count(id):
		return false
	_mix.append(id)
	_message.text = ""
	_refresh()
	return true


func remove_from_pan(index: int) -> void:
	if index < _mix.size():
		_mix.remove_at(index)
		_refresh()


func empty_pan() -> void:
	_mix.clear()
	_refresh()


## Monta na panela uma receita conhecida. False se faltar algo.
func fill_recipe(id: StringName) -> bool:
	var recipe: Array = CookingConfig.shared().dish(id).get("mix", [])
	if not GameState.knows_recipe(id) or not Cooking.has_ingredients(_inventory, recipe):
		_message.text = "Faltam ingredientes."
		return false
	_mix.assign(recipe)
	_message.text = ""
	_refresh()
	return true


## Cozinha o que esta' na panela. Ela continua montada se ainda houver
## ingredientes para repetir o prato.
func cook() -> Dictionary:
	var result := Cooking.cook(_inventory, _mix, _kitchen)
	if bool(result["performed"]):
		if result["dish"] == CookingConfig.shared().failed_dish or not Cooking.has_ingredients(_inventory, _mix):
			_mix.clear()
		SfxPlayer.play(&"cook")
		cooked.emit(result["dish"])
	_refresh()
	_message.text = String(result["message"])
	return result


# ------------------------------------------------------------------ montagem

func _build() -> void:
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
	_add_label("Title", "Cozinha do Casarão" if _kitchen else "Fogão", Rect2(LEFT, 8, 150, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_add_label("BagLabel", "Ingredientes", Rect2(LEFT, 26, 140, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_grid = _holder("Ingredients", Vector2(LEFT, 38))
	_add_label("PanLabel", "Panela", Rect2(LEFT, PAN_Y - 12, 140, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_pan = _holder("Pan", Vector2(LEFT, PAN_Y))
	_result = _add_label("ResultLabel", "", Rect2(LEFT, PAN_Y + 27, 148, 10), UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
	_cook_button = _button("CookButton", "Cozinhar", Vector2(LEFT, PAN_Y + 42), func() -> void: cook.call_deferred())
	_empty_button = _button("EmptyButton", "Esvaziar", Vector2(LEFT + BUTTON.x + 6, PAN_Y + 42), empty_pan)
	_message = _add_label("MessageLabel", HINT, Rect2(LEFT, PAN_Y + 66, 150, 22), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_book_title = _add_label("BookTitle", "", Rect2(BOOK_X, 9, 200, 12), UiTheme.FONT_SIZE_SECTION, Palette.HUD_INK)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = BOOK_RECT.position
	scroll.size = BOOK_RECT.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_frame.add_child(scroll)
	_book = VBoxContainer.new()
	_book.name = "Book"
	_book.add_theme_constant_override("separation", 2)
	scroll.add_child(_book)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(BOOK_X, FRAME_SIZE.y - 18, 212, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _refresh() -> void:
	if _frame == null:
		return
	_clear(_grid)
	var items := get_ingredients()
	for i in COLUMNS * ROWS:
		var id: StringName = items[i] if i < items.size() else &""
		var slot := _slot("Bag_%d" % i, id, CropQuality.count(_inventory, id) - _mix.count(id) if id != &"" else 0,
			func() -> void: add_to_pan(id))
		slot.position = Vector2(i % COLUMNS, i / COLUMNS) * (SLOT + Vector2(GAP, GAP))
		_grid.add_child(slot)
	_clear(_pan)
	for i in CookingConfig.shared().pan_size:
		var slot := _slot("Pan_%d" % i, _mix[i] if i < _mix.size() else &"", 1, remove_from_pan.bind(i))
		slot.position = Vector2(i * (SLOT.x + GAP), 0)
		_pan.add_child(slot)
	var dish := CookingConfig.shared().match_mix(_mix)
	var known := dish != &"" and GameState.knows_recipe(dish)
	var out := _slot("Result", dish if known else &"", 1, Callable())
	out.position = Vector2(4 * (SLOT.x + GAP), 0)
	_pan.add_child(out)
	_result.text = ItemData.display_name(dish) if known else ("O que será que sai?" if _mix.size() > 1 else "")
	_cook_button.disabled = _mix.size() < 2
	_empty_button.disabled = _mix.is_empty()
	_book_title.text = "Receitas  %d/%d" % [GameState.recipe_count(), CookingConfig.shared().recipe_ids().size()]
	_clear(_book)
	for id: StringName in CookingConfig.shared().recipe_ids():
		_book.add_child(_recipe_row(id))


func _recipe_row(id: StringName) -> Control:
	var data := CookingConfig.shared().dish(id)
	var known := GameState.knows_recipe(id)
	var mix: Array = data["mix"]
	var row := BackpackUi.make_slot("Recipe_%s" % id, Vector2(BOOK_RECT.size.x - 10, RECIPE_HEIGHT))
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var blocked := bool(data["kitchen"]) and not _kitchen
	row.set("highlighted", known and not blocked and Cooking.has_ingredients(_inventory, mix))
	var title := BackpackUi.ink_label("Title", String(data["name"]) if known else "???", UiTheme.FONT_SIZE_BODY,
		Palette.HUD_INK if known else Palette.WOOD_MID)
	title.position = Vector2(28, 3)
	title.size = Vector2(130, 12)
	row.add_child(title)
	var text := "%d ingredientes" % mix.size() if not known else Cooking.effect_text(id)
	if blocked:
		text = "Só na cozinha do Casarão"
	var detail := BackpackUi.ink_label("Detail", text, UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	detail.position = Vector2(28, 18)
	detail.size = Vector2(130, 11)
	row.add_child(detail)
	if known:
		row.add_child(_icon(id, Vector2(6, 9)))
		for i in mix.size():
			row.add_child(_icon(mix[i], Vector2(row.size.x - 20 - 17 * (mix.size() - 1 - i), 9)))
		row.tooltip_text = "Clique para montar na panela"
		row.gui_input.connect(_on_click.bind(func() -> void: fill_recipe(id)))
	return row


func _slot(slot_name: String, id: StringName, count: int, action: Callable) -> Control:
	var slot := BackpackUi.make_slot(slot_name, SLOT)
	if id == &"":
		return slot
	var icon := _icon(id, Vector2(3, 3))
	if count <= 0:
		icon.modulate.a = 0.35
	slot.add_child(icon)
	slot.tooltip_text = ItemData.display_name(id)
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
	if action.is_valid():
		slot.gui_input.connect(_on_click.bind(action))
	return slot


## Deferido: o clique refaz os espacos, inclusive o que foi clicado.
func _on_click(event: InputEvent, action: Callable) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		action.call_deferred()


func _icon(id: StringName, at: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = ItemData.icon(id)
	icon.position = at
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _holder(holder_name: String, at: Vector2) -> Control:
	var holder := Control.new()
	holder.name = holder_name
	holder.position = at
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(holder)
	return holder


func _button(button_name: String, text: String, at: Vector2, action: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	# So' dentro da arvore o botao ja' usa a fonte pequena do tema.
	button.ready.connect(func() -> void: button.size = BUTTON)
	button.position = at
	button.pressed.connect(action)
	_frame.add_child(button)
	button.size = BUTTON
	return button


func _add_label(label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	_frame.add_child(label)
	return label


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
