class_name OptionsMenu
extends Control
## Tela de opcoes: abas Video / Audio / Jogo montadas a partir de
## GameSettings.OPTIONS. Cada linha tem o nome da opcao e o controle:
##   escolha e liga/desliga  botao "<  valor  >" (clique ou Enter avanca,
##                           esquerda/direita trocam para tras/frente);
##   porcentagem             controle deslizante em passos de 10%.
## "Restaurar padroes" volta tudo ao padrao; "Voltar" ou Esc fecham (closed).
## Toda mudanca vai direto para o autoload Settings, que aplica e salva.
## Sem cores literais: tudo vem de Palette/UiTheme.

signal closed

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Palette := preload("res://scripts/art/palette.gd")

const PANEL_SIZE := Vector2(400, 236)
const ROW_HEIGHT := 18.0
const VALUE_WIDTH := 150.0
const SLIDER_WIDTH := 112.0
const PERCENT_WIDTH := 30.0
const TAB_SIZE := Vector2(74, 18)
const FOOTER_BUTTON_SIZE := Vector2(116, 20)
const SEPARATION := 6
const ROW_SEPARATION := 3
const PERCENT_STEP := 10.0
const PERCENT_SCALE := 100.0
const SLIDER_TRACK_MARGIN := 2.0
const GRABBER_SIZE := Vector2i(6, 10)
const SECTIONS: Array[String] = ["video", "audio", "game"]

var _settings: GameSettings
var _section: String = "video"
var _tabs: Dictionary = {}
var _rows: VBoxContainer
var _controls: Dictionary = {}
var _reset: Button
var _back: Button


func _ready() -> void:
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_settings = GameSettings.instance(self)
	_build()
	_show_section(_section)


## Abre na aba de video (ou na aba dada) com o foco na primeira opcao.
func open(section: String = "video") -> void:
	visible = true
	_show_section(section)
	_focus_first()


func get_section() -> String:
	return _section


## Controle da linha da opcao (Button ou HSlider), para testes e foco.
func get_control(key: StringName) -> Control:
	return _controls.get(key) as Control


# ------------------------------------------------------------ montagem

func _build() -> void:
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.custom_minimum_size = PANEL_SIZE
	var box := UiTheme.panel_stylebox()
	if box != null:
		box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.name = "Layout"
	layout.add_theme_constant_override("separation", SEPARATION)
	margin.add_child(layout)

	var title := Label.new()
	title.name = "Title"
	title.text = "Opções"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.label_settings = UiTheme.label_settings(UiTheme.ROLE_TITLE)
	layout.add_child(title)

	var tabs := HBoxContainer.new()
	tabs.name = "Tabs"
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", SEPARATION)
	layout.add_child(tabs)
	for section in SECTIONS:
		var tab := Button.new()
		tab.name = "Tab_" + section
		tab.text = GameSettings.SECTION_LABELS[section]
		_style_button(tab, TAB_SIZE)
		tab.pressed.connect(func() -> void:
			_show_section(section)
			tab.grab_focus())
		tabs.add_child(tab)
		_tabs[section] = tab

	var line := ColorRect.new()
	line.color = Palette.UI_FRAME_LIGHT
	line.custom_minimum_size = Vector2(0, 1)
	layout.add_child(line)

	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", ROW_SEPARATION)
	layout.add_child(_rows)

	var footer := HBoxContainer.new()
	footer.name = "Footer"
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", SEPARATION * 2)
	layout.add_child(footer)
	_reset = Button.new()
	_reset.name = "ResetButton"
	_reset.text = "Restaurar padrões"
	_style_button(_reset, FOOTER_BUTTON_SIZE)
	_reset.pressed.connect(_on_reset_pressed)
	footer.add_child(_reset)
	_back = Button.new()
	_back.name = "BackButton"
	_back.text = "Voltar"
	_style_button(_back, FOOTER_BUTTON_SIZE)
	_back.pressed.connect(close)
	footer.add_child(_back)


func _show_section(section: String) -> void:
	_section = section
	for key: String in _tabs:
		var tab: Button = _tabs[key]
		tab.add_theme_color_override("font_color", Palette.TEXT_GOLD if key == section else Palette.TEXT_LIGHT)
		tab.add_theme_stylebox_override("normal", UiTheme.make_button_box(
			Palette.BUTTON_HOVER if key == section else Palette.BUTTON_NORMAL))
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_controls.clear()
	if _settings == null:
		var missing := Label.new()
		missing.text = "Opções indisponíveis (autoload Settings ausente)."
		missing.label_settings = UiTheme.label_settings(UiTheme.ROLE_BODY)
		_rows.add_child(missing)
		return
	for key: StringName in _settings.keys_in(section):
		_rows.add_child(_make_row(key))
	_link_focus()


func _make_row(key: StringName) -> HBoxContainer:
	var entry := _settings.option(key)
	var row := HBoxContainer.new()
	row.name = "Row_" + String(key)
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	row.add_theme_constant_override("separation", SEPARATION)
	var label := Label.new()
	label.name = "Label"
	label.text = String(entry["label"])
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.label_settings = UiTheme.label_settings(UiTheme.ROLE_BODY)
	row.add_child(label)
	if String(entry["type"]) == "percent":
		var slider := HSlider.new()
		slider.name = "Slider"
		slider.min_value = 0.0
		slider.max_value = PERCENT_SCALE
		slider.step = PERCENT_STEP
		slider.custom_minimum_size = Vector2(SLIDER_WIDTH, ROW_HEIGHT)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_style_slider(slider)
		slider.set_value_no_signal(roundf(float(_settings.get_value(key)) * PERCENT_SCALE))
		var value := Label.new()
		value.name = "Value"
		value.custom_minimum_size = Vector2(PERCENT_WIDTH, 0)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.label_settings = UiTheme.label_settings(UiTheme.ROLE_BODY)
		value.text = _settings.value_label(key)
		slider.value_changed.connect(func(v: float) -> void:
			_settings.set_value(key, v / PERCENT_SCALE)
			value.text = _settings.value_label(key))
		slider.mouse_entered.connect(slider.grab_focus)
		row.add_child(slider)
		row.add_child(value)
		_controls[key] = slider
	else:
		var button := Button.new()
		button.name = "Value"
		_style_button(button, Vector2(VALUE_WIDTH, ROW_HEIGHT))
		button.text = _choice_text(key)
		button.pressed.connect(_cycle.bind(key, 1))
		button.gui_input.connect(func(event: InputEvent) -> void:
			if event.is_action_pressed(&"ui_left"):
				_cycle(key, -1)
				button.accept_event()
			elif event.is_action_pressed(&"ui_right"):
				_cycle(key, 1)
				button.accept_event())
		row.add_child(button)
		_controls[key] = button
	return row


func _choice_text(key: StringName) -> String:
	return "<  %s  >" % _settings.value_label(key)


func _cycle(key: StringName, step: int) -> void:
	_settings.cycle(key, step)
	var button := _controls.get(key) as Button
	if button != null:
		button.text = _choice_text(key)


## Foco em coluna: abas -> opcoes -> rodape, com volta no fim.
func _link_focus() -> void:
	var column: Array[Control] = [_tabs[_section]]
	for key: StringName in _settings.keys_in(_section):
		column.append(_controls[key])
	column.append(_reset)
	for i in column.size():
		var previous: Control = column[(i - 1 + column.size()) % column.size()]
		var next: Control = column[(i + 1) % column.size()]
		column[i].focus_neighbor_top = column[i].get_path_to(previous)
		column[i].focus_neighbor_bottom = column[i].get_path_to(next)
	_back.focus_neighbor_top = _back.get_path_to(column[column.size() - 2])
	_back.focus_neighbor_bottom = _back.get_path_to(column[0])
	# Abas: esquerda/direita andam entre elas.
	for i in SECTIONS.size():
		var tab: Button = _tabs[SECTIONS[i]]
		tab.focus_neighbor_left = tab.get_path_to(_tabs[SECTIONS[posmod(i - 1, SECTIONS.size())]])
		tab.focus_neighbor_right = tab.get_path_to(_tabs[SECTIONS[posmod(i + 1, SECTIONS.size())]])


func _focus_first() -> void:
	if _settings == null:
		_back.grab_focus()
		return
	var keys := _settings.keys_in(_section)
	if keys.is_empty():
		_back.grab_focus()
	else:
		(_controls[keys[0]] as Control).grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _on_reset_pressed() -> void:
	if _settings == null:
		return
	_settings.reset_defaults()
	_show_section(_section)
	_reset.grab_focus()


# ------------------------------------------------------------ estilo

func _style_button(button: Button, size: Vector2) -> void:
	UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
	button.custom_minimum_size = size
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("focus", UiTheme.make_button_box(Palette.BUTTON_HOVER))
	button.add_theme_color_override("font_focus_color", Palette.TEXT_GOLD)
	button.mouse_entered.connect(button.grab_focus)


## Trilho escuro, parte cheia em ouro, pegador de madeira e foco em ouro claro.
func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Palette.UI_SLOT_BG
	track.border_color = Palette.BUTTON_BORDER
	track.set_border_width_all(1)
	track.content_margin_top = SLIDER_TRACK_MARGIN
	track.content_margin_bottom = SLIDER_TRACK_MARGIN
	slider.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Palette.GOLD_SHADE
	fill.border_color = Palette.BUTTON_BORDER
	fill.set_border_width_all(1)
	slider.add_theme_stylebox_override("grabber_area", fill)
	var fill_hot := fill.duplicate() as StyleBoxFlat
	fill_hot.bg_color = Palette.GOLD
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hot)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Palette.TEXT_GOLD
	focus.set_border_width_all(1)
	focus.expand_margin_left = 2.0
	focus.expand_margin_right = 2.0
	slider.add_theme_stylebox_override("focus", focus)
	slider.add_theme_icon_override("grabber", _grabber(Palette.WOOD_LIGHT, Palette.GOLD_SHADE, Palette.WOOD_SHADE))
	slider.add_theme_icon_override("grabber_highlight", _grabber(Palette.GOLD, Palette.GOLD_LIGHT, Palette.GOLD_SHADE))


func _grabber(fill: Color, light: Color, shade: Color) -> ImageTexture:
	var img := Image.create_empty(GRABBER_SIZE.x, GRABBER_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Palette.BUTTON_BORDER)
	img.fill_rect(Rect2i(1, 1, GRABBER_SIZE.x - 2, GRABBER_SIZE.y - 2), fill)
	img.fill_rect(Rect2i(1, 1, GRABBER_SIZE.x - 2, 1), light)
	img.fill_rect(Rect2i(1, GRABBER_SIZE.y - 2, GRABBER_SIZE.x - 2, 1), shade)
	return ImageTexture.create_from_image(img)
