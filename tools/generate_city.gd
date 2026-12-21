extends SceneTree
## Gera a cidade grande da abertura (tools/city_art.gd): city.png e bus.png em
## assets/world/city/. A cena (scenes/world/regions/city.tscn) e' fixa e usa
## esses arquivos. Depois rode --import.

const CityArt := preload("res://tools/city_art.gd")
const DIR := "res://assets/world/city/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	CityArt.city().save_png(ProjectSettings.globalize_path(DIR + "city.png"))
	CityArt.bus().save_png(ProjectSettings.globalize_path(DIR + "bus.png"))
	print("Cidade gerada: city.png, bus.png")
	quit()
