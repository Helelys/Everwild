extends Control
## Painel do bau: troca itens entre a mochila (inventario do jogador) e o bau.
##
## Duas grades de 30 espacos (10 x 3) lado a lado, a mochila a esquerda e o
## bau a direita (2026-12-20); os espacos vazios aparecem, como nos dois
## inventarios. Clique num item move 1 unidade para o outro lado;
## Shift + clique move a pilha inteira. As trocas so usam add_item/remove_item
## dos dois Inventory, entao nada se perde nem se duplica. Fecha com E/Esc
## (game_ui.gd), pelo botao "Fechar" ou quando o jogador se afasta do bau.

const ItemData = preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")

const SLOT_SIZE := Vector2(22, 22)
const SLOT_GAP := 2
## 10 colunas: a 1a fileira da mochila e' a mesma da barra de equipamentos.
const GRID_COLUMNS := 10
const GRID_ROWS := 3
const COLUMN_GAP := 14
const PANEL_MARGIN := 10
const GRID_WIDTH := GRID_COLUMNS * 22 + (GRID_COLUMNS - 1) * SLOT_GAP
const FRAME_SIZE := Vector2(PANEL_MARGIN * 2 + GRID_WIDTH * 2 + COLUMN_GAP, 150)

var _inventory: Inventory
var _chest: Chest
var _frame: NinePatchRect
var _backpack_grid: GridContainer
var _chest_grid: GridContainer
var _backpack_empty: Label
var _chest_empty: Label
var _slot_texture: Texture2D


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot_texture = load(UiTheme.SLOT_TEXTURE_PATH)
	_build()


func _process(_delta: float) -> void:
	if visible and (_chest == null or not is_instance_valid(_chest) or not _chest.is_player_in_range()):
		close()


## Liga o painel ao inventario do jogador (feito por game_ui.gd).
func bind(inventory: Inventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_inventory = inventory
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


func open(chest: Chest) -> void:
	if chest == null:
		return
	_set_chest(chest)
	_chest.set_open(true)
	visible = true
	_refresh()


func close() -> void:
	if _chest != null and is_instance_valid(_chest):
		_chest.set_open(false)
	visible = false


func is_open() -> bool:
	return visible


func get_chest() -> Chest:
	return _chest


## Guarda itens da mochila no bau. Devolve quantos foram movidos.
func store(item_id: StringName, amount: int = 1) -> int:
	return _move(_inventory, _chest.storage if _chest != null else null, item_id, amount)


## Pega itens do bau para a mochila. Devolve quantos foram movidos.
func take(item_id: StringName, amount: int = 1) -> int:
	return _move(_chest.storage if _chest != null else null, _inventory, item_id, amount)


func _move(from: Inventory, to: Inventory, item_id: StringName, amount: int) -> int:
	if from == null or to == null:
		return 0
	# So' move o que cabe no destino (espacos com pilhas de ate' 99).
	amount = mini(mini(amount, from.get_count(item_id)), to.space_for(item_id))
	if amount <= 0 or not from.remove_item(item_id, amount):
		return 0
	to.add_item(item_id, amount)
	return amount


func _set_chest(chest: Chest) -> void:
	if _chest != null and is_instance_valid(_chest) and _chest.storage.changed.is_connected(_refresh):
		_chest.storage.changed.disconnect(_refresh)
	_chest = chest
	if not _chest.storage.changed.is_connected(_refresh):
		_chest.storage.changed.connect(_refresh)


# ---------------------------------------------------------------- montagem

func _build() -> void:
	_frame = NinePatchRect.new()
	_frame.name = "Frame"
	_frame.texture = load(UiTheme.PANEL_TEXTURE_PATH)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_frame.set_patch_margin(side, UiTheme.PANEL_MARGIN)
	# O miolo do panel.png tem textura: repetir (e nao esticar) evita manchas.
	_frame.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	_frame.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.size = FRAME_SIZE
	_frame.position = -FRAME_SIZE * 0.5
	_frame.custom_minimum_size = FRAME_SIZE
	add_child(_frame)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, PANEL_MARGIN)
	_frame.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	margin.add_child(layout)
	var title := Label.new()
	title.name = "Title"
	title.text = "Baú"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.label_settings = UiTheme.label_settings(UiTheme.ROLE_TITLE)
	layout.add_child(title)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", COLUMN_GAP)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(columns)
	var backpack := _column("Mochila")
	columns.add_child(backpack[0])
	_backpack_grid = backpack[1]
	_backpack_empty = backpack[2]
	var chest := _column("Baú")
	columns.add_child(chest[0])
	_chest_grid = chest[1]
	_chest_empty = chest[2]
	var hint := Label.new()
	hint.name = "Hint"
	hint.text = "Clique: mover 1   Shift+clique: tudo   E/Esc: fechar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.label_settings = UiTheme.label_settings(UiTheme.ROLE_SMALL)
	layout.add_child(hint)


## [coluna, grade, aviso de vazio]
func _column(caption: String) -> Array:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(GRID_WIDTH, 0)
	box.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.label_settings = UiTheme.label_settings(UiTheme.ROLE_SECTION)
	box.add_child(label)
	var grid := GridContainer.new()
	grid.columns = GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", SLOT_GAP)
	grid.add_theme_constant_override("v_separation", SLOT_GAP)
	box.add_child(grid)
	var empty := Label.new()
	empty.text = "Vazio"
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var dim := UiTheme.label_settings(UiTheme.ROLE_BODY).duplicate() as LabelSettings
	dim.font_color = Palette.TEXT_DIM
	empty.label_settings = dim
	box.add_child(empty)
	return [box, grid, empty]


func _refresh() -> void:
	if _backpack_grid == null:
		return
	_fill(_backpack_grid, _backpack_empty, _inventory, true)
	_fill(_chest_grid, _chest_empty, _chest.storage if _chest != null and is_instance_valid(_chest) else null, false)


func _fill(grid: GridContainer, empty: Label, source: Inventory, from_backpack: bool) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	empty.visible = source == null
	var slots := GRID_COLUMNS * GRID_ROWS
	if source != null:
		slots = maxi(slots, source.capacity)
	for i in slots:
		var entry = source.get_slot(i) if source != null and i < source.capacity else null
		if entry == null:
			grid.add_child(_empty_slot(i))
		else:
			grid.add_child(_slot(entry["id"], entry["count"], from_backpack))


func _slot_style() -> StyleBoxTexture:
	var normal := StyleBoxTexture.new()
	normal.texture = _slot_texture
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		normal.set_texture_margin(side, UiTheme.SLOT_MARGIN)
	return normal


## Espaco vazio: so' a moldura, sem clique.
func _empty_slot(index: int) -> Panel:
	var slot := Panel.new()
	slot.name = "Empty_%d" % index
	slot.custom_minimum_size = SLOT_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_theme_stylebox_override("panel", _slot_style())
	return slot


func _slot(item_id: StringName, count: int, from_backpack: bool) -> Button:
	var button := Button.new()
	button.name = "Slot_" + String(item_id)
	button.custom_minimum_size = SLOT_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = ItemData.display_name(item_id)
	var normal := _slot_style()
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Palette.GOLD_LIGHT
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	var icon := TextureRect.new()
	icon.texture = ItemData.icon(item_id)
	icon.position = Vector2(3, 3)
	icon.size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	var count_label := Label.new()
	count_label.name = "Count"
	count_label.text = str(count)
	# Como na mochila: o numero so' aparece em pilhas de 2 ou mais.
	count_label.visible = count >= 2
	count_label.position = Vector2(2, 7)
	count_label.size = Vector2(19, 13)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_slot_count(count_label)
	button.add_child(count_label)
	button.pressed.connect(func() -> void:
		var amount := count if Input.is_key_pressed(KEY_SHIFT) else 1
		if from_backpack:
			store(item_id, amount)
		else:
			take(item_id, amount))
	return button
