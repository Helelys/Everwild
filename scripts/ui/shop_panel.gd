extends Control
## Painel dos servicos da cidade: a venda (sementes) e o hospital (cura
## gratis do monstro parceiro + pocoes). Abre depois da conversa com o
## balconista (main.gd) e fecha com E/Esc, pelo X ou quando ele se afasta.
##
## Cada linha da lista e' um item de `stock` (ids de ItemData) com icone, nome,
## preco (ItemData.buy_price), quantos o jogador tem e os botoes Comprar / x5.
## No hospital ha' uma faixa no alto com o parceiro, a vida dele e "Curar".
## Quando a loja so' vende moveis, a lista vira uma vitrine rolavel de duas
## colunas, com o desenho do movel no tamanho do jogo.
## As regras (moedas, espaco na mochila) ficam em buy() e heal(), usadas tambem
## pelos testes.

## O painel fechou (main.gd encerra a conversa com o balconista).
signal closed

const ItemData := preload("res://scripts/inventory/item_data.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const MonsterSelectionScript := preload("res://scripts/ui/monster_selection.gd")

const FRAME_WIDTH := 300.0
const ROW_HEIGHT := 24.0
## Acima disto a lista rola (roda do mouse).
const MAX_ROWS := 9
const SCROLL_BAR := 10.0
const HEAL_STRIP := 46.0
const BUTTON_MARGIN := Vector2(4, 1)
const BULK_AMOUNT := 5
## Vitrine de moveis.
const SHOWCASE_COLUMNS := 2
const SHOWCASE_CARD := Vector2(134, 50)
const SHOWCASE_HEIGHT := 208.0
const SHOWCASE_PICTURE := Vector2(40, 47)
## Atalhos da vitrine: texto e o tipo do primeiro movel de cada grupo.
const SHOWCASE_JUMPS := {"Camas": &"bed", "Cadeiras": &"chair", "Armários": &"storage", "Mesas": &"table"}

var _inventory: Inventory
var _economy: Economy
var _stock: Array[StringName] = []
var _hospital := false
var _frame: Control
var _title: Label
var _coins: Label
var _rows: Control
var _scroll: ScrollContainer
var _message: Label
var _heal_strip: Control
var _partner_sprite: TextureRect
var _partner_name: Label
var _partner_hp: Label
var _heal_button: Button
var _range_check: Callable


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if visible and _range_check.is_valid() and not bool(_range_check.call()):
		close()


func bind(inventory: Inventory, economy: Economy) -> void:
	_inventory = inventory
	_economy = economy
	if _inventory != null and not _inventory.changed.is_connected(_refresh):
		_inventory.changed.connect(_refresh)
	if _economy != null and not _economy.coins_changed.is_connected(_on_coins_changed):
		_economy.coins_changed.connect(_on_coins_changed)


## Abre o painel. `hospital` = mostra a faixa de cura do parceiro.
## `range_check` (opcional) devolve false quando o jogador se afastou.
func open(title: String, stock: Array[StringName], hospital: bool = false, range_check: Callable = Callable()) -> void:
	_stock = stock.duplicate()
	_hospital = hospital
	_range_check = range_check
	_build(title)
	_message.text = ""
	visible = true
	_refresh()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func is_hospital() -> bool:
	return _hospital


func get_stock() -> Array[StringName]:
	return _stock.duplicate()


## True quando a loja mostra a vitrine de moveis.
func is_showcase() -> bool:
	return not _stock.is_empty() and _stock.all(FurnitureCatalog.has_piece)


func get_message_text() -> String:
	return _message.text if _message != null else ""


# ------------------------------------------------------------------ regras

## Compra `amount` unidades (limitado ao espaco da mochila). Devolve
## {performed, bought, cost, message}.
func buy(item_id: StringName, amount: int = 1) -> Dictionary:
	var result := {"performed": false, "bought": 0, "cost": 0, "message": ""}
	var price := ItemData.buy_price(item_id)
	if not _stock.has(item_id) or price <= 0 or amount <= 0 or _inventory == null or _economy == null:
		result.message = "Este item não está a venda aqui."
	else:
		var space := _inventory.space_for(item_id)
		var affordable := _economy.get_coins() / price
		var count := mini(amount, mini(space, affordable))
		if space <= 0:
			result.message = "Mochila cheia!"
		elif affordable <= 0:
			result.message = "Moedas insuficientes (%d cada)." % price
		elif _economy.remove_coins(count * price):
			var added := _inventory.add_item(item_id, count)
			result = {"performed": added > 0, "bought": added, "cost": count * price,
				"message": "Comprou %d %s por %d moedas." % [added, ItemData.display_name(item_id), count * price]}
			if added > 0:
				Achievements.unlock(&"first_purchase")
	_show(result)
	return result


## Hospital: cura completa e gratis de todos os Lumons.
func heal() -> Dictionary:
	var result := PartnerCare.heal_at_hospital()
	if bool(result.get("performed", false)):
		Achievements.unlock(&"hospital_heal")
	_show(result)
	return result


func _show(result: Dictionary) -> void:
	if _message != null:
		_message.text = String(result.get("message", ""))
	_refresh()


# ------------------------------------------------------------------ montagem

func _build(title: String) -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
	var top := 24.0 + (HEAL_STRIP if _hospital else 0.0)
	var showcase := is_showcase()
	var height := top + (SHOWCASE_HEIGHT if showcase else ROW_HEIGHT * mini(_stock.size(), MAX_ROWS)) + 40.0
	_frame = BackpackUi.FrameArt.new()
	_frame.name = "Frame"
	_frame.divider_y = int(24.0 + HEAL_STRIP - 4.0) if _hospital else -1
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.offset_left = -FRAME_WIDTH / 2.0
	_frame.offset_right = FRAME_WIDTH / 2.0
	_frame.offset_top = -height / 2.0
	_frame.offset_bottom = height / 2.0
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_frame)
	var close_button := BackpackUi.CloseArt.new()
	close_button.name = "CloseButton"
	close_button.tooltip_text = "Fechar (Esc)"
	close_button.position = Vector2(FRAME_WIDTH - BackpackUi.CLOSE_SIZE.x - 4, -BackpackUi.CLOSE_SIZE.y + 3)
	close_button.size = BackpackUi.CLOSE_SIZE
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	_frame.add_child(close_button)
	_title = BackpackUi.ink_label("Title", title, UiTheme.FONT_SIZE_TITLE)
	_title.position = Vector2(12, 8)
	_title.size = Vector2(190, 12)
	_frame.add_child(_title)
	_coins = BackpackUi.ink_label("CoinsLabel", "", UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)
	_coins.position = Vector2(FRAME_WIDTH - 112, 9)
	_coins.size = Vector2(96, 12)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_coins)
	_heal_strip = null
	if _hospital:
		_build_heal_strip()
	_rows = Control.new()
	_rows.name = "Rows"
	_rows.position = Vector2(12, top)
	_rows.size = Vector2(FRAME_WIDTH - 24, ROW_HEIGHT * _stock.size())
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll = null
	if showcase:
		_build_showcase(top, height)
	else:
		if _stock.size() > MAX_ROWS:
			_scroll_rows(top)
		else:
			_frame.add_child(_rows)
		for i in _stock.size():
			_rows.add_child(_build_row(i, _stock[i]))
	_message = BackpackUi.ink_label("MessageLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_message.position = Vector2(12, height - 32)
	_message.size = Vector2(FRAME_WIDTH - 24, 10)
	_frame.add_child(_message)
	var footer := BackpackUi.ink_label("FooterHint", "E / Esc: fechar", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.position = Vector2(12, height - 19)
	footer.size = Vector2(FRAME_WIDTH - 24, 10)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(footer)
	_fit_buttons.call_deferred()


## Lista comprida: as linhas vao para dentro de uma area rolavel.
func _scroll_rows(top: float) -> void:
	_scroll = ScrollContainer.new()
	_scroll.name = "RowsScroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.position = Vector2(12, top)
	_frame.add_child(_scroll)
	_scroll.size = Vector2(FRAME_WIDTH - 20, ROW_HEIGHT * MAX_ROWS)
	_rows.size.x -= SCROLL_BAR
	_rows.custom_minimum_size = _rows.size
	_scroll.add_child(_rows)


## Vitrine: cartoes em duas colunas dentro de uma area rolavel (roda do mouse).
func _build_showcase(top: float, height: float) -> void:
	_scroll = ScrollContainer.new()
	_scroll.name = "Showcase"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.position = Vector2(10, top)
	_frame.add_child(_scroll)
	_scroll.size = Vector2(FRAME_WIDTH - 18, SHOWCASE_HEIGHT)
	var lines := ceili(float(_stock.size()) / SHOWCASE_COLUMNS)
	_rows.custom_minimum_size = Vector2(SHOWCASE_CARD.x * SHOWCASE_COLUMNS, SHOWCASE_CARD.y * lines)
	_scroll.add_child(_rows)
	for i in _stock.size():
		_rows.add_child(_build_card(i, _stock[i]))
	# Atalhos: a lista vem agrupada em camas, cadeiras, armarios e mesas.
	var x := 12.0
	for text: String in SHOWCASE_JUMPS:
		var first := _stock.find_custom(func(id: StringName) -> bool: return FurnitureCatalog.kind_of(id) == SHOWCASE_JUMPS[text])
		if first < 0:
			continue
		var line := first / SHOWCASE_COLUMNS
		var jump := _button("Jump%s" % text, text, func() -> void: _scroll.scroll_vertical = int(line * SHOWCASE_CARD.y))
		jump.position = Vector2(x, height - 24)
		jump.size = Vector2(50, 16)
		_frame.add_child(jump)
		x += 53.0


func _build_card(index: int, item_id: StringName) -> Control:
	var card := Control.new()
	card.name = "Row_%s" % item_id
	card.position = Vector2(index % SHOWCASE_COLUMNS, index / SHOWCASE_COLUMNS) * SHOWCASE_CARD
	card.size = SHOWCASE_CARD
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slot := BackpackUi.make_slot("Slot", SHOWCASE_PICTURE)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(slot)
	var picture := TextureRect.new()
	picture.name = "Icon"
	picture.texture = FurnitureCatalog.front_texture(item_id)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Pixel fino: metade do tamanho; so' o que nao couber na moldura encolhe mais.
	var room := SHOWCASE_PICTURE / FineSprite.SCALE
	var fits := Vector2(picture.texture.get_size()).min(room) == Vector2(picture.texture.get_size())
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED if fits else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size = room
	picture.scale = FineSprite.SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(picture)
	var name_label := BackpackUi.ink_label("NameLabel", ItemData.display_name(item_id), UiTheme.FONT_SIZE_SMALL)
	name_label.position = Vector2(44, 1)
	name_label.size = Vector2(88, 10)
	card.add_child(name_label)
	var info := BackpackUi.ink_label("InfoLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	info.position = Vector2(44, 13)
	info.size = Vector2(88, 10)
	card.add_child(info)
	var buy_one := _button("BuyButton", "Comprar", func() -> void: buy(item_id, 1))
	buy_one.position = Vector2(44, 27)
	buy_one.size = Vector2(60, 16)
	card.add_child(buy_one)
	return card


func _build_heal_strip() -> void:
	_heal_strip = Control.new()
	_heal_strip.name = "HealStrip"
	_heal_strip.position = Vector2(12, 24)
	_heal_strip.size = Vector2(FRAME_WIDTH - 24, HEAL_STRIP - 8)
	_heal_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_heal_strip)
	var slot := BackpackUi.make_slot("PartnerSlot", Vector2(36, 36))
	_heal_strip.add_child(slot)
	_partner_sprite = TextureRect.new()
	_partner_sprite.name = "Sprite"
	# Retrato da arte nova reduzido para o espaco 32x32 (filtro suave na reducao).
	_partner_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_partner_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_partner_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_partner_sprite.position = Vector2(2, 2)
	_partner_sprite.size = Vector2(32, 32)
	_partner_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(_partner_sprite)
	_partner_name = BackpackUi.ink_label("PartnerName", "", UiTheme.FONT_SIZE_SECTION)
	_partner_name.position = Vector2(44, 4)
	_partner_name.size = Vector2(130, 12)
	_heal_strip.add_child(_partner_name)
	_partner_hp = BackpackUi.ink_label("PartnerHp", "", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_partner_hp.position = Vector2(44, 19)
	_partner_hp.size = Vector2(130, 12)
	_heal_strip.add_child(_partner_hp)
	_heal_button = _button("HealButton", "Curar todos (grátis)", func() -> void: heal())
	_heal_button.position = Vector2(_heal_strip.size.x - 96, 10)
	_heal_button.size = Vector2(96, 16)
	_heal_strip.add_child(_heal_button)


func _build_row(index: int, item_id: StringName) -> Control:
	var row := Control.new()
	row.name = "Row_%s" % item_id
	row.position = Vector2(0, index * ROW_HEIGHT)
	row.size = Vector2(_rows.size.x, ROW_HEIGHT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slot := BackpackUi.make_slot("Slot", Vector2(20, 20))
	row.add_child(slot)
	var icon := TextureRect.new()
	ItemIcon.dress(icon)
	icon.name = "Icon"
	icon.texture = ItemData.icon(item_id)
	icon.position = Vector2(2, 2)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	var name_label := BackpackUi.ink_label("NameLabel", ItemData.display_name(item_id), UiTheme.FONT_SIZE_BODY)
	name_label.position = Vector2(26, 0)
	name_label.size = Vector2(110, 11)
	row.add_child(name_label)
	var info := BackpackUi.ink_label("InfoLabel", "", UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	info.position = Vector2(26, 11)
	info.size = Vector2(120, 10)
	row.add_child(info)
	var buy_one := _button("BuyButton", "Comprar", func() -> void: buy(item_id, 1))
	buy_one.position = Vector2(row.size.x - 104, 2)
	buy_one.size = Vector2(60, 16)
	row.add_child(buy_one)
	var buy_bulk := _button("BuyBulkButton", "x%d" % BULK_AMOUNT, func() -> void: buy(item_id, BULK_AMOUNT))
	buy_bulk.position = Vector2(row.size.x - 40, 2)
	buy_bulk.size = Vector2(40, 16)
	row.add_child(buy_bulk)
	return row


func _button(button_name: String, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(button, UiTheme.FONT_SIZE_SMALL)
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


## Mesmo ajuste do painel do totem: altura dos botoes depois de entrar na cena.
func _fit_buttons() -> void:
	if _frame == null:
		return
	for button: Button in _frame.find_children("*", "Button", true, false):
		if button.name != &"CloseButton":
			button.size = Vector2(button.size.x, 16)


func _on_coins_changed(_coins_value: int) -> void:
	_refresh()


func _refresh() -> void:
	if _frame == null:
		return
	var coins := _economy.get_coins() if _economy != null else 0
	_coins.text = "%d moedas" % coins
	if _rows != null:
		for row in _rows.get_children():
			var item_id := StringName(String(row.name).trim_prefix("Row_"))
			var price := ItemData.buy_price(item_id)
			var owned := _inventory.get_count(item_id) if _inventory != null else 0
			(row.get_node("InfoLabel") as Label).text = ("%d moedas  Tem: %d" if _scroll != null
				else "%d moedas   Você tem: %d") % [price, owned]
			var can_buy := price > 0 and coins >= price and _inventory != null and _inventory.space_for(item_id) > 0
			(row.get_node("BuyButton") as Button).disabled = not can_buy
			var bulk := row.get_node_or_null("BuyBulkButton") as Button
			if bulk != null:
				bulk.disabled = not can_buy
	if _heal_strip != null:
		var monster := GameState.get_selected_monster()
		var lead := GameState.get_lead()
		_partner_sprite.texture = MonsterSelectionScript.portrait_for(monster, lead.variant if lead != null else 0)
		_partner_name.text = monster.display_name if monster != null else "Sem parceiro"
		var wounded := PartnerCare.wounded()
		_partner_hp.text = PartnerCare.hp_text() + ("   Feridos: %d" % wounded if wounded > 0 else "")
		_heal_button.disabled = monster == null or wounded == 0
