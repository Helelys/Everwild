class_name NpcSchedule
extends RefCounted
## Rotina dos moradores da cidade (2026-12-21): so' dados e contas, sem cena.
##
## Cada morador tem uma casa (a regiao onde vive ou trabalha) e uma lista de
## [minuto, lugar]. O lugar e' HOME (dentro de casa) ou um ponto de "Spots" na
## cidade; os que comecam com "bench_" sao bancos da praca, e a pessoa senta. Os
## que comecam com "tavern_" sao as cadeiras da taverna, onde a vila passa a noite.
## A partir do minuto dado o morador anda ate la'. Quem tem servico (loja,
## hospital...) atende onde estiver. A noite todos voltam para casa.

const HOME: StringName = &"home"
const BENCH_PREFIX := "bench_"
const TAVERN_PREFIX := "tavern_"
## Na fazenda do jogador, quando um par vem visitar (Couple decide o dia).
const FARM_VISIT: StringName = &"farm_visit"

## Casa de cada morador (id da folha -> regiao).
const HOMES := {
	&"lauro": &"shop", &"bras": &"smithy", &"clara": &"hospital", &"lena": &"furniture_shop",
	&"dalva": &"carpentry", &"iara": &"house_c", &"rosa": &"house_a", &"lia": &"house_a", &"tito": &"house_b", &"joca": &"house_b",
	# Jovens (YouthYard).
	&"sandy": &"tavern", &"ravi": &"tavern", &"jheny": &"atelier", &"valentim": &"atelier", &"emily": &"hospital",
	&"alana": &"smithy", &"davi": &"house_a", &"martim": &"beach", &"caique": &"forest",
}

const DAYS := {
	&"lauro": [[0, HOME], [720, &"bench_north_left"], [780, HOME], [1080, &"fountain_south"],
		[1170, &"bench_south_left"], [1210, &"tavern_01"], [1440, HOME]],
	&"bras": [[0, HOME], [750, &"smithy_front"], [810, HOME], [1080, &"well"], [1140, &"bench_east"],
		[1200, &"tavern_02"], [1500, HOME]],
	&"clara": [[0, HOME], [780, &"bench_north_right"], [840, HOME], [1140, &"fountain_west"],
		[1230, &"tavern_05"], [1380, HOME]],
	&"lena": [[0, HOME], [660, &"furniture_front"], [720, HOME], [1050, &"fountain_east"],
		[1140, &"bench_south_right"], [1200, &"tavern_06"], [1430, HOME]],
	&"dalva": [[0, HOME], [690, &"carpentry_front"], [750, HOME], [1080, &"fountain_south"],
		[1170, &"bench_north_right"], [1220, &"tavern_09"], [1470, HOME]],
	&"iara": [[0, HOME], [960, &"garden_east"], [1020, HOME], [1140, &"fountain_north"],
		[1230, &"tavern_10"], [1410, HOME]],
	&"rosa": [[0, HOME], [420, &"garden_west"], [570, &"shop_front"], [660, &"bench_west"], [780, HOME],
		[900, &"garden_east"], [1020, &"fountain_west"], [1190, &"tavern_04"], [1390, HOME]],
	&"lia": [[0, HOME], [390, &"well"], [540, &"fountain_north"], [630, &"shop_front_2"], [720, &"bench_east"],
		[840, &"lab_front"], [960, &"garden_west"], [1110, &"bench_north_left"], [1210, &"tavern_07"], [1400, HOME]],
	&"tito": [[0, HOME], [450, &"fountain_east"], [540, &"smithy_front_2"], [660, &"lab_front_2"],
		[780, &"bench_south_left"], [900, &"furniture_front_2"], [1020, &"gate"], [1200, &"tavern_08"], [1450, HOME]],
	&"joca": [[0, HOME], [380, &"bench_west"], [540, &"hospital_front"], [630, &"gate_2"], [750, &"bench_south_right"],
		[900, &"fountain_south"], [1050, &"shop_front"], [1190, &"tavern_03"], [1490, HOME]],
	&"sandy": [[0, HOME], [840, &"barrels_side"], [930, &"music_corner_2"], [1080, HOME], [1200, &"barrels_side"], [1260, HOME]],
	&"ravi": [[0, HOME], [600, &"music_corner"], [780, HOME], [900, &"music_corner"], [1130, HOME]],
	&"jheny": [[0, HOME], [540, &"garden_west_2"], [690, HOME], [840, &"shop_side"], [980, HOME], [1190, &"tavern_11"], [1400, HOME]],
	&"valentim": [[0, HOME], [1050, &"atelier_front"], [1110, HOME], [1180, &"tavern_12"], [1380, HOME]],
	&"emily": [[0, HOME], [600, &"hospital_side"], [720, HOME], [870, &"garden_west_2"], [1050, HOME], [1200, &"tavern_13"], [1370, HOME]],
	&"alana": [[0, HOME], [480, &"well_2"], [720, HOME], [880, &"garden_east_2"], [1060, HOME]],
	&"davi": [[0, HOME], [400, &"shop_side"], [560, &"barrels_side"], [680, HOME], [840, &"hospital_side"], [960, HOME],
		[1200, &"tavern_14"], [1390, HOME]],
	&"martim": [[0, HOME], [840, &"well_2"], [1020, HOME]],
	&"caique": [[0, HOME], [840, &"well_3"], [1020, HOME]],
}


static func has_routine(id: StringName) -> bool:
	return DAYS.has(id)


## Regiao da casa do morador.
static func home_of(id: StringName) -> StringName:
	return StringName(HOMES.get(id, &""))


## Regiao onde fica um lugar da rotina de `id`: a casa, a taverna ou a cidade.
static func region_of(id: StringName, spot: StringName) -> StringName:
	if spot == HOME:
		return home_of(id)
	if spot == FARM_VISIT:
		return RegionCatalog.FARM_ID
	return RegionCatalog.TAVERN_ID if String(spot).begins_with(TAVERN_PREFIX) else RegionCatalog.TOWN_ID


## Ponto de chegada na cidade para quem vem de `region` (a porta do predio, a
## estrada da praia; da floresta se chega pela fazenda).
static func town_door(region: StringName) -> StringName:
	return StringName("from_%s" % (RegionCatalog.FARM_ID if region == RegionCatalog.FOREST_ID else region))


## Por onde se sai de `region` a caminho da cidade.
static func exit_spawn(region: StringName) -> StringName:
	return &"from_farm" if region == RegionCatalog.FOREST_ID else &"from_town"


## {"spot", "since", "previous"}: onde o morador deve estar em `minute`, desde
## quando, e de onde ele veio.
static func entry_at(id: StringName, minute: int) -> Dictionary:
	var entry := {"spot": HOME, "since": 0, "previous": HOME}
	for step: Array in DAYS.get(id, []):
		if int(step[0]) > minute:
			break
		entry["previous"] = entry["spot"]
		entry["spot"] = StringName(step[1])
		entry["since"] = int(step[0])
	return entry


## Lugares em que a pessoa senta (bancos da praca e cadeiras da taverna).
static func is_seat(spot: StringName) -> bool:
	return String(spot).begins_with(BENCH_PREFIX) or String(spot).begins_with(TAVERN_PREFIX)


## Todos os lugares de uma regiao (cidade ou taverna) usados pelas rotinas.
static func spots(region: StringName = RegionCatalog.TOWN_ID) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in DAYS:
		for step: Array in DAYS[id]:
			if step[1] != HOME and region_of(id, step[1]) == region and not out.has(step[1]):
				out.append(step[1])
	return out
