extends Control
## Painel do totem de plantacao (abre com E olhando para o totem).
##
## Em cima: o rubi da criatura que cuida do campo (com o que ela faz) e os
## botoes para colocar um rubi da lista de monstros ou retirar o atual. Embaixo:
## sementes guardadas no totem (colocar as da mochila / retirar), a colheita
## guardada (pegar) e "Arrancar totem" - so' com o totem vazio; quem tira o
## totem do chao e o devolve a mochila e' main.gd (sinal pull_requested).
## Fecha com E/Esc (game_ui.gd), pelo X ou quando o jogador se afasta.

## Pedido para arrancar o totem (vazio) do chao.
signal pull_requested(totem: FarmTotem)

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_SIZE := Vector2(272, 176)
const DIVIDER_Y := 78
const SOUL_SLOT := Vector2(36, 36)
## Margem interna (horizontal, vertical) dos botoes do painel.
const BUTTON_MARGIN := Vector2(4, 1)
## Altura dos botoes do painel.
const BUTTON_HEIGHT := 16.0

var _inventory: Inventory
var _souls: SoulInventory
var _totem: FarmTotem
var _frame: Control
var _soul_sprite: TextureRect
var _soul_name: Label
var _soul_work: Label
var _title: Label
## Linha com o que rende, nos totens sem lotes.
var _yield: Label
var _soul_buttons: HBoxContainer
var _remove_soul: Button
var _seeds_icon: TextureRect
var _harvest_icon: TextureRect
var _seeds_label: Label
var _add_seeds: Button
var _take_seeds: Button
var _harvest_label: Label
var _take_harvest: Button
var _pull: Button
var _message: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_fit_buttons.call_deferred()


## Os botoes recebem o tamanho antes de entrar na cena, quando o Godot ainda
## mede o texto com a fonte padrao (maior) e trava a altura; aqui, ja na cena,
## eles voltam para a altura da moldura.
func _fit_buttons() -> void:
	for button: Button in _frame.find_children("*", "Button", true, false):
		if button.name != &"CloseButton":
			button.size = Vector2(button.size.x, BUTTON_HEIGHT)


func _process(_delta: float) -> void:
	if visible and (_totem == null or not is_instance_valid(_totem) or not _totem.is_player_in_range()):
		close()


## Liga o painel a mochila e a lista de monstros (game_ui.gd).
func bind(inventory: Inventory, souls: SoulInventory) -> void:
	_inventory = inventory
	_souls = souls
	if _inventory != null and not _inventory.changed.is_connected(_refresh):
		_inventory.changed.connect(_refresh)
	if _souls != null and not _souls.changed.is_connected(_refresh):
		_souls.changed.connect(_refresh)


func open(totem: FarmTotem) -> void:
	if totem == null:
		return
	if _totem != null and is_instance_valid(_totem) and _totem.changed.is_connected(_refresh):
		_totem.changed.disconnect(_refresh)
	_totem = totem
	_totem.changed.connect(_refresh)
	_message.text = ""
	visible = true
	_refresh()


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


func get_totem() -> FarmTotem:
	return _totem


func get_message_text() -> String:
	return _message.text


# ------------------------------------------------------------------ acoes (tambem usadas pelos testes)

## Coloca o rubi da criatura no totem.
func insert_soul(monster_id: StringName) -> bool:
	if _totem == null:
		return false
	return _show(_totem.insert_soul(monster_id))


func remove_soul() -> bool:
	if _totem == null:
		return false
	return _show(_totem.remove_soul())


## Passa todas as sementes da mochila para o totem. Devolve quantas.
func store_seeds() -> int:
	if _totem == null or _inventory == null:
		return 0
	var seed := _bag_seed()
	var amount := _inventory.get_count(seed) if seed != &"" else 0
	if amount <= 0:
		_message.text = "Não há sementes na mochila." if _totem.get_seed_count() == 0 \
			else "Não há mais %s na mochila." % ItemData.display_name(seed).to_lower()
		return 0
	var crop := CropData.crop_for_seed(seed)
	if not CropData.grows_in(crop, Season.current()):
		_message.text = "%s não cresce %s." % [CropData.display_name(crop), Season.IN_NAMES[Season.current()]]
		return 0
	_inventory.remove_item(seed, amount)
	_totem.add_seeds(amount, crop)
	_message.text = "%d %s no totem." % [amount, ItemData.display_name(seed).to_lower()]
	return amount


## Sementes da mochila que vao para o totem: as da cultura dele, se ja' tiver
## sementes; senao as primeiras que crescem nesta estacao (ou as primeiras).
func _bag_seed() -> StringName:
	if _totem.get_seed_count() > 0:
		return _totem.get_seed_item()
	var first := &""
	for slot in _inventory.get_slots():
		if slot == null or not CropData.is_seed(slot["id"]):
			continue
		if CropData.grows_in(CropData.crop_for_seed(slot["id"]), Season.current()):
			return slot["id"]
		if first == &"":
			first = slot["id"]
	return first


## Devolve as sementes do totem para a mochila. Devolve quantas voltaram.
func take_seeds() -> int:
	if _totem == null or _inventory == null:
		return 0
	var amount := _totem.take_seeds()
	if amount <= 0:
		_message.text = "Nada para retirar."
		return 0
	var added := _inventory.add_item(_totem.get_seed_item(), amount)
	_totem.restore_seeds(amount - added)
	_message.text = "%d semente(s) de volta na mochila." % added if added > 0 else "Nada para retirar."
	return added


## Pega a colheita guardada no totem. Devolve quantas entraram na mochila.
func take_harvest() -> int:
	if _totem == null or _inventory == null:
		return 0
	var amount := _totem.get_harvest_count()
	var crop_name := ItemData.display_name(_totem.get_harvest_item()) if _totem.grows_crops() else "item(ns)"
	var harvest := _totem.take_harvest()
	if amount <= 0:
		_message.text = "Ainda não há colheita." if _totem.grows_crops() else "Ainda não há nada guardado."
		return 0
	var added := 0
	for item: StringName in harvest:
		var fit := _inventory.add_item(item, int(harvest[item]))
		_totem.restore_harvest(item, int(harvest[item]) - fit)
		added += fit
	if added > 0 and _totem.grows_crops():
		Achievements.unlock(&"first_harvest")
	if added < amount:
		_message.text = "Mochila cheia! Pegou %d." % added
	else:
		_message.text = "Pegou %d %s." % [added, crop_name]
	return added


func request_pull() -> bool:
	if _totem == null:
		return false
	if not _totem.can_pull():
		_message.text = "Tire o rubi, as sementes e a colheita antes."
		return false
	pull_requested.emit(_totem)
	return true


# ------------------------------------------------------------------ montagem

func _build() -> void:
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.divider_y = DIVIDER_Y
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_SIZE.x / 2.0
	_frame.offset_right = FRAME_SIZE.x / 2.0
	_frame.offset_top = -FRAME_SIZE.y / 2.0
	_frame.offset_bottom = FRAME_SIZE.y / 2.0
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_SIZE.x - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	_title = BackpackUi.ink_label("Title", "Totem de plantação", UiTheme.FONT_SIZE_TITLE)
	_title.position = Vector2(12, 8)
	_title.size = Vector2(200, 12)
	_frame.add_child(_title)
	_yield = BackpackUi.ink_label("YieldLabel", "", UiTheme.FONT_SIZE_SMALL)
	_yield.position = Vector2(14, DIVIDER_Y + 10)
	_yield.size = Vector2(246, 20)
	_yield.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frame.add_child(_yield)
	# Rubi.
	var slot := BackpackUi.make_slot("SoulSlot", SOUL_SLOT)
	slot.position = Vector2(12, 24)
	_frame.add_child(slot)
	_soul_sprite = TextureRect.new()
	_soul_sprite.name = "Sprite"
	# Retrato da arte nova reduzido para o espaco (filtro suave na reducao).
	_soul_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_soul_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_soul_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_soul_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_soul_sprite.position = Vector2(2, 2)
	_soul_sprite.size = SOUL_SLOT - Vector2(4, 4)
	slot.add_child(_soul_sprite)
	_soul_name = BackpackUi.ink_label("SoulName", "", UiTheme.FONT_SIZE_SECTION)
	_soul_name.position = Vector2(56, 24)
	_soul_name.size = Vector2(150, 12)
	_frame.add_child(_soul_name)
	_soul_work = BackpackUi.ink_label("SoulWork", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_soul_work.position = Vector2(56, 37)
	_soul_work.size = Vector2(200, 10)
	_frame.add_child(_soul_work)
	_remove_soul = _button("RemoveSoulButton", "Retirar rubi", remove_soul)
	_remove_soul.position = Vector2(176, 24)
	_remove_soul.size = Vector2(84, 16)
	_frame.add_child(_remove_soul)
	_soul_buttons = HBoxContainer.new()
	_soul_buttons.name = "SoulButtons"
	_soul_buttons.add_theme_constant_override("separation", 3)
	_soul_buttons.position = Vector2(56, 50)
	_soul_buttons.size = Vector2(204, 18)
	_frame.add_child(_soul_buttons)
	# Sementes.
	_seeds_icon = _icon(ItemData.CARROT_SEEDS, Vector2(14, DIVIDER_Y + 10))
	_frame.add_child(_seeds_icon)
	_seeds_label = BackpackUi.ink_label("SeedsLabel", "", UiTheme.FONT_SIZE_BODY)
	_seeds_label.position = Vector2(34, DIVIDER_Y + 12)
	_seeds_label.size = Vector2(90, 12)
	_frame.add_child(_seeds_label)
	_add_seeds = _button("AddSeedsButton", "Colocar", func() -> void: store_seeds())
	_add_seeds.position = Vector2(128, DIVIDER_Y + 9)
	_add_seeds.size = Vector2(64, 16)
	_frame.add_child(_add_seeds)
	_take_seeds = _button("TakeSeedsButton", "Retirar", func() -> void: take_seeds())
	_take_seeds.position = Vector2(196, DIVIDER_Y + 9)
	_take_seeds.size = Vector2(64, 16)
	_frame.add_child(_take_seeds)
	# Colheita.
	_harvest_icon = _icon(ItemData.CARROT, Vector2(14, DIVIDER_Y + 32))
	_frame.add_child(_harvest_icon)
	_harvest_label = BackpackUi.ink_label("HarvestLabel", "", UiTheme.FONT_SIZE_BODY)
	_harvest_label.position = Vector2(34, DIVIDER_Y + 34)
	_harvest_label.size = Vector2(90, 12)
	_frame.add_child(_harvest_label)
	_take_harvest = _button("TakeHarvestButton", "Pegar colheita", func() -> void: take_harvest())
	_take_harvest.position = Vector2(128, DIVIDER_Y + 31)
	_take_harvest.size = Vector2(132, 16)
	_frame.add_child(_take_harvest)
	# Rodape.
	_message = BackpackUi.ink_label("MessageLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_message.position = Vector2(12, FRAME_SIZE.y - 24)
	_message.size = Vector2(150, 12)
	_frame.add_child(_message)
	_pull = _button("PullButton", "Arrancar totem", func() -> void: request_pull())
	_pull.position = Vector2(168, FRAME_SIZE.y - 28)
	_pull.size = Vector2(92, 16)
	_frame.add_child(_pull)


func _button(button_name: String, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
	# Margens internas curtas: os botoes precisam caber nas medidas da moldura.
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box := (button.get_theme_stylebox(state) as StyleBox).duplicate() as StyleBox
		box.content_margin_left = BUTTON_MARGIN.x
		box.content_margin_right = BUTTON_MARGIN.x
		box.content_margin_top = BUTTON_MARGIN.y
		box.content_margin_bottom = BUTTON_MARGIN.y
		button.add_theme_stylebox_override(state, box)
	button.clip_text = true
	button.pressed.connect(func() -> void: action.call())
	return button


func _icon(item_id: StringName, at: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	ItemIcon.dress(icon)
	icon.name = "Icon_%s" % item_id
	icon.texture = ItemData.icon(item_id)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = at
	return icon


func _show(result: Dictionary) -> bool:
	_message.text = String(result.get("message", ""))
	_refresh()
	return bool(result.get("performed", false))


func _refresh() -> void:
	if _frame == null or _totem == null or not is_instance_valid(_totem):
		return
	var monster := _totem.get_monster()
	_soul_sprite.texture = MonsterSelectionScript.portrait_for(monster, _totem.get_soul_look())
	if monster != null:
		_soul_name.text = "%s (%s)" % [monster.display_name, monster.get_element_name()]
		_soul_work.text = _totem.job_text(monster)
	else:
		_soul_name.text = "Sem rubi"
		_soul_work.text = "Precisa de um Lumon %s:" % _totem.needs_text()
	_remove_soul.visible = monster != null
	for child in _soul_buttons.get_children():
		_soul_buttons.remove_child(child)
		child.queue_free()
	_soul_buttons.visible = monster == null
	if monster == null and _souls != null:
		for id: StringName in _souls.get_monster_ids():
			var data := MonsterCatalog.get_monster(id)
			if not _totem.accepts(data):
				continue
			var button := _button("Soul_%s" % id, data.display_name, insert_soul.bind(id))
			button.custom_minimum_size = Vector2(48, 16)
			_soul_buttons.add_child(button)
		if _soul_buttons.get_child_count() == 0:
			var none := BackpackUi.ink_label("NoSouls", "Nenhum rubi %s no baú." % _totem.needs_text(), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
			_soul_buttons.add_child(none)
	var seed := _bag_seed() if _inventory != null else &""
	var bag_seeds := _inventory.get_count(seed) if seed != &"" else 0
	_seeds_icon.texture = ItemData.icon(_totem.get_seed_item() if _totem.get_seed_count() > 0 or seed == &"" else seed)
	_harvest_icon.texture = ItemData.icon(_totem.get_harvest_item())
	_seeds_label.text = "Sementes: %d" % _totem.get_seed_count()
	_add_seeds.disabled = bag_seeds <= 0
	_add_seeds.tooltip_text = "Colocar as %d da mochila" % bag_seeds
	_take_seeds.disabled = _totem.get_seed_count() <= 0
	_harvest_label.text = "Colheita: %d" % _totem.get_harvest_count()
	_take_harvest.disabled = _totem.get_harvest_count() <= 0
	_pull.disabled = not _totem.can_pull()
	_show_kind()


## Totem sem lotes: sem sementes; o de escavacao guarda minerio, o de batalha nada.
func _show_kind() -> void:
	var crops := _totem.grows_crops()
	var stores := _totem.item_id() != ItemData.TOTEM_BATTLE
	_title.text = _totem.title()
	_yield.visible = not crops
	_yield.text = _totem.yield_text()
	for node: Control in [_seeds_icon, _seeds_label, _add_seeds, _take_seeds]:
		node.visible = crops
	for node: Control in [_harvest_icon, _harvest_label, _take_harvest]:
		node.visible = stores
	if not crops:
		_harvest_icon.texture = ItemData.icon(ItemData.STONE)
		_harvest_label.text = "Guardado: %d" % _totem.get_harvest_count()
	_take_harvest.text = "Pegar colheita" if crops else "Pegar tudo"
