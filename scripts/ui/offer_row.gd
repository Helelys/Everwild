class_name OfferRow
extends Control
## Linha de uma compra (2026-12-22): desenho, nome, detalhe e um botao. Usada
## pelos predios da Dalva e pelos Lumons do fazendeiro.

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")

const BUTTON := Vector2(64, 16)

var button: Button
var _title: Label
var _detail: Label


static func create(row_name: String, picture: Texture2D, picture_size: Vector2, row_size: Vector2,
		button_text: String, on_pressed: Callable, fine_picture: bool = false) -> OfferRow:
	var row := OfferRow.new()
	row.name = row_name
	row.size = row_size
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slot := BackpackUi.make_slot("Slot", picture_size)
	slot.position.y = (row_size.y - picture_size.y) * 0.5
	row.add_child(slot)
	var icon := TextureRect.new()
	icon.name = "Icon"
	if fine_picture or ItemIcon.is_fine(picture):
		ItemIcon.dress(icon, picture.get_size() * FineBox.UNIT)
		icon.position = ((picture_size - icon.size) * 0.5).floor()
	else:
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.size = picture_size
	icon.texture = picture
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	var left := picture_size.x + 6.0
	var width := row_size.x - left - BUTTON.x - 4.0
	row._title = row._label("TitleLabel", Vector2(left, row_size.y * 0.5 - 11.0), width, UiTheme.FONT_SIZE_BODY, Palette.HUD_INK)
	row._detail = row._label("DetailLabel", Vector2(left, row_size.y * 0.5 + 1.0), width, UiTheme.FONT_SIZE_SMALL, Palette.WOOD_SHADE)
	row.button = Button.new()
	row.button.name = "BuyButton"
	row.button.text = button_text
	row.button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_button(row.button, UiTheme.FONT_SIZE_SMALL)
	row.button.pressed.connect(on_pressed)
	row.add_child(row.button)
	row._fit_button()
	return row


## O estilo do botao so' vale depois que ele entra na tela: acerta o tamanho.
func _ready() -> void:
	_fit_button.call_deferred()


func _fit_button() -> void:
	button.size = BUTTON
	button.position = Vector2(size.x - BUTTON.x, (size.y - BUTTON.y) * 0.5)


## `reason`: por que nao da' para comprar agora ("" = pode).
func show_offer(title: String, detail: String, reason: String) -> void:
	_title.text = title
	_detail.text = detail
	button.disabled = not reason.is_empty()
	button.tooltip_text = reason


func get_detail_text() -> String:
	return _detail.text


func _label(label_name: String, at: Vector2, width: float, font_size: int, color: Color) -> Label:
	var label := BackpackUi.ink_label(label_name, "", font_size, color)
	label.position = at
	label.size = Vector2(width, 11)
	add_child(label)
	return label
