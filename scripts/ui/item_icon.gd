class_name ItemIcon
extends RefCounted
## Como um icone de item aparece nas telas (2026-12-26): o desenho tem 32x32
## (pixel fino) e ocupa 16x16. Vale para todo TextureRect com ItemData.icon().

const ItemData := preload("res://scripts/inventory/item_data.gd")
const SIZE := Vector2(16, 16)
const MATERIAL := preload("res://assets/shaders/sharp_icon.tres")


## Acerta tamanho e nitidez (moeda e rubi: 12x12). Chamar logo depois do TextureRect.new(): com o
## desenho ja' posto, o Godot guarda 32x32 como tamanho minimo.
static func dress(rect: TextureRect, size: Vector2 = SIZE) -> void:
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rect.material = MATERIAL
	rect.size = size


## O desenho e' um icone de item?
static func is_item(texture: Texture2D) -> bool:
	return texture != null and texture.resource_path.begins_with(ItemData.ICON_DIR)


## Item, moeda ou rubi: arte em pixel fino. (As linhas de compra tambem mostram Lumons.)
static func is_fine(texture: Texture2D) -> bool:
	return is_item(texture) or texture != null and texture.resource_path.begins_with(FineBox.DIR)
