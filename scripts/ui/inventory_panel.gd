extends Control
## Painel de inventario: lista os itens armazenados com icone e quantidade.
##
## Apenas le o inventario e se atualiza pelo sinal "changed"; nao conhece
## agricultura nem economia. Aberto/fechado pela tecla I (acao
## "toggle_inventory" tratada em game_ui.gd).

const ItemData = preload("res://scripts/inventory/item_data.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const SLOT_SIZE := Vector2(22, 22)
const ICON_OFFSET := Vector2(3, 3)

@onready var _grid: GridContainer = $Frame/ItemsGrid
@onready var _empty_label: Label = $Frame/EmptyLabel

var _inventory: Inventory
var _slot_texture: Texture2D


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	_slot_texture = load(UiTheme.SLOT_TEXTURE_PATH)


## Liga o painel ao inventario (feito por game_ui.gd).
func bind(inventory: Inventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_inventory = inventory
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func open() -> void:
	visible = true
	_refresh()


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


## Quantidade de espacos exibidos (usado pela validacao).
func get_slot_count() -> int:
	return _grid.get_child_count()


## Quantidade exibida no espaco do item (0 se o item nao esta na grade).
func get_displayed_count(item_id: StringName) -> int:
	var slot := _grid.get_node_or_null("Slot_" + String(item_id))
	if slot == null:
		return 0
	var label := slot.get_node_or_null("Count") as Label
	if label == null:
		return 0
	return int(label.text)


func _refresh() -> void:
	if _grid == null:
		return
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	var items: Array[Dictionary] = _inventory.get_items() if _inventory != null else []
	_empty_label.visible = items.is_empty()
	_grid.visible = not items.is_empty()
	for entry in items:
		_grid.add_child(_create_slot(entry["id"], entry["count"]))


func _create_slot(item_id: StringName, count: int) -> Control:
	var slot := NinePatchRect.new()
	slot.name = "Slot_" + String(item_id)
	slot.texture = _slot_texture
	slot.patch_margin_left = UiTheme.SLOT_MARGIN
	slot.patch_margin_top = UiTheme.SLOT_MARGIN
	slot.patch_margin_right = UiTheme.SLOT_MARGIN
	slot.patch_margin_bottom = UiTheme.SLOT_MARGIN
	slot.custom_minimum_size = SLOT_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = ItemData.icon(item_id)
	icon.position = ICON_OFFSET
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	var count_label := Label.new()
	count_label.name = "Count"
	count_label.text = str(count)
	count_label.position = Vector2(2, 7)
	count_label.size = Vector2(19, 13)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_slot_count(count_label)
	slot.add_child(count_label)
	return slot