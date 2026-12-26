class_name Hotbar
extends Control
## Barra de equipamentos da HUD (2026-12-20), como a do Stardew Valley: mostra
## os 10 primeiros espacos da mochila numa moldura de madeira embaixo da tela.
## O espaco escolhido (teclas 1 a 0 ou roda do mouse, tratadas em main.gd) fica
## com a borda dourada e um numero; e' o item que a tecla F usa. O regador
## mostra uma barrinha azul com a agua que resta.
##
## A barra so' le a mochila (sinal "changed"): para trocar o que aparece nela,
## o jogador arrasta os itens na mochila (inventory_panel.gd).

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const SLOTS := 10
const SLOT_SIZE := Vector2(20, 20)
const SLOT_GAP := 2
const PADDING := 3
const WATER_BAR_HEIGHT := 2

signal selection_changed(index: int)

var _inventory: Inventory
var _selected: int = 0
var _water_ratio: float = 1.0
var _slots: Array[Control] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(SLOTS * SLOT_SIZE.x + (SLOTS - 1) * SLOT_GAP + PADDING * 2, SLOT_SIZE.y + PADDING * 2)
	for i in SLOTS:
		var slot := BackpackUi.make_slot("Slot_%d" % (i + 1), SLOT_SIZE)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.position = Vector2(PADDING + i * (SLOT_SIZE.x + SLOT_GAP), PADDING)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.position = (SLOT_SIZE - Vector2(16, 16)) / 2.0
		icon.size = Vector2(16, 16)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		var count := Label.new()
		count.name = "Count"
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		count.size = SLOT_SIZE - Vector2(1, 0)
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTheme.style_slot_count(count)
		slot.add_child(count)
		var water := ColorRect.new()
		water.name = "Water"
		water.color = Palette.ELEM_WATER
		water.mouse_filter = Control.MOUSE_FILTER_IGNORE
		water.visible = false
		slot.add_child(water)
		add_child(slot)
		_slots.append(slot)
	_refresh()


func _draw() -> void:
	# Moldura de madeira atras dos espacos.
	draw_rect(Rect2(Vector2.ZERO, size), Palette.INK_DARK)
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Palette.WOOD_MID)
	draw_rect(Rect2(1, 1, size.x - 2, 1), Palette.WOOD_LIGHT)
	draw_rect(Rect2(1, size.y - 2, size.x - 2, 1), Palette.WOOD_SHADE)


func bind(inventory: Inventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_inventory = inventory
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


## Escolhe o espaco (0 a 9); valores fora da faixa dao a volta.
func select(index: int) -> void:
	var wrapped := posmod(index, SLOTS)
	if wrapped == _selected:
		return
	_selected = wrapped
	_refresh()
	SfxPlayer.play(&"ui_select")
	selection_changed.emit(_selected)


func get_selected_index() -> int:
	return _selected


## Item do espaco escolhido (&"" se vazio).
func get_selected_item() -> StringName:
	var slot = _inventory.get_slot(_selected) if _inventory != null else null
	return slot["id"] if slot != null else &""


## Agua do regador, de 0 a 1 (desenhada sob o icone do regador).
func set_water_ratio(ratio: float) -> void:
	_water_ratio = clampf(ratio, 0.0, 1.0)
	_refresh()


func get_slot_item(index: int) -> StringName:
	var slot = _inventory.get_slot(index) if _inventory != null else null
	return slot["id"] if slot != null else &""


func _refresh() -> void:
	if _slots.is_empty():
		return
	for i in SLOTS:
		var node := _slots[i]
		var slot = _inventory.get_slot(i) if _inventory != null else null
		node.set("highlighted", i == _selected)
		(node.get_node("Icon") as TextureRect).texture = ItemData.icon(slot["id"]) if slot != null else null
		(node.get_node("Count") as Label).text = str(slot["count"]) if slot != null and int(slot["count"]) > 1 else ""
		var water := node.get_node("Water") as ColorRect
		water.visible = slot != null and slot["id"] == ItemData.WATERING_CAN
		water.position = Vector2(3, SLOT_SIZE.y - 3 - WATER_BAR_HEIGHT)
		water.size = Vector2(maxf(0.0, (SLOT_SIZE.x - 6) * _water_ratio), WATER_BAR_HEIGHT)
