class_name LumonWorkConfig
extends Resource
## Numeros do trabalho dos Lumons (2026-12-28), em assets/data/lumon_work.tres:
## totens de escavacao e batalha, companheiro, ajudantes e expedicoes. As
## regras ficam em WorkTotem, FarmLumons e LumonJobs.

const PATH := "res://assets/data/lumon_work.tres"

@export_group("Totem de escavação")
## Minerio por manha, pelo mineral do andar mais alto da mina (OreCatalog).
@export var dig_ores: Dictionary = {}
## Pedra comum por manha, junto do minerio.
@export var dig_stone: int = 4

@export_group("Totem de batalha")
## Parte do XP do proximo nivel que cada Lumon da equipe ganha por manha.
@export var battle_xp_share: float = 0.2
@export var battle_xp_min: int = 10

@export_group("Companheiro")
## Lotes a mais que o companheiro rega ou colhe a cada vez que voce faz isso.
@export var companion_plots: int = 2
## Ate' quantas casas de voce ele ajuda.
@export var companion_reach: int = 2
## Golpes a mais que o companheiro de Pedra da' na pedra que voce bate.
@export var companion_hits: int = 1

@export_group("Ajudantes")
## O que o ajudante da coleta junta por dia: item -> quantidade.
@export var gather_daily: Dictionary = {}

@export_group("Expedições")
## Cada lugar: "id", "name", "text", "element" (MonsterData.Element que rende
## mais), "cave" (so' depois de entrar na caverna; traz o minerio do seu andar)
## e "loot": [{"item", "min", "max", "chance"}].
@export var trips: Array[Dictionary] = []
## Quanto rende a mais o Lumon do elemento do lugar.
@export var affinity: float = 1.5
## Parte do XP do proximo nivel que a equipe ganha quando a expedicao volta.
@export var trip_xp_share: float = 0.08

@export_group("Andar no mapa")
@export var walk_speed: float = 26.0
@export var rest_time: Vector2 = Vector2(0.8, 2.6)
@export var work_time: float = 1.3

static var _shared: LumonWorkConfig


static func shared() -> LumonWorkConfig:
	if _shared == null:
		_shared = load(PATH) as LumonWorkConfig
	return _shared


func trip(id: StringName) -> Dictionary:
	for data in trips:
		if data["id"] == id:
			return data
	return {}
