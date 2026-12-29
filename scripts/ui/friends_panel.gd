extends Control
## Painel de amizades (2026-12-27), tecla K: a' esquerda os jovens da vila; a'
## direita o retrato, os coracoes (um por nivel), o que falta para a proxima
## cena, os presentes da semana e os gostos ja' descobertos. So' leitura.

signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const FRAME := Vector2(452, 250)
const TAB := Vector2(120, 21)
const DETAIL_X := 144.0
const DETAIL_WIDTH := 296.0
const PORTRAIT_BORDER := 5.0
const TEXT_X := 140.0
const SLOT := Vector2(20, 20)
const UNKNOWN := "???"
const NOT_MET := "Vocês ainda não se conhecem. Procure pela vila e converse."
const STORY_SOON := "Esta história continua em breve."
const ALL_LIVED := "Vocês viveram a história toda."
const TASTES := {&"loved": "Adora", &"liked": "Gosta", &"hated": "Detesta"}
const BONDS := {&"": "", &"amizade": "Amizade para a vida toda", &"romance": "Namoro"}

var _selected: StringName = &""
var _day := 1
var _frame: Control
var _tabs: Dictionary[StringName, Button] = {}
var _detail: Control


## Fileira de coracoes: cheios ate' o nivel, o seguinte pela metade que ja' tem.
class Hearts extends Control:
	const HEART := ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"]
	const STEP := 13.0
	const PIXEL := 1.5
	var level := 0
	var partial := 0.0
	var total := 10
	var full := Palette.FLOWER_PINK
	var empty := Palette.HUD_PAPER_SHADE

	func _draw() -> void:
		for index in total:
			var filled := 1.0 if index < level else partial if index == level else 0.0
			for y in HEART.size():
				for x in HEART[y].length():
					if HEART[y][x] == "1":
						var color := full if x < roundi(filled * HEART[y].length()) else empty
						draw_rect(Rect2(index * STEP + x * PIXEL, y * PIXEL, PIXEL, PIXEL), color)


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(day: int) -> void:
	_day = day
	_build()
	visible = true
	select(_selected if Friendship.has(_selected) else Friendship.ids()[0])


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_selected() -> StringName:
	return _selected


func select(id: StringName) -> void:
	_selected = id
	_refresh()


## O que falta para a amizade andar (linha embaixo dos coracoes).
static func next_step(id: StringName, day: int = 1) -> String:
	var gates := FriendshipConfig.shared().scene_levels
	var lived := Friendship.scenes_lived(id)
	if lived >= gates.size():
		return couple_step(id, day) if Couple.is_partner(id) else ALL_LIVED
	if not Friendship.is_waiting(id):
		return "Próxima cena no nível %d." % gates[lived]
	var scene := Friendship.next_scene(id)
	return STORY_SOON if scene.is_empty() else "Cena \"%s\": converse com %s. %s" % [scene["title"], YouthYard.data_of(id).npc_name, scene["hint"]]


## Encontro da semana e proxima visita de quem o jogador namora.
static func couple_step(id: StringName, day: int) -> String:
	var date := "Vocês já saíram nesta semana."
	if not Couple.dated_this_week(id, day):
		var dates := YouthYard.data_of(id).dates
		date = "Convide para sair: das %s às %s." % [DayClock.format_minute(dates[0]["from"]), DayClock.format_minute(dates[-1]["to"])]
	var ahead := Couple.next_visit(id, day) - day
	var visit: String = {0: "Visita a fazenda hoje de manhã.", 1: "Visita a fazenda amanhã de manhã."}.get(ahead, "Visita a fazenda daqui a %d dias." % ahead)
	return "%s\n%s" % [date, visit]


# ------------------------------------------------------------------- montagem

func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
		_detail = null
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME.x * 0.5
	_frame.offset_right = FRAME.x * 0.5
	_frame.offset_top = -FRAME.y * 0.5
	_frame.offset_bottom = FRAME.y * 0.5
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME.x - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	_label(_frame, "Title", "Amizades", Rect2(12, 8, 180, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_tabs.clear()
	for id in Friendship.ids():
		_add_tab(id)
	var footer := _label(_frame, "FooterHint", "K / Esc: fechar", Rect2(FRAME.x - 104, FRAME.y - 18, 90, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_tab(id: StringName) -> void:
	var tab := Button.new()
	tab.name = "Tab_%s" % id
	tab.focus_mode = Control.FOCUS_NONE
	tab.position = Vector2(12, 28 + (TAB.y + 4) * _tabs.size())
	tab.size = TAB
	tab.pressed.connect(select.bind(id))
	_frame.add_child(tab)
	var met := GameState.has_met(id)
	_label(tab, "NameLabel", YouthYard.data_of(id).npc_name if met else UNKNOWN, Rect2(8, 5, 70, 12), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	if met:
		var level := _label(tab, "LevelLabel", "Nv %d%s" % [Friendship.level(id), "" if Friendship.next_scene(id).is_empty() else " !"],
			Rect2(TAB.x - 46, 6, 40, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
		level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tabs[id] = tab


func _label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	# O tamanho vem depois de entrar na tela: so' ali vale a fonte do tema.
	parent.add_child(label)
	label.position = rect.position
	label.size = rect.size
	return label


func _text(label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> void:
	var label := _label(_detail, label_name, text, rect, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_deferred(&"size", rect.size)


# ------------------------------------------------------------------- conteudo

func _refresh() -> void:
	for id in _tabs:
		for state: String in ["normal", "hover", "pressed"]:
			_tabs[id].add_theme_stylebox_override(state, UiTheme.paper_card_box(id == _selected, state != "normal"))
	if _detail != null:
		_frame.remove_child(_detail)
		_detail.queue_free()
	_detail = Control.new()
	_detail.name = "Detail"
	_detail.position = Vector2(DETAIL_X, 28)
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_detail)
	var data := YouthYard.data_of(_selected)
	var met := GameState.has_met(_selected)
	_add_portrait(data.npc_name, met)
	var width := DETAIL_WIDTH - TEXT_X
	_label(_detail, "NameLabel", data.npc_name if met else UNKNOWN, Rect2(TEXT_X, 0, width, 14), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	if not met:
		_text("StepLabel", NOT_MET, Rect2(TEXT_X, 20, width, 50), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
		return
	var bond := Friendship.bond(_selected)
	_label(_detail, "LevelLabel", "Nível %d de %d" % [Friendship.level(_selected), FriendshipConfig.shared().max_level] if bond == &"" else BONDS[bond],
		Rect2(TEXT_X, 17, width, 12), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	var hearts := Hearts.new()
	hearts.name = "Hearts"
	hearts.position = Vector2(TEXT_X, 32)
	hearts.level = Friendship.level(_selected)
	hearts.partial = Friendship.level_progress(_selected) if not Friendship.is_waiting(_selected) else 0.0
	hearts.total = FriendshipConfig.shared().max_level
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_child(hearts)
	_text("StepLabel", next_step(_selected, _day), Rect2(TEXT_X, 48, width, 64), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	_label(_detail, "TalkLabel", "Conversa de hoje: %s" % ("feita" if Friendship.talked_today(_selected, _day) else "falta"),
		Rect2(TEXT_X, 118, width, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_label(_detail, "GiftLabel", "Presentes na semana: %d de %d" % [Friendship.gifts_this_week(_selected, _day), FriendshipConfig.shared().gifts_per_week],
		Rect2(TEXT_X, 131, width, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_label(_detail, "ChallengeLabel", "Desafio da semana: %s" % challenge_state(_selected, _day),
		Rect2(TEXT_X, 144, width, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_add_tastes()


static func challenge_state(id: StringName, day: int) -> String:
	if not FriendChallenge.fought_this_week(id, day):
		return "falta"
	return "vencido" if FriendChallenge.won_this_week(id, day) else "perdido"


func _add_portrait(npc_name: String, met: bool) -> void:
	var frame := BackpackUi.FrameArt.new()
	frame.name = "PortraitFrame"
	frame.divider_y = -1
	frame.size = Portraits.SIZE + Vector2.ONE * PORTRAIT_BORDER * 2.0
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_child(frame)
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = Portraits.of(npc_name)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.position = Vector2.ONE * PORTRAIT_BORDER
	portrait.size = Portraits.SIZE
	# Quem ainda nao se conhece e' so' uma silhueta.
	portrait.modulate = Color.WHITE if met else Palette.INK_DARK
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(portrait)


## Gostos descobertos dando presentes: adora, gosta e detesta.
func _add_tastes() -> void:
	var known := Friendship.known_tastes(_selected)
	var x := 0.0
	for taste: StringName in TASTES:
		_label(_detail, "Taste_%s" % taste, TASTES[taste], Rect2(x, 160, 90, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
		var items := known.keys().filter(func(item: String) -> bool: return StringName(str(known[item])) == taste)
		if items.is_empty():
			_label(_detail, "Unknown_%s" % taste, "?", Rect2(x, 174, 20, 12), UiTheme.FONT_SIZE_BODY, Palette.WOOD_MID)
		for index in mini(items.size(), 4):
			var slot := BackpackUi.make_slot("Item_%s" % items[index], SLOT)
			slot.position = Vector2(x + index * (SLOT.x + 2.0), 172)
			slot.tooltip_text = ItemData.display_name(StringName(items[index]))
			_detail.add_child(slot)
			var icon := TextureRect.new()
			icon.name = "Icon"
			ItemIcon.dress(icon)
			icon.texture = ItemData.icon(StringName(items[index]))
			icon.position = Vector2(2, 2)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(icon)
		x += 100.0
