extends Control
## Quadro da praca (2026-12-23): os projetos da vila a' esquerda e, a' direita,
## o que o escolhido pede, com um botao de entrega por pedido. Regras em
## VillageProjects. Abre pelo quadro (main.gd) e fecha com E/Esc ou no X.

signal closed
## A ultima entrega foi feita: a obra comecou (main.gd atualiza o mapa).
signal project_started(id: StringName)

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const ItemData := preload("res://scripts/inventory/item_data.gd")

const FRAME := Vector2(452, 250)
const CARD := Vector2(146, 46)
const PICTURE := Vector2(44, 36)
const DETAIL_X := 166.0
const DETAIL_WIDTH := 274.0
const NEED_ROW := Vector2(274, 32)
const NEED_PICTURE := Vector2(26, 26)
const PIC_PATH := "res://art/village/sprites/pic_%s.png"
const SWAP_BUTTON := Vector2(42, 16)
const STAGE_NAMES := {
	VillageProjects.Stage.LOCKED: "Trancado", VillageProjects.Stage.OPEN: "Aberto",
	VillageProjects.Stage.BUILDING: "Em obra", VillageProjects.Stage.DONE: "Pronto",
}

var _inventory: Inventory
var _economy: Economy
var _selected: StringName = VillageProjects.PIER
## Qual rubi do bau de almas vai na proxima entrega.
var _ruby: int = 0
var _frame: Control
var _cards: Dictionary = {}
var _detail: Control
var _rows: Array[OfferRow] = []
var _message: Label


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(inventory: Inventory, economy: Economy) -> void:
	_inventory = inventory
	_economy = economy


func open() -> void:
	_build()
	visible = true
	select(_selected)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func get_selected() -> StringName:
	return _selected


func get_row(index: int) -> OfferRow:
	return _rows[index] if index < _rows.size() else null


func get_message_text() -> String:
	return _message.text if _message != null else ""


## Mostra um projeto (clique no cartao; os testes chamam direto).
func select(id: StringName) -> void:
	_selected = id
	_message.text = ""
	_refresh()


## Entrega um tanto do pedido (botao da linha; os testes chamam direto).
func deliver(index: int) -> Dictionary:
	var souls := GameState.get_soul_inventory().get_souls()
	var ruby: StringName = souls[_ruby % souls.size()].monster_id if not souls.is_empty() else &""
	var result := VillageProjects.deliver(_selected, index, _inventory, _economy, ruby)
	_refresh()
	_message.text = String(result["message"])
	if result["finished"]:
		SfxPlayer.play(&"upgrade")
		project_started.emit(_selected)
	return result


## Escolhe o proximo rubi do bau (botao Trocar).
func next_ruby() -> void:
	_ruby += 1
	_refresh()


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
	_add_label(_frame, "Title", "Projetos da vila", Rect2(12, 8, 180, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	_cards.clear()
	for id in VillageConfig.shared().ids():
		_add_card(id)
	_message = _add_label(_frame, "MessageLabel", "", Rect2(DETAIL_X, FRAME.y - 32, DETAIL_WIDTH, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	var footer := _add_label(_frame, "FooterHint", "E / Esc: fechar", Rect2(DETAIL_X, FRAME.y - 18, DETAIL_WIDTH, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_MID)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_card(id: StringName) -> void:
	var card := Button.new()
	card.name = "Card_%s" % id
	card.focus_mode = Control.FOCUS_NONE
	card.position = Vector2(12, 28 + (CARD.y + 6) * _cards.size())
	card.size = CARD
	card.pressed.connect(select.bind(id))
	_frame.add_child(card)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = load(PIC_PATH % id)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.position = Vector2(5, 5)
	picture.size = PICTURE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(picture)
	var title := _add_label(card, "NameLabel", VillageConfig.shared().project(id)["name"], Rect2(54, 5, 88, 24), UiTheme.FONT_SIZE_SMALL, Palette.HUD_INK)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# A quebra de linha so' reduz a largura minima no fim do quadro.
	title.set_deferred(&"size", Vector2(88, 24))
	_add_label(card, "StageLabel", "", Rect2(54, 31, 88, 10), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	_cards[id] = card


func _add_label(parent: Control, label_name: String, text: String, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, text, font_size, color)
	# O tamanho vem depois de entrar na tela: so' ali vale a fonte do tema.
	parent.add_child(label)
	label.position = rect.position
	label.size = rect.size
	return label


# ------------------------------------------------------------------- conteudo

func _refresh() -> void:
	for id: StringName in _cards:
		var card := _cards[id] as Button
		for state: String in ["normal", "hover", "pressed"]:
			card.add_theme_stylebox_override(state, _card_box(id == _selected, state != "normal"))
		var stage := VillageProjects.stage(id)
		(card.get_node("StageLabel") as Label).text = STAGE_NAMES[stage] if stage != VillageProjects.Stage.OPEN \
			else "%d%% entregue" % _percent(id)
		(card.get_node("Picture") as TextureRect).modulate = Color(Color.WHITE, 0.45 if stage == VillageProjects.Stage.LOCKED else 1.0)
	_show_detail()


func _card_box(selected: bool, hovered: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.HUD_PAPER_LIGHT if selected or hovered else Palette.HUD_PAPER
	box.border_color = Palette.GOLD_SHADE if selected else Palette.WOOD_MID
	box.set_border_width_all(2 if selected else 1)
	return box


func _percent(id: StringName) -> int:
	var total := 0.0
	var needs := VillageProjects.needs(id)
	for index in needs.size():
		total += VillageProjects.delivered(id, index) / float(needs[index]["amount"])
	return floori(total / needs.size() * 100.0)


func _show_detail() -> void:
	if _detail != null:
		_frame.remove_child(_detail)
		_detail.queue_free()
	_detail = Control.new()
	_detail.name = "Detail"
	_detail.position = Vector2(DETAIL_X, 28)
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_detail)
	_rows.clear()
	var data := VillageConfig.shared().project(_selected)
	_add_label(_detail, "NameLabel", data["name"], Rect2(0, 0, DETAIL_WIDTH, 12), UiTheme.FONT_SIZE_TITLE, Palette.HUD_INK)
	var text := _add_label(_detail, "TextLabel", data["text"], Rect2(0, 15, DETAIL_WIDTH, 22), UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var reward := _add_label(_detail, "RewardLabel", "Libera: %s" % data["reward"], Rect2(0, 39, DETAIL_WIDTH, 22), UiTheme.FONT_SIZE_SMALL, Palette.GOLD_SHADE)
	reward.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	match VillageProjects.stage(_selected):
		VillageProjects.Stage.LOCKED:
			var names: Array[String] = []
			for other: StringName in data["requires"]:
				if not VillageProjects.is_done(other):
					names.append(VillageConfig.shared().project(other)["name"])
			_state_text("Antes, termine: %s." % ", ".join(names))
		VillageProjects.Stage.BUILDING:
			_state_text("Tudo entregue! Fica pronto amanhã de manhã.")
		VillageProjects.Stage.DONE:
			_state_text("Projeto pronto. Obrigado pela ajuda!")
		_:
			for index in VillageProjects.needs(_selected).size():
				_add_need(index)


func _state_text(text: String) -> void:
	var label := _add_label(_detail, "StateLabel", text, Rect2(0, 72, DETAIL_WIDTH, 40), UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _add_need(index: int) -> void:
	var need: Dictionary = VillageProjects.needs(_selected)[index]
	var amount := VillageProjects.next_amount(_selected, index, _inventory, _economy)
	var left := VillageProjects.remaining(_selected, index)
	var row := OfferRow.create("Need_%d" % index, VillageProjects.need_icon(need), NEED_PICTURE, NEED_ROW,
		"Completo" if left == 0 else "Entregar %d" % maxi(amount, 1), deliver.bind(index))
	row.position = Vector2(0, 66 + (NEED_ROW.y + 4) * index)
	_detail.add_child(row)
	row.show_offer("%s  %d / %d" % [VillageProjects.need_name(need), VillageProjects.delivered(_selected, index), int(need["amount"])],
		"" if left == 0 else _need_detail(need), VillageProjects.blocker(_selected, index, _inventory, _economy))
	_rows.append(row)
	if need["kind"] == VillageConfig.KIND_RUBY and left > 0 and GameState.get_soul_inventory().count() > 1:
		var swap := Button.new()
		swap.name = "SwapButton"
		swap.text = "Trocar"
		UiTheme.style_button(swap, UiTheme.FONT_SIZE_SMALL)
		swap.pressed.connect(next_ruby)
		row.add_child(swap)
		swap.position = Vector2(NEED_ROW.x - OfferRow.BUTTON.x - SWAP_BUTTON.x - 4, (NEED_ROW.y - SWAP_BUTTON.y) * 0.5)
		swap.size = SWAP_BUTTON


## Quanto ha' e o que sai primeiro (nenhum item vai sem o jogador ver qual).
func _need_detail(need: Dictionary) -> String:
	var have := VillageProjects.owned(need, _inventory, _economy)
	if have == 0:
		return "Você não tem."
	match need["kind"]:
		VillageConfig.KIND_COINS, VillageConfig.KIND_ITEM:
			return "Você tem %d." % have
		VillageConfig.KIND_RUBY:
			var souls := GameState.get_soul_inventory().get_souls()
			return "Vai: %s" % MonsterCatalog.get_monster(souls[_ruby % souls.size()].monster_id).display_name
	return "Você tem %d. Vai: %s" % [have, ItemData.display_name(VillageProjects.matching_items(need, _inventory)[0])]
