extends Control
## Mochila (tecla I): 30 espacos em 3 fileiras de 10, com pilhas de ate' 99,
## no estilo de caderno de madeira (scripts/ui/backpack_ui.gd). Embaixo fica o
## resumo do fazendeiro: retrato, dia, moedas e monstros capturados, e o nome
## do item sob o mouse.
##
## Apenas le o inventario e se atualiza pelo sinal "changed"; nao conhece
## agricultura nem economia (o resumo chega por set_summary, de game_ui.gd).
## A aba "Monstros" pede a game_ui.gd para trocar de painel (tab_requested).

const ItemData = preload("res://scripts/inventory/item_data.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Palette := preload("res://scripts/art/palette.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME_SIZE := Vector2(268, 200)
const DIVIDER_Y := 92
const COLUMNS := 10
const SLOT_SIZE := Vector2(22, 22)
const SLOT_GAP := 2
const ICON_OFFSET := Vector2(3, 3)
const GRID_TOP := 14
const COIN_ICON := "res://art/ui/fine/coin.png"
## Margem do numero da pilha dentro do espaco (mesma regra dos espacos V1).
const COUNT_MARGIN := UiTheme.SLOT_MARGIN - 3

## A aba pedida pelo jogador (BackpackUi.TAB_MONSTERS abre os monstros).
signal tab_requested(tab: StringName)
## O jogador clicou em "Usar" num item usavel (ex.: fincar o totem).
signal use_requested(item_id: StringName)

var _inventory: Inventory
var _frame: Control
var _grid: GridContainer
var _player_face: TextureRect
var _empty_label: Label
var _detail_label: Label
var _day_label: Label
var _coins_label: Label
var _souls_label: Label
var _selected := -1
var _use_button: Button


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_refresh()


## Liga o painel ao inventario (feito por game_ui.gd).
func bind(inventory: Inventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_inventory = inventory
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


## Resumo exibido embaixo (dia, moedas e monstros capturados "1/5").
func set_summary(day: int, coins: int, souls_text: String) -> void:
	if _day_label == null:
		return
	_day_label.text = Season.label(day)
	_coins_label.text = "%d moedas" % coins
	_souls_label.text = "Lumons: %s" % souls_text


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func refresh_look() -> void:
	var look := PlayerProfile.look
	(_player_face.texture as AtlasTexture).atlas = load(PlayerLook.sheet_path(look.hair, look.body)) as Texture2D
	_player_face.material = look.make_material()


func open() -> void:
	visible = true
	_refresh()


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


## Espacos ocupados (0 com a mochila vazia).
func get_slot_count() -> int:
	return _inventory.get_used_slots() if _inventory != null else 0


## Espacos da mochila (sempre 30, ocupados ou nao).
func get_capacity() -> int:
	return _inventory.capacity if _inventory != null else Inventory.DEFAULT_CAPACITY


## Soma das quantidades exibidas de um item em todos os espacos.
func get_displayed_count(item_id: StringName) -> int:
	if _grid == null or _inventory == null:
		return 0
	var total := 0
	var slots: Array = _inventory.get_slots()
	for index in slots.size():
		if slots[index] != null and slots[index]["id"] == item_id:
			var label := _grid.get_child(index).get_node_or_null("Count") as Label
			if label != null:
				total += int(label.text) if not label.text.is_empty() else 1
	return total


## Texto da linha de detalhe (nome do item sob o mouse ou selecionado).
func get_detail_text() -> String:
	return _detail_label.text if _detail_label != null else ""


func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, DIVIDER_Y, BackpackUi.TAB_BAG,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	_grid = GridContainer.new()
	_grid.name = "ItemsGrid"
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", SLOT_GAP)
	_grid.add_theme_constant_override("v_separation", SLOT_GAP)
	var grid_width: float = COLUMNS * SLOT_SIZE.x + (COLUMNS - 1) * SLOT_GAP
	_grid.position = Vector2(floor((FRAME_SIZE.x - grid_width) / 2.0), GRID_TOP)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_grid)
	for index in Inventory.DEFAULT_CAPACITY:
		_grid.add_child(_create_slot(index))


	# Parte de baixo: retrato e resumo do fazendeiro.
	var portrait := BackpackUi.make_portrait_box("Portrait", Vector2(40, 52))
	portrait.position = Vector2(16, DIVIDER_Y + 10)
	_frame.add_child(portrait)
	var atlas := AtlasTexture.new()
	atlas.region = PlayerLook.BUST_RECT
	var player := TextureRect.new()
	player.name = "Player"
	player.texture = atlas
	_player_face = player
	refresh_look()
	# A troca de cores exige a cor exata: com filtro linear, as bordas nao trocam.
	player.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player.position = Vector2(4, 52 - 44 - 3)
	player.size = PlayerLook.BUST_RECT.size
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.add_child(player)
	var you := BackpackUi.ink_label("PlayerName", "Você", UiTheme.FONT_SIZE_SMALL)
	you.position = Vector2(16, DIVIDER_Y + 63)
	you.size = Vector2(40, 10)
	you.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frame.add_child(you)

	var farm := BackpackUi.ink_label("FarmLabel", "Fazenda Everwild", UiTheme.FONT_SIZE_SECTION)
	farm.position = Vector2(70, DIVIDER_Y + 9)
	farm.size = Vector2(180, 12)
	_frame.add_child(farm)
	_day_label = BackpackUi.ink_label("DayLabel", "Dia 1", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_day_label.position = Vector2(70, DIVIDER_Y + 22)
	_day_label.size = Vector2(180, 10)
	_frame.add_child(_day_label)
	var coin := TextureRect.new()
	coin.name = "CoinIcon"
	ItemIcon.dress(coin, Vector2(12, 12))
	coin.texture = load(COIN_ICON) as Texture2D
	coin.position = Vector2(70, DIVIDER_Y + 35)
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(coin)
	_coins_label = BackpackUi.ink_label("CoinsLabel", "0 moedas", UiTheme.FONT_SIZE_BODY)
	_coins_label.position = Vector2(84, DIVIDER_Y + 35)
	_coins_label.size = Vector2(160, 10)
	_frame.add_child(_coins_label)
	_souls_label = BackpackUi.ink_label("SoulsLabel", "Lumons: 0/5", UiTheme.FONT_SIZE_BODY)
	_souls_label.position = Vector2(70, DIVIDER_Y + 48)
	_souls_label.size = Vector2(180, 10)
	_frame.add_child(_souls_label)

	_detail_label = BackpackUi.ink_label("DetailLabel", "", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_detail_label.position = Vector2(70, DIVIDER_Y + 63)
	_detail_label.size = Vector2(186, 10)
	_frame.add_child(_detail_label)
	_empty_label = BackpackUi.ink_label("EmptyLabel", "A mochila está vazia.", UiTheme.FONT_SIZE_BODY,
		Palette.WOOD_SHADE)
	_empty_label.position = _detail_label.position
	_empty_label.size = _detail_label.size
	_frame.add_child(_empty_label)

	_use_button = Button.new()
	_use_button.name = "UseButton"
	_use_button.text = "Usar"
	_use_button.focus_mode = Control.FOCUS_NONE
	_use_button.visible = false
	UiTheme.style_button(_use_button, UiTheme.FONT_SIZE_SMALL)
	_use_button.position = Vector2(FRAME_SIZE.x - 62, DIVIDER_Y + 46)
	_use_button.size = Vector2(48, 16)
	_use_button.pressed.connect(use_selected)
	_frame.add_child(_use_button)

	var footer := BackpackUi.ink_label("FooterHint", "I / Esc: fechar   R: Lumons",
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.position = Vector2(14, FRAME_SIZE.y - 18)
	footer.size = Vector2(FRAME_SIZE.x - 28, 10)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(footer)


func _create_slot(index: int) -> Control:
	var slot := BackpackUi.make_slot("Slot_%d" % (index + 1), SLOT_SIZE)
	var icon := TextureRect.new()
	ItemIcon.dress(icon)
	icon.name = "Icon"
	icon.position = ICON_OFFSET
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	var count_label := Label.new()
	count_label.name = "Count"
	# Ocupa o espaco todo e alinha embaixo a direita (o texto nao vaza).
	count_label.position = Vector2(COUNT_MARGIN, -1)
	count_label.size = Vector2(SLOT_SIZE.x - COUNT_MARGIN - 1, SLOT_SIZE.y)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_slot_count(count_label)
	slot.add_child(count_label)
	slot.mouse_entered.connect(_show_detail.bind(index))
	slot.mouse_exited.connect(_show_detail.bind(_selected))
	slot.gui_input.connect(_on_slot_input.bind(index))
	# Arrastar um item ate' outro espaco troca os dois de lugar (organiza a
	# primeira fileira, que e' a barra de equipamentos da HUD).
	slot.set_drag_forwarding(_drag_slot.bind(index), _can_drop_slot, _drop_slot.bind(index))
	return slot


func _drag_slot(_at: Vector2, index: int) -> Variant:
	var slot = _inventory.get_slot(index) if _inventory != null else null
	if slot == null:
		return null
	var preview := TextureRect.new()
	ItemIcon.dress(preview)
	preview.texture = ItemData.icon(slot["id"])
	preview.modulate.a = 0.8
	set_drag_preview(preview)
	return {"backpack_slot": index}


func _can_drop_slot(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("backpack_slot")


func _drop_slot(_at: Vector2, data: Variant, index: int) -> void:
	move_slot(int((data as Dictionary)["backpack_slot"]), index)


## Troca dois espacos da mochila (arrastar e soltar; tambem usado pelos testes).
func move_slot(from: int, to: int) -> bool:
	if _inventory == null or not _inventory.swap_slots(from, to):
		return false
	select_slot(to)
	return true


func _on_slot_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_slot(index)


## Seleciona o espaco (como o clique). Usado tambem pelos testes.
func select_slot(index: int) -> void:
	_selected = index
	for child_index in _grid.get_child_count():
		_grid.get_child(child_index).set("highlighted", child_index == _selected)
	_show_detail(index)
	_refresh_use_button()


## Item do espaco selecionado, ou &"" sem selecao.
func get_selected_item() -> StringName:
	var slot = _inventory.get_slot(_selected) if _inventory != null and _selected >= 0 else null
	return slot["id"] if slot != null else &""


func is_use_available() -> bool:
	return _use_button != null and _use_button.visible


## "Usar" no item selecionado (emite use_requested).
func use_selected() -> void:
	var item_id := get_selected_item()
	if item_id != &"" and ItemData.is_usable(item_id):
		use_requested.emit(item_id)


func _refresh_use_button() -> void:
	if _use_button == null:
		return
	var item_id := get_selected_item()
	_use_button.visible = item_id != &"" and ItemData.is_usable(item_id)


func _show_detail(index: int) -> void:
	if _detail_label == null:
		return
	var slot = _inventory.get_slot(index) if _inventory != null and index >= 0 else null
	if slot == null:
		_detail_label.text = ""
		return
	var item_id: StringName = slot["id"]
	var price: int = ItemData.sell_price(item_id)
	var text := "%s  x%d" % [ItemData.display_name(item_id), int(slot["count"])]
	if price > 0:
		text += "  -  vende por %d" % price
	_detail_label.text = text


func _refresh() -> void:
	if _grid == null:
		return
	var slots: Array = _inventory.get_slots() if _inventory != null else []
	for index in _grid.get_child_count():
		var node := _grid.get_child(index)
		var icon := node.get_node("Icon") as TextureRect
		var count_label := node.get_node("Count") as Label
		var slot = slots[index] if index < slots.size() else null
		icon.texture = ItemData.icon(slot["id"]) if slot != null else null
		# Como no Stardew: o numero so' aparece em pilhas de 2 ou mais.
		count_label.text = str(slot["count"]) if slot != null and int(slot["count"]) > 1 else ""
	_empty_label.visible = get_slot_count() == 0
	_show_detail(_selected)
	_refresh_use_button()
