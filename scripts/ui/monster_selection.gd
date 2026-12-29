extends Control
## Tela de selecao inicial do monstro (nova partida).
##
## Mostra todos os monstros iniciais do catalogo ao mesmo tempo (sprite, nome,
## elemento, descricao e atributos), destaca o escolhido e pede uma confirmacao
## explicita antes de comecar. A tela nao guarda estado de partida: ao
## confirmar, registra a escolha em GameState e anuncia pelo sinal
## monster_confirmed; quem libera o jogador e segue o jogo e' main.gd.
##
## Fluxo: escolhendo (um cartao em destaque) -> confirmando (pergunta com
## "Sim, iniciar" / "Voltar") -> fechada (apos confirmar). Voltar mantem o
## destaque atual; clicar em outro cartao tambem cancela a confirmacao.

## Emitido depois que o jogador confirma o monstro inicial (id do catalogo).
signal monster_confirmed(monster_id: StringName)

const CARD_NODE_PREFIX := "Option_"
## Retratos grandes no lugar do icone 32x32 do catalogo, mostrados no tamanho
## real (1:1, sem esticar). Quem nao esta aqui usa monster.sprite em 64x64.
const PORTRAITS := {
	&"varkhan": "res://art/varkhan/varkhan_portrait.png",
	&"nerith": "res://art/nerith/nerith_portrait.png",
	&"sylvarn": "res://art/sylvarn/sylvarn_portrait.png",
	&"kaedron": "res://art/kaedron/kaedron_portrait.png",
}
## Altura da area da imagem em todos os cartoes (a do maior retrato), para os
## nomes ficarem na mesma linha; o icone 32x32 continua ampliado 2x.
const SPRITE_BOX_HEIGHT := 78.0
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const ELEMENT_COLORS := {
	MonsterData.Element.FIRE: Palette.ELEM_FIRE,
	MonsterData.Element.GRASS: Palette.ELEM_GRASS,
	MonsterData.Element.WATER: Palette.ELEM_WATER,
	MonsterData.Element.NORMAL: Palette.ELEM_NORMAL,
	MonsterData.Element.STONE: Palette.ROCK_LIGHT,
	MonsterData.Element.GHOST: Palette.BUSH_BERRY_LIGHT,
	MonsterData.Element.DARK: Palette.ORE_VIOLET_MID,
}

@onready var _options_panel: HBoxContainer = $Frame/OptionsPanel
@onready var _message: Label = $Frame/MessageLabel
@onready var _confirm_button: Button = $Frame/ConfirmButton
@onready var _yes_button: Button = $Frame/ConfirmYesButton
@onready var _no_button: Button = $Frame/ConfirmNoButton

var _cards: Dictionary = {}         # StringName -> PanelContainer
var _order: Array[StringName] = []  # ids na ordem exibida
var _selected_id: StringName = &""
var _hovered_id: StringName = &""
var _confirmation_pending: bool = false


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	for button: Button in [_confirm_button, _yes_button, _no_button]:
		_style_button(button)
	_confirm_button.pressed.connect(_on_confirm_pressed)
	_yes_button.pressed.connect(_on_yes_pressed)
	_no_button.pressed.connect(_on_no_pressed)
	_build_options()
	_refresh()


## Abre a tela em modo de escolha (destaque inicial no primeiro monstro).
func open() -> void:
	visible = true
	_confirmation_pending = false
	_hovered_id = &""
	if not _cards.has(_selected_id) and not _order.is_empty():
		_selected_id = _order[0]
	_refresh()


func close() -> void:
	visible = false
	_confirmation_pending = false
	_hovered_id = &""


func is_open() -> bool:
	return visible


## Quantidade de monstros oferecidos na selecao inicial.
func get_option_count() -> int:
	return _order.size()


## Ids oferecidos, na ordem em que os cartoes aparecem.
func get_option_ids() -> Array[StringName]:
	return _order.duplicate()


## Destaca um monstro da lista (ids fora da selecao inicial sao ignorados).
func select_option(monster_id: StringName) -> bool:
	if not _cards.has(monster_id):
		return false
	_selected_id = monster_id
	_confirmation_pending = false
	_hovered_id = &""
	_refresh()
	return true


func get_selected_monster_id() -> StringName:
	return _selected_id


func get_selected_monster() -> MonsterData:
	if _selected_id.is_empty():
		return null
	return MonsterCatalog.get_monster(_selected_id)


func is_confirmation_pending() -> bool:
	return _confirmation_pending


## Primeiro passo da confirmacao (botao "Escolher"): pergunta Sim/Voltar.
func request_confirmation() -> bool:
	if not visible or not _cards.has(_selected_id):
		return false
	_confirmation_pending = true
	_hovered_id = &""
	_refresh()
	return true


## Volta atras no passo de confirmacao, mantendo o destaque atual.
func cancel_confirmation() -> void:
	if not _confirmation_pending:
		return
	_confirmation_pending = false
	_refresh()


## Segundo passo: grava a escolha em GameState e avisa quem abriu a tela.
func confirm_selection() -> bool:
	if not visible or not _confirmation_pending:
		return false
	var monster_id: StringName = _selected_id
	if not GameState.confirm_monster_selection(monster_id):
		return false
	close()
	monster_confirmed.emit(monster_id)
	return true


func _input(event: InputEvent) -> void:
	# Atalhos de teclado da selecao (roda antes do _input de game_ui.gd, que
	# bloqueia as acoes do mundo enquanto a tela esta aberta).
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel"):
		if _confirmation_pending:
			cancel_confirmation()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_accept"):
		if _confirmation_pending:
			confirm_selection()
		else:
			request_confirmation()
		get_viewport().set_input_as_handled()


func _build_options() -> void:
	for child in _options_panel.get_children():
		_options_panel.remove_child(child)
		child.queue_free()
	_cards.clear()
	_order.clear()
	for monster: MonsterData in MonsterCatalog.starter_monsters():
		if monster == null:
			continue
		var card := _create_card(monster)
		_options_panel.add_child(card)
		_cards[monster.id] = card
		_order.append(monster.id)


func _refresh() -> void:
	_refresh_cards()
	_refresh_buttons()
	var monster := get_selected_monster()
	if monster == null:
		_message.text = "Nenhum Lumon disponível."
		return
	if _confirmation_pending:
		_message.text = "Confirmar %s (%s) como seu companheiro?" % [monster.display_name, monster.get_element_name()]
		_message.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	else:
		_message.text = "Selecionado: %s (%s)" % [monster.display_name, monster.get_element_name()]
		_message.add_theme_color_override("font_color", Palette.TEXT_LIGHT)


func _refresh_buttons() -> void:
	var has_selection: bool = _cards.has(_selected_id)
	_confirm_button.visible = not _confirmation_pending
	_confirm_button.disabled = not has_selection
	_yes_button.visible = _confirmation_pending
	_no_button.visible = _confirmation_pending


func _refresh_cards() -> void:
	for monster_id: StringName in _cards:
		var card := _cards[monster_id] as PanelContainer
		if card == null:
			continue
		var selected: bool = monster_id == _selected_id
		var hovered: bool = monster_id == _hovered_id
		card.add_theme_stylebox_override("panel", _card_box(selected, hovered))


## Desenho do inicial nesta tela: o de antes do pixel fino (art/ui/starters), a
## pedido do usuario em 2026-12-28. No resto do jogo vale portrait_for().
static func _starter_portrait(monster: MonsterData) -> Texture2D:
	var path := "res://art/ui/starters/%s.png" % monster.id
	return load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else portrait_for(monster)


## Caixa lisa de canto arredondado, o visual antigo desta tela.
static func _flat_box(fill: Color, border: Color, width: int = 1) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(2)
	return box


static func _card_box(selected: bool, hovered: bool) -> StyleBoxFlat:
	if selected:
		return _flat_box(Palette.CARD_BG_SELECTED, Palette.CARD_BORDER_SELECTED, 2)
	return _flat_box(Palette.CARD_BG_HOVER if hovered else Palette.CARD_BG, Palette.CARD_BORDER)


static func _style_button(button: Button) -> void:
	UiTheme.style_button(button, UiTheme.FONT_SIZE_BODY)
	button.material = null
	button.add_theme_color_override("font_disabled_color", Palette.TEXT_DISABLED)
	var fills := {"normal": Palette.BUTTON_NORMAL, "hover": Palette.BUTTON_HOVER,
		"pressed": Palette.BUTTON_PRESSED, "disabled": Palette.BUTTON_DISABLED}
	for state: String in fills:
		button.add_theme_stylebox_override(state, _flat_box(fills[state], Palette.BUTTON_BORDER))


func _create_card(monster: MonsterData) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = CARD_NODE_PREFIX + String(monster.id)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _card_box(false, false))
	card.gui_input.connect(_on_card_gui_input.bind(monster.id))
	card.mouse_entered.connect(_on_card_mouse_entered.bind(monster.id))
	card.mouse_exited.connect(_on_card_mouse_exited.bind(monster.id))

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 5)
	margin.add_theme_constant_override("margin_right", 5)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 3)
	margin.add_child(content)

	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.texture = _starter_portrait(monster)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if sprite.texture != monster.sprite and sprite.texture != null:
		sprite.custom_minimum_size = Vector2(sprite.texture.get_width(), maxf(sprite.texture.get_height(), SPRITE_BOX_HEIGHT))
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	else:
		sprite.custom_minimum_size = Vector2(64, SPRITE_BOX_HEIGHT)
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(sprite)

	content.add_child(_make_label("NameLabel", monster.display_name, UiTheme.FONT_SIZE_TITLE, Palette.TEXT_LIGHT))
	var element_color: Color = _element_color_for(monster)
	content.add_child(_make_label("ElementLabel", monster.get_element_name(), UiTheme.FONT_SIZE_SMALL, element_color))

	var description := _make_label("DescriptionLabel", monster.description, UiTheme.FONT_SIZE_SMALL, Palette.TEXT_DIM)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(0, 46)
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(description)

	var stats := GridContainer.new()
	stats.name = "Stats"
	# Seis atributos em 3 linhas de 2 pares (rotulo, valor).
	stats.columns = 4
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_theme_constant_override("h_separation", 8)
	stats.add_theme_constant_override("v_separation", 1)
	stats.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(stats)
	_add_stat_row(stats, "HP", monster.base_hp)
	_add_stat_row(stats, "SPD", monster.base_speed)
	_add_stat_row(stats, "ATK", monster.base_attack)
	_add_stat_row(stats, "ATK SP", monster.base_sp_attack)
	_add_stat_row(stats, "DEF", monster.base_defense)
	_add_stat_row(stats, "DEF SP", monster.base_sp_defense)
	return card


## Cor do rotulo de elemento: elemento unico usa a propria cor; monstro de dois
## elementos mistura as duas cores.
func _element_color_for(monster: MonsterData) -> Color:
	var primary: Color = ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM)
	if not monster.is_dual_element():
		return primary
	var secondary: Color = ELEMENT_COLORS.get(monster.secondary_element, Palette.TEXT_DIM)
	return primary.lerp(secondary, 0.5)


func _make_label(node_name: String, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _add_stat_row(grid: GridContainer, key: String, value: int) -> void:
	var node_key := key.replace(" ", "")
	var key_label := _make_label("Stat" + node_key, key, UiTheme.FONT_SIZE_SMALL, Palette.TEXT_DIM)
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	grid.add_child(key_label)
	var value_label := _make_label("Stat" + node_key + "Value", str(value), UiTheme.FONT_SIZE_SMALL, Palette.TEXT_GOLD)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.custom_minimum_size = Vector2(18, 0)
	grid.add_child(value_label)


func _on_card_gui_input(event: InputEvent, monster_id: StringName) -> void:
	if not visible:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event == null or not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	select_option(monster_id)


func _on_card_mouse_entered(monster_id: StringName) -> void:
	if _confirmation_pending or _hovered_id == monster_id:
		return
	_hovered_id = monster_id
	_refresh_cards()


func _on_card_mouse_exited(monster_id: StringName) -> void:
	if _hovered_id != monster_id:
		return
	_hovered_id = &""
	_refresh_cards()


func _on_confirm_pressed() -> void:
	request_confirmation()


func _on_yes_pressed() -> void:
	confirm_selection()


func _on_no_pressed() -> void:
	cancel_confirmation()


## Imagem do cartao: o retrato de PORTRAITS, senao o retrato da arte nova
## (res://art/<id>/<id>_portrait.png, que todos os Lumons tem desde
## 2026-12-21), senao o icone do catalogo.
static func portrait_for(monster: MonsterData, look: int = 0) -> Texture2D:
	if monster == null:
		return null
	var art := monster.art_id(look)
	var path: String = PORTRAITS.get(art, "res://art/%s/%s_portrait.png" % [art, art])
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path) as Texture2D
	return monster.sprite
