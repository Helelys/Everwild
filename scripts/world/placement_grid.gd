class_name PlacementGrid
extends Node2D
## Grade no chao mostrada enquanto o jogador segura algo para colocar
## (2026-12-22): linhas de 16 em 16 px na area util e as casas sob o objeto
## pintadas de verde (pode) ou vermelho (parede, movel, porta, longe demais).
##
## Quem decide o que cabe e' o FurniturePlacer ou o PlaceablePlacer; aqui so'
## fica a conta das casas e o desenho. O no' entra na regiao logo antes de
## "Entities", entao as linhas ficam por cima do chao e por baixo dos objetos;
## as casas coloridas ficam por cima deles, para o vermelho nunca sumir.

const Palette := preload("res://scripts/art/palette.gd")
const CELL := 16
const LINE_ALPHA := 0.28
const FILL_ALPHA := 0.42
const BORDER_ALPHA := 0.95
## Acima dos objetos da regiao e da previa dos placers (50).
const MARKS_Z := 51

## Casas que ganham linhas e casas sob o objeto (Vector2i -> pode colocar).
var _cells: Array[Vector2i] = []
var _marks: Dictionary = {}
var _overlay: Node2D


func _init() -> void:
	_overlay = Node2D.new()
	_overlay.name = "Marks"
	_overlay.z_index = MARKS_Z
	_overlay.draw.connect(_draw_marks)
	add_child(_overlay)


## Casas ocupadas por um objeto de `size` casas centrado em `point`.
static func cells_at(point: Vector2, size: Vector2i) -> Rect2i:
	return Rect2i(Vector2i((point / CELL - Vector2(size) * 0.5).round()), size)


## Base (centro embaixo) do objeto que ocupa `cells`.
static func base_of(cells: Rect2i) -> Vector2:
	return Vector2(cells.position.x + cells.size.x * 0.5, cells.end.y) * CELL


## Casas de um objeto de `size` casas com a base em `base`.
static func cells_of_base(base: Vector2, size: Vector2i) -> Rect2i:
	return cells_at(base - Vector2(0, size.y * CELL * 0.5), size)


static func cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(cell * CELL, Vector2.ONE * CELL)


static func cells_in(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			out.append(Vector2i(x, y))
	return out


## Mostra a grade em `region`. `cells`: casas com linhas; `marks`: casa -> bool.
func show_in(region: Node2D, cells: Array[Vector2i], marks: Dictionary) -> void:
	if get_parent() != region:
		if get_parent() != null:
			get_parent().remove_child(self)
		region.add_child(self)
		var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE)
		if entities != null:
			region.move_child(self, entities.get_index())
	visible = true
	if cells != _cells or marks != _marks:
		_cells = cells
		_marks = marks
		queue_redraw()
		_overlay.queue_redraw()


## Casa -> pode colocar, sob o objeto da mao.
func get_marks() -> Dictionary:
	return _marks


func get_cells() -> Array[Vector2i]:
	return _cells


func _draw() -> void:
	var line := Color(Palette.PETAL_WHITE, LINE_ALPHA)
	for cell in _cells:
		var rect := cell_rect(cell)
		# So' em cima e a esquerda: a casa vizinha desenha o resto.
		draw_rect(Rect2(rect.position, Vector2(CELL, 1)), line)
		draw_rect(Rect2(rect.position + Vector2(0, 1), Vector2(1, CELL - 1)), line)
		if not _cells.has(cell + Vector2i.RIGHT):
			draw_rect(Rect2(rect.position + Vector2(CELL, 0), Vector2(1, CELL)), line)
		if not _cells.has(cell + Vector2i.DOWN):
			draw_rect(Rect2(rect.position + Vector2(0, CELL), Vector2(CELL, 1)), line)


func _draw_marks() -> void:
	for cell: Vector2i in _marks:
		var tone: Color = Palette.ELEM_GRASS if bool(_marks[cell]) else Palette.HP_LOW
		var rect := cell_rect(cell)
		_overlay.draw_rect(rect, Color(tone, FILL_ALPHA))
		_overlay.draw_rect(rect.grow(-0.5), Color(tone, BORDER_ALPHA), false, 1.0)
