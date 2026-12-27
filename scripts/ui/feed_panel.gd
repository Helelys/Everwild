extends Control
## "Quem come?" (2026-12-23): abre ao usar uma comida na mochila. Uma linha
## para o jogador (energia) e uma para cada Lumon da equipe (vida, XP e bonus).
## Comer e' de main.gd (eat_item); dar a um Lumon e' de Cooking.feed().

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_WIDTH := 300.0
const ROW := Vector2(276, 32)
const PICTURE := Vector2(30, 30)
const HEADER := 40.0
const PLAYER_ROW := -1

var _inventory: Inventory
var _eat: Callable
var _energy: PlayerEnergy
var _item: StringName = &""
var _frame: Control
var _title: Label
var _message: Label
var _rows: Dictionary = {}


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory) -> void:
	_inventory = inventory


## `eat`: comer do jogador, (item) -> {eaten, message}.
func bind_eating(eat: Callable, energy: PlayerEnergy) -> void:
	_eat = eat
	_energy = energy


func open(item_id: StringName) -> void:
	_item = item_id
	_build()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh()


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return visible


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Linha do Lumon `index` da equipe (PLAYER_ROW = a do jogador).
func get_row(index: int) -> OfferRow:
	return _rows.get(index)


## O jogador come 1 (botao Comer).
func eat() -> Dictionary:
	var result: Dictionary = _eat.call(_item)
	_after(String(result["message"]))
	return result


## Da' 1 ao Lumon `index` da equipe (botao Dar).
func feed(index: int) -> Dictionary:
	var result := Cooking.feed(_inventory, GameState.get_team_member(index), _item)
	_after(String(result["message"]))
	return result


func _after(message: String) -> void:
	_refresh()
	_message.text = message


func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var height := HEADER + ROW.y * (GameState.get_team_size() + 1) + 36.0
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -floorf(height / 2.0)
	_frame.offset_bottom = _frame.offset_top + height
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_WIDTH - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	var icon := TextureRect.new()
	ItemIcon.dress(icon)
	icon.name = "FoodIcon"
	icon.texture = ItemData.icon(_item)
	icon.position = Vector2(12, 10)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(icon)
	_title = _add_label("Title", Rect2(34, 8, 250, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	var effect := _add_label("EffectLabel", Rect2(34, 23, 250, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	effect.text = "Você: energia +%d   Lumon: %s" % [ItemData.energy_amount(_item), Cooking.effect_text(_item)]
	_rows.clear()
	var face := AtlasTexture.new()
	var look := PlayerProfile.look
	face.atlas = load(PlayerLook.sheet_path(look.hair, look.body)) as Texture2D
	face.region = PlayerLook.FACE_RECT
	_add_row(PLAYER_ROW, face, "Comer", eat)
	((_rows[PLAYER_ROW] as Control).get_node("Slot/Icon") as TextureRect).material = look.make_material()
	var team := GameState.get_team()
	for i in team.size():
		_add_row(i, MonsterSelectionScript.portrait_for(team[i].get_monster(), team[i].variant), "Dar", feed.bind(i))
	_message = _add_label("MessageLabel", Rect2(12, height - 30, 276, 10), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	var footer := _add_label("FooterHint", Rect2(12, height - 17, 276, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.text = "E / Esc: fechar"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_row(index: int, picture: Texture2D, button_text: String, action: Callable) -> void:
	# Deferido: comer muda a mochila enquanto o botao ainda esta' respondendo.
	var row := OfferRow.create("Row_%d" % index, picture, PICTURE, ROW, button_text,
		func() -> void: action.call_deferred())
	row.position = Vector2(12, HEADER + ROW.y * _rows.size())
	var icon := row.get_node("Slot/Icon") as TextureRect
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(2, 2)
	# O tamanho minimo antigo (o do retrato) so' sai depois deste quadro.
	icon.set_deferred(&"size", PICTURE - Vector2(4, 4))
	_frame.add_child(row)
	_rows[index] = row


func _add_label(label_name: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, "", font_size, color)
	label.position = rect.position
	label.size = rect.size
	_frame.add_child(label)
	return label


func _refresh() -> void:
	var count := _inventory.get_count(_item)
	_title.text = "%s  x%d" % [ItemData.display_name(_item), count]
	var none := "" if count > 0 else "Acabou."
	var energy := _energy.get_energy()
	(_rows[PLAYER_ROW] as OfferRow).show_offer("Você", "Energia %d/%d" % [energy, _energy.get_max()],
		none if energy < _energy.get_max() else "Sua energia já está cheia.")
	var team := GameState.get_team()
	for i in team.size():
		var member := team[i]
		var detail := "Vida %d/%d" % [member.get_hp(), member.get_max_hp()]
		if member.meal_stat != &"":
			detail += "   %s +%d%% hoje" % [Cooking.STAT_NAMES[member.meal_stat], roundi(member.meal_bonus * 100.0)]
		if GameState.knows_favorite(member.species_id) and CookingConfig.shared().favorite_of(member.species_id) == _item:
			detail += "   Favorito!"
		(_rows[i] as OfferRow).show_offer("%s  Nv. %d" % [member.get_display_name(), member.level], detail,
			none if Cooking.would_help(member, _item) else "Não precisa disso agora.")
