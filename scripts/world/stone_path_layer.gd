class_name StonePathLayer
extends Node2D
## Desenha todos os caminhos de pedra da regiao (2026-12-23), por cima do chao e
## por baixo dos objetos. Cada desenho tem 2x2 casas: a casa mostra o quarto
## que cai na sua posicao da grade, entao as pedras se emendam de uma para a
## outra. Onde o caminho acaba entra um contorno escuro com os cantos cortados.

const Palette := preload("res://scripts/art/palette.gd")
const NODE_NAME := "StonePaths"
const PENDING: StringName = &"stone_paths_pending"
const CELL := PlacementGrid.CELL
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

## Casa -> id do item.
var _cells := {}
## Desenhos em uso (o canvas nao segura a textura depois do _draw).
var _textures := {}


## Pede para redesenhar no fim do quadro (uma vez, mesmo com muitos pedidos).
static func refresh(region: Node) -> void:
	if region == null or region.has_meta(PENDING):
		return
	region.set_meta(PENDING, true)
	_rebuild.call_deferred(region)


## Caminhos da regiao: casa -> no'.
static func paths_in(region: Node) -> Dictionary:
	var out := {}
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE)
	if entities != null:
		for child in entities.get_children():
			if child is StonePath:
				out[(child as StonePath).get_cell()] = child
	return out


static func has_path(region: Node, cell: Vector2i) -> bool:
	var layer := region.get_node_or_null(NODE_NAME) as StonePathLayer
	return layer != null and layer._cells.has(cell)


static func _rebuild(region: Variant) -> void:
	if not is_instance_valid(region):
		return
	var root := region as Node
	root.remove_meta(PENDING)
	var layer := root.get_node_or_null(NODE_NAME) as StonePathLayer
	if layer == null:
		layer = StonePathLayer.new()
		layer.name = NODE_NAME
		root.add_child(layer)
		var entities := root.get_node_or_null(RegionBase.ENTITIES_NODE)
		if entities != null:
			root.move_child(layer, entities.get_index())
	layer._cells.clear()
	var paths := paths_in(root)
	for cell: Vector2i in paths:
		layer._cells[cell] = (paths[cell] as StonePath).item_id
	layer.queue_redraw()


func _draw() -> void:
	for cell: Vector2i in _cells:
		var at := Vector2(cell * CELL)
		var quarter := Vector2(posmod(cell.x, 2), posmod(cell.y, 2)) * CELL
		var id: StringName = _cells[cell]
		if not _textures.has(id):
			_textures[id] = PlaceableCatalog.texture(id)
		draw_texture_rect_region(_textures[id], Rect2(at, Vector2.ONE * CELL),
			Rect2(quarter, Vector2.ONE * CELL))
	for cell: Vector2i in _cells:
		_draw_edges(cell)


func _draw_edges(cell: Vector2i) -> void:
	var rect := PlacementGrid.cell_rect(cell)
	for side in SIDES:
		if _cells.has(cell + side):
			continue
		var line := Rect2(rect.position, Vector2(CELL, 1) if side.x == 0 else Vector2(1, CELL))
		if side == Vector2i.DOWN:
			line.position.y = rect.end.y
		elif side == Vector2i.RIGHT:
			line.position.x = rect.end.x
		elif side == Vector2i.UP:
			line.position.y -= 1
		else:
			line.position.x -= 1
		draw_rect(line, Palette.ROCK_OUTLINE)
