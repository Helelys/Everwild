extends Control
## Ficha tecnica do Lumon parceiro (2026-12-21), aberta pela aba Lumons
## (scripts/ui/soul_inventory_panel.gd). Mostra retrato, nivel, vida e XP, um
## hexagono com os 6 atributos e a lista de ataques que ele sabe.
##
## Ataques: os ProgressionConfig.max_moves primeiros vao para a batalha; o
## resto fica na reserva. As setas sobem/descem um ataque e clicar em dois
## ataques troca os dois de lugar (assim um da reserva entra na batalha). A
## ordem fica em GameState (swap_monster_moves).

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_SIZE := Vector2(420, 262)
const DIVIDER_Y := 0
const PORTRAIT_BOX := Vector2(88, 90)
const INFO_X := 108
## Hexagono: centro e raio (dentro da coluna da esquerda).
const RADAR_CENTER := Vector2(104, 186)
const RADAR_RADIUS := 40.0
## Lista de ataques (coluna da direita).
const MOVES_X := 214
const MOVES_TOP := 30
const ROW_SIZE := Vector2(194, 22)
const RESERVE_GAP := 12
const ARROW_SIZE := Vector2(14, 10)
## Atributos na ordem do hexagono (a partir do topo, sentido horario).
const STAT_KEYS: Array[StringName] = [&"hp", &"attack", &"sp_attack", &"speed", &"sp_defense", &"defense"]
const STAT_NAMES := {&"hp": "HP", &"attack": "ATK", &"sp_attack": "ATK SP", &"speed": "SPD",
	&"sp_defense": "DEF SP", &"defense": "DEF"}

## A aba pedida pelo jogador (repassada pela aba Lumons).
signal tab_requested(tab: StringName)
## O jogador fechou a ficha (volta para a lista de Lumons).
signal closed

var _frame: Control
var _portrait: TextureRect
var _name_label: Label
var _element_label: Label
var _level_label: Label
var _hp_label: Label
var _xp_label: Label
## Prato favorito ("???" ate' ser descoberto) e o bonus do prato do dia.
var _favorite_label: Label
var _meal_label: Label
var _radar: RadarArt
var _stat_labels: Array[Label] = []
var _rows: Control
var _hint: Label
## Linha marcada para troca (-1 = nenhuma).
var _picked := -1
## Lumon mostrado (2026-12-22: qualquer um da equipe; padrao = o parceiro).
var _member: LumonInstance


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


## Abre a ficha de um Lumon da equipe (sem argumento: o parceiro).
func open(member: LumonInstance = null) -> void:
	_member = member if member != null else GameState.get_lead()
	_picked = -1
	visible = true
	refresh()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


## Nomes dos ataques na ordem da ficha (os max_moves primeiros: batalha).
func get_move_names() -> Array[String]:
	var names: Array[String] = []
	for move_id: StringName in _known():
		names.append(MoveCatalog.move_name(move_id))
	return names


## Lumon mostrado na ficha.
func get_member() -> LumonInstance:
	return _member


func _known() -> Array[StringName]:
	return _member.known_moves() if _member != null else ([] as Array[StringName])


## Quantos ataques vao para a batalha.
func get_battle_slots() -> int:
	return LumonProgression.config().max_moves


## Valores do hexagono (0..1, na ordem de STAT_KEYS).
func get_radar_values() -> PackedFloat32Array:
	return _radar.values if _radar != null else PackedFloat32Array()


## Textos dos atributos ao redor do hexagono ("HP 61", ...).
func get_stat_texts() -> Array[String]:
	var texts: Array[String] = []
	for label in _stat_labels:
		texts.append(label.text)
	return texts


## Sobe o ataque da linha `index` uma posicao.
func move_up(index: int) -> bool:
	return _swap(index, index - 1)


## Desce o ataque da linha `index` uma posicao.
func move_down(index: int) -> bool:
	return _swap(index, index + 1)


## Clique numa linha: a primeira marca, a segunda troca as duas de lugar (ou
## desmarca, se for a mesma).
func pick_row(index: int) -> void:
	if _picked < 0:
		_picked = index
	elif _picked == index:
		_picked = -1
	else:
		var first := _picked
		_picked = -1
		_swap(first, index)
		return
	_rebuild_rows()


## Linha marcada para troca (-1 = nenhuma).
func get_picked_row() -> int:
	return _picked


## Redesenha tudo a partir do GameState.
func refresh() -> void:
	if _member == null:
		_member = GameState.get_lead()
	var monster := _member.get_monster() if _member != null else null
	if monster == null:
		return
	var level := _member.level
	_name_label.text = monster.display_name
	_element_label.text = monster.get_element_name()
	_element_label.add_theme_color_override("font_color",
		MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	_level_label.text = "Nível %d%s" % [level, " (máximo)" if level >= LumonProgression.max_level() else ""]
	_hp_label.text = "Vida %d/%d" % [_member.get_hp(), _member.get_max_hp()]
	_xp_label.text = "XP %d/%d" % [_member.xp, _member.xp_to_next()] \
		if level < LumonProgression.max_level() else "XP no máximo"
	var favorite := CookingConfig.shared().favorite_of(_member.species_id)
	_favorite_label.text = "Adora: %s" % (String(CookingConfig.shared().dish(favorite).get("name", "???")) \
		if GameState.knows_favorite(_member.species_id) else "???")
	_meal_label.text = "%s +%d%% hoje" % [STAT_NAMES[_member.meal_stat], roundi(_member.meal_bonus * 100.0)] \
		if _member.meal_stat != &"" else ""
	var texture: Texture2D = MonsterSelectionScript.portrait_for(monster)
	_portrait.texture = texture
	var tex_size: Vector2 = texture.get_size() if texture != null else Vector2.ZERO
	_portrait.size = tex_size
	_portrait.position = Vector2(floor((PORTRAIT_BOX.x - tex_size.x) / 2.0), PORTRAIT_BOX.y - 5 - tex_size.y)
	_refresh_radar(monster, level)
	_rebuild_rows()


func _swap(index_a: int, index_b: int) -> bool:
	var ok := _member != null and _member.swap_moves(index_a, index_b)
	if ok:
		_rebuild_rows()
	return ok


# ------------------------------------------------------------------ montagem

func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, DIVIDER_Y, BackpackUi.TAB_MONSTERS,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	var title := BackpackUi.ink_label("Title", "Ficha técnica", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(150, 12)
	_frame.add_child(title)
	var back := Button.new()
	back.name = "BackButton"
	back.text = "Voltar"
	UiTheme.style_button(back, UiTheme.FONT_SIZE_SMALL)
	back.position = Vector2(FRAME_SIZE.x - 64, 7)
	back.size = Vector2(48, 14)
	back.pressed.connect(close)
	_frame.add_child(back)
	(func() -> void: back.size = Vector2(48, 14)).call_deferred()

	var box := BackpackUi.make_portrait_box("Portrait", PORTRAIT_BOX)
	box.position = Vector2(12, 26)
	_frame.add_child(box)
	_portrait = TextureRect.new()
	_portrait.name = "Sprite"
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_portrait)

	_name_label = _info("NameLabel", UiTheme.FONT_SIZE_TITLE, 26)
	_element_label = _info("ElementLabel", UiTheme.FONT_SIZE_BODY, 42)
	_element_label.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_element_label.add_theme_constant_override("outline_size", UiTheme.OUTLINE_OVER_WORLD)
	_level_label = _info("LevelLabel", UiTheme.FONT_SIZE_BODY, 58)
	_hp_label = _info("HpLabel", UiTheme.FONT_SIZE_SMALL, 72, Palette.WOOD_SHADE)
	_xp_label = _info("XpLabel", UiTheme.FONT_SIZE_SMALL, 84, Palette.WOOD_SHADE)
	_favorite_label = _info("FavoriteLabel", UiTheme.FONT_SIZE_SMALL, 96, Palette.WOOD_SHADE)
	_meal_label = _info("MealLabel", UiTheme.FONT_SIZE_SMALL, 108, Palette.GOLD_SHADE)

	_radar = RadarArt.new()
	_radar.name = "Radar"
	_radar.position = RADAR_CENTER - Vector2(RADAR_RADIUS, RADAR_RADIUS)
	_radar.size = Vector2(RADAR_RADIUS, RADAR_RADIUS) * 2.0
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_radar)
	for i in STAT_KEYS.size():
		var label := BackpackUi.ink_label("Stat_%s" % STAT_KEYS[i], "", UiTheme.FONT_SIZE_SMALL)
		label.size = Vector2(52, 10)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var point := RADAR_CENTER + _axis(i) * (RADAR_RADIUS + 12.0) + Vector2(_axis(i).x * 12.0, 0)
		label.position = (point - label.size / 2.0).round()
		_frame.add_child(label)
		_stat_labels.append(label)

	var header := BackpackUi.ink_label("MovesTitle", "Ataques", UiTheme.FONT_SIZE_SECTION)
	header.position = Vector2(MOVES_X, 12)
	header.size = Vector2(80, 12)
	_frame.add_child(header)
	_rows = Control.new()
	_rows.name = "MoveRows"
	_rows.position = Vector2(MOVES_X, MOVES_TOP)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_rows)

	_hint = BackpackUi.ink_label("FooterHint",
		"Os %d de cima vão para a batalha. Use as setas ou clique em dois ataques para troca-los." \
		% LumonProgression.config().max_moves, UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	_hint.position = Vector2(14, FRAME_SIZE.y - 18)
	_hint.size = Vector2(FRAME_SIZE.x - 28, 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.clip_text = true
	_frame.add_child(_hint)
	# O tamanho definido antes de entrar na cena se perde: reaplica depois.
	(func() -> void:
		_hint.position = Vector2(14, FRAME_SIZE.y - 18)
		_hint.size = Vector2(FRAME_SIZE.x - 28, 10)).call_deferred()


func _info(node_name: String, font_size: int, y: float, color: Color = Palette.HUD_INK) -> Label:
	var label := BackpackUi.ink_label(node_name, "", font_size, color)
	label.position = Vector2(INFO_X, y)
	label.size = Vector2(MOVES_X - INFO_X - 8, 12)
	_frame.add_child(label)
	return label


## Direcao do eixo `i` do hexagono (o primeiro aponta para cima).
static func _axis(i: int) -> Vector2:
	var angle := -PI / 2.0 + TAU * i / float(STAT_KEYS.size())
	return Vector2(cos(angle), sin(angle))


## Atributo do Lumon no nivel (o mesmo calculo da batalha).
static func stat_value(monster: MonsterData, key: StringName, level: int) -> int:
	if key == &"hp":
		return LumonProgression.max_hp_at(monster, level)
	return LumonProgression.stat_at(int(monster.get("base_" + String(key))), level)


## O hexagono compara com o maior valor base de cada atributo entre todos os
## Lumons, para a forma dizer onde ele e' forte ou fraco.
func _refresh_radar(monster: MonsterData, level: int) -> void:
	var values := PackedFloat32Array()
	for i in STAT_KEYS.size():
		var key := STAT_KEYS[i]
		var best := 1
		for other: MonsterData in MonsterCatalog.get_all():
			best = maxi(best, int(other.get("base_" + String(key))))
		values.append(clampf(float(monster.get("base_" + String(key))) / best, 0.08, 1.0))
		_stat_labels[i].text = "%s %d" % [STAT_NAMES[key], _member.with_meal(key, stat_value(monster, key, level))]
	_radar.values = values
	_radar.fill = MonsterSelectionScript.ELEMENT_COLORS.get(monster.element, Palette.ELEM_NORMAL)
	_radar.queue_redraw()


func _rebuild_rows() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var known := _known()
	var slots := LumonProgression.config().max_moves
	var y := 0.0
	for i in known.size():
		if i == slots:
			var reserve := BackpackUi.ink_label("ReserveLabel", "Reserva", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
			reserve.position = Vector2(2, y)
			reserve.size = Vector2(80, 10)
			_rows.add_child(reserve)
			y += RESERVE_GAP
		_rows.add_child(_make_row(i, known[i], i < slots, known.size(), y))
		y += ROW_SIZE.y + 1


func _make_row(index: int, move_id: StringName, in_battle: bool, total: int, y: float) -> Control:
	var row := RowArt.new()
	row.name = "Move_%d" % (index + 1)
	row.position = Vector2(0, y)
	row.size = ROW_SIZE
	row.in_battle = in_battle
	row.picked = index == _picked
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.gui_input.connect(_on_row_input.bind(index))
	row.tooltip_text = "Clique para trocar de lugar com outro ataque"
	var name_label := BackpackUi.ink_label("NameLabel", MoveCatalog.move_name(move_id), UiTheme.FONT_SIZE_BODY)
	name_label.position = Vector2(5, 1)
	name_label.size = Vector2(150, 11)
	row.add_child(name_label)
	var info := BackpackUi.ink_label("InfoLabel", MoveCatalog.move_summary(move_id), UiTheme.FONT_SIZE_SMALL,
		Palette.WOOD_SHADE)
	info.position = Vector2(5, 11)
	info.size = Vector2(150, 10)
	row.add_child(info)
	var up := ArrowArt.new()
	up.name = "UpButton"
	up.up = true
	up.disabled = index == 0
	up.position = Vector2(ROW_SIZE.x - ARROW_SIZE.x - 3, 1)
	up.size = ARROW_SIZE
	up.tooltip_text = "Subir"
	up.pressed.connect(func() -> void: move_up(index))
	row.add_child(up)
	var down := ArrowArt.new()
	down.name = "DownButton"
	down.up = false
	down.disabled = index >= total - 1
	down.position = Vector2(ROW_SIZE.x - ARROW_SIZE.x - 3, ROW_SIZE.y - ARROW_SIZE.y - 1)
	down.size = ARROW_SIZE
	down.tooltip_text = "Descer"
	down.pressed.connect(func() -> void: move_down(index))
	row.add_child(down)
	return row


func _on_row_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pick_row(index)
		accept_event()


## Hexagono dos atributos: grade em 3 aneis, eixos e a area do Lumon.
class RadarArt:
	extends Control

	var values := PackedFloat32Array()
	var fill: Color = Palette.ELEM_NORMAL

	func _point(i: int, ratio: float) -> Vector2:
		var angle := -PI / 2.0 + TAU * i / 6.0
		return size / 2.0 + Vector2(cos(angle), sin(angle)) * (size.x / 2.0) * ratio

	func _ring(ratio: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		for i in 7:
			points.append(_point(i % 6, ratio))
		return points

	func _draw() -> void:
		draw_colored_polygon(_ring(1.0).slice(0, 6), Palette.HUD_PAPER_LIGHT)
		for ratio: float in [1.0 / 3.0, 2.0 / 3.0, 1.0]:
			draw_polyline(_ring(ratio), Palette.HUD_PAPER_SHADE, 1.0)
		for i in 6:
			draw_line(size / 2.0, _point(i, 1.0), Palette.HUD_PAPER_SHADE, 1.0)
		if values.size() != 6:
			return
		var area := PackedVector2Array()
		for i in 6:
			area.append(_point(i, values[i]))
		draw_colored_polygon(area, fill.lerp(Palette.HUD_PAPER_LIGHT, 0.45))
		area.append(area[0])
		draw_polyline(area, fill.darkened(0.35), 1.0)
		for i in 6:
			draw_rect(Rect2(area[i] - Vector2(1, 1), Vector2(3, 3)), fill.darkened(0.45))


## Linha de um ataque: pergaminho; dourado na batalha, apagado na reserva;
## borda forte quando marcada para troca.
class RowArt:
	extends Control

	var in_battle := true
	var picked := false

	func _draw() -> void:
		var border: Color = Palette.GOLD_SHADE if picked else Palette.HUD_PAPER_SHADE
		draw_rect(Rect2(Vector2.ZERO, size), border)
		var inner := Palette.HUD_PAPER_LIGHT if in_battle else Palette.HUD_PAPER
		var width := 2.0 if picked else 1.0
		draw_rect(Rect2(Vector2(width, width), size - Vector2(width, width) * 2.0), inner)
		if in_battle:
			draw_rect(Rect2(Vector2(width, width), Vector2(2, size.y - width * 2.0)), Palette.GOLD)


## Seta pequena (subir/descer) desenhada, sem depender de glifos da fonte.
class ArrowArt:
	extends Button

	var up := true

	func _ready() -> void:
		flat = true
		text = ""
		focus_mode = Control.FOCUS_NONE
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Palette.INK_DARK)
		var body: Color = Palette.WOOD_DEEP if disabled else (Palette.WOOD_LIGHT if is_hovered() else Palette.WOOD_MID)
		draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), body)
		var mark: Color = Palette.TEXT_DISABLED if disabled else Palette.GOLD_BRIGHT
		var cx := size.x / 2.0
		var top := 2.0
		var bottom := size.y - 2.0
		var tri := PackedVector2Array([Vector2(cx, top), Vector2(cx + 4, bottom), Vector2(cx - 4, bottom)]) if up \
			else PackedVector2Array([Vector2(cx - 4, top), Vector2(cx + 4, top), Vector2(cx, bottom)])
		draw_colored_polygon(tri, mark)
