extends RefCounted
## Pecas compartilhadas da mochila e da tela de monstros (estilo "caderno de
## madeira"): moldura de madeira com miolo de pergaminho dividido em duas
## partes, abas no alto (Mochila, Lumons, Lumonário, Conquistas, Craft e Menu), espacos de pergaminho escuro e
## a caixa do retrato. Tudo desenhado em retangulos de 1 px com tokens da
## paleta (PAL-01); nada aqui guarda estado do jogo.
##
## Uso: BackpackUi.build_frame(panel, size, divider_y, active_tab) devolve o
## no "Frame" ja' centralizado; os paineis montam o conteudo dentro dele.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")

## Abas na ordem em que aparecem.
const TAB_BAG: StringName = &"bag"
const TAB_MONSTERS: StringName = &"monsters"
const TAB_LUMONARIO: StringName = &"lumonario"
const TAB_ACHIEVEMENTS: StringName = &"achievements"
const TAB_CRAFT: StringName = &"craft"
const TAB_SYSTEM: StringName = &"system"
const TABS: Array[StringName] = [TAB_BAG, TAB_MONSTERS, TAB_LUMONARIO, TAB_ACHIEVEMENTS, TAB_CRAFT, TAB_SYSTEM]
const TAB_SIZE := Vector2(26, 20)
const TAB_GAP := 2
const CLOSE_SIZE := Vector2(16, 16)
const TAB_ICONS := {
	TAB_BAG: "res://assets/farming/harvest_carrot.png",
	TAB_MONSTERS: "res://assets/ui/ruby.png",
	TAB_LUMONARIO: "res://art/ui/sprites/lumonario_tab.png",
	TAB_ACHIEVEMENTS: "res://assets/ui/trophy.png",
	TAB_CRAFT: "res://assets/objects/crafting/workbench_wood_icon.png",
	TAB_SYSTEM: "res://assets/ui/title/icon_options.png",
}
const TAB_HINTS := {TAB_BAG: "Mochila (I)", TAB_MONSTERS: "Lumons (R)", TAB_LUMONARIO: "Lumonário", TAB_ACHIEVEMENTS: "Conquistas",
	TAB_CRAFT: "Craft", TAB_SYSTEM: "Menu"}


## Moldura centralizada no painel. Emite tab_pressed(tab) via o sinal do
## botao de cada aba (o painel decide o que fazer).
static func build_frame(panel: Control, frame_size: Vector2, divider_y: int, active_tab: StringName,
		on_tab: Callable, on_close: Callable = Callable()) -> Control:
	var frame := FrameArt.new()
	frame.name = "Frame"
	frame.divider_y = divider_y
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -frame_size.x / 2.0
	frame.offset_right = frame_size.x / 2.0
	frame.offset_top = -frame_size.y / 2.0 + TAB_SIZE.y / 2.0
	frame.offset_bottom = frame_size.y / 2.0 + TAB_SIZE.y / 2.0
	frame.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_child(frame)
	var x := 10
	for tab: StringName in TABS:
		var button := TabArt.new()
		button.name = "Tab_" + String(tab)
		button.active = tab == active_tab
		button.icon_texture = load(TAB_ICONS[tab]) as Texture2D
		button.tooltip_text = TAB_HINTS[tab]
		button.position = Vector2(x, -TAB_SIZE.y + 4)
		button.size = TAB_SIZE
		button.focus_mode = Control.FOCUS_NONE
		if on_tab.is_valid():
			button.pressed.connect(on_tab.bind(tab))
		frame.add_child(button)
		x += int(TAB_SIZE.x) + TAB_GAP
	# Botao de fechar no canto de cima, por fora do pergaminho.
	var close := CloseArt.new()
	close.name = "CloseButton"
	close.tooltip_text = "Fechar (Esc)"
	close.position = Vector2(frame_size.x - CLOSE_SIZE.x - 4, -CLOSE_SIZE.y + 3)
	close.size = CLOSE_SIZE
	close.focus_mode = Control.FOCUS_NONE
	if on_close.is_valid():
		close.pressed.connect(on_close)
	frame.add_child(close)
	return frame


## Espaco de item/monstro (pergaminho escuro com bisel). Filhos vao dentro.
static func make_slot(slot_name: String, slot_size: Vector2) -> Control:
	var slot := SlotArt.new()
	slot.name = slot_name
	slot.custom_minimum_size = slot_size
	slot.size = slot_size
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	return slot


## Caixa do retrato (ceu claro com chao de grama, como uma janela).
static func make_portrait_box(box_name: String, box_size: Vector2) -> Control:
	var box := PortraitArt.new()
	box.name = box_name
	box.size = box_size
	box.custom_minimum_size = box_size
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


## Rotulo de texto sobre o pergaminho (tinta escura, sem contorno).
static func ink_label(label_name: String, text: String, font_size: int,
		color: Color = Palette.HUD_INK) -> Label:
	var label := Label.new()
	label.name = label_name
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	return label


## Moldura de madeira + pergaminho com uma linha divisoria em divider_y.
class FrameArt:
	extends Control
	func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
		if w > 0 and h > 0:
			draw_rect(Rect2(x, y, w, h), color)

	var divider_y: int = 0

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Sombra, contorno com cantos aparados e madeira de 4 px.
		_r(3, h, w - 6, 2, Palette.WOOD_DEEP)
		_r(2, 0, w - 4, h, Palette.INK_DARK)
		_r(0, 2, w, h - 4, Palette.INK_DARK)
		_r(1, 1, w - 2, h - 2, Palette.INK_DARK)
		_r(2, 2, w - 4, h - 4, Palette.WOOD_MID)
		_r(3, 2, w - 6, 1, Palette.WOOD_LIGHT)
		_r(2, 3, 1, h - 6, Palette.WOOD_LIGHT)
		_r(3, h - 3, w - 6, 1, Palette.WOOD_SHADE)
		_r(w - 3, 3, 1, h - 6, Palette.WOOD_SHADE)
		_r(5, 5, w - 10, h - 10, Palette.WOOD_SHADE)
		# Pergaminho interno.
		_r(6, 6, w - 12, h - 12, Palette.HUD_PAPER)
		_r(6, 6, w - 12, 1, Palette.HUD_PAPER_LIGHT)
		_r(6, h - 7, w - 12, 1, Palette.HUD_PAPER_SHADE)
		# Divisoria de madeira entre a parte de cima e a de baixo.
		if divider_y > 0:
			_r(2, divider_y - 2, w - 4, 5, Palette.INK_DARK)
			_r(2, divider_y - 1, w - 4, 3, Palette.WOOD_MID)
			_r(2, divider_y - 1, w - 4, 1, Palette.WOOD_LIGHT)
			for p: float in [4.0, w - 5.0]:
				_r(p, divider_y, 1, 1, Palette.GOLD_SHADE)
		# Pregos dourados nos cantos.
		for p: Vector2 in [Vector2(3, 3), Vector2(w - 4, 3), Vector2(3, h - 4), Vector2(w - 4, h - 4)]:
			_r(p.x, p.y, 1, 1, Palette.GOLD)


## Aba do alto: madeira com icone; a ativa e' mais alta e se junta a moldura.
class TabArt:
	extends Button
	func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
		if w > 0 and h > 0:
			draw_rect(Rect2(x, y, w, h), color)

	var active := false
	var icon_texture: Texture2D

	func _ready() -> void:
		flat = true
		text = ""
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var w := size.x
		var h := size.y + (2.0 if active else 0.0)
		var top := 0.0 if active else 3.0
		_r(1, top, w - 2, h - top, Palette.INK_DARK)
		_r(0, top + 1, w, h - top - 1, Palette.INK_DARK)
		var body: Color = Palette.WOOD_LIGHT if active or is_hovered() else Palette.WOOD_MID
		_r(2, top + 2, w - 4, h - top - 2, body)
		_r(2, top + 2, w - 4, 1, Palette.GOLD_SHADE if active else Palette.WOOD_LIGHT)
		_r(w - 3, top + 3, 1, h - top - 3, Palette.WOOD_SHADE)
		if icon_texture != null:
			var icon_size := Vector2(16, 16)
			var at := Vector2(floor((w - icon_size.x) / 2.0), top + floor((h - top - icon_size.y) / 2.0))
			draw_texture_rect(icon_texture, Rect2(at, icon_size), false)


## Espaco de pergaminho escuro com bisel; dourado quando selecionado/hover.
class SlotArt:
	extends Control
	func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
		if w > 0 and h > 0:
			draw_rect(Rect2(x, y, w, h), color)

	var highlighted := false:
		set(value):
			highlighted = value
			queue_redraw()

	func _ready() -> void:
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var lit: bool = highlighted or get_global_rect().has_point(get_global_mouse_position())
		_r(0, 0, w, h, Palette.GOLD if lit else Palette.WOOD_SHADE)
		_r(1, 1, w - 2, h - 2, Palette.HUD_PAPER_SHADE)
		_r(1, 1, w - 2, 1, Palette.WOOD_LIGHT)
		_r(1, 1, 1, h - 2, Palette.WOOD_LIGHT)
		_r(2, h - 2, w - 3, 1, Palette.HUD_PAPER_LIGHT)
		_r(w - 2, 2, 1, h - 3, Palette.HUD_PAPER_LIGHT)


## Botao de fechar: plaquinha de madeira com um X vermelho de pixels.
class CloseArt:
	extends Button

	func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
		if w > 0 and h > 0:
			draw_rect(Rect2(x, y, w, h), color)

	func _ready() -> void:
		flat = true
		text = ""
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		_r(1, 0, w - 2, h, Palette.INK_DARK)
		_r(0, 1, w, h - 2, Palette.INK_DARK)
		_r(1, 1, w - 2, h - 2, Palette.WOOD_LIGHT if is_hovered() else Palette.WOOD_MID)
		_r(2, 1, w - 4, 1, Palette.GOLD_SHADE)
		var mark: Color = Palette.TEXT_DANGER if is_hovered() else Palette.ELEM_FIRE
		for i in range(4, int(w) - 4):
			_r(i, i, 2, 1, mark)
			_r(w - i - 2, i, 2, 1, mark)


## Janela do retrato: ceu, sol baixo e uma faixa de grama.
class PortraitArt:
	extends Control
	func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
		if w > 0 and h > 0:
			draw_rect(Rect2(x, y, w, h), color)


	func _draw() -> void:
		var w := size.x
		var h := size.y
		_r(0, 0, w, h, Palette.INK_DARK)
		_r(1, 1, w - 2, h - 2, Palette.WOOD_MID)
		_r(2, 2, w - 4, h - 4, Palette.BLUEBELL_LIGHT)
		_r(2, 2, w - 4, floor((h - 4) / 3.0), Palette.BLUEBELL_MID)
		_r(2, h - 12, w - 4, 10, Palette.GRASS_BASE)
		_r(2, h - 12, w - 4, 1, Palette.GRASS_LIGHT)
		_r(2, h - 4, w - 4, 2, Palette.GRASS_DARK)

