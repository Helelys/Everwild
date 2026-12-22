class_name NpcSchedule
extends RefCounted
## Rotina dos moradores da cidade (2026-12-21): so' dados e contas, sem cena.
##
## Cada morador tem uma casa (a regiao onde vive ou trabalha) e uma lista de
## [minuto, lugar]. O lugar e' HOME (dentro de casa) ou um ponto de "Spots" na
## cidade; os que comecam com "bench_" sao bancos da praca, e a pessoa senta.
## A partir do minuto dado o morador anda ate la'. Quem tem servico (loja,
## hospital...) atende onde estiver. A noite todos voltam para casa.

const HOME: StringName = &"home"
const BENCH_PREFIX := "bench_"

## Casa de cada morador (id da folha -> regiao).
const HOMES := {
	&"lauro": &"shop", &"bras": &"smithy", &"clara": &"hospital", &"lena": &"furniture_shop",
	&"dalva": &"carpentry", &"iara": &"house_c", &"rosa": &"house_a", &"lia": &"house_a", &"tito": &"house_b", &"joca": &"house_b",
}

const DAYS := {
	&"lauro": [[0, HOME], [720, &"bench_north_left"], [780, HOME], [1080, &"fountain_south"],
		[1170, &"bench_south_left"], [1260, HOME]],
	&"bras": [[0, HOME], [750, &"smithy_front"], [810, HOME], [1080, &"well"], [1140, &"bench_east"], [1290, HOME]],
	&"clara": [[0, HOME], [780, &"bench_north_right"], [840, HOME], [1140, &"fountain_west"], [1230, HOME]],
	&"lena": [[0, HOME], [660, &"furniture_front"], [720, HOME], [1050, &"fountain_east"],
		[1140, &"bench_south_right"], [1260, HOME]],
	&"dalva": [[0, HOME], [690, &"carpentry_front"], [750, HOME], [1080, &"fountain_south"],
		[1170, &"bench_north_right"], [1260, HOME]],
	&"iara": [[0, HOME], [960, &"garden_east"], [1020, HOME], [1200, &"fountain_north"], [1320, HOME]],
	&"rosa": [[0, HOME], [420, &"garden_west"], [570, &"shop_front"], [660, &"bench_west"], [780, HOME],
		[900, &"garden_east"], [1020, &"fountain_west"], [1170, HOME]],
	&"lia": [[0, HOME], [390, &"well"], [540, &"fountain_north"], [630, &"shop_front_2"], [720, &"bench_east"],
		[840, &"lab_front"], [960, &"garden_west"], [1110, &"bench_north_left"], [1260, HOME]],
	&"tito": [[0, HOME], [450, &"fountain_east"], [540, &"smithy_front_2"], [660, &"lab_front_2"],
		[780, &"bench_south_left"], [900, &"furniture_front_2"], [1020, &"gate"], [1200, HOME]],
	&"joca": [[0, HOME], [380, &"bench_west"], [540, &"hospital_front"], [630, &"gate_2"], [750, &"bench_south_right"],
		[900, &"fountain_south"], [1050, &"shop_front"], [1200, &"bench_west"], [1320, HOME]],
}


static func has_routine(id: StringName) -> bool:
	return DAYS.has(id)


## Regiao da casa do morador.
static func home_of(id: StringName) -> StringName:
	return StringName(HOMES.get(id, &""))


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


static func is_bench(spot: StringName) -> bool:
	return String(spot).begins_with(BENCH_PREFIX)


## Todos os lugares da cidade usados pelas rotinas.
static func spots() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in DAYS:
		for step: Array in DAYS[id]:
			if step[1] != HOME and not out.has(step[1]):
				out.append(step[1])
	return out
