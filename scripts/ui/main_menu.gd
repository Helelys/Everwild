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
## "Opcoes": esconde o menu e abre a tela de opcoes (options_menu.gd, abas
## Video / Audio / Jogo, valores no autoload Settings). Esc ou "Voltar"
## fecham e devolvem o foco ao botao "Opcoes".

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

var _leaving: bool = false
var _options: OptionsMenu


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

func _setup_options() -> void:
	_options = OptionsMenu.new()
	_options.name = "OptionsMenu"
	_options.visible = false
	add_child(_options)
	_options.closed.connect(_show_options.bind(false))


func _show_options(visible_now: bool) -> void:
	if _leaving:
		return
	_content.visible = not visible_now
	_version.visible = not visible_now and not _version.text.is_empty()
	if visible_now:
		_options.open()
	else:
		_options.visible = false
		_options_button.grab_focus()


func is_options_open() -> bool:
	return _options != null and _options.visible


## Tela de opcoes do menu (para testes e capturas).
func get_options_menu() -> OptionsMenu:
	return _options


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
