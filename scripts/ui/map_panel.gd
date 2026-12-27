extends Control
## Mapa do vale (tecla M, 2026-12-24): a folha a' esquerda mostra o vale
## inteiro ou uma regiao de perto; a coluna da direita diz onde o jogador
## esta', o objetivo e o que ha' na regiao apontada. Dados em WorldMap.

signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const FRAME := Vector2(632, 330)
const SHEET_AT := Vector2(12, 26)
const SIDE := Rect2(432, 26, 188, 288)
const LOCKED_NAME := "???"
const VALLEY: StringName = &""

var _regions: RegionManager
## Regiao vista de perto (VALLEY = o vale inteiro).
var _view: StringName = VALLEY
var _hovered: StringName = VALLEY
var _player: Dictionary = {}
var _objective: Dictionary = {}
var _frame: Control
var _sheet: Sheet
var _title: Label
var _here: Label
var _goal: Label
var _region_name: Label
var _region_text: Label
var _back: Button


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(regions: RegionManager) -> void:
	_regions = regions


func open() -> void:
	if _frame == null:
		_build()
	_player = _find_player()
	_objective = WorldMap.objective()
	visible = true
	show_region(VALLEY)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_view() -> StringName:
	return _view


func get_player_place() -> Dictionary:
	return _player


func get_objective() -> Dictionary:
	return _objective


func get_region_text() -> String:
	return _region_text.text


## Mostra uma regiao de perto (VALLEY volta para o vale). A caverna muda a
## cada andar e as regioes desconhecidas nao tem desenho.
func show_region(id: StringName) -> void:
	if id != VALLEY and (not WorldMap.AREAS.has(id) or not WorldMap.is_known(id)):
		return
	_view = id
	_hovered = VALLEY
	_back.visible = id != VALLEY
	_title.text = "Mapa do vale" if id == VALLEY else WorldMap.region_name(id)
	_sheet.set_view(id, _player, _objective, _people(id))
	_refresh_side()


func hover_region(id: StringName) -> void:
	if id == _hovered:
		return
	_hovered = id
	_sheet.set_hovered(id)
	_refresh_side()


# ------------------------------------------------------------------- montagem

func _build() -> void:
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME.x * 0.5
	_frame.offset_right = FRAME.x * 0.5
	_frame.offset_top = -FRAME.y * 0.5 + 6
	_frame.offset_bottom = FRAME.y * 0.5 + 6
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (M)"
	close_button.position = Vector2(FRAME.x - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	_title = _add_label("Title", Rect2(12, 9, 300, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_sheet = Sheet.new()
	_sheet.name = "Sheet"
	_sheet.position = SHEET_AT
	_sheet.size = WorldMap.SHEET
	_sheet.region_hovered.connect(hover_region)
	_sheet.region_pressed.connect(show_region)
	_frame.add_child(_sheet)
	_add_label("HereTitle", Rect2(SIDE.position, Vector2(SIDE.size.x, 10)), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID).text = "VOCÊ ESTÁ EM"
	_here = _add_label("HereLabel", Rect2(SIDE.position + Vector2(0, 11), Vector2(SIDE.size.x, 24)), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK, true)
	_add_label("GoalTitle", Rect2(SIDE.position + Vector2(0, 42), Vector2(SIDE.size.x, 10)), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID).text = "OBJETIVO"
	_goal = _add_label("GoalLabel", Rect2(SIDE.position + Vector2(0, 53), Vector2(SIDE.size.x, 46)), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK, true)
	_region_name = _add_label("RegionName", Rect2(SIDE.position + Vector2(0, 108), Vector2(SIDE.size.x, 12)), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_region_text = _add_label("RegionText", Rect2(SIDE.position + Vector2(0, 124), Vector2(SIDE.size.x, 132)), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE, true)
	_back = Button.new()
	_back.name = "BackButton"
	_back.text = "Ver o vale"
	_back.focus_mode = Control.FOCUS_NONE
	_back.position = SIDE.position + Vector2(0, 254)
	_back.size = Vector2(80, 18)
	UiTheme.style_button(_back)
	_back.pressed.connect(show_region.bind(VALLEY))
	_frame.add_child(_back)
	var footer := _add_label("FooterHint", Rect2(SIDE.position + Vector2(0, 278), Vector2(SIDE.size.x, 10)), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.text = "M / Esc: fechar"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_label(label_name: String, rect: Rect2, font_size: int, color: Color, wrap := false) -> Label:
	var label := BackpackUi.ink_label(label_name, "", font_size, color)
	# O tamanho vem depois de entrar na tela: so' ali vale a fonte do tema.
	_frame.add_child(label)
	label.position = rect.position
	label.size = rect.size
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.set_deferred(&"size", rect.size)
	return label


# ------------------------------------------------------------------- conteudo

func _refresh_side() -> void:
	_here.text = _here_text()
	var goal := (FifthQuest.quest_text() if MainQuest.is_done() else MainQuest.quest_text()) if GameState.is_selection_confirmed() else "Fale com a Professora Iara no Centro de Pesquisa, na vila."
	_goal.text = goal if not goal.is_empty() else "Nada pendente. Aproveite o vale!"
	var id := _hovered if _hovered != VALLEY else _view
	if id == VALLEY:
		_region_name.text = ""
		_region_text.text = "Passe o mouse numa região para saber o que há nela e clique para ver de perto."
		return
	if not WorldMap.is_known(id):
		_region_name.text = LOCKED_NAME
		_region_text.text = "Você ainda não descobriu este lugar."
		return
	_region_name.text = WorldMap.region_name(id)
	var lines: Array[String] = []
	var levels := WorldMap.levels(id)
	if levels != Vector2i.ZERO:
		lines.append("Lumons selvagens: nível %d a %d" % [levels.x, levels.y])
	if id == RegionCatalog.CAVE_ID and GameState.get_cave_best_floor() > 0:
		lines.append("Andar mais alto: %d" % GameState.get_cave_best_floor())
	var names: Array[String] = []
	for place in WorldMap.places(id):
		if not place.has("exit"):
			names.append(place["name"])
	if not names.is_empty():
		lines.append("Lugares: %s" % ", ".join(names))
	_region_text.text = "\n".join(lines)


func _here_text() -> String:
	if _player.is_empty():
		return LOCKED_NAME
	var text := WorldMap.region_name(_player["region"])
	var inside: StringName = _player["inside"]
	if inside == RegionCatalog.CAVE_ID:
		return "%s, andar %d" % [WorldMap.region_name(inside), GameState.get_cave_floor()]
	return text if inside == &"" else "%s (%s)" % [WorldMap.region_name(inside), text]


func _find_player() -> Dictionary:
	if _regions == null or _regions.get_player() == null or _regions.get_current_instance() == null:
		return {}
	var at := _regions.get_player().global_position - _regions.get_current_instance().global_position
	return WorldMap.locate(_regions.get_current_region_id(), at)


## Quem esta' por perto: so' a regiao em que o jogador esta' tem gente andando.
func _people(id: StringName) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if id == VALLEY or _regions == null or id != _regions.get_current_region_id():
		return list
	var instance := _regions.get_current_instance()
	for node in get_tree().get_nodes_in_group(Npc.GROUP):
		var npc := node as Npc
		if npc != null and instance.is_ancestor_of(npc) and npc.is_visible_in_tree():
			list.append({"name": npc.npc_name.get_slice(" ", npc.npc_name.get_slice_count(" ") - 1),
				"at": npc.global_position - instance.global_position})
	return list


# ---------------------------------------------------------------------- folha

## O desenho: fotos das regioes, caminhos, lugares e marcadores.
class Sheet:
	extends Control

	signal region_hovered(id: StringName)
	signal region_pressed(id: StringName)

	const NAME_SIZE := 7
	const BLINK := 0.45

	var _view: StringName = VALLEY
	var _hovered: StringName = VALLEY
	var _player: Dictionary = {}
	var _objective: Dictionary = {}
	var _people: Array[Dictionary] = []
	var _time := 0.0
	## Plaquinhas ja' desenhadas nesta passada.
	var _plates: Array[Rect2] = []
	## Fotos em uso: sem guardar, a textura e' solta antes de aparecer.
	var _pictures: Dictionary[String, Texture2D] = {}

	func _ready() -> void:
		clip_contents = true
		mouse_exited.connect(func() -> void: region_hovered.emit(VALLEY))

	func set_view(id: StringName, player: Dictionary, objective: Dictionary, people: Array[Dictionary]) -> void:
		_view = id
		_hovered = VALLEY
		_player = player
		_objective = objective
		_people = people
		queue_redraw()

	func set_hovered(id: StringName) -> void:
		_hovered = id
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		var before := int(_time / BLINK)
		_time += delta
		if int(_time / BLINK) != before:
			queue_redraw()

	func region_at(at: Vector2) -> StringName:
		if _view != VALLEY:
			return VALLEY
		for id: StringName in WorldMap.AREAS:
			if WorldMap.valley_rect(id).has_point(at):
				return id
		return RegionCatalog.CAVE_ID if WorldMap.CAVE_RECT.has_point(at) else VALLEY

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			region_hovered.emit(region_at((event as InputEventMouseMotion).position))
		elif event is InputEventMouseButton:
			var click := event as InputEventMouseButton
			if click.pressed and click.button_index == MOUSE_BUTTON_LEFT and _view == VALLEY:
				var id := region_at(click.position)
				if id != VALLEY:
					region_pressed.emit(id)

	func _draw() -> void:
		_plates.clear()
		draw_rect(Rect2(Vector2.ZERO, size), Palette.HUD_PAPER_SHADE)
		if _view == VALLEY:
			_draw_valley()
		else:
			_draw_detail()

	func _picture(path: String) -> Texture2D:
		if not _pictures.has(path):
			_pictures[path] = load(path)
		return _pictures[path]

	func _draw_valley() -> void:
		for road in WorldMap.ROADS:
			for i in road.size() - 1:
				draw_dashed_line(road[i], road[i + 1], Palette.WOOD_SHADE, 2.0, 4.0)
		for id: StringName in WorldMap.AREAS:
			var rect := WorldMap.valley_rect(id)
			_frame(rect, id == _hovered)
			if WorldMap.is_known(id):
				draw_texture_rect(_picture(WorldMap.PICTURE_SMALL % id), rect, false)
				_plate(rect.position + Vector2(rect.size.x * 0.5, rect.size.y - 2), WorldMap.region_name(id), true)
			else:
				draw_rect(rect, Palette.WOOD_MID)
				_plate(rect.get_center() + Vector2(0, 5), LOCKED_NAME, true)
		var cave := WorldMap.CAVE_RECT
		_frame(cave, _hovered == RegionCatalog.CAVE_ID)
		draw_rect(cave, Palette.ROCK_DARK)
		draw_circle(cave.get_center() + Vector2(0, -2), 10, Palette.INK_DARK)
		draw_rect(Rect2(cave.get_center() + Vector2(-10, -2), Vector2(20, 10)), Palette.INK_DARK)
		_plate(cave.position + Vector2(cave.size.x * 0.5, cave.size.y - 1), "Caverna", true)
		_draw_markers()

	func _draw_detail() -> void:
		var rect := WorldMap.detail_rect(_view)
		_frame(rect, false)
		draw_texture_rect(_picture(WorldMap.PICTURE % _view), rect, false)
		for place in WorldMap.places(_view):
			var at := WorldMap.to_sheet(_view, place["at"], rect)
			if not place.has("exit"):
				_dot(at, Palette.GOLD)
			_plate(at + Vector2(0, 13), place["name"], not place.has("exit"))
		for person in _people:
			var at := WorldMap.to_sheet(_view, person["at"], rect)
			_dot(at, Palette.FLOWER_PINK)
			_plate(at + Vector2(0, -4), person["name"], false, true)
		_draw_markers()

	## Ponto de um marcador na vista atual (INF = nao aparece nela).
	func marker_at(place: Dictionary) -> Vector2:
		if place.is_empty() or (_view != VALLEY and place["region"] != _view):
			return Vector2.INF
		if _view == VALLEY and place.get("inside", &"") == RegionCatalog.CAVE_ID:
			return WorldMap.CAVE_RECT.get_center()
		var rect := WorldMap.valley_rect(place["region"]) if _view == VALLEY else WorldMap.detail_rect(_view)
		return WorldMap.to_sheet(place["region"], place["at"], rect)

	func _draw_markers() -> void:
		var lift := 1.0 if int(_time / BLINK) % 2 == 0 else 0.0
		var goal := marker_at(_objective)
		if goal != Vector2.INF:
			_pin(goal - Vector2(0, lift), Palette.GOLD_BRIGHT, "!")
		var here := marker_at(_player)
		if here != Vector2.INF:
			_pin(here - Vector2(0, 1.0 - lift), Palette.RUBY_BODY, "")

	## Alfinete com a ponta em `at`.
	func _pin(at: Vector2, color: Color, mark: String) -> void:
		var tip := Vector2(clampf(at.x, 8, size.x - 8), clampf(at.y, 18, size.y - 2)).round()
		for step: Array in [[2.0, Palette.INK_DARK], [0.0, color]]:
			var grow: float = step[0]
			draw_colored_polygon(PackedVector2Array([tip + Vector2(0, grow * 0.5), tip + Vector2(-4 - grow * 0.5, -7),
				tip + Vector2(4 + grow * 0.5, -7)]), step[1])
			draw_circle(tip + Vector2(0, -10), 5.0 + grow * 0.5, step[1])
		if mark.is_empty():
			draw_circle(tip + Vector2(0, -10), 2.0, Palette.HUD_PAPER_LIGHT)
		else:
			draw_rect(Rect2(tip + Vector2(-1, -14), Vector2(2, 5)), Palette.INK_DARK)
			draw_rect(Rect2(tip + Vector2(-1, -8), Vector2(2, 2)), Palette.INK_DARK)

	func _dot(at: Vector2, color: Color) -> void:
		draw_circle(at, 3.0, Palette.INK_DARK)
		draw_circle(at, 2.0, color)

	func _frame(rect: Rect2, bright: bool) -> void:
		draw_rect(rect.grow(2), Palette.GOLD_BRIGHT if bright else Palette.INK_DARK)
		draw_rect(rect.grow(1), Palette.INK_DARK if bright else Palette.WOOD_MID)

	## Nome numa plaquinha, com a base no meio em `at`, sem sair da folha.
	func _plate(at: Vector2, text: String, paper: bool, dodge := false) -> void:
		var font := get_theme_default_font()
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
		var left := clampf(at.x - width * 0.5, 4, size.x - width - 4)
		var base := clampf(at.y, 10, size.y - 3)
		var box := Rect2(Vector2(left - 3, base - 9), Vector2(width + 6, 10)).abs()
		box.position = box.position.round()
		# Nomes de gente sobem ate' achar um vao entre os outros.
		while dodge and box.position.y > 10 and _plates.any(func(other: Rect2) -> bool: return other.intersects(box)):
			box.position.y -= 1
		_plates.append(box)
		draw_rect(box, Palette.HUD_PAPER if paper else Color(Palette.INK_DARK, 0.75))
		draw_string(font, Vector2(box.position.x + 3, box.end.y - 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE,
			Palette.HUD_INK if paper else Palette.TEXT_LIGHT)
