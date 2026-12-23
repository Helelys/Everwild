extends Control
## Painel do ferreiro (2026-12-21): uma linha por ferramenta com o nivel, o que
## o proximo nivel faz, o custo (moedas e materiais, "tem/precisa") e o botao
## Melhorar. Abre depois da conversa com o Mestre Bras (main.gd) e fecha com
## E/Esc ou no X. As regras ficam em ToolUpgrades.

## O painel fechou (main.gd encerra a conversa com o ferreiro).
signal closed

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_WIDTH := 330.0
## As cinco ferramentas e a vara cabem entre a HUD de cima e a barra de equipamentos.
const ROW_HEIGHT := 39.0
const TOP := 28.0
const ICON_SIZE := Vector2(16, 16)
const COST_WIDTH := 50.0
const BUTTON_SIZE := Vector2(64, 18)

var _inventory: Inventory
var _economy: Economy
var _upgrades: ToolUpgrades
var _frame: Control
var _coins: Label
var _rows: Control
var _message: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory, economy: Economy, upgrades: ToolUpgrades) -> void:
	_inventory = inventory
	_economy = economy
	_upgrades = upgrades
	if _inventory != null and not _inventory.changed.is_connected(_refresh):
		_inventory.changed.connect(_refresh)
	if _economy != null and not _economy.coins_changed.is_connected(_on_coins_changed):
		_economy.coins_changed.connect(_on_coins_changed)


func open(title: String) -> void:
	if _upgrades == null:
		return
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


## Melhora a ferramenta (botao da linha; usado tambem pelos testes).
func upgrade(item_id: StringName) -> Dictionary:
	var result := _upgrades.upgrade(item_id, _inventory, _economy)
	_refresh()
	if _message != null:
		_message.text = String(result["message"])
	return result


# ------------------------------------------------------------------ montagem

func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var tools := _upgrades.tools()
	var height := TOP + ROW_HEIGHT * tools.size() + 36.0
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
	_add_label(_frame, "Title", title, Rect2(12, 8, 210, 12), UiTheme.FONT_SIZE_TITLE)
	_coins = _add_label(_frame, "CoinsLabel", "", Rect2(FRAME_WIDTH - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows = Control.new()
	_rows.name = "Rows"
	_rows.position = Vector2(12, TOP)
	_rows.size = Vector2(FRAME_WIDTH - 24, ROW_HEIGHT * tools.size())
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_rows)
	for i in tools.size():
		var row := _build_row(i, tools[i])
		_rows.add_child(row)
		# So' dentro da arvore o botao conhece a fonte certa e aceita ficar pequeno.
		var button := row.get_node("UpgradeButton") as Button
		button.position = Vector2(row.size.x - BUTTON_SIZE.x, 10)
		button.size = BUTTON_SIZE
	_message = _add_label(_frame, "MessageLabel", "", Rect2(12, height - 30, FRAME_WIDTH - 24, 10),
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label(_frame, "FooterHint", "E / Esc: fechar", Rect2(12, height - 18, FRAME_WIDTH - 24, 10),
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _build_row(index: int, item_id: StringName) -> Control:
	var row := Control.new()
	row.name = "Row_%s" % item_id
	row.position = Vector2(0, index * ROW_HEIGHT)
	row.size = Vector2(_rows.size.x, ROW_HEIGHT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slot := BackpackUi.make_slot("Slot", Vector2(24, 24))
	slot.position = Vector2(0, 6)
	slot.add_child(_icon(ItemData.icon(item_id), Vector2(4, 4)))
	row.add_child(slot)
	_add_label(row, "NameLabel", ItemData.display_name(item_id), Rect2(32, 2, 80, 11), UiTheme.FONT_SIZE_BODY)
	_add_label(row, "LevelLabel", "", Rect2(112, 2, 90, 11), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	_add_label(row, "EffectLabel", "", Rect2(32, 14, 200, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var costs := Control.new()
	costs.name = "Costs"
	costs.position = Vector2(32, 26)
	costs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(costs)
	var button := Button.new()
	button.name = "UpgradeButton"
	button.text = "Melhorar"
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box := (button.get_theme_stylebox(state) as StyleBox).duplicate() as StyleBox
		box.set_content_margin_all(1.0)
		button.add_theme_stylebox_override(state, box)
	button.clip_text = true
	button.pressed.connect(func() -> void: upgrade(item_id))
	row.add_child(button)
	return row


func _add_label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int,
		color: Color = Palette.HUD_INK) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	parent.add_child(label)
	return label


func _icon(texture: Texture2D, at: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = texture
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = at
	icon.size = ICON_SIZE
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _on_coins_changed(_coins_value: int) -> void:
	_refresh()


func _refresh() -> void:
	if _frame == null or not visible:
		return
	_coins.text = "%d moedas" % _economy.get_coins()
	for item_id in _upgrades.tools():
		var row := _rows.get_node("Row_%s" % item_id) as Control
		(row.get_node("LevelLabel") as Label).text = "Nível %d de %d" % [_upgrades.level(item_id) + 1,
			_upgrades.max_level(item_id) + 1]
		var step := _upgrades.next_step(item_id)
		(row.get_node("EffectLabel") as Label).text = "Nível máximo!" if step.is_empty() else String(step["effect"])
		(row.get_node("UpgradeButton") as Button).disabled = \
			not _upgrades.blocker(item_id, _inventory, _economy).is_empty()
		_fill_costs(row.get_node("Costs") as Control, step)
	# Mostra o que falta para a primeira melhoria que ainda nao da' para fazer.
	_message.text = _hint()


func _hint() -> String:
	for item_id in _upgrades.tools():
		if _upgrades.is_maxed(item_id):
			continue
		var reason := _upgrades.blocker(item_id, _inventory, _economy)
		return "%s: %s" % [ItemData.display_name(item_id), reason] if not reason.is_empty() \
			else "Escolha a ferramenta que quer melhorar."
	return "Suas ferramentas estão no nível máximo!"


func _fill_costs(costs: Control, step: Dictionary) -> void:
	for child in costs.get_children():
		costs.remove_child(child)
		child.queue_free()
	if step.is_empty():
		return
	var enough := _economy.get_coins() >= int(step["coins"])
	_add_label(costs, "Coins", "%d moedas" % int(step["coins"]), Rect2(0, 4, 56, 10), UiTheme.FONT_SIZE_SMALL,
		Palette.WOOD_SHADE if enough else Palette.BERRY)
	var x := 58.0
	for material: StringName in step["materials"]:
		var needed := int(step["materials"][material])
		var owned := _inventory.get_count(material)
		var icon := _icon(ItemData.icon(material), Vector2(x, 0))
		icon.name = "Icon_%s" % material
		icon.tooltip_text = ItemData.display_name(material)
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		costs.add_child(icon)
		_add_label(costs, "Count_%s" % material, "%d/%d" % [owned, needed], Rect2(x + 18, 4, COST_WIDTH - 18, 10),
			UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE if owned >= needed else Palette.BERRY)
		x += COST_WIDTH
