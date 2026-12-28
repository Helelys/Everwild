extends Control
## Aba "Lumonário" (2026-12-22): os Lumons do catalogo no caderno de
## madeira (scripts/ui/backpack_ui.gd).
## - nunca visto: silhueta escura e "???";
## - visto (enfrentado em batalha): nome e elemento;
## - despertado (na equipe/reserva, ou foi um dia): a ficha completa, com a
##   descricao e onde ele vive; clicar no retrato troca a aparencia, se a
##   especie tiver mais de uma.
## So' le GameState (vistos/despertados); nada aqui altera o progresso.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_SIZE := Vector2(292, 226)
const SLOT_SIZE := Vector2(27, 27)
const SLOT_GAP := 2
const COLUMNS := 7
const GRID_POS := Vector2(12, 24)
const CARD_X := 222.0
const UNKNOWN := "???"

## Onde vivem os Lumons que nao aparecem nas tabelas de encontro das regioes.
const EXTRA_HABITATS := {
	&"rokthar": "Caverna, andares 1 a 20 (disfarçado de pedra)",
	&"veydrak": "Caverna, qualquer andar (raro, disfarçado de pedra)",
	&"rokthar_dark": "Caverna, andares 1 a 20 (à noite)",
	&"veydrak_dark": "Caverna, qualquer andar (à noite, raríssimo)",
	&"draknid": "Caverna, andares 31 a 50 (disfarçado de pedra)",
	&"thalassor": "Gruta das Marés, na ilha em alto-mar",
}

## Tem lugar fixo, mas so' aparece uma vez, na missao dele.
const QUEST_ONLY: Array[StringName] = [&"thalassor"]

## A aba pedida pelo jogador.
signal tab_requested(tab: StringName)

var _frame: Control
var _count_label: Label
var _grid: Control
var _portrait: TextureRect
var _name_label: Label
var _element_label: Label
var _status_label: Label
var _habitat_label: Label
var _description: Label
var _card: VBoxContainer
var _selected := 0
## Aparencia mostrada na ficha.
var _look := 0


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func open() -> void:
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	refresh()


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return visible


## "Despertados N/17" do cabecalho.
func get_count_text() -> String:
	return _count_label.text


## Estado de cada Lumon, na ordem do catalogo: "unknown", "seen" ou "awakened".
func get_states() -> Array[String]:
	var states: Array[String] = []
	for id in MonsterCatalog.monster_ids():
		states.append(_state(id))
	return states


func get_selected_name() -> String:
	return _name_label.text


func get_habitat_text() -> String:
	return _habitat_label.text if _habitat_label.visible else ""


func select(index: int) -> void:
	_selected = clampi(index, 0, MonsterCatalog.monster_ids().size() - 1)
	_look = 0
	refresh()


## Mostra a proxima aparencia da especie (so' de quem ja' foi despertado).
func next_look() -> void:
	var id := MonsterCatalog.monster_ids()[_selected]
	if _state(id) != "awakened":
		return
	_look = (_look + 1) % MonsterCatalog.get_monster(id).variant_count()
	_show_card(id)


## O Lumon aparece em algum encontro selvagem? (EXTRA_HABITATS: encontros fora da tabela das regioes.)
static func is_wild(monster_id: StringName) -> bool:
	for region: RegionData in RegionCatalog.build_all():
		if region != null and region.encounters != null and (region.encounters.has_monster(monster_id, false) \
				or region.encounters.has_monster(monster_id, true)):
			return true
	return EXTRA_HABITATS.has(monster_id) and not monster_id in QUEST_ONLY


## Aviso para quem vai soltar um Lumon ("" quando da' para achar outro):
## `left` e' quantos da especie ainda ficam com o jogador.
static func rare_warning(monster_id: StringName, left: int) -> String:
	if left > 0 or is_wild(monster_id):
		return ""
	return "Cuidado: %s não aparece na natureza e talvez você não consiga outro!" % MonsterCatalog.get_monster(monster_id).display_name


## Onde o Lumon vive (regioes com ele na tabela de encontros, ou o texto fixo).
static func habitat(monster_id: StringName) -> String:
	if EXTRA_HABITATS.has(monster_id):
		return String(EXTRA_HABITATS[monster_id])
	var places: Array[String] = []
	for region: RegionData in RegionCatalog.build_all():
		if region == null or region.encounters == null:
			continue
		var day := region.encounters.has_monster(monster_id, false)
		var night := region.encounters.has_monster(monster_id, true)
		if not day and not night:
			continue
		var when := "" if day and night else (" (de dia)" if day else " (à noite)")
		places.append(region.display_name + when)
	if places.is_empty():
		return "Um dos quatro filhotes da Professora Iara" if MonsterCatalog.starter_ids().has(monster_id) \
			else "Ainda não se sabe"
	return ", ".join(places)


func refresh() -> void:
	var ids := MonsterCatalog.monster_ids()
	_count_label.text = "Despertados %d/%d   Vistos %d" % [_count(ids, "awakened"), ids.size(),
		ids.size() - _count(ids, "unknown")]
	for i in _grid.get_child_count():
		var slot := _grid.get_child(i) as Control
		var id: StringName = ids[i]
		var state := _state(id)
		slot.set("highlighted", i == _selected)
		var icon := slot.get_node("Sprite") as TextureRect
		icon.texture = MonsterSelectionScript.portrait_for(MonsterCatalog.get_monster(id))
		# Nunca visto: silhueta; visto: apagado; despertado: cores normais.
		icon.modulate = Palette.INK_DARK if state == "unknown" else (Palette.TEXT_DIM if state == "seen" else Color.WHITE)
		slot.tooltip_text = UNKNOWN if state == "unknown" else MonsterCatalog.get_monster(id).display_name
	_show_card(ids[_selected])


func _count(ids: Array[StringName], state: String) -> int:
	var total := 0
	for id in ids:
		if _state(id) == state:
			total += 1
	return total


func _state(id: StringName) -> String:
	if GameState.is_awakened(id):
		return "awakened"
	if GameState.is_seen(id):
		return "seen"
	return "unknown"


func _show_card(id: StringName) -> void:
	var monster := MonsterCatalog.get_monster(id)
	var state := _state(id)
	var number := MonsterCatalog.monster_ids().find(id) + 1
	_portrait.texture = MonsterSelectionScript.portrait_for(monster, _look)
	_portrait.modulate = Palette.INK_DARK if state == "unknown" else Color.WHITE
	_name_label.text = "Nº %02d  %s" % [number, UNKNOWN if state == "unknown" else monster.display_name]
	_element_label.visible = state != "unknown"
	_element_label.text = monster.get_element_name()
	_element_label.add_theme_color_override("font_color",
		MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	_status_label.text = {"unknown": "Ainda não encontrado.", "seen": "Visto em batalha. Desperte um rubi dele com a Iara para a ficha completa.",
		"awakened": "Despertado."}[state]
	if state == "awakened" and monster.variant_count() > 1:
		_status_label.text = "Despertado. Aparência %d/%d: clique no retrato." % [_look + 1, monster.variant_count()]
	_habitat_label.visible = state == "awakened"
	_habitat_label.text = "Onde vive: " + habitat(id)
	_description.visible = state == "awakened"
	_description.text = monster.description


func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, 0, BackpackUi.TAB_LUMONARIO,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	var title := BackpackUi.ink_label("Title", "Lumonário", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(100, 12)
	_frame.add_child(title)
	_count_label = BackpackUi.ink_label("CountLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_count_label.position = Vector2(FRAME_SIZE.x - 164, 10)
	_count_label.size = Vector2(150, 10)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_count_label)
	_grid = Control.new()
	_grid.name = "Grid"
	_grid.position = GRID_POS
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_grid)
	var ids := MonsterCatalog.monster_ids()
	for i in ids.size():
		var slot := BackpackUi.make_slot("Lumon_%02d" % (i + 1), SLOT_SIZE)
		slot.position = Vector2((i % COLUMNS) * (SLOT_SIZE.x + SLOT_GAP), (i / COLUMNS) * (SLOT_SIZE.y + SLOT_GAP))
		var icon := TextureRect.new()
		icon.name = "Sprite"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.position = Vector2(2, 2)
		icon.size = SLOT_SIZE - Vector2(4, 4)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		slot.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				select(i))
		_grid.add_child(slot)
	# Ficha a' direita da grade.
	var box := BackpackUi.make_portrait_box("Portrait", Vector2(60, 56))
	box.position = Vector2(CARD_X, 24)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			next_look())
	_frame.add_child(box)
	_portrait = TextureRect.new()
	_portrait.name = "Sprite"
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_portrait.position = Vector2(4, 4)
	_portrait.size = Vector2(52, 48)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_portrait)
	# Ficha em coluna: cada texto empurra o de baixo.
	var card_w := FRAME_SIZE.x - CARD_X - 8
	_card = VBoxContainer.new()
	_card.name = "Card"
	_card.position = Vector2(CARD_X - 2, 83)
	_card.size = Vector2(card_w + 2, 118)
	_card.add_theme_constant_override("separation", 1)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_card)
	_name_label = _label("NameLabel", card_w, UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	_element_label = _label("ElementLabel", card_w, UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
	_element_label.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_element_label.add_theme_constant_override("outline_size", UiTheme.OUTLINE_OVER_WORLD)
	_status_label = _label("StatusLabel", card_w, UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_habitat_label = _label("HabitatLabel", card_w, UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	_description = _label("DescriptionLabel", card_w, UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
	_description.max_lines_visible = 8
	_description.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	var hint := BackpackUi.ink_label("Hint", "Esc: fechar", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	hint.position = Vector2(14, FRAME_SIZE.y - 18)
	hint.size = Vector2(FRAME_SIZE.x - 28, 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(hint)


func _label(label_name: String, width: float, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, "", font_size, color)
	label.custom_minimum_size = Vector2(width, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", -4)
	_card.add_child(label)
	return label
