class_name ProductSpot
extends InteractSpot
## Onde os produtos esperam (2026-12-22): os ninhos do galinheiro e a bancada de
## latoes do celeiro. Um desenho por produto; E ou F pegam todos (main.gd,
## _on_spot_used).

## Desenho de um produto e canto de cima/esquerda do primeiro lugar.
@export var product_texture: Texture2D
@export var product_scale: Vector2 = Vector2.ONE
@export var first_slot: Vector2 = Vector2.ZERO
@export var slot_step: Vector2 = Vector2(16, 16)
@export var columns: int = 3

var _products: Array[Sprite2D] = []


## Mostra `count` produtos, um por lugar.
func show_products(count: int) -> void:
	while _products.size() < count:
		var i := _products.size()
		var item := Sprite2D.new()
		item.name = "Product%d" % i
		item.texture = product_texture
		item.centered = false
		item.scale = product_scale
		item.position = first_slot + slot_step * Vector2(i % columns, i / columns)
		add_child(item)
		_products.append(item)
	for i in _products.size():
		_products[i].visible = i < count


func shown_products() -> int:
	return _products.filter(func(item: Sprite2D) -> bool: return item.visible).size()
