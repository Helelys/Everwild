class_name StepSurface
extends RefCounted
## Em que chao o jogador pisa (2026-12-24), para escolher o som do passo.
##
## Os mapas sao camadas de desenho: o chao de baixo e' terra e a grama, a areia,
## a praca e o pier sao sprites por cima. Vale a camada mais alta com um pixel
## visivel debaixo dos pes; sem nenhuma, o chao proprio da regiao.

const GRASS: StringName = &"step_grass"
const DIRT: StringName = &"step_dirt"
const WOOD: StringName = &"step_wood"
const STONE: StringName = &"step_stone"
const SAND: StringName = &"step_sand"
const WATER: StringName = &"step_water"

## Camadas de desenho, da mais alta para a mais baixa.
const LAYERS: Array[Array] = [["Pier", WOOD], ["PlazaFloor", STONE], ["GrassOverlay", GRASS], ["Sand", SAND]]
## Chao das regioes sem camada debaixo dos pes. Fora da tabela: madeira dentro
## de casa, terra do lado de fora.
const REGIONS := {
	&"farm": DIRT, &"forest": DIRT, &"town": DIRT, &"mountain": DIRT, &"beach": SAND, &"greenhouse": DIRT,
	&"coop": DIRT, &"barn": DIRT, &"city": STONE, &"cave": STONE, &"tidal_grotto": STONE, &"volcano": STONE, &"cemetery": DIRT, &"crypt": STONE,
	&"smithy": STONE, &"hospital": STONE,
}
const VISIBLE_ALPHA := 0.5

## Textura -> imagem ja' lida (ler da placa de video a cada passo seria caro).
static var _images := {}


## Som do passo em `at` (posicao global dos pes).
static func at(region: Node2D, region_id: StringName, at_position: Vector2) -> StringName:
	if region == null:
		return DIRT
	if StonePathLayer.has_path(region, Vector2i(((at_position - region.global_position) / PlacementGrid.CELL).floor())):
		return STONE
	var puddles := region.get_node_or_null(^"Puddles")
	if puddles != null:
		for puddle in puddles.get_children():
			if _covers(puddle as Sprite2D, at_position):
				return WATER
	for layer: Array in LAYERS:
		if _covers(region.get_node_or_null(NodePath(layer[0])) as Sprite2D, at_position):
			return layer[1]
	return REGIONS.get(region_id, WOOD)


static func _covers(sprite: Sprite2D, at_position: Vector2) -> bool:
	if sprite == null or sprite.texture == null or not sprite.visible:
		return false
	var pixel := Vector2i((sprite.to_local(at_position) - sprite.get_rect().position).floor())
	var image := _image(sprite.texture)
	if image == null or not Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel):
		return false
	return image.get_pixelv(pixel).a >= VISIBLE_ALPHA


static func _image(texture: Texture2D) -> Image:
	var key := texture.resource_path if not texture.resource_path.is_empty() else str(texture.get_instance_id())
	if not _images.has(key):
		var image := texture.get_image()
		if image != null and image.is_compressed():
			image.decompress()
		_images[key] = image
	return _images[key]
