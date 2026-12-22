extends Control
## Menu principal: primeira tela do jogo (Novo jogo / Continuar / Opcoes / Sair).
##
## Visual (2026-12-20): crepusculo mistico sobre o vale (menu_backdrop.gd),
## logotipo "Everwild" em ouro com o Rubi de Alma (assets/ui/title/logo.png)
## no alto a esquerda, e os botoes em placas azul-noite com friso dourado,
## cada um com seu icone, numa coluna abaixo do logotipo. Uma seta dourada
## aponta o botao em foco. Nenhuma cor literal: tudo vem de Palette.
##
## Navegacao: mouse, teclado e controle. O foco usa o mesmo visual do hover
## e o hover do mouse puxa o foco, entao ha sempre um unico botao destacado.
##
## "Novo jogo" e "Continuar" abrem a lista dos 3 espacos de jogo salvo
## (slot_panel.gd, 2026-12-22). "Continuar" so fica ativo com algum jogo salvo.
##
## "Opcoes": esconde o menu e abre a tela de opcoes (options_menu.gd). Esc ou
## "Voltar" fecham e devolvem o foco ao botao "Opcoes".

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Palette := preload("res://scripts/art/palette.gd")
const GAME_SCENE_PATH := "res://scenes/main.tscn"
## "Novo jogo" passa pela criacao de personagem (2026-12-21), que abre o jogo.
const CREATOR_SCENE_PATH := "res://scenes/ui/character_creator.tscn"
const TITLE_DIR := "res://assets/ui/title/"
const SlotPanelScript := preload("res://scripts/ui/slot_panel.gd")

const BUTTON_SIZE := Vector2(160, 26)
const BUTTON_SEPARATION := 6
## Margens do 9-patch dos botoes (assets/ui/title/button*.png).
const BUTTON_PATCH := 8
const ICON_GAP := 8
const POINTER_GAP := 4
const POINTER_SWAY := 2.0
const FADE_IN_TIME := 0.6
const FADE_OUT_TIME := 0.25
const LOGO_DROP := 8.0

@onready var _content: Control = $Center
@onready var _logo: TextureRect = %Logo
@onready var _version: Label = %Version
@onready var _tagline: Label = %Tagline
@onready var _pointer: TextureRect = %Pointer
@onready var _buttons_box: VBoxContainer = %Buttons
@onready var _new_game: Button = %NewGameButton
@onready var _continue: Button = %ContinueButton
@onready var _options_button: Button = %OptionsButton
@onready var _quit: Button = %QuitButton

var _leaving: bool = false
var _options: OptionsMenu
var _slots: Control
var _time: float = 0.0


func _ready() -> void:
	theme = UiTheme.shared()
	_apply_style()
	_continue.disabled = not _has_saved_game()
	var icons := {_new_game: "icon_new", _continue: "icon_continue",
		_options_button: "icon_options", _quit: "icon_quit"}
	for button: Button in _menu_buttons():
		_style_menu_button(button, icons[button])
	_new_game.pressed.connect(_on_new_game_pressed)
	_continue.pressed.connect(_on_continue_pressed)
	_quit.pressed.connect(_on_quit_pressed)
	_options_button.pressed.connect(_show_options.bind(true))
	_setup_options()
	_slots = SlotPanelScript.new()
	_slots.name = "SlotPanel"
	add_child(_slots)
	_slots.chosen.connect(_on_slot_chosen)
	_slots.closed.connect(_show_slots.bind(false))
	_link_focus()
	(_continue if not _continue.disabled else _new_game).grab_focus()
	# Entrada: o conteudo surge e o logotipo desce para o lugar.
	_content.modulate.a = 0.0
	var logo_rest := _logo.position
	_logo.position.y -= LOGO_DROP
	var tween := create_tween().set_parallel()
	tween.tween_property(_content, "modulate:a", 1.0, FADE_IN_TIME)
	tween.tween_property(_logo, "position", logo_rest, FADE_IN_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	MusicPlayer.request(self, &"menu")


func _process(delta: float) -> void:
	_time += delta
	_place_pointer()


func _apply_style() -> void:
	_buttons_box.add_theme_constant_override("separation", BUTTON_SEPARATION)
	_pointer.texture = load(TITLE_DIR + "pointer.png") as Texture2D
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	_version.visible = not version.is_empty()
	_version.text = "v" + version
	for label: Label in [_version, _tagline]:
		var footer := UiTheme.label_settings(UiTheme.ROLE_SMALL)
		footer.font_color = Palette.TITLE_SNOW
		footer.outline_size = UiTheme.OUTLINE_OVER_WORLD
		footer.outline_color = Palette.TITLE_BUTTON_EDGE
		label.label_settings = footer
	var tagline: LabelSettings = _tagline.label_settings
	tagline.font_color = Palette.GOLD_LIGHT


func _button_box(file: String) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load(TITLE_DIR + file + ".png") as Texture2D
	box.texture_margin_left = BUTTON_PATCH
	box.texture_margin_right = BUTTON_PATCH
	box.texture_margin_top = BUTTON_PATCH
	box.texture_margin_bottom = BUTTON_PATCH
	box.content_margin_left = 14.0
	box.content_margin_right = 10.0
	return box


## Botao do menu: placa azul-noite com icone; foco igual ao hover.
func _style_menu_button(button: Button, icon_file: String) -> void:
	UiTheme.style_button(button, UiTheme.FONT_SIZE_TITLE)
	button.custom_minimum_size = BUTTON_SIZE
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.icon = load(TITLE_DIR + icon_file + ".png") as Texture2D
	button.add_theme_constant_override("h_separation", ICON_GAP)
	button.add_theme_stylebox_override("normal", _button_box("button"))
	button.add_theme_stylebox_override("hover", _button_box("button_hover"))
	button.add_theme_stylebox_override("pressed", _button_box("button_hover"))
	button.add_theme_stylebox_override("focus", _button_box("button_hover"))
	button.add_theme_stylebox_override("disabled", _button_box("button_disabled"))
	button.add_theme_color_override("font_color", Palette.TITLE_SNOW)
	button.add_theme_color_override("font_focus_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_outline_color", Palette.TITLE_BUTTON_EDGE)
	button.add_theme_constant_override("outline_size", UiTheme.OUTLINE_OVER_WORLD)
	if button.disabled:
		button.modulate = Palette.TEXT_DIM
	button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
	button.mouse_entered.connect(func() -> void:
		if not button.disabled and not _leaving:
			button.grab_focus())


## Seta dourada a esquerda do botao em foco, balancando de leve.
func _place_pointer() -> void:
	var focused: Button = null
	for button: Button in _menu_buttons():
		if button.has_focus():
			focused = button
	_pointer.visible = focused != null and _content.visible
	if focused == null:
		return
	var rect := focused.get_global_rect()
	var sway := roundf(POINTER_SWAY * sin(_time * 5.0))
	_pointer.global_position = Vector2(rect.position.x - _pointer.size.x - POINTER_GAP + sway,
		round(rect.get_center().y - _pointer.size.y / 2.0))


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


## True se ha algum jogo salvo em disco.
func _has_saved_game() -> bool:
	return SaveGame.has_any()


func _on_new_game_pressed() -> void:
	if _leaving:
		return
	_slots.call("open", 0)
	_show_slots(true)


func _on_continue_pressed() -> void:
	if _leaving or not _has_saved_game():
		return
	_slots.call("open", 1)
	_show_slots(true)


## Lista de espacos (para testes e capturas).
func get_slot_panel() -> Control:
	return _slots


func _show_slots(visible_now: bool) -> void:
	if _leaving:
		return
	_content.visible = not visible_now
	_version.visible = not visible_now and not _version.text.is_empty()
	if not visible_now:
		_continue.disabled = not _has_saved_game()
		(_continue if not _continue.disabled else _new_game).grab_focus()


## Espaco pronto: jogo novo vai para a criacao; jogo salvo abre o jogo.
func _on_slot_chosen(_slot: int) -> void:
	_content.visible = true
	_leave_to(GAME_SCENE_PATH if SaveGame.is_loading() else CREATOR_SCENE_PATH)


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
