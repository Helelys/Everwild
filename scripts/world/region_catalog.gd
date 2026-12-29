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
## Entrada da floresta (2026-12-28): nao e' uma regiao, so' a chave dos encontros
## e da faixa de nivel do capim perto da porteira (GrassEncounter.edge_until_x).
const FOREST_EDGE_ID: StringName = &"forest_edge"
const CABIN_ID: StringName = &"cabin"
const TOWN_ID: StringName = &"town"
const SHOP_ID: StringName = &"shop"
const SMITHY_ID: StringName = &"smithy"
const HOSPITAL_ID: StringName = &"hospital"
const FURNITURE_SHOP_ID: StringName = &"furniture_shop"
## Atelie do Valentim e da Jheny (2026-12-27): roupas do jogador (Wardrobe).
const ATELIER_ID: StringName = &"atelier"
const HOUSE_A_ID: StringName = &"house_a"
const HOUSE_B_ID: StringName = &"house_b"
const HOUSE_C_ID: StringName = &"house_c"
## Marcenaria da Dalva (2026-12-21): reforma da casa do jogador.
const CARPENTRY_ID: StringName = &"carpentry"
## Taverna do Nilo (2026-12-23): receitas do dia e os moradores a noite.
const TAVERN_ID: StringName = &"tavern"
## Cidade grande da abertura (2026-12-21): so' para a cutscene, sem saidas.
const CITY_ID: StringName = &"city"
## Trilha da montanha ao norte da fazenda (2026-12-21), ate' a boca da caverna.
const MOUNTAIN_ID: StringName = &"mountain"
const CAVE_ID: StringName = &"cave"
## Praia (2026-12-22): ao sul da vila e a leste da floresta.
const BEACH_ID: StringName = &"beach"
## Gruta das Mares (2026-12-22): caverna da ilha, onde o pedestal chama o
## Thalassor (o unico lugar onde ele aparece). Chega-se pelo barco do pescador.
const TIDAL_GROTTO_ID: StringName = &"tidal_grotto"
## Vulcao no topo da montanha (2026-12-22): depois do ultimo andar da caverna.
const VOLCANO_ID: StringName = &"volcano"
## Cemiterio (2026-12-27): no fim da trilha leste da praia. La' e' sempre noite.
const CEMETERY_ID: StringName = &"cemetery"
## Sala debaixo da cripta (2026-12-27): o Quinto Guardiao (FifthQuest).
const CRYPT_ID: StringName = &"crypt"
## Regioes onde o relogio nao clareia: luz, encontros, musica e batalha da noite.
const ALWAYS_NIGHT: Array[StringName] = [CEMETERY_ID, CRYPT_ID]
## Galinheiro da fazenda (2026-12-22): os Haxes soltos e os ninhos.
const COOP_ID: StringName = &"coop"
## Celeiro da fazenda (2026-12-22): as Terrabell e os latoes de leite.
const BARN_ID: StringName = &"barn"
## Estufa dos projetos da vila (2026-12-23).
const GREENHOUSE_ID: StringName = &"greenhouse"

const FARM_SCENE_PATH := "res://scenes/world/demo_world.tscn"
const FOREST_SCENE_PATH := "res://scenes/world/regions/forest.tscn"
const CABIN_SCENE_PATH := "res://scenes/world/regions/cabin_interior.tscn"
const TOWN_SCENE_PATH := "res://scenes/world/regions/town.tscn"
const CITY_SCENE_PATH := "res://scenes/world/regions/city.tscn"
const MOUNTAIN_SCENE_PATH := "res://scenes/world/regions/mountain.tscn"
const CAVE_SCENE_PATH := "res://scenes/world/regions/cave.tscn"
const BEACH_SCENE_PATH := "res://scenes/world/regions/beach.tscn"
const TIDAL_GROTTO_SCENE_PATH := "res://scenes/world/regions/tidal_grotto.tscn"
const VOLCANO_SCENE_PATH := "res://scenes/world/regions/volcano.tscn"
const CEMETERY_SCENE_PATH := "res://scenes/world/regions/cemetery.tscn"
const CRYPT_SCENE_PATH := "res://scenes/world/regions/crypt.tscn"

## Interiores da cidade (cenas geradas por tools/generate_town.gd): id -> nome.
const TOWN_INTERIORS := {
	SHOP_ID: "Venda do Lauro",
	SMITHY_ID: "Ferraria do Mestre Bras",
	HOSPITAL_ID: "Hospital da Vila",
	FURNITURE_SHOP_ID: "Móveis da Lena",
	HOUSE_A_ID: "Casa da Dona Rosa",
	HOUSE_B_ID: "Casa do Tito",
	HOUSE_C_ID: "Centro de Pesquisa",
	CARPENTRY_ID: "Marcenaria da Dalva",
	TAVERN_ID: "Taverna do Nilo",
	ATELIER_ID: "Ateliê do Valentim",
}


## Monta o catalogo completo (uma RegionData nova a cada chamada).
static func build_all() -> Array[RegionData]:
	var regions: Array[RegionData] = [_build_farm(), _build_forest(), _build_cabin(), _build_town(), _build_city(), _build_mountain(), _build_cave(), _build_beach(), _build_tidal_grotto(), _build_volcano(), _build_cemetery(), _build_crypt(), _build_ranch(COOP_ID, "Galinheiro"), _build_ranch(BARN_ID, "Celeiro"), _build_ranch(GREENHOUSE_ID, "Estufa da vila")]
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


## Praia (tools/generate_beach.gd): coqueiros, mar ao sul e Lumons de Agua.
static func _build_beach() -> RegionData:
	var data := RegionData.new()
	data.id = BEACH_ID
	data.display_name = "Praia"
	data.scene_path = BEACH_SCENE_PATH
	data.encounters = _beach_encounters()
	return data


static func _build_tidal_grotto() -> RegionData:
	var data := RegionData.new()
	data.id = TIDAL_GROTTO_ID
	data.display_name = "Gruta das Marés"
	data.scene_path = TIDAL_GROTTO_SCENE_PATH
	data.encounters = _encounters(TIDAL_GROTTO_ID)
	return data


## Vulcao (tools/generate_volcano.gd): terra preta, lava e Lumons de Fogo.
static func _build_volcano() -> RegionData:
	var data := RegionData.new()
	data.id = VOLCANO_ID
	data.display_name = "Topo da Montanha"
	data.scene_path = VOLCANO_SCENE_PATH
	data.encounters = _volcano_encounters()
	return data


## Cemiterio (tools/generate_cemetery.gd): nevoa, tumulos e Lumons Fantasma e Dark.
static func _build_cemetery() -> RegionData:
	var data := RegionData.new()
	data.id = CEMETERY_ID
	data.display_name = "Cemitério"
	data.scene_path = CEMETERY_SCENE_PATH
	data.encounters = _cemetery_encounters()
	return data


static func _build_crypt() -> RegionData:
	var data := RegionData.new()
	data.id = CRYPT_ID
	data.display_name = "Cripta"
	data.scene_path = CRYPT_SCENE_PATH
	data.encounters = _encounters(CRYPT_ID)
	return data


## Encontros nos arbustos mortos: a mesma lista de dia e de noite, porque la'
## nunca amanhece. O Umbrax, o mais forte, e' o mais raro.
static func _cemetery_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = CEMETERY_ID
	var entries: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.SPECTRION_ID, 22),
		EncounterConfig.make_entry(MonsterCatalog.MARIONYX_ID, 16),
		EncounterConfig.make_entry(MonsterCatalog.NOCTALIS_ID, 16),
		EncounterConfig.make_entry(MonsterCatalog.CORVRAX_ID, 16),
		EncounterConfig.make_entry(MonsterCatalog.VARKOTH_ID, 12),
		EncounterConfig.make_entry(MonsterCatalog.NYXUNE_ID, 10),
		EncounterConfig.make_entry(MonsterCatalog.UMBRAX_ID, 8),
	]
	config.daytime_entries = entries
	config.nighttime_entries = entries.duplicate(true)
	return config


## Linha da tabela da noite para a versao Dark de um Lumon (DarkForms): elas
## nunca entram na tabela do dia.
static func _dark_entry(base: StringName, weight: int) -> Dictionary:
	return EncounterConfig.make_entry(DarkForms.id_of(base), weight)


## A regiao vive de noite, seja qual for a hora?
static func is_always_night(id: StringName) -> bool:
	return id in ALWAYS_NIGHT


## Predios de criacao da fazenda (RanchInterior) e a estufa da vila. Sem encontros.
static func _build_ranch(id: StringName, label: String) -> RegionData:
	var data := RegionData.new()
	data.id = id
	data.display_name = label
	data.scene_path = "res://scenes/world/regions/%s_interior.tscn" % String(id)
	data.encounters = _encounters(id)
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
	data.edge_encounters = _forest_edge_encounters()
	return data


## Interior da cabana no topo da fazenda (cama, mesa e bau). Sem encontros.
static func _build_cabin() -> RegionData:
	var data := RegionData.new()
	data.id = CABIN_ID
	data.display_name = "Cabana"
	data.scene_path = CABIN_SCENE_PATH
	data.encounters = _encounters(CABIN_ID)
	return data


## Elementos que aparecem no capim da floresta (2026-12-22): so' Grama e Normal.
## As versoes Dark sao a excecao, e so' de noite.
## Um Lumon de dois elementos so' entra se os dois forem daqui (Myrthalis, de
## Agua + Grama, e Draeven, de Fogo + Normal, ficam para outros lugares).
const FOREST_ELEMENTS: Array[int] = [MonsterData.Element.GRASS, MonsterData.Element.NORMAL]


## Encontros da floresta: Lumons de Grama e Normais, divididos entre dia e
## noite como antes (Etapa 7), com pesos que somam 100 em cada periodo. Os de
## Fogo e Agua sairam (2026-12-22); vao aparecer em outros lugares. O Sylvanin
## (2026-12-23) so' anda de dia.
static func _forest_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = FOREST_ID
	var daytime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.VERDARYN_ID, 32),
		EncounterConfig.make_entry(MonsterCatalog.ELARION_ID, 27),
		EncounterConfig.make_entry(MonsterCatalog.RAVOK_ID, 21),
		EncounterConfig.make_entry(MonsterCatalog.SYLVANIN_ID, 20),
	]
	var nighttime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.MORVANE_ID, 40),
		EncounterConfig.make_entry(MonsterCatalog.RAVOK_ID, 32),
		_dark_entry(MonsterCatalog.RAVOK_ID, 15),
		_dark_entry(MonsterCatalog.ELARION_ID, 13),
	]
	config.daytime_entries = daytime
	config.nighttime_entries = nighttime
	return config


## Entrada da floresta, dia e noite: so' Lumons Normais, para nenhum inicial
## comecar com vantagem ou desvantagem de elemento.
static func _forest_edge_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = FOREST_EDGE_ID
	var entries: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.RAVOK_ID, 50),
		EncounterConfig.make_entry(MonsterCatalog.MORVANE_ID, 50),
	]
	config.daytime_entries = entries
	config.nighttime_entries = entries.duplicate(true)
	return config


## Elementos das pocas da praia (2026-12-22): os Lumons de Agua (o Myrthalis,
## de Agua + Grama, tambem: tem Agua).
const BEACH_ELEMENT: int = MonsterData.Element.WATER


## Encontros da praia: Lumons de Agua, de dia e de noite (pesos somam 100).
## O Thalassor nao aparece aqui (2026-12-22): so' como chefe da Gruta das Mares.
## Desde 2026-12-23 o Tidepuff e' o comum do dia, a Marinix a comum da noite e o
## Aquarion o raro dos dois.
static func _beach_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = BEACH_ID
	var daytime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.TIDEPUFF_ID, 30),
		EncounterConfig.make_entry(MonsterCatalog.MYRTHALIS_ID, 25),
		EncounterConfig.make_entry(MonsterCatalog.NYMBRYALIS_ID, 20),
		EncounterConfig.make_entry(MonsterCatalog.MARINIX_ID, 15),
		EncounterConfig.make_entry(MonsterCatalog.AQUARION_ID, 10),
	]
	var nighttime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.MARINIX_ID, 26),
		EncounterConfig.make_entry(MonsterCatalog.NYMBRYALIS_ID, 19),
		EncounterConfig.make_entry(MonsterCatalog.MYRTHALIS_ID, 11),
		EncounterConfig.make_entry(MonsterCatalog.TIDEPUFF_ID, 11),
		EncounterConfig.make_entry(MonsterCatalog.AQUARION_ID, 7),
		_dark_entry(MonsterCatalog.TIDEPUFF_ID, 14),
		_dark_entry(MonsterCatalog.MARINIX_ID, 12),
	]
	config.daytime_entries = daytime
	config.nighttime_entries = nighttime
	return config


## Elemento da grama cinzenta do vulcao (2026-12-22): os Lumons de Fogo (o
## Draeven, de Fogo + Normal, tambem: tem Fogo).
const VOLCANO_ELEMENT: int = MonsterData.Element.FIRE


## Encontros do vulcao: Lumons de Fogo, de dia e de noite (pesos somam 100).
static func _volcano_encounters() -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = VOLCANO_ID
	var daytime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.ZARVETH_ID, 40),
		EncounterConfig.make_entry(MonsterCatalog.CALDRAK_ID, 35),
		EncounterConfig.make_entry(MonsterCatalog.DRAEVEN_ID, 25),
	]
	var nighttime: Array[Dictionary] = [
		EncounterConfig.make_entry(MonsterCatalog.CALDRAK_ID, 32),
		EncounterConfig.make_entry(MonsterCatalog.DRAEVEN_ID, 26),
		EncounterConfig.make_entry(MonsterCatalog.ZARVETH_ID, 14),
		_dark_entry(MonsterCatalog.CALDRAK_ID, 14),
		_dark_entry(MonsterCatalog.ZARVETH_ID, 14),
	]
	config.daytime_entries = daytime
	config.nighttime_entries = nighttime
	return config


static func _encounters(region_id: StringName) -> EncounterConfig:
	var config := EncounterConfig.new()
	config.region_id = region_id
	return config


## Encontros da entrada de uma regiao (null = sem entrada propria).
static func get_edge_config(region_id: StringName) -> EncounterConfig:
	for region: RegionData in build_all():
		if region != null and region.id == region_id:
			return region.edge_encounters
	return null


## Configuracao de encontros de uma regiao ja cadastrada (null se nao existir).
static func get_encounter_config(region_id: StringName) -> EncounterConfig:
	for region: RegionData in build_all():
		if region != null and region.id == region_id:
			return region.encounters
	return null
