class_name FurniturePlacer
extends Node2D
## Arruma os moveis de casa com o mouse (2026-12-21):
## - clique esquerdo num movel: ele vai para o primeiro espaco vazio da mochila
##   e fica "na mao";
## - clique esquerdo com um movel na mao: coloca onde a previa mostra;
## - clique direito: gira 90 graus (o movel na mao ou o que esta sob o mouse).
## Com um movel na mao aparece a grade do chao (PlacementGrid), e cada movel
## ocupa casas inteiras dela.
##
## So' funciona nas regioes com a metadata "furniture_area" (Rect2 do piso
## livre): hoje, a cabana do jogador. O movel na mao e' o do espaco escolhido na
## barra; quando a barra esta' cheia e ele cai num espaco de baixo da mochila,
## `_held_slot` lembra onde ele ficou. Usa _unhandled_input: clique em painel ou
## botao nunca chega aqui.

## Um movel novo entrou na regiao (main.gd liga os sinais da cama).
signal piece_placed(piece: Furniture)
signal piece_taken(id: StringName)

const FURNITURE_SCENE := preload("res://scenes/furniture/furniture.tscn")
const BED_SCENE := preload("res://scenes/world/props/bed.tscn")
const Palette := preload("res://scripts/art/palette.gd")

const AREA_META: StringName = &"furniture_area"
const PLAYER_GROUP: StringName = &"player"
const WAKE_SPAWN: String = "bed"
## Ao girar perto de um obstaculo, procura lugar ate esta distancia (casas).
const ROTATE_NUDGE := 1
## Folga deixada livre em volta das entradas da casa.
const DOOR_CLEARANCE := Vector2(20, 20)
## Corpo do jogador no chao, relativo aos pes.
const PLAYER_BODY := Rect2(-6, -7, 12, 8)
## Previa: transparencia e quanto ela puxa para verde (cabe) ou vermelho.
const GHOST_ALPHA := 0.85
const GHOST_TINT := 0.2

const FULL_NOTICE := "Mochila cheia! Libere um espaco para guardar o móvel."
const HOME_NOTICE := "Os móveis só podem ser colocados na sua casa."
const BLOCKED_NOTICE := "O móvel não cabe aqui."
const SEAT_NOTICE := "Tem alguém sentado nesse móvel."
const ROTATE_NOTICE := "Não há espaco para girar este móvel."

var _inventory: Inventory
var _regions: RegionManager
var _hotbar: Hotbar
var _can_act: Callable
var _notify: Callable
var _ghost: Sprite2D
var _grid: PlacementGrid
## Ultima posicao do mouse, em coordenadas da tela do jogo.
var _mouse := Vector2(-1000, -1000)
var _held_slot := -1
var _held_id: StringName = &""
var _orientation := 0


## `can_act` diz se o jogador esta' livre; `notify` mostra um aviso.
func bind(inventory: Inventory, regions: RegionManager, hotbar: Hotbar, can_act: Callable, notify: Callable) -> void:
	_inventory = inventory
	_regions = regions
	_hotbar = hotbar
	_can_act = can_act
	_notify = notify
	if _hotbar != null:
		_hotbar.selection_changed.connect(func(_index: int) -> void: _held_slot = -1)
	_ghost = Sprite2D.new()
	_ghost.name = "Ghost"
	_ghost.visible = false
	_ghost.z_index = 50
	add_child(_ghost)


func _process(_delta: float) -> void:
	_refresh_ghost()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse = (event as InputEventMouse).position
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or not _is_free():
		return
	var used := false
	if click.button_index == MOUSE_BUTTON_LEFT:
		used = bool(click_at(_mouse_world()).get("used", false))
	elif click.button_index == MOUSE_BUTTON_RIGHT:
		used = bool(rotate_at(_mouse_world()).get("used", false))
	if used:
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ acoes

## Clique esquerdo em `point` (mundo): coloca o movel da mao, se couber; senao
## pega o que estiver ali. Devolve {used, action, message, piece}.
func click_at(point: Vector2) -> Dictionary:
	var held := get_held_item()
	var region := _regions.get_current_instance()
	if not has_area(region):
		return _result("blocked", HOME_NOTICE) if held != &"" else {"used": false}
	if held != &"":
		var base := base_for(held, _orientation, point)
		if get_blocker(region, held, _orientation, base).is_empty():
			return _place(region, held, base)
	var piece := piece_at(point)
	if piece != null:
		return take(piece)
	if held != &"":
		return _result("blocked", BLOCKED_NOTICE)
	return {"used": false}


## Clique direito em `point`: gira o movel da mao ou o que esta' sob o mouse.
func rotate_at(point: Vector2) -> Dictionary:
	var region := _regions.get_current_instance()
	if not has_area(region):
		return {"used": false}
	if get_held_item() != &"":
		_orientation = (_orientation + 1) % FurnitureCatalog.ORIENTATIONS
		_refresh_ghost()
		return _result("rotated_held", "")
	var piece := piece_at(point)
	if piece == null:
		return {"used": false}
	if _is_in_use(piece):
		return _result("blocked", SEAT_NOTICE)
	var next := (piece.orientation + 1) % FurnitureCatalog.ORIENTATIONS
	# A casa de cima a esquerda fica parada: quatro giros voltam ao mesmo lugar.
	var cells := PlacementGrid.cells_of_base(piece.position, FurnitureCatalog.cells(piece.piece_id, piece.orientation))
	var base := PlacementGrid.base_of(Rect2i(cells.position, FurnitureCatalog.cells(piece.piece_id, next)))
	var spot = _nearest_free_base(region, piece, next, base)
	if spot == null:
		return _result("blocked", ROTATE_NOTICE)
	piece.position = spot
	piece.set_orientation(next)
	return _result("rotated", "", piece)


## Guarda o movel no primeiro espaco vazio da mochila e o deixa na mao.
func take(piece: Furniture) -> Dictionary:
	if _is_in_use(piece):
		return _result("blocked", SEAT_NOTICE)
	var index := _inventory.first_empty_slot()
	if index < 0:
		return _result("full", FULL_NOTICE)
	var id := piece.piece_id
	var facing := piece.orientation
	_inventory.add_item(id, 1)
	piece.get_parent().remove_child(piece)
	piece.queue_free()
	if _hotbar != null and index < Hotbar.SLOTS:
		_hotbar.select(index)
		_held_slot = -1
	else:
		_held_slot = index
	_held_id = id
	_orientation = facing
	_refresh_ghost()
	SfxPlayer.play(&"lift")
	piece_taken.emit(id)
	return _result("taken", "%s na mochila. Clique para colocar; botão direito gira."
		% FurnitureCatalog.item(id)["display_name"])


func _is_in_use(piece: Furniture) -> bool:
	return Seating.seats_of(piece).any(Seating.is_taken)


func _place(region: Node2D, id: StringName, base: Vector2) -> Dictionary:
	if not _inventory.take_from_slot(get_held_slot()):
		return {"used": false}
	var scene: PackedScene = BED_SCENE if FurnitureCatalog.is_bed(id) else FURNITURE_SCENE
	var piece := scene.instantiate() as Furniture
	piece.piece_id = id
	piece.orientation = _orientation
	piece.position = base
	region.get_node(RegionBase.ENTITIES_NODE).add_child(piece, true)
	_held_slot = -1
	_refresh_ghost()
	SfxPlayer.play(&"place")
	piece_placed.emit(piece)
	return _result("placed", "", piece)


func _result(action: String, message: String, piece: Furniture = null) -> Dictionary:
	if not message.is_empty() and _notify.is_valid():
		_notify.call(message)
	return {"used": true, "action": action, "message": message, "piece": piece}


# ------------------------------------------------------------------ consulta

## Espaco da mochila com o movel da mao (-1 = nenhum).
func get_held_slot() -> int:
	if _held_slot >= 0:
		if _is_furniture_slot(_held_slot):
			return _held_slot
		_held_slot = -1
	if _hotbar != null and _is_furniture_slot(_hotbar.get_selected_index()):
		return _hotbar.get_selected_index()
	return -1


## Movel na mao (&"" = nenhum). Trocar de movel volta a direcao para a frente.
func get_held_item() -> StringName:
	var index := get_held_slot()
	var id: StringName = _inventory.get_slot(index)["id"] if index >= 0 else &""
	if id != _held_id:
		_held_id = id
		_orientation = 0
	return id


func get_orientation() -> int:
	return _orientation


func get_ghost() -> Sprite2D:
	return _ghost


## Grade do chao (null enquanto nenhuma foi mostrada).
func get_grid() -> PlacementGrid:
	return _grid if is_instance_valid(_grid) else null


## Pisos da casa (2026-12-21): o principal (metadata) e os comodos da reforma.
static func home_areas(region: Node) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if region == null or not region.has_meta(AREA_META):
		return out
	out.append(region.get_meta(AREA_META) as Rect2)
	if region.has_method(&"get_extra_areas"):
		for rect: Rect2 in region.call(&"get_extra_areas"):
			out.append(rect)
	return out


## True se o retangulo cabe num dos pisos da casa e fora da frente dos
## corredores entre os comodos.
static func in_home(region: Node, rect: Rect2) -> bool:
	if region != null and region.has_method(&"get_blocked_rects"):
		for blocked: Rect2 in region.call(&"get_blocked_rects"):
			if blocked.intersects(rect):
				return false
	for area in home_areas(region):
		if area.encloses(rect):
			return true
	return false


func has_area(region: Node2D) -> bool:
	return region != null and region.has_meta(AREA_META)


## Movel solto sob o ponto (o que esta' mais a frente ganha).
func piece_at(point: Vector2) -> Furniture:
	var best: Furniture = null
	for piece in _pieces(_regions.get_current_instance()):
		if piece.contains_point(point) and (best == null or piece.position.y > best.position.y):
			best = piece
	return best


## Base do movel nas casas da grade mais perto do ponto.
func base_for(id: StringName, facing: int, point: Vector2) -> Vector2:
	return PlacementGrid.base_of(PlacementGrid.cells_at(point, FurnitureCatalog.cells(id, facing)))


## Motivo para o movel nao caber em `base` ("" = cabe).
func get_blocker(region: Node2D, id: StringName, facing: int, base: Vector2, ignore: Node2D = null, avoid_player: bool = true) -> String:
	for cell in PlacementGrid.cells_in(PlacementGrid.cells_of_base(base, FurnitureCatalog.cells(id, facing))):
		if not is_cell_free(region, cell, ignore, avoid_player):
			return BLOCKED_NOTICE
	return ""


## True se nada ocupa a casa: piso da casa, moveis, porta e jogador.
func is_cell_free(region: Node2D, cell: Vector2i, ignore: Node2D = null, avoid_player: bool = true) -> bool:
	var area := PlacementGrid.cell_rect(cell)
	if not in_home(region, area):
		return false
	for solid in _solid_rects(region, ignore):
		if solid.intersects(area):
			return false
	for marker: Node in region.get_node(RegionBase.SPAWNS_NODE).get_children():
		if String(marker.name) != WAKE_SPAWN \
				and Rect2((marker as Node2D).position - DOOR_CLEARANCE * 0.5, DOOR_CLEARANCE).intersects(area):
			return false
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if avoid_player and player != null and Rect2(player.global_position + PLAYER_BODY.position, PLAYER_BODY.size).intersects(area):
		return false
	return true


## Jogo salvo com as camas curtas (FurnitureCatalog.OLD_BED_LENGTH): estica cada
## uma a partir da casa de cima a esquerda. Se bater em algo, vai para o lugar
## livre mais perto, girando se preciso; sem lugar nenhum, volta para a mochila.
func refit_beds(region: Node2D) -> void:
	if not has_area(region):
		return
	var beds: Array[Furniture] = []
	var corners: Array[Vector2i] = []
	for piece in _pieces(region):
		if not FurnitureCatalog.is_bed(piece.piece_id):
			continue
		var size := FurnitureCatalog.cells(piece.piece_id, piece.orientation)
		var old := Vector2i(FurnitureCatalog.OLD_BED_LENGTH, size.y) if piece.orientation % 2 == 1 \
			else Vector2i(size.x, FurnitureCatalog.OLD_BED_LENGTH)
		var corner := PlacementGrid.cells_of_base(piece.position, old).position
		piece.position = PlacementGrid.base_of(Rect2i(corner, size))
		beds.append(piece)
		corners.append(corner)
	for i in beds.size():
		if _refit(region, beds[i], corners[i]):
			continue
		if _inventory.first_empty_slot() >= 0:
			_inventory.add_item(beds[i].piece_id, 1)
			beds[i].get_parent().remove_child(beds[i])
			beds[i].queue_free()


func _refit(region: Node2D, bed: Furniture, corner: Vector2i) -> bool:
	var spots: Array[Vector2i] = []
	for room in home_areas(region):
		spots.append_array(PlacementGrid.cells_in(Rect2i(room.position / PlacementGrid.CELL, room.size / PlacementGrid.CELL)))
	spots.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(corner) < b.distance_squared_to(corner))
	for turn in FurnitureCatalog.ORIENTATIONS:
		var facing := (bed.orientation + turn) % FurnitureCatalog.ORIENTATIONS
		for spot in spots:
			var base := PlacementGrid.base_of(Rect2i(spot, FurnitureCatalog.cells(bed.piece_id, facing)))
			if get_blocker(region, bed.piece_id, facing, base, bed, false).is_empty():
				bed.position = base
				bed.set_orientation(facing)
				return true
	return false


## Onde o jogador acorda: ao lado da cama, onde quer que ela esteja. Sem cama
## na casa, fica no ponto de sempre ou no lugar livre mais perto dele.
func get_wake_position(region: RegionBase) -> Vector2:
	var usual := region.get_spawn_position(StringName(WAKE_SPAWN))
	if not has_area(region):
		return usual
	var bed: Furniture = null
	for piece in _pieces(region):
		if piece is Bed:
			bed = piece
			break
	var spots: Array[Vector2] = []
	if bed == null:
		spots.append(usual)
	else:
		var area := bed.get_footprint()
		if distance_to_rect(area, usual) <= Bed.SIDE_RANGE:
			spots.append(usual)
		var y := area.get_center().y
		spots.append_array([Vector2(area.end.x + 8, y), Vector2(area.position.x - 8, y),
			Vector2(area.get_center().x, area.end.y + 10), Vector2(area.get_center().x, area.position.y - 3)])
	var target := usual if bed == null else bed.get_footprint().get_center()
	var free: Array[Vector2] = []
	for room in home_areas(region):
		for y in range(int(room.position.y) + 8, int(room.end.y), 8):
			for x in range(int(room.position.x) + 8, int(room.end.x), 8):
				free.append(Vector2(x, y))
	free.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_squared_to(target) < b.distance_squared_to(target))
	for spot: Vector2 in spots + free:
		if _player_fits(region, spot):
			return spot
	return usual


static func distance_to_rect(rect: Rect2, point: Vector2) -> float:
	return point.distance_to(point.clamp(rect.position, rect.end))


# ------------------------------------------------------------------ apoio

func _is_free() -> bool:
	return _inventory != null and _can_act.is_valid() and bool(_can_act.call())


func _mouse_world() -> Vector2:
	return get_canvas_transform().affine_inverse() * _mouse


func _is_furniture_slot(index: int) -> bool:
	var slot = _inventory.get_slot(index)
	return slot != null and FurnitureCatalog.has_piece(slot["id"])


func _pieces(region: Node2D) -> Array[Furniture]:
	var out: Array[Furniture] = []
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE) if region != null else null
	if entities == null:
		return out
	for child in entities.get_children():
		var piece := child as Furniture
		if piece != null and piece.is_movable():
			out.append(piece)
	return out


## Retangulos solidos dos objetos da casa (mesa, bau, moveis).
func _solid_rects(region: Node2D, ignore: Node2D) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for child in region.get_node(RegionBase.ENTITIES_NODE).get_children():
		var body := child as StaticBody2D
		if body == null or body == ignore or body.collision_layer == 0:
			continue
		for node in body.get_children():
			var shape := node as CollisionShape2D
			if shape != null and not shape.disabled and shape.shape is RectangleShape2D:
				var size := (shape.shape as RectangleShape2D).size
				out.append(Rect2(body.position + shape.position - size * 0.5, size))
	return out


func _player_fits(region: Node2D, spot: Vector2) -> bool:
	var body := Rect2(spot + PLAYER_BODY.position, PLAYER_BODY.size)
	if not in_home(region, body):
		return false
	for solid in _solid_rects(region, null):
		if solid.intersects(body):
			return false
	return true


## Lugar livre mais perto de `base` para o movel virado para `facing` (ou null).
func _nearest_free_base(region: Node2D, piece: Furniture, facing: int, base: Vector2):
	var offsets: Array[Vector2] = []
	for dy in range(-ROTATE_NUDGE, ROTATE_NUDGE + 1):
		for dx in range(-ROTATE_NUDGE, ROTATE_NUDGE + 1):
			offsets.append(Vector2(dx, dy) * PlacementGrid.CELL)
	offsets.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length_squared() < b.length_squared())
	for offset in offsets:
		if get_blocker(region, piece.piece_id, facing, base + offset, piece).is_empty():
			return base + offset
	return null


func _refresh_ghost() -> void:
	if _ghost == null:
		return
	var region := _regions.get_current_instance() if _regions != null else null
	var held := get_held_item() if _is_free() and has_area(region) else &""
	var over_ui := get_viewport().gui_get_hovered_control() != null
	_ghost.visible = held != &"" and not over_ui
	if not _ghost.visible:
		if is_instance_valid(_grid):
			_grid.visible = false
		return
	Furniture.dress_sprite(_ghost, held, _orientation)
	_ghost.position = base_for(held, _orientation, _mouse_world())
	var marks := {}
	for cell in PlacementGrid.cells_in(PlacementGrid.cells_of_base(_ghost.position, FurnitureCatalog.cells(held, _orientation))):
		marks[cell] = is_cell_free(region, cell)
	var fits := not marks.values().has(false)
	_ghost.modulate = Color(Color.WHITE.lerp(Palette.ELEM_GRASS if fits else Palette.HP_LOW, GHOST_TINT), GHOST_ALPHA)
	if not is_instance_valid(_grid):
		_grid = PlacementGrid.new()
		_grid.name = "FurnitureGrid"
	var cells: Array[Vector2i] = []
	for room in home_areas(region):
		cells.append_array(PlacementGrid.cells_in(Rect2i(room.position / PlacementGrid.CELL, room.size / PlacementGrid.CELL)))
	_grid.show_in(region, cells, marks)
