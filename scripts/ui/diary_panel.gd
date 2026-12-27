extends Control
## Diario de Aurora (2026-12-23): a' esquerda "Agora" e as paginas achadas; a'
## direita o objetivo, a oferenda do capitulo ou o texto da pagina. Abre com J
## em qualquer lugar (so' leitura) e na arvore de pedra (com os botoes de
## entrega ligados). Regras em MainQuest.

signal closed
## A oferenda do capitulo ficou completa (main.gd mostra a cena).
signal offering_finished

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const FRAME := Vector2(452, 250)
const TAB := Vector2(130, 22)
const DETAIL_X := 154.0
const DETAIL_WIDTH := 284.0
const NEED_ROW := Vector2(284, 32)
const NEED_PICTURE := Vector2(26, 26)
const PORTRAIT := Vector2(72, 72)
const PORTRAIT_PATH := "res://art/%s/%s_portrait.png"
const NOW := 0
const AT_TREE_ONLY := "Entregue na árvore de pedra."
const AT_CRYPT_ONLY := "Entregue na porta da cripta."
const LANTERN_ART := "res://art/farm/cemetery/aurora_lamp.png"
const LANTERN_SIZE := Vector2(24, 32)
const FIFTH_OFFER := "A porta pede o que se deixa para quem viaja: um prato feito por você e o melhor da sua terra."
const DONE_TEXT := "O vale acordou. O que os Guardiões fazem pela sua fazenda:"

var _inventory: Inventory
var _at_tree := false
var _selected := NOW
var _frame: Control
var _tabs: Array[Button] = []
var _detail: Control
var _rows: Array[OfferRow] = []
var _message: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory) -> void:
	_inventory = inventory


## at_tree: aberto na arvore, da' para entregar.
func open(at_tree: bool) -> void:
	_at_tree = at_tree
	_build()
	visible = true
	select(NOW)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_row(index: int) -> OfferRow:
	return _rows[index] if index < _rows.size() else null


func get_tab_count() -> int:
	return _tabs.size()


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Mostra "Agora" (0) ou uma pagina (1 em diante).
func select(index: int) -> void:
	_selected = index
	_message.text = ""
	_refresh()


## Entrega um tanto do pedido (botao da linha; os testes chamam direto).
func deliver(index: int) -> Dictionary:
	if not _at_tree:
		return {"performed": false, "message": _elsewhere(), "finished": false}
	var result: Dictionary = _offering().deliver(index, _inventory)
	if result["finished"]:
		close()
		offering_finished.emit()
		return result
	_refresh()
	_message.text = String(result["message"])
	return result


# ------------------------------------------------------------------- montagem

func _build() -> void:
	if _frame != null:
		remove_child(_frame)
		_frame.queue_free()
		_detail = null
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
	_add_label(_frame, "Title", "O Coração do Vale", Rect2(12, 8, 180, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_tabs.clear()
	_add_tab("Agora")
	for page in MainQuest.pages():
		_add_tab(page["title"])
	_message = _add_label(_frame, "MessageLabel", "", Rect2(DETAIL_X, FRAME.y - 18, 180, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label(_frame, "FooterHint", "E / Esc: fechar", Rect2(FRAME.x - 104, FRAME.y - 18, 90, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_tab(text: String) -> void:
	var tab := Button.new()
	tab.name = "Tab_%d" % _tabs.size()
	tab.focus_mode = Control.FOCUS_NONE
	tab.position = Vector2(12, 30 + (TAB.y + 4) * _tabs.size())
	tab.size = TAB
	tab.pressed.connect(select.bind(_tabs.size()))
	_frame.add_child(tab)
	_add_label(tab, "NameLabel", text, Rect2(8, 5, TAB.x - 16, 12), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	_tabs.append(tab)


func _add_label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	# O tamanho vem depois de entrar na tela: so' ali vale a fonte do tema.
	parent.add_child(label)
	label.position = rect.position
	label.size = rect.size
	return label


func _add_text(label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := _add_label(_detail, label_name, text, rect, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_deferred(&"size", rect.size)
	return label


# ------------------------------------------------------------------- conteudo

func _refresh() -> void:
	for index in _tabs.size():
		for state: String in ["normal", "hover", "pressed"]:
			_tabs[index].add_theme_stylebox_override(state, UiTheme.paper_card_box(index == _selected, state != "normal"))
	if _detail != null:
		_frame.remove_child(_detail)
		_detail.queue_free()
	_detail = Control.new()
	_detail.name = "Detail"
	_detail.position = Vector2(DETAIL_X, 28)
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_detail)
	_rows.clear()
	if _selected != NOW:
		var page := MainQuest.pages()[_selected - 1]
		_add_label(_detail, "NameLabel", page["title"], Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
		_add_text("PageLabel", page["text"], Rect2(0, 20, DETAIL_WIDTH, 170), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	elif FifthQuest.is_open() and not FifthQuest.is_done():
		_show_fifth()
	elif MainQuest.is_done():
		_show_done()
	elif MainQuest.in_chapters():
		_show_chapter()
	else:
		_add_label(_detail, "NameLabel", "Prólogo", Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
		_add_text("TextLabel", MainQuest.quest_text(), Rect2(0, 20, DETAIL_WIDTH, 40), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	# A historia do Anselmo pode andar antes do capitulo do mar.
	var fisher := ThalassorQuest.quest_text(GameState.get_thalassor_stage())
	if _selected == NOW and not fisher.is_empty() and fisher != MainQuest.quest_text():
		_add_label(_detail, "FisherLabel", "Também: %s" % fisher, Rect2(0, 202, DETAIL_WIDTH, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)




func _show_done() -> void:
	_add_label(_detail, "NameLabel", "O coração bate", Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	var lines: Array[String] = [DONE_TEXT, ""]
	for data in MainQuestConfig.shared().chapters:
		lines.append("- %s" % data["reward"])
	_add_text("TextLabel", "\n".join(lines), Rect2(0, 20, DETAIL_WIDTH, 120), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	if not FifthQuest.has_lantern():
		return
	var lantern := TextureRect.new()
	lantern.name = "Lantern"
	lantern.texture = load(LANTERN_ART)
	lantern.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lantern.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lantern.position = Vector2(4, 146)
	lantern.size = LANTERN_SIZE
	lantern.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_child(lantern)
	var left := LANTERN_SIZE.x + 14.0
	_add_label(_detail, "LanternLabel", FifthQuest.LANTERN_NAME, Rect2(left, 146, DETAIL_WIDTH - left, 12), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	_add_text("LanternText", FifthQuest.LANTERN_TEXT, Rect2(left, 160, DETAIL_WIDTH - left, 34), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)


## O Quinto Guardiao: o que fazer agora e, na porta da cripta, a oferenda.
func _show_fifth() -> void:
	_add_label(_detail, "NameLabel", FifthQuest.TITLE, Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_add_text("TextLabel", FIFTH_OFFER if FifthQuest.at_step(FifthQuest.Step.OFFER) else FifthQuest.quest_text(),
		Rect2(0, 18, DETAIL_WIDTH, 34), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	if FifthQuest.at_step(FifthQuest.Step.OFFER):
		for index in FifthQuest.needs().size():
			_add_need(index)
	if FifthQuest.step() >= FifthQuest.Step.OFFER:
		_add_guardian(FifthQuest.boss(), FifthQuest.TITLE, FifthQuest.step() > FifthQuest.Step.GUARDIAN)


func _show_chapter() -> void:
	var data := MainQuest.chapter_data()
	var offering := MainQuest.step() == MainQuest.Step.OFFER
	_add_label(_detail, "NameLabel", "Capítulo %d: %s" % [MainQuest.chapter() + 1, data["name"]],
		Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_add_text("TextLabel", data["intro"] if offering else MainQuest.quest_text(), Rect2(0, 18, DETAIL_WIDTH, 34), UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	if offering:
		for index in MainQuest.needs().size():
			_add_need(index)
	var left := _add_guardian(MainQuest.boss(), "Guardião", MainQuest.step() == MainQuest.Step.RETURN)
	_add_text("RewardLabel", "A fazenda ganha: %s" % data["reward"], Rect2(left, 158, DETAIL_WIDTH - left, 34), UiTheme.FONT_SIZE_BODY, Palette.GOLD_SHADE)


## Retrato e nivel do chefe. Devolve onde comeca o texto ao lado dele.
func _add_guardian(boss: Dictionary, title: String, beaten: bool) -> float:
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = load(PORTRAIT_PATH % [boss["id"], boss["id"]])
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2(0, 128)
	portrait.size = PORTRAIT
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Ate' ser vencido, so' a silhueta.
	portrait.modulate = Color.WHITE if beaten else Palette.INK_DARK
	_detail.add_child(portrait)
	var left := PORTRAIT.x + 10.0
	_add_label(_detail, "GuardianLabel", "%s: %s, nível %d" % [title, MonsterCatalog.get_monster(boss["id"]).display_name, int(boss["level"])],
		Rect2(left, 142, DETAIL_WIDTH - left, 12), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	return left


## Regras da oferenda em aberto: MainQuest ou FifthQuest, com os mesmos nomes.
func _offering() -> GDScript:
	return FifthQuest if FifthQuest.is_open() else MainQuest


func _elsewhere() -> String:
	return AT_CRYPT_ONLY if FifthQuest.is_open() else AT_TREE_ONLY


func _add_need(index: int) -> void:
	var rules := _offering()
	var need: Dictionary = rules.needs()[index]
	var left: int = rules.remaining(index)
	var amount := maxi(rules.next_amount(index, _inventory), 1)
	var row := OfferRow.create("Need_%d" % index, VillageProjects.need_icon(need), NEED_PICTURE, NEED_ROW,
		"Completo" if left == 0 else "Entregar %d" % amount, deliver.bind(index))
	row.position = Vector2(0, 54 + (NEED_ROW.y + 3) * index)
	_detail.add_child(row)
	var have := VillageProjects.owned(need, _inventory, null)
	var detail := "" if left == 0 else "Você não tem." if have == 0 else "Você tem %d." % have
	if left > 0 and have > 0 and need["kind"] != VillageConfig.KIND_ITEM:
		detail += " Vai: %s" % ItemData.display_name(VillageProjects.matching_items(need, _inventory)[0])
	row.show_offer("%s  %d / %d" % [VillageProjects.need_name(need), rules.delivered(index), int(need["amount"])],
		detail, rules.blocker(index, _inventory) if _at_tree else _elsewhere())
	_rows.append(row)
