class_name RegionCatalog
extends RefCounted
## Catalogo de regioes do jogo.
##
## Fonte unica de identificadores, nomes, cenas e configuracoes de encontros.
## Adicionar uma regiao nova = criar a cena (com RegionBase na raiz) e incluir
## uma entrada aqui; o RegionManager, as transicoes e os testes passam a
## conhecer a regiao automaticamente, sem alterar codigo de carregamento.
## As listas de monstros de cada regiao (dia/noite) sao configuradas aqui em
## EncounterConfig; na Etapa 7 a floresta usa essa lista nos encontros de
## capim alto (pesos somam 100 em cada periodo).

const FARM_ID: StringName = &"farm"
const FOREST_ID: StringName = &"forest"
const CABIN_ID: StringName = &"cabin"
const TOWN_ID: StringName = &"town"
const SHOP_ID: StringName = &"shop"
const SMITHY_ID: StringName = &"smithy"
const HOSPITAL_ID: StringName = &"hospital"
const FURNITURE_SHOP_ID: StringName = &"furniture_shop"
const HOUSE_A_ID: StringName = &"house_a"
const HOUSE_B_ID: StringName = &"house_b"
const HOUSE_C_ID: StringName = &"house_c"
## Marcenaria da Dalva (2026-12-21): reforma da casa do jogador.
const CARPENTRY_ID: StringName = &"carpentry"
## Cidade grande da abertura (2026-12-21): so' para a cutscene, sem saidas.
const CITY_ID: StringName = &"city"
## Trilha da montanha ao norte da fazenda (2026-12-21), ate' a boca da caverna.
const MOUNTAIN_ID: StringName = &"mountain"
const CAVE_ID: StringName = &"cave"

const FARM_SCENE_PATH := "res://scenes/world/demo_world.tscn"
const FOREST_SCENE_PATH := "res://scenes/world/regions/forest.tscn"
const CABIN_SCENE_PATH := "res://scenes/world/regions/cabin_interior.tscn"
const TOWN_SCENE_PATH := "res://scenes/world/regions/town.tscn"
const CITY_SCENE_PATH := "res://scenes/world/regions/city.tscn"
const MOUNTAIN_SCENE_PATH := "res://scenes/world/regions/mountain.tscn"
const CAVE_SCENE_PATH := "res://scenes/world/regions/cave.tscn"

## Interiores da cidade (cenas geradas por tools/generate_town.gd): id -> nome.
const TOWN_INTERIORS := {
	SHOP_ID: "Venda do Lauro",
	SMITHY_ID: "Ferraria do Mestre Bras",
	HOSPITAL_ID: "Hospital da Vila",
	FURNITURE_SHOP_ID: "Moveis da Lena",
	HOUSE_A_ID: "Casa da Dona Rosa",
	HOUSE_B_ID: "Casa do Tito",
	HOUSE_C_ID: "Centro de Pesquisa",
	CARPENTRY_ID: "Marcenaria da Dalva",
}


## Monta o catalogo completo (uma RegionData nova a cada chamada).
static func build_all() -> Array[RegionData]:
	var regions: Array[RegionData] = [_build_farm(), _build_forest(), _build_cabin(), _build_town(), _build_city(), _build_mountain(), _build_cave()]
	for id: StringName in TOWN_INTERIORS:
		regions.append(_build_interior(id))
	return regions


## Cidade a leste da fazenda (venda, hospital e casas). Sem encontros.
static func _build_town() -> RegionData:
	var data := RegionData.new()
	data.id = TOWN_ID
	data.display_name = "Vila"
	data.scene_path = TOWN_SCENE_PATH
	data.encounters = _encounters(TOWN_ID)
	return data


static func _build_city() -> RegionData:
	var data := RegionData.new()
	data.id = CITY_ID
	data.display_name = "Cidade grande"
	data.scene_path = CITY_SCENE_PATH
	data.encounters = _encounters(CITY_ID)
	return data


## Trilha da montanha (tools/generate_mountain.gd). Sem encontros por enquanto.
static func _build_mountain() -> RegionData:
	var data := RegionData.new()
	data.id = MOUNTAIN_ID
	data.display_name = "Trilha da Montanha"
	data.scene_path = MOUNTAIN_SCENE_PATH
	data.encounters = _encounters(MOUNTAIN_ID)
	return data


## Caverna da montanha (2026-12-21): uma regiao so', remontada a cada andar
## (CaveFloor). Sem encontros por enquanto.
static func _build_cave() -> RegionData:
	var data := RegionData.new()
	data.id = CAVE_ID
	data.display_name = "Caverna"
	data.scene_path = CAVE_SCENE_PATH
	data.encounters = _encounters(CAVE_ID)
	return data


static func _build_interior(id: StringName) -> RegionData:
	var data := RegionData.new()
	data.id = id
	data.display_name = TOWN_INTERIORS[id]
	data.scene_path = "res://scenes/world/regions/%s_interior.tscn" % String(id)
	data.encounters = _encounters(id)
	return data


static func _build_farm() -> RegionData:
	var data := RegionData.new()
	data.id = FARM_ID
	data.display_name = "Fazenda"
	data.scene_path = FARM_SCENE_PATH
	data.encounters = _encounters(FARM_ID)
	return data


static func _build_forest() -> RegionData:
	var data := RegionData.new()
	data.id = FOREST_ID
	data.display_name = "Floresta"
	data.scene_path = FOREST_SCENE_PATH
	data.encounters = _forest_encounters()
	return data


## Interior da cabana no topo da fazenda (cama, mesa e bau). Sem encontros.
static func _build_cabin() -> RegionData:
	var data := RegionData.new()
	data.id = CABIN_ID
	data.display_name = "Cabana"
	data.scene_path = CABIN_SCENE_PATH
	data.encounters = _encounters(CABIN_ID)
	return data


## Encontros da floresta (Etapa 7): as 10 criaturas selvagens divididas entre
## dia e noite, com pesos que somam 100 em cada periodo.
static func _forest_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = FOREST_ID
	var daytime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.VERDARYN_ID, 22),
		EncounterConfig.make_entry(MonsterCatalog.ELARION_ID, 18),
		EncounterConfig.make_entry(MonsterCatalog.ZARVETH_ID, 16),
		EncounterConfig.make_entry(MonsterCatalog.RAVOK_ID, 14),
		EncounterConfig.make_entry(MonsterCatalog.CALDRAK_ID, 12),
		EncounterConfig.make_entry(MonsterCatalog.THALASSOR_ID, 10),
		EncounterConfig.make_entry(MonsterCatalog.MYRTHALIS_ID, 8),
	]
	var nighttime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.NYMBRYALIS_ID, 24),
		EncounterConfig.make_entry(MonsterCatalog.MORVANE_ID, 22),
		EncounterConfig.make_entry(MonsterCatalog.RAVOK_ID, 14),
		EncounterConfig.make_entry(MonsterCatalog.THALASSOR_ID, 14),
		EncounterConfig.make_entry(MonsterCatalog.DRAEVEN_ID, 14),
		EncounterConfig.make_entry(MonsterCatalog.CALDRAK_ID, 12),
	]
	config.daytime_entries = daytime
	config.nighttime_entries = nighttime
	return config


static func _encounters(region_id: StringName) -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = region_id
	return config


## Configuracao de encontros de uma regiao ja cadastrada (null se nao existir).
static func get_encounter_config(region_id: StringName) -> EncounterConfig:
	for region: RegionData in build_all():
		if region != null and region.id == region_id:
			return region.encounters
	return null
