extends Control
## Craft (2026-12-21), no mesmo caderno de madeira da mochila. Tem dois modos:
## a aba do menu, so' com as receitas feitas a mao, e a bancada de trabalho
## (tecla E nela), com todas. As receitas vem de assets/data/crafting.tres; aqui
## so' se mostra e se chama CraftingConfig.craft().

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const CONFIG := preload("res://assets/data/crafting.tres")

const FRAME_SIZE := Vector2(268, 226)
const ROW_HEIGHT := 34
const LIST_RECT := Rect2(10, 24, 248, 166)
const BUTTON_SIZE := Vector2(48, 18)
const COST_WIDTH := 48
const HAND_HINT := "Na bancada de trabalho há mais receitas."
const TABLE_HINT := "Baús de minério, irrigadores e o totem de plantação só podem ser feitos aqui."

signal tab_requested(tab: StringName)
## Resultado de um craft (a mensagem tambem aparece no rodape).
signal crafted(item_id: StringName)

var _inventory: Inventory
var _bench: Workbench
var _frame: Control
var _title: Label
var _list: VBoxContainer
var _hint: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	if visible and _bench != null and (not is_instance_valid(_bench) or not _bench.is_player_in_range()):
		close()


func bind(inventory: Inventory) -> void:
	_inventory = inventory
	_inventory.changed.connect(refresh)


## Abre o craft; com `bench`, no modo bancada.
func open(bench: Workbench = null) -> void:
	_bench = bench
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	refresh()


func close() -> void:
	visible = false
	_bench = null
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return visible


func is_at_table() -> bool:
	return _bench != null


## Ids das receitas mostradas, na ordem.
func get_recipe_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for recipe in CONFIG.available(is_at_table()):
		out.append(StringName(recipe["item"]))
	return out


## Botao "Criar" de uma receita (null se ela nao esta' na lista).
func get_craft_button(item_id: StringName) -> Button:
	return _list.get_node_or_null("Row_%s/Craft" % item_id) as Button if _list != null else null


## Cria o item e mostra o resultado no rodape.
func craft(item_id: StringName) -> Dictionary:
	var result := CONFIG.craft(_inventory, item_id, is_at_table())
	if _hint != null:
		_hint.text = result["message"]
	if result["performed"]:
		SfxPlayer.play(&"craft")
		crafted.emit(item_id)
	return result


func refresh() -> void:
	if not visible or _list == null:
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for recipe in CONFIG.available(is_at_table()):
		_list.add_child(_make_row(recipe))


func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, 0, BackpackUi.TAB_CRAFT,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	_title = BackpackUi.ink_label("Title", "Bancada de trabalho" if is_at_table() else "Craft",
		UiTheme.FONT_SIZE_SECTION)
	_title.position = Vector2(14, 9)
	_title.size = Vector2(240, 12)
	_frame.add_child(_title)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = LIST_RECT.position
	scroll.size = LIST_RECT.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_frame.add_child(scroll)
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)
	_hint = BackpackUi.ink_label("Hint", TABLE_HINT if is_at_table() else HAND_HINT,
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_hint.position = Vector2(14, FRAME_SIZE.y - 26)
	_hint.size = Vector2(FRAME_SIZE.x - 28, 12)
	_frame.add_child(_hint)


func _make_row(recipe: Dictionary) -> Control:
	var id := StringName(recipe["item"])
	var ready := CraftingConfig.has_materials(_inventory, recipe)
	var row := BackpackUi.make_slot("Row_%s" % id, Vector2(LIST_RECT.size.x - 10, ROW_HEIGHT))
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set("highlighted", ready)
	row.add_child(_icon(id, Vector2(6, 9)))
	var made := CraftingConfig.amount_of(recipe)
	var name_label := BackpackUi.ink_label("Title", ItemData.display_name(id) + (" x%d" % made if made > 1 else ""), UiTheme.FONT_SIZE_BODY)
	name_label.position = Vector2(28, 2)
	name_label.size = Vector2(150, 12)
	row.add_child(name_label)
	var x := 28
	var cost: Dictionary = recipe["cost"]
	for material: StringName in cost:
		var have := CraftingConfig.owned(_inventory, material)
		var enough := have >= int(cost[material])
		row.add_child(_material_icon(material, Vector2(x, 15)))
		var amount := BackpackUi.ink_label("Cost_%s" % material, "%d/%d" % [have, cost[material]],
			UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK if enough else Palette.BERRY)
		amount.position = Vector2(x + 18, 18)
		amount.size = Vector2(COST_WIDTH - 18, 11)
		row.add_child(amount)
		x += COST_WIDTH + 6
	var button := Button.new()
	button.name = "Craft"
	button.text = "Criar"
	UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
	# So' dentro da arvore o botao ja' usa a fonte pequena do tema.
	button.ready.connect(func() -> void: button.size = BUTTON_SIZE)
	button.position = Vector2(row.size.x - BUTTON_SIZE.x - 6, (ROW_HEIGHT - BUTTON_SIZE.y) * 0.5)
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not ready
	# Deferido: criar muda a mochila, e isso refaz esta lista.
	button.pressed.connect(func() -> void: craft.call_deferred(id))
	row.add_child(button)
	return row


## "Qualquer colheita" mostra a que vai ser gasta (cenoura se nao houver nenhuma).
func _material_icon(material: StringName, at: Vector2) -> TextureRect:
	if material != CraftingConfig.ANY_CROP:
		return _icon(material, at)
	var crops := CraftingConfig.cheapest_crops(_inventory)
	var icon := _icon(crops[0] if not crops.is_empty() else ItemData.CARROT, at)
	icon.tooltip_text = "Qualquer colheita (a mais barata primeiro)"
	icon.mouse_filter = Control.MOUSE_FILTER_PASS
	return icon


func _icon(id: StringName, at: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = ItemData.icon(id)
	icon.position = at
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon
