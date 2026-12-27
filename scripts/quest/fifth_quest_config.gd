class_name FifthQuestConfig
extends Resource
## Dados da missao "O Quinto Guardiao" (2026-12-27), em
## assets/data/fifth_quest.tres. As regras ficam em FifthQuest.

const PATH := "res://assets/data/fifth_quest.tres"

## Lampioes da vigilia: "at" (pe', px do cemiterio), "lumon", "level" e "text"
## (o aviso quando o Lumon sai da nevoa).
@export var lamps: Array[Dictionary] = []
## Oferenda na porta da cripta (mesmo formato de VillageConfig).
@export var needs: Array[Dictionary] = []
## Batalha do Quinto Guardiao (como ThalassorQuest.BOSS).
@export var boss: Dictionary = {}
@export_group("Diario")
## A parte da pagina que estava na lapide, e o resto, que chega no fim.
@export_multiline var page_torn: String = ""
@export_multiline var page_rest: String = ""
@export_group("Lampiao aceso")
## Alcance na nevoa, tamanho (px) e forca da luz.
@export var lamp_reach: float = 150.0
@export var lamp_size: int = 220
@export var lamp_energy: float = 0.95
@export var lamp_color: Color = Color.WHITE
@export_group("Lamparina da Aurora")
@export var lantern_radius: float = 110.0
@export var lantern_energy: float = 0.8
@export var lantern_color: Color = Color.WHITE
## Clareira na nevoa com a Lamparina: raio limpo e transicao (px).
@export var lantern_clear: Vector2 = Vector2(120, 170)

static var _shared: FifthQuestConfig


## A configuracao do jogo (lida uma vez).
static func shared() -> FifthQuestConfig:
	if _shared == null:
		_shared = load(PATH) as FifthQuestConfig
	return _shared
