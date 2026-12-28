extends Control
## Computador dos Lumons (2026-12-22): em cima a equipe (ate' 6), embaixo os
## Lumons guardados (a reserva de GameState, sem limite). E' o unico lugar em
## que da' para trocar a equipe com os guardados: "Guardar", "Levar na equipe"
## e, com a equipe cheia, "Trocar" (o proximo clique na equipe escolhe quem
## fica). "Libertar" (2026-12-28) solta o selecionado para sempre, com
## confirmacao. O mesmo conteudo em todos os computadores (cabana e centro de
## pesquisa). Abre pelo InteractSpot `computer` (main.gd); fecha com E/Esc.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const SoulPanelScript := preload("res://scripts/ui/soul_inventory_panel.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_SIZE := Vector2(300, 274)
const SLOT_SIZE := Vector2(36, 36)
const SLOT_GAP := 8
const COLUMNS := 6
const TEAM_TOP := 26
const STORED_TOP := 78
const STORED_HEIGHT := 120
const INFO_TOP := 204
const BUTTON_SIZE := Vector2(88, 18)
## Espacos vazios mostrados mesmo sem ninguem guardado (3 fileiras).
const MIN_SLOTS := 18

var _frame: Control
var _team_row: HBoxContainer
var _grid: GridContainer
var _team_label: Label
var _stored_label: Label
var _name_label: Label
var _info_label: Label
var _message: Label
var _button: Button
## Selecionado: na equipe (true) ou guardado (false); -1 = ninguem.
var _in_team := true
var _index := -1
## Guardado que espera o clique em quem sai da equipe cheia (-1 = ninguem).
var _swapping := -1
var _release_button: Button
## Lumon a espera de confirmacao para ser libertado (null sem pergunta).
var _releasing: LumonInstance


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


func open() -> void:
	visible = true
	_in_team = true
	_index = -1
	_swapping = -1
	_releasing = null
	_say("")
	_refresh()


func close() -> void:
	_releasing = null
	visible = false


func is_open() -> bool:
	return visible


func get_message_text() -> String:
	return _message.text


func get_button_text() -> String:
	return _button.text


func get_stored_text() -> String:
	return _stored_label.text


## True enquanto espera a escolha de quem sai da equipe cheia.
func is_swapping() -> bool:
	return _swapping >= 0


## Clique num Lumon da equipe. Durante uma troca, e' ele quem fica guardado.
func select_team(index: int) -> bool:
	var member := GameState.get_team_member(index)
	if member == null:
		return false
	_releasing = null
	if _swapping >= 0:
		var incoming := GameState.get_reserve_member(_swapping)
		var stored := _swapping
		_swapping = -1
		if incoming != null and GameState.swap_with_reserve(index, stored):
			_say("%s entrou na equipe e %s ficou guardado." % [incoming.get_display_name(), member.get_display_name()])
	_in_team = true
	_index = index
	_refresh()
	return true


## Clique num Lumon guardado.
func select_stored(index: int) -> bool:
	if GameState.get_reserve_member(index) == null:
		return false
	_swapping = -1
	_releasing = null
	_in_team = false
	_index = index
	_say("")
	_refresh()
	return true


## O botao: guarda quem e' da equipe, leva quem esta' guardado, ou comeca (e
## cancela) a troca quando a equipe esta' cheia.
func use_button() -> bool:
	if _releasing != null:
		return confirm_release()
	if _swapping >= 0:
		_swapping = -1
		_say("")
		_refresh()
		return true
	if _in_team:
		var member := GameState.get_team_member(_index)
		if member == null:
			return false
		if not GameState.move_to_reserve(_index):
			_say("A equipe precisa de pelo menos um Lumon.")
			return false
		_say("%s ficou guardado no computador." % member.get_display_name())
		_index = -1
		_refresh()
		return true
	var stored := GameState.get_reserve_member(_index)
	if stored == null:
		return false
	if GameState.move_to_team(_index):
		_say("%s entrou na equipe." % stored.get_display_name())
		_in_team = true
		_index = GameState.get_team_size() - 1
	else:
		_swapping = _index
		_say("Escolha na equipe quem fica no lugar de %s." % stored.get_display_name())
	_refresh()
	return true


## "Libertar": pergunta antes; com a pergunta aberta, o mesmo botao cancela.
func ask_release() -> bool:
	if _releasing != null:
		_releasing = null
		_refresh()
		return false
	var member := _selected()
	if member == null or _swapping >= 0 or (_in_team and GameState.get_team_size() <= 1):
		return false
	_releasing = member
	_say("")
	_refresh()
	return true


func is_asking_release() -> bool:
	return _releasing != null


func confirm_release() -> bool:
	var member := _releasing
	_releasing = null
	var done := GameState.release_lumon(member)
	if done:
		SfxPlayer.play(&"ui_close")
		_say("%s foi embora, livre." % member.get_display_name())
		_index = -1
	_refresh()
	return done


func _selected() -> LumonInstance:
	return GameState.get_team_member(_index) if _in_team else GameState.get_reserve_member(_index)


# ------------------------------------------------------------------ montagem

func _build() -> void:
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

	var width: float = COLUMNS * SLOT_SIZE.x + (COLUMNS - 1) * SLOT_GAP
	var left: float = floor((FRAME_SIZE.x - width) / 2.0)
	_add_label("Title", "Computador dos Lumons", Rect2(left, 8, 170, 12), UiTheme.FONT_SIZE_TITLE)
	_team_label = _add_label("TeamLabel", "", Rect2(left + width - 80, 10, 80, 12), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_team_row = HBoxContainer.new()
	_team_row.name = "TeamRow"
	_team_row.position = Vector2(left, TEAM_TOP)
	_team_row.add_theme_constant_override("separation", SLOT_GAP)
	_team_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_team_row)
	_stored_label = _add_label("StoredLabel", "", Rect2(left, STORED_TOP - 12, width, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	var scroll := ScrollContainer.new()
	scroll.name = "StoredScroll"
	scroll.position = Vector2(left, STORED_TOP)
	scroll.size = Vector2(width + 12, STORED_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_frame.add_child(scroll)
	_grid = GridContainer.new()
	_grid.name = "StoredGrid"
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", SLOT_GAP)
	_grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(_grid)

	_name_label = _add_label("NameLabel", "", Rect2(left, INFO_TOP, 160, 12), UiTheme.FONT_SIZE_SECTION)
	_info_label = _add_label("InfoLabel", "", Rect2(left, INFO_TOP + 12, 160, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_info_label.add_theme_constant_override("line_spacing", -4)
	_button = Button.new()
	_button.name = "MoveButton"
	_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(_button, UiTheme.FONT_SIZE_SMALL)
	_button.pressed.connect(func() -> void: use_button())
	_frame.add_child(_button)
	_button.position = Vector2(left + width - BUTTON_SIZE.x, INFO_TOP + 2)
	_button.size = BUTTON_SIZE
	_release_button = Button.new()
	_release_button.name = "ReleaseButton"
	_release_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(_release_button, UiTheme.FONT_SIZE_SMALL)
	_release_button.pressed.connect(func() -> void: ask_release())
	_frame.add_child(_release_button)
	_release_button.position = _button.position + Vector2(0, BUTTON_SIZE.y + 3)
	_release_button.size = BUTTON_SIZE
	_message = _add_label("MessageLabel", "", Rect2(left, FRAME_SIZE.y - 26, 200, 10), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(left + width - 140, FRAME_SIZE.y - 18, 140, 10),
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_label(label_name: String, text: String, rect: Rect2, font_size: int, color: Color = Palette.HUD_INK) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	_frame.add_child(label)
	return label


func _say(text: String) -> void:
	_message.text = text


func _refresh() -> void:
	var team := GameState.get_team()
	var stored := GameState.get_reserve()
	_fill(_team_row, team, GameState.TEAM_SIZE, true)
	var slots := maxi(MIN_SLOTS, ceili(stored.size() / float(COLUMNS)) * COLUMNS)
	_fill(_grid, stored, slots, false)
	_team_label.text = "Equipe %d/%d" % [team.size(), GameState.TEAM_SIZE]
	_stored_label.text = "Guardados: %d" % stored.size()
	var member := _selected()
	_button.visible = member != null
	_release_button.visible = member != null and _swapping < 0
	if member == null:
		_name_label.text = "Escolha um Lumon"
		_info_label.text = "Clique em alguém da equipe ou guardado."
		return
	_name_label.text = member.get_display_name()
	_info_label.text = "%s   Nv. %d   HP %d/%d" % [member.get_monster().get_element_name(), member.level,
		member.get_hp(), member.get_max_hp()]
	_release_button.text = "Libertar"
	_release_button.disabled = _in_team and team.size() <= 1
	if _releasing != null:
		_name_label.text = "Libertar %s Nv. %d?" % [member.get_display_name(), member.level]
		var rare := SoulPanelScript.release_question(member).contains("Cuidado")
		_info_label.text = "Ele vai embora para sempre." + ("\nNão aparece na natureza: talvez\nvocê não consiga outro!" if rare else "")
		_button.text = "Sim, libertar"
		_button.disabled = false
		_release_button.text = "Cancelar"
		return
	if _swapping >= 0:
		_button.text = "Cancelar"
	elif _in_team:
		_button.text = "Guardar"
	else:
		_button.text = "Levar na equipe" if team.size() < GameState.TEAM_SIZE else "Trocar"
	_button.disabled = _in_team and team.size() <= 1


func _fill(container: Container, members: Array[LumonInstance], slots: int, in_team: bool) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
	for i in slots:
		var slot := BackpackUi.make_slot("%s_%d" % ["Team" if in_team else "Stored", i + 1], SLOT_SIZE)
		if i < members.size():
			var member := members[i]
			var chosen := in_team == _in_team and i == _index
			slot.set("highlighted", chosen or (in_team and _swapping >= 0))
			slot.add_child(_make_icon(member))
			slot.tooltip_text = "%s Nv. %d  HP %d/%d" % [member.get_display_name(), member.level, member.get_hp(),
				member.get_max_hp()]
			slot.gui_input.connect(_on_slot_input.bind(in_team, i))
		# A roda do mouse em cima de um espaco rola a lista.
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		container.add_child(slot)


func _make_icon(member: LumonInstance) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = "Sprite"
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(2, 2)
	icon.size = SLOT_SIZE - Vector2(4, 4)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = MonsterSelectionScript.portrait_for(member.get_monster(), member.variant)
	icon.modulate = Palette.TEXT_DIM if member.is_fainted() else Color.WHITE
	return icon


func _on_slot_input(event: InputEvent, in_team: bool, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if in_team:
			select_team(index)
		else:
			select_stored(index)
