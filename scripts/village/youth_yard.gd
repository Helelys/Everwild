class_name YouthYard
extends RefCounted
## Poe os jovens da vila e o Valentim nas regioes (2026-12-27): em casa, na cidade
## e na taverna, conforme NpcSchedule. As cenas das regioes nao mudam; main.gd
## chama refresh() ao entrar numa regiao, como em VillageYard, e TownLife cuida
## de quem aparece e para onde anda.

const NPC_SCENE := "res://scenes/characters/npc.tscn"
const DATA := "res://assets/data/villagers/%s.tres"
const IDS: Array[StringName] = [&"sandy", &"emily", &"jheny", &"alana", &"martim", &"caique", &"davi", &"ravi", &"valentim"]
const DONE_META: StringName = &"youth_ready"
## O violao do Ravi fica na parede da taverna depois da ultima cena dele.
const GUITAR := "res://art/village/youth/violao_parede.png"
const GUITAR_NAME := "Violao"
const GUITAR_AT := Vector2(346, 52)
## Ao lado da porta da cabana, onde o par espera na visita.
const VISIT_AT := Vector2(420, 178)
## Lugares so' deles (regiao -> id -> [posicao, para onde olha]); os outros estao na cena.
const SPOTS := {
	&"town": {
		&"music_corner": [Vector2(604, 372), Vector2.LEFT], &"music_corner_2": [Vector2(624, 384), Vector2.LEFT],
		&"garden_west_2": [Vector2(112, 520), Vector2.DOWN], &"garden_east_2": [Vector2(892, 500), Vector2.DOWN],
		&"well_2": [Vector2(372, 668), Vector2.RIGHT], &"well_3": [Vector2(428, 668), Vector2.LEFT],
		&"barrels_side": [Vector2(340, 594), Vector2.LEFT], &"hospital_side": [Vector2(470, 250), Vector2.DOWN],
		&"shop_side": [Vector2(248, 272), Vector2.RIGHT], &"atelier_front": [Vector2(966, 634), Vector2.DOWN],
	},
	&"tavern": {
		&"tavern_11": [Vector2(86, 180), Vector2.DOWN], &"tavern_12": [Vector2(362, 180), Vector2.DOWN],
		&"tavern_13": [Vector2(86, 218), Vector2.UP], &"tavern_14": [Vector2(362, 218), Vector2.UP],
	},
}

static var _data: Dictionary[StringName, VillagerData] = {}


static func has(id: StringName) -> bool:
	return IDS.has(id)


## Dados de `id`, ou null se nao for um deles.
static func data_of(id: StringName) -> VillagerData:
	if not has(id):
		return null
	if not _data.has(id):
		_data[id] = load(DATA % id) as VillagerData
	return _data[id]


## Cria os lugares e os moradores que faltam na regiao. True se algo mudou.
## Na fazenda, so' quem visita em `day`.
static func refresh(region: RegionBase, region_id: StringName, day: int = 0) -> bool:
	if region_id == RegionCatalog.FARM_ID:
		return _bring_visitor(region, Couple.visitor(day))
	if region_id == RegionCatalog.TAVERN_ID:
		hang_guitar(region)
	if region.has_meta(DONE_META):
		return false
	region.set_meta(DONE_META, true)
	var changed := false
	for spot: StringName in SPOTS.get(region_id, {}):
		_add_spot(region, spot, SPOTS[region_id][spot])
		changed = true
	for id in IDS:
		if _belongs(id, region_id):
			var npc := _build(region, id, region_id)
			# Nasce na porta, onde o jogador chega: sem corpo ate' o TownLife decidir.
			(npc.get_node("CollisionShape2D") as CollisionShape2D).disabled = true
			region.get_entities().add_child(npc)
			npc.set_present(false)
			changed = true
	return changed


## Pendura o violao do Ravi se a historia dele acabou; senao, a parede fica vazia.
static func hang_guitar(region: RegionBase) -> void:
	var hung := region.get_entities().get_node_or_null(GUITAR_NAME)
	if Friendship.scenes_lived(&"ravi") < FriendshipConfig.shared().scene_levels.size():
		if hung != null:
			hung.queue_free()
		return
	if hung != null:
		return
	var guitar := Sprite2D.new()
	guitar.name = GUITAR_NAME
	guitar.texture = load(GUITAR)
	guitar.offset.y = -guitar.texture.get_height() / 2.0
	guitar.scale = FineSprite.SCALE
	guitar.position = GUITAR_AT
	region.get_entities().add_child(guitar)


## Deixa na fazenda so' o visitante de hoje. True se algo mudou.
static func _bring_visitor(region: RegionBase, id: StringName) -> bool:
	var here := &""
	for child in region.get_entities().get_children():
		if child is Npc and has((child as Npc).routine_id):
			if (child as Npc).routine_id == id:
				here = id
			else:
				region.get_entities().remove_child(child)
				child.queue_free()
	if here == id:
		return false
	if not region.has_node(TownLife.SPOTS_NODE):
		var spots := Node2D.new()
		spots.name = TownLife.SPOTS_NODE
		region.add_child(spots)
		_add_spot(region, NpcSchedule.FARM_VISIT, [VISIT_AT, Vector2.DOWN])
	var npc := _build(region, id, RegionCatalog.FARM_ID)
	(npc.get_node("CollisionShape2D") as CollisionShape2D).disabled = true
	region.get_entities().add_child(npc)
	npc.set_present(false)
	return true


## Falas de hoje para um deles; marca a primeira conversa.
static func talk(npc: Npc, day: int) -> PackedStringArray:
	var id := npc.routine_id
	var extra: Array[PackedStringArray] = []
	if Friendship.has(id):
		var after := Friendship.take_after(id, day)
		if not after.is_empty():
			return after
		extra = Friendship.extra_talks(id)
	var lines := data_of(id).lines_for(day, GameState.has_met(id), String(npc.routine_spot).begins_with(NpcSchedule.TAVERN_PREFIX), extra)
	GameState.meet(id)
	return lines


## A pessoa mora na regiao ou passa por ela na rotina?
static func _belongs(id: StringName, region_id: StringName) -> bool:
	if NpcSchedule.home_of(id) == region_id:
		return true
	return NpcSchedule.DAYS[id].any(func(step: Array) -> bool: return NpcSchedule.region_of(id, step[1]) == region_id)


static func _build(region: RegionBase, id: StringName, region_id: StringName) -> Npc:
	var data := data_of(id)
	var npc := (load(NPC_SCENE) as PackedScene).instantiate() as Npc
	npc.name = "Npc_%s" % String(id).capitalize()
	npc.npc_name = data.npc_name
	npc.frames = data.frames
	npc.routine_id = id
	npc.talk_range = data.talk_range
	npc.lines = data.intro
	if NpcSchedule.home_of(id) == region_id:
		npc.position = data.home_position
		npc.service = data.service
		npc.service_title = data.service_title
	elif region_id == RegionCatalog.TOWN_ID:
		npc.position = region.get_spawn_position(NpcSchedule.town_door(NpcSchedule.home_of(id)))
	else:
		npc.position = region.get_spawn_position(NpcSchedule.exit_spawn(region_id))
	return npc


static func _add_spot(region: RegionBase, spot: StringName, place: Array) -> void:
	var marker := Marker2D.new()
	marker.name = spot
	marker.position = place[0]
	marker.rotation = (place[1] as Vector2).angle()
	region.get_node(TownLife.SPOTS_NODE).add_child(marker)
