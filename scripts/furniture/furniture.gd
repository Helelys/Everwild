class_name Furniture
extends StaticBody2D
## Movel no chao: desenho, colisao e direcao saem do FurnitureCatalog. Quem
## pega, coloca e gira com o mouse e' o FurniturePlacer. As camas (bed.gd)
## estendem este script. Com `piece_id` vazio a cena fica como foi montada e o
## movel e' fixo.

const PIECE_GROUP: StringName = &"furniture"

## Movel do catalogo ("" = movel fixo, sem catalogo).
@export var piece_id: StringName = &""
## Giros de 90 graus (ver FurnitureCatalog.ORIENTATION_VIEWS).
@export_range(0, 3) var orientation: int = 0


func _ready() -> void:
	add_to_group(PIECE_GROUP)
	apply_piece()


## Muda a direcao do movel (0 a 3).
func set_orientation(value: int) -> void:
	orientation = posmod(value, FurnitureCatalog.ORIENTATIONS)
	apply_piece()


func is_movable() -> bool:
	return FurnitureCatalog.has_piece(piece_id)


## Area do chao ocupada, em coordenadas do mundo.
func get_footprint() -> Rect2:
	var area := FurnitureCatalog.footprint(piece_id, orientation)
	area.position += global_position
	return area


## True se o ponto (mundo) esta sobre o desenho do movel.
func contains_point(point: Vector2) -> bool:
	if not is_movable():
		return false
	var size := Vector2(FurnitureCatalog.view_size(piece_id, orientation))
	return Rect2(global_position - Vector2(size.x * 0.5, size.y), size).has_point(point)


## Aplica o desenho e a colisao do catalogo.
func apply_piece() -> void:
	if not is_movable() or get_node_or_null("Sprite") == null:
		return
	dress_sprite(get_node("Sprite") as Sprite2D, piece_id, orientation)
	var area := FurnitureCatalog.footprint(piece_id, orientation)
	var shape := RectangleShape2D.new()
	shape.size = area.size
	var node := get_node("CollisionShape2D") as CollisionShape2D
	node.shape = shape
	node.position = area.get_center()


## Veste um Sprite2D com a vista certa do movel (tambem usado pela previa).
static func dress_sprite(sprite: Sprite2D, id: StringName, facing: int) -> void:
	var strip := FurnitureCatalog.texture(id)
	sprite.scale = FineSprite.SCALE
	sprite.texture = strip
	sprite.hframes = 3
	sprite.frame = FurnitureCatalog.ORIENTATION_VIEWS[facing]
	# A vista de lado tem a cabeceira a esquerda (direcao 3).
	sprite.flip_h = facing == 1
	sprite.offset = Vector2(0, -strip.get_height() * 0.5)
