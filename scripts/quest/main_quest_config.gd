class_name MainQuestConfig
extends Resource
## Dados da missao principal, "O Coracao do Vale" (2026-12-23), em
## assets/data/main_quest.tres. As regras ficam em MainQuest.
##
## Cada capitulo: "id", "name", "intro" (o que a arvore pede), "needs" (mesmo
## formato de VillageConfig; KIND_DISH aceita "min_energy"), "page_region" e
## "page_at" (onde esta' a pagina do diario), "page_hint", "page" (texto),
## "guardian_region", "altar_at" (Vector2.ZERO = sem altar proprio), "floor"
## (andar da caverna, 0 = nenhum), "guardian_hint", "summon", "boss" (como
## ThalassorQuest.BOSS, com "scale" e "retry"), "awaken" (falas da arvore),
## "reward" (o que a fazenda ganha).

const PATH := "res://assets/data/main_quest.tres"

@export var chapters: Array[Dictionary] = []
@export_group("Diario")
@export_multiline var first_page: String = ""
@export_multiline var last_page: String = ""
@export_group("Recompensas da fazenda")
## Guardiao de Grama: dias de crescimento por noite regada.
@export_range(1.0, 3.0) var growth_speed: float = 1.5
## Guardiao da Agua: lotes ate' tantas casas da arvore amanhecem regados.
@export_range(1, 20) var water_radius: int = 7
## Guardiao de Pedra: pedras de minerio que surgem por manha, e o maximo no sitio.
@export_range(0, 10) var ore_per_day: int = 2
@export_range(0, 20) var ore_limit: int = 6

static var _shared: MainQuestConfig


## A configuracao do jogo (lida uma vez).
static func shared() -> MainQuestConfig:
	if _shared == null:
		_shared = load(PATH) as MainQuestConfig
	return _shared
