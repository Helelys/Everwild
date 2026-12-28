extends Control
## Aba Lumons (tecla R), no mesmo caderno de madeira da mochila
## (scripts/ui/backpack_ui.gd).
##
## Equipe (2026-12-22): a fileira de cima tem os ate' 6 Lumons da equipe (o
## 1o e' o parceiro, "PartnerSlot"). Embaixo ficam os 5 rubis de alma
## (SoulInventory). Os Lumons fora da equipe ficam no computador
## (lumon_computer_panel.gd): so' la' da' para guardar e trocar. A ficha de
## baixo mostra o que estiver selecionado:
## - Lumon da equipe: nivel, atributos, "Ficha tecnica" (lumon_sheet.gd) e as
##   setas que mudam a ordem e "Libertar" (2026-12-28), que pede confirmacao;
## - rubi: o Lumon que ele guarda (a Iara desperta) e "Descartar", que pede
##   confirmacao e libera o espaco no bau (2026-12-28).
## A poção da faixa de baixo vai para o Lumon selecionado (ou o parceiro).

const Palette := preload("res://scripts/art/palette.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")
const LumonarioPanelScript := preload("res://scripts/ui/lumonario_panel.gd")
const LumonSheetScript := preload("res://scripts/ui/lumon_sheet.gd")

const FRAME_SIZE := Vector2(292, 248)
const TEAM_TOP := 24
const ROW2_TOP := 72
const DIVIDER_Y := 112
const PARTNER_STRIP_Y := 214.0
const SLOT_SIZE := Vector2(36, 36)
const SLOT_GAP := 8
const PORTRAIT_BOX := Vector2(88, 90)
const INFO_X := 108
const ROW2_WIDTH := 204.0

const KIND_TEAM: StringName = &"team"
const KIND_SOUL: StringName = &"soul"

## Pede a game_ui.gd para trocar de aba.
signal tab_requested(tab: StringName)

var _inventory: SoulInventory
var _frame: Control
var _team_row: Control
var _list: HBoxContainer
var _capacity_label: Label
var _team_label: Label
var _row2_tag: Label
var _stored_label: Label
var _message: Label
var _portrait_box: Control
var _portrait: TextureRect
var _name_label: Label
var _element_label: Label
var _stats_label: Label
var _description: Label
var _empty_label: Label
var _items: Inventory
var _partner_label: Label
var _potion_button: Button
var _partner_slot: Control
var _sheet_button: Button
var _left_button: Button
var _right_button: Button
var _discard_button: Button
var _discard_yes: Button
var _discard_no: Button
## Lumon do rubi a espera de confirmacao para descartar (&"" sem pergunta).
var _discarding: StringName = &""
## Lumon da equipe a espera de confirmacao para ser libertado (null sem pergunta).
var _releasing: LumonInstance
var _release_button: Button
var _sheet: Control
var _kind: StringName = KIND_SOUL
var _index := 0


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


## "Usar pocao" no Lumon selecionado (mesma regra da mochila).
func use_potion() -> Dictionary:
	var result := PartnerCare.use_potion(_items, _care_target())
	show_message(String(result.get("message", "")), bool(result.get("performed", false)))
	_rebuild()
	_refresh_partner()
	return result


func get_partner_text() -> String:
	return _partner_label.text if _partner_label != null else ""


func open() -> void:
	visible = true
	_drop_questions()
	_message.text = ""
	_rebuild()
	_refresh_partner()


func close() -> void:
	if _sheet != null and _sheet.visible:
		_sheet.visible = false
		_frame.visible = true
	_drop_questions()
	visible = false


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func is_open() -> bool:
	return visible


## Capacidade total do bau de rubis (5 mesmo antes do bind).
func get_capacity() -> int:
	if _inventory == null:
		return SoulInventory.CAPACITY
	return _inventory.get_capacity()


## Quantidade de rubis guardados.
func get_soul_count() -> int:
	if _inventory == null:
		return 0
	return _inventory.count()


## Quantidade de espacos de rubi exibidos (sempre igual a capacidade).
func get_slot_count() -> int:
	if _list == null:
		return 0
	return _list.get_child_count()


## Texto do contador de rubis ("2/5").
func get_capacity_text() -> String:
	if _capacity_label == null:
		return ""
	return _capacity_label.text


## Texto do contador da equipe ("Equipe 2/6").
func get_team_text() -> String:
	return _team_label.text if _team_label != null else ""


func get_message_text() -> String:
	if _message == null:
		return ""
	return _message.text


## Mensagem exibida (rubi encontrado, troca na equipe, pocao...).
func show_message(text: String, success: bool = true) -> void:
	if _message == null:
		return
	_message.text = text
	_message.add_theme_color_override("font_color", Palette.GOLD_SHADE if success else Palette.WOOD_SHADE)


## Nomes nos espacos de rubi ("" nos vazios), na ordem.
func get_slot_names() -> Array[String]:
	return _names_in(_list)


## Nomes da equipe, na ordem.
func get_team_names() -> Array[String]:
	var names: Array[String] = []
	for member in GameState.get_team():
		names.append(member.get_display_name())
	return names


## Nome do Lumon na ficha de baixo ("" sem nada selecionado).
func get_selected_name() -> String:
	return _name_label.text if _name_label != null and _name_label.visible else ""


## Seleciona o espaco de rubi (0 a 4).
func select_slot(index: int) -> void:
	_kind = KIND_SOUL
	_drop_questions()
	_index = clampi(index, 0, get_capacity() - 1)
	_rebuild()


## Seleciona o parceiro (1o da equipe). False sem Lumon.
func select_partner() -> bool:
	return select_team(0)


## Seleciona o Lumon `index` da equipe. False se nao existir.
func select_team(index: int) -> bool:
	if GameState.get_team_member(index) == null:
		return false
	_kind = KIND_TEAM
	_drop_questions()
	_index = index
	_rebuild()
	return true


func is_partner_selected() -> bool:
	return _kind == KIND_TEAM and _index == 0


func get_selected_kind() -> StringName:
	return _kind


func get_selected_index() -> int:
	return _index


## Muda o Lumon selecionado da equipe de lugar (-1 = esquerda, +1 = direita).
## O 1o lugar e' o parceiro.
func move_selected(step: int) -> bool:
	if _kind != KIND_TEAM or not GameState.swap_team(_index, _index + step):
		return false
	_index += step
	show_message("%s agora é o %dº da equipe." % [GameState.get_team_member(_index).get_display_name(), _index + 1])
	_rebuild()
	_refresh_partner()
	return true


## Fecha as perguntas de descartar e de libertar sem fazer nada.
func _drop_questions() -> void:
	_discarding = &""
	_releasing = null


## "Libertar": pergunta antes de soltar o Lumon selecionado da equipe. False
## sem Lumon ou se ele e' o ultimo.
func ask_release() -> bool:
	var member := GameState.get_team_member(_index) if _kind == KIND_TEAM else null
	if member == null or GameState.get_team_size() <= 1:
		return false
	_releasing = member
	_message.text = ""
	_rebuild()
	return true


func is_asking_release() -> bool:
	return _releasing != null


func cancel_release() -> void:
	_releasing = null
	_rebuild()


## Solta o Lumon confirmado. So' vale depois de ask_release().
func confirm_release() -> bool:
	var member := _releasing
	_releasing = null
	if not GameState.release_lumon(member):
		_rebuild()
		return false
	SfxPlayer.play(&"ui_close")
	_rebuild()
	show_message("%s foi embora, livre." % member.get_display_name())
	return true


## Texto da pergunta (tambem usado pelo computador).
static func release_question(member: LumonInstance) -> String:
	var warning := LumonarioPanelScript.rare_warning(member.species_id, GameState.count_owned(member.species_id) - 1)
	return ("Libertar? Ele vai embora para sempre. " + warning).strip_edges()


## "Descartar": pergunta antes de jogar fora o rubi selecionado. False sem rubi.
func ask_discard() -> bool:
	var soul := _inventory.get_soul(_index) if _inventory != null and _kind == KIND_SOUL else null
	if soul == null:
		return false
	_discarding = soul.monster_id
	_message.text = ""
	_rebuild()
	return true


func is_asking_discard() -> bool:
	return _discarding != &""


## Pergunta na tela ("" sem pergunta).
func get_discard_text() -> String:
	return _empty_label.text if is_asking_discard() or is_asking_release() else ""


## Desiste de descartar.
func cancel_discard() -> void:
	_discarding = &""
	_rebuild()


## Joga fora o rubi confirmado e libera o espaco. So' vale depois de ask_discard().
func confirm_discard() -> bool:
	var id := _discarding
	_discarding = &""
	if id == &"" or _inventory == null or not _inventory.remove_soul(id):
		_rebuild()
		return false
	SfxPlayer.play(&"ui_close")
	show_message("Rubi de %s descartado. Espaço livre no baú." % MonsterCatalog.get_monster(id).display_name)
	return true


## Texto da pergunta. Avisa quando o Lumon nao aparece na natureza e o jogador
## nao tem nenhum desperto: descartar pode ser perde-lo de vez.
static func discard_question(soul: SoulData) -> String:
	var text := "Descartar este rubi? Ele some para sempre."
	return (text + " " + LumonarioPanelScript.rare_warning(soul.monster_id, GameState.count_owned(soul.monster_id))).strip_edges()


## Abre a ficha tecnica do Lumon selecionado da equipe (ou do parceiro).
func open_sheet() -> bool:
	var member := GameState.get_team_member(_index) if _kind == KIND_TEAM else GameState.get_lead()
	if member == null or _sheet == null:
		return false
	_frame.visible = false
	_sheet.call("open", member)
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


## Quem recebe a pocao: o Lumon selecionado da equipe, senao o parceiro.
func _care_target() -> LumonInstance:
	if _kind == KIND_TEAM:
		return GameState.get_team_member(_index)
	return GameState.get_lead()


func _refresh_partner() -> void:
	if _partner_label == null:
		return
	var target := _care_target()
	_partner_label.text = "%s   HP %d/%d" % [target.get_display_name(), target.get_hp(), target.get_max_hp()] \
		if target != null else ""
	var potions := _items.get_count(ItemData.POTION) if _items != null else 0
	_potion_button.text = "Usar poção (%d)" % potions
	_potion_button.disabled = target == null or potions <= 0 or target.is_hp_full()


func _names_in(container: Container) -> Array[String]:
	var names: Array[String] = []
	if container == null:
		return names
	for slot in container.get_children():
		var label := slot.get_node_or_null("NameLabel") as Label
		names.append(label.text if label != null else "")
	return names


# ------------------------------------------------------------------ montagem

func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, DIVIDER_Y, BackpackUi.TAB_MONSTERS,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)

	var title := BackpackUi.ink_label("Title", "Lumons", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(80, 12)
	_frame.add_child(title)
	_team_label = BackpackUi.ink_label("TeamLabel", "", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_team_label.position = Vector2(FRAME_SIZE.x - 104, 9)
	_team_label.size = Vector2(90, 12)
	_team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_team_label)

	# Equipe: 6 espacos (o 1o e' o parceiro).
	var team_width: float = GameState.TEAM_SIZE * SLOT_SIZE.x + (GameState.TEAM_SIZE - 1) * SLOT_GAP
	var left: float = floor((FRAME_SIZE.x - team_width) / 2.0)
	_team_row = Control.new()
	_team_row.name = "TeamRow"
	_team_row.position = Vector2(left, TEAM_TOP)
	_team_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_team_row)
	for i in GameState.TEAM_SIZE:
		var slot := BackpackUi.make_slot("PartnerSlot" if i == 0 else "TeamSlot_%d" % (i + 1), SLOT_SIZE)
		slot.position = Vector2(i * (SLOT_SIZE.x + SLOT_GAP), 0)
		slot.add_child(_make_icon())
		slot.gui_input.connect(_on_team_input.bind(i))
		_team_row.add_child(slot)
		if i == 0:
			_partner_slot = slot
			slot.tooltip_text = "Seu Lumon parceiro (o 1º da equipe)"
	var partner_tag := BackpackUi.ink_label("PartnerTag", "Equipe (o 1º é o parceiro)", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	partner_tag.position = Vector2(64, 11)
	partner_tag.size = Vector2(130, 9)
	_frame.add_child(partner_tag)

	# Fileira de baixo: rubis e quantos estao no computador.
	_row2_tag = BackpackUi.ink_label("Row2Tag", "Rubis", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	_row2_tag.position = Vector2(left, ROW2_TOP - 10)
	_row2_tag.size = Vector2(120, 9)
	_frame.add_child(_row2_tag)
	_capacity_label = BackpackUi.ink_label("CapacityLabel", "0/5", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_capacity_label.position = Vector2(left + ROW2_WIDTH - 40, ROW2_TOP - 10)
	_capacity_label.size = Vector2(40, 9)
	_capacity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_capacity_label)
	_list = HBoxContainer.new()
	_list.name = "SoulsList"
	_list.add_theme_constant_override("separation", SLOT_GAP)
	_list.position = Vector2(left, ROW2_TOP)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_list)
	_stored_label = BackpackUi.ink_label("StoredLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	_stored_label.position = Vector2(left + ROW2_WIDTH + 2, ROW2_TOP + 8)
	_stored_label.size = Vector2(56, 20)
	_stored_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stored_label.mouse_filter = Control.MOUSE_FILTER_STOP
	_stored_label.tooltip_text = "Guarde e troque Lumons no computador da cabana ou do centro de pesquisa."
	_frame.add_child(_stored_label)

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
	_name_label.size = Vector2(170, 14)
	_frame.add_child(_name_label)
	_element_label = BackpackUi.ink_label("ElementLabel", "", UiTheme.FONT_SIZE_BODY)
	_element_label.position = Vector2(INFO_X, DIVIDER_Y + 23)
	_element_label.size = Vector2(170, 10)
	_element_label.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_element_label.add_theme_constant_override("outline_size", UiTheme.OUTLINE_OVER_WORLD)
	_frame.add_child(_element_label)
	_stats_label = BackpackUi.ink_label("StatsLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_stats_label.position = Vector2(INFO_X, DIVIDER_Y + 34)
	_stats_label.size = Vector2(170, 20)
	_stats_label.add_theme_constant_override("line_spacing", -4)
	_frame.add_child(_stats_label)
	_description = BackpackUi.ink_label("DescriptionLabel", "", UiTheme.FONT_SIZE_SMALL)
	_description.position = Vector2(INFO_X, DIVIDER_Y + 58)
	_description.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 24)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.max_lines_visible = 2
	_description.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	_frame.add_child(_description)
	var y := DIVIDER_Y + 60
	_sheet_button = _small_button("SheetButton", "Ficha técnica", Rect2(INFO_X, y, 70, 16))
	_sheet_button.pressed.connect(func() -> void: open_sheet())
	_left_button = _small_button("LeftButton", "<", Rect2(INFO_X + 74, y, 18, 16))
	_left_button.tooltip_text = "Mais para a frente da equipe"
	_left_button.pressed.connect(func() -> void: move_selected(-1))
	_right_button = _small_button("RightButton", ">", Rect2(INFO_X + 94, y, 18, 16))
	_right_button.tooltip_text = "Mais para o fim da equipe"
	_right_button.pressed.connect(func() -> void: move_selected(1))
	_discard_button = _small_button("DiscardButton", "Descartar", Rect2(FRAME_SIZE.x - 74, DIVIDER_Y + 8, 60, 16))
	_discard_button.tooltip_text = "Joga fora o rubi e libera um espaço no baú"
	_discard_button.pressed.connect(func() -> void: ask_discard())
	_discard_yes = _small_button("DiscardYesButton", "Sim, descartar", Rect2(INFO_X, y + 14, 80, 16))
	_discard_yes.pressed.connect(func() -> void: confirm_release() if is_asking_release() else confirm_discard())
	_discard_no = _small_button("DiscardNoButton", "Cancelar", Rect2(INFO_X + 86, y + 14, 60, 16))
	_discard_no.pressed.connect(func() -> void: cancel_release() if is_asking_release() else cancel_discard())
	_release_button = _small_button("ReleaseButton", "Libertar", Rect2(FRAME_SIZE.x - 74, DIVIDER_Y + 8, 60, 16))
	_release_button.pressed.connect(func() -> void: ask_release())
	_empty_label = BackpackUi.ink_label("EmptyLabel", "", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_empty_label.position = Vector2(INFO_X, DIVIDER_Y + 24)
	_empty_label.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 50)
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_empty_label)
	_message = BackpackUi.ink_label("MessageLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	_message.position = Vector2(INFO_X, DIVIDER_Y + 82)
	_message.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 18)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_message)
	# Com autowrap, o tamanho definido antes de entrar na cena se perde.
	(func() -> void:
		_description.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 24)
		_empty_label.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 50)
		_message.size = Vector2(FRAME_SIZE.x - INFO_X - 12, 18)).call_deferred()

	_partner_label = BackpackUi.ink_label("PartnerLabel", "", UiTheme.FONT_SIZE_BODY)
	_partner_label.position = Vector2(14, PARTNER_STRIP_Y)
	_partner_label.size = Vector2(160, 12)
	_frame.add_child(_partner_label)
	_potion_button = _small_button("PotionButton", "Usar poção", Rect2(FRAME_SIZE.x - 104, PARTNER_STRIP_Y - 2, 90, 16))
	_potion_button.pressed.connect(func() -> void: use_potion())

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


func _small_button(button_name: String, text: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box := (button.get_theme_stylebox(state) as StyleBox).duplicate() as StyleBox
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		box.content_margin_left = 2
		box.content_margin_right = 2
		button.add_theme_stylebox_override(state, box)
	button.position = rect.position
	button.size = rect.size
	_frame.add_child(button)
	(func() -> void: button.size = rect.size).call_deferred()
	return button


func _rebuild() -> void:
	if _list == null:
		return
	# Equipe.
	var team := GameState.get_team()
	if _kind == KIND_TEAM and _index >= team.size():
		_index = maxi(team.size() - 1, 0)
		if team.is_empty():
			_kind = KIND_SOUL
	for i in _team_row.get_child_count():
		var slot := _team_row.get_child(i) as Control
		var member: LumonInstance = team[i] if i < team.size() else null
		slot.set("highlighted", member != null and _kind == KIND_TEAM and _index == i)
		var icon := slot.get_node("Sprite") as TextureRect
		icon.texture = MonsterSelectionScript.portrait_for(member.get_monster(), member.variant) if member != null else null
		icon.modulate = Palette.TEXT_DIM if member != null and member.is_fainted() else Color.WHITE
		if member != null:
			slot.tooltip_text = "%s Nv. %d  HP %d/%d" % [member.get_display_name(), member.level, member.get_hp(),
				member.get_max_hp()]
	_team_label.text = "Equipe %d/%d" % [team.size(), GameState.TEAM_SIZE]
	# Rubis.
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var souls: Array[SoulData] = []
	if _inventory != null:
		souls = _inventory.get_souls()
	if _kind == KIND_SOUL and _index >= souls.size():
		_index = maxi(souls.size() - 1, 0)
	for index in get_capacity():
		_list.add_child(_create_slot(index, souls[index] if index < souls.size() else null))
	_capacity_label.text = "%d/%d" % [souls.size(), get_capacity()]
	_row2_tag.text = "Rubis de alma"
	_stored_label.text = "Guardados:\n%d" % GameState.get_reserve().size()
	# Ficha.
	if _kind == KIND_TEAM and not team.is_empty():
		_show_member_card(team[_index])
	else:
		_show_card(souls[_index] if _index < souls.size() else null)
	_refresh_partner()


func _create_slot(index: int, soul: SoulData) -> Control:
	var slot := BackpackUi.make_slot("Slot_%d" % (index + 1), SLOT_SIZE)
	slot.set("highlighted", soul != null and index == _index and _kind == KIND_SOUL)
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.visible = false
	name_label.text = soul.display_name if soul != null else ""
	slot.add_child(name_label)
	if soul != null:
		var sprite := _make_icon()
		var monster: MonsterData = MonsterCatalog.get_monster(soul.monster_id)
		sprite.texture = MonsterSelectionScript.portrait_for(monster, soul.variant) if monster != null else soul.sprite
		slot.add_child(sprite)
		slot.tooltip_text = "%s (%s)" % [soul.display_name, soul.get_element_name()]
		slot.gui_input.connect(_on_slot_input.bind(index))
	return slot


func _on_team_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_team(index)


func _on_slot_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		select_slot(index)


## Ficha curta de um Lumon da equipe: nivel, vida e atributos do nivel.
func _show_member_card(member: LumonInstance) -> void:
	var monster := member.get_monster()
	var asking := _releasing == member
	_description.visible = false
	_discard_button.visible = false
	_discard_yes.text = "Sim, libertar"
	_name_label.visible = true
	_portrait.visible = true
	for node: Control in [_empty_label, _discard_yes, _discard_no]:
		node.visible = asking
	for node: Control in [_element_label, _stats_label, _sheet_button, _left_button, _right_button, _release_button]:
		node.visible = not asking
	_empty_label.text = release_question(member) if asking else ""
	_release_button.disabled = GameState.get_team_size() <= 1
	_release_button.tooltip_text = "A equipe precisa de pelo menos um Lumon." if _release_button.disabled \
		else "Solta este Lumon para sempre"
	_left_button.disabled = _index <= 0
	_right_button.disabled = _index >= GameState.get_team_size() - 1
	var level := member.level
	_name_label.text = monster.display_name
	_element_label.text = "%s   Nv. %d   HP %d/%d" % [monster.get_element_name(), level, member.get_hp(), member.get_max_hp()]
	_element_label.add_theme_color_override("font_color",
		MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	var v := func(key: StringName) -> int: return LumonSheetScript.stat_value(monster, key, level)
	_stats_label.text = "HP %d  ATK %d  ATK SP %d\nSPD %d  DEF %d  DEF SP %d" % [
		v.call(&"hp"), v.call(&"attack"), v.call(&"sp_attack"),
		v.call(&"speed"), v.call(&"defense"), v.call(&"sp_defense")]
	_place_portrait(MonsterSelectionScript.portrait_for(monster, member.variant))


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
	LumonArt.show(_portrait, texture)
	var tex_size := LumonArt.size_of(texture)
	var room := PORTRAIT_BOX - Vector2(6, 8)
	if tex_size.x > room.x or tex_size.y > room.y:
		tex_size = (tex_size * minf(room.x / tex_size.x, room.y / tex_size.y)).floor()
	_portrait.size = tex_size
	_portrait.position = Vector2(floor((PORTRAIT_BOX.x - tex_size.x) / 2.0),
		PORTRAIT_BOX.y - 5 - tex_size.y)


## Ficha de um rubi: o Lumon que ele guarda (a Iara desperta).
func _show_card(soul: SoulData) -> void:
	_discard_yes.text = "Sim, descartar"
	for node: Control in [_sheet_button, _left_button, _right_button, _release_button]:
		node.visible = false
	var has_soul: bool = soul != null
	var asking: bool = has_soul and _discarding == soul.monster_id
	_discard_button.visible = has_soul and not asking
	_discard_yes.visible = asking
	_discard_no.visible = asking
	_empty_label.visible = not has_soul or asking
	_empty_label.text = "Nenhum rubi de alma ainda. Vença Lumons selvagens para achar rubis; a Iara desperta o Lumon que mora neles."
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
		_description.text = "Rubi de alma: leve à Professora Iara para despertar, ou use no totem da fazenda."
		_description.tooltip_text = monster.description
	_place_portrait(MonsterSelectionScript.portrait_for(monster, soul.variant) if monster != null else soul.sprite)
	if asking:
		_empty_label.text = discard_question(soul)
		for node: Control in [_element_label, _stats_label, _description]:
			node.visible = false
