class_name BackdropRegion
extends RegionBase
## Regiao pintada numa imagem so', sem tiles nem colisao (2026-12-21): a cidade
## grande da abertura (scenes/world/regions/city.tscn), so' para cutscenes. O
## tamanho do mapa (limites da camera) vem de map_size.

@export var map_size: Vector2 = Vector2(320, 180)


func get_map_rect() -> Rect2:
	return Rect2(Vector2.ZERO, map_size)
