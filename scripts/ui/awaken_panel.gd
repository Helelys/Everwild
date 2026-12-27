extends Control
## Painel da Iara (2026-12-22): os rubis de alma do jogador; escolher um e
## "Despertar" gasta o rubi e traz o Lumon no nivel da pesquisa, 1 ou mais (para a equipe, ou para a
## reserva com a equipe cheia). Abre depois da conversa com a Iara (main.gd) e
## fecha com E/Esc ou no X. A regra fica em GameState.awaken_soul.

## O painel fechou (main.gd encerra a conversa com a Iara).
signal closed
## Um Lumon despertou (a HUD/aba Lumons se atualizam).
signal awakened(lumon: LumonInstance)

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_SIZE := Vector2(300, 150)
const SLOT_SIZE := Vector2(36, 36)
const SLOT_GAP := 8
const BUTTON_SIZE := Vector2(72, 18)
const EMPTY_TEXT := "Você não tem rubis de alma. Vença Lumons selvagens para achar rubis."

var _frame: Control
var _slots: HBoxContainer
var _info: Label
var _team_label: Label
var _button: Button
var _message: Label
var _selected := 0


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(title: String = "Professora Iara") -> void:
	_build(title)
	visible = true
	_selected = 0
	_message.text = ""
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


func get_info_text() -> String:
	return _info.text if _info != null else ""


func select(index: int) -> void:
	_selected = index
	_refresh()


func get_selected() -> int:
	return _selected


## Desperta o rubi escolhido (botao "Despertar"; usado tambem pelos testes).
func awaken() -> Dictionary:
	var result := GameState.awaken_soul(_selected, VillageProjects.awaken_level())
	if bool(result.get("performed", false)):
		_selected = 0
		SfxPlayer.play(&"soul")
		awakened.emit(result["lumon"])
	if _message != null:
		_message.text = String(result.get("message", ""))
	_refresh()
	return result


func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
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
	_add_label("Title", "%s - Despertar" % title, Rect2(12, 8, 220, 12), UiTheme.FONT_SIZE_TITLE)
	_team_label = _add_label("TeamLabel", "", Rect2(FRAME_SIZE.x - 112, 9, 100, 12), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_slots = HBoxContainer.new()
	_slots.name = "Rubies"
	_slots.add_theme_constant_override("separation", SLOT_GAP)
	var width: float = SoulInventory.CAPACITY * SLOT_SIZE.x + (SoulInventory.CAPACITY - 1) * SLOT_GAP
	_slots.position = Vector2(floor((FRAME_SIZE.x - width) / 2.0), 28)
	_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_slots)
	_info = _add_label("InfoLabel", "", Rect2(12, 72, 190, 34), UiTheme.FONT_SIZE_SMALL)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button = Button.new()
	_button.name = "AwakenButton"
	_button.text = "Despertar"
	_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(_button, UiTheme.FONT_SIZE_SMALL)
	_button.pressed.connect(func() -> void: awaken())
	_frame.add_child(_button)
	_button.position = Vector2(FRAME_SIZE.x - BUTTON_SIZE.x - 12, 80)
	_button.size = BUTTON_SIZE
	_message = _add_label("MessageLabel", "", Rect2(12, FRAME_SIZE.y - 32, 276, 12), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	var footer := _add_label("FooterHint", "E / Esc: fechar", Rect2(12, FRAME_SIZE.y - 18, 276, 10),
		UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Autowrap perde o tamanho antes de entrar na cena: reaplica.
	(func() -> void:
		_info.size = Vector2(190, 34)
		_button.size = BUTTON_SIZE).call_deferred()


func _add_label(label_name: String, text: String, rect: Rect2, font_size: int, color: Color = Palette.HUD_INK) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	label.position = rect.position
	label.size = rect.size
	_frame.add_child(label)
	return label


func _refresh() -> void:
	if _frame == null or not visible:
		return
	for child in _slots.get_children():
		_slots.remove_child(child)
		child.queue_free()
	var souls := GameState.get_soul_inventory().get_souls()
	_selected = clampi(_selected, 0, maxi(souls.size() - 1, 0))
	for index in SoulInventory.CAPACITY:
		var slot := BackpackUi.make_slot("Ruby_%d" % (index + 1), SLOT_SIZE)
		if index < souls.size():
			var soul: SoulData = souls[index]
			slot.set("highlighted", index == _selected)
			var icon := TextureRect.new()
			icon.name = "Sprite"
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			icon.position = Vector2(2, 2)
			icon.size = Vector2(32, 32)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.texture = MonsterSelectionScript.portrait_for(MonsterCatalog.get_monster(soul.monster_id), soul.variant)
			slot.add_child(icon)
			slot.tooltip_text = soul.display_name
			slot.gui_input.connect(func(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					select(index))
		_slots.add_child(slot)
	_team_label.text = "Equipe %d/%d" % [GameState.get_team_size(), GameState.TEAM_SIZE]
	if souls.is_empty():
		_info.text = EMPTY_TEXT
		_button.disabled = true
		return
	var chosen: SoulData = souls[_selected]
	var where := "Ele entra na sua equipe." if GameState.get_team_size() < GameState.TEAM_SIZE \
		else "A equipe está cheia: ele vai para o computador."
	_info.text = "Rubi de %s: desperta no nível %d. O rubi é gasto. %s" % [chosen.display_name, VillageProjects.awaken_level(), where]
	_button.disabled = false
