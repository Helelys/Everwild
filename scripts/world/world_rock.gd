@tool
class_name WorldRock
extends StaticBody2D
## Pedra do mapa (2026-12-21): uma das 32 pedras de assets/environment/rocks/,
## escolhida por linha (row) e coluna (col) da imagem de referencia. A linha
## define a regra (ver Gathering):
##   1 = pedrinha e 2 = pequena, 1 golpe; 3 = media, 3 golpes;
##   4 e 5 = rochedos, que ainda nao podem ser quebrados.
## O no fica na base da pedra (Y-sort); a colisao cobre so' o pe' dela.

const TEXTURE_PATH := "res://assets/environment/rocks/rock_%d_%d.png"
## Pedras em cada linha.
const ROW_COUNTS: Array[int] = [9, 8, 6, 5, 4]
## Profundidade (px) da colisao por linha.
const DEPTHS: Array[float] = [7.0, 9.0, 12.0, 15.0, 18.0]
## A base da colisao fica 1 px abaixo do no'.
const BASE_Y := 1.0

@export_range(1, 5) var row: int = 2:
	set(value):
		row = clampi(value, 1, ROW_COUNTS.size())
		_apply()
@export_range(1, 9) var col: int = 1:
	set(value):
		col = maxi(1, value)
		_apply()
## Pedra de minerio da caverna (2026-12-21): com `ore` preenchido a imagem
## vem de OreCatalog (variante 1 a 6) e `row` segue o tamanho dela
## (CaveRules.row_for_variant), entao a regra de quebra e' a mesma.
@export var ore: StringName = &"":
	set(value):
		ore = value
		_apply()
@export_range(0, 6) var variant: int = 0:
	set(value):
		variant = clampi(value, 0, OreCatalog.VARIANTS)
		_apply()


func _ready() -> void:
	_apply()


## Tamanho da base da pedra de `for_row` com a largura `width` da imagem.
static func base_size(for_row: int, width: float) -> Vector2:
	return Vector2(maxf(8.0, width - 6.0), DEPTHS[for_row - 1])


func _apply() -> void:
	if not is_node_ready():
		return
	var path := TEXTURE_PATH % [row, mini(col, ROW_COUNTS[row - 1])]
	if ore != &"" and variant > 0:
		path = OreCatalog.texture_path(ore, variant)
	var texture := load(path) as Texture2D
	var sprite := $Sprite as Sprite2D
	# A colisao segue a pedra antiga: o desenho em pixel fino tem o mesmo tamanho.
	if not (FineNature.applies_to(self) and FineNature.dress(sprite, path, 2.0)):
		sprite.texture = texture
		sprite.scale = Vector2.ONE
		sprite.offset = Vector2(0, 2.0 - texture.get_height() * 0.5)
	var shape := RectangleShape2D.new()
	shape.size = base_size(row, texture.get_width())
	var collision := $CollisionShape2D as CollisionShape2D
	collision.shape = shape
	collision.position = Vector2(0, BASE_Y - shape.size.y * 0.5)
