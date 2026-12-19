extends Control
## Menu principal: primeira tela do jogo (Novo jogo / Continuar / Opcoes / Sair).
##
## Visual: orla da floresta ao anoitecer (menu_backdrop.gd), logotipo
## "Everwild" dourado com contorno e sombra, ornamento com o rubi de almas e os
## botoes de madeira dentro do painel 9-patch do jogo (UiTheme). Nenhuma cor
## literal: tudo vem de Palette.
##
## Navegacao: mouse, teclado e controle. O foco usa o mesmo visual do hover
## (madeira clara + texto dourado) e o hover do mouse puxa o foco, entao ha
## sempre um unico botao destacado.
##
## "Continuar": ainda nao existe salvamento em disco (ver game_state.gd), entao
## o botao so fica ativo quando ha uma partida em andamento na sessao. Quando o
## sistema de save existir, basta trocar _has_saved_game().
##
## "Opcoes": troca a lista de botoes, no mesmo painel, pela tela de opcoes
## (volume da musica, 0-100% em passos de 10). O valor vai para o autoload
## Music (MusicPlayer.set_volume), que aplica no barramento e salva. Esc ou
## "Voltar" retornam a lista.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Palette := preload("res://scripts/art/palette.gd")
const GAME_SCENE_PATH := "res://scenes/main.tscn"

const BUTTON_SIZE := Vector2(128, 20)
const BUTTON_SEPARATION := 8
const SECTION_SEPARATION := 12
const ORNAMENT_SEPARATION := 6
## Sombra do logotipo: deslocamento em px de tela (luz de cima-esquerda, PX-05).
const LOGO_EDGE_OFFSET := Vector2(0, 2)
const LOGO_SHADOW_OFFSET := Vector2(1, 4)
const LOGO_OUTLINE := 2
const FADE_IN_TIME := 0.3
const FADE_OUT_TIME := 0.2
const OPTIONS_SEPARATION := 6
const ROW_SEPARATION := 4
## Trilho do controle deslizante: 4 px de altura dentro da linha de 20 px.
const SLIDER_TRACK_MARGIN := 2.0
## Pegador do controle deslizante, em px (madeira com contorno, PX-05).
const GRABBER_SIZE := Vector2i(6, 10)
const VOLUME_SCALE := 100.0

@onready var _content: Control = $Center
@onready var _title: Label = %Title
@onready var _line_left: ColorRect = %LineLeft
@onready var _line_right: ColorRect = %LineRight
@onready var _version: Label = %Version
@onready var _layout: VBoxContainer = %Layout
@onready var _buttons_box: VBoxContainer = %Buttons
@onready var _panel: PanelContainer = %Panel
@onready var _new_game: Button = %NewGameButton
@onready var _continue: Button = %ContinueButton
@onready var _options_button: Button = %OptionsButton
@onready var _quit: Button = %QuitButton
@onready var _options: VBoxContainer = %Options
@onready var _options_title: Label = %OptionsTitle
@onready var _music_row: HBoxContainer = %MusicRow
@onready var _music_label: Label = %MusicLabel
@onready var _music_slider: HSlider = %MusicSlider
@onready var _music_value: Label = %MusicValue
@onready var _back: Button = %BackButton

var _leaving: bool = false


func _ready() -> void:
	theme = UiTheme.shared()
	_apply_style()
	_continue.disabled = not _has_saved_game()
	for button: Button in _menu_buttons():
		_style_menu_button(button)
	_new_game.pressed.connect(_on_new_game_pressed)
	_continue.pressed.connect(_on_continue_pressed)
	_quit.pressed.connect(_on_quit_pressed)
	_options_button.pressed.connect(_show_options.bind(true))
	_back.pressed.connect(_show_options.bind(false))
	_setup_options()
	_link_focus()
	(_continue if not _continue.disabled else _new_game).grab_focus()
	_content.modulate.a = 0.0
	create_tween().tween_property(_content, "modulate:a", 1.0, FADE_IN_TIME)
	MusicPlayer.request(self, &"menu")


func _apply_style() -> void:
	_title.text = ProjectSettings.get_setting("application/config/name", "")
	var logo := UiTheme.label_settings(UiTheme.ROLE_TITLE)
	logo.font_size = UiTheme.FONT_SIZE_LOGO
	logo.outline_size = LOGO_OUTLINE
	logo.outline_color = Palette.TEXT_OUTLINE
	# Relevo: borda de ouro escuro logo abaixo das letras + sombra de tinta.
	logo.shadow_color = Palette.GOLD_SHADE
	logo.shadow_offset = LOGO_EDGE_OFFSET
	logo.shadow_size = 0
	logo.add_stacked_shadow()
	logo.set_stacked_shadow_color(0, Palette.TEXT_OUTLINE)
	logo.set_stacked_shadow_offset(0, LOGO_SHADOW_OFFSET)
	logo.set_stacked_shadow_outline_size(0, LOGO_OUTLINE)
	_title.label_settings = logo
	# Centro do painel em mosaico: esticado, o dither do 9-patch vira blocos.
	var panel_box := UiTheme.panel_stylebox()
	if panel_box != null:
		panel_box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		panel_box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		_panel.add_theme_stylebox_override("panel", panel_box)
	_line_left.color = Palette.UI_FRAME_LIGHT
	_line_right.color = Palette.UI_FRAME_LIGHT
	_layout.add_theme_constant_override("separation", SECTION_SEPARATION)
	(_line_left.get_parent() as BoxContainer).add_theme_constant_override("separation", ORNAMENT_SEPARATION)
	_buttons_box.add_theme_constant_override("separation", BUTTON_SEPARATION)
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	_version.visible = not version.is_empty()
	_version.text = "v" + version
	var footer := UiTheme.label_settings(UiTheme.ROLE_SMALL)
	footer.outline_size = UiTheme.OUTLINE_OVER_WORLD
	footer.outline_color = Palette.TEXT_OUTLINE
	_version.label_settings = footer


## Botao do menu: estilos do tema + foco visivel igual ao hover.
func _style_menu_button(button: Button) -> void:
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SECTION)
	button.custom_minimum_size = BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
	# O stylebox de foco e' desenhado por cima do normal: opaco, ele faz o
	# botao focado ficar identico ao hover.
	button.add_theme_stylebox_override("focus", UiTheme.make_button_box(Palette.BUTTON_HOVER))
	button.add_theme_color_override("font_focus_color", Palette.TEXT_GOLD)
	button.mouse_entered.connect(func() -> void:
		if not button.disabled and not _leaving:
			button.grab_focus())


## Liga cima/baixo entre os botoes ativos, com volta do ultimo para o primeiro.
func _link_focus() -> void:
	var enabled: Array[Button] = []
	for button: Button in _menu_buttons():
		if not button.disabled:
			enabled.append(button)
	for i in enabled.size():
		var previous := enabled[(i - 1 + enabled.size()) % enabled.size()]
		var next := enabled[(i + 1) % enabled.size()]
		enabled[i].focus_neighbor_top = enabled[i].get_path_to(previous)
		enabled[i].focus_neighbor_bottom = enabled[i].get_path_to(next)
		enabled[i].focus_previous = enabled[i].focus_neighbor_top
		enabled[i].focus_next = enabled[i].focus_neighbor_bottom


func _menu_buttons() -> Array[Button]:
	return [_new_game, _continue, _options_button, _quit]


# --- Opcoes ---------------------------------------------------------------

func _music() -> MusicPlayer:
	return get_node_or_null(MusicPlayer.AUTOLOAD_PATH) as MusicPlayer


func _setup_options() -> void:
	_options.add_theme_constant_override("separation", OPTIONS_SEPARATION)
	_music_row.add_theme_constant_override("separation", ROW_SEPARATION)
	_options_title.label_settings = UiTheme.label_settings(UiTheme.ROLE_SECTION)
	_music_label.label_settings = UiTheme.label_settings(UiTheme.ROLE_BODY)
	_music_value.label_settings = UiTheme.label_settings(UiTheme.ROLE_BODY)
	_style_menu_button(_back)
	_style_slider(_music_slider)
	var music := _music()
	_music_slider.editable = music != null
	_music_slider.focus_mode = Control.FOCUS_ALL if music != null else Control.FOCUS_NONE
	if music != null:
		_music_slider.set_value_no_signal(roundf(music.get_volume() * VOLUME_SCALE))
	_update_music_value(_music_slider.value)
	_music_slider.value_changed.connect(_on_music_volume_changed)
	_music_slider.mouse_entered.connect(func() -> void:
		if _music_slider.editable:
			_music_slider.grab_focus())
	# Opcoes: cima/baixo alternam entre o volume e "Voltar".
	_music_slider.focus_neighbor_top = _music_slider.get_path_to(_back)
	_music_slider.focus_neighbor_bottom = _music_slider.get_path_to(_back)
	_back.focus_neighbor_top = _back.get_path_to(_music_slider)
	_back.focus_neighbor_bottom = _back.get_path_to(_music_slider)


## Trilho escuro de slot, parte cheia em ouro, pegador de madeira e foco em
## ouro claro, tudo com tokens da Palette.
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
	slider.add_theme_icon_override("grabber",
		_grabber_texture(Palette.WOOD_LIGHT, Palette.GOLD_SHADE, Palette.WOOD_SHADE))
	slider.add_theme_icon_override("grabber_highlight",
		_grabber_texture(Palette.GOLD, Palette.GOLD_LIGHT, Palette.GOLD_SHADE))
	slider.add_theme_icon_override("grabber_disabled",
		_grabber_texture(Palette.BUTTON_DISABLED, Palette.BUTTON_DISABLED, Palette.WOOD_DEEP))


## Pegador: retangulo de 1 px de contorno, com luz no topo e sombra embaixo.
func _grabber_texture(fill: Color, light: Color, shade: Color) -> ImageTexture:
	var img := Image.create_empty(GRABBER_SIZE.x, GRABBER_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Palette.BUTTON_BORDER)
	img.fill_rect(Rect2i(1, 1, GRABBER_SIZE.x - 2, GRABBER_SIZE.y - 2), fill)
	img.fill_rect(Rect2i(1, 1, GRABBER_SIZE.x - 2, 1), light)
	img.fill_rect(Rect2i(1, GRABBER_SIZE.y - 2, GRABBER_SIZE.x - 2, 1), shade)
	return ImageTexture.create_from_image(img)


func _show_options(visible_now: bool) -> void:
	if _leaving:
		return
	_buttons_box.visible = not visible_now
	_options.visible = visible_now
	if visible_now:
		(_music_slider if _music_slider.editable else _back).grab_focus()
	else:
		_options_button.grab_focus()


func is_options_open() -> bool:
	return _options.visible


func _unhandled_input(event: InputEvent) -> void:
	if _options.visible and event.is_action_pressed(&"ui_cancel"):
		_show_options(false)
		get_viewport().set_input_as_handled()


func _on_music_volume_changed(value: float) -> void:
	_update_music_value(value)
	var music := _music()
	if music != null:
		music.set_volume(value / VOLUME_SCALE)


func _update_music_value(value: float) -> void:
	_music_value.text = "%d%%" % int(value)


## True se ha partida para continuar. Hoje: so a da sessao atual.
func _has_saved_game() -> bool:
	return GameState.is_selection_confirmed()


func _on_new_game_pressed() -> void:
	if _leaving:
		return
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	_leave_to(GAME_SCENE_PATH)


func _on_continue_pressed() -> void:
	if _leaving or not _has_saved_game():
		return
	_leave_to(GAME_SCENE_PATH)


func _on_quit_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	get_tree().quit()


## Esmaece o conteudo e troca de cena; ignora novos cliques durante a saida.
func _leave_to(scene_path: String) -> void:
	_leaving = true
	for button: Button in _menu_buttons():
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.focus_mode = Control.FOCUS_NONE
	var tween := create_tween()
	tween.tween_property(_content, "modulate:a", 0.0, FADE_OUT_TIME)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(scene_path))
