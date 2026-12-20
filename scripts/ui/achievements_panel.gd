extends Control
## Aba "Conquistas" da mochila (2026-12-20): o mesmo caderno de madeira da
## mochila e da tela de Lumons (scripts/ui/backpack_ui.gd), com a lista de
## todas as conquistas de Achievements. As desbloqueadas tem o trofeu e o
## texto escuro; as que faltam ficam apagadas, com um cadeado de pergaminho.
## So' le Achievements; nada aqui desbloqueia.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const TROPHY_ICON := preload("res://assets/ui/trophy.png")

const FRAME_SIZE := Vector2(268, 226)
const ROW_HEIGHT := 26
const LIST_RECT := Rect2(10, 24, 248, 180)

## A aba pedida pelo jogador (mochila ou Lumons).
signal tab_requested(tab: StringName)

var _frame: Control
var _count_label: Label
var _list: VBoxContainer
var _scroll: ScrollContainer


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func open() -> void:
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	refresh()
	_scroll.scroll_vertical = 0


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return visible


## "N/15" do cabecalho.
func get_count_text() -> String:
	return _count_label.text


## Linhas da lista, na ordem de Achievements.ORDER.
func get_rows() -> Array[Node]:
	return _list.get_children()


## Remonta a lista com o estado atual.
func refresh() -> void:
	_count_label.text = "%d/%d" % [Achievements.unlocked_count(), Achievements.total()]
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for id: StringName in Achievements.ORDER:
		_list.add_child(_make_row(id))


func _build() -> void:
	_frame = BackpackUi.build_frame(self, FRAME_SIZE, 0, BackpackUi.TAB_ACHIEVEMENTS,
		func(tab: StringName) -> void: tab_requested.emit(tab), close)
	var title := BackpackUi.ink_label("Title", "Conquistas", UiTheme.FONT_SIZE_SECTION)
	title.position = Vector2(14, 9)
	title.size = Vector2(180, 12)
	_frame.add_child(title)
	_count_label = BackpackUi.ink_label("CountLabel", "0/0", UiTheme.FONT_SIZE_BODY, Palette.WOOD_SHADE)
	_count_label.position = Vector2(FRAME_SIZE.x - 64, 9)
	_count_label.size = Vector2(50, 12)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(_count_label)
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.position = LIST_RECT.position
	_scroll.size = LIST_RECT.size
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_frame.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.custom_minimum_size = Vector2(LIST_RECT.size.x - 10, 0)
	_list.add_theme_constant_override("separation", 2)
	_scroll.add_child(_list)
	var hint := BackpackUi.ink_label("Hint", "Esc: fechar", UiTheme.FONT_SIZE_SMALL,
		Palette.WOOD_SHADE)
	hint.position = Vector2(14, FRAME_SIZE.y - 20)
	hint.size = Vector2(FRAME_SIZE.x - 28, 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_frame.add_child(hint)


func _make_row(id: StringName) -> Control:
	var unlocked := Achievements.is_unlocked(id)
	var row := BackpackUi.make_slot("Row_%s" % id, Vector2(LIST_RECT.size.x - 10, ROW_HEIGHT))
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set("highlighted", unlocked)
	row.set_meta(&"achievement_id", id)
	row.set_meta(&"unlocked", unlocked)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = TROPHY_ICON
	icon.position = Vector2(4, 5)
	icon.size = Vector2(16, 16)
	# Bloqueada: o trofeu vira uma silhueta escura.
	icon.modulate = Color.WHITE if unlocked else Palette.INK_DARK
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var ink: Color = Palette.HUD_INK if unlocked else Palette.WOOD_LIGHT
	var name_label := BackpackUi.ink_label("Title", Achievements.title(id), UiTheme.FONT_SIZE_BODY, ink)
	name_label.position = Vector2(24, 1)
	name_label.size = Vector2(row.size.x - 28, 12)
	row.add_child(name_label)
	var text := BackpackUi.ink_label("Description", Achievements.description(id), UiTheme.FONT_SIZE_SMALL,
		Palette.WOOD_SHADE if unlocked else Palette.WOOD_LIGHT)
	text.position = Vector2(24, 12)
	text.size = Vector2(row.size.x - 28, 11)
	row.add_child(text)
	return row
