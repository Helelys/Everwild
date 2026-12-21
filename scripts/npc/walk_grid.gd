class_name WalkGrid
extends RefCounted
## Grade de caminhos de uma regiao (AStarGrid2D, celulas de 8 px): sai dos
## corpos solidos e da camada "Cliffs" do proprio mapa, entao nao precisa de
## malha pronta. As ruas (metadata "road_rects", em tiles) custam menos que a
## grama, para os moradores preferirem andar por elas.

const CELL := 8
const ROAD_META: StringName = &"road_rects"
const GRASS_COST := 2.5
## Corpo do morador no chao, relativo aos pes (igual a colisao de npc.tscn).
const BODY := Rect2(-5, -6, 10, 6)
## Ate' quantas celulas procurar um lugar livre perto do ponto pedido.
const SEARCH := 10

var _grid := AStarGrid2D.new()


## Monta a grade com o que esta' solido agora na regiao.
static func build(region: RegionBase) -> WalkGrid:
	var out := WalkGrid.new()
	out._setup(region)
	return out


## Caminho ate `to` (o ultimo ponto e' o proprio `to`, quando ele esta' livre).
## Vazio se nao houver como chegar.
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := _free_cell(from)
	var goal := _free_cell(to)
	if start.x < 0 or goal.x < 0:
		return PackedVector2Array()
	var points := _grid.get_point_path(start, goal)
	if not points.is_empty() and goal == _cell(to):
		points[points.size() - 1] = to
	return points


func is_free(point: Vector2) -> bool:
	var cell := _cell(point)
	return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell)


func _setup(region: RegionBase) -> void:
	var map := region.get_map_rect()
	_grid.region = Rect2i(Vector2i(map.position) / CELL, Vector2i(map.size) / CELL)
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.offset = Vector2(CELL, CELL) * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	if region.has_meta(ROAD_META):
		_grid.fill_weight_scale_region(_grid.region, GRASS_COST)
		for road: Rect2i in region.get_meta(ROAD_META):
			_grid.fill_weight_scale_region(Rect2i(road.position * 2, road.size * 2).intersection(_grid.region), 1.0)
	var cliffs := region.get_node_or_null("Cliffs") as TileMapLayer
	if cliffs != null:
		for cell in cliffs.get_used_cells():
			_grid.fill_solid_region(Rect2i(cell * 2, Vector2i(2, 2)).intersection(_grid.region), true)
	for node in region.find_children("*", "CollisionShape2D", true, false):
		var shape := node as CollisionShape2D
		var body := shape.get_parent() as StaticBody2D
		if body == null or body is Npc or shape.shape == null:
			continue
		var solid := region.global_transform.affine_inverse() * shape.global_transform * shape.shape.get_rect()
		_block(Rect2(solid.position - BODY.end, solid.size + BODY.size))


## Marca as celulas cujo centro cai dentro de `area`.
func _block(area: Rect2) -> void:
	var first := ((area.position - _grid.offset) / CELL).ceil()
	var last := ((area.end - _grid.offset) / CELL).floor()
	var cells := Rect2i(Vector2i(first), Vector2i(last - first) + Vector2i.ONE)
	if cells.has_area():
		cells = cells.intersection(_grid.region)
		if cells.has_area():
			_grid.fill_solid_region(cells, true)


func _cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor())


## Celula livre mais perto do ponto ((-1, -1) se nao houver).
func _free_cell(point: Vector2) -> Vector2i:
	var center := _cell(point)
	var best := Vector2i(-1, -1)
	var best_distance := INF
	for ring in SEARCH + 1:
		for dy in range(-ring, ring + 1):
			for dx in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var cell := center + Vector2i(dx, dy)
				var distance := Vector2(dx, dy).length_squared()
				if distance < best_distance and _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell):
					best = cell
					best_distance = distance
		if best.x >= 0:
			break
	return best
