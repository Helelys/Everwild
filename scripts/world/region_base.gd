class_name RegionBase
extends Node2D
## Cena de uma regiao do mundo (fazenda, floresta, ...).
##
## Script compartilhado pelas regioes: expoe os pontos de entrada/saida (nos
## Marker2D filhos de "Spawns") e aplica os limites da camera ao mapa real do
## TileMapLayer "Ground". O RegionManager usa estes metodos para posicionar o
## jogador e a camera ao trocar de regiao; nenhuma regra de jogo especifica de
## uma regiao vive aqui.
##
## Convencao dos pontos de entrada: a rotacao do Marker2D indica para onde o
## jogador deve olhar ao surgir (0 = direita, PI/2 = baixo, PI = esquerda,
## -PI/2 = cima).

const GROUND_NODE: String = "Ground"
const ENTITIES_NODE: String = "Entities"
const SPAWNS_NODE: String = "Spawns"
const DEFAULT_SPAWN: StringName = &"default"

## Identificador da regiao (preenchido pelo catalogo/gerador; util em debug).
@export var region_id: StringName = &""


func get_ground() -> TileMapLayer:
	return get_node_or_null(GROUND_NODE) as TileMapLayer


func get_entities() -> Node2D:
	return get_node_or_null(ENTITIES_NODE) as Node2D


## Retangulo do mapa em pixels, com base nos tiles usados no chao.
func get_map_rect() -> Rect2:
	var ground := get_ground()
	if ground == null or ground.tile_set == null:
		return Rect2()
	var used: Rect2i = ground.get_used_rect()
	var tile_size: Vector2i = ground.tile_set.tile_size
	return Rect2(Vector2(used.position * tile_size), Vector2(used.size * tile_size))


## Aplica os limites do mapa a camera informada (mantem o mapa sempre enquadrado).
func apply_camera_limits(camera: Camera2D) -> void:
	if camera == null:
		return
	var rect: Rect2 = get_map_rect()
	if rect.size == Vector2.ZERO:
		return
	camera.limit_left = int(rect.position.x)
	camera.limit_top = int(rect.position.y)
	camera.limit_right = int(rect.end.x)
	camera.limit_bottom = int(rect.end.y)


## True se a regiao possui um ponto de entrada com esse id.
func has_spawn(spawn_id: StringName) -> bool:
	if String(spawn_id).is_empty():
		return false
	var spawns := get_node_or_null(SPAWNS_NODE)
	if spawns == null:
		return false
	return spawns.get_node_or_null(NodePath(String(spawn_id))) is Marker2D


## Marker2D do ponto de entrada pedido; cai no spawn "default" se nao existir.
func get_spawn_marker(spawn_id: StringName) -> Marker2D:
	var spawns := get_node_or_null(SPAWNS_NODE)
	if spawns == null:
		return null
	if not String(spawn_id).is_empty():
		var marker := spawns.get_node_or_null(NodePath(String(spawn_id))) as Marker2D
		if marker != null:
			return marker
	return spawns.get_node_or_null(NodePath(String(DEFAULT_SPAWN))) as Marker2D


## Posicao (pixels) do ponto de entrada pedido; cai no spawn "default".
func get_spawn_position(spawn_id: StringName) -> Vector2:
	var marker := get_spawn_marker(spawn_id)
	if marker == null:
		return global_position
	return marker.global_position


## Direcao cardinal para onde o jogador deve olhar ao surgir no ponto.
func get_spawn_facing(spawn_id: StringName) -> Vector2:
	var marker := get_spawn_marker(spawn_id)
	if marker == null:
		return Vector2.DOWN
	return Vector2.RIGHT.rotated(marker.global_rotation)
