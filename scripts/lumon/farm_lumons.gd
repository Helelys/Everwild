class_name FarmLumons
extends Node
## Lumons soltos na fazenda (2026-12-28): o quadro dos Lumons, um ajudante por
## tarefa ocupada (LumonJobs) e o companheiro, que e' o 1o da equipe. main.gd
## chama refresh ao entrar numa regiao e pede a ajuda do companheiro quando o
## jogador rega, colhe ou bate numa pedra. So' desenha: nada daqui e' salvo.

const Palette := preload("res://scripts/art/palette.gd")
const BOARD_NODE := "LumonBoard"
const BOARD_POSITION := Vector2(474, 176)
const BOARD_TEXTURE := "res://art/farm/buildings/lumon_board.png"
const BOARD_BODY := Vector2(24, 8)
const SELL_BOX_GROUP: StringName = &"sell_boxes"
const TILE := 16
## Ate' onde do quadro o ajudante da coleta procura arvores e pedras.
const GATHER_REACH := 190.0
## De quanto em quanto tempo (ms) os caminhos sao refeitos com o que mudou.
const GRID_AGE := 20000

var _farm: RegionBase
var _player: Node2D
var _helpers: Dictionary = {}
var _companion: CompanionLumon
var _companion_key := ""
var _grid: WalkGrid
var _grid_time := 0


## Regiao atual; `farm` null = fora da fazenda.
func refresh(farm: RegionBase, player: Node2D) -> void:
	_farm = farm
	_player = player
	_grid = null
	if farm == null:
		_drop_companion()
		return
	_ensure_board()
	sync()


## Acerta quem esta' na fazenda com as vagas e a equipe de agora.
func sync() -> void:
	if _farm == null or not is_instance_valid(_farm):
		return
	for task in LumonJobs.TASKS:
		var node: MapLumon = _helpers.get(task) if is_instance_valid(_helpers.get(task)) else null
		if node != null and (node.get_lumon() != LumonJobs.worker(task) or node.get_look() != LumonJobs.look(task)):
			node.queue_free()
			_helpers.erase(task)
			node = null
		if node == null and LumonJobs.is_busy(task):
			_helpers[task] = _add_helper(task)
	_sync_companion()


func _process(_delta: float) -> void:
	_sync_companion()


func get_helper(task: StringName) -> MapLumon:
	return _helpers.get(task) if is_instance_valid(_helpers.get(task)) else null


func get_companion() -> CompanionLumon:
	return _companion if is_instance_valid(_companion) else null


func get_board() -> InteractSpot:
	return _farm.get_entities().get_node_or_null(BOARD_NODE) as InteractSpot if _farm != null else null


# ---------------------------------------------------------------- companheiro

func _sync_companion() -> void:
	if _farm == null or not is_instance_valid(_farm) or _player == null:
		return
	var lead := GameState.get_lead() if GameState.is_companion_out() else null
	var key := "%s_%d" % [lead.species_id, lead.variant] if lead != null else ""
	if key == _companion_key and (key.is_empty() or get_companion() != null):
		return
	_drop_companion()
	_companion_key = key
	if lead == null or MapLumon.frames_of(lead.species_id, lead.variant) == null:
		return
	_companion = CompanionLumon.new()
	_companion.name = "Companion"
	_companion.player = _player
	_companion.setup(lead.species_id, lead.variant, _player.global_position)
	_farm.get_entities().add_child(_companion)
	_companion.snap()


func _drop_companion() -> void:
	if is_instance_valid(_companion):
		_companion.queue_free()
	_companion = null
	_companion_key = ""


## O companheiro esta' aqui e e' desse elemento.
func companion_is(element: MonsterData.Element) -> bool:
	var companion := get_companion()
	return companion != null and MonsterCatalog.get_monster(companion.get_lumon()).has_element(element)


## Agua: rega mais lotes perto de `done` (os que voce acabou de regar).
func help_water(field: Node2D, done: Array) -> Array[Node2D]:
	if done.is_empty() or not companion_is(MonsterData.Element.WATER):
		return []
	var helped := _nearby(field, done[0].global_position, func(plot: Node2D) -> bool:
		return int(plot.get("state")) == FarmTotem.Plot.State.PLANTED and not bool(plot.get("watered")))
	for plot in helped:
		plot.call("water")
	_show_help(helped, ToolFx.KIND_WATER)
	return helped


## Grama: lotes maduros perto de `from` que ele colhe junto. Quem colhe e' o
## canteiro, para a colheita ir para a mochila pelo caminho de sempre.
func ripe_to_help(field: Node2D, from: Vector2) -> Array[Node2D]:
	if not companion_is(MonsterData.Element.GRASS):
		return []
	var helped := _nearby(field, from, func(plot: Node2D) -> bool: return bool(plot.call("is_mature")))
	_show_help(helped, ToolFx.KIND_LEAF)
	return helped


## Pedra: golpes a mais na pedra (0 se nao for do elemento).
func stone_hits(at: Vector2) -> int:
	if not companion_is(MonsterData.Element.STONE):
		return 0
	_companion.act(at)
	return LumonWorkConfig.shared().companion_hits


func _nearby(field: Node2D, from: Vector2, wanted: Callable) -> Array[Node2D]:
	var config := LumonWorkConfig.shared()
	var center := Vector2i((from / TILE).floor())
	var plots: Array[Node2D] = []
	for y in range(-config.companion_reach, config.companion_reach + 1):
		for x in range(-config.companion_reach, config.companion_reach + 1):
			var plot: Node2D = field.call("get_plot_at", center + Vector2i(x, y))
			if plot != null and wanted.call(plot):
				plots.append(plot)
	plots.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return plots.slice(0, config.companion_plots)


func _show_help(plots: Array[Node2D], fx: StringName) -> void:
	if plots.is_empty():
		return
	_companion.act(plots[0].global_position)
	for plot in plots:
		ToolFx.spawn(_companion.get_parent(), plot.global_position, fx)


# ---------------------------------------------------------------- ajudantes

func _add_helper(task: StringName) -> MapLumon:
	var node := MapLumon.new()
	node.name = "Helper_%s" % task
	var home := BOARD_POSITION + Vector2(-26 + 26 * LumonJobs.TASKS.find(task), 20)
	node.setup(LumonJobs.worker(task), LumonJobs.look(task), home)
	node.route = _route
	match task:
		LumonJobs.GATHER:
			node.spots = _gather_spots
			node.fx = ToolFx.KIND_LEAF
		LumonJobs.CARRY:
			node.spots = _carry_spots
		LumonJobs.RANCH:
			node.spots = _ranch_spots
			node.fx = ToolFx.KIND_DIRT
	_farm.get_entities().add_child(node)
	return node


func _route(from: Vector2, to: Vector2) -> PackedVector2Array:
	if _farm == null:
		return PackedVector2Array()
	if _grid == null or Time.get_ticks_msec() - _grid_time > GRID_AGE:
		_grid = WalkGrid.build(_farm)
		_grid_time = Time.get_ticks_msec()
	return _grid.path(from, to)


func _gather_spots() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for child in _farm.get_entities().get_children():
		var kind := Gathering.kind_of(child)
		if kind in [Gathering.KIND_WOOD, Gathering.KIND_STONE] and child.global_position.distance_to(BOARD_POSITION) < GATHER_REACH:
			places.append(child.global_position + Vector2(0, 12))
	return places


## Vai e vem entre os totens de plantacao e a caixa de vendas.
func _carry_spots() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for totem: FarmTotem in get_tree().get_nodes_in_group(FarmTotem.GROUP):
		if totem.grows_crops() and _farm.is_ancestor_of(totem):
			places.append(totem.global_position + Vector2(0, 14))
	for box: Node2D in get_tree().get_nodes_in_group(SELL_BOX_GROUP):
		if _farm.is_ancestor_of(box):
			places.append(box.global_position + Vector2(0, 14))
	return places


## Na frente dos predios de criacao; sem predio, em volta do quadro.
func _ranch_spots() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for house: StringName in Ranch.HOUSES:
		if Ranch.is_built(house):
			for x in [-30, 0, 30]:
				places.append(Ranch.position_of(house) + Vector2(x, 22))
	if places.is_empty():
		for x in [-34, 0, 34]:
			places.append(BOARD_POSITION + Vector2(x, 26))
	return places


# ---------------------------------------------------------------- quadro

func _ensure_board() -> void:
	var entities := _farm.get_entities()
	if entities.has_node(BOARD_NODE):
		return
	var spot := InteractSpot.new()
	spot.name = BOARD_NODE
	spot.kind = InteractSpot.KIND_LUMON_BOARD
	spot.collision_mask = 0
	spot.position = BOARD_POSITION
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(BOARD_TEXTURE)
	sprite.scale = FineSprite.SCALE
	sprite.offset = Vector2(0, -26)
	spot.add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = BOARD_BODY
	shape.shape = rect
	shape.position = Vector2(0, -3)
	spot.add_child(shape)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "E: Lumons"
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.position = Vector2(-40, -40)
	prompt.size = Vector2(80, 12)
	prompt.z_index = 2
	spot.add_child(prompt)
	entities.add_child(spot)
