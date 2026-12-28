extends Control
## Quadro dos Lumons (2026-12-28): a' esquerda, os rubis do bau e o companheiro;
## a' direita, as tarefas da fazenda ou as expedicoes, uma vaga por linha. Regras
## em LumonJobs. Abre pelo quadro da fazenda (main.gd); fecha com E/Esc ou no X.

signal closed

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME := Vector2(460, 236)
const LEFT := 12.0
const RUBY := Vector2(112, 26)
const RIGHT := 136.0
const ROW := Vector2(312, 42)
const PICTURE := Vector2(38, 38)
const TOP := 30.0
const TAB := Vector2(92, 16)
const SMALL_BUTTON := Vector2(64, 16)

var _inventory: Inventory
var _frame: Control
var _message: Label
var _trips := false
var _ruby: StringName = &""
var _rubies: Control
var _jobs: Control


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory) -> void:
	_inventory = inventory


func open() -> void:
	_build()
	visible = true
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


func get_row(job: StringName) -> OfferRow:
	return _jobs.get_node_or_null("Job_%s" % job) as OfferRow


# ---------------------------------------------------------------- acoes (os testes chamam direto)

func show_trips(value: bool) -> void:
	_trips = value
	_message.text = ""
	_refresh()


func choose_ruby(id: StringName) -> void:
	_ruby = id
	_message.text = ""
	_refresh()


## Botao principal da linha: entregar o rubi, pegar o que espera ou chamar de volta.
func press(job: StringName) -> Dictionary:
	var result: Dictionary
	if not LumonJobs.stock(job).is_empty():
		result = LumonJobs.collect(job, _inventory)
	elif LumonJobs.is_busy(job):
		result = LumonJobs.recall(job)
	else:
		result = LumonJobs.assign(job, _ruby)
	return _show(result)


func send_again(job: StringName) -> Dictionary:
	return _show(LumonJobs.send_again(job, _inventory))


func toggle_companion() -> void:
	GameState.set_companion_out(not GameState.is_companion_out())
	_refresh()


func _show(result: Dictionary) -> Dictionary:
	if result["performed"]:
		SfxPlayer.play(&"pickup")
	_refresh()
	_message.text = String(result["message"])
	return result


# ---------------------------------------------------------------- montagem

func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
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
	_add_label(_frame, "Title", "Quadro dos Lumons", Rect2(LEFT, 8, 120, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_rubies = _layer("Rubies")
	_jobs = _layer("Jobs")
	_message = _add_label(_frame, "MessageLabel", "", Rect2(RIGHT, FRAME.y - 46, ROW.x, 20), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.set_deferred(&"size", Vector2(ROW.x, 20))
	var footer := _add_label(_frame, "FooterHint", "E / Esc: fechar", Rect2(RIGHT, FRAME.y - 21, ROW.x, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _layer(layer_name: String) -> Control:
	var layer := Control.new()
	layer.name = layer_name
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(layer)
	return layer


func _add_label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	parent.add_child(label)
	label.position = rect.position
	label.size = rect.size
	return label


func _add_button(parent: Control, button_name: String, text: String, rect: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	button.pressed.connect(action)
	parent.add_child(button)
	button.position = rect.position
	button.size = rect.size
	return button


# ---------------------------------------------------------------- conteudo

func _refresh() -> void:
	for layer: Control in [_rubies, _jobs]:
		for child in layer.get_children():
			layer.remove_child(child)
			child.queue_free()
	_show_rubies()
	for tab: bool in [false, true]:
		var button := _add_button(_jobs, "Tab_%s" % ("trips" if tab else "tasks"), "Expedições" if tab else "Ajudantes",
			Rect2(Vector2(RIGHT + (TAB.x + 4) * int(tab), 8), TAB), show_trips.bind(tab))
		button.disabled = tab == _trips
	var jobs := LumonJobs.trips() if _trips else LumonJobs.TASKS
	for index in jobs.size():
		_show_job(jobs[index], TOP + (ROW.y + 4) * index)


func _show_rubies() -> void:
	var souls := GameState.get_soul_inventory()
	if not souls.has_soul(_ruby):
		_ruby = souls.get_monster_ids()[0] if not souls.is_empty() else &""
	_add_label(_rubies, "RubiesLabel", "Rubis no baú", Rect2(LEFT, TOP - 4, RUBY.x, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	if souls.is_empty():
		var none := _add_label(_rubies, "NoRubies", "Nenhum. Vença Lumons selvagens para ganhar rubis.",
			Rect2(LEFT, TOP + 10, RUBY.x, 40), UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.set_deferred(&"size", Vector2(RUBY.x, 40))
	var y := TOP + 8
	for soul in souls.get_souls():
		var card := Button.new()
		card.name = "Ruby_%s" % soul.monster_id
		card.focus_mode = Control.FOCUS_NONE
		for state: String in ["normal", "hover", "pressed"]:
			card.add_theme_stylebox_override(state, UiTheme.paper_card_box(soul.monster_id == _ruby, state != "normal"))
		card.pressed.connect(choose_ruby.bind(soul.monster_id))
		_rubies.add_child(card)
		card.position = Vector2(LEFT, y)
		card.size = RUBY
		_portrait(card, soul.monster_id, soul.variant, Rect2(3, 2, 22, 22))
		_add_label(card, "NameLabel", soul.display_name, Rect2(28, 3, RUBY.x - 30, 10), UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
		_add_label(card, "ElementLabel", soul.get_element_name(), Rect2(28, 13, RUBY.x - 30, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
		y += RUBY.y + 2
	var out := GameState.is_companion_out()
	_add_label(_rubies, "CompanionLabel", "Companheiro na fazenda", Rect2(LEFT, FRAME.y - 40, RUBY.x, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var toggle := _add_button(_rubies, "CompanionButton", "Seguindo você" if out else "Descansando",
		Rect2(LEFT, FRAME.y - 28, RUBY.x, 16), toggle_companion)
	toggle.tooltip_text = "O 1º da equipe anda com você. Água rega, Grama colhe e Pedra quebra pedras junto."


func _portrait(parent: Control, id: StringName, look: int, rect: Rect2) -> void:
	var picture := TextureRect.new()
	picture.name = "Portrait"
	picture.texture = MonsterSelectionScript.portrait_for(MonsterCatalog.get_monster(id), look)
	# Retrato reduzido: filtro suave, como no painel do totem.
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(picture)
	picture.position = rect.position
	picture.size = rect.size


func _show_job(job: StringName, y: float) -> void:
	var stock := LumonJobs.stock(job)
	var busy := LumonJobs.is_busy(job)
	var action := "Enviar"
	if not stock.is_empty():
		action = "Pegar"
	elif busy:
		action = "Chamar"
	var row := OfferRow.create("Job_%s" % job, null, PICTURE, ROW, action, press.bind(job))
	row.position = Vector2(RIGHT, y)
	_jobs.add_child(row)
	var name := LumonJobs.job_name(job)
	var detail := LumonJobs.job_text(job)
	if busy:
		_portrait(row.get_node("Slot") as Control, LumonJobs.worker(job), LumonJobs.look(job), Rect2(Vector2(2, 2), PICTURE - Vector2(4, 4)))
		name += ": " + MonsterCatalog.get_monster(LumonJobs.worker(job)).display_name
		if LumonJobs.is_away(job):
			detail = "Volta amanhã de manhã"
	if not stock.is_empty():
		detail = LumonJobs.describe(stock)
	elif not busy and LumonJobs.is_trip(job):
		detail += " (%s traz mais)" % MonsterData.element_name(LumonWorkConfig.shared().trip(job)["element"])
	row.show_offer(name, detail, "" if busy or not stock.is_empty() else LumonJobs.blocker(job, _ruby))
	row.tooltip_text = detail
	if busy and LumonJobs.is_trip(job) and not LumonJobs.is_away(job):
		_add_button(row, "AgainButton", "De novo", Rect2(Vector2(ROW.x - SMALL_BUTTON.x, 0), SMALL_BUTTON), send_again.bind(job))
		row.button.set_deferred(&"position", Vector2(ROW.x - OfferRow.BUTTON.x, ROW.y - OfferRow.BUTTON.y))
