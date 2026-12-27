class_name GreenhouseInterior
extends RegionBase
## Estufa da vila (2026-12-23): dois canteiros prontos onde qualquer cultura
## cresce em qualquer estacao (FarmingField.any_season). Os lotes sao fixos: a
## enxada nao abre outros. O jogo salvo guarda o que esta' plantado.

const FarmingFieldScript := preload("res://scripts/farming/farming_field.gd")

## Canteiros, em casas de 16 px (o desenho da sala tem a mesma medida).
const BEDS: Array[Rect2i] = [Rect2i(5, 4, 4, 5), Rect2i(11, 4, 4, 5)]


func _ready() -> void:
	super()
	var field := get_node("FarmingField") as FarmingFieldScript
	for bed in BEDS:
		for y in range(bed.position.y, bed.end.y):
			for x in range(bed.position.x, bed.end.x):
				field.add_plot(Vector2i(x, y))
