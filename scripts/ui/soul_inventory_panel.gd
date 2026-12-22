extends Control
## Monstros capturados (tecla R): os 5 espacos do bau de almas (SoulInventory)
## no mesmo caderno de madeira da mochila (scripts/ui/backpack_ui.gd). Em cima
## ficam os espacos com o sprite de cada criatura; embaixo, a ficha da que
## estiver selecionada (retrato, elemento, atributos e descricao).
##
## O Lumon parceiro (2026-12-21) fica no primeiro espaco, separado das almas:
## selecionado, a ficha de baixo mostra o nivel e o botao "Ficha tecnica", que
## abre scripts/ui/lumon_sheet.gd (atributos em hexagono e ordem dos ataques).
##
## O painel so' le o bau (fonte: GameState.get_soul_inventory()); nada aqui o
## altera. A aba "Mochila" pede a game_ui.gd para trocar de painel.

const Palette := preload("res://scripts/art/palette.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")
const LumonSheetScript := preload("res://scripts/ui/lumon_sheet.gd")

const FRAME_SIZE := Vector2(292, 226)
## Espaco do parceiro: a esquerda das almas, com um vao e um traco entre eles.
const PARTNER_GAP := 16
## Faixa do monstro parceiro (vida + "Usar pocao"), acima do rodape.
const PARTNER_STRIP_Y := 190.0
const DIVIDER_Y := 92
const SLOT_SIZE := Vector2(36, 36)
const SLOT_GAP := 8
const SLOTS_TOP := 24
const PORTRAIT_BOX := Vector2(88, 90)
const INFO_X := 108

## A aba pedida pelo jogador (BackpackUi.TAB_BAG volta para a mochila).
signal tab_requested(tab: StringName)

var _inventory: SoulInventory
var _frame: Control
var _list: HBoxContainer
var _capacity_label: Label
var _message: Label
var _close_button: Button
var _portrait_box: Control
var _portrait: TextureRect
var _name_label: Label
var _element_label: Label
var _stats_label: Label
var _description: Label
var _empty_label: Label
var _selected := 0
var _items: Inventory
var _partner_label: Label
var _potion_button: Button
var _partner_slot: Control
var _partner_selected := false
var _sheet_button: Button
var _sheet: Control


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_rebuild()


## Liga o painel ao bau de almas (feito por game_ui.gd).
func bind(soul_inventory: SoulInventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_on_inventory_changed):
		_inventory.changed.disconnect(_on_inventory_changed)
	_inventory = soul_inventory
	if _inventory != null:
		_inventory.changed.connect(_on_inventory_changed)
	_rebuild()


## Liga a mochila (pocoes do botao "Usar pocao"), feito por game_ui.gd.
func bind_items(items: Inventory) -> void:
	_items = items
	if _items != null and not _items.changed.is_connected(_refresh_partner):
		_items.changed.connect(_refresh_partner)
	_refresh_partner()


## "Usar pocao" no parceiro (mesma regra da mochila). Devolve o resultado.
func use_potion() -> Dictionary:
	var result := PartnerCare.use_potion(_items)
	show_message(String(result.get("message", "")), bool(result.get("performed", false)))
	_refresh_partner()
	return result


func get_partner_text() -> String:
	return _partner_label.text if _partner_label != null else ""


func _refresh_partner() -> void:
	if _partner_label == null:
		return
	var monster := GameState.get_selected_monster()
	_partner_label.text = "Parceiro: %s   %s" % [monster.display_name, PartnerCare.hp_text()] if monster != null else ""
	var potions := _items.get_count(ItemData.POTION) if _items != null else 0
	_potion_button.text = "Usar pocao (%d)" % potions
	_potion_button.disabled = monster == null or potions <= 0 or GameState.is_monster_hp_full()


func open() -> void:
	visible = true
	_message.text = ""
	_rebuild()
	_refresh_partner()


func close() -> void:
	if _sheet != null and _sheet.visible:
		_sheet.visible = false
		_frame.visible = true
	visible = false


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func is_open() -> bool:
	return visible


## Capacidade total do bau (5 mesmo antes do bind).
func get_capacity() -> int:
	if _inventory == null:
		return SoulInventory.CAPACITY
	return _inventory.get_capacity()


## Quantidade de almas guardadas.
func get_soul_count() -> int:
	if _inventory == null:
		return 0
	return _inventory.count()


## Quantidade de espacos exibidos (sempre igual a capacidade).
func get_slot_count() -> int:
	if _list == null:
		return 0
	return _list.get_child_count()


## Texto do contador de espacos ("2/5").
func get_capacity_text() -> String:
	if _capacity_label == null:
		return ""
	return _capacity_label.text


## Texto da mensagem de recompensa ("" quando nada foi exibido).
func get_message_text() -> String:
	if _message == null:
		return ""
	return _message.text


## Mensagem exibida apos uma batalha (ex.: rubi encontrado ou bau cheio).
func show_message(text: String, success: bool = true) -> void:
	if _message == null:
		return
	_message.text = text
	_message.add_theme_color_override("font_color", Palette.GOLD_SHADE if success else Palette.WOOD_SHADE)


## Nomes exibidos em cada espaco ("" nos espacos vazios), na ordem.
func get_slot_names() -> Array[String]:
	var names: Array[String] = []
	if _list == null:
		return names
	for slot in _list.get_children():
		var label := slot.get_node_or_null("NameLabel") as Label
		names.append(label.text if label != null else "")
	return names


## Nome da criatura na ficha de baixo ("" sem monstros).
func get_selected_name() -> String:
	return _name_label.text if _name_label != null and _name_label.visible else ""


## Seleciona o espaco (0 a 4) e mostra a ficha da criatura.
func select_slot(index: int) -> void:
	_partner_selected = false
	_selected = clampi(index, 0, get_capacity() - 1)
	_rebuild()


## Seleciona o Lumon parceiro (primeiro espaco). False sem parceiro.
func select_partner() -> bool:
	if GameState.get_selected_monster() == null:
		return false
	_partner_selected = true
	_rebuild()
	return true


func is_partner_selected() -> bool:
	return _partner_selected


## Abre a ficha tecnica do parceiro (a lista de Lumons some ate' voltar).
func open_sheet() -> bool:
	if GameState.get_selected_monster() == null or _sheet == null:
		return false
	_frame.visible = false
	_sheet.call("open")
	return true


func is_sheet_open() -> bool:
	return _sheet != null and _sheet.visible


## A ficha tecnica (para os testes e capturas).
func get_sheet() -> Control:
	return _sheet


func _on_sheet_closed() -> void:
	_frame.visible = true
	_rebuild()


func _on_inventory_changed() -> void:
	_rebuild()


func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, DIVIDER_Y, BackpackUi.TAB_MONSTERS,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	_close_button = _frame.get_node("CloseButton") as Button

	var title := BackpackUi.ink_label("Title", "Lumons", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(180, 12)
	_frame.add_child(title)
	_capacity_label = BackpackUi.ink_label("CapacityLabel", "0/5", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_capacity_label.position = Vector2(FRAME_SIZE.x - 64, 9)
	_capacity_label.size = Vector2(50, 12)
	_capacity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_capacity_label)

	_list = HBoxContainer.new()
	_list.name = "SoulsList"
	_list.add_theme_constant_override("separation", SLOT_GAP)
	var width: float = SoulInventory.CAPACITY * SLOT_SIZE.x + (SoulInventory.CAPACITY - 1) * SLOT_GAP
	var left: float = floor((FRAME_SIZE.x - width - SLOT_SIZE.x - PARTNER_GAP) / 2.0)
	_list.position = Vector2(left + SLOT_SIZE.x + PARTNER_GAP, SLOTS_TOP)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_list)
	_partner_slot = BackpackUi.make_slot("PartnerSlot", SLOT_SIZE)
	_partner_slot.position = Vector2(left, SLOTS_TOP)
	_partner_slot.tooltip_text = "Seu Lumon parceiro"
	_partner_slot.gui_input.connect(_on_partner_input)
	_frame.add_child(_partner_slot)
	_partner_slot.add_child(_make_icon())
	var divider := ColorRect.new()
	divider.name = "PartnerDivider"
	divider.color = Palette.HUD_PAPER_SHADE
	divider.position = Vector2(left + SLOT_SIZE.x + PARTNER_GAP / 2.0 - 1, SLOTS_TOP + 2)
	divider.size = Vector2(2, SLOT_SIZE.y - 4)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(divider)
	var partner_tag := BackpackUi.ink_label("PartnerTag", "Parceiro", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	partner_tag.position = Vector2(left - 6, SLOTS_TOP + SLOT_SIZE.y + 1)
	partner_tag.size = Vector2(SLOT_SIZE.x + 12, 9)
	partner_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frame.add_child(partner_tag)

	_message = BackpackUi.ink_label("MessageLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	_message.position = Vector2(14, 66)
	_message.size = Vector2(FRAME_SIZE.x - 28, 18)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_message)

	# Ficha da criatura selecionada.
	_portrait_box = BackpackUi.make_portrait_box("Portrait", PORTRAIT_BOX)
	_portrait_box.position = Vector2(12, DIVIDER_Y + 8)
	_frame.add_child(_portrait_box)
	_portrait = TextureRect.new()
	_portrait.name = "Sprite"
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_box.add_child(_portrait)

	_name_label = BackpackUi.ink_label("NameLabel", "", UiTheme.FONT_SIZE_TITLE)
	_name_label.position = Vector2(INFO_X, DIVIDER_Y + 8)
	_name_label.size = Vector2(110, 14)
	_frame.add_child(_name_label)
	_element_label = BackpackUi.ink_label("ElementLabel", "", UiTheme.FONT_SIZE_BODY)
	_element_label.position = Vector2(INFO_X, DIVIDER_Y + 23)
	_element_label.size = Vector2(150, 10)
	_element_label.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_element_label.add_theme_constant_override("outline_size", UiTheme.OUTLINE_OVER_WORLD)
	_frame.add_child(_element_label)
	# Seis atributos em duas linhas curtas (fonte pequena, linhas juntas).
	_stats_label = BackpackUi.ink_label("StatsLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_stats_label.position = Vector2(INFO_X, DIVIDER_Y + 34)
	_stats_label.size = Vector2(150, 20)
	_stats_label.add_theme_constant_override("line_spacing", -4)
	_frame.add_child(_stats_label)
	_description = BackpackUi.ink_label("DescriptionLabel", "", UiTheme.FONT_SIZE_SMALL)
	_description.position = Vector2(INFO_X, DIVIDER_Y + 58)
	_description.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 36)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# No maximo 3 linhas: descricoes longas terminam em "..." em vez de cobrir
	# a faixa do parceiro.
	_description.max_lines_visible = 3
	_description.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	_description.tooltip_text = ""
	_frame.add_child(_description)
	_sheet_button = Button.new()
	_sheet_button.name = "SheetButton"
	_sheet_button.text = "Ficha tecnica"
	UiTheme.style_button(_sheet_button, UiTheme.FONT_SIZE_SMALL)
	_sheet_button.position = Vector2(INFO_X, DIVIDER_Y + 60)
	_sheet_button.size = Vector2(80, 16)
	_sheet_button.pressed.connect(func() -> void: open_sheet())
	_frame.add_child(_sheet_button)
	(func() -> void: _sheet_button.size = Vector2(80, 16)).call_deferred()
	_empty_label = BackpackUi.ink_label("EmptyLabel",
		"Nenhum Lumon capturado ainda. Vença batalhas no capim alto para achar rubis de almas.",
		UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_empty_label.position = Vector2(INFO_X, DIVIDER_Y + 24)
	_empty_label.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 50)
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_empty_label)
	# Com autowrap, o tamanho definido antes de entrar na cena se perde (o
	# Label cresce numa linha so' e vaza da moldura): reaplica depois.
	(func() -> void:
		_description.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 36)
		_empty_label.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 50)).call_deferred()

	_partner_label = BackpackUi.ink_label("PartnerLabel", "", UiTheme.FONT_SIZE_BODY)
	_partner_label.position = Vector2(14, PARTNER_STRIP_Y)
	_partner_label.size = Vector2(150, 12)
	_frame.add_child(_partner_label)
	_potion_button = Button.new()
	_potion_button.name = "PotionButton"
	_potion_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(_potion_button, UiTheme.FONT_SIZE_SMALL)
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box := (_potion_button.get_theme_stylebox(state) as StyleBox).duplicate() as StyleBox
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		_potion_button.add_theme_stylebox_override(state, box)
	_potion_button.position = Vector2(FRAME_SIZE.x - 104, PARTNER_STRIP_Y - 2)
	_potion_button.size = Vector2(90, 16)
	_potion_button.pressed.connect(func() -> void: use_potion())
	_frame.add_child(_potion_button)
	(func() -> void: _potion_button.size = Vector2(90, 16)).call_deferred()

	var footer := BackpackUi.ink_label("FooterHint", "R / Esc: fechar   I: mochila",
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.position = Vector2(14, FRAME_SIZE.y - 18)
	footer.size = Vector2(FRAME_SIZE.x - 28, 10)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(footer)

	_sheet = LumonSheetScript.new()
	_sheet.name = "LumonSheet"
	add_child(_sheet)
	_sheet.connect(&"closed", _on_sheet_closed)
	_sheet.connect(&"tab_requested", func(tab: StringName) -> void: tab_requested.emit(tab))


func _rebuild() -> void:
	if _list == null:
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var capacity: int = get_capacity()
	var souls: Array[SoulData] = []
	if _inventory != null:
		souls = _inventory.get_souls()
	if _selected >= souls.size():
		_selected = maxi(souls.size() - 1, 0)
	for index in capacity:
		var soul: SoulData = souls[index] if index < souls.size() else null
		_list.add_child(_create_slot(index, soul))
	_capacity_label.text = "%d/%d" % [souls.size(), capacity]
	var partner := GameState.get_selected_monster()
	if partner == null:
		_partner_selected = false
	_partner_slot.set("highlighted", _partner_selected)
	(_partner_slot.get_node("Sprite") as TextureRect).texture = MonsterSelectionScript.portrait_for(partner)
	if _partner_selected:
		_show_partner_card(partner)
	else:
		_show_card(souls[_selected] if _selected < souls.size() else null)


func _create_slot(index: int, soul: SoulData) -> Control:
	var slot := BackpackUi.make_slot("Slot_%d" % (index + 1), SLOT_SIZE)
	slot.set("highlighted", soul != null and index == _selected and not _partner_selected)
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.visible = false
	name_label.text = soul.display_name if soul != null else ""
	slot.add_child(name_label)
	if soul != null:
		var sprite := _make_icon()
		var monster: MonsterData = MonsterCatalog.get_monster(soul.monster_id)
		sprite.texture = MonsterSelectionScript.portrait_for(monster) if monster != null else soul.sprite
		slot.add_child(sprite)
		slot.tooltip_text = "%s (%s)" % [soul.display_name, soul.get_element_name()]
		slot.gui_input.connect(_on_slot_input.bind(index))
	return slot


func _on_partner_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_partner()


func _on_slot_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_slot(index)


## Ficha curta do parceiro: nivel, atributos do nivel e o botao da ficha.
func _show_partner_card(monster: MonsterData) -> void:
	_empty_label.visible = false
	_description.visible = false
	for node: Control in [_name_label, _element_label, _stats_label, _portrait, _sheet_button]:
		node.visible = true
	var level := GameState.get_monster_level()
	_name_label.text = monster.display_name
	_element_label.text = "%s   Nv. %d" % [monster.get_element_name(), level]
	_element_label.add_theme_color_override("font_color",
		MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	var v := func(key: StringName) -> int: return LumonSheetScript.stat_value(monster, key, level)
	_stats_label.text = "HP %d  ATK %d  ATK SP %d\nSPD %d  DEF %d  DEF SP %d" % [
		v.call(&"hp"), v.call(&"attack"), v.call(&"sp_attack"),
		v.call(&"speed"), v.call(&"defense"), v.call(&"sp_defense")]
	_place_portrait(MonsterSelectionScript.portrait_for(monster))


## Icone do espaco: o retrato da arte nova reduzido para caber em 32x32
## (filtro suave na reducao, para o desenho nao virar pontos soltos).
func _make_icon() -> TextureRect:
	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.position = Vector2(2, 2)
	sprite.size = Vector2(32, 32)
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sprite


## Retrato no tamanho real; os maiores que a janela (Veydrak, Draknid) sao
## reduzidos para caber.
func _place_portrait(texture: Texture2D) -> void:
	_portrait.texture = texture
	var tex_size: Vector2 = texture.get_size() if texture != null else Vector2.ZERO
	var room := PORTRAIT_BOX - Vector2(6, 8)
	if tex_size.x > room.x or tex_size.y > room.y:
		tex_size = (tex_size * minf(room.x / tex_size.x, room.y / tex_size.y)).floor()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.size = tex_size
	_portrait.position = Vector2(floor((PORTRAIT_BOX.x - tex_size.x) / 2.0),
		PORTRAIT_BOX.y - 5 - tex_size.y)


func _show_card(soul: SoulData) -> void:
	_sheet_button.visible = false
	var has_soul: bool = soul != null
	_empty_label.visible = not has_soul
	for node: Control in [_name_label, _element_label, _stats_label, _description, _portrait]:
		node.visible = has_soul
	if not has_soul:
		return
	var monster: MonsterData = MonsterCatalog.get_monster(soul.monster_id)
	_name_label.text = soul.display_name
	_element_label.text = soul.get_element_name()
	_element_label.add_theme_color_override("font_color",
		MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM) if monster != null
		else Palette.TEXT_DIM)
	if monster != null:
		_stats_label.text = "HP %d  ATK %d  ATK SP %d\nSPD %d  DEF %d  DEF SP %d" % [
			monster.base_hp, monster.base_attack, monster.base_sp_attack,
			monster.base_speed, monster.base_defense, monster.base_sp_defense]
		_description.text = monster.description
		_description.tooltip_text = monster.description
	# Retrato com os pes na faixa de grama da janela.
	_place_portrait(MonsterSelectionScript.portrait_for(monster) if monster != null else soul.sprite)
