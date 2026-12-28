class_name PlaceablePlacer
extends Node2D
## Coloca no chao os itens do PlaceableCatalog (baus, bancada e semente de
## arvore) e os recolhe, com o mouse (2026-12-21), do mesmo jeito dos moveis:
## - com o item escolhido na barra, uma previa segue o mouse e o clique coloca;
## - clique num bau vazio, numa bancada ou numa muda e ele volta para a mochila
##   (menos com uma ferramenta na mao: ai' o clique golpeia).
## A tecla F (main.gd) coloca logo a frente do jogador, sem mouse.
## Com o item na mao aparece a grade do chao (PlacementGrid): bau e muda ocupam
## uma casa, a bancada duas lado a lado.
##
## Vale na fazenda e na casa do jogador; sementes, so' na fazenda. So' os
## objetos colocados por aqui (PLACED_META) podem ser recolhidos.

## Um objeto novo entrou na regiao (main.gd liga os sinais dele).
signal placed(node: Node2D)
signal taken(id: StringName)

const Palette := preload("res://scripts/art/palette.gd")
const ItemDataScript := preload("res://scripts/inventory/item_data.gd")
const PLACED_META: StringName = &"placed_item"
const PLAYER_GROUP: StringName = &"player"
const GREENHOUSE_NOTICE := "Isso não cabe na estufa."
const FARM_FIELD_NODE := "FarmingField"
const TILE := PlacementGrid.CELL
## Alcance do jogador na fazenda (px). Em casa vale o piso todo.
const REACH := 80.0
## Predio e' grande: o alcance tambem.
const BUILDING_REACH := 176.0
const DOOR_CLEARANCE := Vector2(28, 28)
const GHOST_ALPHA := 0.85
const GHOST_TINT := 0.2

const PLACE_NOTICE := "Isso só pode ser colocado na sua casa ou na fazenda."
const SEED_NOTICE := "A semente só pode ser plantada na fazenda."
const SPRINKLER_NOTICE := "O irrigador só pode ser colocado na fazenda."
const STONE_PATH_NOTICE := "O caminho só pode ser colocado na fazenda."
const BUILDING_NOTICE := "O prédio só pode ser construído na sua fazenda."
const PATH_NOTICE := "Assim o caminho da fazenda ficaria fechado."
const BLOCKED_NOTICE := "Não cabe aqui."
const FAR_NOTICE := "Muito longe."
const NOT_EMPTY_NOTICE := "Esvazie o baú antes de recolher."
const FULL_NOTICE := "Mochila cheia! Libere um espaco."

var _inventory: Inventory
var _regions: RegionManager
var _hotbar: Hotbar
var _can_act: Callable
var _notify: Callable
var _config: GatheringConfig
var _ghost: Sprite2D
var _grid: PlacementGrid
## Botao do mouse apertado com um caminho na mao: arrastar vai colocando.
var _painting := false
var _mouse := Vector2(-1000, -1000)
## Canteiro e borda da ultima regiao (procurar a cada quadrado pesa).
var _seen_region: Node2D
var _seen_field: Node
var _seen_bounds := Rect2()
## Casas com linhas ja' calculadas para [regiao, casa do jogador, alcance].
var _near_key: Array = []
var _near_cells: Array[Vector2i] = []


## `can_act` diz se o jogador esta' livre; `notify` mostra um aviso.
func bind(inventory: Inventory, regions: RegionManager, hotbar: Hotbar, config: GatheringConfig,
		can_act: Callable, notify: Callable) -> void:
	_inventory = inventory
	_regions = regions
	_hotbar = hotbar
	_config = config
	_can_act = can_act
	_notify = notify
	_ghost = Sprite2D.new()
	_ghost.name = "Ghost"
	_ghost.visible = false
	_ghost.z_index = 50
	add_child(_ghost)


func _physics_process(_delta: float) -> void:
	_refresh_ghost()
	_paint()


## Continua o caminho enquanto o botao do mouse fica apertado.
func _paint() -> void:
	if not _painting:
		return
	var held := get_held_item()
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or not _is_free() \
			or PlaceableCatalog.kind_of(held) != PlaceableCatalog.KIND_PATH:
		_painting = false
		return
	var base := base_for(held, get_canvas_transform().affine_inverse() * _mouse)
	if get_blocker(_regions.get_current_instance(), held, base).is_empty():
		place_at(held, base)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse = (event as InputEventMouse).position
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or not _is_free():
		return
	_painting = PlaceableCatalog.kind_of(get_held_item()) == PlaceableCatalog.KIND_PATH
	if bool(click_at(get_canvas_transform().affine_inverse() * _mouse).get("used", false)):
		get_viewport().set_input_as_handled()


## Item colocavel escolhido na barra (&"" = nenhum).
func get_held_item() -> StringName:
	var id := _hotbar.get_selected_item() if _hotbar != null else &""
	return id if PlaceableCatalog.has_placeable(id) else &""


## "Usar" na mochila: poe o item no espaco escolhido da barra.
func hold(id: StringName) -> void:
	var slots := _inventory.get_slots()
	for i in slots.size():
		if slots[i] != null and slots[i]["id"] == id:
			if i < Hotbar.SLOTS:
				_hotbar.select(i)
			else:
				_inventory.swap_slots(i, _hotbar.get_selected_index())
			return


## Clique em `point` (mundo). Devolve {used, action, message, node}.
func click_at(point: Vector2) -> Dictionary:
	var held := get_held_item()
	if held != &"":
		return place_at(held, base_for(held, point))
	# Com um movel na mao o clique e' dele.
	if _hotbar != null and FurnitureCatalog.has_piece(_hotbar.get_selected_item()):
		return {"used": false}
	# Com uma ferramenta na mao o clique e' o golpe dela (2026-12-28).
	if _hotbar != null and ItemDataScript.tool_of(_hotbar.get_selected_item()) != &"":
		return {"used": false}
	var node := placed_at(point)
	return take(node) if node != null else {"used": false}


## Coloca logo a frente do jogador (tecla F).
func place_in_front(facing: Vector2) -> Dictionary:
	var held := get_held_item()
	var player := _player()
	if held == &"" or player == null:
		return {"used": false}
	# Primeiras casas inteiras a frente do corpo do jogador.
	var body := FurniturePlacer.PLAYER_BODY
	body.position += player.global_position
	var cells := PlacementGrid.cells_at(body.get_center(), PlaceableCatalog.cells(held))
	if facing.x > 0.0:
		cells.position.x = ceili(body.end.x / TILE)
	elif facing.x < 0.0:
		cells.position.x = floori(body.position.x / TILE) - cells.size.x
	elif facing.y < 0.0:
		cells.position.y = floori(body.position.y / TILE) - cells.size.y
	else:
		cells.position.y = ceili(body.end.y / TILE)
	return place_at(held, PlacementGrid.base_of(cells))


func place_at(id: StringName, base: Vector2) -> Dictionary:
	var region := _regions.get_current_instance()
	var reason := get_blocker(region, id, base)
	if not reason.is_empty():
		return _result("blocked", reason)
	if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_BUILDING:
		return _place_building(region as RegionBase, id, base)
	if not _inventory.take_from_slot(_hotbar.get_selected_index()):
		return {"used": false}
	var node := (load(PlaceableCatalog.SCENES[PlaceableCatalog.kind_of(id)]) as PackedScene).instantiate() as Node2D
	node.set("item_id", id)
	if node is Sapling:
		(node as Sapling).days_to_grow = _config.sapling_days
	node.set_meta(PLACED_META, id)
	node.position = base
	region.get_node(RegionBase.ENTITIES_NODE).add_child(node, true)
	SfxPlayer.play(&"place")
	placed.emit(node)
	return _result("placed", "", node)


## Comeca a obra do predio com a frente em `base` (a fileira de baixo fica livre
## para a porta). Nao deixa fechar o caminho para as saidas da fazenda.
func _place_building(farm: RegionBase, id: StringName, base: Vector2) -> Dictionary:
	var house := Ranch.house_of_plan(id)
	var from := _player().global_position
	var before := RanchYard.reachable(farm, from)
	Ranch.start_site(house, base - RanchYard.FRONT)
	RanchYard.refresh(farm)
	var after := RanchYard.reachable(farm, from)
	before.append(RanchYard.spawn_name(house))
	if not before.all(func(spawn: String) -> bool: return after.has(spawn)):
		Ranch.cancel_site(house)
		RanchYard.refresh(farm)
		return _result("blocked", PATH_NOTICE)
	_inventory.take_from_slot(_hotbar.get_selected_index())
	var node := RanchYard.building(farm, house)
	SfxPlayer.play(&"place")
	placed.emit(node)
	return _result("placed", "Obra começada! Fica pronta amanhã de manhã.", node)


## Obra que ainda nao ficou pronta: volta a ser planta na mochila.
func _take_site(site: RanchBuilding) -> Dictionary:
	var id := Ranch.plan_item(site.house)
	if _inventory.add_item(id, 1) < 1:
		return _result("blocked", FULL_NOTICE)
	Ranch.cancel_site(site.house)
	RanchYard.refresh(_regions.get_current_instance() as RegionBase)
	SfxPlayer.play(&"lift")
	taken.emit(id)
	return _result("taken", "Obra desfeita. A planta voltou para a mochila.")


## Recolhe um objeto colocado. Bau com itens dentro nao sai do lugar.
func take(node: Node2D) -> Dictionary:
	if not _reaches(_regions.get_current_instance(), node.global_position):
		return _result("blocked", FAR_NOTICE)
	if node is RanchBuilding:
		return _take_site(node as RanchBuilding)
	if node is Chest and (node as Chest).storage.get_used_slots() > 0:
		return _result("blocked", NOT_EMPTY_NOTICE)
	var id: StringName = node.get_meta(PLACED_META)
	if _inventory.add_item(id, 1) < 1:
		return _result("blocked", FULL_NOTICE)
	node.get_parent().remove_child(node)
	node.queue_free()
	SfxPlayer.play(&"lift")
	taken.emit(id)
	return _result("taken", "%s na mochila." % PlaceableCatalog.item(id)["display_name"])


## Objeto colocado sob o ponto (o mais a frente ganha).
func placed_at(point: Vector2) -> Node2D:
	var best: Node2D = null
	var region := _regions.get_current_instance()
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE) if region != null else null
	if entities == null:
		return null
	for child in entities.get_children():
		var node := child as Node2D
		if node is RanchBuilding and (node as RanchBuilding).is_site() and (node as RanchBuilding).contains_point(point):
			return node
		if node == null or not node.has_meta(PLACED_META) or node is StonePath:
			continue
		var size := (node.get_node("Sprite") as Sprite2D).get_rect().size
		if Rect2(node.position - Vector2(size.x * 0.5, size.y), size).has_point(point) \
				and (best == null or node.position.y > best.position.y):
			best = node
	# O caminho fica no chao: qualquer objeto em cima dele ganha.
	if best == null:
		best = StonePathLayer.paths_in(region).get(Vector2i((point / TILE).floor())) as Node2D
	return best


## Base do objeto nas casas da grade mais perto do ponto.
func base_for(id: StringName, point: Vector2) -> Vector2:
	return PlacementGrid.base_of(PlacementGrid.cells_at(point, PlaceableCatalog.cells(id)))


## Motivo para nao colocar em `base` ("" = pode).
func get_blocker(region: Node2D, id: StringName, base: Vector2) -> String:
	if region == null:
		return PLACE_NOTICE
	var field := _field_of(region)
	var home := region.has_meta(FurniturePlacer.AREA_META)
	if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SAPLING and field == null:
		return SEED_NOTICE
	if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SPRINKLER and field == null:
		return SPRINKLER_NOTICE
	var path := PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_PATH
	if path and field == null:
		return STONE_PATH_NOTICE
	var building := PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_BUILDING
	# Na estufa so' cabem baus, bancadas e irrigadores.
	if field != null and field.get("any_season") == true:
		if building or path or PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SAPLING:
			return GREENHOUSE_NOTICE
	if building and field == null:
		return BUILDING_NOTICE
	if field == null and not home:
		return PLACE_NOTICE
	if not _reaches(region, base, _reach_of(id)):
		return FAR_NOTICE
	for cell in _cells_for(id, base):
		if not is_cell_free(region, cell, path):
			return BLOCKED_NOTICE
		if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SAPLING and StonePathLayer.has_path(region, cell):
			return BLOCKED_NOTICE
	return ""


## True se nada ocupa a casa: limites, jogador, entradas, canteiros e colisoes.
## `walkable`: o que vai ali nao bloqueia o caminho (lote arado), entao o
## jogador pode estar em cima.
func is_cell_free(region: Node2D, cell: Vector2i, walkable: bool = false) -> bool:
	var area := PlacementGrid.cell_rect(cell)
	var player := _player()
	if not _in_bounds(region, area):
		return false
	if player != null and not walkable and Rect2(player.global_position + FurniturePlacer.PLAYER_BODY.position,
			FurniturePlacer.PLAYER_BODY.size).intersects(area):
		return false
	for marker: Node in region.get_node(RegionBase.SPAWNS_NODE).get_children():
		# O ponto de acordar anda com a cama: nao reserva lugar.
		if String(marker.name) != FurniturePlacer.WAKE_SPAWN \
				and Rect2((marker as Node2D).position - DOOR_CLEARANCE * 0.5, DOOR_CLEARANCE).intersects(area):
			return false
	var field := _field_of(region)
	if field != null and field.call("get_plot_at", cell) != null:
		return false
	# Caminho nao se empilha nem vira terra arada; objetos podem ficar em cima.
	if walkable and StonePathLayer.has_path(region, cell):
		return false
	return not _hits_something(region, area.grow(-0.5), player)


func get_ghost() -> Sprite2D:
	return _ghost


## Grade do chao (null enquanto nenhuma foi mostrada).
func get_grid() -> PlacementGrid:
	return _grid if is_instance_valid(_grid) else null


func _cells_for(id: StringName, base: Vector2) -> Array[Vector2i]:
	return PlacementGrid.cells_in(PlacementGrid.cells_of_base(base, PlaceableCatalog.cells(id)))


## Piso onde da' para colocar: o da casa ou o mapa menos a borda.
## True se o retangulo cabe no piso (na casa, em qualquer comodo construido).
func _in_bounds(region: Node2D, area: Rect2) -> bool:
	if region.has_meta(FurniturePlacer.AREA_META):
		return FurniturePlacer.in_home(region, area)
	return _bounds(region).encloses(area)


func _bounds(region: Node2D) -> Rect2:
	if region.has_meta(FurniturePlacer.AREA_META):
		return region.get_meta(FurniturePlacer.AREA_META)
	_look_at(region)
	return _seen_bounds


## Canteiro da regiao (null fora da fazenda).
func _field_of(region: Node2D) -> Node:
	_look_at(region)
	return _seen_field


func _look_at(region: Node2D) -> void:
	if region == _seen_region and is_instance_valid(_seen_region):
		return
	_seen_region = region
	_seen_field = region.find_child(FARM_FIELD_NODE, true, false)
	_seen_bounds = (region as RegionBase).get_map_rect().grow(-TILE)


func _reach_of(id: StringName) -> float:
	return BUILDING_REACH if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_BUILDING else REACH


func _reaches(region: Node2D, point: Vector2, reach: float = REACH) -> bool:
	var player := _player()
	return player == null or region.has_meta(FurniturePlacer.AREA_META) \
		or point.distance_to(player.global_position) <= reach


## Casas com linhas: a casa toda ou, na fazenda, o alcance do jogador.
func _grid_cells(region: Node2D, reach: float) -> Array[Vector2i]:
	var bounds := _bounds(region)
	var player := _player()
	if region.has_meta(FurniturePlacer.AREA_META):
		var cells: Array[Vector2i] = []
		for room in FurniturePlacer.home_areas(region):
			cells.append_array(PlacementGrid.cells_in(Rect2i(room.position / TILE, room.size / TILE)))
		return cells
	if player == null:
		return PlacementGrid.cells_in(Rect2i(bounds.position / TILE, bounds.size / TILE))
	var key := [region, PlacementGrid.cells_at(player.global_position, Vector2i.ONE).position, reach]
	if key == _near_key:
		return _near_cells
	var near: Array[Vector2i] = []
	var box := Rect2(player.global_position, Vector2.ZERO).grow(reach)
	for cell in PlacementGrid.cells_in(Rect2i(Rect2(box.position / TILE, box.size / TILE)).grow(1)):
		var rect := PlacementGrid.cell_rect(cell)
		if bounds.encloses(rect) and _reaches(region, PlacementGrid.base_of(Rect2i(cell, Vector2i.ONE)), reach):
			near.append(cell)
	_near_key = key
	_near_cells = near
	return near


func _hits_something(region: Node2D, area: Rect2, player: Node2D) -> bool:
	var shape := RectangleShape2D.new()
	shape.size = area.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, area.get_center())
	query.collision_mask = 1
	query.collide_with_areas = false
	if player is CollisionObject2D:
		query.exclude = [(player as CollisionObject2D).get_rid()]
	return not region.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _player() -> Node2D:
	return get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D


func _is_free() -> bool:
	return _inventory != null and _can_act.is_valid() and bool(_can_act.call())


func _result(action: String, message: String, node: Node2D = null) -> Dictionary:
	if not message.is_empty() and _notify.is_valid():
		_notify.call(message)
	return {"used": true, "action": action, "message": message, "node": node}


func _refresh_ghost() -> void:
	if _ghost == null:
		return
	var held := get_held_item() if _is_free() else &""
	_ghost.visible = held != &"" and get_viewport().gui_get_hovered_control() == null
	var region := _regions.get_current_instance()
	var allowed := region != null and (region.has_meta(FurniturePlacer.AREA_META)
		or _field_of(region) != null)
	if not _ghost.visible or not allowed:
		if is_instance_valid(_grid):
			_grid.visible = false
	if not _ghost.visible:
		return
	PlaceableCatalog.dress_sprite(_ghost, held)
	_ghost.position = base_for(held, get_canvas_transform().affine_inverse() * _mouse)
	var fits := get_blocker(region, held, _ghost.position).is_empty()
	_ghost.modulate = Color(Color.WHITE.lerp(Palette.ELEM_GRASS if fits else Palette.HP_LOW, GHOST_TINT), GHOST_ALPHA)
	if not allowed:
		return
	var marks := {}
	var cells := _cells_for(held, _ghost.position)
	for cell in cells:
		marks[cell] = fits or is_cell_free(region, cell)
	# Longe demais ou semente dentro de casa: nenhuma casa serve.
	if not fits and not marks.values().has(false):
		for cell in cells:
			marks[cell] = false
	if not is_instance_valid(_grid):
		_grid = PlacementGrid.new()
		_grid.name = "PlaceableGrid"
	_grid.show_in(region, _grid_cells(region, _reach_of(held)), marks)
