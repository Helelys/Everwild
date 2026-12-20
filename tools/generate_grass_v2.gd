extends SceneTree
## Regrava so' os tiles de grama (tools/grass_art.gd) nos atlas, sem refazer o
## resto da arte:
##   godot --headless --path . --script res://tools/generate_grass_v2.gd
##   godot --headless --path . --import
## Fazenda (tileset_atlas.png): chao 0..3 da linha 0 e tufos (3,2) e (4,2).
## Floresta (forest_atlas.png): chao 0..3 da linha 0, tufos (4,2) e (5,2) e o
## capim das manchas de encontro (8..15, 2).
## Depois rode tools/rebuild_farm_v2.gd -- art: o pe' do paredao copia a grama.

const GrassArt := preload("res://tools/grass_art.gd")
const FARM_ATLAS := "res://assets/environment/tileset_atlas.png"
const FOREST_ATLAS := "res://assets/environment/forest_atlas.png"


func _initialize() -> void:
	var farm := _load(FARM_ATLAS)
	for i in 4:
		_put(farm, GrassArt.farm_ground(i), Vector2i(i, 0))
	_put(farm, GrassArt.farm_tuft(0), Vector2i(3, 2))
	_put(farm, GrassArt.farm_tuft(1), Vector2i(4, 2))
	farm.save_png(ProjectSettings.globalize_path(FARM_ATLAS))
	print("Gerado: ", FARM_ATLAS)
	var forest := _load(FOREST_ATLAS)
	for i in 4:
		_put(forest, GrassArt.forest_ground(i), Vector2i(i, 0))
	_put(forest, GrassArt.forest_tuft(0), Vector2i(4, 2))
	_put(forest, GrassArt.forest_tuft(1), Vector2i(5, 2))
	for i in 8:
		_put(forest, GrassArt.encounter(i), Vector2i(8 + i, 2))
	forest.save_png(ProjectSettings.globalize_path(FOREST_ATLAS))
	print("Gerado: ", FOREST_ATLAS)
	quit()


func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img


func _put(atlas: Image, tile: Image, cell: Vector2i) -> void:
	var at := cell * 16
	atlas.fill_rect(Rect2i(at, Vector2i(16, 16)), Color(0, 0, 0, 0))
	atlas.blit_rect(tile, Rect2i(0, 0, 16, 16), at)
