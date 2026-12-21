class_name PlaceablePlacer
extends Node2D
## Coloca no chao os itens do PlaceableCatalog (baus, bancada e semente de
## arvore) e os recolhe, com o mouse (2026-12-21), do mesmo jeito dos moveis:
## - com o item escolhido na barra, uma previa segue o mouse e o clique coloca;
## - clique num bau vazio, numa bancada ou numa muda e ele volta para a mochila.
## A tecla F (main.gd) coloca logo a frente do jogador, sem mouse.
##
## Vale na fazenda e na casa do jogador; sementes, so' na fazenda. So' os
## objetos colocados por aqui (PLACED_META) podem ser recolhidos.

## Um objeto novo entrou na regiao (main.gd liga os sinais dele).
signal placed(node: Node2D)
signal taken(id: StringName)

const Palette := preload("res://scripts/art/palette.gd")
const PLACED_META: StringName = &"placed_item"
const PLAYER_GROUP: StringName = &"player"
const FARM_FIELD_NODE := "FarmingField"
const SNAP := 4
const TILE := 16
## Alcance do jogador (px).
const REACH := 80.0
## Folga entre os pes do jogador e o que ele coloca com F.
const FRONT_GAP := 4.0
const DOOR_CLEARANCE := Vector2(28, 28)
const GHOST_ALPHA := 0.75
const GHOST_TINT := 0.6

const PLACE_NOTICE := "Isso so' pode ser colocado na sua casa ou na fazenda."
const SEED_NOTICE := "A semente so' pode ser plantada na fazenda."
const BLOCKED_NOTICE := "Nao cabe aqui."
const FAR_NOTICE := "Muito longe."
const NOT_EMPTY_NOTICE := "Esvazie o bau antes de recolher."
const FULL_NOTICE := "Mochila cheia! Libere um espaco."

var _inventory: Inventory
var _regions: RegionManager
var _hotbar: Hotbar
var _can_act: Callable
var _notify: Callable
var _config: GatheringConfig
var _ghost: Sprite2D
var _mouse := Vector2(-1000, -1000)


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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse = (event as InputEventMouse).position
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or not _is_free():
		return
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
	var node := placed_at(point)
	return take(node) if node != null else {"used": false}


## Coloca logo a frente do jogador (tecla F).
func place_in_front(facing: Vector2) -> Dictionary:
	var held := get_held_item()
	var player := _player()
	if held == &"" or player == null:
		return {"used": false}
	var area := PlaceableCatalog.footprint(held)
	var body := FurniturePlacer.PLAYER_BODY
	var base := player.global_position
	if facing.x != 0.0:
		base.x += facing.x * (body.size.x * 0.5 + area.size.x * 0.5 + FRONT_GAP)
	elif facing.y < 0.0:
		base.y += body.position.y - FRONT_GAP
	else:
		base.y += body.end.y + area.size.y + FRONT_GAP
	return place_at(held, base.round())


func place_at(id: StringName, base: Vector2) -> Dictionary:
	var region := _regions.get_current_instance()
	var reason := get_blocker(region, id, base)
	if not reason.is_empty():
		return _result("blocked", reason)
	if not _inventory.take_from_slot(_hotbar.get_selected_index()):
		return {"used": false}
	var node := (load(PlaceableCatalog.SCENES[PlaceableCatalog.kind_of(id)]) as PackedScene).instantiate() as Node2D
	node.set("item_id", id)
	if node is Sapling:
		(node as Sapling).days_to_grow = _config.sapling_days
	node.set_meta(PLACED_META, id)
	node.position = base
	region.get_node(RegionBase.ENTITIES_NODE).add_child(node, true)
	placed.emit(node)
	return _result("placed", "", node)


## Recolhe um objeto colocado. Bau com itens dentro nao sai do lugar.
func take(node: Node2D) -> Dictionary:
	var player := _player()
	if player != null and node.global_position.distance_to(player.global_position) > REACH:
		return _result("blocked", FAR_NOTICE)
	if node is Chest and (node as Chest).storage.get_used_slots() > 0:
		return _result("blocked", NOT_EMPTY_NOTICE)
	var id: StringName = node.get_meta(PLACED_META)
	if _inventory.add_item(id, 1) < 1:
		return _result("blocked", FULL_NOTICE)
	node.get_parent().remove_child(node)
	node.queue_free()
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
		if node == null or not node.has_meta(PLACED_META):
			continue
		var size := (node.get_node("Sprite") as Sprite2D).get_rect().size
		if Rect2(node.position - Vector2(size.x * 0.5, size.y), size).has_point(point) \
				and (best == null or node.position.y > best.position.y):
			best = node
	return best


## Base do objeto para o desenho ficar centrado no ponto.
func base_for(id: StringName, point: Vector2) -> Vector2:
	return ((point + Vector2(0, PlaceableCatalog.texture(id).get_height() * 0.5)) / SNAP).round() * SNAP


## Motivo para nao colocar em `base` ("" = pode).
func get_blocker(region: Node2D, id: StringName, base: Vector2) -> String:
	if region == null:
		return PLACE_NOTICE
	var field := region.find_child(FARM_FIELD_NODE, true, false)
	var home := region.has_meta(FurniturePlacer.AREA_META)
	if PlaceableCatalog.kind_of(id) == PlaceableCatalog.KIND_SAPLING and field == null:
		return SEED_NOTICE
	if field == null and not home:
		return PLACE_NOTICE
	var player := _player()
	if player != null and base.distance_to(player.global_position) > REACH:
		return FAR_NOTICE
	var area := PlaceableCatalog.footprint(id)
	area.position += base
	var bounds: Rect2 = region.get_meta(FurniturePlacer.AREA_META) if home \
		else (region as RegionBase).get_map_rect().grow(-TILE)
	if not bounds.encloses(area):
		return BLOCKED_NOTICE
	if player != null and Rect2(player.global_position + FurniturePlacer.PLAYER_BODY.position,
			FurniturePlacer.PLAYER_BODY.size).intersects(area):
		return BLOCKED_NOTICE
	for marker: Node in region.get_node(RegionBase.SPAWNS_NODE).get_children():
		if Rect2((marker as Node2D).position - DOOR_CLEARANCE * 0.5, DOOR_CLEARANCE).intersects(area):
			return BLOCKED_NOTICE
	if field != null:
		var first := Vector2i((area.position / TILE).floor())
		var last := Vector2i(((area.end - Vector2.ONE) / TILE).floor())
		for y in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1):
				if field.call("get_plot_at", Vector2i(x, y)) != null:
					return BLOCKED_NOTICE
	return BLOCKED_NOTICE if _hits_something(region, area, player) else ""


func get_ghost() -> Sprite2D:
	return _ghost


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
	if not _ghost.visible:
		return
	PlaceableCatalog.dress_sprite(_ghost, held)
	_ghost.position = base_for(held, get_canvas_transform().affine_inverse() * _mouse)
	var fits := get_blocker(_regions.get_current_instance(), held, _ghost.position).is_empty()
	_ghost.modulate = Color(Color.WHITE.lerp(Palette.ELEM_GRASS if fits else Palette.HP_LOW, GHOST_TINT), GHOST_ALPHA)
