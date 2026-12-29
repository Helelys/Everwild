class_name WorldMap
extends RefCounted
## Dados do mapa do vale (tecla M): onde cada regiao fica no desenho, os
## caminhos entre elas, os lugares com nome e onde esta' o objetivo. As fotos
## das regioes vem de tools/generate_world_map.gd; a tela e' MapPanel.

const PICTURE := "res://art/map/%s.png"
const CAVE_CONFIG := "res://assets/data/cave.tres"
const PICTURE_SMALL := "res://art/map/%s_small.png"

## Tamanho (px) da folha do mapa e quanto as regioes encolhem no vale.
const SHEET := Vector2(410, 288)
const VALLEY_SCALE := 0.1
const DETAIL_SCALE_MAX := 0.6

## Regioes abertas: canto do desenho no vale. O tamanho vem da propria regiao.
const AREAS: Dictionary[StringName, Dictionary] = {
	&"mountain": {"at": Vector2(27, 3), "size": Vector2(640, 832)},
	&"volcano": {"at": Vector2(190, 3), "size": Vector2(1024, 640)},
	&"farm": {"at": Vector2(8, 94), "size": Vector2(960, 672)},
	&"town": {"at": Vector2(190, 94), "size": Vector2(1024, 736)},
	&"forest": {"at": Vector2(76, 172), "size": Vector2(1440, 1120)},
	&"beach": {"at": Vector2(234, 214), "size": Vector2(1120, 704)},
	&"cemetery": {"at": Vector2(302, 98), "size": Vector2(1024, 832)},
	&"tidal_grotto": {"at": Vector2(358, 246), "size": Vector2(480, 352)},
}
## A caverna muda a cada andar: no mapa e' so' uma boca de pedra.
const CAVE_RECT := Rect2(120, 16, 44, 30)

## Caminhos do vale (px da folha), de saida a saida.
const ROADS: Array[Array] = [
	[Vector2(59, 94), Vector2(59, 86)],
	[Vector2(104, 129), Vector2(190, 129)],
	[Vector2(59, 161), Vector2(59, 228), Vector2(76, 228)],
	[Vector2(241, 167), Vector2(241, 190), Vector2(317, 190), Vector2(317, 214)],
	[Vector2(220, 230), Vector2(234, 230)],
	[Vector2(91, 31), Vector2(120, 31)],
	[Vector2(164, 31), Vector2(190, 31)],
	[Vector2(346, 268), Vector2(358, 268)],
	[Vector2(346, 230), Vector2(353, 230), Vector2(353, 181)],
]

## Lugares com nome, na posicao (px) dentro da regiao. "inside": a regiao de
## dentro daquela porta. "exit": leva a outra regiao.
const PLACES: Dictionary[StringName, Array] = {
	&"farm": [
		{"name": "Cabana", "at": Vector2(384, 160), "inside": &"cabin"},
		{"name": "Árvore de pedra", "at": MainQuestYard.TREE_AT},
		{"name": "Montanha", "at": Vector2(512, 8), "exit": &"mountain"},
		{"name": "Vila", "at": Vector2(952, 352), "exit": &"town"},
		{"name": "Floresta", "at": Vector2(512, 664), "exit": &"forest"},
	],
	&"town": [
		{"name": "Casa da Rosa", "at": Vector2(144, 218), "inside": &"house_a"},
		{"name": "Venda", "at": Vector2(304, 266), "inside": &"shop"},
		{"name": "Hospital", "at": Vector2(512, 226), "inside": &"hospital"},
		{"name": "Móveis", "at": Vector2(752, 250), "inside": &"furniture_shop"},
		{"name": "Ferraria", "at": Vector2(896, 314), "inside": &"smithy"},
		{"name": "Casa do Tito", "at": Vector2(240, 594), "inside": &"house_b"},
		{"name": "Taverna", "at": Vector2(400, 594), "inside": &"tavern"},
		{"name": "Marcenaria", "at": Vector2(600, 594), "inside": &"carpentry"},
		{"name": "Ateliê", "at": Vector2(932, 632), "inside": &"atelier"},
		{"name": "Pesquisa", "at": Vector2(784, 546), "inside": &"house_c"},
		{"name": "Fazenda", "at": Vector2(8, 352), "exit": &"farm"},
		{"name": "Praia", "at": Vector2(512, 728), "exit": &"beach"},
	],
	&"forest": [
		{"name": "Sítio do Tião", "at": Vector2(610, 400)},
		{"name": "Fazenda", "at": Vector2(8, 560), "exit": &"farm"},
		{"name": "Praia", "at": Vector2(1432, 592), "exit": &"beach"},
	],
	&"beach": [
		{"name": "Píer do Anselmo", "at": Vector2(168, 626)},
		{"name": "Vila", "at": Vector2(832, 8), "exit": &"town"},
		{"name": "Floresta", "at": Vector2(8, 144), "exit": &"forest"},
		{"name": "Cemitério", "at": Vector2(1112, 160), "exit": &"cemetery"},
	],
	&"cemetery": [
		{"name": "Cripta", "at": Vector2(512, 186), "inside": &"crypt"},
		{"name": "Praia", "at": Vector2(512, 824), "exit": &"beach"},
	],
	&"mountain": [
		{"name": "Caverna", "at": Vector2(320, 84), "inside": &"cave"},
		{"name": "Fazenda", "at": Vector2(320, 824), "exit": &"farm"},
	],
	&"volcano": [{"name": "Caverna", "at": Vector2(512, 574), "exit": &"cave"}],
	&"tidal_grotto": [{"name": "Barco", "at": Vector2(240, 334), "exit": &"beach"}],
}
const ANSELMO_AT := Vector2(168, 626)
const BOAT_AT := Vector2(140, 630)


static var _names: Dictionary[StringName, String] = {}


## Retangulo de uma regiao no desenho do vale.
static func valley_rect(id: StringName) -> Rect2:
	if id == RegionCatalog.CAVE_ID:
		return CAVE_RECT
	return Rect2(AREAS[id]["at"], (AREAS[id]["size"] as Vector2 * VALLEY_SCALE).floor())


## Tamanho de uma regiao vista de perto (cabe na folha).
static func detail_size(size: Vector2) -> Vector2:
	return (size * minf(DETAIL_SCALE_MAX, minf(SHEET.x / size.x, SHEET.y / size.y))).floor()


static func detail_rect(id: StringName) -> Rect2:
	var size := detail_size(AREAS[id]["size"])
	return Rect2(((SHEET - size) * 0.5).floor(), size)


## Posicao na folha de um ponto `at` (px da regiao) visto dentro de `rect`.
static func to_sheet(id: StringName, at: Vector2, rect: Rect2) -> Vector2:
	if not AREAS.has(id):
		return rect.get_center()
	var ratio := (at / (AREAS[id]["size"] as Vector2)).clamp(Vector2.ZERO, Vector2.ONE)
	return rect.position + ratio * rect.size


## Regioes que o jogador ainda nao alcancou aparecem fechadas.
static func is_known(id: StringName) -> bool:
	match id:
		RegionCatalog.VOLCANO_ID:
			return GameState.is_volcano_visited()
		RegionCatalog.TIDAL_GROTTO_ID:
			return ThalassorQuest.can_sail(GameState.get_thalassor_stage())
	return true


## Onde algo aparece no mapa: dentro de casa vira a porta, do lado de fora.
## Devolve {region, at, inside} ({} se o lugar nao fica no vale).
static func locate(region_id: StringName, at: Vector2) -> Dictionary:
	if AREAS.has(region_id):
		return {"region": region_id, "at": at, "inside": &""}
	if Ranch.HOUSES.has(region_id):
		return {"region": RegionCatalog.FARM_ID, "at": Ranch.position_of(region_id), "inside": region_id}
	if region_id == RegionCatalog.GREENHOUSE_ID:
		return {"region": RegionCatalog.TOWN_ID, "at": VillageYard.GREENHOUSE_AT, "inside": region_id}
	for area: StringName in PLACES:
		for place: Dictionary in PLACES[area]:
			if place.get("inside", &"") == region_id:
				return {"region": area, "at": place["at"], "inside": region_id}
	return {}


## Lugares de uma regiao, com o que o jogador ja' construiu.
static func places(id: StringName) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	list.assign(PLACES.get(id, []))
	if id == RegionCatalog.FARM_ID:
		for house: StringName in Ranch.HOUSES:
			if Ranch.is_built(house):
				list.append({"name": region_name(house), "at": Ranch.position_of(house), "inside": house})
	elif id == RegionCatalog.TOWN_ID and VillageProjects.is_done(VillageProjects.GREENHOUSE):
		list.append({"name": "Estufa", "at": VillageYard.GREENHOUSE_AT, "inside": RegionCatalog.GREENHOUSE_ID})
	return list


static func region_name(id: StringName) -> String:
	if _names.is_empty():
		for region in RegionCatalog.build_all():
			_names[region.id] = region.display_name
	return _names.get(id, "")


## Niveis dos Lumons selvagens (Vector2i.ZERO = nao tem).
static func levels(id: StringName) -> Vector2i:
	var config := LumonProgression.config()
	match id:
		RegionCatalog.FOREST_ID:
			return Vector2i(mini(config.wild_day_levels.x, config.region_levels[RegionCatalog.FOREST_EDGE_ID].x), config.wild_night_levels.y)
		RegionCatalog.CAVE_ID:
			return (load(CAVE_CONFIG) as CaveConfig).wild_levels
	return config.region_levels.get(id, Vector2i.ZERO)


## Onde esta' o objetivo da missao: {region, at} ({} = nenhum lugar certo).
static func objective() -> Dictionary:
	if not GameState.is_selection_confirmed():
		return _door(RegionCatalog.HOUSE_C_ID)
	if SecondLumon.is_ready():
		return _door(RegionCatalog.HOUSE_C_ID)
	match MainQuest.step():
		MainQuest.Step.TREE, MainQuest.Step.OFFER, MainQuest.Step.RETURN:
			return {"region": RegionCatalog.FARM_ID, "at": MainQuestYard.TREE_AT}
		MainQuest.Step.DIARY:
			return _door(RegionCatalog.CABIN_ID)
		MainQuest.Step.TELL:
			return _door(RegionCatalog.HOUSE_C_ID)
		MainQuest.Step.PAGE:
			var data := MainQuest.chapter_data()
			return _reachable(data["page_region"], data["page_at"])
		MainQuest.Step.GUARDIAN:
			var data := MainQuest.chapter_data()
			if data["id"] == MainQuest.WATER:
				var sail := ThalassorQuest.can_sail(GameState.get_thalassor_stage())
				return {"region": RegionCatalog.BEACH_ID, "at": BOAT_AT if sail else ANSELMO_AT}
			return _reachable(data["guardian_region"], data["altar_at"])
	return _fifth_objective()


## O mesmo para a missao do Quinto Guardiao.
static func _fifth_objective() -> Dictionary:
	match FifthQuest.step():
		FifthQuest.Step.CALL:
			return {"region": RegionCatalog.BEACH_ID, "at": ANSELMO_AT}
		FifthQuest.Step.GRAVE, FifthQuest.Step.FAREWELL:
			return {"region": RegionCatalog.CEMETERY_ID, "at": FifthQuestYard.GRAVE_AT}
		FifthQuest.Step.LAMPS:
			return {"region": RegionCatalog.CEMETERY_ID, "at": FifthQuestConfig.shared().lamps[FifthQuest.next_lamp()]["at"]}
		FifthQuest.Step.OFFER, FifthQuest.Step.GUARDIAN:
			return _door(RegionCatalog.CRYPT_ID)
	return {}


static func _door(inside: StringName) -> Dictionary:
	var found := locate(inside, Vector2.ZERO)
	return {"region": found["region"], "at": found["at"]}


## Caverna e vulcao comecam na boca da caverna, enquanto o topo e' novidade.
static func _reachable(region_id: StringName, at: Vector2) -> Dictionary:
	if region_id == RegionCatalog.CAVE_ID or not is_known(region_id):
		return _door(RegionCatalog.CAVE_ID)
	return {"region": region_id, "at": at}
