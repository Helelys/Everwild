class_name TownLife
extends Node
## Poe os moradores para seguir a rotina de NpcSchedule (2026-12-21).
##
## Cada morador existe em tres cenas: na casa dele, na cidade e na taverna. Este
## no' decide, pelo relogio, em qual delas ele aparece, e o faz andar ate' o
## proximo lugar pelos caminhos do WalkGrid. So' a regiao em que o jogador esta'
## se mexe; ao entrar numa regiao, todos sao postos onde ja' estariam.

const SPOTS_NODE := "Spots"
## Minutos do jogo em que um morador que saiu ainda pode estar no caminho.
const TRAVEL_MINUTES := 60

var _regions: RegionManager
var _clock: DayClock
var _stays_home: Callable
var _grid: WalkGrid
var _grid_region: Node


## `stays_home(id)` segura um morador em casa (a pesquisadora, ate' a primeira
## missao ser cumprida).
func bind(regions: RegionManager, clock: DayClock, stays_home: Callable) -> void:
	_regions = regions
	_clock = clock
	_stays_home = stays_home
	_regions.region_changed.connect(func(_id: StringName, _spawn: StringName) -> void: snap())
	_clock.time_changed.connect(func(_day: int, _minute: int) -> void: refresh())
	_clock.day_started.connect(func(_day: int) -> void: snap.call_deferred())


## Moradores com rotina na regiao atual.
func residents() -> Array[Npc]:
	var out: Array[Npc] = []
	var region := _regions.get_current_instance() if _regions != null else null
	if region == null:
		return out
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE)
	if entities == null:
		return out
	for child in entities.get_children():
		if child is Npc and NpcSchedule.has_routine((child as Npc).routine_id):
			out.append(child as Npc)
	return out


## Poe cada um onde ele estaria agora (ao entrar na regiao).
func snap() -> void:
	_grid = null
	for npc in residents():
		_snap_one(npc)


## O relogio andou: quem mudou de lugar comeca a andar.
func refresh() -> void:
	for npc in residents():
		var spot := _spot_for(npc)
		if spot != npc.routine_spot:
			_send(npc, spot)


func _spot_for(npc: Npc) -> StringName:
	if _stays_home.is_valid() and bool(_stays_home.call(npc.routine_id)):
		return NpcSchedule.HOME
	if Couple.is_visiting(npc.routine_id, _clock.day, _clock.minute):
		return NpcSchedule.FARM_VISIT
	return NpcSchedule.entry_at(npc.routine_id, _clock.minute)["spot"]


func _in_town() -> bool:
	return _regions.get_current_region_id() == RegionCatalog.TOWN_ID


## True se o lugar fica na regiao atual.
func _is_here(npc: Npc, spot: StringName) -> bool:
	return NpcSchedule.region_of(npc.routine_id, spot) == _regions.get_current_region_id()


func _snap_one(npc: Npc) -> void:
	var spot := _spot_for(npc)
	npc.stop()
	npc.routine_spot = spot
	var entry := NpcSchedule.entry_at(npc.routine_id, _clock.minute)
	var elapsed := _clock.minute - int(entry["since"])
	# Saiu ha' pouco: aparece no meio do caminho.
	if _in_town() and spot == entry["spot"] and elapsed < TRAVEL_MINUTES and int(entry["since"]) > 0:
		var walked := elapsed * _clock.config.seconds_per_tick / float(_clock.config.tick_minutes) * npc.walk_speed
		var route := _route(npc, _goal_of(npc, entry["previous"]), spot)
		var rest := _skip(route, walked)
		if rest.size() > 1:
			npc.set_present(true)
			npc.global_position = rest[0]
			_walk(npc, rest, spot)
			return
	if not _is_here(npc, spot):
		npc.set_present(false)
		return
	npc.set_present(true)
	_arrive(npc, spot)


func _send(npc: Npc, spot: StringName) -> void:
	var was_here := npc.is_present()
	var before := npc.routine_spot
	npc.routine_spot = spot
	# De casa para a taverna (e a volta) se passa pela rua.
	var crossing := _in_town() and NpcSchedule.region_of(npc.routine_id, before) != NpcSchedule.region_of(npc.routine_id, spot)
	if not was_here and not _is_here(npc, spot) and not crossing:
		return
	npc.leave_seat()
	if not was_here:
		npc.global_position = _door_of(npc, before)
		npc.set_present(true)
	_walk(npc, _route(npc, npc.global_position, spot), spot)


func _walk(npc: Npc, route: PackedVector2Array, spot: StringName) -> void:
	npc.walk(route, func() -> void: _arrive(npc, spot))


## Chegou: senta, vira para o lado certo ou some pela porta.
func _arrive(npc: Npc, spot: StringName) -> void:
	if not _is_here(npc, spot):
		npc.set_present(false)
		return
	if spot == NpcSchedule.HOME:
		npc.global_position = npc.home_position
		npc.face(&"down")
		return
	if NpcSchedule.is_seat(spot):
		var seat := _free_seat(spot, npc)
		if not seat.is_empty() and npc.take_seat(seat):
			return
	var marker := _marker(spot)
	if marker != null:
		npc.global_position = marker.global_position
		npc.face_towards(marker.global_position + Vector2.RIGHT.rotated(marker.global_rotation) * 10.0)


func _route(npc: Npc, from: Vector2, spot: StringName) -> PackedVector2Array:
	var region := _regions.get_current_instance() as RegionBase
	if _grid == null or _grid_region != region:
		_grid = WalkGrid.build(region)
		_grid_region = region
	return _grid.path(from, _goal_of(npc, spot))


func _goal_of(npc: Npc, spot: StringName) -> Vector2:
	if not _is_here(npc, spot):
		return _door_of(npc, spot)
	if spot == NpcSchedule.HOME:
		return npc.home_position
	var marker := _marker(spot)
	return marker.global_position if marker != null else npc.global_position


## Na cidade, a porta do lugar onde fica `spot`; fora dela, a saida para a cidade.
func _door_of(npc: Npc, spot: StringName) -> Vector2:
	var region := _regions.get_current_instance() as RegionBase
	if _in_town():
		return region.get_spawn_position(NpcSchedule.town_door(NpcSchedule.region_of(npc.routine_id, spot)))
	return region.get_spawn_position(NpcSchedule.exit_spawn(_regions.get_current_region_id()))


func _marker(spot: StringName) -> Marker2D:
	var region := _regions.get_current_instance()
	return region.get_node_or_null("%s/%s" % [SPOTS_NODE, spot]) as Marker2D


## Lugar vago no banco do ponto `spot`; se estiver cheio, em outro banco.
func _free_seat(spot: StringName, npc: Npc) -> Dictionary:
	var marker := _marker(spot)
	if marker == null:
		return {}
	var best := {}
	var best_distance := INF
	for body in Seating.seat_bodies(_regions.get_current_instance()):
		for seat in Seating.seats_of(body):
			var sitter := Seating.sitter_of(seat)
			var distance := marker.global_position.distance_to(seat["spot"])
			if (sitter == null or sitter == npc) and distance < best_distance:
				best = seat
				best_distance = distance
	return best


## Caminho sem os primeiros `distance` pixels.
static func _skip(route: PackedVector2Array, distance: float) -> PackedVector2Array:
	var left := distance
	for i in range(1, route.size()):
		var step := route[i - 1].distance_to(route[i])
		if left < step:
			var rest := PackedVector2Array([route[i - 1].lerp(route[i], left / step)])
			rest.append_array(route.slice(i))
			return rest
		left -= step
	return PackedVector2Array()
