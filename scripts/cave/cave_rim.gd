class_name CaveRim
extends Node2D
## Paredes de pedra (CaveWalls) de um lugar fixo, como a Gruta das Mares: segue
## as casas de rocha da camada Walls da regiao. So' desenho, sem colisao.

@export var walls: TileMapLayer
## Tamanho do mapa em casas e semente do arranjo das pedras.
@export var map_size: Vector2i = Vector2i(30, 22)
@export var arrangement: int = 1

var _stones: Array[Dictionary] = []


func _ready() -> void:
	var open := PackedByteArray()
	open.resize(map_size.x * map_size.y)
	for y in map_size.y:
		for x in map_size.x:
			open[y * map_size.x + x] = int(walls.get_cell_source_id(Vector2i(x, y)) == -1)
	_stones = CaveWalls.rim({"seed": arrangement, "size": map_size, "open": open})
	queue_redraw()


## Pedras desenhadas (os testes conferem).
func get_stones() -> Array[Dictionary]:
	return _stones


func _draw() -> void:
	CaveWalls.draw(self, _stones)
