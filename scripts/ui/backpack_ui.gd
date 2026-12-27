extends RefCounted
## Pecas compartilhadas da mochila e da tela de monstros (estilo "caderno de
## madeira"): moldura de madeira com miolo de pergaminho dividido em duas
## partes, abas no alto (Mochila, Lumons, Lumonário, Conquistas, Craft e Menu), espacos de pergaminho escuro e
## a caixa do retrato. A arte vem das pecas de FineBox (art/ui/fine); nada aqui
## guarda estado do jogo.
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
const TAB_ICON := "res://art/ui/fine/%s.png"
const TAB_ICONS := {TAB_BAG: "tab_bag", TAB_MONSTERS: "tab_monsters", TAB_LUMONARIO: "tab_lumonario",
	TAB_ACHIEVEMENTS: "trophy", TAB_CRAFT: "tab_craft", TAB_SYSTEM: "tab_system"}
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
		button.icon_texture = load(TAB_ICON % TAB_ICONS[tab]) as Texture2D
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

	var divider_y: int = 0

	func _ready() -> void:
		FineBox.dress(self)
		resized.connect(queue_redraw)

	func _draw() -> void:
		# A peca inclui a sombra, que fica 2 pixels para fora embaixo.
		FineBox.paint(get_canvas_item(), &"frame", Rect2(Vector2.ZERO, size + Vector2(0, 2)))
		if divider_y > 0:
			FineBox.paint(get_canvas_item(), &"divider", Rect2(1, divider_y - 2, size.x - 2, 6))


## Aba do alto: madeira com icone; a ativa e' mais alta e se junta a moldura.
class TabArt:
	extends Button

	var active := false
	var icon_texture: Texture2D

	func _ready() -> void:
		FineBox.bare(self)

	func _draw() -> void:
		var piece: StringName = &"tab_on" if active else (&"tab_hover" if is_hovered() else &"tab")
		var top := 0.0 if active else 3.0
		FineBox.stamp(get_canvas_item(), piece, Vector2(0, top))
		if icon_texture != null:
			var icon_size := icon_texture.get_size() * FineBox.UNIT
			draw_texture_rect(icon_texture, Rect2(Vector2((size.x - icon_size.x) * 0.5, top + 2.0).floor(), icon_size), false)


## Espaco de pergaminho escuro com bisel; dourado quando selecionado/hover.
class SlotArt:
	extends Control

	var highlighted := false:
		set(value):
			highlighted = value
			queue_redraw()

	func _ready() -> void:
		FineBox.dress(self)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var lit: bool = highlighted or get_global_rect().has_point(get_global_mouse_position())
		FineBox.paint(get_canvas_item(), &"slot_lit" if lit else &"slot", Rect2(Vector2.ZERO, size))


## Botao de fechar: plaquinha de madeira com um X vermelho.
class CloseArt:
	extends Button

	func _ready() -> void:
		FineBox.bare(self)

	func _draw() -> void:
		FineBox.stamp(get_canvas_item(), &"close_hover" if is_hovered() else &"close", Vector2.ZERO)


## Janela do retrato: ceu, nuvens, morros e grama atras de quem aparece.
class PortraitArt:
	extends Control

	func _ready() -> void:
		FineBox.dress(self)

	func _draw() -> void:
		var view := FineBox.texture(&"window")
		var area := size / FineBox.UNIT
		draw_texture_rect_region(view, Rect2(Vector2.ZERO, size),
			Rect2(Vector2((view.get_width() - area.x) * 0.5, view.get_height() - area.y).floor(), area))
		FineBox.paint(get_canvas_item(), &"window_frame", Rect2(Vector2.ZERO, size))
